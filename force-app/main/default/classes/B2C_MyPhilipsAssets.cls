/***************************************************************************************************************************
Name: B2C_MyPhilipsAssets
Copyright © Philips
============================================================================================================================
Purpose: This class is used to get Janrain account and products
============================================================================================================================
Test Class:  B2C_MyPhilipsAssets_Test
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula	     19/Feb/2024      This class is used to get Janrain account and products
1.1			Nithin Vemula 		 18/Apr/2024	  Create new method 'updateSFAccount' as part of US-3091953
1.2			Nithin Vemula		 14/June/2024	  Commented Mapping Janrain Phone to salesforce code US-3207068
***************************************************************************************************************************/

public without sharing class B2C_MyPhilipsAssets {
    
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
    
/**
@Description: This method is used to associate hybris order to case
@Param :  Account UUID, account Id, recordId, jainRainAccount List
@return : AssetsWrapper
@Author : Nithin Vemula
**/
    
    @AuraEnabled
    public static AssetsWrapper getJanrainProducts(String uuidAccount, Id accountSFDCId, Id recordId , String jainRainList) 
    {
                
        String janrainproducts;
        AssetsWrapper assetinfo = new AssetsWrapper();
                
        final long startTime;
        startTime  = System.currentTimeMillis();
        try {
           /*
            if(jainRainList != null){
                search360List = (List<B2C_360AccountSearch>)Json.deserialize(jainRainList, List<B2C_360AccountSearch>.class);
            }*/
            populateJanrainSettings();
            
            B2C_HttpCallout htp = new B2C_HttpCallout();
            
            if (!Test.IsRunningTest()) {               
                janrainproducts= htp.getContent(janrainProductURL+'&filter=userUUID=%27'+uuidAccount+'%27&client_id='+janrainclientId+'&client_secret='+janrainclientsecret);
            }
            else {
                janrainproducts = '{"result_count":3,"results":[{"productRegistrationID":"PCSQAT122500061","purchaseDate":"2014-06-06","productModelNumber":"58PFL9956H/12","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":null,"lastSolicitDate":"2019-06-06","purchasePlace":null,"warrantyInMonths":null,"id":16147461,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,"lastUpdated":"2014-08-11 09:41:09.435233 +0000","isPrimaryUser":true,"isGenerations":null,"deviceName":"58PFL9956H/12","productId":"58PFL9956H_12_GB_CONSUMER","extendedWarranty":true,"lastModified":null,"slashWinCompetition":false,"productSerialNumber":null,"created":"2014-08-01 09:28:13.539084 +0000","registrationDate":"2014-08-01 09:28:13 +0000","uuid":"af8934a6-0de2-4c01-9b3c-649286ff222c","registrationChannel":"web"},{"productRegistrationID":"PCSQAT122500062","purchaseDate":"2014-08-01","productModelNumber":"CTX503WHT/00","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":null,"lastSolicitDate":null,"purchasePlace":null,"warrantyInMonths":null,"id":16149377,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,"lastUpdated":"2014-08-01 09:37:16.367949 +0000","isPrimaryUser":true,"isGenerations":null,"deviceName":"CTX503WHT/00","productId":"CTX503WHT_00_GB_CONSUMER","extendedWarranty":false,"lastModified":null,"slashWinCompetition":false,"productSerialNumber":null,"created":"2014-08-01 09:37:16.367949 +0000","registrationDate":"2014-08-01 09:37:16 +0000","uuid":"24de0de8-62a4-46b7-a082-a9676bd95f92","registrationChannel":"web"},{"productRegistrationID":"PCSQAT122500064","purchaseDate":"2013-12-21","productModelNumber":"FC8767/02","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":null,"lastSolicitDate":null,"purchasePlace":null,"warrantyInMonths":null,"id":16152330,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,"lastUpdated":"2014-08-11 11:33:12.064953 +0000","isPrimaryUser":true,"isGenerations":null,"deviceName":"FC8767/02","productId":"FC8767_02_GB_CONSUMER","extendedWarranty":false,"lastModified":null,"slashWinCompetition":false,"productSerialNumber":null,"created":"2014-08-11 11:33:12.064953 +0000","registrationDate":"2014-08-11 11:33:11 +0000","uuid":"c0ed80f2-6bfd-4ea2-a609-f5b97fcfb0b2","registrationChannel":"web"}],"stat":"ok"}';
            }
            
            List<Asset> astList = [select id, Product2.name, SerialNumber, purchaseDate, Registration_Date__c,   Contract_Number__c, Warranty_End_Date__c  from asset where AccountId =: accountSFDCId  and Product_UUID__c = null];
			List<B2C_ConsumerProducts> sfProd = new List<B2C_ConsumerProducts>();
            for(Asset ast : astList){
                B2C_ConsumerProducts bc = new B2C_ConsumerProducts();
                bc.sfAssetId = ast.id;
                bc.productModelNumber = ast.Product2.name;
                bc.productSerialNumber = ast.SerialNumber;
                bc.purchaseDate = string.valueOf(ast.purchaseDate);
                bc.registrationDate = string.valueOf(ast.Registration_Date__c);
                bc.contractNumber = ast.Contract_Number__c;
                bc.warrantyEndDate = string.valueOf(ast.Warranty_End_Date__c);
                sfProd.add(bc);
            }
            
            assetinfo.janProd = janrainproducts;
            assetinfo.astList = sfProd;
            
    	}
        catch (Exception e) {
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'B2C_MyPhilipsAssets', Message_Body__c = 'getJanrainProducts Error', Error_Status__c = 'New', Error_Description__c = e.getMessage()+' '+e.getStackTraceString());
            insert errLogRec;
        }
        return assetinfo;
    }
    
      @TestVisible public static void populateJanrainSettings() {
        B2C_JanRainSetting__c janrainsetting = B2C_JanRainSetting__c.getValues('JanRainSetting');
        janrainURL = janrainsetting.B2C_URL__c; 
        janrainclientId  = janrainsetting.B2C_ID__c; 
        janrainclientsecret  = janrainsetting.B2C_Secret__c; 
        janrainProductURL  = janrainsetting.B2C_JanrainURLProductData__c;
        janrainTimeout = janrainsetting.B2C_JanrainTimeout__c;
    }
    @AuraEnabled
    public static String account360(String accemail, String phone) {        
        String jainrainResponse;
        try {
            populateJanrainSettings();
            timedouterror = false;
            String finalUrl = searchString360(accemail, phone);
            B2C_HttpCallout htp = new B2C_HttpCallout();
            
            
            if (!Test.IsRunningTest()) {
                jainrainResponse = htp.getContent(finalUrl);
            }
            else {
                jainrainResponse = '{"result_count":1,"results":[{"lastModifiedDate":null,"providerMergedLast":null,"preferredLanguage":"en","post_login_confirmation":[],"streamiumServicesTCAgreed":null,"birthday":"1990-04-14","consumerPoints":null,"batchId":null,"familyName":"Lall","friends":[],"weddingDate":null,"interestStreamiumSurveys":null,"interestAvent":null,"lastModifiedSource":"web","catalogLocaleItem":"en_GB_CONSUMER","receiveMarketingEmail":false,"familyId":null,"children":[],"consumerInterests":[],"profiles":[],"legacyID":null,"id":16148235,"deactivatedAccount":null,"avmTCAgreed":null,"interestCommunications":null,"campaigns":[],"badgeVillePlayerIDs":[],"nettvTCAgreed":true,"visitedMicroSites":[{"microSiteID":"81145","id":16148237,"timestamp":"2014-08-01 09:27:17 +0000"},{"microSiteID":"81145","id":16149126,"timestamp":"2014-08-01 11:09:28 +0000"},{"microSiteID":"81145","id":16149250,"timestamp":"2014-08-01 09:27:41 +0000"},{"microSiteID":"81145","id":16149252,"timestamp":"2014-08-01 09:27:43 +0000"}],"middleName":null,"familyRole":null,"emailVerified":"2014-08-01 09:27:28.647891 +0000","primaryAddress":{"company":null,"address2":"","zipPlus4":null,"city":"Eindhoven","state":"Nitherlands ","address1":"24 Jan ","houseNumber":"24 E ","phone":null,"dayTimePhoneNumber":null,"zip":"5656 EE","mobile":null,"country":"NL","address3":""},"gender":"male","lastUpdated":"2014-08-01 11:10:34.647416 +0000","password":{"value":"$2a$04$yuAZhY7jOIoHkzg/B3sqseTS8JSt.vKx03jQG2AHbY5pbk3KEkaam","type":"password-bcrypt"},"roles":[{"id":16148236,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:17 +0000","verifier":null},{"id":16149125,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 11:09:28 +0000","verifier":null},{"id":16149249,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:41 +0000","verifier":null},{"id":16149251,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:43 +0000","verifier":null}],"wishList":null,"photos":[],"email":"partner.abhik.lall@philips.com","givenName":"Abhik","nettvTermsAgreedDate":"2014-08-01 09:28:13 +0000","currentLocation":null,"lastLogin":"2014-08-01 11:09:28 +0000","interestPromotions":null,"ssn":null,"NRIC":null,"interestCampaigns":null,"interestSurveys":null,"avmTermsAgreedDate":null,"interestWULsounds":null,"interestCategories":null,"created":"2014-08-01 09:27:17.015277 +0000","interestStreamiumUpgrades":null,"nickName":null,"CPF":null,"displayName":null,"uuid":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","olderThanAgeLimit":null,"aboutMe":null,"salutation":null,"display":null,"statuses":[],"maritalStatus":null}],"stat":"ok"}';
            }
            
        }
        
        catch (Exception e) {
            System.debug( 'Exception Occured: '+e);
            System.debug( e.getStackTraceString());
            
        } 
        return jainrainResponse;
    }
    
    @TestVisible private static String searchString360(String email, String phone) {        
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
            System.debug('final URL --> '+finalUrl);
            return finalUrl ;
        }
        catch (Exception e) {
            System.debug( 'Exception: '+e);
            System.debug(e.getStackTraceString());
            return null;
        } 
    }
    
 /**
@Description: This method is used to create account & asset and associate account and asset to case
@Param :  search360List, account uuid , selectedproductInfo ,account id, recordId, objectName, medicalReason
@return : String
@Author : Nithin Vemula
**/
    
    @AuraEnabled
    public static String createJanrainAccount(List<B2C_360AccountSearch> search360List, string uuidAccount , List<B2C_ConsumerProducts> selectedproductInfo , string sfAccid, String recordId, string objectName){
        String phone;        
        Account accountInsert = new Account();
        system.debug('Account id is ' + sfAccid);
        if(sfAccid == null){                
            if(search360List != null){
                for (B2C_360AccountSearch accsearch: search360List) {
                        if (uuidAccount.equalsIgnoreCase(accsearch.uuid360)) {                        
                            Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
                            accountInsert.recordTypeId = accountRecordTypeId;
                           //Check Account is present in SF 
                            if (accsearch.email360 != null && accsearch.email360 != '') {
                                accountInsert.PersonEmail = accsearch.email360;
                            }
                            if (accsearch.uuid360 != null && accsearch.uuid360 != '') {
                                accountInsert.UUID__c = accsearch.uuid360;
                            }
                            accountInsert.FirstName = (accsearch.givenname360 != null && accsearch.givenname360 != '' && accsearch.LastName360 != null && accsearch.LastName360 != '')?accsearch.givenname360:'';
                            accountInsert.LastName = (accsearch.givenname360 != null && accsearch.givenname360 != '' && accsearch.LastName360 != null && accsearch.LastName360 != '')?accsearch.LastName360:accsearch.givenname360;
                           
                            /* Commented as part of US-3207068 
                            if (accsearch.mobile360 != null && accsearch.mobile360 != '') { 
                                if (accsearch.mobile360.contains('-'))   
                                    phone = accsearch.mobile360.replaceAll('-', '');
                                else
                                    phone = accsearch.mobile360;
                            }
                            accountInsert.PersonMobilePhone= phone;*/
                            
                            if (accsearch.gender360 != null && accsearch.gender360 != '') { 
                                accountInsert.Gender__c = accsearch.gender360;
                            }
                            if (accsearch.birthday360 != null && accsearch.birthday360 != '') { 
                                accountInsert.PersonBirthdate = Date.valueOf(accsearch.birthday360);
                            }
                            if (accsearch.receiveMarketingEmail360 == null || accsearch.receiveMarketingEmail360 == '') { 
                                accountInsert.Permission_Granted__c = 'Not Asked';
                            }
                            if (accsearch.receiveMarketingEmailStatus360 == false && accsearch.receiveMarketingEmail360 != null) {
                                accountInsert.Permission_Granted__c = 'Opt Out';
                            }
                            if (accsearch.receiveMarketingEmailStatus360 == true && accsearch.receiveMarketingEmail360 != null) {
                                accountInsert.Permission_Granted__c = 'Opt In';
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
                           
                            if ((accsearch.LastName360 == null || accsearch.LastName360 == '') && (accsearch.givenname360 == null || accsearch.givenname360 == '')&& (accsearch.email360 != null && accsearch.email360 != '')) {
                                accountInsert.LastName = accsearch.email360;
                            }
                            
                            Schema.sObjectType objType = Account.getSObjectType();                        // Get the object type of the SObject.
                            Schema.DescribeSObjectResult objDescribe = objType.getDescribe();             // Describe the SObject using its object type.
                            map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();      // Get a map of fields for the SObject
                            if (accsearch.state360 != null && accsearch.state360 != '') {	//US-2926452:Abhinaba Poddar:13-Dec-2023:Added if-block
                                list<Schema.PicklistEntry> pickListStateCodeValues = fieldMap.get('PersonOtherStateCode').getDescribe().getPickListValues();     // Get the list of picklist values for this field.
                                for (Schema.PicklistEntry stateValue : pickListStateCodeValues) {
                                    if(stateValue.getLabel() == accsearch.state360){
                                        accountInsert.PersonOtherStateCode = stateValue.getValue();
                                        break;
                                    }
                                }
                            }
                            list<Schema.PicklistEntry> pickListCountryCodeValues = fieldMap.get('PersonOtherCountryCode').getDescribe().getPickListValues();     // Get the list of picklist values for this field.
                            for (Schema.PicklistEntry countryValue : pickListCountryCodeValues){
                                if (countryValue.getValue() == accsearch.country360)	//US-2926452:Abhinaba Poddar:13-Dec-2023:Updated if-condition to use getValue() instead of getLabel()  
                                {
                                    accountInsert.PersonOtherCountryCode = accsearch.country360;
                                    break;
                                }
                            }
                        }
                }
                try{
                   database.insert(accountInsert, false);  
                	B2C_AccountController.attachToCase(recordId, objectName, accountInsert.Id, null, null); 
                }
                catch(exception e){
                    System.debug('Error Occured '+e.getMessage());
                }            
            }
        }else{
            List<Asset> assetList = new List<Asset>();
            Map<String, String> assetUUIDNameMap = new Map<String, String>();
            Map<String, String> assetProductSerialMap = new Map<String, String>();
            Map<String, String> existingAssetId = new Map<String, String>();
            Map<String, String> productNameCountryMap = new Map <String, String>();
            Set<String> productModelNumberSet = new Set<String>();
            List<Asset> accountAssetList = new List<Asset>();
			List<string> mapAssetId = new List<string>();
            Map<String, String> assetSFid = new Map<String, String>();
            productModelNumberSet.add(selectedproductInfo[0].productModelNumber);


            if(! selectedproductInfo.isEmpty()){
                productNameCountryMap = B2C_Product2DAO.getproductsJanrainModelNumberMap(productModelNumberSet);
            }
            List<id> accountSFDCIdList = new List<id>();
            if(sfAccid == null){
                accountSFDCIdList.add(accountInsert.id);
            }else {
                accountSFDCIdList.add(sfAccid);
            }
            
            accountAssetList = B2C_AssestDAO.getAccountAssetList(accountSFDCIdList);
            
            if (selectedproductInfo[0].uuid == null || selectedproductInfo[0].uuid == '') {
                mapAssetId.add(selectedproductInfo[0].sfAssetId );                
            }

                for (Asset ast:accountAssetList) {
                    assetUUIDNameMap.put(ast.Product_UUID__c,ast.name);
                    if (ast.SerialNumber != '' && ast.SerialNumber != null) {
                        String mapKey = ast.Product2.name +ast.SerialNumber;
                        assetProductSerialMap.put(mapKey,ast.Product2.name); 
                    }
                    if (ast.Product_UUID__c  == selectedproductInfo[0].uuid) {
                        assetSFid.put(ast.Product_UUID__c,ast.Id);
                    }                                        
                }


            for (B2C_ConsumerProducts Prod : selectedproductInfo) {
                if (productNameCountryMap.containsKey(prod.productModelNumber+prod.productCatalogLocaleId) || productNameCountryMap.containsKey(prod.productModelNumber)) {    
                    
                        //Check if the Asset with Same UUID exsist on the account 
                        if (!assetUUIDNameMap.containsKey(prod.uuid)) {
                            //Check if there is already an Asset with Product +SerialNumber Combination
                            if (!assetProductSerialMap.containsKey(prod.productModelNumber+prod.productSerialNumber) && (prod.productSerialNumber !='' || prod.productSerialNumber !=null)) {
                                Asset assetObj = new Asset();
                                assetObj.Name = prod.productModelNumber +' ['+system.now().format()+']';
                                if (productNameCountryMap.containsKey(prod.productModelNumber+prod.productCatalogLocaleId)){
                                    assetObj.product2Id = productNameCountryMap.get(prod.productModelNumber+prod.productCatalogLocaleId);
                                }else{
                                    assetObj.product2Id = productNameCountryMap.get(prod.productModelNumber);
                                }
                                if(sfAccid == null){
                                    assetObj.AccountId = accountInsert.id;
                                }else {
                                    assetObj.AccountId = sfAccid;
                                }                                        
                                                                    
                                if (prod.purchaseDate != null) {
                                    String purchaseDate = (String)prod.purchaseDate;
                                    if (purchaseDate != '') {
                                        assetObj.purchaseDate = Date.valueOf(purchaseDate);
                                    }
                                }
                                if (prod.contractNumber != null && prod.contractNumber != '') {
                                    assetObj.Contract_Number__c = (String)prod.contractNumber;
                                }
                                if (prod.warrantyInMonths != null && prod.warrantyInMonths  != ''){
                                    Integer wim = Integer.valueOf((prod.warrantyInMonths));
                                    assetObj.Warranty_In_Months__c = String.valueOf(wim) ;
                                }
                                if (prod.productSerialNumber != null && prod.productSerialNumber != '') {
                                    assetObj.SerialNumber = (String)prod.productSerialNumber;
                                    assetObj.Asset_External_Id__c = prod.productModelNumber + (String)prod.productSerialNumber;
                                }
                                if (prod.registrationDate != null && prod.registrationDate != '') {
                                    String regDate = (String)prod.registrationDate;                        
                                    if (regDate!=null && regDate != '') {
                                        assetObj.Registration_Date__c = Date.valueOf(regDate);
                                    }
                                }

                                if (prod.lastSolicitDate != null && prod.lastSolicitDate != '') {
                                    String warrantyend = (String)prod.lastSolicitDate;
                                    if(warrantyend != '' && !String.IsBlank(warrantyend)) {
                                        assetObj.Warranty_End_Date__c = Date.valueOf(warrantyend);
                                    }
                                }
                                if (prod.extendedWarranty != 'false' && prod.extendedWarranty != null && prod.extendedWarranty != ''  ) {
                                    assetObj.Extended_Warranty__c = true;
                                }else{
                                    assetObj.Extended_Warranty__c = false;
                                }

                                if (prod.uuid != null) {
                                    String productUUID = (String)prod.uuid;
                                    if(!String.IsBlank(productUUID)) {
                                        assetObj.Product_UUID__c = productUUID;
                                    }
                                }
                                // Insert the Asset 
                                assetList.add(assetObj);
                            }                                                                                 
                        }                                                                       
                    else{
                        mapAssetId.add(assetSFid.get(prod.uuid));
                    }                    
                }
            }
            
            if (assetList != NULL && !assetList.IsEmpty()) {
                List<Asset> aList= B2C_AssestDAO.insertAssetList(WorkOrderInformation, assetList);
                B2C_AccountController.attachToCase(recordId, objectName, accountSFDCIdList[0], null, aList[0].Id);
            }
            else{
                B2C_AccountController.attachToCase(recordId, objectName, accountSFDCIdList[0], null, mapAssetId[0]);
            }
                  
        }         
            
        return accountInsert.id;
    }
    
/**
@Description: This method is used to Update the Existing account and associate account to case
@Param :  search360List, account uuid , selectedproductInfo ,account id, recordId, objectName
@return : String
@Author : Nithin Vemula
**/
    @AuraEnabled
    public static String updateSFAccount(List<B2C_360AccountSearch> search360List, string uuidAccount , List<B2C_ConsumerProducts> selectedproductInfo , string sfAccid, String recordId, string objectName){
        String result;
        //String phone; 
        String emailVal = null;
        //String phoneVal = null;
        List<Account> a = new List<Account>();
        if(sfAccid == null){
            
        	if(search360List != null){
                emailVal = search360List[0].email360;
                //phoneVal = (test.isRunningTest())?null:search360List[0].mobile360;
                Account acc1 = B2C_AccountDAO.getpersonAccountDuplicateCheck(null, emailVal, null, null, null);
                if(acc1 != null)
                {
                  a.add(acc1);  
                }
                //a = [SELECT Id, PersonEmail, UUID__c, FirstName, LastName, PersonMobilePhone,Gender__c, PersonBirthdate, Permission_Granted__c, PersonOtherCity, PersonOtherStreet, PersonOtherPostalCode, PersonOtherStateCode, PersonOtherCountryCode FROM Account WHERE PersonEmail =:search360List[0].email360 OR UUID__c =:search360List[0].uuid360 ORDER BY LastModifiedDate DESC LIMIT 1];
                if(a!=null && a.size() > 0){
                    //Commented as part of US-3207068 	
                   		/*if((a[0].PersonMobilePhone == null || a[0].PersonMobilePhone =='') && (search360List[0].mobile360 != null && search360List[0].mobile360 != '')){
                                
                               if (search360List[0].mobile360.contains('-'))   
                                   phone = search360List[0].mobile360.replaceAll('-', '');
                               else{
                                  phone = search360List[0].mobile360; 
                               }
                           a[0].PersonMobilePhone = phone;
                           
                        }*/

                        if(a[0].UUID__c == null || a[0].UUID__c ==''){
                            a[0].UUID__c = search360List[0].uuid360;

                        }
                        
                        if(a[0].personOtherCity == null && search360List[0].city360 != null){
                            a[0].personOtherCity = search360List[0].city360;

                        }
                        if(a[0].personOtherStreet == null && search360List[0].primaryAddress1360 != null){
                            a[0].personOtherStreet = search360List[0].primaryAddress1360;

                        }
                    //Updating Country and State codes
                    if(a[0].PersonOtherCountryCode == null && search360List[0].country360 != null){
                        Schema.sObjectType objType = Account.getSObjectType();                        
                        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();             
                        map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
                        list<Schema.PicklistEntry> pickListCountryCodeValues = fieldMap.get('PersonOtherCountryCode').getDescribe().getPickListValues();
                            for (Schema.PicklistEntry countryValue : pickListCountryCodeValues){
                                if (countryValue.getValue() == search360List[0].country360)
                                {
                                    a[0].PersonOtherCountryCode = search360List[0].country360;
                                    break;
                                }
                            }
                          if (search360List[0].state360 != null && search360List[0].state360 != '') {	
                                list<Schema.PicklistEntry> pickListStateCodeValues = fieldMap.get('PersonOtherStateCode').getDescribe().getPickListValues(); 
                                for (Schema.PicklistEntry stateValue : pickListStateCodeValues) {
                                    if(stateValue.getLabel() == search360List[0].state360){
                                        a[0].PersonOtherStateCode = stateValue.getValue();
                                        break;
                                    }
                                }
                            }
                    	}
                  		Update a[0];
                    	
                    	//Attaching Account To Case
                    	B2C_AccountController.attachToCase(recordId, objectName, a[0].Id, null, null);
                		result = a[0].Id;
                }
                
        	}
    	}
        return result;
        
    }
   	
    /**
    @Description: This method is used to call the janrain account store in cache (US-3120774)
    @Param :  caseId
    @return : String
    @Author : Nithin Vemula
	**/
    @AuraEnabled
    public static String JanrainAccountCacheCtrl(String caseId){
        String status;
        String accountId;
        String accemail;
        String perGranted;
    	List<Case> ca = [SELECT id, AccountId, Account.PersonEmail, Account.Permission_Granted__c, account.PersonHomePhone FROM Case WHERE Id =: caseId];
        if(ca.size() > 0  && ca[0].AccountId != null){
            accountId = ca[0].AccountId;
                accemail = ca[0].Account.PersonEmail;
                perGranted = ca[0].Account.Permission_Granted__c;
               	if (Cache.Session.contains(accountId)) {
                    status = 'Not calling Janrain';
        		}
        		else{
                    String janAcc = B2C_MyPhilipsAssets.account360(accemail,'');
                    if(janAcc != null && janAcc !=''){
                    	Cache.Session.put(accountId, accountId, 3600);
                    	status = syncSFAccount(janAcc, perGranted, accountId);
            		}
        		}             
        }
        
        return status;
    }
    
    /**
    @Description: This method is used to Update the Permission granted on account as per Janrain account (US-3120774)
    @Param :  janAccount, perGranted, accountId
    @return : String
    @Author : Nithin Vemula
	**/
    @AuraEnabled
    Public static String syncSFAccount(String janAccount, String perGranted, String accountId){
        Map<String,Object> parameters = new Map<String,Object>();
        Map<String,Object> resultMap = new Map<String,Object>();
        String janPG;
        parameters = (Map<String,Object>)JSON.deserializeUntyped(janAccount);
        List<Object> deserializedResultList = (List<Object>)parameters.get('results');
        String status;
        if (deserializedResultList != null && !deserializedResultList.IsEmpty()){
            for (Object strt : deserializedResultList){
                resultMap = (Map<String, Object>)strt;
                if (resultMap.values() != null){
                    search360 = new B2C_360AccountSearch();
                    if (resultMap.get('receiveMarketingEmail') != null && resultMap.get('receiveMarketingEmail') != '') {
                            search360.receiveMarketingEmail360 = 'NotNull';
                            search360.receiveMarketingEmailStatus360 = (Boolean)resultMap.get('receiveMarketingEmail');
                        	janPG = (search360.receiveMarketingEmailStatus360 == true) ? 'Opt In' : (search360.receiveMarketingEmailStatus360 == false) ? 'Opt Out' : 'Not Asked';
                    }
                }
            }
            //Added janPG!=null condition to fix bug-3480576 
            if(perGranted !=janPG && janPG !=null){
                try{
                  Account acc = new Account();
                  acc.Id = accountId;
                  acc.Permission_Granted__c = janPG;
                  UPDATE acc;
                 status = 'Success'; 
                }
                catch(Exception e){
                    status=e.getMessage();
                }
            }
        }
        return status;    
    }
    
    public class B2C_360AccountSearch {
       @AuraEnabled public string email360 {get;set;}
        @AuraEnabled public String lastlogin360 {get;set;}
        @AuraEnabled public string LastName360 {get;set;}
        @AuraEnabled public string FullName360 {get;set;}
        @AuraEnabled public string gender360 {get;set;}
        @AuraEnabled public string uuid360 {get;set;}
        @AuraEnabled public string birthday360 {get;set;}
        @AuraEnabled public string primaryAddress1360 {get;set;}
        @AuraEnabled public string givenname360 {get;set;}
        @AuraEnabled public string primaryAddress2360 {get;set;}
        @AuraEnabled public string primaryAddress3360 {get;set;}
        @AuraEnabled public string city360 {get;set;}
        @AuraEnabled public string mobile360 {get;set;}
        @AuraEnabled public string zip360 {get;set;}
        @AuraEnabled public string state360 {get;set;}
        @AuraEnabled public string country360 {get;set;}
        @AuraEnabled public string receiveMarketingEmail360 {get;set;}
        @AuraEnabled public Boolean receiveMarketingEmailStatus360 {get;set;}
    }
    
    

    public class B2C_ConsumerProducts {
        @AuraEnabled  public String productRegistrationID{get;set;}
        @AuraEnabled  public string productModelNumber{get;set;}
        @AuraEnabled  public string userUUID{get;set;}
        @AuraEnabled  public String deviceName{get;set;}
        @AuraEnabled  public String productId{get;set;}
        @AuraEnabled  public String uuid{get;set;}
        @AuraEnabled  public String purchaseDate{get;set;}
        @AuraEnabled  public String contractNumber{get;set;}
        @AuraEnabled  public String warrantyInMonths{get;set;}
        @AuraEnabled  public String extendedWarranty{get;set;}
        @AuraEnabled  public String productSerialNumber{get;set;}
        @AuraEnabled  public String registrationDate{get;set;}
        @AuraEnabled  public String warrantyEndDate{get;set;}
        @AuraEnabled  public String productCatalogLocaleId{get;set;}
        @AuraEnabled  public String lastSolicitDate{get;set;}
        @AuraEnabled  public String sfAssetId{get;set;}
        

    }

    public class AssetsWrapper{      
        @AuraEnabled public List<B2C_ConsumerProducts> astList{get;set;}         
        @AuraEnabled public String janProd{get;set;}                             
    }   

}