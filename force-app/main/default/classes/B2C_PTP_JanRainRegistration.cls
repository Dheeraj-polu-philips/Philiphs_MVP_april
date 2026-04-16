/**
  * @Classname : B2C_PTP_JanRainRegistration
  * @Description : This class is used as a controller for Registration Lightning component
                   Used to create a janrain user and based on the response inser/update the Person account
  * @Author: Aarti
  * @Last Modified By : Anshuman Pratap Singh ((US3361046) ST Issues Implementation)
  * @Last Modified By : Mehaboob Arshiya (ST Issues and Code Coverage)
  */
public without sharing Class B2C_PTP_JanRainRegistration
{

  /**
  * @Description : This method is used to get parameters from Janrain registration flow,
  *                process the parameters and cretae janrain account using register_native_traditional method
  *                on success janrain gives uuid in response, based on the uuid insert/update the salesforce account 
  *                and update the Product interests in Janrain using entity.update method.
  * @Params      : Account acc : Account object instance tied to Registration form
  * @Params      : String salutationVal : Salutation/Gender value
  * @Params      : String passwordField : Password value
  * @Params      : String cnfpasswordField : Confirm Password value
  * @Params      : String selectedProductTypes : String value of all selected product interests
  * @Params      : String strLocale : Locale name
  * @Params      : String strLanguage
  * @Params      : String permGranted : value for opt in checkbox
  * @Author: Aarti
  */ 
  @AuraEnabled
  Public Static String getParameters(Account acc, 
                                      String salutationVal, 
                                      String passwordField, 
                                      String cnfpasswordField, 
                                      String selectedProductTypes,
                                      String strLocale,
                                      String strLanguage,
                                      String permGranted){    
    String returnStaus;
    try{
        System.debug('getParameters');
        String strClientId;
        String strRedirectURI;
        String strFlowVersion;
        String strEndPoint;
        String strCountryCode;
        String strCatalogLocaleItem;
        String accLocale;
        String strOwnerId; 
        String strUUID;       
        accLocale = strLocale;
        String strDirectAccessClientId;
        String strDirectAccessClientSecret;
        String strUpdateEntityEndPoint;
        if(strLocale != null){
            strCatalogLocaleItem = strLocale+'_CONSUMER';
            strLocale = strLocale.replace('_','-');
            if(strLocale.contains('-'))
                if(strLocale == 'ar-RW')
                {
                strCountryCode = 'SA';
                }
                else
                {
                strCountryCode = strLocale.substringAfter('-');
                }
        }else{
            strCatalogLocaleItem = 'en_US_CONSUMER';
            strLocale = 'en-US';
            strCountryCode = 'US';
        }
        //fetch jan rain custom setting
        List<B2C_JanRainSetting__c> listJanRainSetting = B2C_JanRainSetting__c.getall().values();
        if(listJanRainSetting != null && listJanRainSetting.size() > 0 && listJanRainSetting[0] != null){
            strClientId = listJanRainSetting[0].B2C_PTP_Registration_ClientId__c;
            strFlowVersion = listJanRainSetting[0].B2C_PTP_Registration_FlowVersion__c;
            strEndPoint = listJanRainSetting[0].B2C_PTP_Registration_EndPoint__c;
            system.debug('***listJanRainSetting[0].B2C_PTP_Registration_IntUser__c:'+listJanRainSetting[0].B2C_PTP_Registration_IntUser__c);
            strOwnerId = listJanRainSetting[0].B2C_PTP_Registration_IntUser__c;
            strDirectAccessClientId = listJanRainSetting[0].B2C_PTP_DirectAccessClientId__c;
            strDirectAccessClientSecret = listJanRainSetting[0].B2C_PTP_DirectAccessClientSecret__c;
            strUpdateEntityEndPoint = listJanRainSetting[0].B2C_PTP_RegistrationUpdateEntity__c;
        }
                
        B2C_PTP_Community_URL__c commurl =B2C_PTP_Community_URL__c.getInstance();
        /* Description: Setting langauge code for en_SA
           US: US292967
           Author: Rahul Sharma
           */
         
        if(accLocale== 'en_SA')
        {
        strRedirectURI = commurl.B2C_PTP_Community_URL_Address__c+'?language='+'cy'+'&locale='+accLocale;
        }
        if(accLocale== 'en_AE')
        {
        strRedirectURI = commurl.B2C_PTP_Community_URL_Address__c+'?language='+'cy'+'&locale='+accLocale;
        }
        if(accLocale== 'en_KE')
        {
        strRedirectURI = commurl.B2C_PTP_Community_URL_Address__c+'?language='+'zu'+'&locale='+accLocale;   
        }
        if(accLocale== 'en_EG')
        {
        strRedirectURI = commurl.B2C_PTP_Community_URL_Address__c+'?language='+'xh'+'&locale='+accLocale;   
        }
        else
        {
        strRedirectURI = commurl.B2C_PTP_Community_URL_Address__c+'?language='+strLanguage+'&locale='+accLocale;
        }
        Http h = new Http();    
        HttpRequest req = new HttpRequest();
        
        //prepare JSON for method callout
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        //client_id
        gen.writeStringField('client_id',strClientId);
        //locale
        gen.writeStringField('locale',strLocale);
        //flow
        gen.writeStringField('flow','signIn');
        //flow_version
        gen.writeStringField('flow_version',strFlowVersion);    
        //redirect_uri
        gen.writeStringField('redirect_uri',strRedirectURI);
        //response_type
        gen.writeStringField('response_type','code');
        //form
        gen.writeStringField('form','registrationFormBlank');
        //emailAddress
        gen.writeStringField('traditionalRegistration_emailAddressBlank',acc.PersonEmail);
        //newPassword
        gen.writeStringField('traditionalRegistration_passwordBlank',passwordField);
        //newPasswordConfirm
        gen.writeStringField('traditionalRegistration_passwordConfirmBlank',cnfpasswordField);
        //lastName
        gen.writeStringField('registration_lastName',acc.LastName);
        //firstName
        gen.writeStringField('registration_firstName',acc.FirstName);
        
        gen.writeStringField('catalogLocaleItem',strCatalogLocaleItem);
        system.debug('****permGranted:'+permGranted );
        if(permGranted == 'Opt In'){
            gen.writeStringField('informationOptIn','true');
        }
        //displayName
        gen.writeStringField('displayName',acc.FirstName+acc.LastName);
        //registration_salutation
        if(salutationVal == 'Male'){
            gen.writeStringField('registration_salutation','Male');
        }else{
            gen.writeStringField('registration_salutation','Female');
        }
        gen.writeStringField('country',strCountryCode);        
        gen.writeEndObject();
                
        String strBody = gen.getAsString();
        
        req.setHeader('Content-Type', 'application/json');
        req.setEndpoint(strEndPoint);
        req.setMethod('POST');
        req.setTimeout(50000);
        req.setBody(strBody);
        system.debug('***strBody :'+strBody );
        system.debug('***req:'+req);
        HttpResponse res = h.send(req);
        system.debug('***Response'+res.getBody());
        String strResponse = res.getBody();
        
        
        B2C_PTP_ResponseWrapper responseWrapperObj = (B2C_PTP_ResponseWrapper)JSON.deserialize(strResponse,B2C_PTP_ResponseWrapper.class);
        system.debug('****responseWrapperObj :'+responseWrapperObj );
        Account accalias = new Account();
        
        if(responseWrapperObj != null){
            if(responseWrapperObj.stat == 'ok'){
                returnStaus = System.Label.B2C_PTP_RegistrationSuccessful;
                if(responseWrapperObj.CaptureUser != null 
                    && responseWrapperObj.CaptureUser.uuid != null){
                    system.debug('****responseWrapperObj.CaptureUser:'+responseWrapperObj.CaptureUser.uuid);
                    strUUID = responseWrapperObj.CaptureUser.uuid;
                    //update.entity consumerInterests
                    List<ValueWrapper> listValueWrapper = new List<ValueWrapper>();
                    Http httpObj = new Http();    
                    HttpRequest reqObj = new HttpRequest();                  
                   
                    //prepare value
                    system.debug('***selectedProductTypes:'+selectedProductTypes);
                    if(String.isNotEmpty(selectedProductTypes)){
                        system.debug('***selectedProductTypes 1:'+selectedProductTypes);
                        String[] interestsArray = selectedProductTypes.split(';');
                        if(interestsArray.size() > 0){
                            for(Integer i=0; i<interestsArray.size(); i++){
                                listValueWrapper.add(new ValueWrapper(interestsArray[i], i));
                            }
                        }                       
                        
                    }
                    system.debug('***listValueWrapper :'+listValueWrapper);
                    system.debug('***listValueWrapper serialize:'+JSON.serialize(listValueWrapper));
                    //prepare request body
                    reqObj.setHeader('Content-Type', 'application/json');
                    String strValues = JSON.serialize(listValueWrapper);
                    strValues = strValues.replaceAll('"','%22').replaceAll(' ','%20');
                    String strEndPointURL = strUpdateEntityEndPoint+'?type_name=user&client_id='+strDirectAccessClientId+'&client_secret='+strDirectAccessClientSecret+'&attribute_name=consumerInterests&uuid='+strUUID+'&value='+strValues;
                    
                    reqObj.setEndpoint(strEndPointURL);
                    reqObj.setMethod('POST');
                    reqObj.setTimeout(50000);
                    HttpResponse responseVal = httpObj.send(reqObj);
                    system.debug('**responseVal :'+responseVal.getBody() );
                    
                    //code changes for US230542 : to check whether the Person account present with the same Email
                    //if found update the UUID and rest fields, if not found create an account
                    accalias.FirstName=acc.FirstName;
                    accalias.LastName=acc.LastName;
                    accalias.personemail=acc.PersonEmail;
                    accalias.UUID__c=responseWrapperObj.CaptureUser.uuid;
                    accalias.BillingCountryCode=strCountryCode;
                    accalias.Permission_Granted__c=permGranted;
                    accalias.Gender__c=salutationVal;
                    accalias.Permission_Granted__c=permGranted;
                    accalias.Type_of_products__c = selectedProductTypes;
                    accalias.Locale__c = accLocale ;
                    system.debug(strOwnerId);
                    accalias.OwnerId = strOwnerId;
                    accalias.BillingCountryCode = strCountryCode ;
                    accalias.PersonMailingCountryCode  = strCountryCode;
                    accalias.ShippingCountryCode = strCountryCode;
                    Id devRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
                     //check FLEKey for person account
                    String strFName = acc.FirstName.trim();
                    strFName = strFName.replaceAll( '\\s+', '');
                    String strLName = acc.LastName.trim();
                    strLName = strLName.replaceAll( '\\s+', '');
                    String  selectedEmail = acc.PersonEmail.trim();
                    String strFLEKey = strFName + strLName + selectedEmail;
                    system.debug('***strFLEKey :'+strFLEKey.remove(' '));
                    Account accObj = B2C_PTP_JanRainRegistration.getValidAccount(responseWrapperObj.CaptureUser.uuid, strFLEKey.remove(' '));
                    //@TBD check consumer i.e. person account is associated with either community user or cases
                    system.debug('***accObj'+accObj );
                    if(accObj != null){
                        //update the account                         
                        accalias.Id = accObj.Id;
                        update accalias;
                    }else{                                                 
                        //insert account                    
                        accalias.recordtypeId = devRecordTypeId;
                        system.debug('*'+devRecordTypeId );
                        system.debug('**** accalias:'+accalias);
                        Insert accalias; 
                    }
                    //code changes for US230542 end
                }            
            }else{
                returnStaus = responseWrapperObj.error_description;
                if(responseWrapperObj.invalid_fields != null 
                && responseWrapperObj.invalid_fields.traditionalRegistration_emailAddressBlank != null
                && responseWrapperObj.invalid_fields.traditionalRegistration_emailAddressBlank[0] != null){                
                    returnStaus = responseWrapperObj.invalid_fields.traditionalRegistration_emailAddressBlank[0];
                }
            }  
        }
        return returnStaus;    
      }catch(Exception exc){
        String exceptionMessage = exc.getMessage();     
        returnStaus = exceptionMessage;
      }
      return returnStaus;
    }
    
    public class ValueWrapper{
        public String campaignName;
        public String subjectArea;
        public String topicCommunicationKey;
        public String topicValue;
        
        public ValueWrapper(String strtopicValue,Integer index){
            this.campaignName = '';
            this.subjectArea = 'INTERESTS';
            this.topicCommunicationKey = 'INTERESTS_'+String.valueOf(index+1);
            this.topicValue = strtopicValue;
        }
    }
    
    //code changes for US230542 started
    /**
     * @Description : This method will fetch the valid account when uuid/ FLEKey is passed as parameter.
     *                
     **/
      public static Account getValidAccount(String strUUID, String strFLEKey){
          System.debug('getValidAccount');
        Account accObj;        
        String strQuery = 'SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,Sent_PTP_Invitation_Email__c,';
        strQuery += 'ShippingCity,PersonOtherCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,PersonOtherPostalCode,';
        strQuery += 'ShippingState,B2C_PTP_State_Province__c,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,';
        strQuery += 'Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,Gender__c,PTP_Blacklisted__c,';
        strQuery +='OwnerId,PersonMailingCountryCode,ShippingCountryCode,PersonOtherCountryCode,PersonOtherStreet';
        strQuery += ' FROM Account WHERE UUID__c = \''+String.escapeSingleQuotes(strUUID) +'\'';
        if(strFLEKey != null){
            strQuery += ' AND FLE_Key__c =\''+String.escapeSingleQuotes(strFLEKey).remove(' ')+'\'';
        }
        strQuery += ' order by CreatedDate desc';
        system.debug('****strQuery:'+strQuery);
        List<Account> accountList = Database.query(strQuery);
        system.debug('***accountList:'+accountList);
        if(accountList != null && !accountList.isEmpty()){
            if(accountList.size() == 1){
                accObj = accountList[0];
                system.debug('***accObj 255:'+accObj );
            }else if(accountList.size() > 1){
                map<Id,Account> personAccountContactMap = new map<Id,Account>();
                map<Id,Account> personAccountMap = new map<Id,Account>();
                for(Account acc : accountList){
                    personAccountContactMap.put(acc.PersonContactId,acc);
                    personAccountMap.put(acc.Id,acc);
                }
                List<User> userList = [SELECT Id,ContactId from User where ContactId IN: personAccountContactMap.keyset() AND isActive = true
                                        AND FederationIdentifier =:strUUID];
                
                if(userList != null && !userList.isEmpty()){
                    if(userList.size() == 1){
                        accObj = personAccountContactMap.get(userList[0].ContactId);
                        system.debug('***accObj 269:'+accObj );
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 271:'+accObj );
                    }                               
                }else{
                    map<Id,Case> mapAccountToCase = new map<Id,Case>();
                    List<Case> caseList = [SELECT Id, AccountId, CreatedDate FROM Case WHERE AccountId IN: personAccountMap.keySet() 
                                            AND Status != 'Closed' ORDER BY CreatedDate Desc];
                    if(caseList != null && !caseList.isEmpty()){
                        accObj = personAccountMap.get (caseList[0].AccountId);  
                        system.debug('***accObj 279:'+accObj );                                        
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 281:'+accObj );
                    }
                }
            }
        }
           if(accountList == null || accountList.isEmpty()){
            system.debug('Inside empty account uuid' );
            accObj = B2C_PTP_JanRainRegistration.getValidAccountForLoginwithoutUUID(strFLEKey);
           }
        return accObj;
    } 
    
        /**
     * @Description : This method is added as part of Change request in order to find the Duplicate Account based on FLM or FLO.
     * @Author : Nishant Wavhal 
     * @Param : String strFLEKey(concatenated value of FirstName, LastName and EmailId of Consumer)          
     **/    
    public static Account getValidAccountForLoginwithoutUUID(String strFLEKey){
        System.debug('getValidAccountForLoginwithoutUUID');
         Account accObj;   
         String strQuery;
          List<Account> accountList = new  List<Account>();
        if(strFLEKey != null){    
        strQuery = 'SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,';
        strQuery += 'ShippingCity,PersonOtherCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,PersonOtherPostalCode,';
        strQuery += 'ShippingState,PersonOtherPhone,B2C_PTP_State_Province__c,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,';
        strQuery += 'Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,Gender__c,PTP_Blacklisted__c,';
        strQuery +='OwnerId,PersonMailingCountryCode,ShippingCountryCode,PersonOtherCountryCode,PTP_Approved_User__c,PersonOtherStreet,Sent_PTP_Invitation_Email__c';
        strQuery += ' FROM Account WHERE isPersonAccount=true and ';     
        strQuery += 'FLE_Key__c =\''+String.escapeSingleQuotes(strFLEKey).remove(' ')+'\'';     
        strQuery += ' order by CreatedDate desc';
        system.debug('****strQuery:'+strQuery);  
        accountList = Database.query(strQuery);      
        system.debug('***accountList:'+accountList);
        }
        if(accountList != null && !accountList.isEmpty()){
            if(accountList.size() == 1){
                accObj = accountList[0];
                system.debug('***accObj 255:'+accObj );
            }else if(accountList.size() > 1){
                map<Id,Account> personAccountContactMap = new map<Id,Account>();
                map<Id,Account> personAccountMap = new map<Id,Account>();
                for(Account acc : accountList){
                    personAccountContactMap.put(acc.PersonContactId,acc);
                    personAccountMap.put(acc.Id,acc);
                }
                List<User> userList = [SELECT Id,ContactId from User where ContactId IN: personAccountContactMap.keyset() AND isActive = true];
                
                if(userList != null && !userList.isEmpty()){
                    if(userList.size() == 1){
                        accObj = personAccountContactMap.get(userList[0].ContactId);
                        system.debug('***accObj 269:'+accObj );
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 271:'+accObj );
                    }                               
                }else{
                    map<Id,Case> mapAccountToCase = new map<Id,Case>();
                    List<Case> caseList = [SELECT Id, AccountId, CreatedDate FROM Case WHERE AccountId IN: personAccountMap.keySet() 
                                            AND Status != 'Closed' ORDER BY CreatedDate Desc];
                    if(caseList != null && !caseList.isEmpty()){
                        accObj = personAccountMap.get (caseList[0].AccountId);  
                        system.debug('***accObj 279:'+accObj );                                        
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 281:'+accObj );
                    }
                }
            }
        }
        return accObj;
        
    }

    /**
     * @Description : This method is added as part of Change request #CHG0045069, in order to find the Duplicate Account based on FLM or FLO.
     * @Author : Bindesh, 16 Oct 2017 
     * @Param : String strUUID(UUID), String strFLEKey(concatenated value of FirstName, LastName and EmailId of Consumer), String strUserName, String strLastName, String strEmailId, String StrPersonMobilePhone, String strOtherPhone             
     **/    
    public static Account getValidAccountForLogin(String strUUID, String strFLEKey, String strUserName, String strLastName, String strEmailId, String StrPersonMobilePhone, String strOtherPhone){
       System.debug('getValidAccountForLogin');
        Account accObj;        
        String strQuery = 'SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,';
        strQuery += 'ShippingCity,PersonOtherCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,PersonOtherPostalCode,';
        strQuery += 'ShippingState,PersonOtherPhone,B2C_PTP_State_Province__c,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,';
        strQuery += 'Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,Gender__c,PTP_Blacklisted__c,';
        strQuery +='OwnerId,PersonMailingCountryCode,ShippingCountryCode,PersonOtherCountryCode,PersonOtherStreet,Sent_PTP_Invitation_Email__c';
        strQuery += ' FROM Account WHERE UUID__c = \''+String.escapeSingleQuotes(strUUID) +'\'';
        strQuery += ' AND (FirstName = \''+String.escapeSingleQuotes(strUserName)+'\' AND LastName = \''+String.escapeSingleQuotes(strLastName)+'\'';    	
        strQuery += 'AND personemail = \''+String.escapeSingleQuotes(strEmailId)+'\') '; 
        if(strFLEKey != null){
            strQuery += ' AND FLE_Key__c =\''+String.escapeSingleQuotes(strFLEKey).remove(' ')+'\'';
        }
        strQuery += ' order by CreatedDate desc';
        system.debug('****strQuery:'+strQuery);
        List<Account> accountList = Database.query(strQuery);
        system.debug('***accountList:'+accountList);
        if(accountList != null && !accountList.isEmpty()){
            if(accountList.size() == 1){
                accObj = accountList[0];
                system.debug('***accObj 255:'+accObj );
            }else if(accountList.size() > 1){
                map<Id,Account> personAccountContactMap = new map<Id,Account>();
                map<Id,Account> personAccountMap = new map<Id,Account>();
                for(Account acc : accountList){
                    personAccountContactMap.put(acc.PersonContactId,acc);
                    personAccountMap.put(acc.Id,acc);
                }
                List<User> userList = [SELECT Id,ContactId from User where ContactId IN: personAccountContactMap.keyset() AND isActive = true
                                        AND FederationIdentifier =:strUUID];
                
                if(userList != null && !userList.isEmpty()){
                    if(userList.size() == 1){
                        accObj = personAccountContactMap.get(userList[0].ContactId);
                        system.debug('***accObj 269:'+accObj );
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 271:'+accObj );
                    }                               
                }else{
                    map<Id,Case> mapAccountToCase = new map<Id,Case>();
                    List<Case> caseList = [SELECT Id, AccountId, CreatedDate FROM Case WHERE AccountId IN: personAccountMap.keySet() 
                                            AND Status != 'Closed' ORDER BY CreatedDate Desc];
                    if(caseList != null && !caseList.isEmpty()){
                        accObj = personAccountMap.get (caseList[0].AccountId);  
                        system.debug('***accObj 279:'+accObj );                                        
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 281:'+accObj );
                    }
                }
            }
        }
          system.debug('Inside empty out account uuid' );
        if(accountList == null || accountList.isEmpty()){
        system.debug('Inside empty account uuid' );
            accObj = B2C_PTP_JanRainRegistration.getValidAccountForLoginwithoutUUID(strFLEKey.remove(' '));
           }
        return accObj;
    }
    //code changes for US230542 end
    /**
     * @Description : This is for the New implemenation as per the Janrain widget fix
     * US251557
     * Janrain widget implementation will create janrain account and send the response.
     * Response will be processed and accordingly salesforce person account will be created and 
     * Product interests will be updated in Janrain using entity.update method.
     * @Param : String strResponse : Resposne from Janrain widget
     * @Param : String strLocale
     * @ Param : String selectedProductTypes : String value of all selected product interests
     **/
    @AuraEnabled
    public Static String processWidgetResponse(String strResponse, String strLocale, String selectedProductTypes, Boolean invitationOptIn){
        System.debug('processWidgetResponse');
        String strUUID, strCountryCode;
        Account accalias = new Account();
        String returnStatus,strDirectAccessClientId ,strDirectAccessClientSecret,strUpdateEntityEndPoint  ;
        B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting();
        if(janrainSetting != null){
            strDirectAccessClientId = janrainSetting.B2C_PTP_DirectAccessClientId__c;
            strDirectAccessClientSecret = janrainSetting.B2C_PTP_DirectAccessClientSecret__c;
            strUpdateEntityEndPoint = janrainSetting.B2C_PTP_RegistrationUpdateEntity__c;
        }
        system.debug('****strResponse:'+strResponse);
        system.debug('****selectedProductTypes:'+selectedProductTypes);
        
        if(strLocale != null && strLocale.contains('-')){
             if(strLocale == 'ar-RW')
                {
                strCountryCode = 'SA';
                }
                else
                {
                strCountryCode = strLocale.substringAfter('-');
                }
            strLocale = strLocale.replace('-','_');
        }
        //parse the response
        try{
        B2C_PTP_RegistrationWidgetResponse widgetResponseObj = (B2C_PTP_RegistrationWidgetResponse)JSON.deserialize(strResponse,B2C_PTP_RegistrationWidgetResponse.class);
        system.debug('****widgetResponseObj:'+ widgetResponseObj);
        if(widgetResponseObj != null && widgetResponseObj.userData != null){
           if(widgetResponseObj.status == 'success'){
                if(widgetResponseObj.userData.uuid != null){
                    strUUID = widgetResponseObj.userData.uuid;
                }      
                //update.entity consumerInterests
                    List<ValueWrapper> listValueWrapper = new List<ValueWrapper>();
                    Http httpObj = new Http();    
                    HttpRequest reqObj = new HttpRequest();          
                //prepare value
                    system.debug('***selectedProductTypes:'+selectedProductTypes);
                    if(String.isNotEmpty(selectedProductTypes)){
                        system.debug('***selectedProductTypes 1:'+selectedProductTypes);
                        String[] interestsArray = selectedProductTypes.split(';');
                        if(interestsArray.size() > 0){
                            for(Integer i=0; i<interestsArray.size(); i++){
                                listValueWrapper.add(new ValueWrapper(interestsArray[i], i));
                            }
                        }                       
                        
                    }
                    system.debug('***listValueWrapper :'+listValueWrapper);
                    system.debug('***listValueWrapper serialize:'+JSON.serialize(listValueWrapper));
                //prepare request body
                    reqObj.setHeader('Content-Type', 'application/json');
                    String strValues = JSON.serialize(listValueWrapper);
                    strValues = strValues.replaceAll('"','%22').replaceAll(' ','%20');
                    String strEndPointURL = strUpdateEntityEndPoint+'?type_name=user&client_id='+strDirectAccessClientId+'&client_secret='+strDirectAccessClientSecret+'&attribute_name=consumerInterests&uuid='+strUUID+'&value='+strValues;
                    system.debug('***strEndPointURL :'+strEndPointURL);
                    reqObj.setEndpoint(strEndPointURL);
                    reqObj.setMethod('POST');
                    reqObj.setTimeout(50000);
                    HttpResponse responseVal = httpObj.send(reqObj);
                    system.debug('**responseVal :'+responseVal.getBody() );
                    
                //code changes for US230542 : to check whether the Person account present with the same Email
                //if found update the UUID and rest fields, if not found create an account
                
                accalias.FirstName = widgetResponseObj.userData.givenName;
                accalias.LastName = widgetResponseObj.userData.familyName;
                accalias.personemail = widgetResponseObj.userData.email;
                accalias.UUID__c = strUUID;
                accalias.Type_of_products__c = selectedProductTypes;
                accalias.BillingCountryCode = strCountryCode;
                if(widgetResponseObj.userData.receiveMarketingEmail == true){
                    accalias.Permission_Granted__c = 'Opt In';
                }else{
                    accalias.Permission_Granted__c = 'Opt Out';                
                }                
                accalias.Gender__c = widgetResponseObj.userData.gender;
                accalias.Locale__c = strLocale;
                if(janrainSetting != null && janrainSetting.B2C_PTP_Registration_IntUser__c != null){
                    accalias.OwnerId = janrainSetting.B2C_PTP_Registration_IntUser__c;
                }
                accalias.BillingCountryCode = strCountryCode ;
                accalias.PersonMailingCountryCode  = strCountryCode;
                accalias.ShippingCountryCode = strCountryCode;
                //Below changes done to include in new opt in US222864 @Rahul Sharma
                accalias.Sent_PTP_Invitation_Email__c = invitationOptIn;
                Id devRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
                
                //check FLEKey for person account
                String strFName = accalias.FirstName.trim();
                strFName = strFName.replaceAll( '\\s+', '');
                String strLName = accalias.LastName.trim();
                strLName = strLName.replaceAll( '\\s+', '');
                String  selectedEmail = accalias.PersonEmail.trim();
                String strFLEKey = strFName + strLName + selectedEmail;
                
                Account accObj = B2C_PTP_JanRainRegistration.getValidAccount(strUUID,strFLEKey.remove(' '));
                system.debug('***accObj :'+accObj );
                
                if(accObj != null){
                    //update the account                         
                    accalias.Id = accObj.Id;
                    system.debug('**** accalias:'+accalias);
                    system.debug('***update account'); 
                    update accalias;
                    returnStatus = System.Label.B2C_PTP_RegistrationSuccessful;
                }else{ 
                    system.debug('***in insert account');                                                
                    //insert account                    
                    accalias.recordtypeId = devRecordTypeId;
                    system.debug('**** accalias:'+accalias);
                    Insert accalias; 
                    returnStatus = System.Label.B2C_PTP_RegistrationSuccessful;
                }
            }           
        }
        }catch(Exception exc){
            returnStatus = exc.getMessage();
             system.debug('****Exceptions to see '+ exc.getLineNumber() +' '+ exc.getStackTraceString() +' '+exc.getCause());     
        }
        system.debug('****returnStatus');     
        return returnStatus;
    }
    
    public class B2C_PTP_RegistrationWidgetResponse{
        @AuraEnabled
        public userData userData;
        @AuraEnabled
        public string status;
    
    }
    
    public class userData{
        public string uuid;
        public string gender;
        public string status;
        public string email;
        public string givenName;
        public string familyName;
        public boolean receiveMarketingEmail;
    }
    
    /**
     * @Description : This method is used to fetch the Privacy notice link from Locale and display on Registration form.
     * @Param : String strLocale
     **/
    @AuraEnabled
     public static Locale__c getPrivacyNoticeLink(String strLocale){
     system.debug('***strLocale:'+strLocale);
     Locale__c localeObj = new Locale__c();             
     if(strLocale != null){
       List<Locale__c> listLocale = [SELECT Privacy_Notice_Link__c,Cookie_Policy_Link__c
             FROM Locale__c WHERE Loacle_ID__c != null AND Loacle_ID__c =: strLocale LIMIT 1];
       if(listLocale != null && !listLocale.isEmpty()){
           localeObj = listLocale[0];
       }
     }
     return localeObj;     
    } 
    
    
    
  /*   public static Account getValidAccountUDI(String strUUID){
          System.debug('getValidAccount');
        Account accObj;        
        String strQuery = 'SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,Sent_PTP_Invitation_Email__c,';
        strQuery += 'ShippingCity,PersonOtherCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,PersonOtherPostalCode,';
        strQuery += 'ShippingState,B2C_PTP_State_Province__c,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,';
        strQuery += 'Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,Gender__c,PTP_Blacklisted__c,';
        strQuery +='OwnerId,PersonMailingCountryCode,ShippingCountryCode,B2C_PTP_PhoneNumber__c,B2C_PTP_Auth_Name__c,PTP_Approved_User__c,PersonOtherCountryCode,PersonOtherStreet';
        strQuery += ' FROM Account WHERE UUID__c = \''+strUUID +'\'';
        strQuery += ' order by CreatedDate desc';
        system.debug('****strQuery:'+strQuery);
        List<Account> accountList = Database.query(strQuery);
        system.debug('***accountList:'+accountList);
        if(accountList != null && !accountList.isEmpty()){
            if(accountList.size() == 1){
                accObj = accountList[0];
                system.debug('***accObj 255:'+accObj );
            }else if(accountList.size() > 1){
                map<Id,Account> personAccountContactMap = new map<Id,Account>();
                map<Id,Account> personAccountMap = new map<Id,Account>();
                for(Account acc : accountList){
                    personAccountContactMap.put(acc.PersonContactId,acc);
                    personAccountMap.put(acc.Id,acc);
                }
                List<User> userList = [SELECT Id,ContactId from User where ContactId IN: personAccountContactMap.keyset() AND isActive = true
                                        AND FederationIdentifier =:strUUID];
                
                if(userList != null && !userList.isEmpty()){
                    if(userList.size() == 1){
                        accObj = personAccountContactMap.get(userList[0].ContactId);
                        system.debug('***accObj 269:'+accObj );
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 271:'+accObj );
                    }                               
                }else{
                    map<Id,Case> mapAccountToCase = new map<Id,Case>();
                    List<Case> caseList = [SELECT Id, AccountId, CreatedDate FROM Case WHERE AccountId IN: personAccountMap.keySet() 
                                            AND Status != 'Closed' ORDER BY CreatedDate Desc];
                    if(caseList != null && !caseList.isEmpty()){
                        accObj = personAccountMap.get (caseList[0].AccountId);  
                        system.debug('***accObj 279:'+accObj );                                        
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 281:'+accObj );
                    }
                }
            }
        }
           
        return accObj;
    } */
    
   public static Account getValidAccountUDI(String strUUID,String strFLE,String stremail)
{
        Account accObj;        
        String strQuery = 'SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,Sent_PTP_Invitation_Email__c,';
        strQuery += 'ShippingCity,PersonOtherCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,PersonOtherPostalCode,';
        strQuery += 'ShippingState,B2C_PTP_State_Province__c,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,';
        strQuery += 'Salutation,Permission_Granted__c,PTP_User__c,Type_of_products__c,Locale__c,PersonMobilePhone,Gender__c,PTP_Blacklisted__c,';
        strQuery +=' OwnerId,PersonMailingCountryCode,B2C_PTP_Auth_Name__c,ShippingCountryCode,B2C_PTP_PhoneNumber__c,PTP_Approved_User__c,PersonOtherCountryCode,PersonOtherStreet';
        strQuery += ' FROM Account WHERE isPersonAccount=true and UUID__c = \''+String.escapeSingleQuotes(strUUID) +'\'';
        strQuery += ' and FLE_Key__c =\''+String.escapeSingleQuotes(strFLE).remove(' ')+'\'';  
        strQuery += ' order by CreatedDate desc';
        system.debug('****strQuery:'+strQuery);
        List<Account> accountList = Database.query(strQuery);
        system.debug('***accountList:'+accountList);
        List<Product_Test_Registration__c> pList = new List<Product_Test_Registration__c>();
        if(accountList != null && !accountList.isEmpty()){
            if(accountList.size() == 1)
            {
                accObj = accountList[0];
                system.debug('***accObj 255:'+accObj );
            }
            else if(accountList.size() > 1)
            {               
                Map<Boolean,Id> ptpUserMap =new Map<Boolean,Id>();
                map<Id,Account> personAccountContactMap = new map<Id,Account>();
                map<Id,Account> personAccountMap = new map<Id,Account>();
                for(Account acc : accountList)
                {
                    personAccountContactMap.put(acc.PersonContactId,acc);
                    personAccountMap.put(acc.Id,acc);
                    ptpUserMap.put(acc.PTP_User__c,acc.Id);                    
                }
                Set<Boolean> ptpUserSet =new Set<Boolean>();
                if(ptpUserMap.keySet().contains(True))
                {
                  //accObj = personAccountContactMap.get(ptpUserMap.get(True)); //This line is changed to resolve account Duplication during login and also to allow enlistment.
                   accObj = personAccountMap.get(ptpUserMap.get(True));
                }
                else
                {
                List<User> userList = [SELECT Id,ContactId from User where ContactId IN: personAccountContactMap.keyset() AND isActive = true
                                        AND FederationIdentifier =:strUUID];
                
                    if(userList != null && !userList.isEmpty())
                    {
                        if(userList.size() == 1)
                        {
                            accObj = personAccountContactMap.get(userList[0].ContactId);
                            system.debug('***accObj 269:'+accObj );
                        }
                        else
                        {                    
                            accObj  = accountList[0];
                            system.debug('***accObj 271:'+accObj );
                        }                               
                    }
                    else
                    {
                        
                        pList=[select id,Person_Account__c from Product_Test_Registration__c where Person_Account__c IN: personAccountMap.keySet()  ORDER BY CreatedDate Desc];
                        if(pList!=null && !pList.isEmpty())
                        {
                            accObj = personAccountMap.get(pList[0].Person_Account__c);
                        }               
                        else
                        {
                            map<Id,Case> mapAccountToCase = new map<Id,Case>();
                            List<Case> caseList = [SELECT Id, AccountId, CreatedDate FROM Case WHERE AccountId IN: personAccountMap.keySet() 
                                                    AND Status != 'Closed' ORDER BY CreatedDate Desc];
                            if(caseList != null && !caseList.isEmpty())
                            {
                                accObj = personAccountMap.get(caseList[0].AccountId);  
                                system.debug('***accObj 279:'+accObj );                                        
                            }
                            else
                            {                    
                                accObj  = accountList[0];
                                system.debug('***accObj 281:'+accObj );
                            }
                        }
                    }
               }
            }
        }
        
        
          if(accountList == null || accountList.isEmpty()){
           if(strFLE!=null && strFLE!='')           
            accObj=getValidAccountUDIemail(strUUID,strFLE,stremail);
            system.debug('***accObj 255new:'+accObj );
           }
           
        return accObj;
    }
    
public static Account getValidAccountUDIemail(String strUUID,String strFLE,String stremail)
{
        Account accObj;        
        String strQuery = 'SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,Sent_PTP_Invitation_Email__c,';
        strQuery += 'ShippingCity,PersonOtherCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,PersonOtherPostalCode,';
        strQuery += 'ShippingState,B2C_PTP_State_Province__c,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,';
        strQuery += 'Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,Gender__c,PTP_Blacklisted__c,';
        strQuery +='OwnerId,PersonMailingCountryCode,B2C_PTP_Auth_Name__c,PTP_User__c,ShippingCountryCode,B2C_PTP_PhoneNumber__c,PTP_Approved_User__c,PersonOtherCountryCode,PersonOtherStreet';
        strQuery += ' FROM Account WHERE isPersonAccount=true and UUID__c = \''+String.escapeSingleQuotes(strUUID) +'\'';
        strQuery += ' and personemail = \''+String.escapeSingleQuotes(stremail) +'\'';
        strQuery += ' order by CreatedDate desc';
        system.debug('****strQuery:'+strQuery);
        List<Account> accountList = Database.query(strQuery);
        List<Product_Test_Registration__c> pList = new List<Product_Test_Registration__c>();
        system.debug('***accountList:'+accountList);
        if(accountList != null && !accountList.isEmpty()){
            if(accountList.size() == 1){
                accObj = accountList[0];
                system.debug('***accObj 255:'+accObj );
            }else if(accountList.size() > 1){
                map<Id,Account> personAccountContactMap = new map<Id,Account>();
                map<Id,Account> personAccountMap = new map<Id,Account>();
                Map<Boolean,Id> ptpUserMap =new Map<Boolean,Id>();
                for(Account acc : accountList){
                    personAccountContactMap.put(acc.PersonContactId,acc);
                    personAccountMap.put(acc.Id,acc);
                    ptpUserMap.put(acc.PTP_User__c,acc.Id);                 
                }
                Set<Boolean> ptpUserSet =new Set<Boolean>();
                if(ptpUserMap.keySet().contains(True))
                {
                accObj = personAccountContactMap.get(ptpUserMap.get(True));
                }
                else
                {
                List<User> userList = [SELECT Id,ContactId from User where ContactId IN: personAccountContactMap.keyset() AND isActive = true
                                        AND FederationIdentifier =:strUUID];
                
                if(userList != null && !userList.isEmpty())
                {
                    if(userList.size() == 1){
                        accObj = personAccountContactMap.get(userList[0].ContactId);
                        system.debug('***accObj 269:'+accObj );
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 271:'+accObj );
                    }                               
                }
                else
                    {
                        
                        pList=[select id,Person_Account__c from Product_Test_Registration__c where Person_Account__c IN: personAccountMap.keySet()  ORDER BY CreatedDate Desc];
                        if(pList!=null && ! pList.isEmpty())
                        {
                                accObj = personAccountMap.get(pList[0].Person_Account__c);
                        }               
                       else
                        {
                            map<Id,Case> mapAccountToCase = new map<Id,Case>();
                            List<Case> caseList = [SELECT Id, AccountId, CreatedDate FROM Case WHERE AccountId IN: personAccountMap.keySet() 
                                                    AND Status != 'Closed' ORDER BY CreatedDate Desc];
                            if(caseList != null && !caseList.isEmpty())
                            {
                                accObj = personAccountMap.get (caseList[0].AccountId);  
                                system.debug('***accObj 279:'+accObj );                                        
                            }
                            else
                            {                    
                                accObj  = accountList[0];
                                system.debug('***accObj 281:'+accObj );
                            }
                        }
                    }
                }
            }
        }
        
        
          if(accountList == null || accountList.isEmpty()){
           if(strFLE!=null && strFLE!='')           
            accObj=getValidAccountUDI2(strUUID,strFLE,stremail);
            system.debug('***accObj 255new:'+accObj );
           }
           
        return accObj;
    }
    
     public static Account getValidAccountUDI2(String strUUID,String strFLE,String stremail)
    {
        Account accObj;        
        String strQuery = 'SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,Sent_PTP_Invitation_Email__c,';
        strQuery += 'ShippingCity,PersonOtherCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,PersonOtherPostalCode,';
        strQuery += 'ShippingState,B2C_PTP_State_Province__c,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,';
        strQuery += 'Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,Gender__c,PTP_Blacklisted__c,';
        strQuery +=' OwnerId,PersonMailingCountryCode,PTP_User__c,B2C_PTP_Auth_Name__c,ShippingCountryCode,B2C_PTP_PhoneNumber__c,PTP_Approved_User__c,PersonOtherCountryCode,PersonOtherStreet';
        strQuery += ' FROM Account WHERE isPersonAccount=true and UUID__c = \''+String.escapeSingleQuotes(strUUID) +'\'';
        strQuery += ' and PTP_User__c=true';
        strQuery += ' order by CreatedDate desc';
        system.debug('****strQuery:'+strQuery);
        List<Account> accountList = Database.query(strQuery);
        List<Product_Test_Registration__c> pList = new List<Product_Test_Registration__c>();
        system.debug('***accountList:'+accountList);
        if(accountList != null && !accountList.isEmpty()){
            if(accountList.size() == 1){
                accObj = accountList[0];
                system.debug('***accObj 255:'+accObj );
            }else if(accountList.size() > 1){
                map<Id,Account> personAccountContactMap = new map<Id,Account>();
                map<Id,Account> personAccountMap = new map<Id,Account>();
                Map<Boolean,Id> ptpUserMap =new Map<Boolean,Id>();
                for(Account acc : accountList){
                    personAccountContactMap.put(acc.PersonContactId,acc);
                    personAccountMap.put(acc.Id,acc);
                    ptpUserMap.put(acc.PTP_User__c,acc.Id);
                    
                }
                 Set<Boolean> ptpUserSet =new Set<Boolean>();
                if(ptpUserMap.keySet().contains(True))
                {
                accObj = personAccountContactMap.get(ptpUserMap.get(True));
                }
                else
                {
                List<User> userList = [SELECT Id,ContactId from User where ContactId IN: personAccountContactMap.keyset() AND isActive = true
                                        AND FederationIdentifier =:strUUID];
                
                if(userList != null && !userList.isEmpty()){
                    if(userList.size() == 1){
                        accObj = personAccountContactMap.get(userList[0].ContactId);
                        system.debug('***accObj 269:'+accObj );
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 271:'+accObj );
                    }                               
                }else{
                    
                  pList=[select id,Person_Account__c from Product_Test_Registration__c where Person_Account__c IN: personAccountMap.keySet()  ORDER BY CreatedDate Desc];
                        if(pList!=null && ! pList.isEmpty())
                        {
                                accObj = personAccountMap.get(pList[0].Person_Account__c);
                        }               
                       else
                        {
                    map<Id,Case> mapAccountToCase = new map<Id,Case>();
                    List<Case> caseList = [SELECT Id, AccountId, CreatedDate FROM Case WHERE AccountId IN: personAccountMap.keySet() 
                                            AND Status != 'Closed' ORDER BY CreatedDate Desc];
                    if(caseList != null && !caseList.isEmpty()){
                        accObj = personAccountMap.get (caseList[0].AccountId);  
                        system.debug('***accObj 279:'+accObj );                                        
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 281:'+accObj );
                    }
                        }
                }
                }
            }
        }
        
        
          if(accountList == null || accountList.isEmpty()){
           if(strFLE!=null && strFLE!='')           
            accObj=getValidAccountForLoginwithoutUUIDUDI(strFLE,strUUID,stremail);
            system.debug('***accObj 255new:'+accObj );
           }
           
        return accObj;
    }
    
  public static Account getValidAccountForLoginwithoutUUIDUDI(String strFLEKey,String strUUID,String stremail)
     {
        System.debug('getValidAccountForLoginwithoutUUID');
         Account accObj;   
         String strQuery;
         String CreatedID='005w0000006SlNNAA0';      
          List<Account> accountList = new  List<Account>();
          List<Product_Test_Registration__c> pList = new List<Product_Test_Registration__c>();
        if(strFLEKey != null){    
        strQuery = 'SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,';
        strQuery += 'ShippingCity,PersonOtherCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,PersonOtherPostalCode,';
        strQuery += 'ShippingState,PersonOtherPhone,B2C_PTP_State_Province__c,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,';
        strQuery += 'Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,Gender__c,PTP_Blacklisted__c,';
        strQuery +='OwnerId,PersonMailingCountryCode,ShippingCountryCode,PersonOtherCountryCode,PTP_User__c,B2C_PTP_PhoneNumber__c,PTP_Approved_User__c,PersonOtherStreet,Sent_PTP_Invitation_Email__c';
        strQuery += ' FROM Account WHERE isPersonAccount=true and ';     
        strQuery += ' FLE_Key__c =\''+String.escapeSingleQuotes(strFLEKey).remove(' ')+'\'';    
        strQuery += ' AND  (UUID__c != \''+String.escapeSingleQuotes(strUUID) +'\''; 
        strQuery += ' OR UUID__c=null)'; 
        if(!test.isrunningtest()){
            strQuery += ' AND CreatedById=\''+CreatedID+'\''; 
        }           
        strQuery += ' order by CreatedDate desc';
        system.debug('****strQuery:'+strQuery);  
        accountList = Database.query(strQuery);      
        system.debug('***accountList:'+accountList);
        }
        if(accountList != null && !accountList.isEmpty()){
            if(accountList.size() == 1){
                accObj = accountList[0];
                system.debug('***accObj 255:'+accObj );
            }else if(accountList.size() > 1){
                map<Id,Account> personAccountContactMap = new map<Id,Account>();
                map<Id,Account> personAccountMap = new map<Id,Account>();
                Map<Boolean,Id> ptpUserMap =new Map<Boolean,Id>();
                for(Account acc : accountList){
                    personAccountContactMap.put(acc.PersonContactId,acc);
                    personAccountMap.put(acc.Id,acc);
                    ptpUserMap.put(acc.PTP_User__c,acc.Id);
                }
                Set<Boolean> ptpUserSet =new Set<Boolean>();
                if(ptpUserMap.keySet().contains(True))
                {
                accObj = personAccountContactMap.get(ptpUserMap.get(True));
                }
                else
                {
                List<User> userList = [SELECT Id,ContactId from User where ContactId IN: personAccountContactMap.keyset() AND isActive = true];
                
                if(userList != null && !userList.isEmpty()){
                    if(userList.size() == 1){
                        accObj = personAccountContactMap.get(userList[0].ContactId);
                        system.debug('***accObj 269:'+accObj );
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 271:'+accObj );
                    }                               
                }else{
                        pList=[select id,Person_Account__c from Product_Test_Registration__c where Person_Account__c IN: personAccountMap.keySet()  ORDER BY CreatedDate Desc];
                        if(pList!=null && ! pList.isEmpty())
                            {
                                    accObj = personAccountMap.get(pList[0].Person_Account__c);
                            }               
                           else
                            {
                    map<Id,Case> mapAccountToCase = new map<Id,Case>();
                    List<Case> caseList = [SELECT Id, AccountId, CreatedDate FROM Case WHERE AccountId IN: personAccountMap.keySet() 
                                            AND Status != 'Closed' ORDER BY CreatedDate Desc];
                    if(caseList != null && !caseList.isEmpty()){
                        accObj = personAccountMap.get (caseList[0].AccountId);  
                        system.debug('***accObj 279:'+accObj );                                        
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 281:'+accObj );
                    }
                            }
                }
                }
            }
        }
        
         if(accountList == null || accountList.isEmpty()){
           if(stremail!=null && stremail!='')           
            accObj=getValidAccountForLoginwithoutUUIDUDIemail(strFLEKey,strUUID,stremail);
            system.debug('***accObj 255new:'+accObj );
           }
           
        return accObj;
        
    }
   public static Account getValidAccountForLoginwithoutUUIDUDIemail(String strFLEKey,String strUUID,String stremail)
     {
        System.debug('getValidAccountForLoginwithoutUUID');
         Account accObj;   
         String strQuery;
         String CreatedID='005w0000006SlNNAA0';      
          List<Account> accountList = new  List<Account>();
          List<Product_Test_Registration__c> pList = new List<Product_Test_Registration__c>();
        if(strFLEKey != null){    
        strQuery = 'SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,';
        strQuery += 'ShippingCity,PersonOtherCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,PersonOtherPostalCode,';
        strQuery += 'ShippingState,PersonOtherPhone,B2C_PTP_State_Province__c,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,';
        strQuery += 'Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,Gender__c,PTP_Blacklisted__c,';
        strQuery +='OwnerId,PersonMailingCountryCode,ShippingCountryCode,PersonOtherCountryCode,PTP_User__c,B2C_PTP_PhoneNumber__c,PTP_Approved_User__c,PersonOtherStreet,Sent_PTP_Invitation_Email__c';
        strQuery += ' FROM Account WHERE isPersonAccount=true ';     
        strQuery += ' and personemail = \''+String.escapeSingleQuotes(stremail) +'\''; 
        strQuery += ' AND  (UUID__c != \''+String.escapeSingleQuotes(strUUID) +'\''; 
        strQuery += ' OR UUID__c=null)'; 
        if(!test.isrunningtest()){
        strQuery += ' AND CreatedById=\''+CreatedID+'\'';  
        }
        strQuery += ' order by CreatedDate desc';
        system.debug('****strQuery:'+strQuery);  
        accountList = Database.query(strQuery);      
        system.debug('***accountList:'+accountList);
        }
        if(accountList != null && !accountList.isEmpty()){
            if(accountList.size() == 1){
                accObj = accountList[0];
                system.debug('***accObj 255:'+accObj );
            }else if(accountList.size() > 1){
                map<Id,Account> personAccountContactMap = new map<Id,Account>();
                map<Id,Account> personAccountMap = new map<Id,Account>();
                Map<Boolean,Id> ptpUserMap =new Map<Boolean,Id>();
                for(Account acc : accountList){
                    personAccountContactMap.put(acc.PersonContactId,acc);
                    personAccountMap.put(acc.Id,acc);
                    ptpUserMap.put(acc.PTP_User__c,acc.Id);
                }
                Set<Boolean> ptpUserSet =new Set<Boolean>();
                if(ptpUserMap.keySet().contains(True))
                {
                accObj = personAccountContactMap.get(ptpUserMap.get(True));
                }
                else
                {
                List<User> userList = [SELECT Id,ContactId from User where ContactId IN: personAccountContactMap.keyset() AND isActive = true];
                
                if(userList != null && !userList.isEmpty()){
                    if(userList.size() == 1){
                        accObj = personAccountContactMap.get(userList[0].ContactId);
                        system.debug('***accObj 269:'+accObj );
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 271:'+accObj );
                    }                               
                }else{
                        pList=[select id,Person_Account__c from Product_Test_Registration__c where Person_Account__c IN: personAccountMap.keySet()  ORDER BY CreatedDate Desc];
                        if(pList!=null && ! pList.isEmpty())
                            {
                                    accObj = personAccountMap.get(pList[0].Person_Account__c);
                            }               
                           else
                            {
                    map<Id,Case> mapAccountToCase = new map<Id,Case>();
                    List<Case> caseList = [SELECT Id, AccountId, CreatedDate FROM Case WHERE AccountId IN: personAccountMap.keySet() 
                                            AND Status != 'Closed' ORDER BY CreatedDate Desc];
                    if(caseList != null && !caseList.isEmpty()){
                        accObj = personAccountMap.get (caseList[0].AccountId);  
                        system.debug('***accObj 279:'+accObj );                                        
                    }else{                    
                        accObj  = accountList[0];
                        system.debug('***accObj 281:'+accObj );
                    }
                            }
                }
                }
            }
        }
        return accObj;
        
    }   
    
     public static Account getValidAccountForLoginwithCommunityUser()
    {
        Id accid =[Select contact.AccountId from user where id=:UserInfo.getUserId()].contact.AccountId;
        Account acc =[SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,
        ShippingCity,PersonOtherCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,PersonOtherPostalCode,
        ShippingState,PersonOtherPhone,B2C_PTP_State_Province__c,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,
        Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,Gender__c,PTP_Blacklisted__c,
        OwnerId,PersonMailingCountryCode,ShippingCountryCode,PersonOtherCountryCode,B2C_PTP_PhoneNumber__c,PTP_Approved_User__c,PersonOtherStreet,Sent_PTP_Invitation_Email__c
        FROM Account WHERE id =:accid LIMIT 1];
            
     return acc;
    }

}