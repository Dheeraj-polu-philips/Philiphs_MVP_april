/**
    * @File Name : WC_JanRainDataForContractNo.cls
    * @description : Method to makes a webservice call to get the Consumer Data as well as the products data
                     from Janrain system. 
    * @Author : Thanusha Malave
    * @Last Modified By : Thanusha Malave
    * @Last Modified On : March 5, 2025
    * @Modification Log :
    *==============================================================================
    * Ver | Date | Author | Modification
    *==============================================================================
    * 1.0 | March 4, 2025 |   | Initial Version
**/

public class WC_JanRainDataForContractNo {
    
    private static String janrainURL;
    private static String janrainclientId; 
    private static String janrainclientsecret;
    public  static WC_JanrainProductDataWrapper consumerProductsList;
    
    /**
    * @description Method to makes a webservice call to get the Consumer Data as well as the products data
                       from Janrain system. 
    * @param String contractNo, String productId
    * @param WC_JanrainProductDataWrapper
    */
    
    public static WC_JanrainProductDataWrapper makeHttpCallout(String contractNo, String productId) {
        
        String token = '';
        B2C_JanRainSetting__c janrainsetting = B2C_JanRainSetting__c.getValues('JanRainSettingWithContractNo');
        janrainURL = janrainsetting.B2C_URL__c;
        janrainclientId = janrainsetting.B2C_ID__c;
        janrainclientsecret = janrainsetting.B2C_Secret__c;
        String strScope = janrainsetting.WC_Scope__c; // Added for the Story 3865746
        String requestBodyForToken = 
            'grant_type=client_credentials&client_id=' + janrainclientId + // Send client_id here
            '&client_secret=' + janrainclientsecret+ // Send client_secret here
            '&scope='+strScope; // Added for the Story 3865746
        token = httpCalloutMethod(requestBodyForToken, 'POST', janrainURL, '', ''); // Use POST method
        if(token != null){
            consumerProductsList = getJanrainResponse(token,contractNo, productId);
        }
        return consumerProductsList; 
    }
    
    /**
    * @description Method to makes a webservice call to get the Consumer Data as well as the products data
                       from Janrain system. 
    * @param String requestBody, String requestMethod, String endPointURL, String correlationId, String accessToken
    * @param String
    */
    
    public static String httpCalloutMethod(String requestBody, String requestMethod, String endPointURL, String correlationId, String accessToken) {
        
        String token = '';
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        try {
            req.setEndpoint(endPointURL);
            req.setMethod(requestMethod);
            req.setTimeout(120000);
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded'); // Required for form data
            req.setBody(requestBody);
            res = http.send(req);
            if(res.getStatusCode() == 200) {
                Map<String, Object> tokenRes = (Map<String, Object>)JSON.deserializeUntyped(res.getBody());
                token = (String) tokenRes.get('access_token');
                return token;
            }else{
                WC_APILogging_Utility.apilog(requestBody,res.getBody(),null,'',res.getStatusCode(),'JanrainForContractNo',''); // Added for the Story 3865746
                return null;
            }
        }catch(Exception ex){
            WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_JanRainDataForContractNo',ex,'JanrainForContractNo',null,'JanrainForContractNo'); // Added for the Story 3865746
        }
        return token;        
    }
    
    /**
    * @description Method to webservice call to get the Product Data from Janrain system. 
    * @param String token,String contractNo, String productId
    * @param WC_JanrainProductDataWrapper
    */
    
    private Static WC_JanrainProductDataWrapper getJanrainResponse(String token,String contractNo, String productId) {
        
        B2C_JanRainSetting__c janrainsetting = B2C_JanRainSetting__c.getValues('JanRainSettingWithContractNo');
        String endPointURLForJanrain = janrainsetting.B2C_JanrainURLProductData__c + '&queryAttributeValue='+contractNo
            +'&productId='+productId;
        String strAPIKey = janrainsetting.WC_Api_Key__c; // Added for the Story 3865746
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endPointURLForJanrain);
        req.setMethod('GET');
        req.setHeader('Api-Version', '1');
        req.setHeader('Api-Key', strAPIKey ); // Added for the Story 3865746
        req.setHeader('Authorization', 'Bearer ' + token);
        Http http = new Http();
        HttpResponse res = http.send(req);
        consumerProductsList = new WC_JanrainProductDataWrapper();
        String strMsg = 'Message : JanRain Call out '; // Added for the Story 3865746
        if(res.getStatusCode() == 200) {
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            List<Object> productRegistrations = (List<Object>) responseMap.get('productRegistrations');
            Boolean bolDetailsAvailable = False; // Added for the Bug 3874514
            strMsg += ' Success'; // Added for the Story 3865746
            for (Object productRegistrationObj : productRegistrations) {
                bolDetailsAvailable = True; // Added for the Bug 3874514
                Map<String, Object> productRegistration = (Map<String, Object>) productRegistrationObj;
                Map<String, Object> productData = (Map<String, Object>) productRegistration.get('data');
                Map<String, Object> attributes = (Map<String, Object>) productData.get('attributes');
                Boolean warrantyIsExpired = (Boolean) attributes.get('warrantyIsExpired');
                String extendedWarrantyExpires = (String) attributes.get('extendedWarrantyExpires');
                //strMsg += ' Success'; // Added for the Story 3865746
                if(attributes.get('userUuid')!=null){
                    consumerProductsList.userUuid = (String) attributes.get('userUuid');
                }
                if(attributes.get('productId')!=null){
                    consumerProductsList.productId = (String) attributes.get('productId');
                }
                if(attributes.get('purchased')!=null){
                    consumerProductsList.purchased = (String) attributes.get('purchased');
                }
                if(attributes.get('contractNumber')!=null){
                    consumerProductsList.contractNumber = (String) attributes.get('contractNumber');
                }
                if(attributes.get('registrationDate')!=null){
                    consumerProductsList.registrationDate = (String) attributes.get('registrationDate');
                }
                if(attributes.get('extendedWarrantyMonths')!=null){
                    consumerProductsList.extendedWarrantyMonths = (Integer) attributes.get('extendedWarrantyMonths');
                }
                if(attributes.get('lastSolicitDate')!=null){
                    consumerProductsList.lastSolicitDate = (String) attributes.get('lastSolicitDate');
                }
                if(attributes.get('warrantyIsExpired')!=null){
                    consumerProductsList.warrantyIsExpired = (Boolean) attributes.get('warrantyIsExpired');
                }
                if(attributes.get('extendedWarrantyExpires')!=null){
                    consumerProductsList.extendedWarrantyExpires = (String) attributes.get('extendedWarrantyExpires');
                }
                consumerProductsList.statusDetails = 'Success'; // Added for the Bug 3874514
            }
            if(bolDetailsAvailable == False){
                consumerProductsList.statusDetails = 'No Data'; // Added for the Bug 3874514
            }
            WC_APILogging_Utility.apilog(String.ValueOf(req),strMsg+'\n Status Code : '+res.getStatusCode()+'\n Response : '+res.getBody(),null,'',res.getStatusCode(),'JanrainForContractNo',''); // Added for the Story 3865746
        }
        else{
            consumerProductsList.statusDetails = 'Error'; // Added for the Bug 3874514
            strMsg += ' Error'; // Added for the Story 3865746
            WC_APILogging_Utility.apilog(String.ValueOf(req),strMsg+'\n Status Code : '+res.getStatusCode()+'\n Response : '+res.getBody(),null,'',res.getStatusCode(),'JanrainForContractNo',''); // Added for the Story 3865746
        }
        return consumerProductsList;
    }

}