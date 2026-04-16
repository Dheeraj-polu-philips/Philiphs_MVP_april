/**
@Classname :       B2C_AccountSearchController
@Description :     This class is written to update the account search and associate the account name on Case.
@Author:           Mousumi Parvin
@Last Modified:    07/03/2015 
@Last Modified By : Dipali Vijapure
@Last Modified:    01/02/2017 
@Last Modified By : Subhrajyoti Chakraborty ((US228919)commented all other search fields except Email and Phone both for SFDC and Jairan search)
@Last Modified By : Sujit Nirkhe ((US252331)getting updated optin status from jan rain for creteaccount
account search)
@Last Modified By : Pooja Muley ((US254892)implementation of SOSL search for both fields email and phone during account search )
@Last Modified By : Anjali Shukla ((US268666)implementation of email and phone number format check )
@Last Modified By : Anshuman Pratap Singh ((US3361046) ST Issues Implementation)
@Last Modified By :Shanvi Kayal ((US3706784) Sonar fix Implementation)

**/
public with sharing class B2C_AccountSearchController {
    public static final String EXCEPTION_PREFIX = 'Exception : ';
    public static final String CLIENT_SECRET = '&client_secret=';
    public static final String NOT_ASKED = 'Not Asked';
    public static final String EXCEPTION_COLON = 'Exception:';
    private Id caseId;
    public boolean validateName               {get;set;}
    public string timedoutExp                 {get;set;}// Code for Error handling
    public boolean timedouterror              {get;set;}
    public Integer sizeSFDCList               {get;set;}
    public Integer sizeJanrainList            {get;set;}
    public string emailid360                  {get;set;}
    public string uuid                        {get;set;}
    public boolean renderCheck360             {get;set;} 
    public boolean errorFlag360               {get;set;} 
    public boolean errorFlag                  {get;set;}
    public boolean errorExistingAcc360        {get;set;}
    public boolean renderCheck                {get;set;}
    public transient  String accemail         {get;set;}
    public String accphone                    {get;set;}
    public String accFName                    {get;set;}
    public String accLName                    {get;set;}
    public String accnum                      {get;set;}
    public String accpostalcode               {get;set;}
    public String accstreet                   {get;set;}
    public String bcity                       {get;set;}
    private Account accountRecord;
    private Account accountResult;
    public Id accountId                       {get;set;}
    private Case caseRecord;                       
    public Boolean matchletters               {get;set;}
    public List<Account> seacrhedAccountList  {get;set;}
    
    Public Set<Account> searchAccountSet {get;set;}
    
    public List<Account> searchAccList {get;set;}
    public List<Asset> assetList;
    public List<Asset> updateassetList;
    public List<Asset> accountAssetList;
    public Boolean invalid = false;
    private String connector = '';
    private String accList;
    public transient List<Account> searchResultsList ; 
    public transient List<Account> searchResultsList360 ; 
    public ApexPages.StandardSetController setPaginationSearchResults {get;set;}
    public ApexPages.StandardSetController setPaginationSearchResults360 {get;set;}
    private Map<String, Object> parameters = new Map<String, Object>();
    private Map<String, Object> productParametersMap = new Map<String, Object>();
    public List<B2C_360AccountSearch>search360List{get;set;}
    public transient string messageString {get;set;}
    public transient string messageString360 {get;set;}
    public List<B2C_ConsumerProducts> consumerProductsList;
    private string janrainURL {get;set;}
    public String currentRecordId {get;set;}
    private string janrainclientId  {get;set;}
    private string janrainclientsecret  {get;set;}
    private string janrainProductURL  {get;set;}
    private string janrainTimeout {get;set;}
    B2C_360AccountSearch search360;  
    List<Product2> productModelNumberList=new List<Product2>();
    Map<String,Object> resultProductMap = new Map<String,Object>();
    List<Account> existingAccountList= new List<Account>();
    Set<String> productModelNumberSet;
    List<Account> accountInsertList;
    List<Account> accrecordList = new List<Account>();
    Account accpersonContact = new Account();
    B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation;
    public Map<string, string> assetUUIDNameMap = new Map<String, String>();
    public Map<string, string> assetProductSerialMap = new Map<String, String>();
    public Map<String, String> productNameCountryMap = new Map <String, String>();
    public Map<string, string> accEmailUUIDMap = new Map<String, String>();
    public B2C_AccountSearchController(ApexPages.StandardController controller){
        currentRecordId  = ApexPages.CurrentPage().getparameters().get('id');
       search360List = new List<B2C_360AccountSearch> ();
       messageString = '';
       sizeSFDCList = 0;
       sizeJanrainList= 0;
       messageString360 = '';
       errorFlag = false;
       //Error handling code
       timedouterror = false;
       errorFlag360 = false;
       validateName = false;
       errorExistingAcc360 = false;
       B2C_JanRainSetting__c janrainsetting = B2C_JanRainSetting__c.getValues('JanRainSetting');
       janrainURL = janrainsetting.B2C_URL__c; 
       janrainclientId  = janrainsetting.B2C_ID__c; 
       janrainclientsecret  = janrainsetting.B2C_Secret__c; 
       janrainProductURL  = janrainsetting.B2C_JanrainURLProductData__c;
       janrainTimeout = janrainsetting.B2C_JanrainTimeout__c;
    }

    /**
        @Description :  Method to get the search results on Querying Accounts in salesforce.
        
    **/
    public void getAccounts(){
    try{
        search360List = new List<B2C_360AccountSearch> ();
        sizeSFDCList = 0;
        String accphoneWithoutDash;
        sizeJanrainList= 0;
        messageString = '';
        messageString360 = '';
        setPaginationSearchResults=null;
        seacrhedAccountList = new List<Account>(); 
        searchAccList = new List<Account>();
        String searchQueryEmail;
        String searchQueryPhone;
        searchAccountSet= new Set<Account>();
        Set<Id> accountIdsToRestrict = new Set<Id>();
        RecordType  rType = B2C_AccountDAO.getPersonAccountRecordType (); 
        String personId = rType.id;
        /*Email SOSL */
        System.debug('accemail$$'+accemail);
        
        //US268666 - Email format check
        if(!String.isBlank(accemail)){
        String x=accemail;
        String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
        Pattern myPattern = Pattern.compile(emailRegex);
        Matcher myMatcher = myPattern.matcher(x);
        if (!myMatcher.matches()){
             invalid = true;
            renderCheck = false;
            errorFlag = true;
            messageString = messageString +'Please enter a valid Email';
        }else{
                invalid = false;
                searchQueryEmail = 'FIND \'' + String.escapeSingleQuotes(accemail) + '\' IN EMAIL FIELDS RETURNING Account (id, Other_Email__c,Name,AccountNumber, Primary_Phone__c, PersonEmail,';
				searchQueryEmail +='Phone,FirstName,LastName,PersonOtherAddress,PersonOtherCountry,PersonOtherPostalCode,BillingCountry,BillingState,BillingPostalCode,ShippingPostalCode,';
				searchQueryEmail +='PersonOtherCity,PersonOtherState,PersonOtherStreet,PersonMailingCity,PersonMailingStreet,PersonMailingCountry,PersonMailingState,PersonMailingPostalCode,';
				searchQueryEmail +='PersonHomePhone,PersonMobilePhone,PersonOtherPhone,BillingCity,BillingStreet,';
                searchQueryEmail +='ShippingStreet,ShippingCity,ShippingCountry,ShippingState,UUID__c where RecordTypeId =:personId)';        }
       }
        if(searchQueryEmail!='' && searchQueryEmail!=null){
            List<List<sObject>> searchAccList = search.query(searchQueryEmail);
            system.debug('@@@#' +searchAccList[0]);
            if(searchAccList!=null && searchAccList.size()>0)
            {
                
                List<Account> accounts = ((List<Account>)searchAccList[0]);
                system.debug('###'+accounts.size());
                system.debug('###'+accounts);
                if(accounts != null && accounts.size() > 0 ){
                    system.debug('@@@@' + searchAccountSet);
                    System.debug('accounts here'+ accounts);
                    searchAccountSet.addAll(accounts);
                }
            }
            
        }
        if(searchAccountSet.size()>0)
        {
            for(Account acc : searchAccountSet)
                accountIdsToRestrict.add(acc.Id);
        }
        /*Phone SOSL*/
        
        //US268666 - Email format check
        if(accphone!=''){
         String x=accphone;
        String phoneRegex = '^[0-9+-]+$';
        Pattern myPattern = Pattern.compile(phoneRegex);
        Matcher myMatcher = myPattern.matcher(x);
        if (!myMatcher.matches()){
            invalid = true;
            renderCheck = false;
            errorFlag = true;
            messageString = messageString +'Please enter a valid Phone Number';
        }
            else
                invalid = false;
                
            if(accphone.contains('-')){
                accphoneWithoutDash= accphone.replaceAll('-','');
            }else{
                accphoneWithoutDash = accphone;
            }
            searchQueryPhone = 'FIND \'' + String.escapeSingleQuotes(accphoneWithoutDash) + '\' IN PHONE FIELDS RETURNING Account (id, Other_Email__c,Name,AccountNumber,Primary_Phone__c,';
			searchQueryPhone +='PersonEmail,Phone,FirstName,LastName,PersonOtherAddress,PersonOtherCountry,PersonOtherPostalCode,BillingCountry,BillingState,BillingPostalCode,ShippingPostalCode,';
			searchQueryPhone +='PersonOtherCity,PersonOtherState,PersonOtherStreet,PersonMailingCity,PersonMailingStreet,PersonMailingCountry,PersonMailingState,PersonMailingPostalCode,';
			searchQueryPhone +='PersonHomePhone,PersonMobilePhone,PersonOtherPhone,BillingCity,BillingStreet,ShippingStreet,ShippingCity,ShippingCountry,ShippingState,UUID__c  where RecordTypeId =:personId)';
        } 
        if(searchQueryPhone!='' && searchQueryPhone!=null){
            List<List<sObject>> searchAccList1 = search.query(searchQueryPhone);
            if(searchAccList1!=null && searchAccList1.size()>0){
                List<Account> accountsListPhone = ((List<Account>)searchAccList1 [0]);
                if(accountsListPhone != null && accountsListPhone.size() > 0 ){
                    if(accountIdsToRestrict!= null && accountIdsToRestrict.size()>0){
                        searchAccountSet.clear();
                        for(Account acc : accountsListPhone)
                        {
                            if(accountIdsToRestrict.contains(acc.id))
                                searchAccountSet.add(acc);
                        }
                    }
                    else{
                        searchAccountSet.addAll(accountsListPhone);
                    }
                }
            } 
        }
       if(invalid == false){
        sizeSFDCList = searchAccountSet.size();
           system.debug('%%%% size of account list%%%%'+sizeSFDCList);
           system.debug('%%%% account list%%%%'+searchAccountSet);
        if(searchAccountSet!= null && !searchAccountSet.isEmpty()){
            if(searchAccountSet.size()>25){
                errorFlag = true;
                messageString = messageString +Label.B2C_MoreThan25Records;
            }
            else{
                errorFlag = false;
            }
            renderCheck=true;
        }else{
            messageString = messageString +Label.B2C_NoRecordFound;
            renderCheck = false;
            errorFlag = true;
        }
        //Setting the pagination for search results
        seacrhedAccountList = new List<Account>(searchAccountSet);
        system.debug('---> seacrhedAccountList final' + seacrhedAccountList);
        setPaginationSearchResults = new ApexPages.StandardSetController(seacrhedAccountList);
        setPaginationSearchResults.setPageSize(integer.valueOf(25));
        if(!matchletters){
        account360(accemail, accphone);
        }
       }  
    }catch(NullPointerException e){
        system.debug(EXCEPTION_PREFIX+e);
    }catch(DMLException e){
        system.debug(EXCEPTION_PREFIX+e);
    }catch(Exception e){
        system.debug(EXCEPTION_PREFIX+e);
    }
    }
    
    // Method to get the account id from Visualforce page
    
    public void selectedAccount() {           
        accountId = (Id)System.currentPagereference().getParameters().get('accountSelected');
    }
    
    // Method to get the account id 360 from Visualforce page
    
    public void selectedAccount360() {
        try{           
            uuid = (Id)System.currentPagereference().getParameters().get('accountSelected360');  
        }catch(NullPointerException e){
            system.debug(EXCEPTION_PREFIX+e);
        }catch(DMLException e){
            system.debug(EXCEPTION_PREFIX+e);
        }catch(Exception e){
            system.debug(EXCEPTION_PREFIX+e);
        }
    }
    
    /**
        @Description :  Method to get the Products from Janrain and copy the consumer records and assets in Salesforce.
        
    **/
    public void getJanrainProducts(String uuidAccount, Id accountSFDCId){
        try{
            assetList=new  List<Asset>();
            B2C_HttpCallout htp = new B2C_HttpCallout();
            String janrainproducts;
            
                        
            system.debug('$$$$ : '+janrainProductURL+'&filter=userUUID=%27'+uuidAccount+'%27&client_id='+janrainclientId+CLIENT_SECRET+janrainclientsecret);
            
            system.debug('####: ' + janrainproducts);
            if(!Test.IsRunningTest()){
                janrainproducts= htp.getContent(janrainProductURL+'&filter=userUUID=%27'+uuidAccount+'%27&client_id='+janrainclientId+CLIENT_SECRET+janrainclientsecret);
           
           system.debug('@result '+janrainproducts);
           }else{
               janrainproducts = 
                   '{"result_count":3,"results":[' +
                   '{"productRegistrationID":"PCSQAT122500061","purchaseDate":"2014-06-06","productModelNumber":"58PFL9956H/12",' +
                   '"userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":null,"lastSolicitDate":"2019-06-06",' +
                   '"purchasePlace":null,"warrantyInMonths":null,"id":16147461,"productCatalogLocaleId":"en_GB_CONSUMER",' +
                   '"deviceId":null,"lastUpdated":"2014-08-11 09:41:09.435233 +0000","isPrimaryUser":true,"isGenerations":null,' +
                   '"deviceName":"58PFL9956H/12","productId":"58PFL9956H_12_GB_CONSUMER","extendedWarranty":true,"lastModified":null,' +
                   '"slashWinCompetition":false,"productSerialNumber":null,"created":"2014-08-01 09:28:13.539084 +0000",' +
                   '"registrationDate":"2014-08-01 09:28:13 +0000","uuid":"af8934a6-0de2-4c01-9b3c-649286ff222c","registrationChannel":"web"},' +
                   
                   '{"productRegistrationID":"PCSQAT122500062","purchaseDate":"2014-08-01","productModelNumber":"CTX503WHT/00",' +
                   '"userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":null,"lastSolicitDate":null,"purchasePlace":null,' +
                   '"warrantyInMonths":null,"id":16149377,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,' +
                   '"lastUpdated":"2014-08-01 09:37:16.367949 +0000","isPrimaryUser":true,"isGenerations":null,' +
                   '"deviceName":"CTX503WHT/00","productId":"CTX503WHT_00_GB_CONSUMER","extendedWarranty":false,"lastModified":null,' +
                   '"slashWinCompetition":false,"productSerialNumber":null,"created":"2014-08-01 09:37:16.367949 +0000",' +
                   '"registrationDate":"2014-08-01 09:37:16 +0000","uuid":"24de0de8-62a4-46b7-a082-a9676bd95f92","registrationChannel":"web"},' +
                   
                   '{"productRegistrationID":"PCSQAT122500064","purchaseDate":"2013-12-21","productModelNumber":"FC8767/02",' +
                   '"userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":null,"lastSolicitDate":null,"purchasePlace":null,' +
                   '"warrantyInMonths":null,"id":16152330,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,' +
                   '"lastUpdated":"2014-08-11 11:33:12.064953 +0000","isPrimaryUser":true,"isGenerations":null,' +
                   '"deviceName":"FC8767/02","productId":"FC8767_02_GB_CONSUMER","extendedWarranty":false,"lastModified":null,' +
                   '"slashWinCompetition":false,"productSerialNumber":null,"created":"2014-08-11 11:33:12.064953 +0000",' +
                   '"registrationDate":"2014-08-11 11:33:11 +0000","uuid":"c0ed80f2-6bfd-4ea2-a609-f5b97fcfb0b2","registrationChannel":"web"}],' +
                   '"stat":"ok"}';
           }
            
            productParametersMap = (Map<String, Object>) JSON.deserializeUntyped(janrainproducts);
            List<Object>deserializedProductResultList=(List<Object>)productParametersMap .get('results');
            consumerProductsList=new List<B2C_ConsumerProducts>();

            Map<String,Object> productModelNumberMap=new Map<String,Object>();
            productModelNumberSet=new Set<String>();
            for(Object strt: deserializedProductResultList){
                resultProductMap  = (Map<String, Object>)strt;
                if(resultProductMap.values()!=null){
                    B2C_ConsumerProducts consumerProducts=new B2C_ConsumerProducts();
                    if(resultProductMap .get('deviceName')!=null){
                        consumerProducts.deviceName= (String)resultProductMap .get('deviceName');
                    }
                    if(resultProductMap .get('productId')!=null){
                        consumerProducts.productId= (String)resultProductMap .get('productId');
                    }
                    if(resultProductMap .get('uuid')!=null){
                        consumerProducts.uuid= (String)resultProductMap .get('uuid');
                    }
                    if(resultProductMap .get('purchaseDate')!=null){
                        consumerProducts.purchaseDate = (String)resultProductMap .get('purchaseDate');
                    }
                    if(resultProductMap .get('contractNumber')!=null){
                        consumerProducts.contractNumber = (String)resultProductMap .get('contractNumber');
                    }
                    if (resultProductMap .get('warrantyInMonths')!= null){
                       Integer wim = (Integer)resultProductMap .get('warrantyInMonths');
                       consumerProducts.warrantyInMonths = String.ValueOf(wim);
                    }
                    if(resultProductMap .get('extendedWarranty')!=null){
                        consumerProducts.extendedWarranty = (Boolean)resultProductMap .get('extendedWarranty');
                    }
                    if(resultProductMap .get('productSerialNumber')!=null){
                        consumerProducts.productSerialNumber = (String)resultProductMap .get('productSerialNumber');
                    }
                    if(resultProductMap .get('registrationDate')!=null){
                        consumerProducts.registrationDate = (String)resultProductMap .get('registrationDate');
                    }
                    if(resultProductMap .get('lastSolicitDate')!=null){
                        consumerProducts.warrantyEndDate = (String)resultProductMap .get('lastSolicitDate');
                    }
                    if(resultProductMap .get('productModelNumber')!=null){
                        consumerProducts.productModelNumber=(String)resultProductMap .get('productModelNumber');
                    }
                    if (resultProductMap.get('productCatalogLocaleId')!=null){
                        List<String> productCountry = new List<String>();
                        String productCaltalogLocaleId=(String)resultProductMap.get('productCatalogLocaleId');
                         system.debug('prod catalog-->'+productCaltalogLocaleId);
                         if(productCaltalogLocaleId.length()>5)
                         { 
                         
                         consumerProducts.productCatalogLocaleId=productCaltalogLocaleId.left(5);
                         system.debug('prod catalog cut 1-->'+consumerProducts.productCatalogLocaleId);
                         }
                         else
                         {
                         productCountry = productCaltalogLocaleId.split('_',-1);
                         system.debug('prod catalog cut 1-->'+productCountry );
                         if (productCountry[1]!=null && productCountry[1]!='' )
                         consumerProducts.productCatalogLocaleId=productCountry[1];
                         }
                    }
                    
                    consumerProductsList.add(consumerProducts);
                }
                    
                productModelNumberSet.add((String)resultProductMap .get('productModelNumber'));
                productModelNumberMap.put((String)resultProductMap .get('uuid'),resultProductMap);
                
            }
            string phone;
            if(accountSFDCId == NULL){
                for(B2C_360AccountSearch accsearch: search360List ){
                    if(uuidAccount.equalsIgnoreCase(accsearch.uuid360)){
                        Account accountInsert=new Account();
                        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
                        accountInsert.recordTypeId = accountRecordTypeId;
                        if(accsearch.email360 != null && accsearch.email360 != '' ){
                            accountInsert.PersonEmail = accsearch.email360;
                            system.debug('accountinsertxxxxxxxxx' + accountInsert);
                        }
                        if(accsearch.givenname360!= null && accsearch.givenname360 !=''){
                            accountInsert.FirstName= accsearch.givenname360;
                        }
                        if(accsearch.LastName360 != null && accsearch.LastName360 !=''){
                            accountInsert.LastName= accsearch.LastName360;
                        }
                        if(accsearch.uuid360 != null && accsearch.uuid360!=''){
                            accountInsert.UUID__c= accsearch.uuid360;
                        }
                        if(accsearch.mobile360!= null && accsearch.mobile360!=''){ 
                            if(accsearch.mobile360.contains('-'))   
                                phone= accsearch.mobile360.replaceAll('-','');
                            else
                                phone = accsearch.mobile360;
                        }
                        accountInsert.PersonMobilePhone= phone;
                        if(accsearch.gender360!= null && accsearch.gender360!=''){ 
                                accountInsert.Gender__c=accsearch.gender360;
                        }
                        if(accsearch.birthday360!= null && accsearch.birthday360!=''){ 
                                accountInsert.PersonBirthdate=Date.valueOf(accsearch.birthday360);
                        }
                        if(accsearch.receiveMarketingEmail360== null || accsearch.receiveMarketingEmail360 ==''){ 
                                accountInsert.Permission_Granted__c=NOT_ASKED;
                        }
                        if(accsearch.receiveMarketingEmailStatus360 == false && accsearch.receiveMarketingEmail360 != null){ 
                                accountInsert.Permission_Granted__c='Opt Out';
                        }
                        if(accsearch.receiveMarketingEmailStatus360 == true && accsearch.receiveMarketingEmail360 != null){ 
                                accountInsert.Permission_Granted__c='Opt In';
                        }
                        if(accsearch.city360 !='' && accsearch.city360 !=null){
                            accountInsert.PersonOtherCity = accsearch.city360;
                        }
                        if(accsearch.primaryAddress1360 !=null && accsearch.primaryAddress1360!=''){
                            accountInsert.PersonOtherStreet= accsearch.primaryAddress1360 ;
                        }
                        if(accsearch.zip360!=null && accsearch.zip360!=''){
                            accountInsert.PersonOtherPostalCode = accsearch.zip360 ;
                        }
                        //US155574 : To handle the consumers in Janrain without FN and LN
                        //Date Modified: 07/03/2015
                        if((accsearch.LastName360 == null || accsearch.LastName360 =='') && 
                           (accsearch.givenname360 == null || accsearch.givenname360 =='')&& 
                           (accsearch.email360 != null && accsearch.email360 != '')){
                            accountInsert.LastName= accsearch.email360;
                        }                        
                        //End US155574 : To handle the consumers in Janrain without FN and LN
                        
                        if(accsearch.state360!=null && accsearch.state360!=''){

                            Map<String ,String>statePickListMap = new Map<String,String>();

                            // Get the object type of the SObject.
                            Schema.sObjectType objType = Account.getSObjectType();
                            // Describe the SObject using its object type.
                            Schema.DescribeSObjectResult objDescribe = objType.getDescribe(); 
                            // Get a map of fields for the SObject
                            map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
                            // Get the list of picklist values for this field.
                            list<Schema.PicklistEntry> pickListValues =
                            fieldMap.get('PersonOtherStateCode').getDescribe().getPickListValues();                     
                            for (Schema.PicklistEntry stateValue : pickListValues){ 
                                statePickListMap.put(stateValue.getLabel(), stateValue.getValue());
                            }
                            if (statePickListMap.containsKey(accsearch.state360)){
                                accountInsert.PersonOtherStateCode= statePickListMap.get(accsearch.state360);
                            }
                        }
                        
                        list<SelectOption> countryStatePickList= new list<SelectOption>();

                        if(accsearch.country360!=null && accsearch.country360!=''){
                            // Get the object type of the SObject.
                            Schema.sObjectType objType = Account.getSObjectType();
                            // Describe the SObject using its object type.
                            Schema.DescribeSObjectResult objDescribe = objType.getDescribe(); 
                            // Get a map of fields for the SObject
                            map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
                            // Get the list of picklist values for this field.
                            list<Schema.PicklistEntry> pickListValues =
                            fieldMap.get('PersonOtherCountryCode').getDescribe().getPickListValues();                    
                            for (Schema.PicklistEntry countryValue : pickListValues){ 
                                countryStatePickList.add(new SelectOption(countryValue.getLabel(), countryValue.getValue())); 
                            }
                            for(SelectOption countryStatePickListValue : countryStatePickList){                        
                                if(countryStatePickListValue.getLabel()==accsearch.country360){                            
                                    accountInsert.PersonOtherCountryCode= accsearch.country360;
                                }
                            } 
                        }
                        accountInsertList.add(accountInsert);
                    }
                }
                caseRecord = B2C_CaseDAO.getCaseRecord();
                if(accountInsertList!=null && !accountInsertList.IsEmpty()) {
                    accrecordList= B2C_AccountDAO.insertPersonAccountLst(WorkOrderInformation, accountInsertList); 
                    system.debug('accrecordListxxxxxxxxx...' + accountInsertList );
                    accpersonContact = [Select Id, name, PersonContactId from Account where Id =: accrecordList[0].Id];
                    system.debug('accpersonContact....' + accpersonContact);
                    caseRecord.AccountId=accountInsertList[0].Id;
                    system.debug('caseRecord...' + caseRecord);
                    if(accpersonContact!=null){
                    system.debug('accpersonContactnotnull.....');
                        caseRecord.ContactId = accpersonContact.PersonContactId;
                    system.debug('Case Record' + caseRecord.ContactId);     
                    }
                }
            }else {
                 
                list <id> accountSFDCIdList= new list<id>();
                accountSFDCIdList.add(accountSFDCId);
                accountInsertList=B2C_AccountDAO.getAccList(accountSFDCIdList);
                for(B2C_360AccountSearch accsearch: search360List ){
                    if(uuidAccount.equalsIgnoreCase(accsearch.uuid360)){
                        if(accsearch.receiveMarketingEmail360== null || accsearch.receiveMarketingEmail360 ==''){ 
                                accountInsertList[0].Permission_Granted__c=NOT_ASKED;
                        }
                        if(accsearch.receiveMarketingEmailStatus360 == false && accsearch.receiveMarketingEmail360 != null){ 
                                accountInsertList[0].Permission_Granted__c='Opt Out';
                        }
                        if(accsearch.receiveMarketingEmailStatus360 == true && accsearch.receiveMarketingEmail360 != null){ 
                                accountInsertList[0].Permission_Granted__c='Opt In';
                        }
                    }
                }
                update accountInsertList[0];
                accountAssetList=B2C_AssestDAO.getAccountAssetList(accountSFDCIdList);
                for ( Asset ast:accountAssetList){
                    assetUUIDNameMap.put(ast.Product_UUID__c,ast.name);
                    if ( ast.SerialNumber!='' && ast.SerialNumber!=null){
                        String mapKey=ast.Product2.name +ast.SerialNumber;
                        assetProductSerialMap.put (mapKey,ast.Product2.name);
                    }
                }
                caseRecord = B2C_CaseDAO.getCaseRecord();
                if(accountInsertList!=null && !accountInsertList.IsEmpty()) {
                    caseRecord.AccountId=accountInsertList[0].Id;
                    if(accpersonContact!=null){
                        caseRecord.ContactId = accpersonContact.PersonContactId; 
                    }
                }
            }   
            productNameCountryMap = B2C_Product2DAO.getproductsJanrainModelNumberMap(productModelNumberSet);           
            if(caseRecord!=null){
                system.debug('Before Case Record');
                B2C_CaseDAO.UpdateCase(WorkOrderInformation,caseRecord);
                system.debug('After Case Record');
            }
            for ( B2C_ConsumerProducts Prod : consumerProductsList){
                if(productNameCountryMap.containsKey(prod.productModelNumber+prod.productCatalogLocaleId)|| productNameCountryMap.containsKey(prod.productModelNumber)){
                    // get the Janrain Product Data 
                    Map<String, Object> productcode=(Map<String,object>)productModelNumberMap.get(Prod.uuid);
                    if (productcode != null &&
                        !assetUUIDNameMap.containsKey((String)productcode.get('uuid')) &&
                        !assetProductSerialMap.containsKey(prod.productModelNumber + (String)productcode.get('productSerialNumber')) &&
                        ((String)productcode.get('productSerialNumber') != '' || (String)productcode.get('productSerialNumber') != null))
                       {
                                Asset assetObj=new Asset();
                                assetObj.Name= prod.productModelNumber +' ['+system.now().format()+']';
                                if (productNameCountryMap.containsKey(prod.productModelNumber+prod.productCatalogLocaleId)){
                                    assetObj.product2Id= productNameCountryMap.get(prod.productModelNumber+prod.productCatalogLocaleId);
                                }else{
                                    assetObj.product2Id= productNameCountryMap.get(prod.productModelNumber);
                                }
                                if(accountInsertList[0].Id!=null){
                                    assetObj.AccountId= accountInsertList[0].Id;
                                }
                                if(productcode.get('purchaseDate')!=null){
                                    String purchaseDate= (String)productcode.get('purchaseDate');
                                    if(purchaseDate!=''){
                                        assetObj.purchaseDate = Date.valueOf(purchaseDate);
                                    }
                                }
                                if(productcode.get('contractNumber')!=null && productcode.get('contractNumber')!=''){
                                    assetObj.Contract_Number__c = (String)productcode.get('contractNumber');
                                }
                                if(productcode.get('warrantyInMonths')!=null && productcode.get('warrantyInMonths')!=''){
                                    Integer wim  = Integer.valueOf((productcode.get('warrantyInMonths')));
                                    assetObj.Warranty_In_Months__c = String.valueOf(wim) ;
                                }
                                if(productcode.get('productSerialNumber')!=null && productcode.get('productSerialNumber')!=''){
                                    assetObj.SerialNumber = (String)productcode.get('productSerialNumber');
                                    assetObj.Asset_External_Id__c=prod.productModelNumber +(String)productcode.get('productSerialNumber');
                                }
                                if(productcode.get('registrationDate')!=null && productcode.get('registrationDate')!='' ){
                                    String regDate= (String)productcode.get('registrationDate');                        
                                    if( regDate!=null && regDate!=''){
                                        assetObj.Registration_Date__c = Date.valueOf(regDate);
                                    }
                                }
                                if(productcode.get('lastSolicitDate')!=null && productcode.get('lastSolicitDate')!=''){
                                    String warrantyend= (String)productcode.get('lastSolicitDate');
                                    if(warrantyend!='' && !String.IsBlank(warrantyend)){
                                        assetObj.Warranty_End_Date__c = Date.valueOf(warrantyend);
                                    }
                                }
                                if(productcode.get('extendedWarranty')!=null && productcode.get('extendedWarranty')!=''){
                                    assetObj.Extended_Warranty__c = (Boolean)productcode.get('extendedWarranty');
                                }
                                if(productcode.get('uuid')!=null){
                                    String productUUID= (String)productcode.get('uuid');
                                    if(!String.IsBlank(productUUID)){
                                        assetObj.Product_UUID__c = productUUID;
                                    }
                                }
                                // Insert the Asset 
                                assetList.add(assetObj);
                            
                        
                    }
                }
            } 
            if(assetList!=NULL && !assetList.IsEmpty()){ 
                B2C_AssestDAO.insertAssetList(WorkOrderInformation,assetList);
            }
            
        }catch(NullPointerException e){
            system.debug(EXCEPTION_PREFIX+e);
        } catch(DMLException e){
            system.debug(EXCEPTION_PREFIX+e);
        } catch(Exception e){
            system.debug(EXCEPTION_PREFIX+e);
        } 
    }
        
    /**
        @Description :  Method to associate account on Case.
        
    **/
    
    public PageReference associateAccount(){
        //pageReference is added for refrshing page in lightning mode.
        try{

            caseRecord = B2C_CaseDAO.getCaseRecord();
            accountRecord = B2C_AccountDAO.getAccountRecord(accountId);
            //Check if the Account asscosiated is having UUID If yes then Update Assets on it
            if (accountRecord.UUID__c!='' && accountRecord.UUID__c!=NULL)
             
            {
                getJanrainProducts(accountRecord.UUID__c,accountRecord.id);
        PageReference acctPage = new ApexPages.StandardController(caseRecord).view();
                acctPage.setRedirect(true);
                return acctPage;
                
            // Check if there is account in 360 List with Same email Id if yes the Update Asset on it 
            }else if (accEmailUUIDMap.containskey(accountRecord.personEmail)){
                getJanrainProducts(accEmailUUIDMap.get(accountRecord.personEmail),accountId);
                // Update the new UUID on the Account 
                accountRecord.UUID__c=accEmailUUIDMap.get(accountRecord.personEmail);
                update accountRecord;
                accountInsertList = new List<Account>();
                accountInsertList.add(accountRecord);
                B2C_AccountDAO.updatePersonAccountLst(WorkOrderInformation, accountInsertList);
                accountInsertList = new List<Account>();  
        PageReference acctPage = new ApexPages.StandardController(caseRecord).view();
                acctPage.setRedirect(true);
                return acctPage;        
            }
            // Update Account Information on Case 
            if(caseRecord != null || accountRecord !=null){
                caseRecord.AccountId=accountId;
                caseRecord.ContactId = accountRecord.PersonContactId;  
                caseRecord.No_Info_Account__c= false;
                B2C_CaseDAO.UpdateCase(WorkOrderInformation,caseRecord);
                
                PageReference acctPage = new ApexPages.StandardController(caseRecord).view();
                acctPage.setRedirect(true);
                return acctPage;
            }
        }catch(NullPointerException e){
            system.debug(EXCEPTION_PREFIX+e);
        } catch(DMLException e){
            system.debug(EXCEPTION_PREFIX+e);
        } catch(Exception e){
            system.debug(EXCEPTION_PREFIX+e);
        } 
        return null;
    }
   
    /**
        @Description :  Method to associate account 360 on Case.
        
    **/
     
    
    public void associateAccount360(){
        try{
            system.debug('@@@@' + uuid);
            existingAccountList = B2C_AccountDAO.getUUIDAccountList(uuid);
            system.debug('@@@@' + existingAccountList);
            caseRecord = B2C_CaseDAO.getCaseRecord();
            if(existingAccountList!=null && !existingAccountList.IsEmpty()){
                if(caseRecord != null){
                    getJanrainProducts(uuid,existingAccountList[0].Id);
                    caseRecord.AccountId=existingAccountList[0].Id;
                    caseRecord.ContactId = existingAccountList[0].PersonContactId;  
                    caseRecord.No_Info_Account__c= false;
                    B2C_CaseDAO.UpdateCase(WorkOrderInformation,caseRecord);   
                } 
            }else{
                system.debug('Inside else');
                accountInsertList = new List<Account>();
                getJanrainProducts(uuid,NULL);
            }
        }catch(NullPointerException e){
            system.debug(EXCEPTION_PREFIX+e);
        } catch(DMLException e){
            system.debug(EXCEPTION_PREFIX+e);
        } catch(Exception e){
            system.debug(EXCEPTION_PREFIX+e);
        } 
    }
    
    //Method to reset the entered values 
    
    public void reset() {
        try{
        accpostalcode = '';
        accLName = '';
        accFName = '';
        accemail = '';
        accnum ='';
        bcity = '';
        accstreet = '';
        accphone = '';
        sizeSFDCList = 0;
        sizeJanrainList = 0;
        matchletters = false;
        if(seacrhedAccountList != null && !seacrhedAccountList.isEmpty()){
            seacrhedAccountList.clear();
        }
        renderCheck = false;
        renderCheck360=false;
        errorFlag360 = false;
        errorFlag = false;
        //Code for Error handling
        timedouterror= false;
        if(search360List!= null && !search360List.isEmpty()){
            search360List.clear();
        }
    }catch(NullPointerException e){
            system.debug(EXCEPTION_PREFIX+e);
        } catch(DMLException e){
            system.debug(EXCEPTION_PREFIX+e);
        } catch(Exception e){
            system.debug(EXCEPTION_PREFIX+e);
        } 
    }
    
   /**
   * @Description: Pagination Method: getting the records from set controller      
   * @return : Paginated search results
   **/      
    public List<Account> getSearchResultsList() {
        try{
            searchResultsList = New List<Account>();
            for(Account SObj :(List<Account>)setPaginationSearchResults.getRecords())
                searchResultsList.add(SObj);    
                return  searchResultsList;   
         }catch(NullPointerException e){
            system.debug(EXCEPTION_PREFIX+e);
            return null;
        } catch(DMLException e){
            system.debug(EXCEPTION_PREFIX+e);
            return null;
        } catch(Exception e){
            system.debug(EXCEPTION_PREFIX+e);
            return null;
         
        }  
     }
     
     /**
   * @Description: Method: Method to construct Janrain URL.      
   **/
     
     public String searchString360(String email, String phone){
         try{
             String janrainURLStarting= janrainURL+'&filter=';
             String janrainURLEnding= '&client_id='+janrainclientId+CLIENT_SECRET+janrainclientsecret+'&timeout='+janrainTimeout;
             String janrainresultString= '';
             connector = '';  
            if(!String.isBlank(email)){
                janrainresultString+= connector + 'email=%27'+email+'%27';
                connector = 'AND' ;
            }
          
            if(phone!=''){
                janrainresultString+= connector + 'primaryAddress.dayTimePhoneNumber=%27'+phone+'%27';
                connector = 'AND' ;
            }
             janrainresultString =  janrainURLStarting+janrainresultString+janrainURLEnding;
             return janrainresultString ;
        }catch(NullPointerException e){
             system.debug(EXCEPTION_PREFIX+e);
             return null;
        }catch(DMLException e){
             system.debug(EXCEPTION_PREFIX+e);
             return null;
        }catch(Exception e){
             system.debug(EXCEPTION_PREFIX+e);
             return null;
        } 
    }
    
    
    /**
   * @Description: Method: getting the result for 360 view from JanRain      
   **/ 
   
    public void account360(String accemail, String phone){
    String errorMsg;
    String status;
    try{
    // Error handling code
        timedouterror = false;
        String janrainresultString = searchString360(accemail, phone);
        B2C_HttpCallout htp = new B2C_HttpCallout();
        String jainRainString;
        system.debug('####: ' + janrainresultString);
        if(!Test.IsRunningTest()){
           jainRainString = htp.getContent(janrainresultString);
           system.debug('@result '+jainRainString);
        }else{
            jainRainString = 
                '{"result_count":1,"results":[{"lastModifiedDate":null,"providerMergedLast":null,"preferredLanguage":"en","post_login_confirmation":[],' +
                '"streamiumServicesTCAgreed":null,"birthday":"1990-04-14","consumerPoints":null,"batchId":null,"familyName":"Lall","friends":[],' +
                '"weddingDate":null,"interestStreamiumSurveys":null,"interestAvent":null,"lastModifiedSource":"web","catalogLocaleItem":"en_GB_CONSUMER",' +
                '"receiveMarketingEmail":false,"familyId":null,"children":[],"consumerInterests":[],"profiles":[],"legacyID":null,"id":16148235,' +
                '"deactivatedAccount":null,"avmTCAgreed":null,"interestCommunications":null,"campaigns":[],"badgeVillePlayerIDs":[],"nettvTCAgreed":true,' +
                '"visitedMicroSites":[{"microSiteID":"81145","id":16148237,"timestamp":"2014-08-01 09:27:17 +0000"},{"microSiteID":"81145",' +
                '"id":16149126,"timestamp":"2014-08-01 11:09:28 +0000"},{"microSiteID":"81145","id":16149250,"timestamp":"2014-08-01 09:27:41 +0000"},' +
                '{"microSiteID":"81145","id":16149252,"timestamp":"2014-08-01 09:27:43 +0000"}],"middleName":null,"familyRole":null,' +
                '"emailVerified":"2014-08-01 09:27:28.647891 +0000","primaryAddress":{"company":null,"address2":"","zipPlus4":null,"city":"Eindhoven",' +
                '"state":"Nitherlands ","address1":"24 Jan ","houseNumber":"24 E ","phone":null,"dayTimePhoneNumber":null,"zip":"5656 EE",' +
                '"mobile":null,"country":"NL","address3":""},"gender":"male","lastUpdated":"2014-08-01 11:10:34.647416 +0000","password":{' +
                '"value":"$2a$04$yuAZhY7jOIoHkzg/B3sqseTS8JSt.vKx03jQG2AHbY5pbk3KEkaam","type":"password-bcrypt"},"roles":[{"id":16148236,' +
                '"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:17 +0000","verifier":null},{"id":16149125,"role":"consumer",' +
                '"expiryDate":null,"role_assigned":"2014-08-01 11:09:28 +0000","verifier":null},{"id":16149249,"role":"consumer","expiryDate":null,' +
                '"role_assigned":"2014-08-01 09:27:41 +0000","verifier":null},{"id":16149251,"role":"consumer","expiryDate":null,' +
                '"role_assigned":"2014-08-01 09:27:43 +0000","verifier":null}],"wishList":null,"photos":[],"email":"partner.abhik.lall@philips.com",' +
                '"givenName":"Abhik","nettvTermsAgreedDate":"2014-08-01 09:28:13 +0000","currentLocation":null,"lastLogin":"2014-08-01 11:09:28 +0000",' +
                '"interestPromotions":null,"ssn":null,"NRIC":null,"interestCampaigns":null,"interestSurveys":null,"avmTermsAgreedDate":null,' +
                '"interestWULsounds":null,"interestCategories":null,"created":"2014-08-01 09:27:17.015277 +0000","interestStreamiumUpgrades":null,' +
                '"nickName":null,"CPF":null,"displayName":null,"uuid":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","olderThanAgeLimit":null,"aboutMe":null,' +
                '"salutation":null,"display":null,"statuses":[],"maritalStatus":null}],"stat":"ok"}';

        }

        parameters = (Map<String, Object>) JSON.deserializeUntyped(jainRainString);
        List<Object>deserializedResultList=(List<Object>)parameters.get('results');
        Map<String,Object> resultMap = new Map<String,Object>();
        Map<String,Object> primaryAddressMap = new Map<String,Object>();

        if(deserializedResultList!=NULL && !deserializedResultList.IsEmpty()){
            for(Object strt: deserializedResultList){
                resultMap = (Map<String, Object>) strt;
                primaryAddressMap = (Map<String,Object>)resultMap.get('primaryAddress');
                if(resultMap.values()!=null){
                   search360 = new B2C_360AccountSearch(); 
                   if(resultMap .get('email')!=null){
                       search360.email360 = (String)resultMap .get('email');
                   }
                   if(resultMap .get('uuid')!=null){
                       search360.uuid360  = (String)resultMap .get('uuid');
                   }
                   if(search360.uuid360!=null && search360.uuid360!=''){
                       uuid = search360.uuid360 ;
                   }
                   if(resultMap .get('lastLogin')!=null){
                       search360.lastlogin360 = (String)resultMap .get('lastLogin');
                   }
                   if(resultMap .get('givenName')!=null){
                       search360.givenname360 = (String)resultMap .get('givenName');
                   }
                   if(resultMap .get('familyName')!=null){
                       search360.LastName360 =  (String)resultMap .get('familyName');
                   }
                   if(resultMap .get('gender')!=null){
                       search360.gender360= (String)resultMap .get('gender');
                   }
                   if(resultMap .get('birthday')!=null){
                       search360.birthday360 = (String)resultMap .get('birthday');
                    }
                    if(resultMap .get('receiveMarketingEmail')!=null && resultMap .get('receiveMarketingEmail')!=''){
                       search360.receiveMarketingEmail360 = 'NotNull';
                       search360.receiveMarketingEmailStatus360 = (Boolean)resultMap.get('receiveMarketingEmail');
                    }
                    
                }   
                if(primaryAddressMap.get('address1')!=null){
                    search360.primaryAddress1360 = (String)primaryAddressMap.get('address1');
                }
                if(primaryAddressMap.get('address2')!=null){
                    search360.primaryAddress2360 = (String)primaryAddressMap.get('address2');
                }
                if(primaryAddressMap.get('address3')!=null){
                    search360.primaryAddress3360 = (String)primaryAddressMap.get('address3');
                }
                if(primaryAddressMap.get('city')!=null){
                    search360.city360 = (String)primaryAddressMap.get('city');
                }
                if(primaryAddressMap.get('dayTimePhoneNumber')!=null){
                    search360.mobile360 = (String)primaryAddressMap.get('dayTimePhoneNumber');
                }
                if(primaryAddressMap.get('zip')!=null){
                    search360.zip360 = (String)primaryAddressMap.get('zip');
                }
                if(primaryAddressMap.get('country')!=null){
                    search360.country360 = (String)primaryAddressMap.get('country');
                }
                if(primaryAddressMap.get('state')!=null){
                    search360.state360=(String)primaryAddressMap.get('state');
                }
                search360List.add(search360); 
                if (resultMap .get('email')!=NULL && resultMap .get('email')!='' && resultMap .get('uuid') != NULL && resultMap .get('uuid') !=''){
                    accEmailUUIDMap.put((String)resultMap .get('email'),(String)resultMap .get('uuid'));
                }
            }
            sizeJanrainList = search360List.size();
        }else {
        errorMsg=(String)parameters.get('error_description');
        status =(String)parameters.get('stat');
        }
        if(search360List!= null && !search360List.IsEmpty()){
           renderCheck360 = true;
           errorFlag360 = false;
       }else{
           renderCheck360 = false;
           errorFlag360 = true;
           if (status.equals('ok')){
                messageString360 = messageString360 +'Label.B2C_NoRecordFound';
            }else{
                messageString360 = messageString360 +errorMsg;
            }
            
       }
       if(search360List.size()>25){

           errorFlag360 = true;
           messageString360 = messageString360 +Label.B2C_MoreThan25Records;
           renderCheck360 = false;
           search360List.clear();
       }

   } 
   catch(NullPointerException e){
             system.debug(EXCEPTION_PREFIX+e);
             
         }catch(DMLException e){
             system.debug(EXCEPTION_PREFIX+e);
            
         }catch(Exception e){
             system.debug(EXCEPTION_PREFIX+e);
             // Error handling code
             messageString360 = messageString360 + 'System Timed Out Exception';
             timedouterror = true;
             renderCheck360 = false;
             
         }  
   }
    
    /**
        @Description :     This wrapper class is written to get the values from JanRain in 360 view.
        
    **/
     Public class B2C_360AccountSearch{
         public string email360   {get;set;}
         public String lastlogin360 {get;set;}
         public string LastName360   {get;set;}
         public string gender360  {get;set;} 
         public string uuid360  {get;set;}
         public string birthday360 {get;set;}
         public string primaryAddress1360 {get;set;}
         public string givenname360{get;set;}
         public string primaryAddress2360 {get;set;}
         public string primaryAddress3360 {get;set;}
         public string city360 {get;set;}
         public string mobile360 {get;set;}
         public string zip360 {get;set;}
         public string state360 {get;set;}
         public string country360{get;set;}
         public B2C_ConsumerProducts[] products360 {get;set;}
         //New field added as part of US252331
         public string receiveMarketingEmail360 {get;set;}
         public Boolean receiveMarketingEmailStatus360 {get;set;}
     }

     /**
        @Description :     This wrapper class is written to get the Product values from JanRain in 360 view.
        
    **/
     public class B2C_ConsumerProducts{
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
    public Account account {
    get{
        if (account == null)
            account= new Account();
            return account;
    }
   set;
   }  
    public List<Schema.FieldSetMember> getAccountFields() {
        return SObjectType.Account.FieldSets.B2C_Account_Information.getFields();
    }
    public List<Schema.FieldSetMember> getAccountAddressFields() {
        return SObjectType.Account.FieldSets.B2C_Account_Address_Information.getFields();
    }
    
    public void getFieldSetValues(){
        for(Schema.FieldSetMember f : this.getAccountFields()){
            if(f.getFieldPath() == 'FirstName'){
                account.FirstName= accFName;
            }
            if(f.getFieldPath() == 'LastName'){
                account.LastName= accLName;
            }
            if(f.getFieldPath() == 'PersonEmail'){
                account.PersonEmail= accemail;
            }
            if(f.getFieldPath() == 'PersonEmail'){
                account.PersonEmail= accemail;
            }
            if(f.getFieldPath() == 'PersonHomePhone'){
                account.PersonHomePhone= accphone;
            }
            account.Permission_Granted__c = NOT_ASKED;
        }
        for(Schema.FieldSetMember f1 : this.getAccountAddressFields()){
            if(f1.getFieldPath() == 'PersonOtherCity'){
                account.PersonOtherCity= bcity;
            }
            if(f1.getFieldPath() == 'PersonOtherPostalCode'){
                account.PersonOtherPostalCode= accpostalcode;
            }
            if(f1.getFieldPath() == 'PersonOtherStreet'){
                account.PersonOtherStreet= accstreet;
            }
        }
    }
    
    public PageReference createNewAccount(){
        caseId = ApexPages.currentPage().getParameters().get('id');
        PageReference accountCreationPage = new PageReference('/apex/B2C_Account_Creation'); 
        accountCreationPage.setRedirect(false);
        getFieldSetValues();
        return accountCreationPage ;
    }
    
    public void saveAccount(){
        System.debug('account is'+account);
            List<B2C_Trillium_HouseNumStreet__c> houseStreetFormat = B2C_Trillium_HouseNumStreet__c.getAll().values();
            List<B2C_Trillium_StreetHouseNum__c> streetHouseFormat = B2C_Trillium_StreetHouseNum__c.getAll().values();  
            Boolean houseStreet=false;
            Boolean streetHouse=false;  
            
            
           Account accountRecord = new Account();
           Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
           accountRecord.RecordTypeId= accountRecordTypeId ;
               
               accountRecord.FirstName = account.FirstName;
               if(!String.IsBlank(account.LastName)){
                   accountRecord.LastName= account.LastName;
                   validateName = true;
               }else{
                   validateName = false;
               }
               accountRecord.Middle_Name__c = account.Middle_Name__c;
               accountRecord.PersonEmail = account.PersonEmail ;
               accountRecord.PersonHomePhone= account.PersonHomePhone;
               accountRecord.PersonOtherCity=account.PersonOtherCity;
               accountRecord.PersonOtherPostalCode = account.PersonOtherPostalCode;
               accountRecord.PersonOtherStateCode = account.PersonOtherStateCode;
               accountRecord.PersonOtherCountryCode= account.PersonOtherCountryCode;
               try{
                  accountRecord.DFGTransactionId__c = account.DFGTransactionId__c;
               }catch (Exception ex){} 
                //Make combination to show on standard field
                    for(B2C_Trillium_HouseNumStreet__c alias:houseStreetFormat)
                    {
                        if(alias.country__c == account.PersonOtherCountryCode)
                        {
                            houseStreet = true;
                            break;
                        }
                    }
                    if(houseStreet == False)
                    {
                        for(B2C_Trillium_StreetHouseNum__c alias:streetHouseFormat)
                        {
                            if(alias.country__c == account.PersonOtherCountryCode)
                            {
                                streetHouse=true;
                                break;
                            }
                        }   
                    }
                if(streetHouse  == true)    
                {
                    accountRecord.PersonOtherStreet= ((account.PersonOtherStreet==null)?'':account.PersonOtherStreet) + ' ' + ((account.Home_House_Number__c==null)?'':account.Home_House_Number__c);
                }
                if (houseStreet == true)  
                {
                    accountRecord.PersonOtherStreet= ((account.Home_House_Number__c==null)?'':account.Home_House_Number__c)+ ' ' + ((account.PersonOtherStreet==null)?'':account.PersonOtherStreet);
                }  
                 
               accountRecord.Home_Street__c= account.PersonOtherStreet;
               accountRecord.Home_House_Number__c= account.Home_House_Number__c;
               if((account.PersonOtherStreet != Null && account.PersonOtherStreet != '') && (account.Home_House_Number__c!= Null && account.Home_House_Number__c!= ''))
               {
               accountRecord.Validated_Home_Address__c= True;
               }
               accountRecord.TempHomeSplitCheck__c = true;
               accountRecord.PersonMobilePhone= account.PersonMobilePhone;
               accountRecord.Middle_Name__c = account.Middle_Name__c;
               accountRecord.PersonBirthdate = account.PersonBirthdate ;
               accountRecord.Gender__c = account.Gender__c;
               accountRecord.Language__c = account.Language__c;
               accountRecord.Permission_Granted__c = account.Permission_Granted__c;
               
               try{
             
                   
               Schema.DescribeSObjectResult drSObj = Schema.sObjectType.Account;
               Boolean thisUserMayCreate = drSObj.isCreateable();
               if(thisUserMayCreate)
               {
               insert accountRecord;
               }
               caseRecord = B2C_CaseDAO.getCaseRecord();
               accountResult = B2C_AccountDAO.getAccountRecord(accountRecord.Id);
                    System.debug('caseRecord is '+caseRecord);
            System.debug('accountResult is '+accountResult);
            System.debug('accountRecord is '+accountRecord.Id);
               if(caseRecord != null || accountResult !=null){
                    
                    caseRecord.AccountId=accountRecord.Id;
                    caseRecord.ContactId = accountResult.PersonContactId;  
                    caseRecord.No_Info_Account__c= true;
                    B2C_CaseDAO.UpdateCase(WorkOrderInformation,caseRecord);
                    validateName =True;
             //  }
              // validateName =True;
               }
               }
               catch (NullPointerException e){
                   validateName = false;
                   system.debug(EXCEPTION_COLON+e);
               }catch (DMLException e){
                   validateName = false;
                   system.debug(EXCEPTION_COLON+e);
               }catch (Exception e){
                   validateName = false;
                   system.debug(EXCEPTION_COLON+e);
               }
    }
   public PageReference backToSearch(){
        PageReference backToSearch= new PageReference('/apex/B2C_Account_Search?id='+caseId); 
        backToSearch.setRedirect(true);
        return backToSearch;
    }
}