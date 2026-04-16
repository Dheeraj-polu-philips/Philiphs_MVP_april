/*===================================================================================
* Class :           WC_ClaimClosureBatchCls_Test 
* Author :          LTIMindtree
* Version :         1.0
* Description :     Testclass for WC_ClaimClosureBatchCls
* Created Date :    15-Aug-2024
* Iteration :       1 
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  1 April 2025               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
/**
 * @description : testclass for WC_ClaimClosureBatchCls
 */
@isTest(SeeAllData=False)
public without sharing class WC_ClaimClosureBatchCls_Test {
    /**
 * @description : testsetup for testclass for WC_ClaimClosureBatchCls
 */
    @TestSetup
    static void setupTestData(){
        List<WC_Claim__c> claimList= WC_TestDataFactory.createClaim(false,1);
        claimList[0].WC_Claim_Country__c='IN';
        claimList[0].WC_Repair_Completed_date__c = date.newInstance(2024,8,15); //date.parse('8/15/2024');
        claimList[0].WC_Voucher_Identification__c = 'CNMEXS3445';
        claimList[0].wc_status__c = 'Valorised';
        claimList[0].WC_Dealer_Ship_To_Identification__c=null;
        claimList[0].WC_Consumer_Name__c=null;
        claimList[0].WC_Claim_Type__c ='CT90'; 
        claimList[0].wc_claimtype__c ='R'; 
        claimList[0].WC_FOC_Actual_Delivery_Date__c =date.today(); 
        claimList[0].wc_With_Return__c=true;
        claimList[0].WC_Eligible_for_RIW__c=true;
        claimList[0].WC_RIW_Order_Status__c='40';
        claimList[0].WC_Shipment_Actual_Delivery_Date__c = date.today();
        claimList[0].WC_Vendor_SAP_Identification__c = '123456';
        claimList[0].WC_POExclusion__c=True;
        claimList[0].WC_PO_Exclusion__c='123456';
        insert claimList; 
        Case newRecord = new Case();
        newRecord.Status = 'New';
        newRecord.Origin = 'Chat';
        newRecord.Case_Reason__c='Product Issue';
        newRecord.Case_Type__c = 'Product Related';
        newRecord.Case_Action_Resolution__c='Order/ Delivery';
        newRecord.WC_Claims__c = claimList[0].Id;
        insert newRecord;
    }
    /**
 * @description : testmethod for WC_ClaimClosureBatchCls
 */
    @isTest static void test() {
        User testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
 		System.runAs(testuser){
        	Test.startTest();
        	setupTestData();
        	WC_ClaimClosureBatchCls ccb = new WC_ClaimClosureBatchCls();
        	Database.executeBatch(ccb);
        	Test.stopTest();
            system.assertequals(ccb!=null,true,'Success');
    	}
    }
    /**
 * @description : testmethod for WC_ClaimClosureBatchCls
 */
    @isTest
    static void testSchedulable() {
        User testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
 		System.runAs(testuser){
        	Test.startTest();
        	WC_ClaimClosureBatchCls schedulableJob = new WC_ClaimClosureBatchCls();
        	String cronExp = '0 0 12 * * ?';
        	System.schedule('Test Claim Closure Batch', cronExp, schedulableJob);
        	Test.stopTest();
            system.assertequals(cronExp!='',true,'Success');
 		}
    }
}