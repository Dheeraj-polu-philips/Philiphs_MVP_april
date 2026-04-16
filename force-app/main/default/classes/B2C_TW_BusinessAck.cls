@RestResource(urlMapping='/v1/caseProcess/ack')
global without sharing class B2C_TW_BusinessAck {
    public static Map<String, B2C_TW_Setting__mdt> twBusinessAckSetting = B2C_TW_Setting__mdt.getAll();
    private static final String apiName = 'TWBusinessAckCallInAPI:: ';
    
    
    @httpPost
    global static void processPostReq() {
        final long startTime = System.currentTimeMillis();
        RestRequest restReq = RestContext.request;
        RestResponse restResp = RestContext.response;
        TwAckRequest twAckRequest;
        String reqJson;
        
        try {
            reqJson = restReq.requestBody.toString();
            System.debug(apiName+'reqJson='+reqJson);
            if (reqJson == null || reqJson == '') {
                throw new TWBizException(400, new List<String>{'request payload cannot be blank/null'}, '', '');
            }
            twAckRequest = (TwAckRequest)JSON.deserialize(reqJson, TwAckRequest.class);
            List<case> csDetails = [select id, CaseNumber, TW_PR_Id__c from case where CaseNumber=: twAckRequest.caseNo];            
            validateInputPayload(twAckRequest);
            if( csDetails[0].TW_PR_Id__c == null && twAckRequest.status == 'true') {
                BearerResponse bearerResponse = getBearerToken(reqJson);
                if (bearerResponse != null && String.isNotEmpty(bearerResponse.access_token)) {
                    processTWBusinessAck(bearerResponse.access_token, twAckRequest, reqJson);
                }                
            }
            restResp.statusCode = 200; 
        } catch(TWBizException twbex) {
            System.debug(apiName+'Exception occurred while processing TWBusinessAck, errorMsg='+twbex.errorMsg+', error='+twbex.getStackTraceString());
            buildResponse(twbex, restResp);
            logError(twbex, twAckRequest, reqJson);
        
        } catch(Exception ex) {
            System.debug(apiName+'Exception occurred while processing TWBusinessAck, errorMsg='+ex.getMessage()+', error='+ex.getStackTraceString());
            buildResponse(ex, restResp);
            logError(ex, twAckRequest, reqJson);
        
        } finally {
            String randomUuid = UUID.randomUUID().toString();
        	restResp.addHeader('tid', randomUuid); 
            System.debug('API_NAME='+apiName+', TIME_TAKEN='+(System.currentTimeMillis()-startTime)+'ms'+', API_STATUS_CODE='+restResp.statusCode+', API_RESPONSE='+restResp.responseBody);
        }
    }
    
    
    
    /**
     * ---------------------------------
     * Utility Methods
     * ---------------------------------
     */
    private static void validateInputPayload(TwAckRequest twAckRequest) {
        List<String> errorMessageList = new List<String>();
        
        if (twAckRequest.caseNo == null || twAckRequest.caseNo == '') {
            errorMessageList.add('caseNo cannot be blank/null');  
        }
        if (twAckRequest.message == null || twAckRequest.message == '') {
            errorMessageList.add('message cannot be null/blank');
        }
        else if (twAckRequest.message.length() > 131072) {
            errorMessageList.add('message is too large');
        }
        else if (twAckRequest.status == 'false') {
            Error_Log__c errorLog = new Error_Log__c();
            errorLog.Direction__c = 'Inbound';
            errorLog.Source__c = 'Trakwise';
            errorLog.External_System__c = 'Trackwise';
            errorLog.Error_Description__c = 'validation Error from Trackwise';
            errorLog.Message_Body__c = 'transaction id='+ twAckRequest.transactionID + ',validation message=' +twAckRequest.message;
            insert errorLog;
        }
        if (errorMessageList.size() > 0) {
            throw new TWBizException(400, errorMessageList, '', '');
        }
    }
    
    private static BearerResponse getBearerToken(String reqJson) {
		try {
			String access_token_url	= twBusinessAckSetting.get('access_token_url').Value__c;
			String client_id		= twBusinessAckSetting.get('client_id').Value__c;
			String client_secret	= twBusinessAckSetting.get('client_secret').Value__c;
            String username         = System.label.B2C_KM_IntegrationUsername;
            String password         = System.label.B2C_KM_IntegrationPassword;
			
			String payload = 'grant_type=password '+
							'&client_id='	   + EncodingUtil.urlEncode(client_id,'UTF-8') +
							'&client_secret='  + EncodingUtil.urlEncode(client_secret,'UTF-8') +
							'&username='	   + EncodingUtil.urlEncode(username,'UTF-8') +
                			'&password='	   + EncodingUtil.urlEncode(password,'UTF-8');
			
			System.debug('Prepare request for getBearerToken call for twBusinessAck');
			HttpRequest request = new HttpRequest();
			request.setEndpoint(access_token_url);
			request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
			request.setBody(payload);
			request.setMethod('POST');
			Http http = new Http();
			HTTPResponse response = http.send(request);
			
			BearerResponse brResponse = new BearerResponse();
			if (response.getStatusCode() == 200) {
				Map<String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
				brResponse.access_token = String.valueOf(results.get('access_token'));	
			}
			else {
				System.debug('Error received  while fetching bearerToken for twBusinessAck, status='+response.getStatusCode());
                String errorDetails = 'responseCode='+response.getStatusCode()+', responseBody='+response.getBody();
                TWBizException twbex = new TWBizException(500, new List<String>{'unable to fetch bearer token for twBusinessAck'}, '', errorDetails);
				logError(twbex, null, reqJson);
                throw twbex;
			}
			return brResponse;
		
        } catch(TWBizException twbex) {
			System.debug('TWBizException occurred while fetching bearerToken for twBusinessAck, error='+twbex.errorMsg);
			logError(twbex, null, reqJson);
			throw twbex;
		
        } catch(Exception ex) {
			System.debug('Exception occurred while fetching bearerToken for twBusinessAck, error='+ex.getMessage());
			logError(ex, null, reqJson);
			throw ex;
		}
	}
    
    private static void processTWBusinessAck(String accessToken, TwAckRequest twAckRequest, String reqJson) {
		try {
            id caseId = [select id, CaseNumber from case where CaseNumber=: twAckRequest.caseNo].id;
            String prIdCreationDate =  twAckRequest.transactionID.substringAfter('_');
            Attributes attributes = new Attributes();
            attributes.type = 'Case';
            
			Record record = new Record();
            record.attributes = attributes;
			record.TW_PR_Id_c = twAckRequest.id;
			record.TW_PR_ID_Creation_date_c = prIdCreationDate;
            record.id = caseId;

			TWCompositeRequest twCompositeRequest = new TWCompositeRequest();
			twCompositeRequest.records = new List<Record>();
			twCompositeRequest.records.add(record);

            String reqBody = JSON.serializepretty(twCompositeRequest).replaceAll('_c', '__c');
            System.debug('composite api request='+reqBody);

			String endpointURL = twBusinessAckSetting.get('composite_api_url').Value__c;
			HttpRequest req = new HttpRequest();
			req.setEndpoint(endpointURL);
			req.setMethod('PATCH');
			req.setHeader('Authorization', 'Bearer ' + accessToken);
            req.setHeader('Content-Type', 'application/json');
			req.setBody(reqBody);
            
			Http http = new Http();
            HTTPResponse response = http.send(req);
			if (response.getStatusCode() == 200) {
                List<TWCompositeResponse> twCompositeResponseArr = (List<TWCompositeResponse>)JSON.deserialize(response.getBody(), List<TWCompositeResponse>.class);
                if (((TWCompositeResponse)twCompositeResponseArr[0]).success) {
                	System.debug('Successfully saved TW_BusinessAck__c, id='+((TWCompositeResponse)twCompositeResponseArr[0]).id+', created='+((TWCompositeResponse)twCompositeResponseArr[0]).created);
                }
                else {
                    System.debug('Failed to save TW_BusinessAck__c');
                    String errorDetails = 'reqBody=' + reqBody + ', responseCode='+response.getStatusCode()+', responseBody='+response.getBody();
                    TWBizException twbex = new TWBizException(500, new List<String>{'unable to persist twBusinessAck'}, '', errorDetails);
                    logError(twbex, null, reqJson);
                    throw twbex;
                }
			} else {
				System.debug('Failed to save TW_BusinessAck__c');
                String errorDetails = 'reqBody=' + reqBody + ', responseCode='+response.getStatusCode()+', responseBody='+response.getBody();
                TWBizException twbex = new TWBizException(500, new List<String>{'unable to persist twBusinessAck'}, '', errorDetails);
				logError(twbex, null, reqJson);
                throw twbex;
			}
		
		} catch(Exception ex) {
			System.debug('Exception occurred while saving TW_BusinessAck__c');
			logError(ex, twAckRequest, reqJson);
			throw ex;
		}
	}
    
    private static void logError(Exception ex, TwAckRequest twAckRequest, String reqJson) {
        String stackTraceStr, errorDetails = '';
        if (ex instanceof TWBizException) {
            stackTraceStr = ((TWBizException)ex).errorStackTrace;
            errorDetails = ((TWBizException)ex).errorDetails;
        }
        else {
            stackTraceStr = ex.getStackTraceString();
            errorDetails = '';
        }
        
        CustomError customError = buildCustomError(ex);
        Error_Log__c errorLog = new Error_Log__c();
        errorLog.Direction__c = 'Inbound';
        errorLog.Source__c = 'Trakwise';
        errorLog.External_System__c = 'Trackwise';
        errorLog.Error_Description__c = String.join(customError.errorMsgList,',');
        errorLog.Message_Body__c = 'incomingRequest=' + reqJson + ', errorMsg=' + ex.getMessage() + ', :::STACK TRACE:::' + stackTraceStr + ', :::DETAILS:::' + errorDetails;
        insert errorLog;
    }
    
    private static void buildResponse(Exception ex, RestResponse restResp) {
        CustomError customError = buildCustomError(ex);
        restResp.statusCode = customError.errorCode;
        restResp.responseBody = blob.valueOf(JSON.serialize(customError));
    }
    
    private static CustomError buildCustomError(Exception ex) {
        CustomError customError;
        if (ex instanceof TWBizException) {
            TWBizException twbex = (TWBizException)ex;
            customError = new CustomError(twbex.errorCode, twbex.errorMsg);
        }
        else {
            customError = new CustomError(500, new List<String>{'Something went wrong. Please try again after sometime'});
        }
        return customError;
    }
    
    
    
    /**
     * ---------------------------------
     * Nested Classes
     * ---------------------------------
     */
    // --------------------------
    // CALL-IN REQUEST
    // --------------------------
    class TwAckRequest {
		String id;
		String sourceSystem;
		String caseNo;
		String status;
		String transactionID;
		String message;
	}
    
    
    // --------------------------
    // OAUTH GET-BEARER-TOKEN RESPONSE
    // --------------------------
    class BearerResponse {
		public string access_token;
	}
    
    
    // --------------------------
    // COMPOSITE API REQUEST
    // --------------------------
	class TWCompositeRequest {
		public Boolean allOrNone;
		public List<Record> records;
	}
	class Record {
        public Attributes attributes;
        public String TW_PR_Id_c;
        public String TW_PR_ID_Creation_date_c;
        public Id Id;
    }
    class Attributes {
        public String type;
    }

    
    // --------------------------
    // COMPOSITE API RESPONSE
    // --------------------------
	class TWCompositeResponse {
        public String id;
        public Boolean success;
        public Boolean created;
	}

    
    // --------------------------
    // EXCEPTIONS & ERRORS
    // --------------------------
    class TWBizException extends Exception {
        Integer errorCode;
        List<String> errorMsg;
        String errorStackTrace;
        String errorDetails;
        public TWBizException(Integer errorCode, List<String> errorMsg, String errorStackTrace, String errorDetails) {
            this.errorCode = errorCode;
            this.errorMsg = errorMsg;
            this.errorStackTrace = errorStackTrace;
            this.errorDetails = errorDetails;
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