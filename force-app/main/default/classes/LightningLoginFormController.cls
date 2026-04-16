global without sharing class LightningLoginFormController {
	public static final string CONTENT_TYPE ='Content-Type';
    public static final string APPLICATION_JSON = 'application/json';
    public static final string UUID_EQUAL = '&uuid=';
    public static final string CLIENT_SECRET = '&client_secret=';
    public static final string CLIENT_ID = '&client_id=';
    public static final string OPT_IN = 'Opt In';
    public static final string OPT_OUT = 'Opt Out';
    public static final string PARTNER_SOAP_FORCE = 'urn:partner.soap.sforce.com';
    public LightningLoginFormController() {
        
    }
    
   
     @AuraEnabled
    public static String handleAssertion(String accessToken)
    {

            Http httpObj = new Http();    
            HttpRequest reqObj = new HttpRequest();
            reqObj.setHeader(CONTENT_TYPE, 'application/x-www-form-urlencoded');     
            reqObj.setEndpoint(Label.B2C_PTP_SAMLURL);
            reqObj.setMethod('POST');
          reqObj.setBody('accessToken='+accessToken);
           
        HttpResponse res = httpObj.send(reqObj);
            String strResponse = res.getBody();
        return strResponse;
    }
    
    
    @AuraEnabled
    public static B2C_PTP_LoginWrapper handleJanrainLogin(String username, String password, String testId, String testNumber, Boolean enlistOnly, String strLocale, Boolean reviewOnly) {
        //if enlistOnly = true, enlist page
        //if enlistOnly = false, home page
        //1.login (Enlist or home)
        //2.authenticate in janrain
        //3.if authenticated, check sf user
        //4.found then sso login
        //5.not found then dummy login
        String strErrorMessage, strClientId, strFlowVersion, strFlwVersion ;
        String janrainLocale, strAuthEndpoint, strRussiaAuthEndpoint, strUUID, strEmailId, strUserName, strLastName, strFirstName, strPersonMobilePhone, strOtherPhone; 
        EnlistLoginWrapper enlistWrapperObj;
        B2C_PTP_LoginWrapper loginWrapperObj;
        String strAccessToken;
        String strAccessTokenEndpointBaseURL,strRUAccessTokenEndpointBaseURL, strDirectAccessClientId, strDirectAccessClientSecret, strUpdateProfileEndpoint,strRUUpdateProfileEndpoint;
        String strOwnerId;
        String strFLE;
        try{              
            //authenticate against janrain
            if(strLocale != null && strLocale.contains('_')){
                janrainLocale = strLocale.replace('_','-');
            }
            B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting();
             
            if(janrainSetting != null){
                strClientId = janrainSetting.B2C_PTP_Registration_ClientId__c;
                strFlowVersion = janrainSetting.B2C_PTP_Registration_FlowVersion__c;
                strAuthEndpoint = janrainSetting.B2C_PTP_AuthEndpoint__c;
                strRussiaAuthEndpoint = janrainSetting.B2C_PTP_RU_AuthEndpoint__c;   
                strOwnerId = janrainSetting.B2C_PTP_Registration_IntUser__c; 
                strFlwVersion = janrainSetting.B2C_PTP_Confirm_Password_FlowVersion__c;
                strAccessTokenEndpointBaseURL = janrainSetting.B2C_PTP_AccessToken_EndPoint__c;
                strRUAccessTokenEndpointBaseURL = janrainSetting.B2C_PTP_RU_AccessToken_EndPoint__c;
                strDirectAccessClientId = janrainSetting.B2C_PTP_DirectAccessClientId__c;
                strDirectAccessClientSecret = janrainSetting.B2C_PTP_DirectAccessClientSecret__c;
                strUpdateProfileEndpoint = janrainSetting.B2C_PTP_Update_Profile_EndPoint__c;
                strRUUpdateProfileEndpoint = janrainSetting.B2C_PTP_RU_Update_Profile_EndPoint__c;
            }
            //authenticate the janrain user's credentials
            
            HttpRequest req = new HttpRequest(); 
            Http h = new Http();  
            JSONGenerator gen = JSON.createGenerator(true);
            gen.writeStartObject();        
            gen.writeStringField('client_id', strClientId);
            gen.writeStringField('locale',janrainLocale);
            gen.writeStringField('flow','signInGlobal');
            gen.writeStringField('flow_version',strFlowVersion);    
            gen.writeStringField('redirect_uri','https://www.google.com');
            gen.writeStringField('response_type','token');
            gen.writeStringField('form','userInformationForm');
            gen.writeStringField('traditionalSignIn_emailAddress',username);
            gen.writeStringField('traditionalSignIn_emailAddressOrMobile',username);
            gen.writeStringField('traditionalSignIn_password',password);
            gen.writeEndObject(); 
                           
            String strBody = gen.getAsString();
            req.setHeader(CONTENT_TYPE, APPLICATION_JSON);
            if(strLocale =='ru_RU')
            {
            req.setEndpoint(strRussiaAuthEndpoint);
            }
            else
            {
            req.setEndpoint(strAuthEndpoint);
            }
            req.setMethod('POST');
            req.setTimeout(50000);
            req.setBody(strBody);
            
            HttpResponse res = h.send(req);
            
            
            String strResponse = res.getBody();
            
            //parse the response
            
            B2C_PTP_JanrainUserInfoResponse janrainUserInfoObj= (B2C_PTP_JanrainUserInfoResponse)JSON.deserialize(strResponse,B2C_PTP_JanrainUserInfoResponse.class);
            if(janrainUserInfoObj != null && janrainUserInfoObj.CaptureUser != null && janrainUserInfoObj.CaptureUser.uuid != null
                    && janrainUserInfoObj.stat == 'ok'){
                
                //uuid from auth response
                strUUID = janrainUserInfoObj.CaptureUser.uuid;
                
                //find sf user
                List<User> listUser = [SELECT Id, B2C_PTP_PageName__c, B2C_PTP_ProductTestId__c 
                       FROM User WHERE FederationIdentifier =: strUUID AND IsActive = true AND UserType = 'CspLitePortal' LIMIT 1];

                
                if(listUser != null && !listUser.isEmpty() && listUser.size() > 0){
                    
                    //user exists, actual login flow, sso flow
                    //get access token
                    //request to get Access token 
                    String endPointForAccessToken;
                    if(strLocale=='ru_RU')
                    {
                    endPointForAccessToken = strRUAccessTokenEndpointBaseURL + UUID_EQUAL + strUUID + CLIENT_ID + strDirectAccessClientId + CLIENT_SECRET + strDirectAccessClientSecret;
                    }
                    else
                    {
                    endPointForAccessToken = strAccessTokenEndpointBaseURL + UUID_EQUAL + strUUID + CLIENT_ID + strDirectAccessClientId + CLIENT_SECRET + strDirectAccessClientSecret;
                    }
                    
                    Http httpObj = new Http();    
                    HttpRequest reqObj = new HttpRequest();
                    reqObj.setHeader(CONTENT_TYPE, APPLICATION_JSON);
                    reqObj.setEndpoint(endPointForAccessToken);
                    reqObj.setMethod('GET');
                    reqObj.setTimeout(50000);
                    HttpResponse responseVal = httpObj.send(reqObj);
                    String accessToken = responseVal.getBody();
                    
                    
                    AccessTokenWrapper accessTokenResponse= (AccessTokenWrapper)JSON.deserialize(accessToken ,AccessTokenWrapper.class);
                    strAccessToken = accessTokenResponse.accessToken;
                   
                    //update the user with page name and testid
                    
                    JSONGenerator genSFUser = JSON.createGenerator(true);
                    genSFUser.writeStartObject();
                  
                    if(enlistOnly == true && (testId != null || testNumber != null)){
                        
                        Product_Test__c pro =[Select Id From Product_Test__c where Product_Test_Number__c =: testNumber Or Id =: testId];
                        genSFUser.writeStringField('B2C_PTP_PageName__c','Enlist');
                        genSFUser.writeStringField('B2C_PTP_ProductTestId__c',pro.Id);
                        
                    }  
                    if(reviewOnly == true && testId != null){
                        genSFUser.writeStringField('B2C_PTP_PageName__c','reviewPage');
                        genSFUser.writeStringField('B2C_PTP_ProductTestId__c',testId);                        
                    }                  
                    genSFUser.writeEndObject();
                    String strSFUserBody = genSFUser.getAsString(); 
                    
                    updateSFUser(strSFUserBody,listUser[0].Id);
                    loginWrapperObj = new B2C_PTP_LoginWrapper(enlistWrapperObj, strAccessToken,false);
                    
                }else{
                    //user does not exists, check for the Person account 
                    Account searchedAccount= new Account();
                    String strOriginalUsername;
                    strEmailId = janrainUserInfoObj.CaptureUser.email;
                    strPersonMobilePhone = janrainUserInfoObj.CaptureUser.primaryAddress.phone;
                    strOtherPhone  = janrainUserInfoObj.CaptureUser.primaryAddress.mobile;
                    strFirstName = janrainUserInfoObj.CaptureUser.givenName;
                    strLastName = janrainUserInfoObj.CaptureUser.familyName;
                    if(
                        (janrainUserInfoObj.CaptureUser.givenName ==null || janrainUserInfoObj.CaptureUser.givenName=='')&&
                        janrainUserInfoObj.CaptureUser.familyName != null &&  
                        janrainUserInfoObj.CaptureUser.familyName != '' )
                        strUserName = janrainUserInfoObj.CaptureUser.familyName;
                     else if
                         (janrainUserInfoObj.CaptureUser.givenName !=null && janrainUserInfoObj.CaptureUser.givenName!=''&&
                         (janrainUserInfoObj.CaptureUser.familyName == null ||  janrainUserInfoObj.CaptureUser.familyName == '' ))
                         strUserName = janrainUserInfoObj.CaptureUser.givenName;
                    else if 
                        (janrainUserInfoObj.CaptureUser.givenName !=null && janrainUserInfoObj.CaptureUser.givenName!=''&&
                         janrainUserInfoObj.CaptureUser.familyName != null &&  janrainUserInfoObj.CaptureUser.familyName != '' )
                         strUserName  = janrainUserInfoObj.CaptureUser.givenName  + ' ' +janrainUserInfoObj.CaptureUser.familyName;
                    else
                        strUserName  = strEmailId;
                    
                    /*Original User name for FLE as Username changes for Japan don't move from below line*/
                      strOriginalUsername=strUserName;
                      
                   if(strlocale=='ja_JP')
                    {                   
                    if(
                        (janrainUserInfoObj.CaptureUser.givenName ==null || janrainUserInfoObj.CaptureUser.givenName=='')&& 
                        janrainUserInfoObj.CaptureUser.familyName != null &&  janrainUserInfoObj.CaptureUser.familyName != '' )
                        strUserName = janrainUserInfoObj.CaptureUser.familyName;
                     else if(janrainUserInfoObj.CaptureUser.givenName !=null && janrainUserInfoObj.CaptureUser.givenName!=''&&
                             (janrainUserInfoObj.CaptureUser.familyName == null ||  janrainUserInfoObj.CaptureUser.familyName == '' ))
                        strUserName = janrainUserInfoObj.CaptureUser.givenName;
                    else if(janrainUserInfoObj.CaptureUser.givenName !=null && janrainUserInfoObj.CaptureUser.givenName!=''&& 
                            janrainUserInfoObj.CaptureUser.familyName != null &&  janrainUserInfoObj.CaptureUser.familyName != '' )
                         strUserName  = janrainUserInfoObj.CaptureUser.familyName  + ' ' +janrainUserInfoObj.CaptureUser.givenName;
                     else
                        strUserName  = strEmailId;
                    }
                    
            if(strlocale=='ja_JP')
            {
                if((janrainUserInfoObj.CaptureUser.familyName == null || janrainUserInfoObj.CaptureUser.familyName == '')
                   && janrainUserInfoObj.CaptureUser.givenName!= null && janrainUserInfoObj.CaptureUser.givenName != '')
                    enlistWrapperObj = new EnlistLoginWrapper(strUUID,strEmailId,strUserName,strErrorMessage,true,false,true,strOriginalUsername);
                if(janrainUserInfoObj.CaptureUser.familyName != null && janrainUserInfoObj.CaptureUser.familyName != ''&& 
                   (janrainUserInfoObj.CaptureUser.givenName== null || janrainUserInfoObj.CaptureUser.givenName == ''))
                    enlistWrapperObj = new EnlistLoginWrapper(strUUID,strEmailId,strUserName,strErrorMessage,false,true,true,strOriginalUsername);
                if((janrainUserInfoObj.CaptureUser.familyName == null || janrainUserInfoObj.CaptureUser.familyName == '')&&
                   (janrainUserInfoObj.CaptureUser.givenName== null || janrainUserInfoObj.CaptureUser.givenName == ''))
                  enlistWrapperObj = new EnlistLoginWrapper(strUUID,strEmailId,strUserName,strErrorMessage,true,true,true,strOriginalUsername);
                if(janrainUserInfoObj.CaptureUser.familyName != null && janrainUserInfoObj.CaptureUser.familyName != ''&& 
                   janrainUserInfoObj.CaptureUser.givenName!= null && janrainUserInfoObj.CaptureUser.givenName != '')
                  enlistWrapperObj = new EnlistLoginWrapper(strUUID,strEmailId,strUserName,strErrorMessage,false,false,true,strOriginalUsername);
            }
           else{
                if((janrainUserInfoObj.CaptureUser.familyName == null || janrainUserInfoObj.CaptureUser.familyName == '')&& 
                   janrainUserInfoObj.CaptureUser.givenName!= null && janrainUserInfoObj.CaptureUser.givenName != '')
                    enlistWrapperObj = new EnlistLoginWrapper(strUUID,strEmailId,strUserName,strErrorMessage,true,false,false,strOriginalUsername);
                if(janrainUserInfoObj.CaptureUser.familyName != null && janrainUserInfoObj.CaptureUser.familyName != ''&& 
                   (janrainUserInfoObj.CaptureUser.givenName== null || janrainUserInfoObj.CaptureUser.givenName == ''))
                    enlistWrapperObj = new EnlistLoginWrapper(strUUID,strEmailId,strUserName,strErrorMessage,false,true,false,strOriginalUsername);
               if((janrainUserInfoObj.CaptureUser.familyName == null || janrainUserInfoObj.CaptureUser.familyName == '')&&
                  (janrainUserInfoObj.CaptureUser.givenName== null || janrainUserInfoObj.CaptureUser.givenName == ''))
                 enlistWrapperObj = new EnlistLoginWrapper(strUUID,strEmailId,strUserName,strErrorMessage,true,true,false,strOriginalUsername);
                if(janrainUserInfoObj.CaptureUser.familyName != null && janrainUserInfoObj.CaptureUser.familyName != ''&&
                   janrainUserInfoObj.CaptureUser.givenName!= null && janrainUserInfoObj.CaptureUser.givenName != '')
                  enlistWrapperObj = new EnlistLoginWrapper(strUUID,strEmailId,strUserName,strErrorMessage,false,false,false,strOriginalUsername);
           }
           
                    if(enlistOnly == true){
                        loginWrapperObj = new B2C_PTP_LoginWrapper(enlistWrapperObj, strAccessToken,false);
                    }else{
                        loginWrapperObj = new B2C_PTP_LoginWrapper(enlistWrapperObj, strAccessToken,true);                                              
                    }
                    //get person account using uuid    
                   if(strLastName=='' || strLastName==null)  
                        strLastName=System.Label.B2C_PTP_LastNameUnavailable;
                   if(strFirstName=='' || strFirstName==null)  
                      strFirstName=System.Label.B2C_PTP_FirstNameUnavailable;
                   if(strFirstName!=null && strFirstName!='' && strLastName!='' && strLastName!=null && strEmailId!='' &&  strEmailId!=null)
                         strFLE=strFirstName+strLastName+strEmailId;           
                         searchedAccount = B2C_PTP_JanRainRegistration.getValidAccountForLogin(strUUID,strFLE,strFirstName, strLastName, strEmailId,strPersonMobilePhone,strOtherPhone);
                    if(searchedAccount != null){
                          enrichAccount(janrainUserInfoObj,null,searchedAccount,strLocale,strOwnerId);  
                    }else{
                        if(janrainUserInfoObj.CaptureUser.primaryAddress != null){
                            Account accObj = new Account();
                            if(janrainUserInfoObj.CaptureUser.primaryAddress.phone!=null)
                            accObj.PersonMobilePhone = janrainUserInfoObj.CaptureUser.primaryAddress.phone;
                            if(janrainUserInfoObj.CaptureUser.primaryAddress.address1!=null)
                            accObj.ShippingStreet = janrainUserInfoObj.CaptureUser.primaryAddress.address1;
                            if(strlocale!='ru_RU'){
                            accObj.PersonOtherStreet = janrainUserInfoObj.CaptureUser.primaryAddress.address1;
                            }
                            if(janrainUserInfoObj.CaptureUser.primaryAddress.houseNumber != null && janrainUserInfoObj.CaptureUser.primaryAddress.houseNumber != ''){
                                accObj.ShippingStreet = accObj.ShippingStreet + ','+janrainUserInfoObj.CaptureUser.primaryAddress.houseNumber;
                            if(strlocale!='ru_RU'){
                                accObj.PersonOtherStreet = accObj.PersonOtherStreet + ',' +janrainUserInfoObj.CaptureUser.primaryAddress.houseNumber;
                            }
                            }
                            
                            accObj.ShippingCity = janrainUserInfoObj.CaptureUser.primaryAddress.city;          
                            accObj.ShippingPostalCode = janrainUserInfoObj.CaptureUser.primaryAddress.zip;
                            //Checking if country code RW and making it to Saudi Arabia US 47843 @Rahul Sharma
                            if(janrainUserInfoObj.CaptureUser.primaryAddress.country == 'RW')    
                            {
                            accObj.ShippingCountryCode = 'SA';
                            }
                            else
                            {                                       
                            accObj.ShippingCountryCode = janrainUserInfoObj.CaptureUser.primaryAddress.country;
                            }
                            if(janrainUserInfoObj.CaptureUser.receiveMarketingEmail == true){
                                accObj.Permission_Granted__c = OPT_IN;
                            }else{
                                accObj.Permission_Granted__c = OPT_OUT;                       
                            }
                            
                            if(strlocale!='ru_RU'){
                            accObj.PersonOtherCity = janrainUserInfoObj.CaptureUser.primaryAddress.city;
                            accObj.PersonOtherPostalCode = janrainUserInfoObj.CaptureUser.primaryAddress.zip;
                            }
                            //Checking if country code RW and making it to Saudi Arabia US 47843 @Rahul Sharma
                            if(janrainUserInfoObj.CaptureUser.primaryAddress.country == 'RW')    
                            {
                            accObj.PersonOtherCountryCode = 'SA';
                            }
                            else
                            {
                            if(strlocale!='ru_RU'){
                            accObj.PersonOtherCountryCode = janrainUserInfoObj.CaptureUser.primaryAddress.country;
                            }
                            }
                            if(janrainUserInfoObj.CaptureUser.uuid!=null)
                            accObj.UUID__c = janrainUserInfoObj.CaptureUser.uuid;
                            accObj.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Person Account').getRecordTypeId();
                             
                            if(janrainUserInfoObj.CaptureUser.familyName!=null && janrainUserInfoObj.CaptureUser.familyName!='')
                              accObj.lastName =  janrainUserInfoObj.CaptureUser.familyName;
                            else
                            accObj.lastName =System.Label.B2C_PTP_LastNameUnavailable;
                            if(janrainUserInfoObj.CaptureUser.givenName!=null && janrainUserInfoObj.CaptureUser.givenName!='')                         
                                accObj.firstName = janrainUserInfoObj.CaptureUser.givenName;
                            else
                                accObj.firstName = System.Label.B2C_PTP_FirstNameUnavailable;
                            accObj.PersonEmail = strEmailId;
                            accObj.OwnerId = strOwnerId;
                            accobj.Locale__c= strlocale;
                            insert accObj;
                        }
                    }          
                }
            }else{
                //parse the error and display   
                system.debug('***Janrain user not authenticated : Error');              
                if(janrainUserInfoObj != null && janrainUserInfoObj.stat == 'error'){
                     strErrorMessage = janrainUserInfoObj.error_description;
                    if(janrainUserInfoObj.InvalidFields != null &&
                       janrainUserInfoObj.InvalidFields.userInformationForm != null && janrainUserInfoObj.InvalidFields.userInformationForm[0] != null){                
                            strErrorMessage = janrainUserInfoObj.InvalidFields.userInformationForm[0];
                            enlistWrapperObj = new EnlistLoginWrapper(strUUID,strEmailId,strUserName,strErrorMessage,false,false,false,strUserName);
                            loginWrapperObj = new B2C_PTP_LoginWrapper(enlistWrapperObj, strAccessToken,false);
                    }
                }
            }
        }catch(Exception exc){
            strErrorMessage =  exc.getMessage(); 
            system.debug('***login strErrorMessage:'+strErrorMessage );
            System.debug('Error Cause==='+exc.getCause()+'Error Line no==='+exc.getLineNumber()+'Error Message==='+exc.getMessage()+'Error Message getTypeName=='+exc.getTypeName());
            enlistWrapperObj = new EnlistLoginWrapper(strUUID,strEmailId,strUserName,strErrorMessage,false,false,false,strUserName);
            loginWrapperObj = new B2C_PTP_LoginWrapper(enlistWrapperObj, strAccessToken,false);
            system.debug('***in catch enlistWrapperObj:'+enlistWrapperObj);      
       }
       return loginWrapperObj ;
    }
    
    
    public class B2C_PTP_LoginWrapper{
        @AuraEnabled
        public EnlistLoginWrapper enlistLoginWrapObj;
        @AuraEnabled
        public String strAccessToken;
        @AuraEnabled
        public Boolean dummyUserLogin;
        @AuraEnabled
        public String testId;
        public B2C_PTP_LoginWrapper(EnlistLoginWrapper enlistLoginWrapObj, String strAccessToken, Boolean dummyUserLogin){
            this.enlistLoginWrapObj = enlistLoginWrapObj;
            this.strAccessToken = strAccessToken;
            this.dummyUserLogin = dummyUserLogin;
        }
    }
    
    
    @future(callout=true)
    public static void updateSFUser(String strBody,Id userId)
    {    
        B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting();
        
        String strPatchUserName, strPatchPwd, strPatchEndPoint;
        if(janrainSetting != null){
            strPatchUserName = janrainSetting.B2C_PTP_PatchIntegrationUserName__c;
            strPatchPwd = janrainSetting.B2C_PTP_PatchIntegrationUserPwd__c;
            strPatchEndPoint= janrainSetting.B2C_PTP_PatchEndpoint__c;
            
        }
        strPatchEndPoint = strPatchEndPoint+'User/';
        
        Http h1 = new Http();
        HttpRequest req1 = new HttpRequest();
        req1.setHeader('Authorization', 'OAuth ' + LightningLoginFormController.loginIntegrationUser(strPatchUserName,strPatchPwd));
        req1.setHeader(CONTENT_TYPE, APPLICATION_JSON);
        req1.setEndpoint(strPatchEndPoint+userId+'?_HttpMethod=PATCH');
        req1.setBody(strBody);
        req1.setMethod('POST');
        HttpResponse res1 = h1.send(req1); 

        
    }

    
    @AuraEnabled
    public static Boolean getIsUsernamePasswordEnabled() {
        Auth.AuthConfiguration authConfig = getAuthConfig();
        return authConfig.getUsernamePasswordEnabled();
        
    }

    @AuraEnabled
    public static Boolean getIsSelfRegistrationEnabled() {
        Auth.AuthConfiguration authConfig = getAuthConfig();
        return authConfig.getSelfRegistrationEnabled();
    }

    @AuraEnabled
    public static String getSelfRegistrationUrl() {
        Auth.AuthConfiguration authConfig = getAuthConfig();
        if (authConfig.getSelfRegistrationEnabled()) {
            return authConfig.getSelfRegistrationUrl();
        }
        return null;
    }

    @AuraEnabled
    public static String getForgotPasswordUrl() {
        Auth.AuthConfiguration authConfig = getAuthConfig();
        return authConfig.getForgotPasswordUrl();
    }
    
    private static Auth.AuthConfiguration getAuthConfig(){
        Id networkId = Network.getNetworkId();
        Auth.AuthConfiguration authConfig = new Auth.AuthConfiguration(networkId,'');
        return authConfig;
    }
    public static String loginIntegrationUser(String username, String password){
      if(!Test.isRunningTest()){
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setHeader('SOAPAction', '""');
        req.setHeader('Accept', 'text/xml');
        req.setHeader(CONTENT_TYPE,'text/xml;charset=utf-8');
        req.setMethod('POST');
        req.setEndpoint(Label.B2C_SFDC_Server_URL+'services/Soap/u/36.0');
        req.setBody('<Envelope xmlns="http://schemas.xmlsoap.org/soap/envelope/"><Header/><Body><login xmlns="urn:partner.soap.sforce.com">'+
                    '<username>' + username + '</username><password>' + password + '</password></login></Body></Envelope>');
        Dom.XmlNode resultElmt = (h.send(req).getBodyDocument().getRootElement()
            .getChildElement('Body','http://schemas.xmlsoap.org/soap/envelope/')
            .getChildElement('loginResponse',PARTNER_SOAP_FORCE)
            .getChildElement('result',PARTNER_SOAP_FORCE));     
   
        return resultElmt.getChildElement('sessionId',PARTNER_SOAP_FORCE).getText();
        }else{
            return null;
         }
    }
    
    public class LoginHistoryResponse{
        public Integer totalSize;
        public boolean done;
        public records[] records;
    }
    
    public class Records{
        public String Status;
    }   
    
    @AuraEnabled
      public static void enrichAccount(
          B2C_PTP_JanrainUserInfoResponse janrainUserInfoObj,B2C_PTP_UserProfileController.B2C_PTP_JanrainUserProfile janrainUserInfoObjresults ,
          Account accobj,String strLocale,String strOwnerId ) {                                     
      String typeOfProducts;
      Boolean updateAccount = false;   
      try{
      
      if(janrainUserInfoObj!= null){
                    if(janrainUserInfoObj.CaptureUser.givenName != null && accobj.FirstName== null &&
                       janrainUserInfoObj.CaptureUser.givenName != '' && accobj.LastName!=System.Label.B2C_PTP_FirstNameUnavailable){       
                    accobj.FirstName= janrainUserInfoObj.CaptureUser.givenName;
                    updateAccount = true;
                    }
                   if(janrainUserInfoObj.CaptureUser.familyName != null && accobj.LastName== null &&
                      janrainUserInfoObj.CaptureUser.familyName != '' && accobj.LastName!=System.Label.B2C_PTP_LastNameUnavailable){
                    accobj.LastName= janrainUserInfoObj.CaptureUser.familyName;
                    updateAccount = true;
                    }
                   if((janrainUserInfoObj.CaptureUser.uuid != null && accobj.UUID__c== null) ||  accobj.UUID__c != janrainUserInfoObj.CaptureUser.uuid ){
                    accobj.UUID__c= janrainUserInfoObj.CaptureUser.uuid;
                    updateAccount = true;
                    }
                   if(janrainUserInfoObj.CaptureUser.primaryAddress.mobile != null && accobj.PersonOtherPhone == null){
                    accobj.personOtherPhone = janrainUserInfoObj.CaptureUser.primaryAddress.mobile;
                    updateAccount = true;    
                   }                     
                   if(janrainUserInfoObj.CaptureUser.primaryAddress.phone != null &&  accobj.PersonMobilePhone == null){
                    accobj.PersonMobilePhone = janrainUserInfoObj.CaptureUser.primaryAddress.phone;
                    updateAccount = true;
                    }
                   if(accobj.ShippingCountryCode == null && janrainUserInfoObj.CaptureUser.primaryAddress.country != null){
                    accobj.ShippingCountryCode= janrainUserInfoObj.CaptureUser.primaryAddress.country;
                    updateAccount = true;
                    }
                   if(accobj.PersonOtherCountryCode == null && janrainUserInfoObj.CaptureUser.primaryAddress.country != null){
                    accobj.PersonOtherCountryCode= janrainUserInfoObj.CaptureUser.primaryAddress.country;
                    updateAccount = true;
                    } 
                   if(accobj.ShippingStreet== null && (janrainUserInfoObj.CaptureUser.primaryAddress.address1!= null || janrainUserInfoObj.CaptureUser.primaryAddress.houseNumber != null)){
                   if(janrainUserInfoObj.CaptureUser.primaryAddress.address1 != null){
                    accobj.ShippingStreet= janrainUserInfoObj.CaptureUser.primaryAddress.address1;
                    }
                    if(janrainUserInfoObj.CaptureUser.primaryAddress.houseNumber != null){
                    accobj.ShippingStreet= accObj.ShippingStreet+ ',' +janrainUserInfoObj.CaptureUser.primaryAddress.houseNumber;                    
                    }
                    updateAccount = true;
                    }
                   if(accobj.PersonOtherStreet == null && (janrainUserInfoObj.CaptureUser.primaryAddress.address1!= null || janrainUserInfoObj.CaptureUser.primaryAddress.houseNumber != null)){
                    if(janrainUserInfoObj.CaptureUser.primaryAddress.address1 != null){
                    accobj.PersonOtherStreet= janrainUserInfoObj.CaptureUser.primaryAddress.address1;
                    }
                    if(janrainUserInfoObj.CaptureUser.primaryAddress.houseNumber != null){
                        accobj.PersonOtherStreet= accObj.PersonOtherStreet + ',' +janrainUserInfoObj.CaptureUser.primaryAddress.houseNumber;                    
                    }
                    updateAccount = true;
                    } 
                   
                   if(accobj.ShippingCity== null && janrainUserInfoObj.CaptureUser.primaryAddress.city!= null){
                    accobj.ShippingCity= janrainUserInfoObj.CaptureUser.primaryAddress.city;
                    updateAccount = true;
                    } 
                   if(accobj.PersonOtherCity== null && janrainUserInfoObj.CaptureUser.primaryAddress.city!= null){
                    accobj.PersonOtherCity= janrainUserInfoObj.CaptureUser.primaryAddress.city;
                    updateAccount = true;
                    } 
                   if(accobj.ShippingPostalCode== null && janrainUserInfoObj.CaptureUser.primaryAddress.zip!= null){
                    accobj.ShippingPostalCode= janrainUserInfoObj.CaptureUser.primaryAddress.zip;
                    updateAccount = true;
                    }
                   if(accobj.PersonOtherPostalCode== null && janrainUserInfoObj.CaptureUser.primaryAddress.zip!= null){
                    accobj.PersonOtherPostalCode= janrainUserInfoObj.CaptureUser.primaryAddress.zip;
                    updateAccount = true;
                    }
                   if(accobj.B2C_PTP_State_Province__c== null && janrainUserInfoObj.CaptureUser.primaryAddress.state!= null){
                    accobj.B2C_PTP_State_Province__c= janrainUserInfoObj.CaptureUser.primaryAddress.state;
                    updateAccount = true;
                    }              
                   if(janrainUserInfoObj.CaptureUser.email != null && accobj.personemail== null){
                    accobj.personemail= janrainUserInfoObj.CaptureUser.email;
                    updateAccount = true;
                    }
                   if(accobj.Locale__c!= strLocale || accobj.Locale__c== null){
                    accobj.Locale__c= strLocale;
                    updateAccount = true;
                    }
                   if(janrainUserInfoObj.CaptureUser.gender != null && (accobj.Salutation != 'Mr.' && accobj.Salutation != 'Ms.' )){
                       if(janrainUserInfoObj.CaptureUser.gender == 'Male'){
                        accobj.Salutation= 'Mr.';
                         updateAccount = true;
                        } else if(janrainUserInfoObj.CaptureUser.gender == 'Female'){
                            accobj.Salutation= 'Ms.';
                             updateAccount = true;
                        }
                    }
                   
                   if(accobj.Permission_Granted__c == null || accobj.Permission_Granted__c == 'Never Contact' || accobj.Permission_Granted__c == 'Not Asked'){
                       if(janrainUserInfoObj.CaptureUser.receiveMarketingEmail == true){
                        accobj.Permission_Granted__c= OPT_IN;
                        } else {
                            accobj.Permission_Granted__c= OPT_OUT; 
                        }
                    updateAccount = true;
                    }
                    if(janrainUserInfoObj != null && janrainUserInfoObj.CaptureUser.ConsumerInterests != null && janrainUserInfoObj.CaptureUser.ConsumerInterests.size() > 0 ){                        
                        
                            for(Integer i=0; i<janrainUserInfoObj.CaptureUser.ConsumerInterests.size(); i++){
                            typeOfProducts = typeOfProducts + janrainUserInfoObj.CaptureUser.ConsumerInterests[i].topicValue + ';' ;                               
                            }
                            if(typeOfProducts.length()>5){
                                typeOfProducts = typeOfProducts.substring(4,typeOfProducts.length()-1);
                            }
                            if(typeOfProducts != null && accobj.Type_of_products__c == null){
                                accobj.Type_of_products__c = typeOfProducts ;
                                updateAccount = true;
                            }
                        }    
                    
                    }
              
              
              if(janrainUserInfoObjresults != null){
                  if(janrainUserInfoObjresults.results[0].givenName != null && accobj.FirstName== null){
                    accobj.FirstName= janrainUserInfoObjresults.results[0].givenName;
                    updateAccount = true;
                    }
                   if(janrainUserInfoObjresults.results[0].familyName != null && accobj.LastName== null){
                    accobj.LastName= janrainUserInfoObjresults.results[0].familyName;
                    updateAccount = true;
                    }
                   if(janrainUserInfoObjresults.results[0].primaryAddress.phone != null && accobj.PersonMobilePhone == null){
                    accobj.PersonMobilePhone = janrainUserInfoObjresults.results[0].primaryAddress.phone;
                    updateAccount = true;
                    }
                   if(accobj.ShippingCountryCode== null && janrainUserInfoObjresults.results[0].primaryAddress.country != null){
                    accobj.ShippingCountryCode= janrainUserInfoObjresults.results[0].primaryAddress.country;
                    updateAccount = true;
                    }
                   if(accobj.PersonOtherCountryCode == null && janrainUserInfoObjresults.results[0].primaryAddress.country != null){
                    accobj.PersonOtherCountryCode = janrainUserInfoObjresults.results[0].primaryAddress.country;
                    updateAccount = true;
                    }
                   if(accobj.ShippingStreet== null && (janrainUserInfoObjresults.results[0].primaryAddress.address1!= null || janrainUserInfoObjresults.results[0].primaryAddress.houseNumber != null)){
                    if(janrainUserInfoObjresults.results[0].primaryAddress.address1!= null){
                    accobj.ShippingStreet= janrainUserInfoObjresults.results[0].primaryAddress.address1;
                    }
                        if(janrainUserInfoObjresults.results[0].primaryAddress.houseNumber != null){
                      accObj.ShippingStreet = accObj.ShippingStreet + ','+janrainUserInfoObjresults.results[0].primaryAddress.houseNumber;
                        }
                    updateAccount = true;
                    }
                   if(accobj.PersonOtherStreet== null &&
                      (janrainUserInfoObjresults.results[0].primaryAddress.address1!= null ||
                       janrainUserInfoObjresults.results[0].primaryAddress.houseNumber != null )){
                    if(janrainUserInfoObjresults.results[0].primaryAddress.address1!= null){
                    accobj.PersonOtherStreet= janrainUserInfoObjresults.results[0].primaryAddress.address1;
                    }
                        if(janrainUserInfoObjresults.results[0].primaryAddress.houseNumber != null){
                        accobj.PersonOtherStreet= accObj.PersonOtherStreet + ',' +janrainUserInfoObjresults.results[0].primaryAddress.houseNumber;
                    }
                   updateAccount = true;
                    } 
                   
                   
                   if(accobj.ShippingCity== null && janrainUserInfoObjresults.results[0].primaryAddress.city!= null){
                    accobj.ShippingCity= janrainUserInfoObjresults.results[0].primaryAddress.city;
                    updateAccount = true;
                    } 
                   if(accobj.PersonOtherCity== null && janrainUserInfoObjresults.results[0].primaryAddress.city!= null){
                    accobj.PersonOtherCity= janrainUserInfoObjresults.results[0].primaryAddress.city;
                    updateAccount = true;
                    } 
                   if(accobj.ShippingPostalCode== null && janrainUserInfoObjresults.results[0].primaryAddress.zip!= null){
                    accobj.ShippingPostalCode= janrainUserInfoObjresults.results[0].primaryAddress.zip;
                    updateAccount = true;
                    }
                   if(accobj.PersonOtherPostalCode== null && janrainUserInfoObjresults.results[0].primaryAddress.zip!= null){
                    accobj.PersonOtherPostalCode= janrainUserInfoObjresults.results[0].primaryAddress.zip;
                    updateAccount = true;
                    }
                   if(accobj.B2C_PTP_State_Province__c== null && janrainUserInfoObjresults.results[0].primaryAddress.state!= null){
                    accobj.B2C_PTP_State_Province__c= janrainUserInfoObjresults.results[0].primaryAddress.state;
                    updateAccount = true;
                    }                 
                   if(janrainUserInfoObjresults.results[0].email != null && accobj.personemail== null){
                    accobj.personemail= janrainUserInfoObjresults.results[0].email;
                    updateAccount = true;
                    }
                   if(accobj.Locale__c!= strLocale || accobj.Locale__c== null){
                    accobj.Locale__c= strLocale;
                    updateAccount = true;
                    }
                    
                    if(janrainUserInfoObjresults.results[0].gender != null && (accobj.Salutation != 'Mr.' && accobj.Salutation != 'Ms.' )){
                       if(janrainUserInfoObjresults.results[0].gender == 'Male'){
                        accobj.Salutation= 'Mr.';
                        updateAccount = true;
                        } else if(janrainUserInfoObjresults.results[0].gender == 'Female'){
                            accobj.Salutation= 'Ms.';
                            updateAccount = true;
                        }
                    }
                   if(accobj.Permission_Granted__c == null || accobj.Permission_Granted__c == 'Never Contact' || accobj.Permission_Granted__c == 'Not Asked'){
                       if(janrainUserInfoObjresults.results[0].receiveMarketingEmail == true){
                        accobj.Permission_Granted__c= OPT_IN;
                        } else {
                            accobj.Permission_Granted__c= OPT_OUT; 
                        }
                        updateAccount = true;
                    }
                    if(janrainUserInfoObjresults!= null && janrainUserInfoObjresults.results[0].ConsumerInterests != null && janrainUserInfoObjresults.results[0] != null && janrainUserInfoObjresults.results[0].ConsumerInterests.size() > 0){                        
                        
                            for(Integer i=0; i<janrainUserInfoObjresults.results[0].ConsumerInterests.size(); i++){
                            typeOfProducts = typeOfProducts + janrainUserInfoObjresults.results[0].ConsumerInterests[i].topicValue + ';' ;                               
                            }
                            if(typeOfProducts.length()>5){ typeOfProducts = typeOfProducts.substring(4,typeOfProducts.length()-1);
                            }
                            if(typeOfProducts != null && accobj.Type_of_products__c == null){
                                accobj.Type_of_products__c = typeOfProducts ;
                                updateAccount = true;
                            }
                        }    
                    
                    }                   
              
              
              if(updateAccount == true){
                    try{
                       update accobj; 
                       } 
                 Catch(DmlException e){
                 System.debug('A DML error occurs at accobj'+ e.getMessage());
                   }     
               }                                                      
                                              
      }catch(Exception exc){
              String strMessage ;
             strMessage = exc.getMessage();
             system.debug('----> Catch strMessage '+ strMessage );
      }
     }
    
    public class EnlistLoginWrapper{
        @AuraEnabled
        public String strUUID;
        @AuraEnabled
        public String strEmailId;
        @AuraEnabled
        public String strUserName;
        @AuraEnabled
        public String strErrorMessage; 
        @AuraEnabled
        public Boolean lastNameNull; 
        @AuraEnabled
        public Boolean firstNameNull; 
        @AuraEnabled
        public Boolean japanLocale; 
        @AuraEnabled
        public String ogstrUserName; 
        
        public EnlistLoginWrapper(String strUUID, String strEmailId, String strUserName, String strErrorMessage,Boolean lastNameNull,Boolean firstNameNull,Boolean japanLocale,String ogstrUserName){
            this.strUUID = strUUID ;
            this.strEmailId = strEmailId;
            this.strUserName = strUserName;
            this.strErrorMessage = strErrorMessage;
            this.lastNameNull=lastNameNull;
            this.firstNameNull=firstNameNull;
            this.japanLocale=japanLocale;
            this.ogstrUserName=ogstrUserName;
        }
    }
    
    @AuraEnabled
    public static ForgotPasswordWrapper janrainForgotPassword(String emailAddress,String strLocale,String strLanguage) {
        String strSuccessMessage;
        String strErrorMessage;
        String strClientId;
        String strFlowVersion;
        ForgotPasswordWrapper wrapperObj;
        String janrainLocale;
        String strForgotPasswordEndpoint;
        String strRUForgotPasswordEndpoint;
        String userName;
        B2C_PTP_JanrainForgotPasswordUserInfoResponse janrainUserInfoObj;
        try{              
            userName = emailAddress;
             /* 
                 Description: Encrypt the username in the password reset URL
                 Author: Rahul Sharma
                 US: US291211
          */
             Blob key = Blob.valueOf('J4Oq5Drxj09ctrLW5k6y6fjl2N5Er8iW');
             Blob data = Blob.valueOf(userName);
             Blob encryptedData = Crypto.encryptWithManagedIV('AES256', key, data);
             String encodedCipherUserName = EncodingUtil.base64Encode(encryptedData);
            //encyption ends
            B2C_PTP_Community_URL__c commurl =B2C_PTP_Community_URL__c.getInstance();
            String baseurl = commurl.B2C_PTP_Community_URL_Address__c;
            String redirect_url = baseurl + '?language=' + strLanguage + '&locale='  + strLocale + '&page=forgotPwdPage&naemUesr=' + encodedCipherUserName ;
            //authenticate against janrain
            if(strLocale != null && strLocale.contains('_')){
                janrainLocale = strLocale.replace('_','-');
            }
            List<B2C_JanRainSetting__c> listJanRainSetting = B2C_JanRainSetting__c.getall().values();
            if(listJanRainSetting != null && listJanRainSetting.size() > 0 && listJanRainSetting[0] != null){
                strClientId = listJanRainSetting[0].B2C_PTP_Registration_ClientId__c;
                strFlowVersion = listJanRainSetting[0].B2C_PTP_Registration_FlowVersion__c;
                strForgotPasswordEndpoint = listJanRainSetting[0].B2C_PTP_ForgotPassword_EndPoint__c;   
                strRUForgotPasswordEndpoint = listJanRainSetting[0].B2C_PTP_ForgotPassword_EndPoint__c;             
            }
            HttpRequest req = new HttpRequest(); 
            Http h = new Http();  
            JSONGenerator gen = JSON.createGenerator(true);
            gen.writeStartObject();        
            gen.writeStringField('client_id', strClientId);
            gen.writeStringField('locale',janrainLocale);
            gen.writeStringField('flow','signIn');
            gen.writeStringField('flow_version',strFlowVersion); 
            gen.writeStringField('redirect_uri',redirect_url);
            gen.writeStringField('form','forgotPasswordForm');
            gen.writeStringField('forgotPassword_emailAddress',emailAddress);
            gen.writeEndObject();                
            String strBody = gen.getAsString();
            req.setHeader(CONTENT_TYPE, APPLICATION_JSON);
            req.setEndpoint(strForgotPasswordEndpoint);
            req.setMethod('POST');
            req.setTimeout(50000);
            req.setBody(strBody);
            HttpResponse res = h.send(req);
            String strResponse = res.getBody();
            janrainUserInfoObj= (B2C_PTP_JanrainForgotPasswordUserInfoResponse)JSON.deserialize(strResponse,B2C_PTP_JanrainForgotPasswordUserInfoResponse.class);
            if(janrainUserInfoObj != null && janrainUserInfoObj.stat == 'ok'){
                system.debug('Email sent');
 
            }
            else{
                //parse the error and display                 
                if(janrainUserInfoObj != null && janrainUserInfoObj.stat == 'error'){
                     strErrorMessage = janrainUserInfoObj.error_description;
                     if(janrainUserInfoObj.InvalidFields != null && janrainUserInfoObj.InvalidFields.forgotPassword_emailAddress != null
                        && janrainUserInfoObj.InvalidFields.forgotPassword_emailAddress[0] != null){                
                            strErrorMessage = janrainUserInfoObj.InvalidFields.forgotPassword_emailAddress[0];
                    }
                    if(janrainUserInfoObj.InvalidFields != null && janrainUserInfoObj.InvalidFields.forgotPasswordForm != null &&
                       janrainUserInfoObj.InvalidFields.forgotPasswordForm[0] != null){                
                            strErrorMessage = janrainUserInfoObj.InvalidFields.forgotPasswordForm[0];
                    }
                }
            }
            wrapperObj = new ForgotPasswordWrapper(strSuccessMessage,strErrorMessage,janrainUserInfoObj);
            return wrapperObj;
        }
        catch (Exception ex) {
            strErrorMessage =  ex.getMessage(); 
           wrapperObj = new ForgotPasswordWrapper(strSuccessMessage,strErrorMessage,janrainUserInfoObj);
            system.debug('***catch wrapperObj:'+wrapperObj);
            return wrapperObj;
        }
}

     @AuraEnabled
    public static ForgotPasswordWrapper janrainConfirmPassword(String passwordField,String cnfpasswordField, 
                                      String strLocale,String strLanguage,String strCode,String emailAddress){
        String strSuccessMessage;
        String strErrorMessage;
        String strClientId;
        String strFlowVersion;
        
        String strUUID;
        ForgotPasswordWrapper wrapperObj;
        String janrainLocale;
        String endPointForAccessToken;
        String strAccessTokenEndpointBaseURL;
        String strDirectAccessClientId;
        String strDirectAccessClientSecret;
        String strUpdateProfileEndpoint;
        String endPointForUUID;
        String strConsumerData;
        String emailID;
        
        B2C_PTP_JanrainForgotPasswordUserInfoResponse janrainUserInfoObj;
        try{              
           
            /* 
                 Description: Decrypt the username in the password reset URL
                 Author: Rahul Sharma
                 US: US291211
          */
             emailID = emailAddress.replace('%2F','/');
             Blob key = Blob.valueOf('J4Oq5Drxj09ctrLW5k6y6fjl2N5Er8iW');
             Blob data = EncodingUtil.base64Decode(emailID);
             Blob decryptedData = Crypto.decryptWithManagedIV('AES256', key, data);
             string decryptedEmail = decryptedData.toString();
           // Decrpyt Ends
           
            if(strLocale != null && strLocale.contains('_')){
                janrainLocale = strLocale.replace('_','-');
            }
            
          
                        
             List<B2C_JanRainSetting__c> listJanRainSetting = B2C_JanRainSetting__c.getall().values();
            if(listJanRainSetting != null && listJanRainSetting.size() > 0 && listJanRainSetting[0] != null){
                strClientId = listJanRainSetting[0].B2C_PTP_Registration_ClientId__c;
                strFlowVersion = listJanRainSetting[0].B2C_PTP_Confirm_Password_FlowVersion__c;
                strAccessTokenEndpointBaseURL = listJanRainSetting[0].B2C_PTP_AccessToken_EndPoint__c;
                strDirectAccessClientId = listJanRainSetting[0].B2C_PTP_DirectAccessClientId__c;
                strDirectAccessClientSecret = listJanRainSetting[0].B2C_PTP_DirectAccessClientSecret__c;
                strUpdateProfileEndpoint = listJanRainSetting[0].B2C_PTP_Update_Profile_EndPoint__c;
                strConsumerData = listJanRainSetting[0].B2C_URL__c;
                
            }            
             if(decryptedEmail != null){
             endPointForUUID =  strConsumerData + '&filter=email=%27' + decryptedEmail + '%27&client_id=' + strDirectAccessClientId  + CLIENT_SECRET + strDirectAccessClientSecret ;  
            Http httpObj = new Http();    
            HttpRequest reqObj = new HttpRequest();
            reqObj.setHeader(CONTENT_TYPE, APPLICATION_JSON);
            reqObj.setEndpoint(endPointForUUID);
            reqObj.setMethod('GET');
            reqObj.setTimeout(50000);
            HttpResponse responseVal = httpObj.send(reqObj);
            String strResultResponse = responseVal.getBody();
                 B2C_PTP_UserProfileController.B2C_PTP_JanrainUserProfile janrainUserUuidObj= 
                     (B2C_PTP_UserProfileController.B2C_PTP_JanrainUserProfile)JSON.deserialize(strResultResponse,
                      B2C_PTP_UserProfileController.B2C_PTP_JanrainUserProfile.class);               

                 strUUID  = janrainUserUuidObj.results[0].uuid;
             }
            
            if(strUUID != null){
            
            endPointForAccessToken = strAccessTokenEndpointBaseURL + UUID_EQUAL + strUUID + CLIENT_ID + strDirectAccessClientId + CLIENT_SECRET + strDirectAccessClientSecret ;
            
                  
            //request to get Access token
            Http httpObj = new Http();    
            HttpRequest reqObj = new HttpRequest();
            reqObj.setHeader(CONTENT_TYPE, APPLICATION_JSON);
            reqObj.setEndpoint(endPointForAccessToken);
            reqObj.setMethod('GET');
            reqObj.setTimeout(50000);
            HttpResponse responseVal = httpObj.send(reqObj);
            String strAccessTokenResponse = responseVal.getBody();
            AccessTokenWrapper accessTokenResponse= (AccessTokenWrapper)JSON.deserialize(strAccessTokenResponse ,AccessTokenWrapper.class);
            String strAccessToken = accessTokenResponse.accessToken;
            
            //request for reset password
            Http h = new Http();    
            HttpRequest req = new HttpRequest();
            JSONGenerator gen = JSON.createGenerator(true);
            gen.writeStartObject();
            gen.writeStringField('client_id', strClientId);
            gen.writeStringField('flow', 'signInGlobal');
            gen.writeStringField('flow_version', strFlowVersion);
            gen.writeStringField('locale',janrainLocale);
            gen.writeStringField('form','newPasswordForm');
            gen.writeStringField('newPassword',passwordField);
            gen.writeStringField('newPasswordConfirm',cnfpasswordField);
            
            gen.writeStringField('access_token',strAccessToken);
                    
            
            gen.writeEndObject();                
            String strBody = gen.getAsString();
            req.setHeader(CONTENT_TYPE, APPLICATION_JSON);
            req.setEndpoint(strUpdateProfileEndpoint);
            req.setMethod('POST');
            req.setTimeout(50000);
            req.setBody(strBody);
            HttpResponse res = h.send(req);
            String strResponse = res.getBody();
            janrainUserInfoObj= (B2C_PTP_JanrainForgotPasswordUserInfoResponse)JSON.deserialize(strResponse,B2C_PTP_JanrainForgotPasswordUserInfoResponse.class);
            if(janrainUserInfoObj != null && janrainUserInfoObj.stat == 'ok'){
                // Placeholder for future logic when processing Janrain user info
            }
            else{
                //parse the error and display                 
                if(janrainUserInfoObj != null && janrainUserInfoObj.stat == 'error'){
                     strErrorMessage = janrainUserInfoObj.error_description;
                     if(janrainUserInfoObj.InvalidFields != null && janrainUserInfoObj.InvalidFields.newPasswordForm != null &&
                        janrainUserInfoObj.InvalidFields.newPasswordForm[0] != null){                
                            strErrorMessage = janrainUserInfoObj.InvalidFields.newPasswordForm[0];
                           }
                }
            }
            wrapperObj = new ForgotPasswordWrapper(strSuccessMessage,strErrorMessage,janrainUserInfoObj);
            return wrapperObj;
            }
            
            
            strErrorMessage = 'No Janrain Account associated with this UUID' ;
            wrapperObj = new ForgotPasswordWrapper(strSuccessMessage,strErrorMessage,janrainUserInfoObj);
            return wrapperObj;
        }
        catch (Exception ex) {
            strErrorMessage =  ex.getMessage();
            system.debug('---'+strErrorMessage + 'line ' + ex.getLineNumber());
           wrapperObj = new ForgotPasswordWrapper(strSuccessMessage,strErrorMessage,janrainUserInfoObj);
            system.debug('***catch wrapperObj:'+wrapperObj);
            return wrapperObj;
        }

  }
    //to comment/ remove
    public class LoginForEnlistWrapper{
        
        @AuraEnabled
        public Account accObj;
        @AuraEnabled
        public String successMessage;
        @AuraEnabled
        public String errorMessage;
        @AuraEnabled
        public B2C_PTP_JanrainUserInfoResponse janrainUserInfoObj;
        @AuraEnabled
        public B2C_PTP_ProductTestController.B2C_PTP_UserInfoResponse userInfo;
        @AuraEnabled
        public List<B2C_PTP_ContactSupportController.SelectOptionsWrapper> listCountry;
        @AuraEnabled
        public Boolean isEnlistTwice;
        
        public LoginForEnlistWrapper(Account accObj, String successMessage, 
                                        String errorMessage,Boolean isEnlistTwice, B2C_PTP_JanrainUserInfoResponse janrainUserInfoObj,
                                        B2C_PTP_ProductTestController.B2C_PTP_UserInfoResponse userInfo,
                                        List<B2C_PTP_ContactSupportController.SelectOptionsWrapper> listCountry){
           
            this.accObj = accObj;
            this.successMessage = successMessage;
            this.errorMessage = errorMessage;
            this.janrainUserInfoObj = janrainUserInfoObj;
            this.userInfo = userInfo;
            this.listCountry = listCountry;
            this.isEnlistTwice= isEnlistTwice;
        }    
    }
    
     public class ForgotPasswordWrapper{
                
        @AuraEnabled
        public String successMessage;
        @AuraEnabled
        public String errorMessage;
        @AuraEnabled
        public B2C_PTP_JanrainForgotPasswordUserInfoResponse janrainUserInfoObj;

        public ForgotPasswordWrapper(String successMessage, 
                                        String errorMessage,B2C_PTP_JanrainForgotPasswordUserInfoResponse janrainUserInfoObj){
           
            this.successMessage = successMessage;
            this.errorMessage = errorMessage;
            this.janrainUserInfoObj = janrainUserInfoObj;
        }    
    }
    
    public class PrimaryAddress{            
        @AuraEnabled
        public String address1;    
        @AuraEnabled
        public String houseNumber;
        @AuraEnabled
        public String city;
        @AuraEnabled
        public String state;
        @AuraEnabled
        public String country;      
        @AuraEnabled
        public String phone;            
        @AuraEnabled
        public String zip;
        @AuraEnabled
        public String Mobile;
        
        public PrimaryAddress(String address1,String houseNumber,String city,String state,
                                String country,String phone,String zip){
            this.address1 = address1;
            this.houseNumber= houseNumber;
            this.city= city;
            this.state= state;
            this.country= country;
            this.phone= phone;
            this.zip= zip;
        }
        public PrimaryAddress(String address1,String houseNumber,String city,String state,
                                String country,String phone,String zip, String mobile){
            this.address1 = address1;
            this.houseNumber= houseNumber;
            this.city= city;
            this.state= state;
            this.country= country;
            this.phone= phone;
            this.zip= zip;
            this.mobile= mobile;
        }
    }
    
    /**
     * @description : This is a wrapper class that holds address, name and email from JanRain
     * 
     */
   
    public class CaptureUser{
       @AuraEnabled
       public String familyName;        
       @AuraEnabled
       public String givenName; 
       @AuraEnabled
       public String email;
       @AuraEnabled
       public PrimaryAddress primaryAddress;
       @AuraEnabled
       public String uuid;
       @AuraEnabled
       public boolean receiveMarketingEmail;
       @AuraEnabled
       public String gender;
       @AuraEnabled
       public ConsumerInterests[] ConsumerInterests; 
       @AuraEnabled
       public String mobile;      
       
       public CaptureUser(String familyNameResult,String givenNameResult,
                           String emailResult, PrimaryAddress primaryAddressResult, boolean receiveMarketingEmail,String gender,ConsumerInterests[] ConsumerInterestsResult){
              this.familyName = familyNameResult;
              this.givenName= givenNameResult;
              this.email= emailResult;
              this.primaryAddress= primaryAddressResult;
              this.receiveMarketingEmail = receiveMarketingEmail;
              this.gender= gender;
              this.ConsumerInterests= ConsumerInterestsResult;
        }
       public CaptureUser(String familyNameResult,String givenNameResult,
              String emailResult, PrimaryAddress primaryAddressResult, boolean receiveMarketingEmail,String gender,ConsumerInterests[] ConsumerInterestsResult, String mobile){
              this.familyName = familyNameResult;
              this.givenName= givenNameResult;
              this.email= emailResult;
              this.primaryAddress= primaryAddressResult;
              this.receiveMarketingEmail = receiveMarketingEmail;
              this.gender= gender;
              this.ConsumerInterests= ConsumerInterestsResult;
              this.mobile = mobile;
        }
    
    }
    
    public class B2C_PTP_JanrainUserInfoResponse{      
        @AuraEnabled
        public CaptureUser CaptureUser;
        @AuraEnabled
        public InvalidFields InvalidFields;  
        @AuraEnabled
        public String stat;
        @AuraEnabled
        public String error;
        @AuraEnabled
        public String error_description;
    }
    
        public class B2C_PTP_JanrainForgotPasswordUserInfoResponse{        
        @AuraEnabled
        public String stat;
        @AuraEnabled
        public String code;
        @AuraEnabled
        public String error_description;
        @AuraEnabled
        public String error;
         @AuraEnabled
        public String request_id;
        @AuraEnabled
        public InvalidFields InvalidFields;  

    }
    
    public class InvalidFields{
           public String[] userInformationForm;
           public String[] forgotPassword_emailAddress;
           public String[] forgotPasswordForm;
           public String[] newPasswordForm;
    } 
    
     public class AccessTokenWrapper{
        public String accessToken;
        public String stat;
    } 
    
    
    public class ConsumerInterests{
        public String campaignName;
        public String subjectArea;
        public String topicCommunicationKey;
        public String topicValue;       
    }
    
}