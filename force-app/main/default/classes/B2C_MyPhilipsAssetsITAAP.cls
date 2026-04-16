/***************************************************************************************************************************
Name: B2C_MyPhilipsAssetsITAAP
Copyright © Philips
============================================================================================================================
Purpose: This class is used to get Janrain account and products from ITAAP
============================================================================================================================
Test Class:  B2C_MyPhilipsAssetsITAAPTest
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula	     23/June/2025      This class is used to attach account/asset to Salesforce as per Janrain
***************************************************************************************************************************/

public with sharing class B2C_MyPhilipsAssetsITAAP {
    private static B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation;
    @AuraEnabled
    public static String updateSFAccount(List<ConsumerWrapper> janAccList, string uuidAccount, string sfAccid, String recordId, string objectName){
        String result; 
        String emailVal = null;
        List<Account> a = new List<Account>();
        if(sfAccid == null && janAccList != null){
                emailVal = janAccList[0].emailAdd;
                Account acc1 = B2C_AccountDAO.getpersonAccountDuplicateCheck(null, emailVal, null, null, null);
                if(acc1 != null)
                {
                  a.add(acc1);  
                }
                if(a!=null && a.size() > 0){
                    
                    if(a[0].UUID__c == null || a[0].UUID__c ==''){
                            a[0].UUID__c = janAccList[0].uuid;
                    }
                    if(a[0].personOtherCity == null && janAccList[0].city != null){
                            a[0].personOtherCity = janAccList[0].city;
                    }
                    
                    if(a[0].personOtherStreet == null){
                        List<String> addressList = new List<String>();
                        if(janAccList[0].houseNo !='' && janAccList[0].houseNo !=null){
                            addressList.add(janAccList[0].houseNo);
                        }
                        if(janAccList[0].streetAdressLine1 !='' && janAccList[0].streetAdressLine1 !=null){
                            addressList.add(janAccList[0].streetAdressLine1);
                        }
                        if(janAccList[0].streetAdressLine2 !='' && janAccList[0].streetAdressLine2 !=null){
                            addressList.add(janAccList[0].streetAdressLine2);
                        }
                        if(janAccList[0].streetAdressLine3 !='' && janAccList[0].streetAdressLine3 !=null){
                            addressList.add(janAccList[0].streetAdressLine3);
                        }
                        String add = String.join(addressList,', ');
                            a[0].personOtherStreet = add;
                    }
                    
                    //Updating Country and State codes
                    if(a[0].PersonOtherCountryCode == null && janAccList[0].country != null){
                        Schema.sObjectType objType = Account.getSObjectType();                        
                        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();             
                        map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
                        list<Schema.PicklistEntry> pickListCountryCodeValues = fieldMap.get('PersonOtherCountryCode').getDescribe().getPickListValues();
                            for (Schema.PicklistEntry countryValue : pickListCountryCodeValues){
                                if (countryValue.getValue() == janAccList[0].country)
                                {
                                    a[0].PersonOtherCountryCode = janAccList[0].country;
                                    break;
                                }
                            }
                          if (janAccList[0].region != null && janAccList[0].region != '') {	
                                list<Schema.PicklistEntry> pickListStateCodeValues = fieldMap.get('PersonOtherStateCode').getDescribe().getPickListValues(); 
                                for (Schema.PicklistEntry stateValue : pickListStateCodeValues) {
                                    if(stateValue.getLabel() == janAccList[0].region){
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
        return result;
    }
    
    @AuraEnabled
    public static String createJanrainAccount(List<ConsumerWrapper> search360List, string uuidAccount, string sfAccid, String recordId, string objectName){
        String accountId;
        List<Account> accList = new List<Account>();
        //Create New Account
            if(sfAccid == null && search360List != null){
                for (ConsumerWrapper accsearch: search360List){
                    if (uuidAccount.equalsIgnoreCase(accsearch.uuid)){
                      	Account accountInsert = new Account();
                        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
                        accountInsert.recordTypeId = accountRecordTypeId; 
                        
                        if (accsearch.emailAdd != null && accsearch.emailAdd != '') {
                                accountInsert.PersonEmail = accsearch.emailAdd;
                         }
                         if (accsearch.uuid != null && accsearch.uuid != '') {
                                accountInsert.UUID__c = accsearch.uuid;
                         }
                        accountInsert.FirstName = (accsearch.givenName != null && accsearch.givenName != '' && accsearch.familyName != null && accsearch.familyName != '')?accsearch.givenName:'';
        accountInsert.LastName = (accsearch.givenName != null && accsearch.givenName != '' && accsearch.familyName != null && accsearch.familyName != '')?accsearch.familyName:accsearch.givenName;
                         
                        if (accsearch.emailOPT == false && accsearch.emailOPT != null) {
                                accountInsert.Permission_Granted__c = 'Opt Out';
                        }
                        if (accsearch.emailOPT == true && accsearch.emailOPT != null) {
                                accountInsert.Permission_Granted__c = 'Opt In';
                        }
                        if (accsearch.city !='' && accsearch.city !=null) {
                                accountInsert.PersonOtherCity = accsearch.city;
                        }
                        if (accsearch.homePh !='' && accsearch.homePh !=null) {
                                accountInsert.PersonHomePhone = accsearch.homePh;
                        }
                        if (accsearch.language !='' && accsearch.language !=null) {
                                accountInsert.Language__c = accsearch.language;
                        }
                        
                        List<String> addressList = new List<String>();
                        if(accsearch.houseNo !='' && accsearch.houseNo !=null){
                            addressList.add(accsearch.houseNo);
                        }
                        if(accsearch.streetAdressLine1 !='' && accsearch.streetAdressLine1 !=null){
                            addressList.add(accsearch.streetAdressLine1);
                        }
                        if(accsearch.streetAdressLine2 !='' && accsearch.streetAdressLine2 !=null){
                            addressList.add(accsearch.streetAdressLine2);
                        }
                        if(accsearch.streetAdressLine3 !='' && accsearch.streetAdressLine3 !=null){
                            addressList.add(accsearch.streetAdressLine3);
                        }
                        String add = String.join(addressList,', ');
                            accountInsert.personOtherStreet = add;
                        
                        if (accsearch.poBox!=null && accsearch.poBox != '') {
                                accountInsert.PersonOtherPostalCode = accsearch.poBox;
                         }
                        if ((accsearch.familyName == null || accsearch.familyName == '') && (accsearch.givenName == null || accsearch.givenName == '') && 
                                (accsearch.emailAdd != null && accsearch.emailAdd != '')) {
                                accountInsert.LastName = accsearch.emailAdd;
                        }
                        
                        Schema.sObjectType objType = Account.getSObjectType();                        
                        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();            
                        map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();
                        list<Schema.PicklistEntry> pickListCountryCodeValues = fieldMap.get('PersonOtherCountryCode').getDescribe().getPickListValues();     
                        for (Schema.PicklistEntry countryValue : pickListCountryCodeValues){
                            if (countryValue.getValue() == accsearch.country)	
                            {
                                accountInsert.PersonOtherCountryCode = accsearch.country;
                                break;
                            }
                        }
                        
                        if (accsearch.region != null && accsearch.region != '') {	
                            list<Schema.PicklistEntry> pickListStateCodeValues = fieldMap.get('PersonOtherStateCode').getDescribe().getPickListValues();    
                            for (Schema.PicklistEntry stateValue : pickListStateCodeValues) {
                                if(stateValue.getLabel() == accsearch.region){
                                    accountInsert.PersonOtherStateCode = stateValue.getValue();
                                    break;
                                }
                            }
                        }
                        
                        accList.add(accountInsert);
                    }
                }
                try{
                    if(!accList.isEmpty()){
                        database.insert(accList, false); 
                        accountId = accList[0].Id;
                		B2C_AccountController.attachToCase(recordId, objectName, accountId, null, null); 
                    }
                   
                }
                catch(exception e){
                    System.debug('Error Occured ____>'+e.getMessage());
                } 
            }
        
        return accountId;
    }
    @AuraEnabled
    
    public static List<AssetWrapper> getSFAssets(String accountSFDCId){
        List<Asset> astList = [select id, Product2.name, SerialNumber, purchaseDate, Registration_Date__c,   Contract_Number__c, Warranty_End_Date__c  from asset 
                                where AccountId =: accountSFDCId  and Product_UUID__c = null];
        List<AssetWrapper> sfProd = new List<AssetWrapper>();
        if(!astList.isEmpty()){
           for(Asset ast : astList){
                AssetWrapper bc = new AssetWrapper();
                bc.sfAssetId = ast.id;
                bc.productModelNumber = ast.Product2.name;
                bc.productSerialNumber = ast.SerialNumber;
                bc.purchaseDate = string.valueOf(ast.purchaseDate);
                bc.registrationDate = string.valueOf(ast.Registration_Date__c);
                bc.contractNumber = ast.Contract_Number__c;
                bc.lastSolicitDate = string.valueOf(ast.Warranty_End_Date__c);
                sfProd.add(bc);
            } 
        }
        return sfProd;
            
    } 
    
    @AuraEnabled
    public static String createAssetInSF(List<AssetWrapper> selectedproductInfo, String accountId, String recordId, String objectName){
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
        accountSFDCIdList.add(accountId);
        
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
        for (AssetWrapper Prod : selectedproductInfo){
            
            if (productNameCountryMap.containsKey(prod.productModelNumber+prod.productCatalogLocaleId) || 
                								productNameCountryMap.containsKey(prod.productModelNumber)) {
                                                    
                  if (!assetUUIDNameMap.containsKey(prod.uuid)) {
                            //Check if there is already an Asset with Product +SerialNumber Combination
                            if (!assetProductSerialMap.containsKey(prod.productModelNumber+prod.productSerialNumber) && 
                                					(prod.productSerialNumber !='' || prod.productSerialNumber !=null)) {
                                Asset assetObj = new Asset();
                                assetObj.Name = prod.productModelNumber +' ['+system.now().format()+']';
                                if (productNameCountryMap.containsKey(prod.productModelNumber+prod.productCatalogLocaleId)){
                                    assetObj.product2Id = productNameCountryMap.get(prod.productModelNumber+prod.productCatalogLocaleId);
                                }else{
                                    assetObj.product2Id = productNameCountryMap.get(prod.productModelNumber);
                                }
                                assetObj.AccountId = accountId;                                       
                                                                    
                                if (prod.purchaseDate != null) {
                                    String purchaseDate = (String)prod.purchaseDate;
                                    if (purchaseDate != '') {
                                        assetObj.purchaseDate = Date.valueOf(purchaseDate);
                                    }
                                }
                                if (prod.contractNumber != null && prod.contractNumber != '') {
                                    assetObj.Contract_Number__c = (String)prod.contractNumber;
                                }
                                                        
                                if (prod.warrantyInMonths != null){
                                    assetObj.Warranty_In_Months__c = String.valueOf(prod.warrantyInMonths);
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
                                assetObj.Extended_Warranty__c = prod.extendedWarranty;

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
        return accountSFDCIdList[0];
    }
    
    /**
    @Description: This method is used to call the janrain account store in cache (US-3120774)
    @Param :  caseId
    @return : String
    @Author : Nithin Vemula
	**/
    @AuraEnabled
    public static String janrainAccountCacheCtrl(String caseId){
        String status;
        String accountId;
        String accemail;
        String perGranted;
        String janPG;
        List<Case> ca = [SELECT id, AccountId, Account.PersonEmail, Account.Permission_Granted__c, account.PersonHomePhone FROM Case WHERE Id =: caseId];
        if(ca.size() > 0  && ca[0].AccountId != null){
            accountId = ca[0].AccountId;
            accemail = ca[0].Account.PersonEmail;
            perGranted = ca[0].Account.Permission_Granted__c;
            List<WC_ProofOfPurchaseCallout.ConsumerWrapper> consumerList = new List<WC_ProofOfPurchaseCallout.ConsumerWrapper>();
            if (Cache.Session.contains(accountId)) {
                status = 'Not calling Janrain';
            }
            else{
                try{
                    String accessToken = WC_ProofOfPurchaseCallout.getAccessToken(accemail);
                    Map<String,List<Object>> janList = WC_ProofOfPurchaseCallout.getRecordValue(accemail,accessToken);
                    
                    List<Object> rawList = janList.get('Consumer'); 
                    
                    for (Object obj : rawList) {
                        consumerList.add((WC_ProofOfPurchaseCallout.ConsumerWrapper)obj);
                    }
                    
                    if(!consumerList.isEmpty()){
                        Cache.Session.put(accountId, accountId, 3600);
                        janPG = (consumerList[0].emailOPT == true) ? 'Opt In' : 
                        (consumerList[0].emailOPT == false) ? 'Opt Out' : 'Not Asked';
                        
                        if(perGranted !=janPG && janPG !=null){
                            Account acc = new Account();
                            acc.Id = accountId;
                            acc.Permission_Granted__c = janPG;
                            UPDATE acc;
                            status = 'Success'; 
                        }
                    }
                    
                }
                catch(Exception e){
                    System.debug('Came to Catchie block ');
                    status=e.getMessage();
                }
            }             
        }
        
        return status;
    }
        
    Public class ConsumerWrapper {
        @AuraEnabled public String name{get;set;}
        @AuraEnabled public String language{get;set;}
        @AuraEnabled public String emailAdd{get;set;}
        @AuraEnabled public String homePh{get;set;}
        @AuraEnabled public String mobilePh{get;set;}
        @AuraEnabled public String source{get;set;}
        @AuraEnabled public Boolean emailOPT{get;set;}
        @AuraEnabled public String address{get;set;}
        //Added by nithin
        @AuraEnabled public String uuid{get;set;} 
        @AuraEnabled public String AddressId{get;set;}	
		@AuraEnabled public String streetAdressLine1{get;set;}	
		@AuraEnabled public String streetAdressLine2{get;set;}	
		@AuraEnabled public String streetAdressLine3{get;set;}	
		@AuraEnabled public String houseNo{get;set;}
		@AuraEnabled public String region{get;set;}	
		@AuraEnabled public String country{get;set;}	
		@AuraEnabled public String poBox{get;set;}	
		@AuraEnabled public String city{get;set;}
        @AuraEnabled public String givenName{get;set;}
        @AuraEnabled public String familyName{get;set;}
        @AuraEnabled public String middleName{get;set;}
		@AuraEnabled public String POBoxPostalCode{get;set;}	
		@AuraEnabled public String type{get;set;}	
    }
    Public class AssetWrapper { 
       @AuraEnabled public String contractNumber{get;set;}
       @AuraEnabled public String lastSolicitDate{get;set;}
       @AuraEnabled public String productModelNumber{get;set;}	
	   @AuraEnabled public String productSerialNumber{get;set;}
       @AuraEnabled public String purchaseDate{get;set;}
       @AuraEnabled public String registrationDate{get;set;}	
       @AuraEnabled public String url{get;set;} 
       @AuraEnabled public String uuid{get;set;} 
       @AuraEnabled  public String sfAssetId{get;set;}
	   @AuraEnabled public String productCatalogLocaleId{get;set;}
       @AuraEnabled public boolean extendedWarranty{get;set;}
       @AuraEnabled public Integer warrantyInMonths{get;set;}
    }
    
}