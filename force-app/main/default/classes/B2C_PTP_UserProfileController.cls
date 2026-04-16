/*
 * Modified by Mehaboob Arshiya - 11-Aug-2025 - 3776754 - ApexGuru Fix
 * 				Shanvi			  17-Dec-2025 - 4045098 - ATHR issue fix   
*/

public  without sharing class B2C_PTP_UserProfileController{    
    
     /*@AuraEnabled
    public static B2C_PTP_ProductTestController.PageWrapper udiAccountEditPage() { 
     return B2C_PTP_ProductTestController.udiAccountEditPage();
    }*/
    
    public Static B2C_JanRainSetting__c fetchJanrainSetting(){    
        B2C_JanRainSetting__c janrainSetting = B2C_JanRainSetting__c.getInstance('JanRainSetting');
        return janrainSetting;    
    }
         
    //code changes for US230542 : changed parameter from email to uuid
     @AuraEnabled
    public Static B2C_PTP_JanrainUserProfile getUserProfileResponse(String strUUID, String strlocale){    
        B2C_JanRainSetting__c janrainSetting = fetchJanrainSetting();
        //prepare janrain callout parameters
        String strtypeName, strEndPoint, strDirectAccessClientId, strDirectAccessClientSecret;         
        if(janrainSetting != null){
            strtypeName = janrainSetting.B2C_PTP_TypeName__c;
            strDirectAccessClientId = janrainSetting.B2C_PTP_DirectAccessClientId__c;
            strDirectAccessClientSecret = janrainSetting.B2C_PTP_DirectAccessClientSecret__c;
            if(strlocale == 'ru_RU')
            {
             strEndPoint = janrainSetting.B2C_PTP_RU_SearchEndPoint__c;
            }
           else
            {
             strEndPoint = janrainSetting.B2C_PTP_SearchEndPoint__c;

            }
                           
        }
        
        //Janrain callout for the entity.find, to get the Janrain user details with provided email/uuid
        Http httpObj = new Http();
        HttpRequest reqObj = new HttpRequest();
        reqObj.setHeader('Content-Type', 'application/json');
        String strEndPointURL = strEndPoint+'?type_name='+strtypeName+'&filter=uuid=%27'+strUUID+'%27&client_id='+strDirectAccessClientId+'&client_secret='+strDirectAccessClientSecret;
        reqObj.setEndpoint(strEndPointURL);
        reqObj.setMethod('GET');
        reqObj.setTimeout(50000);
        HttpResponse responseVal = httpObj.send(reqObj);
        String strResponse = responseVal.getBody();
        system.debug('***strResponse :'+strResponse );       
        //Deserialize the janrain response 
        B2C_PTP_JanrainUserProfile janrainUserInfoObj= (B2C_PTP_JanrainUserProfile)JSON.deserialize(strResponse, B2C_PTP_JanrainUserProfile.class);
        return janrainUserInfoObj;            
    }
    
    @AuraEnabled
    Public Static B2C_PTP_UserProfileInformation fetchProfile_JanrainInfo(String strUUID, String strlocale,String strFLE){
        system.debug('***strUUID:'+strUUID);
         system.debug('***strFLE:'+strFLE);
        B2C_PTP_JanrainUserProfile janrainUserInfoObj = getUserProfileResponse(strUUID,strlocale);
        system.debug('***janrainUserInfoObj '+janrainUserInfoObj );
        String countryCode,accountId,firstName,lastName,salutation,street,houseNumber,city,state,zip,country,mobile,emailAddress,receiveMarketingEmail,phoneCode,stateCode;
        Boolean perGranted,isBlacklisted,invitationEmail; 
        Account searchedAccount; 
        List<User> listUser = [SELECT Email,FederationIdentifier,UserType,User.ContactId FROM User WHERE
                                 Id=: UserInfo.getUserId() AND FederationIdentifier =:strUUID AND UserType = 'CspLitePortal' Limit 1];
        system.debug('***listUser'+listUser);
       if(listUser != null && !listUser.isEmpty()){
            List<Account> listAccount = [SELECT Id,FirstName,PTP_Blacklisted__c,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,
                                    ShippingCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,B2C_PTP_State_Province__c,
                                    ShippingState,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,
                                    Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,
                                    OwnerId,PersonMailingCountryCode,ShippingCountryCode,Sent_PTP_Invitation_Email__c
                                    FROM Account
                                    WHERE PersonContactId =:listUser[0].ContactId];
            system.debug('***listAccount'+listAccount);
            if(listAccount != null && !listAccount.isEmpty()){
                searchedAccount = listAccount[0];
                system.debug('***searchedAccount '+searchedAccount );
             }                               
        }else{
          searchedAccount = B2C_PTP_JanRainRegistration.getValidAccount(strUUID,strFLE.remove(' '));
       }
        if(searchedAccount != null){ 
            system.debug('***65');
             if(searchedAccount.ShippingStreet != null && searchedAccount.ShippingStreet.contains(',')){
                String[] streetArray = searchedAccount.ShippingStreet.Split(',');
                if(streetArray != null && streetArray.size() > 0){
                    street = streetArray[0];
                    if(streetArray.size() > 1)
                    houseNumber = streetArray[1];
                  }
            }else if(searchedAccount.ShippingStreet != null){
                street = searchedAccount.ShippingStreet;
                }
          
            if(searchedAccount.ShippingCity!= null){
            city = searchedAccount.ShippingCity;
            }
            if(searchedAccount.ShippingStateCode != null){
            state= searchedAccount.ShippingStateCode;
            }
            if(searchedAccount.ShippingPostalCode!= null){
            zip= searchedAccount.ShippingPostalCode;
            }
            if(searchedAccount.ShippingCountryCode!= null){
            countryCode = searchedAccount.ShippingCountryCode;
            }
            if(searchedAccount.ShippingCountry!= null){
            country = searchedAccount.ShippingCountry;
            }
            if(searchedAccount.Id!= null){
            accountId = searchedAccount.Id;
            }
            if(searchedAccount.Other_Phone_Ext__pc!= null){
            phoneCode = searchedAccount.Other_Phone_Ext__pc;
            }
            isBlacklisted = searchedAccount.PTP_Blacklisted__c;
            invitationEmail = searchedAccount.Sent_PTP_Invitation_Email__c;
       }

    List<B2C_PTP_CountryStateCombination__c>  listStateEnabled=  B2C_PTP_CountryStateCombination__c.getAll().values();    

        List<B2C_PTP_ContactSupportController.SelectOptionsWrapper> listCountry = new List<B2C_PTP_ContactSupportController.SelectOptionsWrapper>();
        listCountry.add(new B2C_PTP_ContactSupportController.SelectOptionsWrapper(country , country ));
        for ( PicklistEntry entry : Account.sObjectType.getDescribe().fields.getMap().get( 'PersonOtherCountryCode').getDescribe().getPicklistValues() ) {    
            if(entry.getValue() != 'Problem' &&  entry.getValue() != 'Feature Request' && entry.getValue() != 'Question'){
                listCountry.add( new B2C_PTP_ContactSupportController.SelectOptionsWrapper( entry.getValue(), entry.getLabel() ) );
            }
        }    
      if(janrainUserInfoObj != null && janrainUserInfoObj.results != null && janrainUserInfoObj.results.size() > 0 && janrainUserInfoObj.results[0] != null){
            firstName = janrainUserInfoObj.results[0].givenName;
            if(System.Label.B2C_PTP_TestLabel.toLowerCase()=='true')
            lastName = null;
            else
            lastName = janrainUserInfoObj.results[0].familyName;
            salutation = janrainUserInfoObj.results[0].gender;
            emailAddress = janrainUserInfoObj.results[0].email ;
            perGranted = janrainUserInfoObj.results[0].receiveMarketingEmail;
            System.debug('janrainUserInfoObj.results[0].primaryAddress=='+janrainUserInfoObj.results[0].primaryAddress);
            if(janrainUserInfoObj.results[0].primaryAddress != null){
                mobile = janrainUserInfoObj.results[0].primaryAddress.phone;
                if(strlocale == 'ru_RU')
                {
                street = janrainUserInfoObj.results[0].primaryAddress.address1;
                houseNumber = janrainUserInfoObj.results[0].primaryAddress.houseNumber;
                city = janrainUserInfoObj.results[0].primaryAddress.city;
                zip = janrainUserInfoObj.results[0].primaryAddress.zip;
                country = janrainUserInfoObj.results[0].primaryAddress.country;
                }
            }
            
        }   
        B2C_PTP_UserProfileInformation userProfileInfo = new B2C_PTP_UserProfileInformation(countryCode,accountId,strUUID,firstName,lastName, salutation, street,
                                                    houseNumber,city,state,zip, country,listCountry,
                                            mobile,perGranted,emailAddress,phoneCode,listStateEnabled,isBlacklisted,invitationEmail);
            return userProfileInfo ;
    }
    
    //wrapper classes started to parse the Janrain response : results
     /**
     * @description : This is a wrapper class that holds wrapper response  from results wrapper
     * 
     */
    
    public class B2C_PTP_JanrainUserProfile{        
        @AuraEnabled
        public results[] results;
        @AuraEnabled
        public String stat;
    }
    
    /**
     * @description : This is a wrapper class that holds Address address ,mobile, zip,country from JanRain
     * 
     */
   
    public class primaryAddress{            
        @AuraEnabled
        public String address1;            
        @AuraEnabled
        public String phone;            
        @AuraEnabled
        public String zip;            
        @AuraEnabled
        public String country;
        @AuraEnabled
        public String houseNumber;
        @AuraEnabled
        public String city;
        @AuraEnabled
        public String state;
    }
    
    /**
     * @description : This is a wrapper class that holds address, name and email from JanRain
     * 
     */
   
    public class results{
       @AuraEnabled
       public String familyName;        
       @AuraEnabled
       public String givenName;        
       @AuraEnabled
       public String email;
       @AuraEnabled
       public primaryAddress primaryAddress;
       @AuraEnabled
       public String gender;
       @AuraEnabled
       public boolean receiveMarketingEmail;
       @AuraEnabled
       public String uuid;
       @AuraEnabled
       public LightningLoginFormController.consumerInterests[] consumerInterests;
       
       public results(String familyNameResult,String givenNameResult,
                           String emailResult, primaryAddress primaryAddressResult, boolean receiveMarketingEmail,String gender,LightningLoginFormController.consumerInterests[] consumerInterestsResult){
              this.familyName = familyNameResult;
              this.givenName= givenNameResult;
              this.email= emailResult;
              this.primaryAddress= primaryAddressResult;
              this.receiveMarketingEmail = receiveMarketingEmail;
              this.gender= gender;
              this.consumerInterests= consumerInterestsResult;
        }
    
    }
    
    //wrapper classes ended to parse the Janrain response : results
    
    //wrapper class to display the profile information
    public class B2C_PTP_UserProfileInformation{
        @AuraEnabled
        public String strUUID;        
        @AuraEnabled
        public String accountId;
        //Personal Details
        @AuraEnabled
        public String firstName = '';
        @AuraEnabled
        public String lastName = '';
        @AuraEnabled
        public String salutation;
        @AuraEnabled
        public Boolean Male;
        @AuraEnabled
        public Boolean Female;
        
        //Address Details 
        @AuraEnabled
        public String street = '';
        @AuraEnabled
        public String houseNumber = '';
        @AuraEnabled
        public String city = '';
        @AuraEnabled
        public String state = '';       
        @AuraEnabled
        public String zip = '';
        @AuraEnabled
        public String country = '';
        @AuraEnabled
        public String countryCode = '';
        @AuraEnabled
        public List<B2C_PTP_ContactSupportController.SelectOptionsWrapper> countryList;
        @AuraEnabled      
        public List<B2C_PTP_CountryStateCombination__c> listStateEnabled;       
        //Contact Details
        @AuraEnabled
        public String mobile = '';
        @AuraEnabled
        public String phoneCode ='';
        
        //Communication Details
        @AuraEnabled
        public Boolean perGranted;
        @AuraEnabled                
        public Boolean isBlacklisted;
        @AuraEnabled                
        public Boolean invitationEmail;
        //Email Address
        @AuraEnabled
        public String emailAddress = '';
        @AuraEnabled
        public String newEmail;
        @AuraEnabled
        public String cnfEmail;
        
        //password
        @AuraEnabled
        public String currentPwd;
        @AuraEnabled
        public String newPwd;
        
        public B2C_PTP_UserProfileInformation(String countryCode,String accountId,String strUUID,String firstName, String lastName, String salutation,String street,String houseNumber,
                                            String city,String state,String zip, String country,List<B2C_PTP_ContactSupportController.SelectOptionsWrapper> countryList,                                           
                                            String mobile,Boolean perGranted,String emailAddress,String phoneCode,List<B2C_PTP_CountryStateCombination__c> listStateEnabled,
                                            Boolean isBlacklisted, Boolean invitationEmail){
            this.strUUID = strUUID;
            if(firstName != null)
                this.firstName = firstName;
            if(lastName != null)
                this.lastName = lastName;
            this.salutation = salutation;            
            if(street != null)
                this.street = street;
            this.countryList = countryList;
            system.debug('***houseNumber :'+houseNumber );
            if(houseNumber != NULL && houseNumber != ''){
            system.debug('***houseNumber1 :'+houseNumber );
                this.houseNumber = houseNumber;
                system.debug('***houseNumber2:'+houseNumber );
            }
            if(city != null)
                this.city = city;
            if(state != null)
                this.state = state;           
            if(zip != null)
                this.zip = zip;
            if(country!= null)
                this.country = country;
            this.countryList = countryList;  
            this.listStateEnabled = listStateEnabled;  
            this.perGranted = perGranted;
            this.invitationEmail= invitationEmail;
            if(emailAddress != null)
                this.emailAddress = emailAddress;
            this.accountId = accountId;
            if(countryCode != null)
                this.countryCode = countryCode;
             this.mobile = mobile;
            //this.phoneCode = ;
            system.debug('****mobile:'+mobile); 
            system.debug('****phoneCode:'+phoneCode);
            if(mobile != null){
                if(mobile.contains('-')){
                    String[] strPhone = mobile.split('-');
                    system.debug('***strPhone :'+strPhone );
                    if(strPhone != null && strPhone.size() > 1){                                    
                        this.phoneCode = strPhone[0];
                        this.mobile = strPhone[1];
                    }
                }
            }
            this.isBlacklisted = isBlacklisted;  
        }
    }
    
  @AuraEnabled
 public Static Boolean update_JanrainInfoMethod(String userProfileInfo, String strLocale)    
 {
     //changed method name due to fix Overload of AuraEnabled method as a part of Apexclass Version Update
       String strMessage;
         String janrainLocale,strRUBody;
         try{
             if(strLocale != null && strLocale.contains('_')){
                    janrainLocale = strLocale.replace('_','-');
                }
            B2C_PTP_UserProfileInformation user_Profile = (B2C_PTP_UserProfileInformation)JSON.deserialize(userProfileInfo,B2C_PTP_UserProfileInformation.class);
            system.debug('***user_Profile.strUUID:'+user_Profile.strUUID);
            system.debug('***user_Profile.lastName:'+user_Profile.lastName);
	        B2C_JanRainSetting__c janrainSetting = fetchJanrainSetting();
            //prepare janrain callout parameters
            String strAccessTokenEndPoint, strEndPointURL , strDirectAccessClientId, strDirectAccessClientSecret, strRegistrationClientId;         
            String strUpdateProfileFlowVersion, strUpdateProfileEndPoint,strEntityUpdateProfileEndPoint;
            if(janrainSetting != null){
                strDirectAccessClientId = janrainSetting.B2C_PTP_DirectAccessClientId__c;
                strDirectAccessClientSecret = janrainSetting.B2C_PTP_DirectAccessClientSecret__c;  
                strRegistrationClientId = janrainSetting.B2C_PTP_Registration_ClientId__c;
                strUpdateProfileFlowVersion = janrainSetting.B2C_PTP_Update_Profile_FlowVersion__c;
                if(strLocale == 'ru_RU')
                {
                 strEntityUpdateProfileEndPoint = janrainSetting.B2C_PTP_RU_RegistrationUpdateEntity__c;
                 strAccessTokenEndPoint = janrainSetting.B2C_PTP_AccessToken_EndPoint__c;
                 strUpdateProfileEndPoint = strEntityUpdateProfileEndPoint+'?type_name=user&client_id='+strDirectAccessClientId+'&client_secret='+strDirectAccessClientSecret+'&uuid='+user_Profile.strUUID;
                }
                else
                {
                strAccessTokenEndPoint = janrainSetting.B2C_PTP_AccessToken_EndPoint__c;
                strUpdateProfileEndPoint = janrainSetting.B2C_PTP_Update_Profile_EndPoint__c;
                }
            }
            strAccessTokenEndPoint = strAccessTokenEndPoint + '&uuid='+user_Profile.strUUID+'&client_id='+strDirectAccessClientId+'&client_secret='+strDirectAccessClientSecret;
            //get the access token
            Http httpObj = new Http();    
            HttpRequest reqObj = new HttpRequest();
            reqObj.setHeader('Content-Type', 'application/json');
            reqObj.setEndpoint(strAccessTokenEndPoint);
            reqObj.setMethod('GET');
            reqObj.setTimeout(50000);
            HttpResponse responseVal = httpObj.send(reqObj);
            String strAccessTokenResponse = responseVal.getBody();
            
            AccessTokenWrapper accessTokenResponse= (AccessTokenWrapper)JSON.deserialize(strAccessTokenResponse ,AccessTokenWrapper.class);
            String strAccessToken = accessTokenResponse.accessToken;
           //JSON to upate SF user
          
            JSONGenerator gen = JSON.createGenerator(true);
            Http h = new Http();    
            HttpRequest req = new HttpRequest();
             if(strLocale != 'ru_RU')
             {
                //JSON for profile update janrain
                gen.writeStartObject();
                //client_id
                gen.writeStringField('client_id',strRegistrationClientId);
                //locale
                gen.writeStringField('locale',janrainLocale);
                //flow
                gen.writeStringField('flow','editProfile');
              
                gen.writeStringField('flow_version',strUpdateProfileFlowVersion  );  
                gen.writeStringField('access_token',strAccessToken);
			 }
				  if(strLocale == 'ru_RU')
                {
                    if(user_Profile.Male == true){
                    strRUBody ='attributes='+EncodingUtil.urlEncode('{"givenName":"'+user_Profile.firstName+'","familyName":"'+user_Profile.lastName+'","gender":"Male"}','UTF-8');
                    }
                    if(user_Profile.Female == true)
                    {
                    strRUBody ='attributes='+EncodingUtil.urlEncode('{"givenName":"'+user_Profile.firstName+'","familyName":"'+user_Profile.lastName+'","gender":"Female"}','UTF-8');
                    }
                    system.debug('strRUBody Russia-->'+strRUBody+' '+ user_Profile.firstName+' '+user_Profile.lastName);
                }
                else
                {
                    system.debug('strRUBody Rest of World-->'+strRUBody+' '+ user_Profile.firstName+' '+user_Profile.lastName);
                    gen.writeStringField('form','personalDetailsForm');
                    gen.writeStringField('givenName',user_Profile.firstName); 
                    gen.writeStringField('familyName',user_Profile.lastName); 
                    if(user_Profile.Male == true){
                        gen.writeStringField('salutation','Male'); 
                        
                    }else if(user_Profile.Female == true){
                        gen.writeStringField('salutation','Female'); 
                        
                    }   
                    
                } 

            if(strLocale != 'ru_RU')
            {
            gen.writeEndObject();
            }		
             ErrorOrSuccessResponse response;
			if(strLocale == 'ru_RU')
                 {
                 req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
                 //req.setHeader('Authorization', 'OAuth strAccessToken');
                 req.setBody(strRUBody);
                 system.debug('****strRUBody:'+strRUBody);
                 }
                 else
                 {
                 req.setHeader('Content-Type', 'application/json');
                 String strBody = gen.getAsString();
                 req.setBody(strBody);
                 system.debug('****strBody:'+strBody);
                 }
                req.setEndpoint(strUpdateProfileEndPoint);
                req.setMethod('POST');
                req.setTimeout(50000);
                HttpResponse res = h.send(req);
                String strResponse = res.getBody();
                system.debug('strResponse 519 -->'+res);
                system.debug('strResponse 519 -->'+ strResponse );
                response = (ErrorOrSuccessResponse)JSON.deserialize(strResponse,ErrorOrSuccessResponse.class);
				if(response != null && response.stat == 'ok')
				{
					return true;
				}
                   else
                   return false;
                   }catch(Exception exc){
             strMessage = exc.getMessage(); 
             system.debug('***strMessage in catch:'+strMessage );          
            return false ;
        }
			 
 }
    
        
    @AuraEnabled
    Public Static String update_JanrainInfo(String userProfileInfo, String countrycode , String statecode ,String updateSectionString,String strLocale, Boolean isDummyUser){
        String strMessage;
         String janrainLocale,strRUBody;
         try{
             if(strLocale != null && strLocale.contains('_')){
                    janrainLocale = strLocale.replace('_','-');
                }
            B2C_PTP_UserProfileInformation user_Profile = (B2C_PTP_UserProfileInformation)JSON.deserialize(userProfileInfo,B2C_PTP_UserProfileInformation.class);
            system.debug('***user_Profile.strUUID:'+user_Profile.strUUID);
            system.debug('***user_Profile.lastName:'+user_Profile.lastName);
             system.debug('***user_Profile.lastName:'+user_Profile.accountId);
            Account accObj = new Account();
            accObj.Id = user_Profile.accountId;
            B2C_JanRainSetting__c janrainSetting = fetchJanrainSetting();
            //prepare janrain callout parameters
            String strAccessTokenEndPoint, strEndPointURL , strDirectAccessClientId, strDirectAccessClientSecret, strRegistrationClientId;         
            String strUpdateProfileFlowVersion, strUpdateProfileEndPoint,strEntityUpdateProfileEndPoint;
            if(janrainSetting != null){
                strDirectAccessClientId = janrainSetting.B2C_PTP_DirectAccessClientId__c;
                strDirectAccessClientSecret = janrainSetting.B2C_PTP_DirectAccessClientSecret__c;  
                strRegistrationClientId = janrainSetting.B2C_PTP_Registration_ClientId__c;
                strUpdateProfileFlowVersion = janrainSetting.B2C_PTP_Update_Profile_FlowVersion__c;
                if(strLocale == 'ru_RU')
                {
                 strEntityUpdateProfileEndPoint = janrainSetting.B2C_PTP_RU_RegistrationUpdateEntity__c;
                 strAccessTokenEndPoint = janrainSetting.B2C_PTP_AccessToken_EndPoint__c;
                 strUpdateProfileEndPoint = strEntityUpdateProfileEndPoint+'?type_name=user&client_id='+strDirectAccessClientId+'&client_secret='+strDirectAccessClientSecret+'&uuid='+user_Profile.strUUID;
                }
                else
                {
                strAccessTokenEndPoint = janrainSetting.B2C_PTP_AccessToken_EndPoint__c;
                strUpdateProfileEndPoint = janrainSetting.B2C_PTP_Update_Profile_EndPoint__c;
                }
            }
            strAccessTokenEndPoint = strAccessTokenEndPoint + '&uuid='+user_Profile.strUUID+'&client_id='+strDirectAccessClientId+'&client_secret='+strDirectAccessClientSecret;
            //get the access token
            Http httpObj = new Http();    
            HttpRequest reqObj = new HttpRequest();
            reqObj.setHeader('Content-Type', 'application/json');
            reqObj.setEndpoint(strAccessTokenEndPoint);
            reqObj.setMethod('GET');
            reqObj.setTimeout(50000);
            HttpResponse responseVal = httpObj.send(reqObj);
            String strAccessTokenResponse = responseVal.getBody();
            
            AccessTokenWrapper accessTokenResponse= (AccessTokenWrapper)JSON.deserialize(strAccessTokenResponse ,AccessTokenWrapper.class);
            String strAccessToken = accessTokenResponse.accessToken;
           //JSON to upate SF user
            JSONGenerator genSFUser = JSON.createGenerator(true);
            genSFUser.writeStartObject();
            JSONGenerator gen = JSON.createGenerator(true);
            Http h = new Http();    
            HttpRequest req = new HttpRequest();
             if(strLocale != 'ru_RU')
             {
                //JSON for profile update janrain
                gen.writeStartObject();
                //client_id
                gen.writeStringField('client_id',strRegistrationClientId);
                //locale
                gen.writeStringField('locale',janrainLocale);
                //flow
                gen.writeStringField('flow','editProfile');
              
                gen.writeStringField('flow_version',strUpdateProfileFlowVersion  );  
                gen.writeStringField('access_token',strAccessToken);
             }
           if(updateSectionString == 'PersonalDetailUpdate'){
               //form
                if(strLocale == 'ru_RU')
                {
                    if(user_Profile.Male == true){
                    strRUBody ='attributes='+EncodingUtil.urlEncode('{"givenName":"'+user_Profile.firstName+'","familyName":"'+user_Profile.lastName+'","gender":"Male"}','UTF-8');
                    }
                    if(user_Profile.Female == true)
                    {
                    strRUBody ='attributes='+EncodingUtil.urlEncode('{"givenName":"'+user_Profile.firstName+'","familyName":"'+user_Profile.lastName+'","gender":"Female"}','UTF-8');
                    }
                    system.debug('strRUBody Russia-->'+strRUBody+' '+ user_Profile.firstName+' '+user_Profile.lastName);
                }
                else
                {
                    system.debug('strRUBody Rest of World-->'+strRUBody+' '+ user_Profile.firstName+' '+user_Profile.lastName);
                    gen.writeStringField('form','personalDetailsForm');
                    gen.writeStringField('givenName',user_Profile.firstName); 
                    gen.writeStringField('familyName',user_Profile.lastName); 
                    if(user_Profile.Male == true){
                        gen.writeStringField('salutation','Male'); 
                        accObj.Gender__c= 'Male';
                    }else if(user_Profile.Female == true){
                        gen.writeStringField('salutation','Female'); 
                        accObj.Gender__c= 'Female';
                    }   
                    
                }    
                accObj.FirstName = user_Profile.firstName;  
                accObj.LastName = user_Profile.lastName; 
                genSFUser.writeStringField('FirstName',user_Profile.firstName);
                genSFUser.writeStringField('LastName',user_Profile.lastName);
                if(user_Profile.Male == true){
                    accObj.Gender__c= 'Male';
                }else if(user_Profile.Female == true){
                    accObj.Gender__c= 'Female';
                }   
            }else if(updateSectionString == 'CommunicationSettingUpdate'){ 
                if(strLocale == 'ru_RU')
                {
                    if(user_Profile.perGranted == true){
                    strRUBody = 'attributes='+EncodingUtil.urlEncode('{"receiveMarketingEmail":"true"}','UTF-8');
                    }
                    else{
                    strRUBody = 'attributes='+EncodingUtil.urlEncode('{"receiveMarketingEmail":"false"}','UTF-8');
                    }
                    system.debug('strRUBody -->'+strRUBody);
                }
                else
                {               
                    gen.writeStringField('form','communicationSettingsForm'); 
                    if(user_Profile.perGranted == true){
                    gen.writeBooleanField('receiveMarketingEmail',user_Profile.perGranted);                
                    }
                }   
                if(user_Profile.perGranted == true){
                    accObj.Permission_Granted__c = 'Opt In';   
                }else{
                    accObj.Permission_Granted__c = 'Opt Out';  
                }           
                accObj.Sent_PTP_Invitation_Email__c = user_Profile.invitationEmail;                   
            }else if(updateSectionString == 'EmailUpdate'){   
                if(strLocale == 'ru_RU')
                {                    
                    strRUBody = 'attributes='+EncodingUtil.urlEncode('{"email":"'+user_Profile.newEmail+'"}','UTF-8');
                    system.debug('strRUBody -->'+strRUBody);
                }
                else
                {             
                gen.writeStringField('form','emailAddressForm');
                gen.writeStringField('email',user_Profile.newEmail);
                gen.writeStringField('emailConfirm',user_Profile.newEmail);
                }
                genSFUser.writeStringField('Email',user_Profile.newEmail);  
                accObj.PersonEmail = user_Profile.newEmail;                          
            }
            else if(updateSectionString == 'AddressDetailUpdate'){   
                if(strLocale == 'ru_RU')
                {
                strRUBody = 'attributes='+EncodingUtil.urlEncode('{"primaryAddress":{"address1":"'+user_Profile.street+'","houseNumber":"'+user_Profile.houseNumber+'","city":"'+user_Profile.city+'","zip":"'+user_Profile.zip+'","country":"'+user_Profile.countryCode+'"}}','UTF-8');
                system.debug('strRUBody -->'+strRUBody);
                }  
                 if(strLocale == 'en_US'){
                    accObj.PTP_State_code__c = statecode;
                    accObj.ShippingStreet = user_Profile.street;
                }
                else{
                   accObj.ShippingStreet = user_Profile.street+','+user_Profile.houseNumber;
  
                }
                
                accObj.ShippingCity = user_Profile.city ;
                
                accObj.ShippingPostalCode= user_Profile.zip;
                B2C_PTP_CountryStateCombination__c countryState = B2C_PTP_CountryStateCombination__c.getValues(user_Profile.countryCode);
                if(countryState != null && countryState.IsStateEnabled__c == true){
                    accObj.B2C_PTP_State_Province__c= user_Profile.state;                    
                }  
                else{
                    accObj.B2C_PTP_State_Province__c= '';
                }
                accObj.ShippingCountryCode = countrycode;   
                accObj.ShippingStateCode = statecode;
               
                }  
            else if(updateSectionString == 'contactUpdate'){   
                String janrainPhone = '';
                if(user_Profile.phoneCode != null && user_Profile.phoneCode != ''){
                    janrainPhone = user_Profile.phoneCode;
                    system.debug('***434janrainPhone :'+janrainPhone );
                } 
                if(user_Profile.phoneCode != null && user_Profile.phoneCode != ''
                    && user_Profile.mobile!= null && user_Profile.mobile != ''){
                    janrainPhone += '-';
                    system.debug('***438janrainPhone :'+janrainPhone );
                }
                if(user_Profile.mobile != null && user_Profile.mobile != ''){
                    if(janrainPhone != null){
                        janrainPhone += user_Profile.mobile;
                        system.debug('***443janrainPhone :'+janrainPhone );
                    }else{
                        janrainPhone = user_Profile.mobile;
                        system.debug('***446janrainPhone :'+janrainPhone );
                    }
                }
                system.debug('****janrainPhone :'+janrainPhone );
                if(strLocale == 'ru_RU')
                {
                strRUBody = 'attributes='+EncodingUtil.urlEncode('{"primaryAddress":{"phone":"'+janrainPhone+'"}}','UTF-8');
                system.debug('strRUBody -->'+strRUBody);
                }
                else
                {
                gen.writeStringField('form','contactDetailsForm');
                gen.writeStringField('mainPhone',janrainPhone );
                 }
                 String sfMobile = '+'+user_Profile.phoneCode+user_Profile.mobile;
                 accObj.PersonMobilePhone = sfMobile;            
                }else if(updateSectionString == 'deactivateSFUser'){
                genSFUser.writeBooleanField('IsActive',false);            
            }else if(updateSectionString == 'PasswordUpdate'){
                if(strLocale == 'ru_RU')
                {
                    strRUBody = 'attributes='+EncodingUtil.urlEncode('{"password":"'+user_Profile.newPwd+'"}','UTF-8');
                    system.debug('strRUBody -->'+strRUBody);
                }
                else
                {
                gen.writeStringField('form','traditionalPasswordForm');
                gen.writeStringField('currentPassword',user_Profile.currentPwd );
                gen.writeStringField('changePassword',user_Profile.newPwd);
                gen.writeStringField('changePasswordConfirm',user_Profile.newPwd);
                }
            }
            genSFUser.writeEndObject();
            String strSFUserBody = genSFUser.getAsString();
            if(strLocale != 'ru_RU')
            {
            gen.writeEndObject();
            }
            ErrorOrSuccessResponse response;
            system.debug('updateSectionString '+updateSectionString );
            if(updateSectionString != 'AddressDetailUpdate' && updateSectionString != 'deactivateSFUser'){  
               system.debug('updateSectionString '+updateSectionString ); 
                 if(strLocale == 'ru_RU')
                 {
                 req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
                 //req.setHeader('Authorization', 'OAuth strAccessToken');
                 req.setBody(strRUBody);
                 system.debug('****strRUBody:'+strRUBody);
                 }
                 else
                 {
                 req.setHeader('Content-Type', 'application/json');
                 String strBody = gen.getAsString();
                 req.setBody(strBody);
                 system.debug('****strBody:'+strBody);
                 }
                req.setEndpoint(strUpdateProfileEndPoint);
                req.setMethod('POST');
                req.setTimeout(50000);
                HttpResponse res = h.send(req);
                String strResponse = res.getBody();
                system.debug('strResponse 519 -->'+res);
                system.debug('strResponse 519 -->'+ strResponse );
                response = (ErrorOrSuccessResponse)JSON.deserialize(strResponse,ErrorOrSuccessResponse.class);
                }
              else if(strLocale == 'ru_RU' && updateSectionString == 'AddressDetailUpdate'){    
                 req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
                 req.setBody(strRUBody);
                 system.debug('****strRUBody:'+strRUBody);
                 req.setEndpoint(strUpdateProfileEndPoint);
                req.setMethod('POST');
                req.setTimeout(50000);
                HttpResponse res = h.send(req);
                String strResponse = res.getBody();
                system.debug('strResponse 519 -->'+res);
                system.debug('strResponse 519 -->'+ strResponse );
                response = (ErrorOrSuccessResponse)JSON.deserialize(strResponse,ErrorOrSuccessResponse.class);
              
              }
                system.debug('response 522 -->'+ response );
             if((response != null && response.stat == 'ok') || updateSectionString == 'AddressDetailUpdate' || updateSectionString == 'deactivateSFUser'){
                //update Account
               if(updateSectionString != 'deactivateSFUser'){
                    update accObj;
                }              
                if(updateSectionString == 'PersonalDetailUpdate' || updateSectionString == 'EmailUpdate' || 
                    updateSectionString == 'deactivateSFUser' ) 
                {
                // If statement added to run updateSFUser only when community user exists @ Rahul Sharma US276541
                    if(isDummyUser == false)
                   {
                   updateSFUser(strSFUserBody,user_Profile.accountId);
                   }
                }
             }
             if(response != null){
                 strMessage = response.error_description;
             }   
             system.debug('***strMessage:'+strMessage ); 
             return strMessage;
        }catch(Exception exc){
             strMessage = exc.getMessage(); 
             system.debug('***strMessage in catch:'+strMessage );          
            return strMessage ;
        }
    }
    
    public static String update_ProfileInfoInJanrain(){
        String str;
        return str;
    }
    
    
    public class ErrorOrSuccessResponse{
        @AuraEnabled
        public String stat;
        @AuraEnabled
        public String code;
        @AuraEnabled
        public String error_description;
        @AuraEnabled
        public String error;
    }
    
    public class AccessTokenWrapper{
        public String accessToken;
        public String stat;
    }
    
    
    @future(callout=true)
    public static void updateSFUser(String strBody,Id accId)
    {
        B2C_JanRainSetting__c janrainSetting = fetchJanrainSetting();
        
        String strPatchUserName, strPatchPwd, strPatchEndPoint;
        if(janrainSetting != null){
            strPatchUserName = janrainSetting.B2C_PTP_PatchIntegrationUserName__c;
            strPatchPwd = janrainSetting.B2C_PTP_PatchIntegrationUserPwd__c;
            strPatchEndPoint= janrainSetting.B2C_PTP_PatchEndpoint__c;
        }
        strPatchEndPoint = strPatchEndPoint+'User/';
        List<User> listUser = [SELECT id FROM User WHERE AccountId =: accId];        
        String userId = listUser[0].Id;
        Http h1 = new Http();
        HttpRequest req1 = new HttpRequest();
        req1.setHeader('Authorization', 'OAuth ' + LightningLoginFormController.loginIntegrationUser(strPatchUserName,strPatchPwd));
        req1.setHeader('Content-Type', 'application/json');
        req1.setEndpoint(strPatchEndPoint+userId+'?_HttpMethod=PATCH');
        req1.setBody(strBody);
        req1.setMethod('POST');
        HttpResponse res1 = h1.send(req1); 
       String strResponse1 = res1.getBody();
                                         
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
    
     /**
     * @Description : This method will create the country-state dependent data structure
     * @Author : Aarti J
     * User in trillium lightning component
     */
    @AuraEnabled
    public static List<B2B2C_Utility.CountryStateDependency> fetchCountryStateDependency(){
        List<B2B2C_Utility.CountryStateDependency> countryStateDependencyList = new List<B2B2C_Utility.CountryStateDependency>();
        //fetch the metadata type records
         Map<String, Country_State_Mapping__mdt> listCountryStateMapping = Country_State_Mapping__mdt.getAll();
        //prepare a wrapper list
        map<String, List<B2B2C_Utility.SelectOptionsWrapper>> mapCountryToStates = new map<String, List<B2B2C_Utility.SelectOptionsWrapper>>();
        if(listCountryStateMapping != null && !listCountryStateMapping.isEmpty()){
            for(Country_State_Mapping__mdt countryStateMapping : listCountryStateMapping.values()){
                if(!mapCountryToStates.containsKey(countryStateMapping.Country_Code__c)){
                    mapCountryToStates.put(countryStateMapping.Country_Code__c, new List<B2B2C_Utility.SelectOptionsWrapper>());                    
                }
                B2B2C_Utility.SelectOptionsWrapper selectOptnWrap = new B2B2C_Utility.SelectOptionsWrapper(countryStateMapping.State_Code__c ,countryStateMapping.Label);
                mapCountryToStates.get(countryStateMapping.Country_Code__c).add(selectOptnWrap);
            }
        }
        if(mapCountryToStates != null && !mapCountryToStates.isEmpty()){
            
            for(String strCountryCode : mapCountryToStates.keySet()){
                countryStateDependencyList.add(new B2B2C_Utility.CountryStateDependency(strCountryCode, mapCountryToStates.get(strCountryCode)));
            }
        }
        return countryStateDependencyList;
    }
    
    @AuraEnabled
        public static Account getUserCountry(){
            User u = [select id ,Country,AccountId from user where id=: UserInfo.getUserId() ];
            system.debug('***user'+u );
            Account acc = [Select Id,Name,ShippingCountryCode,ShippingStateCode from Account where Id=:u.AccountId];
            return acc;
        }
}