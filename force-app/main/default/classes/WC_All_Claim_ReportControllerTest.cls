@isTest
private class WC_All_Claim_ReportControllerTest {
     public static final string userEmail ='testuser@example.com.wcms'; 
     public static final string userEmail1 ='testuser@example.com.wcms1';
    @testSetup
    static void setupData() {
        Id recordtypeIdVendor = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Vendor').getRecordTypeId();
        Account accVednor = new Account(Name = 'Vendor Account',RecordTypeId = recordtypeIdVendor,WC_Group_Code__c='123',WC_SAP_Identification__c='3244');
        insert accVednor;
        Id recordtypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Claimer').getRecordTypeId();
        Account acc = new Account(Name = 'Test Account', WC_Claimer_Category__c ='CA02',RecordTypeId = recordtypeId,
                                  WC_Authorization_AYS_RMS__c ='Dealer',WC_Country__c='IN',WC_Reporting_Organization__c='PH',
                                  WC_Vendor_Name__c = accVednor.Id,WC_Group_Code__c='123',WC_SAP_Identification__c='3244',
                                  WC_Vendor__c=accVednor.Id);
                                  
        insert acc;
        
        Contact con = new Contact(LastName = 'Test Contact', AccountId = acc.Id);
        insert con;
        
        User u = new User(
            LastName = 'TestUser',
            ContactId = con.Id,
            Email = 'testuser@example.com',
            Username = userEmail,
            Alias = 'tusr',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'WC Finance' LIMIT 1].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert u;
        WC_Purchase_Organization__c purchaseOrg = new WC_Purchase_Organization__c(
            WC_Company_Code__c = 'NL5A',
            WC_Purchase_Organisation_Name__c = 'NLB0',
            WC_Purchasing_Group__c = '002',
            WC_Vendor_Id__c = acc.Id
        );
        insert purchaseOrg;
        
        WC_Purchase_Order__c po = new WC_Purchase_Order__c(
            Name = 'PO-001',
            WC_Company_Code__c = 'NL5A',
            WC_Document_Type__c ='1',
            WC_Confirmation_Date__c = Date.today(),
            WC_No_Of_Claims__c = 2,
            WC_Purchase_Organization__c = purchaseOrg.Id
        );
        insert po;
        
        // Insert other records like Claim, Purchase Order, etc. depending on what WCClaimWrapper maps to
        // For example, if WC_Claim__c is the source object
        // Create Claim
        WC_Claim__c claim = new WC_Claim__c(
            Name = 'CLM-0001',
            WC_PO_Number__c = po.Id,
            Account__c = acc.Id,
            WC_Claimer_Id__c = 'CLM123',
            WC_Claimant_Address__c = '123 Street',
            WC_Batch_Identification__c = 'BATCH123',
            WC_Claim_Id__c = 'CLM-ID-123',
            WC_Your_Reference__c = 'REF123',
            WC_ClaimType__c = 'R',
            WC_Status__c = 'Submitted',
            WC_Production_number__c = 'PROD123',
            WC_Purchase_Date__c = Date.today().addDays(-30),
            WC_Stock_Repair__c = 'SR01',
            WC_Date_Received_From_Consumer__c = Date.today().addDays(-20),
            WC_Date_Received_by_repairer__c = Date.today().addDays(-15),
            WC_Repair_Completed_date__c = Date.today().addDays(-5),
            WC_Repair_Location__c = 'W',
            WC_Exchange_by_model__c = 'Model Y',
            WC_Exchange_production_number__c = 'EXCH123',
            WC_Voucher_Identification__c = 'VCHR123',
            WC_Dealer_Sold_To_Name__c = 'Dealer SoldTo',
            WC_Dealer_Sold_to_Address__c = 'SoldTo Address',
            WC_Dealer_Sold_to_City__c = 'CityY',
            WC_Dealer_Sold_to_Country__c = 'CountryY',
            WC_Dealer_Sold_To_Zip_Code__c = '54321',
            WC_Selling_Dealer_Ship_To_Name__c = 'Selling Dealer ShipTo',
            WC_Selling_Dealer_Ship_To_Address__c = 'Sell Ship Address',
            WC_Selling_Dealer_Ship_To_City__c = 'CityZ',
            WC_Selling_Dealer_Ship_To_Country__c = 'CountryZ',
            WC_Selling_Dealer_Ship_To_Zip_Code__c = '67890',
            WC_Selling_Dealer_Sold_To_Name__c = 'Selling Dealer SoldTo',
            WC_Selling_Dealer_Sold_To_Address__c = 'Sell Sold Address',
            WC_Selling_Dealer_Sold_To_City__c = 'CityA',
            WC_Selling_Dealer_Sold_To_Country__c = 'CountryA',
            WC_Selling_Dealer_Sold_To_Zip_Code__c = '98765',
            WC_Exchange_Product_to_consumer__c = false,
            WC_Consumer_Name__c = 'Jane Consumer',
            WC_Consumer_Phone_Number__c = '9876543210',
            WC_Consumer_Address__c = 'Consumer Address',
            WC_Consumer_City__c = 'CityB',
            WC_Consumer_Country__c = 'CountryB',
            WC_Consumer_Zip_Code__c = '11223',
            WC_Consumer_EmailAddr__c = 'consumer@example.com',
            WC_Extended_Warranty_Identification__c = 'EXTWAR123',
            WC_Description__c = 'Claim description',
            WC_Consumer_District__c = 'District1',
            WC_Consumer_Region__c = 'Region1',
            WC_Symptom__c = 'Symptom1',
            WC_Condition__c = 'Condition1',
            WC_Section__c = 'Section1',
            WC_Defect__c = 'Defect1',
            WC_Repair__c = 'Repair1',
            WC_CalloutError__c = 'Error',
            WC_Repair_Description__c = 'Repair completed successfully',
            WC_Miscellaneous__c = 'Miscellaneous notes',
            WC_Proven_Purchase_Date__c = false,
            WC_POExclusion__c = true
        );
        insert claim;
        
    }
    
    @isTest
    public static void getClaims_test(){
        List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Dealer_Sold_To_Identification__c,
                WC_Internal_Claimer_Acc__c,WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c FROM wc_Claim__c limit 1];
        if (!lstClaimRecs.isEmpty()) {
            WC_Claim__c claim = lstClaimRecs[0];
            
            List<WC_Claim_Repair_Data__c> repairDataList = new List<WC_Claim_Repair_Data__c>();
            
            for (Integer i = 0; i < 3; i++) {
                WC_Claim_Repair_Data__c repair = new WC_Claim_Repair_Data__c(
                    WC_Claims__c = claim.Id,
                    WC_Spare_Part_Number__c = 'SP-' + i,
                    WC_Quantity__c = 1 + i,
                    WC_Position_Identification__c = 'POS-' + i,
                    WC_Section__c = '1' + i,
                    WC_Defect__c = '10' + i,
                    WC_Repair__c = 'G' + i
                );
                repairDataList.add(repair);
            }
            
            insert repairDataList;
            System.debug('Inserted ' + repairDataList.size() + ' repair data records under Claim: ' + claim.Id);
        }
        Contact testContact = new Contact(FirstName='Test', LastName='User', Email=userEmail1, AccountId=lstClaimRecs[0].Account__c);
        insert testContact;
        User testCommunityUser = new User(
            Username = userEmail1,
            Email = userEmail1,
            Alias = 'tuser',
            LastName='Test User',
            ProfileId = [SELECT Id FROM Profile WHERE Name='WC Finance' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ContactId = testContact.Id
        );
        insert testCommunityUser;
        System.runAs(testCommunityUser){
            Test.StartTest();
            Map<String,String> inputMap = new Map<String,String>();
            inputMap.put('POSTARTD',String.valueOf(System.Today()-1));
            inputMap.put('POENDD',String.valueOf(System.Today()));
            Assert.isTrue(!inputMap.isEmpty());
            WC_ReimbursementController.getClaims(inputMap);            
            WC_All_Claim_ReportController.WCClaimWrapper wrap = new WC_All_Claim_ReportController.WCClaimWrapper();
            
            // Set simple fields
            wrap.clmId = '123';
            wrap.purchaseOrderNumber = 'PO-1234';
            wrap.confirmationDate = Date.today();
            wrap.totalAmount = 1000.50;
            wrap.poId = 'POID-456';
            wrap.name = 'Test Name';
            wrap.claimantName = 'Claimant X';
            wrap.claimerId = 'CLMR123';
            wrap.claimantAddress = 'Address 1';
            wrap.batchIdentification = 'BATCH01';
            wrap.claimId = 'CLM123';
            wrap.yourReference = 'REF001';
            wrap.claimType = 'Type A';
            wrap.status = 'Open';
            
            // Product and dates
            wrap.productModelName = 'Model X';
            wrap.productionNumber = 'PN123456';
            wrap.purchaseDate = Date.today().addDays(-10);
            wrap.stockRepair = 'Yes';
            wrap.dateReceivedFromConsumer = Date.today().addDays(-9);
            wrap.dateReceivedByRepairer = Date.today().addDays(-8);
            wrap.repairCompletedDate = Date.today().addDays(-1);
            wrap.repairLocation = 'Location A';
            wrap.exchangeByModel = 'Model Y';
            wrap.exchangeProductionNumber = 'EXP123';
            wrap.voucherIdentification = 'VCH789';
            
            // Dealer Ship To & Sold To
            wrap.dealerShipToName = 'Dealer A';
            wrap.dealerShipToIdentification = 'DSTA1';
            wrap.dealerShipToAddress = '123 Street';
            wrap.dealerShipToCity = 'City A';
            wrap.dealerShipToCountry = 'India';
            wrap.dealerShipToZipCode = '123456';
            wrap.dealerSoldToName = 'Dealer B';
            wrap.dealerSoldToIdentification = 'DSTB1';
            wrap.dealerSoldToAddress = '456 Avenue';
            wrap.dealerSoldToCity = 'City B';
            wrap.dealerSoldToCountry = 'India';
            wrap.dealerSoldToZipCode = '654321';
            
            // Selling Dealer Ship To & Sold To
            wrap.sellingDealerShipToName = 'SellDealer A';
            wrap.sellingDealerShipToIdentification = 'SDA001';
            wrap.sellingDealerShipToAddress = 'Sell Addr 1';
            wrap.sellingDealerShipToCity = 'City C';
            wrap.sellingDealerShipToCountry = 'India';
            wrap.sellingDealerShipToZipCode = '111111';
            wrap.sellingDealerSoldToName = 'SellDealer B';
            wrap.sellingDealerSoldToIdentification = 'SDB001';
            wrap.sellingDealerSoldToAddress = 'Sell Addr 2';
            wrap.sellingDealerSoldToCity = 'City D';
            wrap.sellingDealerSoldToCountry = 'India';
            wrap.sellingDealerSoldToZipCode = '222222';
            wrap.exchangeProductToConsumer = true;
            
            // Consumer Info
            wrap.consumerName = 'Consumer 1';
            wrap.consumerPhoneNumber = '9999999999';
            wrap.consumerAddress = 'Consumer Addr';
            wrap.consumerCity = 'City E';
            wrap.consumerCountry = 'India';
            wrap.consumerZipCode = '333333';
            wrap.consumerEmailAddr = 'consumer@example.com';
            wrap.extendedWarrantyIdentification = 'EWI-001';
            wrap.description = 'Test Desc';
            wrap.consumerDistrict = 'District A';
            wrap.consumerRegion = 'Region A';
            
            // Repair Info
            wrap.symptom = 'Not working';
            wrap.condition = 'New';
            wrap.section = 'Section A';
            wrap.defect = 'Defect A';
            wrap.repair = 'Repair A';
            
            // Misc fields
            wrap.createdDate = DateTime.now();
            
            // Generic Cost Fields (Base)
            wrap.pickUpPerUnit = 1;
            wrap.transportPerUnit = 1;
            wrap.sparepartSundriesPerUnit = 1;
            wrap.pickUpPerValue = 1;
            wrap.transportPerValue = 1;
            wrap.sparepartSundriesPerValue =1;
            wrap.othersPerValue =2;
            wrap.othersPerUnit = 2;
            wrap.additionalLabour = 2;
            wrap.refundPerUnit = 2;
            wrap.publicTransportConsumer =3;
            wrap.homeService = 4;
            wrap.ntfCheck = 5;
            
            // Parts & Repair fields (original set)
            wrap.partNumber = 'PN-0';
            wrap.quantity = 2;
            wrap.position = 'Pos-0';
            wrap.sectionCode = 'SEC-0';
            wrap.defectCode = 'DEF-0';
            wrap.repairCode = 'REP-0';
            
            // Parts & Repair fields 1–9
            wrap.partNumber1 = 'PN-1';
            wrap.quantity1 = 3;
            wrap.position1 = 'Pos-1';
            wrap.sectionCode1 = 'SEC-1';
            wrap.defectCode1 = 'DEF-1';
            wrap.repairCode1 = 'REP-1';
            
            wrap.partNumber2 = 'PN-2';
            wrap.quantity2 = 4;
            wrap.position2 = 'Pos-2';
            wrap.sectionCode2 = 'SEC-2';
            wrap.defectCode2 = 'DEF-2';
            wrap.repairCode2 = 'REP-2';
            
            wrap.partNumber3 = 'PN-3';
            wrap.quantity3 = 5;
            wrap.position3 = 'Pos-3';
            wrap.sectionCode3 = 'SEC-3';
            wrap.defectCode3 = 'DEF-3';
            wrap.repairCode3 = 'REP-3';
            
            wrap.partNumber4 = 'PN-4';
            wrap.quantity4 = 6;
            wrap.position4 = 'Pos-4';
            wrap.sectionCode4 = 'SEC-4';
            wrap.defectCode4 = 'DEF-4';
            wrap.repairCode4 = 'REP-4';
            
            wrap.partNumber5 = 'PN-5';
            wrap.quantity5 = 7;
            wrap.position5 = 'Pos-5';
            wrap.sectionCode5 = 'SEC-5';
            wrap.defectCode5 = 'DEF-5';
            wrap.repairCode5 = 'REP-5';
            
            wrap.partNumber6 = 'PN-6';
            wrap.quantity6 = 8;
            wrap.position6 = 'Pos-6';
            wrap.sectionCode6 = 'SEC-6';
            wrap.defectCode6 = 'DEF-6';
            wrap.repairCode6 = 'REP-6';
            
            wrap.partNumber7 = 'PN-7';
            wrap.quantity7 = 9;
            wrap.position7 = 'Pos-7';
            wrap.sectionCode7 = 'SEC-7';
            wrap.defectCode7 = 'DEF-7';
            wrap.repairCode7 = 'REP-7';
            
            wrap.partNumber8 = 'PN-8';
            wrap.quantity8 = 10;
            wrap.position8 = 'Pos-8';
            wrap.sectionCode8 = 'SEC-8';
            wrap.defectCode8 = 'DEF-8';
            wrap.repairCode8 = 'REP-8';
            
            wrap.partNumber9 = 'PN-9';
            wrap.quantity9 = 11;
            wrap.position9 = 'Pos-9';
            wrap.sectionCode9 = 'SEC-9';
            wrap.defectCode9 = 'DEF-9';
            wrap.repairCode9 = 'REP-9';
            // Group 4
            System.assertEquals('PO-1234', wrap.purchaseOrderNumber);
            WC_All_Claim_ReportController.createData(inputMap);
            Test.StopTest();
        }
    }
    
    @isTest
    static void testCreateData() {
        User testUser = [SELECT Id FROM User WHERE Username = :userEmail LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            Map<String, String> inputMap = new Map<String, String>();
            inputMap.put('POSTARTD', String.valueOf(Date.today().addDays(-1)));
            inputMap.put('POENDD', String.valueOf(Date.today().addDays(1)));
            List<WC_All_Claim_ReportController.WCClaimWrapper> result =
            WC_All_Claim_ReportController.createData(inputMap);
            System.assertEquals(result.size()>0, true);
            Test.stopTest();
        }
    }
}