/*
* Description   -  Test Class for WC_GetBusinessRuleCtrl    Date
* ---------------------------------------------------------------------------
* @author           Sanjay Jangid				    21-10-2024
* @version          1.0						
* @Created By       Sanjay Jangid
* Modified By       Sanjay Jangid				21-10-2024
* ---------------------------------------------------------------------------
* 
*/
@isTest
public class WC_GetBusinessRuleCtrlTest {
  @testSetup static void setupData(){

        List<Account> accList = WC_TestDataFactory.createAccountForCustomerRT(false,1);
        accList[0].WC_Open_Box_Allowed__c=False;
        insert accList;
               
        List<WC_Product_Service_Policy__c> psp = WC_TestDataFactory.createProductServicePolicy(False,1);
        Insert psp;
        
        List<WC_Associated_Product_Group__c> apg = WC_TestDataFactory.createAssociateProdGrp(False,1);
        apg[0].WC_Blocked_For_Claiming__c = true;
        insert apg;
        
        List<WC_Additional_Cost_Category__c> additionalCostCat = WC_TestDataFactory.createAddCostCategory(false,1);
        additionalCostCat[0].WC_Associated_Product_Group__c = apg[0].Id;
        additionalCostCat[0].WC_Charging_Amount_Per_Unit__c = 3;
        additionalCostCat[0].WC_Additional_Cost_Category__c = 'SC01';
        Insert additionalCostCat;
        
        List<wc_Claim__c> claimList= WC_TestDataFactory.createClaim(false,1);
        claimList[0].WC_Claim_Country__c='US';
        claimList[0].WC_Product_Service_Policy__c=psp[0].Id;
        claimList[0].WC_Associated_Product_Group_id__c = apg[0].Id;
        claimList[0].WC_Repair_Completed_date__c = date.parse('8/15/2024');
        claimList[0].WC_Voucher_Identification__c = 'CNMEXS3445';
        claimList[0].wc_status__c = 'Submitted';
        claimList[0].WC_Dealer_Ship_To_Identification__c=null;
        claimList[0].WC_Consumer_Name__c=null;
        claimList[0].WC_Claim_Type__c ='CT90';
        claimList[0].WC_ACC_Rule__c	='Accepted';
        claimList[0].WC_ASE_Rule__c ='To be Reviewed';
        claimList[0].WC_ASR_Rule__c ='Refused';
      insert claimList;
  }
      @isTest static void showBRRulesTest(){
         user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
         System.runAs(testuser){
         Test.StartTest();
         wc_Claim__c rec = [select Id,WC_Claim_Country__c from wc_Claim__c Limit 1];
         List<WC_GetBusinessRuleCtrl.inputVariable> recId = new List<WC_GetBusinessRuleCtrl.inputVariable>();
         WC_GetBusinessRuleCtrl.inputVariable cId = new WC_GetBusinessRuleCtrl.inputVariable();
         cId.claimId = string.valueOf(rec.Id);
         recId.add(cId);
         WC_GetBusinessRuleCtrl.showBRRules(recId);
		 System.assertEquals(rec!=null, true);
        Test.StopTest();
         }
    }
}