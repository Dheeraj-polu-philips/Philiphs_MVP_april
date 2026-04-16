/*===================================================================================
* Class :           WC_EACEMClaimProcessing
* Test Class :      WC_EACEMClaimProcessingTest
* Author :          Thanusha Malave
* Version :         1.0
* Description :     
* Created Date :    
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/

public without sharing class WC_EACEMClaimProcessing {
    private static String productId;
    private static String accountId;
    private static String claimerAddress;
    private static String claimerAccId;
    private static String claimerCountry;
    private static String vendorSap;
    private static String exchangeProductId;
    private static String dealerSoldToId;
    private static String dealerShipToId;
    private static String internalClaimerId;
    private static String claimerCustomer;
    private static String claimerShipTo;

    private static String dealerSoldToAdd;
    private static String dealerSoldToCity;
    private static String dealerSoldToCountry;
    private static String dealerSoldToPin;
    private static String dealerSoldToName;

    private static String sellingDealerSoldToAdd;
    private static String sellingDealerSoldToCity;
    private static String sellingDealerSoldToCountry;
    private static String sellingDealerSoldToPin;
    private static String sellingDealerSoldToName;
    private static String sellingDealerSoldToSAP;

    private static String sellingDealerShipToAdd;
    private static String sellingDealerShipToCity;
    private static String sellingDealerShipToCountry;
    private static String sellingDealerShipToPin;
    private static String sellingDealerShipToName;

    private static Date productionDate;
    private static String srKey;

    private static String apg1;
    private static String apg2;

    private static String errorMsg;
    
    private static Map<String, WC_Claim__c> claimIdMap = new Map<String, WC_Claim__c>();
    
    @AuraEnabled(cacheable=true)
    public static List<User> getClaimerInfo(){
        List<User> userInfo = [SELECT Id, profile.name, CurrencyIsoCode, Contact.AccountId,Contact.Account.WC_Claimer_Id__c,Contact.Account.WC_Claimer_Category__c,
                               Contact.Account.WC_Ship_To_SAP_Id__c,Contact.Account.WC_Customer_SAP_Id__c
                               from User WHERE Id =: UserInfo.getUserId()];
        return userInfo;
    }
    
    /**
    * @description: Create claims in bulk and update each claim status to 'Submitted'
    * @return Boolean
    */

    @AuraEnabled
    public static Boolean createClaim(String jsonDataList, Blob fileContent, String filename){
        try {
            WC_PrintDebugLogs.printMessage('## jsonDataList==>'+jsonDataList);
            List<WC_Claim__c> claimsList = new List<WC_Claim__c>();
            List<WrapperClass> resultList = (List<WrapperClass>) JSON.deserialize(jsonDataList, List<WrapperClass>.class);
                              
            Set<String> productNames = new Set<String>();
            Set<String> sapIds = new Set<String>();
            Set<String> removeSapIds = new Set<String>();
            Set<String> repairStocks = new Set<String>();

            for(WrapperClass result : resultList){
                System.debug('result : ' + result);
                if(result.prodModelNumber != null && result.prodModelNumber != ''){
                    productNames.add(result.prodModelNumber);
                    productNames.add(result.exchangeByModel);
                }
                if(result.dealerShipToId != null && result.dealerShipToId != ''){
                    sapIds.add(result.dealerShipToId);
                }
                if(result.dealerSoldToId != null && result.dealerSoldToId != ''){
                    sapIds.add(result.dealerSoldToId);
                }
                if(result.shipToIdentification != null && result.shipToIdentification != ''){
                    sapIds.add(result.shipToIdentification);
                }
                if(result.repairStock != null && result.repairStock != ''){
                    repairStocks.add(result.repairStock);
                }
                if(result.costCategory != null){
                    for (Integer i = 0; i < result.costCategory.size(); i++) {  
                        if(result.costCategory[i].chargingType != null && result.costCategory[i].chargingType != ''){
                            repairStocks.add(result.costCategory[i].chargingType);
                        }                            
                    }
                }
            }
            Map<String, WC_SAP_Product_Reference__c> masterProductMap = new Map<String, WC_SAP_Product_Reference__c>();
            Map<String, Account> accountSAPMap = new Map<String, Account>();
            Map<String, String> metadataMap = new Map<String, String>();

            if (!productNames.isEmpty()) {
                List<WC_SAP_Product_Reference__c> masterProducts = [Select Id,WC_Model_Number__r.Name,Name,WC_EAN_UPC__c,WC_Model_Number__c,WC_Material_Number__c
                                                            FROM WC_SAP_Product_Reference__c 
                                                            WHERE Name IN :productNames
                                                            OR WC_Model_Number__r.Name IN :productNames
                                                            OR WC_EAN_UPC__c IN :productNames];
                for (WC_SAP_Product_Reference__c product : masterProducts) {
                    if (product.WC_Material_Number__c != null && product.WC_Material_Number__c.length() >= 12) {
                        masterProductMap.put(product.Name, product);
                        masterProductMap.put(product.WC_EAN_UPC__c , product);
                        masterProductMap.put(product.WC_Model_Number__r.Name, product);
                    }
                }
            }
            if (!repairStocks.isEmpty()) {
                List<WC_Claim_Configuration_Setting__mdt> metadataLists = [SELECT Id,Field_API__c,Label FROM WC_Claim_Configuration_Setting__mdt WHERE Label IN :repairStocks];
                for (WC_Claim_Configuration_Setting__mdt record : metadataLists) {
                    metadataMap.put(record.Label, record.Field_API__c);
                }
            }
            if (!sapIds.isEmpty()) {
                List<Account> accountLists1 = [SELECT Id,WC_Status__c, WC_Ship_To_Partner__c,WC_Customer__c ,Name, WC_Ship_To_Partner__r.Name, WC_Ship_To_Partner__r.WC_Partner_Function__c,
                                WC_SAP_Identification__c,WC_Ship_To_Partner__r.RecordType.Name,WC_Claimer_Id__c,WC_Customer__r.WC_Home_Address__Street__s,
                                WC_Customer__r.WC_Home_Address__City__s,WC_Customer__r.WC_Home_Address__CountryCode__s,WC_Customer__r.WC_Home_Address__PostalCode__s,
                                WC_Customer__r.WC_SAP_Identification__c, WC_Customer__r.WC_Home_Address__c,WC_Home_Address__c,WC_Country__c,
                                WC_Ship_To_Partner__r.WC_Home_Address__Street__s,WC_Ship_To_Partner__r.WC_Home_Address__City__s,
                                WC_Ship_To_Partner__r.WC_Home_Address__CountryCode__s,WC_Ship_To_Partner__r.WC_Home_Address__PostalCode__s,
                                WC_Ship_To_Partner__r.WC_SAP_Identification__c, WC_Ship_To_Partner__r.WC_Home_Address__c, WC_Customer__r.Name,RecordType.Name
                                FROM Account WHERE RecordType.Name = 'Claimer' AND WC_Status__c = 'Active' AND WC_Ship_To_Partner__r.WC_Partner_Function__c = 'WE' 
                                AND WC_Ship_To_Partner__r.WC_SAP_Identification__c IN :sapIds];
                for (Account acc : accountLists1) {
                    accountSAPMap.put(acc.WC_Ship_To_Partner__r.WC_SAP_Identification__c, acc);
                    removeSapIds.add(acc.WC_Ship_To_Partner__r.WC_SAP_Identification__c);
                }
                if (!removeSapIds.isEmpty()) {
                    sapIds.removeAll(removeSapIds);
                    removeSapIds.clear();
                }
            }
            if (!sapIds.isEmpty()) {
                List<Account> accountLists2 = [SELECT Id,WC_Status__c, WC_Ship_To_Partner__c,WC_Customer__c ,Name, WC_Ship_To_Partner__r.Name, WC_Ship_To_Partner__r.WC_Partner_Function__c,
                                WC_SAP_Identification__c,WC_Ship_To_Partner__r.RecordType.Name,WC_Claimer_Id__c,WC_Customer__r.WC_Home_Address__Street__s,
                                WC_Customer__r.WC_Home_Address__City__s,WC_Customer__r.WC_Home_Address__CountryCode__s,WC_Customer__r.WC_Home_Address__PostalCode__s,
                                WC_Customer__r.WC_SAP_Identification__c, WC_Customer__r.WC_Home_Address__c,WC_Home_Address__c,WC_Country__c,
                                WC_Ship_To_Partner__r.WC_Home_Address__Street__s,WC_Ship_To_Partner__r.WC_Home_Address__City__s, WC_Ship_To_Partner__r.WC_Default_Partner__c, 
                                WC_Ship_To_Partner__r.WC_Home_Address__CountryCode__s,WC_Ship_To_Partner__r.WC_Home_Address__PostalCode__s,
                                WC_Ship_To_Partner__r.WC_SAP_Identification__c, WC_Ship_To_Partner__r.WC_Home_Address__c, WC_Customer__r.Name,RecordType.Name
                                FROM Account WHERE RecordType.Name = 'Claimer' AND WC_Status__c = 'Active' AND 
                                WC_Customer__r.WC_SAP_Identification__c  IN :sapIds AND WC_Ship_To_Partner__r.WC_Default_Partner__c = true];                                                
                for (Account acc : accountLists2) {
                    accountSAPMap.put(acc.WC_Customer__r.WC_SAP_Identification__c, acc);
                    removeSapIds.add(acc.WC_Customer__r.WC_SAP_Identification__c);                    
                }
                if (!removeSapIds.isEmpty()) {
                    sapIds.removeAll(removeSapIds);
                    removeSapIds.clear();
                }
            }
            if (!sapIds.isEmpty()) {
                List<Account> accountLists3 = [SELECT Id,WC_Status__c, WC_Ship_To_Partner__c,WC_Customer__c ,Name, WC_Ship_To_Partner__r.Name, WC_Ship_To_Partner__r.WC_Partner_Function__c,
                                WC_SAP_Identification__c,WC_Ship_To_Partner__r.RecordType.Name,WC_Claimer_Id__c,WC_Customer__r.WC_Home_Address__Street__s,
                                WC_Customer__r.WC_Home_Address__City__s,WC_Customer__r.WC_Home_Address__CountryCode__s,WC_Customer__r.WC_Home_Address__PostalCode__s,
                                WC_Customer__r.WC_SAP_Identification__c, WC_Customer__r.WC_Home_Address__c,WC_Home_Address__c,WC_Country__c,
                                WC_Ship_To_Partner__r.WC_Home_Address__Street__s,WC_Ship_To_Partner__r.WC_Home_Address__City__s, WC_Ship_To_Partner__r.WC_Default_Partner__c, 
                                WC_Ship_To_Partner__r.WC_Home_Address__CountryCode__s,WC_Ship_To_Partner__r.WC_Home_Address__PostalCode__s,
                                WC_Ship_To_Partner__r.WC_SAP_Identification__c, WC_Ship_To_Partner__r.WC_Home_Address__c, WC_Customer__r.Name,RecordType.Name
                                FROM Account WHERE RecordType.Name = 'Claimer' AND WC_Status__c = 'Active' AND 
                                WC_Customer__r.WC_SAP_Identification__c  IN :sapIds];
                for (Account acc : accountLists3) {
                    if(acc.WC_Ship_To_Partner__r.WC_SAP_Identification__c == acc.WC_Customer__r.WC_SAP_Identification__c) {
                        accountSAPMap.put(acc.WC_Customer__r.WC_SAP_Identification__c, acc);
                        removeSapIds.add(acc.WC_Customer__r.WC_SAP_Identification__c);
                    }
                }
                if (!removeSapIds.isEmpty()) {
                    sapIds.removeAll(removeSapIds);
                    removeSapIds.clear();
                }
            }
            if (!sapIds.isEmpty()) {
                List<Account> accountLists4 = [SELECT Id,WC_Status__c, WC_Ship_To_Partner__c,WC_Customer__c ,Name, WC_Ship_To_Partner__r.Name, WC_Ship_To_Partner__r.WC_Partner_Function__c,
                                WC_SAP_Identification__c,WC_Ship_To_Partner__r.RecordType.Name,WC_Claimer_Id__c,WC_Customer__r.WC_Home_Address__Street__s,
                                WC_Customer__r.WC_Home_Address__City__s,WC_Customer__r.WC_Home_Address__CountryCode__s,WC_Customer__r.WC_Home_Address__PostalCode__s,
                                WC_Customer__r.WC_SAP_Identification__c, WC_Customer__r.WC_Home_Address__c,WC_Home_Address__c,WC_Country__c,
                                WC_Ship_To_Partner__r.WC_Home_Address__Street__s,WC_Ship_To_Partner__r.WC_Home_Address__City__s, WC_Ship_To_Partner__r.WC_Default_Partner__c, 
                                WC_Ship_To_Partner__r.WC_Home_Address__CountryCode__s,WC_Ship_To_Partner__r.WC_Home_Address__PostalCode__s,
                                WC_Ship_To_Partner__r.WC_SAP_Identification__c, WC_Ship_To_Partner__r.WC_Home_Address__c, WC_Customer__r.Name,RecordType.Name
                                FROM Account WHERE RecordType.Name = 'Claimer' AND WC_Status__c = 'Active' AND 
                                WC_Customer__r.WC_SAP_Identification__c  IN :sapIds AND WC_Ship_To_Partner__r.WC_Partner_Function__c = 'WE' ORDER BY WC_Ship_To_Partner__r.CreatedDate DESC];    
                for (Account acc : accountLists4) {
                    if (!accountSAPMap.containsKey(acc.WC_Customer__r.WC_SAP_Identification__c)) {
                        accountSAPMap.put(acc.WC_Customer__r.WC_SAP_Identification__c, acc);
                    }
                }            
            } 	
                                       
            for(WrapperClass result : resultList){
                
                String source = result.origin + ': '+result.fileName;
                
                productId = result.prodModelNumber != '' && masterProductMap.get(result.prodModelNumber) != null?masterProductMap.get(result.prodModelNumber).WC_Model_Number__c : null;
                if((accountId == null || accountId =='') && result.claimerId !='' && result.claimerId != null){
                    getAccountId(result.claimerId);
                }
                
                
                exchangeProductId = (result.exchangeByModel != '' && result.exchangeByModel != null && masterProductMap.get(result.exchangeByModel) != null 
                && masterProductMap.get(result.exchangeByModel).Id != null )? masterProductMap.get(result.exchangeByModel).WC_Model_Number__c : productId;
                
                String sapId = result.dealerShipToId != '' ? result.dealerShipToId : result.dealerSoldToId;
                
                Id internalClaimerId = sapId!= null && sapId !='' &&accountSAPMap.get(sapId)!= null && accountSAPMap.get(sapId).Id != null ?
                                        accountSAPMap.get(sapId).Id : accountId;
                if(result.purchaseDate == null){
                    getProductionDate(result.prodNumber.trim());
                }                        
                
                
                if(result.shipToIdentification != '' && result.shipToIdentification != null
                 && accountSAPMap.get(result.shipToIdentification) != null && accountSAPMap.get(result.shipToIdentification).WC_Customer__c != null){
                    sellingDealerSoldToAdd = accountSAPMap.get(result.shipToIdentification).WC_Customer__r.WC_Home_Address__Street__s;
                    sellingDealerSoldToCity = accountSAPMap.get(result.shipToIdentification).WC_Customer__r.WC_Home_Address__City__s;
                    sellingDealerSoldToCountry = accountSAPMap.get(result.shipToIdentification).WC_Customer__r.WC_Home_Address__CountryCode__s;
                    sellingDealerSoldToPin = accountSAPMap.get(result.shipToIdentification).WC_Customer__r.WC_Home_Address__PostalCode__s;
                    sellingDealerSoldToName = accountSAPMap.get(result.shipToIdentification).WC_Customer__r.Name;
                    sellingDealerSoldToSAP = accountSAPMap.get(result.shipToIdentification).WC_Customer__r.WC_SAP_Identification__c;
                }
                else{
                    sellingDealerSoldToAdd = null;
                    sellingDealerSoldToCity = null;
                    sellingDealerSoldToCountry = null;
                    sellingDealerSoldToPin = null;
                    sellingDealerSoldToName = null;
                    sellingDealerSoldToSAP = null;
                }
                
                if( result.shipToIdentification != '' && result.shipToIdentification != null 
                && accountSAPMap.get(result.shipToIdentification) != null && accountSAPMap.get(result.shipToIdentification).WC_Ship_To_Partner__c != null){
                    sellingDealerShipToAdd = accountSAPMap.get(result.shipToIdentification).WC_Ship_To_Partner__r.WC_Home_Address__Street__s;
                    sellingDealerShipToCity = accountSAPMap.get(result.shipToIdentification).WC_Ship_To_Partner__r.WC_Home_Address__City__s;
                    sellingDealerShipToCountry = accountSAPMap.get(result.shipToIdentification).WC_Ship_To_Partner__r.WC_Home_Address__CountryCode__s;
                    sellingDealerShipToPin = accountSAPMap.get(result.shipToIdentification).WC_Ship_To_Partner__r.WC_Home_Address__PostalCode__s;
                    sellingDealerShipToName = accountSAPMap.get(result.shipToIdentification).WC_Ship_To_Partner__r.Name;
                }
                else{
                    sellingDealerShipToAdd = null;
                    sellingDealerShipToCity = null;
                    sellingDealerShipToCountry = null;
                    sellingDealerShipToPin = null;
                    sellingDealerShipToName = null;
                }
                
                apg1 = null;
                apg2 = null;

                try{
            
                    WC_Claim__c newClaim = new WC_Claim__c(
                        WC_Claim_Origin__c = result.origin,
                        WC_File_Name__c = result.fileName,
                        WC_Batch_Identification__c = result.batchId,
                        WC_Claimer_Id__c = result.claimerId, // derive Account__c
                        Account__c = result.claimerId != '' ? accountId : null,
                        CurrencyIsoCode = result.currencyIsoCode != ''? result.currencyIsoCode : null,
                        WC_Claim_Id__c = result.claimId != ''? result.claimId : null,
                        WC_Claimant_Address__c = claimerAddress != null? claimerAddress : null,
                        WC_ClaimType__c = result.claimType,
                        WC_Date_Received_From_Consumer__c = result.consumerRecvDate ,
                        WC_Repair_Completed_date__c = result.repairCompleteDate != null ? result.repairCompleteDate : System.today(),
                        WC_Repair_Location__c = result.location != ''? result.location : null,
                        WC_Date_Received_by_repairer__c = result.repairerRecvDate , // YYYY-MM-DD
                        WC_Stock_Repair__c =  result.repairStock != null && result.repairStock != ''? (result.origin == 'EACEM'  ? metadataMap.get(result.repairStock): result.repairStock)  : null,
                        WC_Consumer_Name__c = result.name != ''? result.name : null,
                        WC_Consumer_Address__c = result.address != ''? result.address : null,
                        WC_Consumer_Address2__c = result.address2 != ''? result.address2 : null,
                        WC_Consumer_Phone_Number__c = result.phoneNumber != ''? result.phoneNumber : null,
                        WC_Consumer_Zip_Code__c = result.zipcode != ''? result.zipcode : null,
                        WC_Consumer_City__c = result.city != ''? result.city : null,
                        WC_Consumer_Country__c = result.country != ''? result.country : null,
                        WC_Production_number__c = result.prodNumber != ''? result.prodNumber : null,
                        WC_Production_Date__c = productionDate,
                        WC_SR_Eval_Key__c = srKey != ''? srKey : null,
                        WC_Product_Model_Number__c = result.prodModelNumber != ''? result.prodModelNumber : null,
                        WC_Product_Model__c =productId, // derived Id
                        WC_Purchase_Date__c = result.purchaseDate,
                        WC_Extended_Warranty_Identification__c = result.extWarrantyId  != ''? result.extWarrantyId : null,
                        WC_Selling_Dealer_Ship_To_Name__c = result.shipToName != '' && result.shipToName != null? result.shipToName : sellingDealerShipToName,
                        WC_Selling_Dealer_Ship_To_Address__c = result.shipToAddress != '' && result.shipToAddress != null? result.shipToAddress : sellingDealerShipToAdd,
                        WC_Selling_Dealer_Ship_To_Zip_Code__c = result.shipToZipCode != '' && result.shipToZipCode != null? result.shipToZipCode : sellingDealerShipToPin,
                        WC_Selling_Dealer_Ship_To_City__c = result.shipToCity  != '' && result.shipToCity != null? result.shipToCity : sellingDealerShipToCity,
                        WC_Selling_Dealer_Ship_To_Identification__c =  result.shipToIdentification != '' && result.shipToIdentification != null? result.shipToIdentification : null,
                        WC_Selling_Dealer_Ship_To_Country__c = result.shipToCountry  != '' && result.shipToCountry != null? result.shipToCountry  : sellingDealerShipToCountry,
                        WC_Vendor_SAP_Identification__c = vendorSap,
                        WC_Selling_Dealer_Sold_To_Name__c = sellingDealerSoldToName,
                        WC_Selling_Dealer_Sold_To_Address__c = sellingDealerSoldToAdd,
                        WC_Selling_Dealer_Sold_To_Zip_Code__c = sellingDealerSoldToPin,
                        WC_Selling_Dealer_Sold_To_City__c = sellingDealerSoldToCity,
                        WC_Selling_Dealer_Sold_To_Identification__c = sellingDealerSoldToSAP,
                        WC_Selling_Dealer_Sold_To_Country__c = sellingDealerSoldToCountry,

                        WC_Consumer_District__c = result.consumerDistrict  != ''? result.consumerDistrict  : null,
                        WC_Consumer_Region__c = result.consumerRegion != ''? result.consumerRegion: null,
                        WC_Exchange_by_model__c = result.exchangeByModel  != ''? result.exchangeByModel  : null,
                        WC_Exchange_by_Product__c = exchangeProductId, // derived from Name
                        WC_Exchange_Product_to_consumer__c = result.exchangeProToCon == 'CON',
                        WC_Repair_Description__c =  result.repairDesc != ''? result.repairDesc : null,
                        WC_Consumer_EmailAddr__c =  result.email != ''? result.email : null,
                        WC_Description__c = result.description  != ''? result.description  : null,
                        WC_Voucher_Identification__c = result.voucherId != ''? result.voucherId : null,
                        WC_Exchange_production_number__c =  result.exchangeProdNumber!= ''? result.exchangeProdNumber : null,
                        WC_Proven_Purchase_Date__c = result.provenPurchaseDate == 'Y' ,
                        WC_Your_Reference__c = result.reference != ''? result.reference  : result.claimId,
                        WC_Symptom__c =  result.symptom != ''? result.symptom : null,
                        WC_Condition__c =  result.condition != ''? result.condition : null,
                        WC_Section__c =  result.section != ''? result.section : null,
                        WC_Defect__c =  result.defect != ''? result.defect : null,
                        WC_Repair__c =  result.repair != ''? result.repair : null,
                        WC_Sold_To_SAP_Identification__c = result.dealerSoldToId,
                        WC_Ship_To_SAP_Identification__c = result.dealerShipToId,
                        WC_Dealer_Ship_To_Identification__c = sapId != null && accountSAPMap.get(sapId) != null ? 
                        accountSAPMap.get(sapId).WC_Ship_To_Partner__c: result.claimType =='E' && result.origin =='EACEM' ?  
                        claimerShipTo : null,
                        
                        WC_Dealer_Sold_To_Identification__c = sapId != null && accountSAPMap.get(sapId) != null ? 
                        accountSAPMap.get(sapId).WC_Customer__c: result.claimType =='E' && result.origin =='EACEM' ?  
                        claimerCustomer : null,

                        WC_Internal_Claimer_Acc__c = internalClaimerId,

                        WC_Dealer_Sold_to_Address__c = sapId != null && accountSAPMap.get(sapId) != null && accountSAPMap.get(sapId).WC_Customer__c != null ? 
                        accountSAPMap.get(sapId).WC_Customer__r.WC_Home_Address__Street__s :  
                        result.claimType =='E' && result.origin =='EACEM' ?  
                        dealerSoldToAdd : null,
                        
                        WC_Dealer_Sold_to_City__c = sapId != null && accountSAPMap.get(sapId) != null && accountSAPMap.get(sapId).WC_Customer__c != null ? 
                        accountSAPMap.get(sapId).WC_Customer__r.WC_Home_Address__City__s :  
                        result.claimType =='E' && result.origin =='EACEM' ?  
                        dealerSoldToCity : null,
                        
                        WC_Dealer_Sold_to_Country__c = sapId != null && accountSAPMap.get(sapId) != null && accountSAPMap.get(sapId).WC_Customer__c != null ? 
                        accountSAPMap.get(sapId).WC_Customer__r.WC_Home_Address__CountryCode__s :  
                        result.claimType =='E' && result.origin =='EACEM' ?  
                        dealerSoldToCountry : null,
                        
                        WC_Dealer_Sold_To_Name__c =  sapId != null && accountSAPMap.get(sapId) != null && accountSAPMap.get(sapId).WC_Customer__c != null ? 
                        accountSAPMap.get(sapId).WC_Customer__r.Name :  
                        result.claimType =='E' && result.origin =='EACEM' ?  
                        dealerSoldToName : null,
                        
                        WC_Dealer_Sold_To_Zip_Code__c = sapId != null && accountSAPMap.get(sapId) != null && accountSAPMap.get(sapId).WC_Customer__c != null ? 
                        accountSAPMap.get(sapId).WC_Customer__r.WC_Home_Address__PostalCode__s :  
                        result.claimType =='E' && result.origin =='EACEM' ?  
                        dealerSoldToPin : null,
                        
                        WC_Associated_Product_Group_id__c = apg1,
                        WC_Associated_Product_Group_Vendor__c = apg2,
                        WC_Miscellaneous__c =  result.miscellaneous != ''? result.miscellaneous : null
                    );

                   
                    claimsList.add(newClaim);
                }catch (Exception e) {
                    WC_ErrorLoggerClass.createErrorLogFileImport(source,result.claimId,null,e.getMessage(),'Claim added to List');
                }

            }
           
            
            List<Id> claimIds = new List<Id>();
            
            try{
                Database.SaveResult[] results = Database.insert(claimsList,false);
                
                for (Integer i = 0; i < results.size(); i++) {
                    WC_Claim__c claim = claimsList[i];
                    String source = claim.WC_Claim_Origin__c + ': '+claim.WC_File_Name__c;
                    if (results[i].isSuccess()) {
                        claimIds.add(results[i].getId());
                    }else {
                        WC_ErrorLoggerClass.createErrorLogFileImport(source,claim.WC_Claim_Id__c,null,results[i].getErrors()[0].getMessage(),'Insert Claim');
                            
                    }
                }
            }catch (DMLException e) {
                WC_PrintDebugLogs.printMessage('The following exception has occurred: ' + e.getMessage());
            }
            
            
            List<WC_Claim__c> claimsFromDatabase = [SELECT Id, WC_Claim_Id__c,Account__c,WC_Claim_Origin__c,WC_Status__c,WC_ClaimType__c,
                                                    WC_Dealer_Ship_To_Identification__c,WC_Exchange_by_Product__c,wc_With_Return__c,
                                                    WC_12_CN_Number__c,WC_Return_Domain__c,WC_Credit_Domain__c,WC_Product_Net_Price__c,
                                                    WC_FCP_Plus_Price__c,WC_Availability_Date__c,WC_Availability_Quantity__c,
                                                    WC_MSP_Response__c, WC_CalloutError__c
                                                    FROM WC_Claim__c WHERE Id IN :claimIds];

            for(WC_Claim__c claim : claimsFromDatabase){
                claimIdMap.put(claim.WC_Claim_Id__c,claim);
            }

            List<WC_Claim_Repair_Data__c> claimRepairDatas = new List<WC_Claim_Repair_Data__c>();
            List<WC_Claim_Additional_Cost_Category__c> claimAdds = new List<WC_Claim_Additional_Cost_Category__c>();

            // Store claimId and Claim Id in new Map and iterate on result to create claim repair data and additional cost category records
            for(WrapperClass result : resultList){
                if(result.repairData != null){
                    for (Integer i = 0; i < result.repairData.size(); i++) {
                        Id claimId = claimIdMap.get(result.repairData[i].identifier) != null ? claimIdMap.get(result.repairData[i].identifier).Id : null; 
                        WC_Claim_Repair_Data__c newClaimRepairData = new WC_Claim_Repair_Data__c(
                            WC_Position_Identification__c = result.repairData[i].positionId  != ''? result.repairData[i].positionId : null,
                            WC_Condition__c = result.repairData[i].condition != ''? result.repairData[i].condition : null,
                            WC_Symptom__c = result.repairData[i].symptom != ''? result.repairData[i].symptom : null,
                            WC_IRIS_Flag__c = result.repairData[i].iRISFlag == '1',
                            WC_Defect__c = result.repairData[i].defect != ''? result.repairData[i].defect : null,
                            WC_Repair__c = result.repairData[i].repair != ''? result.repairData[i].repair : null,
                            WC_Section__c = result.repairData[i].section != ''? result.repairData[i].section : null,
                            WC_PCB__c = result.repairData[i].pcb != ''? result.repairData[i].pcb : null,
                            WC_Spare_Part_Number__c = result.repairData[i].sparePartNo != ''? result.repairData[i].sparePartNo : null,
                            WC_Part_Price__c = result.repairData[i].partPrice != null && result.repairData[i].partPrice != '' ? Decimal.valueOf(result.repairData[i].partPrice) : 0,
                            WC_Quantity__c = result.repairData[i].quantity != null && result.repairData[i].quantity != '' ? Decimal.valueOf(result.repairData[i].quantity) : 0,
                            WC_Claims__c = claimId 
                        );
                        
                        claimRepairDatas.add(newClaimRepairData);
                    }
                }
                  // Create related WC_Claim_Additional_Cost_Category__c records
                if(result.costCategory != null){
                    for (Integer i = 0; i < result.costCategory.size(); i++) {  
                        Id claimId = claimIdMap.get(result.costCategory[i].identifier)!= null ? claimIdMap.get(result.costCategory[i].identifier).Id : null;  
                        String claimOrigin = claimIdMap.get(result.costCategory[i].identifier) != null ? claimIdMap.get(result.costCategory[i].identifier).WC_Claim_Origin__c : null; 
                        WC_Claim_Additional_Cost_Category__c newClaimAdd = new WC_Claim_Additional_Cost_Category__c(
                            WC_Charging_Type__c = claimOrigin == 'EACEM' ? 
                            (metadataMap.get(result.costCategory[i].chargingType) != null ? metadataMap.get(result.costCategory[i].chargingType): result.costCategory[i].chargingType) : 
                             result.costCategory[i].chargingType,
                            WC_Quantity__c = result.costCategory[i].quantity != '' && result.costCategory[i].quantity != null ? Decimal.valueOf(result.costCategory[i].quantity) : 0,
                            WC_Unit_Price__c = result.costCategory[i].unitPrice != '' && result.costCategory[i].unitPrice != null ? Decimal.valueOf(result.costCategory[i].unitPrice) : 0,
                            WC_Claims__c = claimId
                        );
                        if(newClaimAdd.WC_Quantity__c>0){
                            claimAdds.add(newClaimAdd);
                        }
                    }
                }
            }

            // Insert all the records
            Database.SaveResult[] resultsRepair = Database.insert(claimRepairDatas,false);
            Database.SaveResult[] resultsAdd = Database.insert(claimAdds,false);

            // Check results for success/failure
            for (Integer i = 0; i < resultsRepair.size(); i++) {
                String claimId = claimRepairDatas[i].WC_Claims__r.WC_Claim_Id__c;
                Id ids = claimRepairDatas[i].WC_Claims__c;
                String source = claimRepairDatas[i].WC_Claims__r.WC_Claim_Origin__c + ': '+claimRepairDatas[i].WC_Claims__r.WC_File_Name__c;
                if (resultsRepair[i].isSuccess()) {
                    WC_PrintDebugLogs.printMessage('Successfully created ID: ' + resultsRepair[i].getId());
                } else {
                    WC_PrintDebugLogs.printMessage('The error reported was: ' + resultsRepair[i].getErrors()[0].getMessage() + '\n');
                    WC_ErrorLoggerClass.createErrorLogFileImport(source,claimId,ids,resultsRepair[i].getErrors()[0].getMessage(),'Insert Repair records');
                        
                }
            }
            Set<Id> removeClaimIds = new Set<Id>();
            for (Integer i = 0; i < resultsAdd.size(); i++) {
                String claimId = claimAdds[i].WC_Claims__r.WC_Claim_Id__c;
                Id ids = claimAdds[i].WC_Claims__c;
                String source = 'WC_EACEMClaimProcessing Class';
                if (resultsAdd[i].isSuccess()) {
                    WC_PrintDebugLogs.printMessage('Successfully created ID: ' + resultsAdd[i].getId());
                } else {
                    removeClaimIds.add(ids);
                    String errDesc = resultsAdd[i].getErrors()[0].getFields() + ' ' + resultsAdd[i].getErrors()[0].getMessage();
                    WC_ErrorLoggerClass.createErrorLogFileImport(source,claimId,ids,errDesc,'Insert Additional records');                        
                }
            }

            for(WC_Claim__c claim : claimsFromDatabase) {
                if(!removeClaimIds.isEmpty() && removeClaimIds.contains(claim.Id)){
                    claim.WC_Status__c = 'Wait';
                    claim.WC_CalloutError__c = 'Data Issue with child records(Repair/Cost Category). Please check Error logs';
                } else {
                    claim.WC_Status__c = 'Submitted';
                }
                update claim;
            }
        return true;

        } catch (Exception e) {
            String encodedBlob = fileContent != null ? EncodingUtil.base64Encode(fileContent) : null;
            String netId = network.getNetworkId();
            try {
                createError(e.getMessage(), filename, encodedBlob,netId);
            } catch (Exception ex) {
                WC_PrintDebugLogs.printMessage('Error: '+ ex.getMessage());
            }
            return false;
        }        
    }

    /**
    * @description: Get LoggedIn Claimer Details
    */

    public static void getAccountId(String claimerId){
        List<Account> acc =[SELECT Id,WC_Claimer_Id__c,WC_Vendor_SAP_Id__c,WC_Claimer_Reference_Id__c, WC_Home_Address__City__s,WC_Home_Address__CountryCode__s,
                            WC_Home_Address__StateCode__s,WC_Home_Address__Street__s,WC_Home_Address__PostalCode__s,WC_Customer__c, WC_Ship_To_Partner__c,
                            WC_Customer__r.WC_Home_Address__City__s,  WC_Customer__r.WC_Home_Address__CountryCode__s,  WC_Customer__r.WC_Home_Address__PostalCode__s, 
                             WC_Customer__r.WC_Home_Address__StateCode__s,  WC_Customer__r.WC_Home_Address__Street__s, WC_Customer__r.Name
                            FROM Account WHERE (WC_Claimer_Id__c =: claimerId OR WC_Claimer_Reference_Id__c =: claimerId) AND RecordType.Name='Claimer' LIMIT 1];
        if(acc.size()>0){
            for(Account ac : acc){
                String street = ac.WC_Home_Address__Street__s != null ? ac.WC_Home_Address__Street__s + ', ' : '';
                String city = ac.WC_Home_Address__City__s != null ? ac.WC_Home_Address__City__s + ', ' : '';
                String state = ac.WC_Home_Address__StateCode__s != null ? ac.WC_Home_Address__StateCode__s + ', ' : '';
                String country = ac.WC_Home_Address__CountryCode__s != null ? ac.WC_Home_Address__CountryCode__s + ', ' : '';
                String postal = ac.WC_Home_Address__PostalCode__s != null ? ac.WC_Home_Address__PostalCode__s : '';
                accountId = ac.Id;
                vendorSap = ac.WC_Vendor_SAP_Id__c;
                claimerAddress = street + city + state+ country+ postal;
                claimerAccId = ac.WC_Claimer_Id__c;
                claimerCountry = ac.WC_Home_Address__CountryCode__s;
                claimerCustomer = ac.WC_Customer__c != null ? ac.WC_Customer__c : null;
                claimerShipTo = ac.WC_Ship_To_Partner__c != null ? ac.WC_Ship_To_Partner__c : null;
                
                dealerSoldToAdd = ac.WC_Customer__c != null ? ac.WC_Customer__r.WC_Home_Address__Street__s : null;
                dealerSoldToCity = ac.WC_Customer__c != null ? ac.WC_Customer__r.WC_Home_Address__City__s : null;
                dealerSoldToCountry = ac.WC_Customer__c != null ? ac.WC_Customer__r.WC_Home_Address__CountryCode__s : null;
                dealerSoldToPin = ac.WC_Customer__c != null ? ac.WC_Customer__r.WC_Home_Address__PostalCode__s : null;
                dealerSoldToName =ac.WC_Customer__c != null ? ac.WC_Customer__r.Name : null;
            }
        }else{
            accountId = null;
            vendorSap = null;
            claimerAddress = null;
            claimerAccId = null;
            claimerCountry = null;
            claimerCustomer = null;
            claimerShipTo = null;
            dealerSoldToAdd = null;
            dealerSoldToCity = null;
            dealerSoldToCountry = null;
            dealerSoldToPin = null;
            dealerSoldToName = null;
        }
    }

    public static void getProductionDate(String serialNo){
        try{
            if(serialNo != '' && serialNo != null){
                String jsonResponse = WC_Utilities.getProductKey(serialNo);
                if (!String.isEmpty(jsonResponse)) {
                    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
                    
                    if (responseMap.containsKey('prodDate')) {
                        productionDate = (String) responseMap.get('prodDate') != null ? Date.valueOf((String) responseMap.get('prodDate')) : null; 
                    }
                    if (responseMap.containsKey('serialNo')) {
                        srKey = (String) responseMap.get('serialNo') != null ? (String) responseMap.get('serialNo') : null; 
                    }
                }
            }else{
                productionDate = null;
                srKey = null;
            }
        }
        catch(Exception ex){
            productionDate = null;
            srKey = null;
            WC_PrintDebugLogs.printMessage(ex.getmessage());
        }
    }

    @future
    public static void createError(String error, String filename, String fileContent, String networkID){       
        WC_Error_Log__c errorLogRecord = new WC_Error_Log__c();
                errorLogRecord.WC_Application_Name__c = 'WCMS Community';
                errorLogRecord.WC_Source__c = 'WC_EACEMClaimProcessing Class';
                errorLogRecord.WC_Operation_Type__c = 'Claim Upload functionality';
                errorLogRecord.WC_Error_Status__c ='New';
                errorLogRecord.WC_Error_Description__c = error;
                insert errorLogRecord;

        if(fileContent !=null){
            Blob blobContent = EncodingUtil.base64Decode(fileContent);
            ContentVersion conVersion = new ContentVersion();
            conVersion.Title =filename;
            conVersion.OwnerId = UserInfo.getUserId();
            conVersion.PathOnClient =filename;
            conVersion.VersionData = blobContent;
            conVersion.NetworkId = networkID;
            insert conVersion;

            Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVersion.Id LIMIT 1].ContentDocumentId;
            ContentDocumentLink conLink = New ContentDocumentLink();
            conLink.LinkedEntityId = errorLogRecord.Id;
            conLink.ContentDocumentId = conDoc;
            conLink.shareType = 'V';
            conLink.Visibility = 'AllUsers';
            insert conLink;
        }        
    }
    
    public class WrapperClass {
        public String origin;
        public String fileName;
        public String batchId;
        public String claimerId;
        public String currencyIsoCode;
        public String claimId;
        public String claimType;
        public Date consumerRecvDate;
        public Date repairCompleteDate;
        public String location;
        public Date repairerRecvDate;
        public String repairStock;
        public String name;
        public String address;
        public String address2;
        public String phoneNumber;
        public String zipcode;
        public String city;
        public String country;
        public String prodNumber;
        public String prodModelNumber;
        public Date purchaseDate;
        public String extWarrantyId;
        public String shipToName;
        public String shipToAddress;
        public String shipToZipCode;
        public String shipToCity;
        public String shipToIdentification;
        public String shipToCountry;
        public String consumerDistrict;
        public String consumerRegion;
        public List<RepairData> repairData;
        public String exchangeByModel;
        public String exchangeProToCon;
        public List<CostCategory> costCategory;
        public String repairDesc;
        public String miscellaneous;
        public String email;
        public String description;
        public String voucherId;
        public String exchangeProdNumber;
        public String provenPurchaseDate;
        public String dealerSoldToId;
        public String dealerShipToId;
        public String reference;
        public String symptom;
        public String condition;
        public String section;
        public String defect;
        public String repair;
        public String shipToSAPId;

    }

    public class RepairData {
        public String positionId;
        public String condition;
        public String symptom;
        public String iRISFlag;
        public String defect;
        public String repair;
        public String section;
        public String pcb;
        public String sparePartNo;
        public String partPrice;
        public String quantity;
        public String identifier;
    }
           
    public class CostCategory {
        public String chargingType;
        public String quantity;
        public String unitPrice;
        public String identifier;
    }
                

}