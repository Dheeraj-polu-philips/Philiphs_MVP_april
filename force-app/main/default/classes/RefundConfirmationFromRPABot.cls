/*Created Date: 1/07/2023
  Created By: Saheli Pal
  Description: Call in API for RPA Bot. XC receives refund update status from RPA. 
*/

@RestResource(urlMapping='/v1/updateRefundDetails')
global without sharing class RefundConfirmationFromRPABot {
    
    @httpPost
    global static void processPostReq() {
        RestRequest restReq = RestContext.request;
        RestResponse restResp = RestContext.response;
        refundTrackingWrapper wrapper;
        String reqJson;
        try {
            reqJson = restReq.requestBody.toString();
            System.debug('reqJson='+reqJson);
            if(reqJson == null || reqJson == '') {
                throw new RefundException(400, new List<String>{'request payload cannot be blank/null'}, '');
       		}
            wrapper = (refundTrackingWrapper)JSON.deserialize(reqJson, refundTrackingWrapper.class);
            validateInputPayload(wrapper);
            updateRefundDetails(wrapper);
        } catch(RefundException refundx) {
            System.debug('Exception occurred while handling refund confirmation request, errorMsg='+refundx.getMessage()+', error='+refundx.getStackTraceString());
            buildResponse(refundx, restResp);
            logError(refundx, wrapper, reqJson);
        } catch(exception ex) {
            system.debug('exception details, errorMsg='+ex.getMessage()+', error='+ex.getStackTraceString());
       	}
    }
    
    private static void validateInputPayload(refundTrackingWrapper wrapper) {
        List<String> errorMessageList = new List<String>();
        List<Refund_Tracking__c> refundList = new List<Refund_Tracking__c>();
        if (wrapper.Status == null || wrapper.Status == '') {
            errorMessageList.add('Status cannot be blank/null');
        }
        if (wrapper.SerialNumber == null || wrapper.SerialNumber == '') {
            errorMessageList.add('Serial Number cannot be blank/null');
        } else {
            refundList = [select id, name, status__c from Refund_Tracking__c where name =: wrapper.SerialNumber];
            if (refundList.size() == 0) {
                errorMessageList.add('Serial Number does not exists');
            }
        }
        if (wrapper.Status != null && wrapper.Status != '' && wrapper.SerialNumber != null && wrapper.SerialNumber != '' && refundList.size() > 0) {
            String currentRefundStatus = [select id, name, status__c from Refund_Tracking__c where name =: wrapper.SerialNumber limit 1].status__c;
            if (currentRefundStatus == 'closed') {
                errorMessageList.add('Status cannot be changed once it is closed');
            }
        }
        if (errorMessageList.size() > 0) {
        	throw new RefundException(400, errorMessageList, '');
        }
    }
    
    private static void updateRefundDetails(refundTrackingWrapper wrapper) {
        List<Refund_Tracking__c> refundList = [select id, name from Refund_Tracking__c where name =: wrapper.SerialNumber];
        Id caseId = [select id, name, CaseNumber__c from Refund_Tracking__c where name =: wrapper.SerialNumber].CaseNumber__c;
        List<Case> csList = [select id, Status, Refund_Status__c, isRefundExists__c from Case where id=: caseId];
        
        Map<String, Status> statusMapping = new Map<String, Status>();
        statusMapping.put('C', new Status('closed', 'closed'));
        statusMapping.put('S', new Status('submitted', 'in progress'));
        statusMapping.put('E', new Status('error', 'in progress'));
        List<Refund_Tracking__c> updateRefundList = new List<Refund_Tracking__c>();
        for (Refund_Tracking__c rt : refundList) {
            rt.Status__c = statusMapping.get(wrapper.Status).refundStatus;
            updateRefundList.add(rt);
        }
        update updateRefundList;
        
        List<case> updateList = new List<Case>();
        for (Case cs : csList) {
            cs.Status = statusMapping.get(wrapper.Status).caseStatus;
            cs.Refund_Status__c = statusMapping.get(wrapper.Status).refundStatus;
            if (statusMapping.get(wrapper.Status).caseStatus == 'closed') {
                cs.isRefundExists__c = false;
            }
            updateList.add(cs);
        }
        update updateList;           
        if (wrapper.Remarks != '') {
            List<Case> updateCaseList = new List<Case>();
            for (Case cs : csList) {
                cs.Remarks__c = wrapper.Remarks;
                updateCaseList.add(cs);
            }
            update updateCaseList;
        }
    }
    
    class Status {
        private String refundStatus;
        private String caseStatus;
        Status(String refundStatus, String caseStatus){
            this.refundStatus = refundStatus;
            this.caseStatus = caseStatus;
        }
    }
    
    private static void buildResponse(Exception ex, RestResponse restResp) {
        CustomError customError = buildCustomError(ex);
        restResp.statusCode = customError.errorCode;
        restResp.responseBody = blob.valueOf(JSON.serialize(customError));
    }
   
    private static CustomError buildCustomError(Exception ex) {
        CustomError customError;
        if (ex instanceof RefundException) {
            RefundException refundx = (RefundException)ex;
            customError = new CustomError(refundx.errorCode, refundx.errorMsg);
        }
        else {
            customError = new CustomError(500, new List<String>{'Something went wrong. Please try again after sometime'});
        }
        return customError;
    }
    
    private static void logError(Exception ex, refundTrackingWrapper wrapper, String reqJson) {
        String stackTraceStr = '';
        if (ex instanceof RefundException)
            stackTraceStr = ((RefundException)ex).errorStackTrace;
        else
            stackTraceStr = ex.getStackTraceString();
        CustomError customError = buildCustomError(ex);
        Error_Log__c errorLog = new Error_Log__c();
        errorLog.Direction__c = 'Inbound';
        errorLog.Source__c = 'RPA';
        errorLog.External_System__c = 'RPA';
        errorLog.Internal_ID__c = '';
        errorLog.Error_Description__c = String.join(customError.errorMsgList,',');
        errorLog.Message_Body__c = reqJson + ':::::STACK TRACE:::::' + stackTraceStr;
        insert errorLog;
    }
    
    class RefundException extends Exception {
        Integer errorCode;
        List<String> errorMsg;
        String errorStackTrace;
        public RefundException(Integer errorCode, List<String> errorMsg, String errorStackTrace) {
            this.errorCode = errorCode;
            this.errorMsg = errorMsg;
            this.errorStackTrace = errorStackTrace;
        }
    }
    
    class CustomError {
        private Integer errorCode;
        private List<String> errorMsgList;
        public CustomError(Integer errorCode, List<String> errorMsgList) {
            this.errorCode = errorCode;
            this.errorMsgList = errorMsgList;
        }
    }
    
}