/**@Last Modified By : Anshuman Pratap Singh ((US3361046) ST Issues Implementation)
@Last Modified Date: 13/03/2025 - Shanvi Kayal (US3618426) SonarQube Issues.
@Last Modified Date: 15/07/2025 - Nithin Vemula (US-3827844) modified if-else block in getJanrainProducts method.
**/


public without sharing class B2C_AccountSearchControllerLtngNew1 {
    public static final String EXCEPTION_PREFIX = 'Exception: ';
    public static final String NOT_ASKED = 'Not Asked';
    public static final String OPT_OUT = 'Opt Out';
    public static final String OPT_IN = 'Opt In';
    public static List<B2C_360AccountSearch> search360List; // = new List<B2C_360AccountSearch>();
    public static Integer sizeSFDCList;
    public static Integer sizeJanrainList;
    public static transient string messageString;
    public static transient string messageString360;
    public static List<Account> seacrhedAccountList;
    public static List<Account> searchAccList;
    Public static Set<Account> searchAccountSet;
    public static Boolean invalid = false;
    public static boolean renderCheck;
    public static boolean errorFlag;
    public static boolean timedouterror;
    private static String connector = '';
    private static String janrainURL;
    private static String janrainclientId;
    private static String janrainclientsecret;
    private static String janrainProductURL;
    private static String janrainTimeout;
    private static B2C_360AccountSearch search360;
    public static String uuid {get;set;}
    public static Map<string, string> accEmailUUIDMap = new Map<String, String>();
    public static boolean renderCheck360;
    public static boolean errorFlag360;
    private static Account accountRecord;
    private static B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation;
    private static List<Account> accountInsertList;
    public static string janrainEmail;   //Added By Nithin Vemula
    public static WC_ProofOfPurchaseCallout.AssetWrapper assetWrapper;
    public class B2C_360AccountSearch {
        public string email360 {get;set;}
        public String lastlogin360 {get;set;}
        public string LastName360 {get;set;}
        public string FullName360 {get;set;}
        public string gender360 {get;set;}
        public string uuid360 {get;set;}
        public string birthday360 {get;set;}
        public string primaryAddress1360 {get;set;}
        public string givenname360 {get;set;}
        public string primaryAddress2360 {get;set;}
        public string primaryAddress3360 {get;set;}
        public string city360 {get;set;}
        public string mobile360 {get;set;}
        public string zip360 {get;set;}
        public string state360 {get;set;}
        public string country360 {get;set;}
        public B2C_ConsumerProducts[] products360 {get;set;}
        //New field added as part of US252331
        public string receiveMarketingEmail360 {get;set;}
        public Boolean receiveMarketingEmailStatus360 {get;set;}
    }
    
    public class B2C_ConsumerProducts {
        public String productRegistrationID;
        public string productModelNumber;
        public string userUUID;
        public String deviceName;
        public String productId;
        public String uuid;
        public String purchaseDate;
        public String contractNumber;
        public String warrantyInMonths;
        public Boolean extendedWarranty;
        public String productSerialNumber;
        public String registrationDate;
        public String warrantyEndDate;
        public String productCatalogLocaleId;
    }
    
    @AuraEnabled
    public static String getAccounts(string accemail, string accphone, boolean matchletters) {
        String methodName = 'getAccounts>> ';
        String accphoneWithoutDash;
        String searchQueryEmail;
        String searchQueryPhone;
        sizeSFDCList = 0;
        sizeJanrainList= 0;
        messageString = '';
        messageString360 = '';
        search360List = new List<B2C_360AccountSearch>();
        seacrhedAccountList = new List<Account>(); 
        searchAccList = new List<Account>();
        errorFlag = false;
        searchAccountSet = new Set<Account>();
        Set<Id> accountIdsToRestrict = new Set<Id>();
        RecordType rType = B2C_AccountDAO.getPersonAccountRecordType(); 
        String personId = rType.id;
        
        if (!String.isBlank(accemail)) {
            String x = accemail;
            String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
            Pattern MyPattern = Pattern.compile(emailRegex);
            Matcher myMatcher = MyPattern.matcher(x);
            if (!myMatcher.matches()) {
                invalid = true;
                renderCheck = false;
                errorFlag = true;
                messageString = messageString + 'Please enter a valid Email';
            }
            else {
                invalid = false;
                searchQueryEmail = 'FIND \'' + String.escapeSingleQuotes(accemail) + '\' IN EMAIL FIELDS RETURNING Account (id, Other_Email__c, Name, AccountNumber, Primary_Phone__c,';
                searchQueryEmail +='PersonEmail, Phone, FirstName, LastName, PersonOtherAddress, PersonOtherCountry, PersonOtherPostalCode,'; 
                searchQueryEmail +='BillingCountry, BillingState, BillingPostalCode, ShippingPostalCode, PersonOtherCity,';
                searchQueryEmail +='PersonOtherState, PersonOtherStreet, PersonMailingCity, PersonMailingStreet, PersonMailingCountry, PersonMailingState, PersonMailingPostalCode, PersonHomePhone,';
                searchQueryEmail +='PersonMobilePhone, PersonOtherPhone, BillingCity, BillingStreet, ShippingStreet, ShippingCity, ShippingCountry, ShippingState, UUID__c where RecordTypeId =:personId)';
            }
        }
        
        if (searchQueryEmail != '' && searchQueryEmail != null) {
            List<List<sObject>> searchAccList = search.query(searchQueryEmail);
            if (searchAccList != null && searchAccList.size() > 0) {
                List<Account> accounts = ((List<Account>)searchAccList[0]);
                system.debug(methodName + 'accounts--'+accounts);
                if (accounts != null && accounts.size() > 0) {
                    searchAccountSet.addAll(accounts);
                }
            } 
        }
        
        if (searchAccountSet.size() > 0) {
            for (Account acc : searchAccountSet)
                accountIdsToRestrict.add(acc.Id);
        }
        
        if (accphone != '') {
            String x = accphone;
            String phoneRegex = '^[0-9+-]+$';
            Pattern MyPattern = Pattern.compile(phoneRegex);
            Matcher myMatcher = MyPattern.matcher(x);
            if (!myMatcher.matches()) {
                invalid = true;
                renderCheck = false;
                errorFlag = true;
                messageString = messageString +'Please enter a valid Phone Number';
            }
            else {
                invalid = false;
            }
            if (accphone.contains('-'))
                accphoneWithoutDash= accphone.replaceAll('-','');
            else
                accphoneWithoutDash = accphone;
            searchQueryPhone = 'FIND \'' + String.escapeSingleQuotes(accphoneWithoutDash) + '\' IN PHONE FIELDS RETURNING Account (id, Other_Email__c,Name,AccountNumber, Primary_Phone__c,';
            searchQueryPhone +='PersonEmail,Phone,FirstName,LastName,PersonOtherAddress,PersonOtherCountry,';
            searchQueryPhone +='PersonOtherPostalCode,BillingCountry,BillingState,BillingPostalCode,ShippingPostalCode,PersonOtherCity,';
            searchQueryPhone +='PersonOtherState,PersonOtherStreet,PersonMailingCity,PersonMailingStreet,PersonMailingCountry,PersonMailingState,PersonMailingPostalCode,PersonHomePhone,';
            searchQueryPhone +='PersonMobilePhone,PersonOtherPhone,BillingCity,BillingStreet,ShippingStreet,ShippingCity,ShippingCountry,ShippingState,UUID__c  where RecordTypeId =:personId)';
        }
        
        if (searchQueryPhone != '' && searchQueryPhone != null) {
            List<List<sObject>> searchAccList1 = search.query(searchQueryPhone);
            if (searchAccList1 != null && searchAccList1.size() > 0) {
                List<Account> accountsListPhone = ((List<Account>)searchAccList1 [0]);
                if (accountsListPhone != null && accountsListPhone.size() > 0 ) {
                    if (accountIdsToRestrict != null && accountIdsToRestrict.size() > 0) {
                        searchAccountSet.clear();
                        for (Account acc : accountsListPhone) {
                            if (accountIdsToRestrict.contains(acc.id))
                                searchAccountSet.add(acc);
                        }
                    }
                    else {
                        searchAccountSet.addAll(accountsListPhone);
                    }
                }
            }
        }
        
        if (invalid == false) {
            sizeSFDCList = searchAccountSet.size();
            if (searchAccountSet != null && !searchAccountSet.isEmpty()) {
                if (searchAccountSet.size()>25) {
                    errorFlag = true;
                    messageString = messageString +Label.B2C_MoreThan25Records;
                }
                else {
                    errorFlag = false;
                }
                renderCheck=true;
            } 
            else {
                messageString = messageString +Label.B2C_NoRecordFound;
                renderCheck = false;
                errorFlag = true;
            }
            seacrhedAccountList = new List<Account>(searchAccountSet);
            if (!matchletters) {
                account360(accemail, accphone);
            }
        }
        
        Map<String, List<Object>> result = new Map<String, List<Object>>();
        result.put('janRainList', search360List);
        result.put('sfList', seacrhedAccountList);
        return json.serialize(result);
    }
    
    @TestVisible private static void account360(String accemail, String phone) {
        String methodName = 'account360>> ';
        Map<String,Object> resultMap = new Map<String,Object>();
        Map<String,Object> primaryAddressMap = new Map<String,Object>();
        Map<String,Object> parameters = new Map<String,Object>();
        String errorMsg;
        String status;
        try {
            populateJanrainSettings();
            timedouterror = false;
            String finalUrl = searchString360(accemail, phone);
            B2C_HttpCallout htp = new B2C_HttpCallout();
            String jainrainResponse;
            
            if (!Test.IsRunningTest()) {
                jainrainResponse = htp.getContent(finalUrl);
            }
            else {
                jainrainResponse = '{"result_count":1,"results":[{"lastModifiedDate":null,"providerMergedLast":null,' +
                    '"preferredLanguage":"en","post_login_confirmation":[],"streamiumServicesTCAgreed":null,' +
                    '"birthday":"1990-04-14","consumerPoints":null,"batchId":null,"familyName":"Lall","friends":[],' +
                    '"weddingDate":null,"interestStreamiumSurveys":null,"interestAvent":null,"lastModifiedSource":"web",' +
                    '"catalogLocaleItem":"en_GB_CONSUMER","receiveMarketingEmail":false,"familyId":null,"children":[],' +
                    '"consumerInterests":[],"profiles":[],"legacyID":null,"id":16148235,"deactivatedAccount":null,' +
                    '"avmTCAgreed":null,"interestCommunications":null,"campaigns":[],"badgeVillePlayerIDs":[],' +
                    '"nettvTCAgreed":true,"visitedMicroSites":[{"microSiteID":"81145","id":16148237,' +
                    '"timestamp":"2014-08-01 09:27:17 +0000"},{"microSiteID":"81145","id":16149126,' +
                    '"timestamp":"2014-08-01 11:09:28 +0000"}],"middleName":null,"familyRole":null,' +
                    '"emailVerified":"2014-08-01 09:27:28.647891 +0000","primaryAddress":{"company":null,' +
                    '"address2":"","zipPlus4":null,"city":"Eindhoven","state":"Netherlands","address1":"24 Jan ",' +
                    '"houseNumber":"24 E ","phone":null,"dayTimePhoneNumber":null,"zip":"5656 EE","mobile":null,' +
                    '"country":"NL","address3":""},"gender":"male","lastUpdated":"2014-08-01 11:10:34.647416 +0000",' +
                    '"password":{"value":"$2a$04$yuAZhY7jOIoHkzg/B3sqseTS8JSt.vKx03jQG2AHbY5pbk3KEkaam",' +
                    '"type":"password-bcrypt"},"roles":[{"id":16148236,"role":"consumer","expiryDate":null,' +
                    '"role_assigned":"2014-08-01 09:27:17 +0000","verifier":null}],"email":"partner.abhik.lall@philips.com",' +
                    '"givenName":"Abhik","created":"2014-08-01 09:27:17.015277 +0000","uuid":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b"}],' +
                    '"stat":"ok"}';            }
            
            parameters = (Map<String,Object>)JSON.deserializeUntyped(jainrainResponse);
            List<Object> deserializedResultList = (List<Object>)parameters.get('results');
            
            if (deserializedResultList != null && !deserializedResultList.IsEmpty()) {
                for (Object strt : deserializedResultList) {
                    resultMap = (Map<String, Object>)strt;
                    primaryAddressMap = (Map<String,Object>)resultMap.get('primaryAddress');
                    if (resultMap.values() != null) {
                        search360 = new B2C_360AccountSearch(); 
                        if (resultMap.get('email') != null) {
                            search360.email360 = (String)resultMap.get('email');
                        }
                        if (resultMap.get('uuid') != null) {
                            search360.uuid360  = (String)resultMap.get('uuid');
                        }
                        if (search360.uuid360 != null && search360.uuid360 != '') {
                            uuid = search360.uuid360 ;
                        }
                        if (resultMap.get('lastLogin') != null) {
                            search360.lastlogin360 = (String)resultMap.get('lastLogin');
                        }
                        if (resultMap.get('givenName') != null) {
                            search360.givenname360 = (String)resultMap.get('givenName');
                        }
                        if (resultMap.get('familyName') != null) {
                            search360.LastName360 =  (String)resultMap.get('familyName');
                        }
                        String givenName = (null != resultMap.get('givenName')) ? (String) resultMap.get('givenName') : '';
                        String familyName = (null != resultMap.get('familyName')) ? (String) resultMap.get('familyName') : '';
                        
                        search360.FullName360 = givenName + ' ' + familyName;                        
                        if (resultMap.get('gender') != null) {
                            search360.gender360= (String)resultMap.get('gender');
                        }
                        if (resultMap.get('birthday') != null) {
                            search360.birthday360 = (String)resultMap.get('birthday');
                        }
                        if (resultMap.get('receiveMarketingEmail') != null && resultMap.get('receiveMarketingEmail') != '') {
                            search360.receiveMarketingEmail360 = 'NotNull';
                            search360.receiveMarketingEmailStatus360 = (Boolean)resultMap.get('receiveMarketingEmail');
                        }
                    }   
                    if (primaryAddressMap.get('address1') != null) {
                        search360.primaryAddress1360 = (String)primaryAddressMap.get('address1');
                    }
                    if (primaryAddressMap.get('address2') != null) {
                        search360.primaryAddress2360 = (String)primaryAddressMap.get('address2');
                    }
                    if (primaryAddressMap.get('address3') != null) {
                        search360.primaryAddress3360 = (String)primaryAddressMap.get('address3');
                    }
                    if (primaryAddressMap.get('city') != null) {
                        search360.city360 = (String)primaryAddressMap.get('city');
                    }
                    if (primaryAddressMap.get('dayTimePhoneNumber') != null) {
                        search360.mobile360 = (String)primaryAddressMap.get('dayTimePhoneNumber');
                    }
                    if (primaryAddressMap.get('zip') != null) {
                        search360.zip360 = (String)primaryAddressMap.get('zip');
                    }
                    if (primaryAddressMap.get('country') != null) {
                        search360.country360 = (String)primaryAddressMap.get('country');
                    }
                    if (primaryAddressMap.get('state')!=null) {
                        search360.state360=(String)primaryAddressMap.get('state');
                    }
                    search360List.add(search360); 
                    if (resultMap.get('email') != NULL && resultMap.get('email') != '' && resultMap.get('uuid') != null && resultMap.get('uuid') != '') {
                        accEmailUUIDMap.put((String)resultMap.get('email'), (String)resultMap.get('uuid'));
                        system.debug('accEmailUUIDMap'+accEmailUUIDMap);
                    }
                }
                sizeJanrainList = search360List.size();
            }
            else {
                errorMsg = (String)parameters.get('error_description');
                status =(String)parameters.get('stat');
            }
            
            if (search360List!= null && !search360List.IsEmpty()) {
                renderCheck360 = true;
                errorFlag360 = false;
            }
            else {
                renderCheck360 = false;
                errorFlag360 = true;
                if (status.equals('ok')) {
                    messageString360 = messageString360 + 'No records found.';
                }
                else {
                    messageString360 = messageString360 + errorMsg;
                }
            }
            
            if (search360List.size() > 25) {
                errorFlag360 = true;
                messageString360 = messageString360 +Label.B2C_MoreThan25Records;
                renderCheck360 = false;
                search360List.clear();
            }
        }
        catch (NullPointerException e) {
            System.debug(methodName + EXCEPTION_PREFIX+e);
            System.debug(methodName + e.getStackTraceString());
        }
        catch (DMLException e) {
            System.debug(methodName + EXCEPTION_PREFIX+e);
            System.debug(methodName + e.getStackTraceString());
        }
        catch (Exception e) {
            System.debug(methodName + EXCEPTION_PREFIX+e);
            System.debug(methodName + e.getStackTraceString());
            messageString360 = messageString360 + 'System Timed Out Exception';
            timedouterror = true;
            renderCheck360 = false;
        }  
    }
    
    @TestVisible private static String searchString360(String email, String phone) {
        String methodName = 'searchString360>> ';
        populateJanrainSettings();
        try {
            String janrainURLStarting = janrainURL+'&filter=';
            String janrainURLEnding = '&client_id='+janrainclientId+'&client_secret='+janrainclientsecret+'&timeout='+janrainTimeout;
            String finalUrl = '';
            connector = '';  
            if (!String.isBlank(email)) {
                finalUrl += connector + 'email=%27'+email+'%27';
                connector = 'AND' ;
            }
            if (phone != '') {
                finalUrl += connector + 'primaryAddress.dayTimePhoneNumber=%27'+phone+'%27';
                connector = 'AND' ;
            }
            finalUrl = janrainURLStarting + finalUrl + janrainURLEnding;
            return finalUrl ;
        }
        catch (Exception e) {
            System.debug(methodName + EXCEPTION_PREFIX+e);
            System.debug(methodName + e.getStackTraceString());
            return null;
        } 
    }
    
    @AuraEnabled
    public static string associateAccountToCase(Id recordId, string objectName, Id accountId) {
        String methodName = 'associateAccountToCase>>';
        try {
            Id caseId;
            switch on objectName {
                when 'LiveChatTranscript' {
                    List<LiveChatTranscript> lctList = new List<LiveChatTranscript>([select id, CaseId from LiveChatTranscript where id =: recordId]);
                    caseId = (String)lctList[0].get('CaseId');
                }
                when 'Case' {
                    caseId = recordId;
                }
                when 'MessagingSession' {
                    List<MessagingSession> msList = new List<MessagingSession>([select id, CaseId from MessagingSession where id =: recordId]);
                    caseId = (String)msList[0].get('CaseId');
                }when else {
                    System.debug('Unknown objectName: ' + objectName);
                    return null; 
                }
                
            }
            List<Case> caseList = [select id from case where id=:caseId];
            Case caseRecord = [Select Id, CaseNumber, ContactId, AccountId, AssetId, B2C_Sprout_Queue_Name__c from Case where Id=:caseId];
            
            caseList[0].AccountId = accountId;
            accountRecord = B2C_AccountDAO.getAccountRecord(accountId);
            if (accountRecord.UUID__c!='' && accountRecord.UUID__c!=NULL) {
                janrainEmail = accountRecord.personEmail; //Added By Nithin
                getJanrainProducts(accountRecord.UUID__c,accountRecord.id, recordId,null);
            }
            else if (accEmailUUIDMap.containskey(accountRecord.personEmail)) {
                janrainEmail = accountRecord.personEmail;//Added By Nithin
                getJanrainProducts(accEmailUUIDMap.get(accountRecord.personEmail), accountId, recordId,null);
                // Update the new UUID on the Account 
                accountRecord.UUID__c = accEmailUUIDMap.get(accountRecord.personEmail);
                update accountRecord;
                accountInsertList = new List<Account>();
                accountInsertList.add(accountRecord);
                B2C_AccountDAO.updatePersonAccountLst(WorkOrderInformation, accountInsertList);
                accountInsertList = new List<Account>(); 
            }
            if(caseRecord != null || accountRecord !=null){
                caseRecord.AccountId = accountId;
                if(accountRecord.PersonContactId != NULL ){
                    caseRecord.ContactId = accountRecord.PersonContactId; 
                }
                caseRecord.No_Info_Account__c= false;
                
                Database.DMLOptions dmo = new Database.DMLOptions();
                dmo.assignmentRuleHeader.useDefaultRule = true;
                Caserecord.setOptions(dmo);
                Database.update(Caserecord);
                
                //Sprout Code 
                boolean isSproutCase = false;
                if(objectName == 'Case' && caseRecord != null && caseRecord.B2C_Sprout_Queue_Name__c != null) {
                    isSproutCase = true;
                }
                if (isSproutCase == true) {  
                    String personaId = [select id, SproutSocialApp__PersonaId__c 
                                        from SproutSocialApp__Sprout_Social_Post__c 
                                        where SproutSocialApp__ParentId__c=:caseId limit 1].SproutSocialApp__PersonaId__c;
                    system.debug('personaId--'+personaId);
                    if(personaId !='') {
                        List<SproutSocialApp__Sprout_Social_Persona__c> persona = [select id, SproutSocialApp__ParentContact__c from SproutSocialApp__Sprout_Social_Persona__c where id=:personaId];
                        system.debug('persona--'+persona);
                        for(SproutSocialApp__Sprout_Social_Persona__c p : persona) {
                            p.SproutSocialApp__ParentContact__c = accountRecord.PersonContactId;
                        } 
                        update persona;
                    }
                }
                //
            }
        }
        catch (Exception e) {
            System.debug(methodName + EXCEPTION_PREFIX+e);
            System.debug(methodName + e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        }
        return 'success';
    }
    
    @AuraEnabled
    public static string associateAccount360ToCase(Id recordId, String objectName, String uuid, String janRainList) {
        String methodName = 'associateAccount360ToCase>> ';
        Boolean noAccInSalesforce = false; // sayali
        try {
            
            //search360List = (List<B2C_360AccountSearch>)Json.deserializeUntyped(janRainListStr);
            search360List = (List<B2C_360AccountSearch>)Json.deserialize(janRainList, List<B2C_360AccountSearch>.class);
            Id caseId;
            switch on objectName {
                when 'LiveChatTranscript' {
                    List<LiveChatTranscript> lctList = new List<LiveChatTranscript>([select id, CaseId from LiveChatTranscript where id =: recordId]);
                    caseId = (String)lctList[0].get('CaseId');
                }
                when 'Case' {
                    caseId = recordId;
                }
                when 'MessagingSession' {
                    List<MessagingSession> msList = new List<MessagingSession>([select id, CaseId from MessagingSession where id =: recordId]);
                    caseId = (String)msList[0].get('CaseId');
                } when else {
                    System.debug('Unknown objectName: ' + objectName);
                    return null;
                }
            }
            List<Case> caseList = [select id from case where id=:caseId];
            Case caseRec = [Select Id, CaseNumber, ContactId, AccountId, AssetId from Case where Id=:caseId];
            
            
            
            List<Account> existingAccountList = B2C_AccountDAO.getUUIDAccountList(uuid);
            system.debug('existingAccountList-->'+existingAccountList);
            if (existingAccountList!=null && !existingAccountList.IsEmpty()) {
                Case caseRecord = [Select Id, CaseNumber, ContactId, AccountId from Case where Id=:caseId];
                if (caseRecord != null) {
                    getJanrainProducts(uuid, existingAccountList[0].Id, caseId,janRainList);
                    caseRecord.AccountId = existingAccountList[0].Id;
                    if(existingAccountList[0].PersonContactId != NULL ){
                        caseRecord.ContactId = existingAccountList[0].PersonContactId;   
                    }
                    caseRecord.No_Info_Account__c = false;
                    
                    //commented below if as a part of Bug 2533652
                    /* if (caseRec.AssetId!= null || caseRec.AssetId!= '') {
caseRec.put('AssetId', '');
update caseRec;
}*/
                    B2C_CaseDAO.UpdateCase(WorkOrderInformation,caseRecord);
                }
            }
            else {
                List<Account> accountInsertList = new List<Account>();
                getJanrainProducts(uuid, NULL, caseId,janRainList);
                //commented below if as a part of Bug 2533652
                /*if (caseRec.AssetId!= null && caseRec.AssetId!= '') {
caseRec.put('AssetId', '');
update caseRec;
}*/
                //newly added start
                string email = search360List[0].email360;
                List<Account> accList = [Select Id, name, PersonContactId, PersonEmail from Account where PersonEmail =:email];
                //US 2317506:start  Added  if condition to resolve list index out of bound error 
                If(accList.size()>0 && accList!=null){
                    
                    // caseRec.AccountId = accList[0].Id;
                    //update caseRec;
                }else{
                    noAccInSalesforce = true;
                }
                
            }
        }
        catch (Exception e) {
            System.debug(methodName + EXCEPTION_PREFIX+e);
            System.debug(methodName + e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        }
        //US 2317506:END  Added  if condition to show an error message on Cmp
        if(noAccInSalesforce == true){
            return 'AccNotPresent';
        }
        else{
            return 'success';
        }
    }
    //Added  @future for Optimize the classes for Performance improvement  US: 2216539
    @future (callout=true)
    @TestVisible private static void getJanrainProducts(String uuidAccount, Id accountSFDCId, Id recordId , String janRainList) {
        String methodName = 'getJanrainProducts>> ';
        List<Asset> assetList = new List<Asset>();
        List<B2C_ConsumerProducts> consumerProductsList = new List<B2C_ConsumerProducts>();
        
        Map<String,Object> productModelNumberMap = new Map<String, Object>();
        Map<String,Object> resultProductMap = new Map<String, Object>();
        Set<String> productModelNumberSet = new Set<String>();
        List<Account> accountInsertList = new List<Account>();
        List<Account> accrecordList = new List<Account>();
        Account accpersonContact = new Account();
        List<Asset> accountAssetList = new List<Asset>();
        Map<String, String> assetUUIDNameMap = new Map<String, String>();
        Map<String, String> assetProductSerialMap = new Map<String, String>();
        Map<String, String> productNameCountryMap = new Map <String, String>();
        String janrainproducts;
        Case caseRecord;
        String phone;
        final long startTime;
        startTime  = System.currentTimeMillis();
        //Added By Nithin Vemula
        Map<String,Object> productParametersMap = new Map<String,Object>();
        List<Object> deserializedProductResultList = new List<Object>();
        
        try {
            System.debug(methodName + 'search360List--'+search360List);
            if(janRainList != null){
                search360List = (List<B2C_360AccountSearch>)Json.deserialize(janRainList, List<B2C_360AccountSearch>.class);
                janrainEmail = search360List[0].email360; //Added By Nithin
            }
            populateJanrainSettings();
            
            B2C_HttpCallout htp = new B2C_HttpCallout();
            
            //Modified If - else conditions to use new ITAAP endpoint for Janrain products - By Nithin Vemula
            if(!Test.IsRunningTest() && label.B2C_Run_Old_Janrain.equalsIgnoreCase('no')) {
                janrainproducts= htp.getContent(janrainProductURL+'&filter=userUUID=%27'+uuidAccount+'%27&client_id='+janrainclientId+'&client_secret='+janrainclientsecret);
                productParametersMap = (Map<String,Object>) JSON.deserializeUntyped(janrainproducts);
                deserializedProductResultList = (List<Object>)productParametersMap.get('results');
            }
            //calling ITAAP endpoint
            else if(!Test.IsRunningTest() && label.B2C_Run_Old_Janrain.equalsIgnoreCase('yes')){
                String accessToken = WC_ProofOfPurchaseCallout.getAccessToken(janrainEmail);
                Map<String,List<Object>> janList = WC_ProofOfPurchaseCallout.getRecordValue(janrainEmail,accessToken);
                deserializedProductResultList = (List<Object>)janList.get('AssetDetails'); 
            }
            else {
                janrainproducts = 
                    '{"result_count":3,"results":[' +
                    '{"productRegistrationID":"PCSQAT122500061","purchaseDate":"2014-06-06",' +
                    '"productModelNumber":"58PFL9956H/12","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b",' +
                    '"contractNumber":null,"lastSolicitDate":"2019-06-06","purchasePlace":null,' +
                    '"warrantyInMonths":null,"id":16147461,"productCatalogLocaleId":"en_GB_CONSUMER",' +
                    '"deviceId":null,"lastUpdated":"2014-08-11 09:41:09.435233 +0000","isPrimaryUser":true,' +
                    '"isGenerations":null,"deviceName":"58PFL9956H/12","productId":"58PFL9956H_12_GB_CONSUMER",' +
                    '"extendedWarranty":true,"lastModified":null,"slashWinCompetition":false,' +
                    '"productSerialNumber":null,"created":"2014-08-01 09:28:13.539084 +0000",' +
                    '"registrationDate":"2014-08-01 09:28:13 +0000","uuid":"af8934a6-0de2-4c01-9b3c-649286ff222c",' +
                    '"registrationChannel":"web"},' +
                    
                    '{"productRegistrationID":"PCSQAT122500062","purchaseDate":"2014-08-01",' +
                    '"productModelNumber":"CTX503WHT/00","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b",' +
                    '"contractNumber":null,"lastSolicitDate":null,"purchasePlace":null,"warrantyInMonths":null,' +
                    '"id":16149377,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,' +
                    '"lastUpdated":"2014-08-01 09:37:16.367949 +0000","isPrimaryUser":true,' +
                    '"isGenerations":null,"deviceName":"CTX503WHT/00","productId":"CTX503WHT_00_GB_CONSUMER",' +
                    '"extendedWarranty":false,"lastModified":null,"slashWinCompetition":false,' +
                    '"productSerialNumber":null,"created":"2014-08-01 09:37:16.367949 +0000",' +
                    '"registrationDate":"2014-08-01 09:37:16 +0000","uuid":"24de0de8-62a4-46b7-a082-a9676bd95f92",' +
                    '"registrationChannel":"web"},' +
                    
                    '{"productRegistrationID":"PCSQAT122500064","purchaseDate":"2013-12-21",' +
                    '"productModelNumber":"FC8767/02","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b",' +
                    '"contractNumber":null,"lastSolicitDate":null,"purchasePlace":null,"warrantyInMonths":null,' +
                    '"id":16152330,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,' +
                    '"lastUpdated":"2014-08-11 11:33:12.064953 +0000","isPrimaryUser":true,' +
                    '"isGenerations":null,"deviceName":"FC8767/02","productId":"FC8767_02_GB_CONSUMER",' +
                    '"extendedWarranty":false,"lastModified":null,"slashWinCompetition":false,' +
                    '"productSerialNumber":null,"created":"2014-08-11 11:33:12.064953 +0000",' +
                    '"registrationDate":"2014-08-11 11:33:11 +0000","uuid":"c0ed80f2-6bfd-4ea2-a609-f5b97fcfb0b2",' +
                    '"registrationChannel":"web"}' +
                    '],"stat":"ok"}';
                
                
                productParametersMap = (Map<String,Object>) JSON.deserializeUntyped(janrainproducts);
                deserializedProductResultList = (List<Object>)productParametersMap.get('results');
                
            }
            //Added null check By Nithin Vemula
            if (deserializedProductResultList != null && deserializedProductResultList.size()>0) {
                for (Object strt: deserializedProductResultList) {
                    B2C_ConsumerProducts consumerProducts = new B2C_ConsumerProducts();
                    if(strt instanceof Map<String, Object>){
                        resultProductMap = (Map<String, Object>)strt;
                        if (resultProductMap.values() != null) {
                            if (resultProductMap.get('deviceName') != null && label.B2C_Run_Old_Janrain.equalsIgnoreCase('no'))
                                consumerProducts.deviceName = (String)resultProductMap.get('deviceName');
                            if (resultProductMap.get('productId') != null && label.B2C_Run_Old_Janrain.equalsIgnoreCase('no'))
                                consumerProducts.productId= (String)resultProductMap.get('productId');
                            if (resultProductMap.get('uuid') != null)
                                consumerProducts.uuid= (String)resultProductMap.get('uuid');
                            if (resultProductMap.get('purchaseDate') != null)
                                consumerProducts.purchaseDate = (String)resultProductMap.get('purchaseDate');
                            if (resultProductMap.get('contractNumber') != null)
                                consumerProducts.contractNumber = (String)resultProductMap.get('contractNumber');
                            if (resultProductMap.get('warrantyInMonths') != null) {
                                Integer wim = (Integer)resultProductMap .get('warrantyInMonths');
                                consumerProducts.warrantyInMonths = String.ValueOf(wim);
                            }
                            if (resultProductMap.get('extendedWarranty') != null)
                                consumerProducts.extendedWarranty = (Boolean)resultProductMap.get('extendedWarranty');
                            if (resultProductMap.get('productSerialNumber') != null)
                                consumerProducts.productSerialNumber = (String)resultProductMap.get('productSerialNumber');
                            if (resultProductMap.get('registrationDate') != null)
                                consumerProducts.registrationDate = (String)resultProductMap.get('registrationDate');
                            if (resultProductMap.get('lastSolicitDate') != null)
                                consumerProducts.warrantyEndDate = (String)resultProductMap.get('lastSolicitDate');
                            if (resultProductMap.get('productModelNumber') != null)
                                consumerProducts.productModelNumber = (String)resultProductMap.get('productModelNumber');
                            if (resultProductMap.get('productCatalogLocaleId') != null){
                                List<String> productCountry = new List<String>();
                                String productCaltalogLocaleId = (String)resultProductMap.get('productCatalogLocaleId');
                                if (productCaltalogLocaleId.length() > 5) {
                                    consumerProducts.productCatalogLocaleId = productCaltalogLocaleId.left(5);
                                }
                                else {
                                    productCountry = productCaltalogLocaleId.split('_',-1);
                                    if (productCountry[1] != null && productCountry[1] != '')
                                        consumerProducts.productCatalogLocaleId = productCountry[1];
                                }
                            }
                            consumerProductsList.add(consumerProducts);
                            
                            productModelNumberSet.add((String)resultProductMap.get('productModelNumber'));
                            productModelNumberMap.put((String)resultProductMap.get('uuid'), resultProductMap);
                        }                        
                    }
                    //for ITAAP
                    else if(strt instanceof WC_ProofOfPurchaseCallout.AssetWrapper){
                        if(!Test.IsRunningTest()){
                            assetWrapper = (WC_ProofOfPurchaseCallout.AssetWrapper)strt;
                        }
                        if(assetWrapper != null){
                            Map<String, Object> productMap = new Map<String, Object>();
                            consumerProducts.uuid = assetWrapper.uuid;
                            productMap.put('uuid', consumerProducts.uuid);
                            consumerProducts.purchaseDate = assetWrapper.purchaseDate != null ? String.valueOf(assetWrapper.purchaseDate) : '';
                            productMap.put('purchaseDate', consumerProducts.purchaseDate);
                            consumerProducts.contractNumber = assetWrapper.contractNumber != null ? String.valueOf(assetWrapper.contractNumber) : '';
                            productMap.put('contractNumber', consumerProducts.contractNumber);
                            consumerProducts.warrantyInMonths = assetWrapper.warrantyInMonths != null ? String.valueOf(assetWrapper.warrantyInMonths) : null;
                            productMap.put('warrantyInMonths', consumerProducts.warrantyInMonths);
                            consumerProducts.extendedWarranty = assetWrapper.extendedWarranty != null ? Boolean.valueOf(assetWrapper.extendedWarranty) : false; 
                            productMap.put('extendedWarranty', consumerProducts.extendedWarranty);
                            consumerProducts.productSerialNumber = assetWrapper.productSerialNumber != null ? String.valueOf(assetWrapper.productSerialNumber) : '';
                            productMap.put('productSerialNumber', consumerProducts.productSerialNumber);
                            consumerProducts.registrationDate = assetWrapper.registrationDate != null ? String.valueOf(assetWrapper.registrationDate) : '';
                            productMap.put('registrationDate', consumerProducts.registrationDate);
                            consumerProducts.productModelNumber = assetWrapper.productModelNumber != null ? String.valueOf(assetWrapper.productModelNumber) : '';
                            productMap.put('productModelNumber', consumerProducts.productModelNumber);
                            consumerProducts.warrantyEndDate = assetWrapper.lastSolicitDate != null ? String.valueOf(assetWrapper.lastSolicitDate) : '';
                            productMap.put('lastSolicitDate', consumerProducts.warrantyEndDate);
                            consumerProducts.productCatalogLocaleId = assetWrapper.productCatalogLocaleId != null ? String.valueOf(assetWrapper.productCatalogLocaleId) : '';
                            productMap.put('productCatalogLocaleId', consumerProducts.productCatalogLocaleId);
                            if(assetWrapper.productCatalogLocaleId !=null){
                                List<String> productCountry = new List<String>();
                                String productCaltalogLocaleId = String.valueOf(assetWrapper.productCatalogLocaleId);
                                productCountry = productCaltalogLocaleId.split('_', -1);
                                if(productCountry.size() > 1 && productCountry[1] != null && productCountry[1] != ''){
                                    consumerProducts.productCatalogLocaleId = productCountry[1];
                                    productMap.put('productCatalogLocaleId', consumerProducts.productCatalogLocaleId);
                                }
                            }
                            
                            if(consumerProducts != null){
                                consumerProductsList.add(consumerProducts);
                            }
                            
                            if(assetWrapper.productModelNumber != null){
                                productModelNumberSet.add(assetWrapper.productModelNumber);
                            }
                            if(assetWrapper.uuid != null){
                                productModelNumberMap.put(assetWrapper.uuid, productMap);
                            } 
                        }
                    }
                    
                }
            }
            if (accountSFDCId == null) {
                system.debug('Test 2 @@@'+search360List);
                for (B2C_360AccountSearch accsearch: search360List) {
                    system.debug('uuidAccount@@@'+uuidAccount);
                    system.debug('uuid360@@@'+accsearch.uuid360);
                    if (uuidAccount.equalsIgnoreCase(accsearch.uuid360)) 
                    {
                        Account accountInsert = new Account();
                        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Person Account').getRecordTypeId();
                        accountInsert.recordTypeId = accountRecordTypeId;
                        if (accsearch.email360 != null && accsearch.email360 != '') {
                            accountInsert.PersonEmail = accsearch.email360;
                        }
                        if (accsearch.givenname360 != null && accsearch.givenname360 != '') {
                            accountInsert.FirstName = accsearch.givenname360;
                        }
                        if (accsearch.LastName360 != null && accsearch.LastName360 != '') {
                            accountInsert.LastName = accsearch.LastName360;
                        }
                        if (accsearch.uuid360 != null && accsearch.uuid360 != '') {
                            accountInsert.UUID__c = accsearch.uuid360;
                        }
                        if (accsearch.mobile360 != null && accsearch.mobile360 != '') { 
                            if (accsearch.mobile360.contains('-'))   
                                phone = accsearch.mobile360.replaceAll('-', '');
                            else
                                phone = accsearch.mobile360;
                        }
                        accountInsert.PersonMobilePhone= phone;
                        if (accsearch.gender360 != null && accsearch.gender360 != '') { 
                            accountInsert.Gender__c = accsearch.gender360;
                        }
                        if (accsearch.birthday360 != null && accsearch.birthday360 != '') { 
                            accountInsert.PersonBirthdate = Date.valueOf(accsearch.birthday360);
                        }
                        if (accsearch.receiveMarketingEmail360 == null || accsearch.receiveMarketingEmail360 == '') { 
                            accountInsert.Permission_Granted__c = NOT_ASKED;
                        }
                        if (accsearch.receiveMarketingEmailStatus360 == false && accsearch.receiveMarketingEmail360 != null) {
                            accountInsert.Permission_Granted__c = OPT_OUT;
                        }
                        if (accsearch.receiveMarketingEmailStatus360 == true && accsearch.receiveMarketingEmail360 != null) {
                            accountInsert.Permission_Granted__c = OPT_IN;
                        }
                        if (accsearch.city360 !='' && accsearch.city360 !=null) {
                            accountInsert.PersonOtherCity = accsearch.city360;
                        }
                        if (accsearch.primaryAddress1360 !=null && accsearch.primaryAddress1360 != '') {
                            accountInsert.PersonOtherStreet = accsearch.primaryAddress1360 ;
                        }
                        if (accsearch.zip360!=null && accsearch.zip360 != '') {
                            accountInsert.PersonOtherPostalCode = accsearch.zip360 ;
                        }
                        //US155574 : To handle the consumers in Janrain without FN and LN
                        //Date Modified: 07/03/2015
                        if ((accsearch.LastName360 == null || accsearch.LastName360 == '') && 
                            (accsearch.givenname360 == null || accsearch.givenname360 == '') && 
                            (accsearch.email360 != null && accsearch.email360 != '')) {                                     
                                accountInsert.LastName = accsearch.email360;
                            }
                        //US-2926452:Abhinaba Poddar:13-Dec-2023:Commented below code:START
                        /*if (accsearch.state360 != null && accsearch.state360 != '') {
list<SelectOption> StatePickList = new list<SelectOption>();*/
                        //US-2926452:Abhinaba Poddar:13-Dec-2023:Commented below code:END
                        
                        
                        Schema.sObjectType objType = Account.getSObjectType();                        // Get the object type of the SObject.
                        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();             // Describe the SObject using its object type.
                        map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();      // Get a map of fields for the SObject
                        if (accsearch.state360 != null && accsearch.state360 != '') {   //US-2926452:Abhinaba Poddar:13-Dec-2023:Added if-block
                            list<Schema.PicklistEntry> pickListStateCodeValues = fieldMap
                                .get('PersonOtherStateCode')
                                .getDescribe()
                                .getPickListValues();     // Get the list of picklist values for this field.                               
                            for (Schema.PicklistEntry stateValue : pickListStateCodeValues) {
                                if(stateValue.getLabel() == accsearch.state360){
                                    accountInsert.PersonOtherStateCode = stateValue.getValue();
                                    break;
                                }
                            }
                        }
                        list<Schema.PicklistEntry> pickListCountryCodeValues = fieldMap
                            .get('PersonOtherCountryCode')
                            .getDescribe()
                            .getPickListValues();     // Get the list of picklist values for this field.                            
                        for (Schema.PicklistEntry countryValue : pickListCountryCodeValues){
                            if (countryValue.getValue() == accsearch.country360)    //US-2926452:Abhinaba Poddar:13-Dec-2023:Updated if-condition to use getValue() instead of getLabel()  
                            {
                                accountInsert.PersonOtherCountryCode = accsearch.country360;
                                break;
                            }
                        }
                        //}
                        
                        accountInsertList.add(accountInsert);
                    }
                }
                
                caseRecord = [Select Id, CaseNumber,ContactId, AccountId from Case where Id=:recordId];
                
                if (accountInsertList != null && !accountInsertList.IsEmpty()) {
                    accrecordList = B2C_AccountDAO.insertPersonAccountLst(WorkOrderInformation, accountInsertList);
                    if(!accrecordList.isEmpty() && accrecordList[0].Id != null){
                        accpersonContact = [Select Id, name, PersonContactId from Account where Id =: accrecordList[0].Id];
                        caseRecord.AccountId = accrecordList[0].Id;
                        if (accpersonContact != null&& accpersonContact.PersonContactId != NULL) {
                            caseRecord.ContactId = accpersonContact.PersonContactId;
                        }
                    }
                }
            }
            else {
                system.debug('Test 3 @@@');
                List<id> accountSFDCIdList = new List<id>();
                accountSFDCIdList.add(accountSFDCId);
                accountInsertList = B2C_AccountDAO.getAccList(accountSFDCIdList);
                Boolean accToUpdate = false;
                if(search360List != null){
                    for (B2C_360AccountSearch accsearch: search360List) {
                        if (uuidAccount.equalsIgnoreCase(accsearch.uuid360) && !accountInsertList.isEmpty()) {
                            if (accsearch.receiveMarketingEmail360== null || accsearch.receiveMarketingEmail360 =='' && accountInsertList[0].Permission_Granted__c != NOT_ASKED){
                                accountInsertList[0].Permission_Granted__c = NOT_ASKED;
                                accToUpdate = true;
                            }
                            if (accsearch.receiveMarketingEmailStatus360 == false && accsearch.receiveMarketingEmail360 != null && accountInsertList[0].Permission_Granted__c != OPT_OUT){
                                accountInsertList[0].Permission_Granted__c = OPT_OUT;  
                                accToUpdate = true;
                            }
                            if (accsearch.receiveMarketingEmailStatus360 == true && accsearch.receiveMarketingEmail360 != null && accountInsertList[0].Permission_Granted__c != OPT_IN){
                                accountInsertList[0].Permission_Granted__c = OPT_IN;
                                accToUpdate = true;
                            }
                            
                        }
                    }
                    
                }
                if(! accountInsertList.isEmpty() && accToUpdate){
                    
                    update accountInsertList[0];
                }
                accountAssetList = B2C_AssestDAO.getAccountAssetList(accountSFDCIdList);
                for (Asset ast:accountAssetList) {
                    system.debug('Test 4@@@');
                    assetUUIDNameMap.put(ast.Product_UUID__c,ast.name);
                    if (ast.SerialNumber != '' && ast.SerialNumber != null) {
                        String mapKey = ast.Product2.name +ast.SerialNumber;
                        assetProductSerialMap.put(mapKey,ast.Product2.name);
                    }
                }
                
                caseRecord = [Select Id, CaseNumber,ContactId, AccountId from Case where Id = :recordId];
                if (accountInsertList != null && !accountInsertList.IsEmpty()) {
                    caseRecord.AccountId = accountInsertList[0].Id;
                    if (accpersonContact != null && accpersonContact.PersonContactId != NULL) {
                        caseRecord.ContactId = accpersonContact.PersonContactId; 
                    }
                }
            }
            if(! consumerProductsList.isEmpty()){
                system.debug('Test 5 @@@');
                productNameCountryMap = B2C_Product2DAO.getproductsJanrainModelNumberMap(productModelNumberSet);
            }
            if (caseRecord != null) {
                system.debug('Test 6 @@@');
                B2C_CaseDAO.UpdateCase(WorkOrderInformation,caseRecord);
            }
            if(!consumerProductsList.isEmpty()){
                for (B2C_ConsumerProducts Prod : consumerProductsList) {
                system.debug('Test 7 @@@');
                if (productNameCountryMap.containsKey(prod.productModelNumber+prod.productCatalogLocaleId) || productNameCountryMap.containsKey(prod.productModelNumber)) {
                    // get the Janrain Product Data 
                    Map<String, Object> productcode = (Map<String,object>)productModelNumberMap.get(Prod.uuid);
                    if (productcode != null && (!assetUUIDNameMap.containsKey((String)productcode.get('uuid')))) {
                        //Check if the Asset with Same UUID exsist on the account 
                        
                        //Check if there is already an Asset with Product +SerialNumber Combination
                        if (!assetProductSerialMap.containsKey(
                            prod.productModelNumber + (String)productcode.get('productSerialNumber')) &&
                            ((String)productcode.get('productSerialNumber') != '' || 
                             (String)productcode.get('productSerialNumber') != null)) {
                                 Asset assetObj = new Asset();
                                 assetObj.Name = prod.productModelNumber +' ['+system.now().format()+']';
                                 if (productNameCountryMap.containsKey(prod.productModelNumber+prod.productCatalogLocaleId))
                                     assetObj.product2Id = productNameCountryMap.get(prod.productModelNumber+prod.productCatalogLocaleId);
                                 else
                                     assetObj.product2Id = productNameCountryMap.get(prod.productModelNumber);
                                 
                                 if (accountInsertList[0].Id != null) {
                                     assetObj.AccountId = accountInsertList[0].Id;
                                 }
                                 if (productcode.get('purchaseDate') != null) {
                                     String purchaseDate = (String)productcode.get('purchaseDate');
                                     if (purchaseDate != '') {
                                         assetObj.purchaseDate = Date.valueOf(purchaseDate);
                                     }
                                 }
                                 if (productcode.get('contractNumber') != null && productcode.get('contractNumber') != '') {
                                     assetObj.Contract_Number__c = (String)productcode.get('contractNumber');
                                 }
                                 if (productcode.get('warrantyInMonths') != null && productcode.get('warrantyInMonths') != ''){
                                     Integer wim = Integer.valueOf((productcode.get('warrantyInMonths')));
                                     assetObj.Warranty_In_Months__c = String.valueOf(wim) ;
                                 }
                                 if (productcode.get('productSerialNumber') != null && productcode.get('productSerialNumber') != '') {
                                     assetObj.SerialNumber = (String)productcode.get('productSerialNumber');
                                     assetObj.Asset_External_Id__c = prod.productModelNumber + (String)productcode.get('productSerialNumber');
                                 }
                                 if (productcode.get('registrationDate') != null && productcode.get('registrationDate') != '') {
                                     String regDate = (String)productcode.get('registrationDate');                        
                                     if (regDate!=null && regDate != '') {
                                         assetObj.Registration_Date__c = Date.valueOf(regDate);
                                     }
                                 }
                                 if (productcode.get('lastSolicitDate') != null && productcode.get('lastSolicitDate') != '') {
                                     String warrantyend = (String)productcode.get('lastSolicitDate');
                                     if(warrantyend != '' && !String.IsBlank(warrantyend)) {
                                         assetObj.Warranty_End_Date__c = Date.valueOf(warrantyend);
                                     }
                                 }
                                 if (productcode.get('extendedWarranty') != null && productcode.get('extendedWarranty') != '') {
                                     assetObj.Extended_Warranty__c = (Boolean)productcode.get('extendedWarranty');
                                 }
                                 if (productcode.get('uuid') != null) {
                                     String productUUID = (String)productcode.get('uuid');
                                     if(!String.IsBlank(productUUID)) {
                                         assetObj.Product_UUID__c = productUUID;
                                     }
                                 }
                                 // Insert the Asset 
                                 assetList.add(assetObj);
                             }
                        
                    }
                }
            }
            }
            
            if (assetList != NULL && !assetList.IsEmpty()) {
                system.debug('Test 8 @@@');
                B2C_AssestDAO.insertAssetList(WorkOrderInformation, assetList);
            }
        }
        catch (Exception e) {
            Error_Log__c errLogRec = new Error_Log__c(
                Source__c = 'B2C_AccountSearchControllerLtngNew1',
                Message_Body__c = 'getJanrainProducts Error',
                Error_Status__c = 'New',
                Error_Description__c = e.getMessage() + ' ' + e.getStackTraceString()
            );            
            insert errLogRec;
        }
    }
    
    @TestVisible private static void populateJanrainSettings() {
        B2C_JanRainSetting__c janrainsetting = B2C_JanRainSetting__c.getValues('JanRainSetting');
        janrainURL = janrainsetting.B2C_URL__c; 
        janrainclientId  = janrainsetting.B2C_ID__c; 
        janrainclientsecret  = janrainsetting.B2C_Secret__c; 
        janrainProductURL  = janrainsetting.B2C_JanrainURLProductData__c;
        janrainTimeout = janrainsetting.B2C_JanrainTimeout__c;
    }
    
    @AuraEnabled
    public static List<FieldWrapper> retrieveAccountFields() {
        return getFieldSet('B2C_Account_Address_Information','Account');
    }
    
    public class FieldWrapper {
        @AuraEnabled public String fieldName {get;set;}
        @AuraEnabled public String fieldLabel {get;set;}
        @AuraEnabled public Boolean isRequired {get;set;}
        @AuraEnabled public String helpText {get;set;}
        @AuraEnabled public Boolean isHtmlformatted {get;set;}
        
        public FieldWrapper(String fieldLabel,String fieldName,Boolean isRequired, String helpText, Boolean isHtmlformatted ) {
            this.fieldLabel  = fieldLabel;
            this.fieldName   = fieldName;
            this.isRequired  = isRequired;
            this.helpText    = helpText;
            this.isHtmlformatted = isHtmlformatted;
        }
    }
    @TestVisible
    private static List<FieldWrapper> getFieldSet(String fieldSetName, String objectName) {
        List<FieldWrapper> lstfieldWrapper = new List<FieldWrapper>();
        if (String.isNotBlank(fieldSetName) && String.isNotBlank(objectName)) {
            // Added below three line For US 2250115 :Apex guru Scan :Start
            Schema.SObjectType soType = ((SObject)Type.forName(objectName).newInstance()).getSObjectType();
            Map<String,Schema.SObjectField> objFieldMap = soType.getDescribe().fields.getMap();
            Schema.FieldSet fieldSetObj = soType.getDescribe().FieldSets.getMap().get(fieldSetName);
            // Added below three line For US 2250115 :Apex guru Scan :END
            
            //commented below three lines as adviced in apex guru US 2250115
            /*Schema.DescribeSObjectResult describeSObjectResult = Schema.getGlobalDescribe().get(objectName).getDescribe();
Map<String,Schema.SObjectField> objFieldMap = describeSObjectResult.fields.getMap();
Schema.FieldSet fieldSetObj = describeSObjectResult.FieldSets.getMap().get(fieldSetName);*/
            if (fieldSetObj != null) {
                for(Schema.FieldSetMember fieldSet : fieldSetObj.getFields() ) {
                    if(fieldSet.getLabel() == 'Home Country Code') { 
                        lstfieldWrapper.add( new FieldWrapper(
                            String.ValueOf(fieldSet.getLabel()),
                            String.ValueOf(fieldSet.getFieldPath()), 
                            (fieldSet.getDBRequired() || fieldSet.getRequired()),
                            objFieldMap.get(String.ValueOf(fieldSet.getFieldPath())).getDescribe().getInlineHelpText(),
                            objFieldMap.get(String.ValueOf(fieldSet.getFieldPath())).getDescribe().isHtmlformatted() &&
                            objFieldMap.get(String.ValueOf(fieldSet.getFieldPath())).getDescribe().isCalculated()
                        ));
                    }
                }
            }
        }
        return lstfieldWrapper; 
    }
}