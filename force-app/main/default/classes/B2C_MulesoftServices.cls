/**
@Classname :      B2C_MulesoftServices
@Description :    This class is written for web service call to Mulesoft.
					CDM : Canonical data model (Mulesoft)
					
@Author:           Anup Kulkarni
@Modified by:      Anup Kulkarni
@modified on:    29-Nov-@021
**/

public class B2C_MulesoftServices {
    
    public static final string CREATE_UPDATE_ORDER = 'create_update_work_order';//case sensetive ,should be in sync with B2C_Mulesoft_Setting__mdt
    public static final string REPLACE_ORDER = 'replace_work_order';//case sensetive ,should be in sync with B2C_Mulesoft_Setting__mdt
    public static Map<String, B2C_Mulesoft_Setting__mdt> mapMulesoftSetting = B2C_Mulesoft_Setting__mdt.getAll();//all integration related details
    
    public enum OrderType {
        CREATE_ORDER, REPLACE_ORDER
    }
    
    public class BearerResponse{
        public string code;
        public string access_token;
    }
    
    public static BearerResponse getBearerToken(string orderType){
        try{
            System.debug('B2C_MulesoftServices.getBearerToken_started');
            //Get all Mulesoft Integration details
            String access_token_url     = mapMulesoftSetting.get('access_token_url').Value__c; //common for repair and replace order
            String client_id            = mapMulesoftSetting.get(orderType + '_client_id').Value__c;
            String client_secret        = mapMulesoftSetting.get(orderType + '_client_secret').Value__c;
            String scope                = mapMulesoftSetting.get(orderType + '_scope').Value__c;
            
            BearerResponse r = new BearerResponse();
        	HttpRequest request = new HttpRequest(); 
            request.setEndpoint(access_token_url);
        	request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        	String body =   'grant_type=client_credentials'+
        	                '&client_id='       + EncodingUtil.urlEncode(client_id,'UTF-8') +
        	                '&client_secret='   + EncodingUtil.urlEncode(client_secret,'UTF-8') +
        	                '&scope='           + EncodingUtil.urlEncode(scope,'UTF-8');
            request.setBody(body);
        	request.setMethod('POST');
        	Http http = new Http();
        	HTTPResponse response = http.send(request);
        	
        	if (response.getStatusCode() == 200) {
                Map<String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            	r.access_token = String.valueOf(results.get('access_token'));	
            	r.code = '200';
        	}
        	else{
            	r.code = String.valueOf(response.getStatusCode());
            	r.access_token = response.getStatus();
        	}
        	return r;
        }Catch(Exception ex){
            System.debug('B2C_MulesoftServices.getBearerToken_ended_exception');
            captureErrorLog.logError('', ex.getStackTraceString(), String.valueOf(ex.getLineNumber()), '', '', 'Salesforce');
            throw ex;
        }
    }
    
    public boolean createWorkOrderInformation(B2C_XC3Repairorder2shopsMmXC3Repairorder.WorkOrderWrapperObject workOrderInformation) {
        try {
            //convert DSDF to CDM format
            B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft WorkOrderInformation_MS = B2C_Map_DSDF_CDM_Mulesoft.ConvertDSDFtoCDM(workOrderInformation,null);//second parmeter for Replace order-XC4
            //Object WorkOrderInformation_MS =B2C_Map_DSDF_CDM_Mulesoft.ConvertDSDFtoCDM(workOrderInformation, 'CREATE_ORDER'); 
            
            //Creates json and this function replaces Reserve keyowrd in json.eg 'case' => 'case_x'
            //2779983
            String strBody;
			Boolean isSuccess; 
            if(WorkOrderInformation_MS != null){
                strBody = B2C_Map_DSDF_CDM_Mulesoft.replaceReserveKeywordsInJSON(JSON.serializepretty(WorkOrderInformation_MS,true),true);
            }
            //String str = JSON.serializepretty(WorkOrderInformation_Ms );
            //System.debug('WorkOrderInformation_after_removing_null - ' + strBody);
            //String XCorrelationID = getXCorrelationID(workOrderInformation);//get XCorrelationID to be sent in reapir header WO160-0028237919-NA-ORU-I12-2436218
            
            list<String> WOdeatails = new list<string>{ workOrderInformation.mainDataIncidentNumberWorkshop , workOrderInformation.mainDataIncidentNumberCall , workOrderInformation.mainDataBatchDocumenttype};
                
                //2779983
                if(strBody != ''){
                	isSuccess = mulesoftCallout(strBody, CREATE_UPDATE_ORDER, WOdeatails);
                }
            return isSuccess;
        }
        catch(exception ex) {
            captureErrorLog.logError('', ex.getStackTraceString(), String.valueOf(ex.getLineNumber()), '', '', 'Salesforce');
            throw ex;
        }
    } 
    
    public boolean updateWorkOrderInformation(B2C_XC3Repairorder2shopsMmXC3Repairorder.WorkOrderWrapperObject workOrderInformation) {
        return createWorkOrderInformation(workOrderInformation);
    }
    
    public boolean createRepOrdersInfo(B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject replacementOrderInformation) {
        try {
            B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft replacementOrderInformation_MS = B2C_Map_DSDF_CDM_Mulesoft.ConvertDSDFtoCDM(null,replacementOrderInformation);
            //Creates json and this function replaces Reserve keyowrd in json.eg 'case' => 'case_x'
            String strBody = B2C_Map_DSDF_CDM_Mulesoft.replaceReserveKeywordsInJSON(JSON.serializepretty(replacementOrderInformation_MS,true),true);            
            //String str = JSON.serializepretty(WorkOrderInformation_Ms );
            list<String> WOdeatails = new list<string>{ replacementOrderInformation.mainDataIncidentNumberWorkshop , replacementOrderInformation.mainDataIncidentNumberCall , replacementOrderInformation.mainDataBatchDocumenttype};
            boolean isSuccess = mulesoftCallout(strBody, REPLACE_ORDER,WOdeatails);
            return isSuccess;
        }
        catch(exception ex) {
            captureErrorLog.logError('', ex.getStackTraceString(), String.valueOf(ex.getLineNumber()), '', '', 'Salesforce');
            throw ex;
        }
    }
    
    public boolean mulesoftCallout(String strBody, String orderType,list<String> WOdeatails) {
        String endpointURL, client_id, client_secret;
        boolean isSuccess;
        
        endpointURL = mapMulesoftSetting.get(orderType + '_url').Value__c;
        HTTPResponse res;
        Exception ex;
        try {
            BearerResponse BearerResponse = B2C_MulesoftServices.getBearerToken(orderType);//get access token
            if(BearerResponse != Null && String.isNotEmpty(BearerResponse.code) && BearerResponse.code=='200' && String.isNotEmpty(BearerResponse.access_token)){   //Null Check Added by Rohit
                //Blob blobKey = crypto.generateAesKey(128);
                //String randomUniqueKey = EncodingUtil.convertToHex(blobKey);//generate random unique key to be sent as header for repair Order
                //Send New Workorder information to Mulesoft
                HttpRequest req = new HttpRequest();
                req.setEndpoint(endpointURL);
                req.setMethod('POST');
                req.setHeader('Content-Length', '0');
                req.setHeader('Content-Type', 'application/json');
                //req.setHeader('client_id', client_id);
                //req.setHeader('client_secret', client_secret);
                req.setHeader('Authorization', 'Bearer ' + BearerResponse.access_token);
                /*if(orderType == CREATE_UPDATE_ORDER){//only for repair
List<String> ListXCorrelationID = XCorrelationID.split('-'); //WO160-0028237919-NA-ORU-I12-2436218
string   ClaimerID = ListXCorrelationID[ListXCorrelationID.size()-1];//get last element claimer id

req.setHeader('X-Correlation-ID', XCorrelationID);
req.setHeader('capabilityConsumerTimestamp', DateTime.now().format('yyyy-MM-dd\'T\'hh:mm:ss.SSS\'Z\''));
req.setHeader('CapabilityConsumer', ClaimerID);
system.debug('CapabilityConsumer:' + ClaimerID );
}*/
                req.setTimeout(120000);
                req.setBody(strBody);
                System.debug('Req--' + req);
                Http http = new Http();                
                res = http.send(req);                
                if (res.getStatusCode()==201) {
                    isSuccess = true;                    
                }else{
                    logError(res, null,strBody ,WOdeatails);
                    isSuccess = false;
                } 
            }
        }
        catch (Exception e) {
            ex = e;
            logError(null, ex,strBody ,WOdeatails);
            //TODO error log
        }
        return isSuccess;    	
    }
    
    public void logError(HTTPResponse res, Exception ex,string strBody, list<String> WOdeatails) {
        Error_Log__c errorLog = new Error_Log__c ();
        errorLog.Direction__c = 'Outbound';
        errorLog.Error_Description__c = (res!=null ? res.getBody()+'..'+res.getStatusCode() : ex.getStackTraceString() + '..'+ ex.getMessage());
        errorLog.Message_Body__c = strBody;
        errorLog.External_ID__c         = WOdeatails[0] ;//WorkOrderInformation.mainDataIncidentNumberWorkshop;
        errorLog.Internal_ID__c         = WOdeatails[1] ;//WorkOrderInformation.mainDataIncidentNumberCall;
        errorLog.Operation_Type__c      = WOdeatails[2] ;//WorkOrderInformation.mainDataBatchDocumenttype;
        errorLog.External_System__c     = 'MULESOFT';
    		if(errorLog.Internal_ID__c != Null)
           {
             List<Case> CaseList = [Select Id,AccountId,AssetId from case where CaseNumber =: errorLog.Internal_ID__c];
             if(caselist.size()>0)
             {
               //erroralias.Related_Record_Id__c=CaseList[0].Id;
               String fullRecordURL = URL.getOrgDomainUrl().toExternalForm() + '/' + CaseList[0].id;
               errorLog.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
             }
           }
        insert errorLog;        
    }
    
    /*public boolean mulesoftCalloutBasicAuth(String strBody) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://dev.api.it.philips.com/philips-replacement-order-api/api/replacementorder');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', 'Basic cGhsUmVwT3JkQDAyMTIyMDIxOlBhc3NfMDIxMjIwMjE=');
        req.setTimeout(120000);
        req.setBody(strBody);
        System.debug('Req--' + req);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        System.debug('Response is ' + res.getStatusCode());
        System.debug('Response Body is ' + res.getBody());
        
        if (res.getStatusCode()==201) { //if successfully created
        	return true;
        }
        else {
            return false;
        }
    }
    */
    //function to create XCorrelationID sent to be in header for repair order
    public static String getXCorrelationID(Map <String, Object> workOrderInformationMap) {
        String XCorrelationID = '';
        try{
            String mainDataIncidentNumberManufacturer = 'NA';//deafult value
            String mainDataIncidentNumberWorkshop = 'NA';
            String mainDataBatchDocumenttype = 'NA';
            String statusDataState = 'NA';
            String workshopAddressDataIdentificationNumber = 'NA';
            
            if( workOrderInformationMap.containsKey('mainDataIncidentNumberManufacturer') ){
                mainDataIncidentNumberManufacturer = string.valueOf(workOrderInformationMap.get('mainDataIncidentNumberManufacturer'));
            }
            
            if( workOrderInformationMap.containsKey('mainDataIncidentNumberWorkshop') ){
                mainDataIncidentNumberWorkshop = string.valueOf(workOrderInformationMap.get('mainDataIncidentNumberWorkshop'));
            }
            
            if( workOrderInformationMap.containsKey('mainDataBatchDocumenttype') ){
                mainDataBatchDocumenttype = string.valueOf(workOrderInformationMap.get('mainDataBatchDocumenttype'));
            }
            
            if( workOrderInformationMap.containsKey('statusDataState') ){
                statusDataState = string.valueOf(workOrderInformationMap.get('statusDataState'));
            }
            
            if( workOrderInformationMap.containsKey('workshopAddressDataIdentificationNumber') ){
                workshopAddressDataIdentificationNumber = string.valueOf(workOrderInformationMap.get('workshopAddressDataIdentificationNumber'));
            }
            XCorrelationID = mainDataIncidentNumberManufacturer + '-' +
                mainDataIncidentNumberWorkshop     + '-' +
                mainDataBatchDocumenttype          + '-' +
                statusDataState  				   + '-' +
                workshopAddressDataIdentificationNumber  ;
            return XCorrelationID; 
        }
        catch(exception ex) {
            captureErrorLog.logError('', ex.getStackTraceString(), String.valueOf(ex.getLineNumber()), '', '', 'Salesforce');
        }
        return XCorrelationID;
    }
}