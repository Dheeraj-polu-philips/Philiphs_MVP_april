/*===================================================================================
* Class :           WC_CommunityUtility_Test
* Author :          Sanjay  Jangid
* Version :         1.0
* Description :     Test class for WC Community Utility.
* Created Date :    24 March 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________

==================================================================================*/

@isTest
public class WC_CommunityUtility_Test {
    @testSetup static void setupData(){
        
        List<Account> getClaimerAcc =WC_TestDataFactory.createAccountForClaimerRT(true,1);
        
        List<Master_Product__c> md = WC_TestDataFactory.createMasterProd(false,2);
        md[0].Business_Group_Code__c = '1234';
        md[0].Business_Unit_Code__c = '1534';
        md[1].Business_Group_Code__c = '4334';
        md[1].Business_Unit_Code__c = '15634';
        insert md;
        
        WC_Claimer_Configuration__c claimerConfig = new WC_Claimer_Configuration__c();
        claimerConfig.WC_Account_Claimer__c=getClaimerAcc[0].Id;
        claimerConfig.WC_IRIS_Code_Mandatory__c=true;
        claimerConfig.WC_Authorization_Process__c =true;
        insert claimerConfig;
        
        List<WC_Product_Service_Policy__c> psp = WC_TestDataFactory.createProductServicePolicy(False,1);
        psp[0].WC_Service_Policy__c = 'Repair';
        psp[0].Authorization_Process_Applicable__c = True;
        psp[0].WC_Claimable__c = False;
        Insert psp;
        
        List<WC_Associated_Product_Group__c> apg = WC_TestDataFactory.createAssociateProdGrp(False,1);
        apg[0].WC_Blocked_For_Claiming__c = true;
        apg[0].WC_Voucher__c=false;
        insert apg;
                
        List<WC_Claim__c> claimList= WC_TestDataFactory.createClaim(false,1);
        claimList[0].WC_Claim_Country__c='NL';
        claimList[0].WC_Product_Service_Policy__c=psp[0].Id;
        claimList[0].WC_Associated_Product_Group_id__c = apg[0].Id;
        claimList[0].WC_Repair_Completed_date__c = date.newInstance(2024,8,15);
        claimList[0].WC_Voucher_Identification__c = 'CNMEXS3445';
        claimList[0].wc_status__c = 'To be Reviewed';
        claimList[0].WC_Dealer_Ship_To_Identification__c=null;
        claimList[0].WC_Consumer_Name__c=null;
        claimList[0].WC_Claim_Type__c ='CT90'; 
        claimList[0].WC_Stock_Repair__c='SR04';
        claimList[0].WC_Purchase_Date__c = system.Today();
        claimList[0].WC_Repair_Completed_date__c = system.Today();
        claimList[0].WC_ClaimType__c = 'R';
        claimList[0].WC_Quantity__c = 0;
        claimList[0].WC_Refusal_Count__c = 10;
        claimList[0].WC_Claimer_Config_Setting__c = claimerConfig.Id;
        claimList[0].WC_Internal_Claimer_Acc__c = getClaimerAcc[0].Id;
        claimList[0].WC_Associated_Product_Group_Vendor__c = apg[0].Id;
        claimList[0].WC_Batch_Identification__c='123WQWS';
        claimList[0].WC_Product_Model__c=md[0].Id;
        claimList[0].WC_Exchange_by_Product__c = md[1].Id;
        claimList[0].WC_Invalid_Extended_Warranty_Details__c = true;
        claimList[0].WC_Consumer_District__c='NY';
        claimList[0].WC_Consumer_Region__c='NY';
        claimList[0].WC_Description__c='NY';
        claimList[0].WC_Consumer_Country__c='US';
        claimList[0].WC_Consumer_EmailAddr__c='NYTest@gmail.com';
        claimList[0].WC_Consumer_Phone_Number__c='9999999999';
        claimList[0].WC_Consumer_Zip_Code__c='2340';
        claimList[0].WC_Exchange_Product_to_consumer__c=true;
        claimList[0].WC_Symptom__c='A1';
        claimList[0].WC_Condition__c='A2';
        claimList[0].WC_Section__c='A3';
        claimList[0].WC_Defect__c='A4';
        claimList[0].WC_Repair__c='A5';
        insert claimList;
        
        List<WC_IRIS_Codes__c> codes = new List<WC_IRIS_Codes__c>();
        for(Integer i=0; i<5; i++){
            WC_IRIS_Codes__c rec = new WC_IRIS_Codes__c();
            rec.WC_Code__c='A'+i+1;
            rec.WC_Code_Description__c ='AA Des';
            rec.WC_Code_Type__c='Condition Code';
            rec.WC_Comments__c = 'AA Comments';
            rec.WC_Category__c = 'AA Categorgy';
            rec.WC_Unique_Identifier__c ='1'+i;
            rec.WC_Language__c='en';
            codes.add(rec);
        }
        insert codes;
        
    }
    
       @isTest static void getIRISCodeResultLWCTest(){
       user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
       System.runAs(testuser){
        Test.StartTest();
        WC_Claim__c rec = [select Id from WC_Claim__c Limit 1];
        System.assertEquals(rec!=null, true);
        WC_CommunityUtility.getIRISCodeResultLWC(rec.Id);
        WC_CommunityUtility.getIRISCode();
        WC_CommunityUtility.getNews();
        WC_CommunityUtility.getLabelUtility('WC_Claim__c','WC_ClaimType__c');
           WC_CommunityUtility.getPicklistTranslations('WC_News__c','WC_Section_Names__c',new List<String>{'Counts','Business Partner'});
        Test.StopTest();
        }
    }


}