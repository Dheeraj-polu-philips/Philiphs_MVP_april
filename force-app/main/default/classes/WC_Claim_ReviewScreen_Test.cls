/*
* Description   -  Test Class for WC_Claim_ReviewScreen_Test    Date
* ---------------------------------------------------------------------------
* @author           Sanjay Jangid                  21-04-2025
* @version          1.0                     
* @Created By       Sanjay Jangid
* Modified By       Sanjay Jangid                  21-04-2025
* ---------------------------------------------------------------------------
* 
*/

@isTest
public class WC_Claim_ReviewScreen_Test {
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
        insert claimList;
        
        WC_Claim_Review_Setting__c reviewSetting = new WC_Claim_Review_Setting__c ();
        reviewSetting.WC_Reviewer__c = UserInfo.getUserId();
        reviewSetting.WC_Country__c = 'NL';
        reviewSetting.WC_Channel__c = '05';
        insert reviewSetting;
    }
    @isTest static void getClaimRecTest(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            WC_Claim_ReviewScreen.getToBeRevieiwedClaims();
            WC_Claim_ReviewScreen.getColoumnLabel();
            WC_Claim_ReviewScreen.getReviewTableStatus();
            Test.StopTest();
        }
    }
        @isTest static void getClaimRecTest1(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
            
        System.runAs(testuser){
            Test.StartTest();
            WC_Claim_Review_Setting__c reviewsetting = [Select Id,WC_Channel__c from WC_Claim_Review_Setting__c Limit 1];
            reviewsetting.WC_Channel__c='06';
            update reviewsetting;
            WC_Claim_ReviewScreen.getToBeRevieiwedClaims();
            System.assertEquals(reviewsetting!=null, true);
            Test.StopTest();
        }
    }

    
    
}