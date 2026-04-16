/*===================================================================================
* Class :           WC_ProofOfPurchaseCallout
* Author :          Navdeep Pundeer
* Version :         1.0
* Description :     To get the Janrain response from ITAAP
* Created Date :    26 March 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  25 April 2025               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/

public without sharing class WC_ProofOfPurchaseCallout {
    
    public static string encodingScheme='UTF-8';
    
/*
 * @description : to get the access token
 * @return string
 */

    @AuraEnabled
    public static string getAccessToken(String email){
        try{
           WC_CalloutConfigurations__c apiDetails360Degree = WC_CalloutConfigurations__c.getInstance('360DegreeSearchToken');
        String token='';
        String basedURLForToken=apiDetails360Degree.Base_URL__c; 
        String endPointForToken=apiDetails360Degree.End_Point_URL__c;
        String endPointURLForToken=basedURLForToken+endPointForToken;
        String responseBody;
        HttpResponse resForToken=new HttpResponse();
        String client_Id=apiDetails360Degree.Client_Id__c;     
        String client_secret=apiDetails360Degree.Client_Secret__c; 
        String scope=apiDetails360Degree.Scope__c; 
        String grant_type=apiDetails360Degree.Grant_Type__c; 
        String requestBodyForToken=
            'client_Id='+EncodingUtil.urlEncode(client_Id,encodingScheme)+
            '&client_secret='+EncodingUtil.urlEncode(client_secret,encodingScheme)+
            '&scope='+EncodingUtil.urlEncode(scope,encodingScheme)+
            '&grant_type='+EncodingUtil.urlEncode(grant_type,encodingScheme);
        resForToken=httpCalloutMethod(requestBodyForToken,'GET',endPointURLForToken,apiDetails360Degree.Header_Content__c,email,'');
        if(resForToken.getStatusCode()==200){
            
            system.debug('callout enter');
            responseBody=resForToken.getBody();
            Map<String,String> responseMapForToken=new Map<String,String>();
            JSONParser parserForToken=JSON.createParser(responseBody);
            while(parserForToken.nextToken() !=null){
                if((parserForToken.getCurrentToken() ==JSONToken.FIELD_NAME)){
                    String fieldName=parserForToken.getText();
                    parserForToken.nextToken();
                    responseMapForToken.put(fieldName,parserForToken.getText());
                }
            }
            if(responseMapForToken != null && responseMapForToken.get('access_token') != null){
                token=responseMapForToken.get('access_token');
                system.debug('token===='+token);
            }
        }else if(resForToken.getStatusCode() !=200){
            token = String.valueOf(resForToken.getStatusCode()); // Added by Thanusha.
            responseBody=resForToken.getBody();  
            WC_ErrorLoggerClass.ErrorLog log=new WC_ErrorLoggerClass.ErrorLog();
            log.appName='WCMS';
            log.direction='Outbound';
            log.errorDescription='Error in WC_ProofOfPurchase - ' + responseBody;
            log.errorStatus='New';
            log.externalSystem='ITAAP -'+endPointURLForToken;
            log.messageBody=String.valueOf(resForToken.getStatusCode())+' - '+requestBodyForToken;
            log.opType='ITAAP';
            WC_ErrorLoggerClass.addErrorLog(log);
        }
        return token; 
        }
        catch(exception e){
            throw e;
        }
    }  
   
  /*
 * @description : callout Janrain system
 * @return HttpResponse
 */
    public static HttpResponse httpCalloutMethod(String requestBody, String requestMethod, String endPointURL, String headerContent, String correlation_Id, String accessToken){
        Http http=new Http();
        HttpRequest req=new HttpRequest();
        HttpResponse res=new HttpResponse();
        req.setEndpoint(endPointURL);
        req.setMethod(requestMethod);
        req.setTimeout(120000);
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        if(correlation_Id != null || correlation_Id != ''){
            req.setHeader('X-Correlation-ID',correlation_Id+ ' '+System.Now());
        }
        if(accessToken != null || accessToken != ''){
            req.setHeader('Authorization','Bearer '+accessToken+'');
        }
        req.setBody(requestBody);
        system.debug(requestBody);
        res = http.send(req);
        system.debug(res.getBody());
        system.debug(res.getStatusCode());
        if(res.getStatusCode() !=200){
            String responseBody=res.getBody();  
            system.debug('responseBody'+responseBody);
        }
        return res;
    }  
    
 /*
 * @description : callout Janrain system
 * @return HttpResponse
 */
    @AuraEnabled
    public static Map<String,List<Object>> getRecordValue(String email, String accessToken){
        Map<String,List<Object>> resultMap = new Map<String,List<Object>>();
        WC_Country_Config__mdt country = new WC_Country_Config__mdt();
        WC_CalloutConfigurations__c apiDetails360Degree2 = WC_CalloutConfigurations__c.getInstance('360DegreeSearchData');
        String endPointForData= apiDetails360Degree2.End_Point_URL__c;   
        String requestBody = '{"email": "' + email + '"}';
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endPointForData);
        req.setMethod('POST');
        req.setHeader('Content-Type', apiDetails360Degree2.Header_Content__c);
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setBody(requestBody);   
        Http http = new Http();
        HttpResponse res = http.send(req);
         if (res.getStatusCode() == 200) {
           system.debug(res.getBody());  
             WC_ProofOfPurchaseCalloutWrapper wrapper = (WC_ProofOfPurchaseCalloutWrapper) JSON.deserialize(res.getBody(),WC_ProofOfPurchaseCalloutWrapper.class);
             if(wrapper.consumer.preferredLanguage !=''){
                 country = [select id, toLabel(WC_Language__c) from WC_Country_Config__mdt where WC_Language__c=:wrapper.consumer.preferredLanguage Limit 1];
             }
             ConsumerWrapper conDetails = new ConsumerWrapper();
			 List<ConsumerWrapper> conWrapper =  new List<ConsumerWrapper>();             
             	 conDetails.name = wrapper.consumer.givenName + ' ' + wrapper.consumer.middleName + ' ' + wrapper.consumer.familyName;
             	 conDetails.emailAdd = wrapper.consumer.email;
             	 conDetails.mobilePh = wrapper.consumer.contactpoint[1].value;
                 conDetails.homePh = wrapper.consumer.contactpoint[2].value;    
                 conDetails.language = country.WC_Language__c;                 
                 conDetails.source = 'Janrain';
                 conDetails.emailOPT = wrapper.consumer.receiveMarketingEmail;
             	//Added By Nithin
                 conDetails.uuid = wrapper.consumer.uuid;
                 conDetails.AddressId = wrapper.consumer.address[0].AddressId;
                 conDetails.streetAdressLine1 = wrapper.consumer.address[0].streetAdressLine1;
                 conDetails.streetAdressLine2 = wrapper.consumer.address[0].streetAdressLine2;
                 conDetails.streetAdressLine3 = wrapper.consumer.address[0].streetAdressLine3;                 
                 conDetails.houseNo = wrapper.consumer.address[0].houseNo;
                 conDetails.region = wrapper.consumer.address[0].region;
                 conDetails.country = wrapper.consumer.address[0].country;
                 conDetails.poBox = wrapper.consumer.address[0].poBox;
                 conDetails.city = wrapper.consumer.address[0].city;
             	 conDetails.givenName = wrapper.consumer.givenName;
                 conDetails.familyName = wrapper.consumer.familyName;
                 conDetails.middleName = wrapper.consumer.middleName;
                 conDetails.POBoxPostalCode = wrapper.consumer.address[0].POBoxPostalCode;
                 conDetails.type = wrapper.consumer.address[0].type;
             	//End
                 conDetails.address = wrapper.consumer.address[0].streetAdressLine1 + ', ' + wrapper.consumer.address[0].streetAdressLine2
                     + ', ' + wrapper.consumer.address[0].streetAdressLine3 + '\n' + wrapper.consumer.address[0].houseNo
                     + ', ' + wrapper.consumer.address[0].city
                     + ', '  + wrapper.consumer.address[0].region
             		 + ', ' + wrapper.consumer.address[0].POBoxPostalCode
                     + ', ' + wrapper.consumer.address[0].country;  
                            
          
             
             conWrapper.add(conDetails);
             resultMap.put('Consumer',conWrapper);
             
             List<AssetWrapper> popResult = new List<AssetWrapper>();
             if(wrapper.assets.asset.size() > 0){
                 for(integer i = 0; i<wrapper.assets.asset.size();i++){                 
                 AssetWrapper pop = new AssetWrapper();
                 pop.contractNumber = wrapper.assets.asset[i].contractNumber;
                 pop.lastSolicitDate = wrapper.assets.asset[i].lastSolicitDate;
                 pop.productModelNumber = wrapper.assets.asset[i].productModelNumber;
                 pop.productSerialNumber = wrapper.assets.asset[i].productSerialNumber;
                 pop.purchaseDate = wrapper.assets.asset[i].purchaseDate;
                 pop.registrationDate = wrapper.assets.asset[i].registrationDate;
                 //Added by Nithin 
                 pop.uuid = wrapper.assets.asset[i].uuid;
                 pop.productCatalogLocaleId = wrapper.assets.asset[i].productCatalogLocaleId;
                 pop.extendedWarranty = wrapper.assets.asset[i].extendedWarranty;
                 pop.warrantyInMonths = wrapper.assets.asset[i].warrantyInMonths;
				 //End
                 if(wrapper.assets.asset[i].documents.document.size()>0){
                     pop.url = wrapper.assets.asset[i].documents.document[0].url;
                 }
                 popResult.add(pop);
               }
             }
             
             resultMap.put('AssetDetails',popResult);
             return resultMap;
        		
       } else {
           throw new AuraHandledException('Error making callout: ' + res.getBody());
       }
   }
 
    Public class AssetWrapper {
        
        @AuraEnabled public String contractNumber;
        @AuraEnabled public String lastSolicitDate;
        @AuraEnabled public String productModelNumber;	
        @AuraEnabled public String productSerialNumber;
        @AuraEnabled public String purchaseDate;
        @AuraEnabled public String registrationDate;	
        @AuraEnabled public String url; 
        //Added by Nithin
        @AuraEnabled public String uuid;
        @AuraEnabled public String productCatalogLocaleId;
        @AuraEnabled public boolean extendedWarranty;
        @AuraEnabled public Integer warrantyInMonths;
        
    }
     Public class ConsumerWrapper {
        @AuraEnabled public String name;
        @AuraEnabled public String language;
        @AuraEnabled public String emailAdd;
        @AuraEnabled public String homePh;
        @AuraEnabled public String mobilePh;
        @AuraEnabled public String source;
        @AuraEnabled public Boolean emailOPT;
        @AuraEnabled public String address;
        //Added by nithin
        @AuraEnabled public String uuid; 
        @AuraEnabled public String AddressId;	
		@AuraEnabled public String streetAdressLine1;	
		@AuraEnabled public String streetAdressLine2;	
		@AuraEnabled public String streetAdressLine3;	
		@AuraEnabled public String houseNo;	
		@AuraEnabled public String region;	
		@AuraEnabled public String country;	
		@AuraEnabled public String poBox;	
		@AuraEnabled public String city;
        @AuraEnabled public String givenName;
        @AuraEnabled public String familyName;
        @AuraEnabled public String middleName;
		@AuraEnabled public String POBoxPostalCode;	
		@AuraEnabled public String type;	
    }
    
 /*
 * @description : used for fetching the labels for translation
 * @return : map<string,object>
 */
    @AuraEnabled(Cacheable=true)
    public static map<string,object> getFieldLabel(){
        map<string,object> fieldLabelMap= new Map<string,object>();
        try{
            map<String,object> mapButtonTranslation = WC_CommunityUtility.getPicklistTranslations('WC_News__c','WC_Buttons__c',new List<String>{'Search'});
            map<String,object> mapSectionTranslation = WC_CommunityUtility.getPicklistTranslations('WC_News__c','WC_Section_Names__c',
                                                       new List<String>{'RD','Email','EE','SR','SF','Download','PM','SN','PD','CN','WED','POP','NPF',
                                                            			'ESPA','Name','Email','Mobile phone','Address','Home phone','Language',
                                                           				'Permission granted','Source','CInfo','AInfo','NonRegisteredEmail','Sdown'});
            fieldLabelMap.putAll(mapButtonTranslation);
        	fieldLabelMap.putAll(mapSectionTranslation);
        }
        catch(Exception ex){
            System.debug('ex--'+ex.getMessage());
        }
        return fieldLabelMap;
    }
    
}