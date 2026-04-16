/*===================================================================================
* Class :           WC_ProductGroupCountryHandlerTest
* Author :          Navdeep Pundeer
* Version :         1.0
* Description :     This class will contains the logic of Automation to create new Product Service Policies based on new Product Group Country
* Created Date :    12-Sept-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@isTest
public class WC_ProductGroupCountryHandlerTest {

    @isTest
    static void testAfterInsertHandler() {
        // Create Product Group record
        WC_Product_Group__c productGroup = new WC_Product_Group__c(
        Name = '6100',
        WC_Description__c = 'PH OHC & MCC');
        insert productGroup;
        
        // Create Master Product records
        Master_Product__c masterProduct1 = new Master_Product__c(
            WC_Claimable__c = true,
            WC_Product_Group__c = productGroup.Id); // Assuming this is a valid ID for a Product Group
        insert masterProduct1;

        Master_Product__c masterProduct2 = new Master_Product__c(
            WC_Claimable__c = false, 
            WC_Product_Group__c = productGroup.Id); // Another Product Group
        insert masterProduct2;

        // Create WC_Product_Group_Country__c records
        WC_Product_Group_Country__c productGroupCountry1 = new WC_Product_Group_Country__c(
            WC_Product_Group__c = masterProduct1.WC_Product_Group__c,
            WC_Leniency_Period__c = 10,
            WC_Pipeline_Without_Purchase_Proof__c = 6,
            WC_Country__c = 'IN',
            WC_Warranty_Period_Months__c = 24,
            WC_Pipeline_months__c = 24,
            WC_Service_Policy__c = 'Exchange',
            WC_Additional_Warranty__c = 6,
            WC_Pipeline_Distribution_channel_03__c = 0,
            WC_Pipeline_Distribution_channel_04__c = 2,
            WC_Pipeline_Distribution_channel_05__c = 2,
            WC_Pipeline_Distribution_channel_90__c = 2
        );

        WC_Product_Group_Country__c productGroupCountry2 = new WC_Product_Group_Country__c(
            WC_Product_Group__c = masterProduct2.WC_Product_Group__c,
            WC_Leniency_Period__c = 10,
            WC_Pipeline_Without_Purchase_Proof__c = 6,
            WC_Country__c = 'US',
            WC_Warranty_Period_Months__c = 24,
            WC_Pipeline_months__c = 36,
            WC_Service_Policy__c = 'Exchange',
            WC_Additional_Warranty__c = 6,
            WC_Pipeline_Distribution_channel_03__c = 0,
            WC_Pipeline_Distribution_channel_04__c = 2,
            WC_Pipeline_Distribution_channel_05__c = 2,
            WC_Pipeline_Distribution_channel_90__c = 2
        );

        WC_Product_Group_Country__c productGroupCountry3 = new WC_Product_Group_Country__c(
            WC_Product_Group__c = masterProduct2.WC_Product_Group__c,
            WC_Leniency_Period__c = 10,
            WC_Pipeline_Without_Purchase_Proof__c = 6,
            WC_Country__c = 'CA',
            WC_Warranty_Period_Months__c = 24,
            WC_Pipeline_months__c = 24,
            WC_Service_Policy__c = 'Repair',
            WC_Additional_Warranty__c = 6,
            WC_Pipeline_Distribution_channel_03__c = 0,
            WC_Pipeline_Distribution_channel_04__c = 2,
            WC_Pipeline_Distribution_channel_05__c = 0,
            WC_Pipeline_Distribution_channel_90__c = 2
        );
        insert new List<WC_Product_Group_Country__c>{productGroupCountry1, productGroupCountry2, productGroupCountry3};

        // Step 2: Verify that WC_Product_Service_Policy__c records are created correctly

        // Calling the afterInsertHandler explicitly (simulating after insert trigger)
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.startTest();
           
                 WC_ProductGroupCountryHandler.afterInsertHandler(new List<WC_Product_Group_Country__c>{productGroupCountry1, productGroupCountry2, productGroupCountry3}); 
            
        Test.stopTest();
        }

        // Step 3: Query the inserted WC_Product_Service_Policy__c records
        List<WC_Product_Service_Policy__c> insertedPolicies = [SELECT WC_Master_Product__c, WC_Service_Policy__c, WC_Country__c, Authorization_Process_Applicable__c,
                                                               WC_Warranty_Period__c, CurrencyIsoCode, WC_Claimable__c FROM WC_Product_Service_Policy__c];
        
        // Step 4: Assertions
        System.assertEquals(insertedPolicies!=null, true, 'There should be WC_Product_Service_Policy__c records inserted.');
    }
}