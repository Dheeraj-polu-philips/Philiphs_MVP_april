/*===================================================================================
* Class :           WC_generatePO_batchclass_Test
* Author :          LTIMindtree
* Version :         1.0
* Description :     Test class for Generate PO batch class.
* Created Date :    23 April 2025
==================================================================================*/

@isTest
public class WC_generatePO_batchclass_Test {

    /**
     * @description  Method to create generic test data
     */
    @testSetup
    static void setup() {
        

        // Create Vendor Account
        Account vendorAcc = new Account(
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Vendor').getRecordTypeId(),
            WC_Partner_Function__c = 'LF',
            WC_Group_Code__c = 'Y002',
            WC_SAP_Identification__c = '101310483',
            WC_Country__c ='RU',
            Name = 'Test Vendor Acc'
        );
        insert vendorAcc;
        
        // Create Purchase Organization
        WC_Purchase_Organization__c purchaseOrg = new WC_Purchase_Organization__c(
            WC_Company_Code__c = 'RU11',
            WC_Purchase_Organisation_Name__c = 'RUB0',
            WC_Purchasing_Group__c = '002',
            WC_Vendor_Id__c = vendorAcc.Id
        );
        insert purchaseOrg;
        
        Account accObj = new Account();
        accObj.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Claimer').getRecordTypeId();
        accobj.WC_Partner_Function__c = 'WL';
        accObj.WC_SAP_Identification__c = '101310483';
        accObj.WC_Vendor__c = vendorAcc.Id;
        accObj.WC_Purchase_Organization__c = purchaseOrg.Id;
        accObj.Name = 'Test Account';
        accObj.WC_Authorization_AYS_RMS__c ='Dealer';
        accObj.WC_Country__c ='RU';
        accObj.WC_Reporting_Organization__c ='PH';
        insert accObj;
        
        Account accObjPartner = new Account();
        accObjPartner.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
        accObjPartner.WC_Partner_Function__c = 'WL';
        accObjPartner.WC_SAP_Identification__c = '101310483';
        accObjPartner.WC_Vendor__c = vendorAcc.Id;
        accObjPartner.WC_Purchase_Organization__c = purchaseOrg.Id;
        accObjPartner.Name = 'Test Account';
        accObjPartner.WC_Authorization_AYS_RMS__c ='Dealer';
        accObjPartner.WC_Country__c ='RU';
        accObjPartner.WC_Reporting_Organization__c ='PH';
        insert accObjPartner;

        // Create Customer Account
        Account customerAcc = new Account(
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId(),
            WC_Partner_Function__c = 'WL',
            WC_SAP_Identification__c = '101310483',
            WC_Vendor__c = vendorAcc.Id,
            WC_Purchase_Organization__c = purchaseOrg.Id,
            Name = 'Test Customer Account',
            WC_Group_Code__c ='67',
            WC_Country__c='RU'
        );
        insert customerAcc;

        // Create Purchase Order with default document type
        WC_Purchase_Order__c po = new WC_Purchase_Order__c(
            WC_AccountID__c = customerAcc.Id,
            WC_Company_Code__c = 'RU11',
            WC_Order_Status__c ='Created',
            WC_Document_Type__c = 'docx'  // Ensure this matches what you query later
            
        );
        insert po;
        // Create Claim
        WC_Claim__c claimObj = new WC_Claim__c(
            WC_Vendor_SAP_Identification__c = '101310483',
            WC_Functional_Area__c = '1050',
            WC_Reimbursement_Domain__c = 'RU_RU11_RU11_04_RUB0_RU00',
            WC_Status__c = 'Valorised',
            WC_Claim_Country__c = 'RU',
            WC_PO_Exclusion__c = '',
            Account__c = accObj.Id,
            wc_Small_Material_Charges_cur__c =3,
            wc_Spare_Part_charges_cur__c = 1
        );
        insert claimObj;
    }

    /**
     * @description  Test batch execution without line items
     */
    @isTest
    static void testBatchWithoutLineItems() {
        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       
        List<WC_Claim__c> claimObject=[SELECT Id,Account__c, Account__r.WC_Purchase_Organization__r.WC_Purchase_Organisation_Name__c FROM WC_Claim__c];
        System.debug('## claimObj1==>'+claimObject[0]);
        System.debug('## claimObj2==>'+claimObject[0].Account__r.WC_Purchase_Organization__c);
        System.debug('## claimObj==>'+claimObject[0].Account__r.WC_Purchase_Organization__r.WC_Purchase_Organisation_Name__c);
        System.runAs(testUser) {
            Set<String> listId = new set<String>{''};
            WC_generatePO_batchclass batch = new WC_generatePO_batchclass('101310483RUB0', listId);

            Test.startTest();
            Database.executeBatch(batch);
            Test.stopTest();
        }
    }

    /**
     * @description  Test batch execution with line items and account entries
     */
    @isTest
    static void testBatchWithLineItems() {
        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(testUser) {
                 List<WC_Claim__c> claimObject=[SELECT Id,Account__c, Account__r.WC_Purchase_Organization__r.WC_Purchase_Organisation_Name__c FROM WC_Claim__c];

            // Fetch the existing Purchase Order
            WC_Purchase_Order__c po = [SELECT Id FROM WC_Purchase_Order__c WHERE WC_Document_Type__c = 'docx'   LIMIT 1];

            List<WC_Purchase_Order_Line_Item__c> lineItems = new List<WC_Purchase_Order_Line_Item__c>();

            for (Integer i = 1; i <= 4; i++) {
                lineItems.add(new WC_Purchase_Order_Line_Item__c(
                    WC_Purchase_Order__c = po.Id,
                    //WC_OrderItemNumber__c = String.valueOf(i).leftPad(5, '0'),
                    WC_OrderItemNumber__c = '000'+string.valueof(i*10),
                    WC_Material_Identification__c = 'ECC-0800' + i,
                    WC_Purchase_Plant__c = 'PLT' + i,
                    WC_Account_Assignment_Category__c = 'A',
                    WC_Measure__c = 'MS' + i,
                    WC_ECC_08001_PO_Item_Account_Count__c = 20,
                    WC_ECC_08002_PO_Item_Account_Count__c = 20,
                    WC_ECC_08003_PO_Item_Account_Count__c = 20,
                    WC_ECC_08004_PO_Item_Account_Count__c = 20
                ));
            }
            insert lineItems;
			
            List<WC_Purchase_OrderItem_Account__c> lineItemsAc = new List<WC_Purchase_OrderItem_Account__c>();
            
            for (Integer i = 1; i < 4; i++) {
                lineItemsAc.add(new WC_Purchase_OrderItem_Account__c(
                    WC_FlistEcc__c = 'Test FList',
                WC_Purchase_Order_Line_Item__c = lineItems[i].Id,
                WC_Amount__c = 200,
                WC_General_Ledger_Account__c = 'GL1234',
                WC_Main_Article_Group__c = '002',
                WC_Functional_Area__c = 'Y002'
                ));
            }
            insert lineItemsAc;
            set<String> listId = new set<String>{''};
            WC_generatePO_batchclass batch = new WC_generatePO_batchclass('101310483RUB0', listId);
          WC_generatePO_batchclass.poItemAccInsert(lineItems,claimObject,po.id,'RU');

            Test.startTest();
            Database.executeBatch(batch);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWrapperClassMethods() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.startTest();
            WC_generatePO_batchclass.calculateDecimalPlace('RU');
        // Create first wrapper instance
        WC_WrapperForPO wrapper1 = new WC_WrapperForPO(10, 20, 30, 40);
        System.assertEquals(10, wrapper1.value1);
        System.assertEquals(20, wrapper1.value2);
        System.assertEquals(30, wrapper1.value3);
        System.assertEquals(40, wrapper1.value4);

        // Create second wrapper instance
        WC_WrapperForPO wrapper2 = new WC_WrapperForPO(5, 15, 25, 35);

        // Call addValues
        wrapper1.addValues(wrapper2);

        // Verify the results
        System.assertEquals(15, wrapper1.value1);
        System.assertEquals(35, wrapper1.value2);
        System.assertEquals(55, wrapper1.value3);
        System.assertEquals(75, wrapper1.value4);

        // Test toString() output (optional assertion just for coverage)
        String debugOutput = wrapper1.toString();
        System.debug(debugOutput);
        System.assert(debugOutput.contains('Value1=15'));
        System.assert(debugOutput.contains('Value2=35'));
        System.assert(debugOutput.contains('Value3=55'));
        System.assert(debugOutput.contains('Value4=75'));
            Test.stopTest();
    }
    }
}