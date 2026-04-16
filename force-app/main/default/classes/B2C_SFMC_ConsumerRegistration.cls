public class B2C_SFMC_ConsumerRegistration {
    private static boolean isSFMCCRRecurssion = false;
    public static boolean isSFMCConsRegCalled = false;
    private static boolean isUUIDSuccess = false;
    public static void crAfterUpdate(Account newAccount,Account oldAccount){
        AccountHelper acctHelperNew = new AccountHelper(newAccount);
        String newAccountData = JSON.serialize(acctHelperNew); 
        AccountHelper acctHelperOld = new AccountHelper(oldAccount);
        String oldAccountData = JSON.serialize(acctHelperOld); 
        boolean CallFlag = true;
        if(!isSFMCCRRecurssion){
                if(oldAccount.PTP_Approved_User__c == false && newAccount.PTP_Approved_User__c == true){
                    CallFlag = false;                
            }
            if(CallFlag){
                    crAfterUpdate(newAccountData,oldAccountData);
            }
        }
        isSFMCCRRecurssion=true;
        isSFMCConsRegCalled =true;
       }
    @future(callout=true)
    public static void crAfterUpdate(String newAccountData,String oldAccountData){
        AccountHelper actHelperNew = (AccountHelper) JSON.deserialize(newAccountData, AccountHelper.class);
        Account newAccount = actHelperNew.account;
        AccountHelper actHelperOld = (AccountHelper) JSON.deserialize(oldAccountData, AccountHelper.class);
        Account oldAccount = actHelperOld.account;
        if(oldAccount !=null && oldAccount.PersonEmail !=null && newAccount != null){
            B2C_SFMC_JanRainResponseParser janrainData;
            if(oldAccount.PersonEmail != newAccount.PersonEmail && newAccount.PersonEmail!=null){
                janrainData =janrainCallout(newAccount.PersonEmail);
            }
            else{
                janrainData =janrainCallout(oldAccount.PersonEmail);
            }
            
            if(janrainData != null && (janrainData.result != null && janrainData.stat=='ok')){
                compareNewOldXCareJanrain(newAccount, oldAccount, janrainData);
            }else{
                if(String.isNotEmpty(newAccount.PersonOtherCountry) && validateCounrty(newAccount.PersonOtherCountry)){
                 //   AccountHelper acctHelper = new AccountHelper(newAccount);
                  //  String accountData = JSON.serialize(acctHelper);
                    bicrCallout(newAccount);
                    if(newAccount.Locale__c == null || newAccount.Locale__c =='')
                    {
                        newAccount.Locale__c = B2C_SFMC_LocaleGenerator.getLocaleForConsumerRegistration(newAccount.PersonOtherCountry,newAccount.Language__c);
                    }
                    if(isUUIDSuccess == true)
                        Database.update(newAccount,false);
                } 
            }
        }
    }
    public static void crAfterInsert(Account newAccount){
        AccountHelper acctHelperNew = new AccountHelper(newAccount);
        String newAccountData = JSON.serialize(acctHelperNew);
        if(!isSFMCCRRecurssion){
            crAfterInsert(newAccountData);
        }
        isSFMCCRRecurssion=true;
        isSFMCConsRegCalled =true;
    }
    @future(callout=true)
    public static void crAfterInsert(String newAccountData){
        AccountHelper actHelperNew = (AccountHelper) JSON.deserialize(newAccountData, AccountHelper.class);
        Account newAccount = actHelperNew.account;
        if(newAccount !=null && newAccount.PersonEmail !=null){
            B2C_SFMC_JanRainResponseParser janrainData =janrainCallout(newAccount.PersonEmail);
            
            if(janrainData !=null && (janrainData.result !=null && janrainData.stat=='OK')){
                compareJanRainWithAccount(newAccount, janrainData);
            }else{
                if(String.isNotEmpty(newAccount.PersonOtherCountry) && validateCounrty(newAccount.PersonOtherCountry)){
                    bicrCallout(newAccount);
                    if(newAccount.Locale__c == null || newAccount.Locale__c =='')
                    {
                        newAccount.Locale__c = B2C_SFMC_LocaleGenerator.getLocaleForConsumerRegistration(newAccount.PersonOtherCountry,newAccount.Language__c);
                    }
                    if(isUUIDSuccess == true)
                        Database.update(newAccount,false);
                } 
            }
        }
    }
    public static void compareNewOldXCareJanrain(Account newAccount,Account oldAccount,B2C_SFMC_JanRainResponseParser janRainData){
        Boolean isDifference = false;
        Boolean isDifferentFirstName = false;
        Boolean isDifferentLastName = false;
        Boolean isDifferentPersonOtherCountry = false;
        Boolean isDifferentPersonEmail = false;
        Boolean isDifferentGender = false;
        Boolean isDifferentLocale = false;
        Boolean isDifferentOpt = false;
        Boolean isDiffUpdateFromJanrain = false;
        
        if(newAccount.PersonEmail !=oldAccount.PersonEmail){
            isDifference = true;
            isDifferentPersonEmail = true;
            newAccount.UUID__c = '';
        }
        
        if(newAccount.Permission_Granted__c != oldAccount.Permission_Granted__c){
            isDifference = true;
            isDifferentOpt = true;
        }
        
        if(isDifference){
            Account JanRainAccount = new Account(Id=oldAccount.Id);
            Boolean isJanRain = false;   
            
            //Added by Nithin Vemula to update the Opt In information in Janrain(US-3330032)                  
            if(isDifferentOpt && newAccount.Permission_Granted__c==Label.B2C_OptIn && (janRainData.result.receiveMarketingEmail==null ||!janRainData.result.receiveMarketingEmail)){
                JanRainAccount.Permission_Granted__c=Label.B2C_OptIn;
                isJanRain = true;
            }
            //End of changes done by Nithin Vemula 
            
            /*Dont remove this commented code
if(isDifferentFirstName){

JanRainAccount.FirstName = newAccount.FirstName;

isJanRain = true;
}else{
if(janRainData.result.givenName !=null && janRainData.result.givenName!=oldAccount.FirstName){
newAccount.FirstName = janRainData.result.givenName;

}
} 
if(isDifferentLastName){
JanRainAccount.LastName = newAccount.LastName;
isJanRain = true;

}else{
if(janRainData.result.familyName !=null && janRainData.result.familyName!=oldAccount.LastName){
newAccount.LastName = janRainData.result.familyName;
}

} 
if(isDifferentPersonOtherCountry){
JanRainAccount.PersonOtherCountry = newAccount.PersonOtherCountry;
isJanRain = true;
}
if(isDifferentPersonEmail){
JanRainAccount.PersonEmail = newAccount.PersonEmail;
isJanRain = true;
}
if(isDifferentGender){
JanRainAccount.Gender__c = newAccount.Gender__c;
isJanRain = true;
}else{
if(janRainData.result.gender !=null && janRainData.result.gender!=oldAccount.Gender__c){
newAccount.Gender__c = janRainData.result.gender;
}
} 
if(isDifferentLocale){
JanRainAccount.Locale__c = newAccount.Locale__c;
isJanRain = true;
}else{
if(janRainData.result.locale !=null && janRainData.result.locale!=oldAccount.Locale__c){
newAccount.Locale__c = janRainData.result.locale;
}
} 
if(isDifferentOpt){
if(newAccount.Permission_Granted__c==Label.B2C_OptIn && (janRainData.result.receiveMarketingEmail==null ||!janRainData.result.receiveMarketingEmail)){
JanRainAccount.Permission_Granted__c=Label.B2C_OptIn;
isJanRain = true;
}
if(newAccount.Permission_Granted__c!=Label.B2C_OptIn && janRainData.result.receiveMarketingEmail!=null && janRainData.result.receiveMarketingEmail){
newAccount.Permission_Granted__c=Label.B2C_OptIn;
}
}else{
if(oldAccount.Permission_Granted__c==Label.B2C_OptIn && (janRainData.result.receiveMarketingEmail==null || !janRainData.result.receiveMarketingEmail)){
newAccount.Permission_Granted__c=Label.B2C_OptOut;
}
if(oldAccount.Permission_Granted__c!=Label.B2C_OptIn && janRainData.result.receiveMarketingEmail!=null && janRainData.result.receiveMarketingEmail){
newAccount.Permission_Granted__c=Label.B2C_OptIn;

}
}*/
            
            if(isJanRain){
                if(String.isNotEmpty(oldAccount.UUID__c)){
                    JanRainAccount.UUID__c = oldAccount.UUID__c;
                    
                }
                //Adding Else block to fix SFMC issue- Sujit
                else{
                    JanRainAccount.UUID__c = janRainData.result.uuid;
                    newAccount.UUID__c = janRainData.result.uuid;
                }
                if(!isDifferentLocale){
                    if(String.isNotEmpty(newAccount.Locale__c)){
                        JanRainAccount.Locale__c = newAccount.Locale__c;
                    }
                }
             
                if(!isDifferentPersonOtherCountry){
                    if(String.isNotEmpty(newAccount.PersonOtherCountry))
                        JanRainAccount.PersonOtherCountry = newAccount.PersonOtherCountry;
                }
                
                if(String.isNotEmpty(JanRainAccount.PersonOtherCountry) && validateCounrty(JanRainAccount.PersonOtherCountry)){
                    
                    consumerCalloutWithUUId(JanRainAccount);
                    if(isDifferentPersonEmail == true){
                        
                        update janrainAccount;
                    }
                }
            }
        }
        else{
            /*Do not remove this commented code
if(janRainData.result.givenName !=null && janRainData.result.givenName !=oldAccount.FirstName){


isDiffUpdateFromJanrain = true;
}
if(janRainData.result.familyName !=null && janRainData.result.familyName!=oldAccount.LastName){


isDiffUpdateFromJanrain = true;
}
if(janRainData.result.email!=null && janRainData.result.email!=oldAccount.PersonEmail){

isDiffUpdateFromJanrain = true;
}
if(janRainData.result.gender!=null && janRainData.result.gender!=oldAccount.Gender__c){

isDiffUpdateFromJanrain = true;
}
if(janRainData.result.locale!=null && janRainData.result.locale!=oldAccount.Locale__c && (oldAccount.Locale__c == null || oldAccount.Locale__c =='')){

isDiffUpdateFromJanrain = true;
}
if(oldAccount.Permission_Granted__c==Label.B2C_OptIn && (janRainData.result.receiveMarketingEmail==null ||!janRainData.result.receiveMarketingEmail)){

isDiffUpdateFromJanrain = true;
}
if(oldAccount.Permission_Granted__c!=Label.B2C_OptIn && janRainData.result.receiveMarketingEmail!=null && janRainData.result.receiveMarketingEmail){

isDiffUpdateFromJanrain = true;
}*/
            if(janRainData.result.uuid !=null)
            {
                isDiffUpdateFromJanrain = true;
                newAccount.UUID__c = janRainData.result.uuid;
            }
            if(janRainData.result.consentRecords !=null && janRainData.result.consentRecords.size() > 0)
            {
                isDiffUpdateFromJanrain = true;
                newAccount.Double_Opt_In_Status_Janrain__c = janRainData.result.consentRecords[0].doubleOptInStatus;
            }
        }
        if(newAccount!=null &&(isDiffUpdateFromJanrain == true || isDifference== true)){
          //  System.debug('New_Account_Testing');
            //B2C_SFMC_ConsumerRegistrationCallout.existingCustomerRegistration(newAccount);	//US-2270920:21-Oct-2022:Abhinaba Poddar:Added to fix Profile merge mails issue
            Database.update(newAccount,false);
        }    }
    
    public static void consumerCalloutWithUUId(Account a){
        try{
            if(String.isNotEmpty(a.PersonOtherCountry) && validateCounrty(a.PersonOtherCountry)){
                B2C_SFMC_ConsumerRegistrationCallout response= new B2C_SFMC_ConsumerRegistrationCallout();
                response.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
                if(a.UUID__c == '' || a.UUID__c == null){
                    a.UUID__c = response.newRegistrationdata.uuid;
                }
            }
        }catch(exception e){}
    }
    
    public static String calloutConsumerRegistrationWeb(Account a){
        String uuid = '';
        try{
            if(String.isNotEmpty(a.PersonOtherCountry) && validateCounrty(a.PersonOtherCountry)){
                B2C_SFMC_ConsumerRegistrationCallout response= new B2C_SFMC_ConsumerRegistrationCallout();
                response.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
                if(response.newRegistrationdata !=null && response.newRegistrationdata.uuid !=null){
                    uuid = response.newRegistrationdata.uuid;
                }
            }
        }catch(exception e){}
        return uuid;
    }
    
    /**
***Method for Janrain callout 
*** Modified By           : Pushkar
*** Modified Date         : 02/12/2020
*** Modification description   : Commented old code called classes B2C_JanRainData,B2C_HttpCallout (sending query in url)
added B2C_JanRainRestCallOut.getDataFromJanRain(email); to send the query in body.
**/
    public static B2C_SFMC_JanRainResponseParser janrainCallout(String email){
        B2C_SFMC_JanRainResponseParser requestParser;
        try{
            String janrainResultString;            
            janrainResultString = B2C_JanRainRestCallOut.getDataFromJanRain(email);
            requestParser = B2C_SFMC_JanRainResponseParser.parse(janrainResultString);
        }catch(Exception e){
           // system.debug('--Exception from janrainCallout method of B2C_SFMC_ConsumerRegistration--'+e);
        }
        if(Test.IsRunningTest()){
            return B2C_SFMC_JanRainResponseParser.parse('{"result":{"givenName":"Mr","email":"va@getnada.com","uuidHash":"996cd9d2a501b05ba0fb782c742e43b591e89458df9382ed1ff4d9d48688745b","lastUpdated":"2021-02-03 05:59:35.841747 +0000","primaryAddress":{"address2":null,"phone":null,"houseNumber":null,"state":null,"address3":null,"country":"VA","zip":null,"dayTimePhoneNumber":null,"company":null,"city":null,"address1":null,"zipPlus4":null,"mobile":null,"stateAbbreviation":null},"uuid":"176418f0-b977-4a32-a2cf-e6e03bae94c5","created":"2020-11-06 09:34:28.759578 +0000","consentRecords":[{"doubleOptInStatus":"PENDING","sourceId":"81385","consentId":"DIRECT_MARKETING","optInProvided":true,"id":1627207778,"doubleOptInProvidedAt":"2021-02-03 05:59:35 +0000","optInProvidedAt":"2021-02-03 05:59:35 +0000"}],"locale":"it-IT","profiles":[],"marketingOptIn":{"locale":"it-IT","timestamp":null},"birthday":null,"lastLogin":null,"familyName":"VAtican","gender":null,"visitedMicroSites":[{"microSiteID":"81385","id":1627207779,"timestamp":"2020-11-06 09:34:28 +0000"}],"emailVerified":null,"hasCredentials":false,"receiveMarketingEmail":null},"stat":"ok"}');
        }
        return requestParser ;
    }
    
    public static boolean validateCounrty(String getCountry){
        Map<String,B2C_CountrySettings__c> countriesForMicroService = B2C_CountrySettings__c.getAll();
        boolean IsSFMCEnabled = false; // US 2596079 :         system.debug('--getCountry--'+getCountry);
        String setCountry = trimCountry(getCountry); //US 2596079 :         system.debug('--setCountry--'+setCountry);
        if(String.isNotEmpty(setCountry)){
            IsSFMCEnabled = countriesForMicroService.get(setCountry).SFMC_Enabled__c;
        }
        return IsSFMCEnabled;
    }
    public static String trimCountry(String getCountry){
        String returnCountry = '';
        if(String.isNotEmpty(getCountry)){
            Map<String,B2C_SFMC_Locale_ConsumerRegistraion__c> localeForMicroService = B2C_SFMC_Locale_ConsumerRegistraion__c.getAll();
            if(localeForMicroService !=null && localeForMicroService.size()>0){
                B2C_SFMC_Locale_ConsumerRegistraion__c setlocale = localeForMicroService.get(getCountry); //US 2596079 : system.debug('--setlocale--'+setlocale);
                if(setlocale !=null && String.isNotEmpty(setlocale.B2C_SFMC_CountryCode__c)){
                    returnCountry = setlocale.B2C_SFMC_CountryCode__c; //US 2596079 : system.debug('--returnCountry--'+returnCountry);
                }
            }
        }
        return returnCountry;
    }
    
    public static void compareJanRainWithAccount(Account acct,B2C_SFMC_JanRainResponseParser janRainData){
        Boolean isDifference = false;
        Account janrainAccount = new Account();
        if(acct.FirstName!=null && janRainData.result.givenName !=null && janRainData.result.givenName !=acct.FirstName){
            
            isDifference = true;
        }
        if(acct.LastName!=null && janRainData.result.familyName !=null && janRainData.result.familyName !=acct.LastName){
            
            isDifference = true;
        }
        
        if(acct.PersonOtherCountry!=null && janRainData.result.primaryAddress.country !=null && janRainData.result.primaryAddress.country!=acct.PersonOtherCountry){
            
            isDifference = true;
        }
        
        if(acct.Gender__c!=null && janRainData.result.gender!=null && janRainData.result.gender!=acct.Gender__c){
            
            isDifference = true;
        }
        
        if(acct.Locale__c!=null && janRainData.result.locale!=null && janRainData.result.locale!=acct.Locale__c){
            
            isDifference = true;
        }
        
        if(acct.UUID__c!=null && janRainData.result.locale!=null && janRainData.result.uuid!=acct.UUID__c){
            janrainAccount.UUID__c = acct.UUID__c;
            isDifference = true;
        }else{
            if(acct.UUID__c==null && janRainData.result.uuid !=null ){
                acct.UUID__c = janRainData.result.uuid;
            }
        }
        if( janRainData.result.consentRecords.size() > 0 && janRainData.result.consentRecords[0].doubleOptInStatus!=null){
            acct.Double_Opt_In_Status_Janrain__c = janRainData.result.consentRecords[0].doubleOptInStatus;
        }
        if(acct.Permission_Granted__c==Label.B2C_OptIn && (janRainData.result.receiveMarketingEmail==null ||!janRainData.result.receiveMarketingEmail)){
            
            isDifference = true;
        }
        
        if(isDifference){
            if(String.isNotEmpty(janrainAccount.PersonOtherCountry) && validateCounrty(janrainAccount.PersonOtherCountry)){
                if(janRainData.result.uuid!=null)
                    janrainAccount.UUID__c = janRainData.result.uuid;
                if(acct.PersonEmail == null && janRainData.result.email !=null){
                    janrainAccount.PersonEmail = janRainData.result.email;
                }else{
                    if(acct.PersonEmail !=null){
                        janrainAccount.PersonEmail = acct.PersonEmail;
                    }
                }
                bicrCallout(janrainAccount);
            }            
        }
        if(acct!=null && acct.Id!=null){
            Database.update(acct, false);
        }
    }
    
    public static void bicrCallout(Account a){
        String uuid = calloutConsumerRegistrationWeb(a);
        if(uuid !=null && uuid!=''){
            a.UUID__c = uuid;
            isUUIDSuccess = true;
        }
    }
    public static Account getMSAPersonAccount(String emailAddress, String mobile){
        List<Account>PersonAccountInfo = new List<Account>();
        //added by Saheli pal (mobilephone check if block)
        try{
            if(String.isNotEmpty(mobile)){
                PersonAccountInfo= [Select id,FirstName,LastName,PersonOtherCountry,PersonEmail,Permission_Granted__c,Locale__c,
                                    PersonOtherStreet,PersonOtherCity,PersonOtherState,PersonOtherPostalCode,PersonOtherCountryCode,
                                    Gender__c,Language__c,PersonContactId,UUID__c,PersonMobilePhone
                                    From Account
                                    Where isPersonAccount = true AND (PersonMobilePhone = :mobile OR PersonHomePhone=:mobile OR PersonOtherPhone=:mobile)
                                    Order by LastModifiedDate DESC limit 1];
                if (PersonAccountInfo!=null && !PersonAccountInfo.isEmpty()) {
                    return PersonAccountInfo[0];   // already existing account
                }
            }
            if(String.isNotEmpty(emailAddress)){
                PersonAccountInfo= [Select id,FirstName,LastName,PersonOtherCountry,PersonEmail,Permission_Granted__c,Locale__c,
                                    PersonOtherStreet,PersonOtherCity,PersonOtherState,PersonOtherPostalCode,PersonOtherCountryCode,
                                    Gender__c,Language__c,PersonContactId,UUID__c,PersonMobilePhone
                                    From Account
                                    Where isPersonAccount = true AND PersonEmail=:emailAddress
                                    Order by LastModifiedDate DESC limit 1];
                if (PersonAccountInfo!=null && !PersonAccountInfo.isEmpty()) {
                    return PersonAccountInfo[0];   // already existing account
                }
            }
        }catch(QueryException ex){
           // system.debug('MSA PersonAccount Query Failed ' + ex);
        }
        return null;
    }
    
    public static void updateAccountWeb(Case c,Account a){
        Boolean isDifference = false;
        
        if(c.Opt_In__c!=null && c.Opt_In__c && a.Permission_Granted__c!=Label.B2C_OptIn) {
            a.Permission_Granted__c=Label.B2C_OptIn;
            isDifference = true;
        }
        
        /* Modied by   :  Pushkar
* Descrption   :Code commentted as per the user Story 998599. 
* Not sending the updates on any fields (Other than Permission Granted & Email ) to MSA
*/
        
        if(c.Email_Address__c!=null && c.Email_Address__c!=a.PersonEmail){
            a.PersonEmail=c.Email_Address__c;
            
            isDifference = true;
        }
        /* Modified By : Srijan Saurya
* Description : 18th March 2021 - #1197904, #1198954, #1198957, #1198958 : For webform language and country updating referencing B2C_Web2CaseService
*/
        if(c.Language__c != null && c.Language__c != a.Language__c){
            a.Language__c = c.Language__c;
            isDifference = true;
        }
        if(c.Home_Country__c != null && c.Home_Country__c != a.PersonOtherCountry){
            a.PersonOtherCountry = c.Home_Country__c;
            isDifference = true;
        }
        if(c.Home_State_Province__c != null && c.Home_State_Province__c != a.PersonOtherState){
            a.PersonOtherState = c.Home_State_Province__c;
            isDifference = true;
        }
        if(c.Home_City__c != null && c.Home_City__c != a.PersonOtherCity){
            a.PersonOtherCity = c.Home_City__c;
            isDifference = true;
        }
        if(c.Home_Street_Number__c != null && c.Home_Street_Number__c != a.PersonOtherStreet){
            a.PersonOtherStreet = c.Home_Street_Number__c;
            isDifference = true;
        }
        if(c.Home_Zip_Postal_Code__c != null && c.Home_Zip_Postal_Code__c != a.PersonOtherPostalCode){
            a.PersonOtherPostalCode = c.Home_Zip_Postal_Code__c;
            isDifference = true;
        }
        if(isDifference){
            Database.update(a,false);
        }
    }
    
    public class AccountHelper{
        public Account account{get;set;}
        public AccountHelper(Account accountValue){
            account = accountValue;
        }
    }
}