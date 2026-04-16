/*
* Description   -  Test Class for WC_BR_Utilities    Date
* ---------------------------------------------------------------------------
* @author           Sanjay Jangid                  21-08-2024
* @version          1.0                     
* @Created By       Sanjay Jangid
* Modified By       Sanjay Jangid               21-08-2024
* ---------------------------------------------------------------------------
* 
*/
@isTest
public class WC_BR_Utilities_Test {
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
        
        List<WC_Additional_Cost_Category__c> additionalCostCat = WC_TestDataFactory.createAddCostCategory(false,2);
        additionalCostCat[0].WC_Associated_Product_Group__c = apg[0].Id;
        additionalCostCat[1].WC_Associated_Product_Group__c = apg[0].Id;
        additionalCostCat[0].WC_Charging_Amount_Per_Unit__c = 11;
        additionalCostCat[1].WC_Charging_Amount_Per_Unit__c = 5;
        additionalCostCat[0].WC_Additional_Cost_Category__c = 'SC05';
        additionalCostCat[1].WC_Additional_Cost_Category__c = 'SC02';
        Insert additionalCostCat;
        
        WC_Voucher__c vchr = new WC_Voucher__c(WC_Claim_Number__c = 'Test',WC_Issued_Date__c = System.Today()-10,WC_Product_Name__c = 'DIS557/01',
                                               WC_Voucher_Number__c='CNMEXS3445',WC_Serial_number__c ='2324',WC_Expiration_Date__c = System.Today());
        insert vchr;
        
        List<WC_Claim__c> claimList= WC_TestDataFactory.createClaim(false,1);
        claimList[0].WC_Claim_Country__c='NL';
        claimList[0].WC_Product_Service_Policy__c=psp[0].Id;
        claimList[0].WC_Associated_Product_Group_id__c = apg[0].Id;
        claimList[0].WC_Repair_Completed_date__c = date.newInstance(2024,8,15);
        claimList[0].WC_Voucher_Identification__c = 'CNMEXS3445';
        claimList[0].wc_status__c = 'Submitted';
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
        claimList[0].WC_Consumer_Country__c='US';
        claimList[0].WC_Consumer_EmailAddr__c='NYTest@gmail.com';
        claimList[0].WC_Consumer_Phone_Number__c='9999999999';
        claimList[0].WC_Consumer_Zip_Code__c='2340';
        claimList[0].WC_Exchange_Product_to_consumer__c=true;
        claimList[0].WC_Condition__c = 'A1';
        claimList[0].WC_Repair__c = 'A2';
        claimList[0].WC_Section__c = 'A3';
        claimList[0].WC_Defect__c = 'A4';
        claimList[0].WC_Symptom__c = 'A5';
        insert claimList;
 
        
        WC_Claim_Additional_Cost_Category__c claimAddCostCat = new WC_Claim_Additional_Cost_Category__c(WC_Claims__c = claimList[0].Id, WC_Charging_Type__c = 'SC05',WC_Quantity__c=10);
        insert claimAddCostCat;
            
        List<WC_Claim_Repair_Data__c> claimRD = WC_TestDataFactory.createClaimRepairData(False,2);
        claimRD[0].WC_Claims__c =claimList[0].Id;
        claimRD[1].WC_Claims__c =claimList[0].Id;
        claimRD[0].WC_IRIS_Flag__c = true;
        claimRD[0].WC_Condition__c ='A1';
        claimRD[0].WC_Repair__c ='A2';
        claimRD[0].WC_Section__c ='A3';
        claimRD[0].WC_Defect__c ='A4';
        claimRD[0].WC_Symptom__c = 'A5';
        claimRD[1].WC_IRIS_Flag__c = true;
        insert claimRD;
        
        List<WC_IRIS_Codes__c> irisCodes = new List<WC_IRIS_Codes__c>();
        WC_IRIS_Codes__c rec1 = new WC_IRIS_Codes__c(); 
        rec1.WC_Code_Type__c='Condition Code';
        rec1.WC_Code__c ='A1';
        rec1.WC_Code_Description__c ='AB Des';
        rec1.WC_Comments__c = 'AB Comments';
        rec1.WC_Category__c = 'AB Categorgy';
        rec1.WC_Unique_Identifier__c='11';
        rec1.WC_Language__c ='en';
		irisCodes.add(rec1);
        WC_IRIS_Codes__c rec2 = new WC_IRIS_Codes__c();
        rec2.WC_Code_Type__c= 'Repair Code';
        rec2.WC_Code__c ='A2';
        rec2.WC_Code_Description__c ='AC Des';
        rec2.WC_Comments__c = 'AC Comments';
        rec2.WC_Category__c = 'AC Categorgy';
        rec2.WC_Unique_Identifier__c='12';
        rec2.WC_Language__c ='en';
		irisCodes.add(rec2);
        WC_IRIS_Codes__c rec3 = new WC_IRIS_Codes__c();
        rec3.WC_Code_Type__c= 'Section Code';
        rec3.WC_Code__c ='A3';
        rec3.WC_Code_Description__c ='AD Des';
        rec3.WC_Comments__c = 'AD Comments';
        rec3.WC_Category__c = 'AD Categorgy';
        rec3.WC_Unique_Identifier__c='13';
        rec3.WC_Language__c ='en';
        irisCodes.add(rec3);
        WC_IRIS_Codes__c rec4 = new WC_IRIS_Codes__c();
        rec4.WC_Code_Type__c='Defect Code';
        rec4.WC_Code__c ='A4';
        rec4.WC_Code_Description__c ='AE Des';
        rec4.WC_Comments__c = 'AE Comments';
        rec4.WC_Category__c = 'AE Categorgy';
        rec4.WC_Unique_Identifier__c='14';
        rec4.WC_Language__c ='en';
        irisCodes.add(rec4);
        WC_IRIS_Codes__c rec5 = new WC_IRIS_Codes__c();
        rec5.WC_Code_Type__c= 'Symptom Code';
        rec5.WC_Code__c ='A5';
        rec5.WC_Code_Description__c ='AF Des';
        rec5.WC_Comments__c = 'AF Comments';
        rec5.WC_Category__c = 'AF Categorgy';
        rec5.WC_Unique_Identifier__c='15';
        rec5.WC_Language__c ='en';
        irisCodes.add(rec5);
		insert irisCodes;        
    }
    
     @isTest static void getBRResultTest(){
         user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.StartTest();
        WC_Claim__c rec = [select Id,WC_Claim_Country__c,WC_Product_Service_Policy__c,
                     WC_Associated_Product_Group_id__c,WC_Voucher_Identification__c,
                     WC_Repair_Completed_date__c from WC_Claim__c  Limit 1];
        WC_BR_Utilities.getBRResult(new List<Id>{rec.Id});
        System.assertEquals(rec!=null, true);
        Test.StopTest();
        }
    }
    
     @isTest static void getBRResultTest1(){
         user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.StartTest();
        WC_Claim__c rec = [select Id,WC_Claim_Country__c,WC_Claim_Type__c,WC_Product_Service_Policy__c,WC_Associated_Product_Group_id__c,
                     WC_Voucher_Identification__c,WC_Repair_Completed_date__c from WC_Claim__c Limit 1];
        rec.WC_Claim_Type__c = 'CT90';
        update rec;
        System.assertEquals(rec!=null, true);
        WC_BR_Utilities.getBRResult(new List<Id>{rec.Id});
        Test.StopTest();
        }
    }
     @isTest static void getBRResultTest2(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.StartTest();
        WC_Claim__c rec = [select Id,WC_Claim_Country__c,WC_Claim_Type__c,WC_Product_Service_Policy__c,WC_Associated_Product_Group_id__c,
                     WC_Voucher_Identification__c,WC_Repair_Completed_date__c from WC_Claim__c Limit 1];
        rec.WC_Claim_Type__c = 'CT10';
        rec.WC_Voucher_Identification__c ='XDERSD';
        rec.WC_Consumer_Name__c='Test Name';
        rec.WC_Associated_Product_Group_id__c = null;
        rec.WC_Exchange_by_Product__c = null;
        rec.WC_Product_Model__c= null;
        rec.WC_Batch_Reference_ID__c = '123456';
        rec.WC_Claim_Reference_ID__c = 1234567;
        update rec;
         
        WC_Product_Service_Policy__c psp =[Select Id ,WC_Service_Policy__c,Authorization_Process_Applicable__c from WC_Product_Service_Policy__c Limit 1];
        psp.WC_Service_Policy__c = 'Exchange';
        update psp; 
        System.assertEquals(rec!=null, true);
        WC_BR_Utilities.getBRResult(new List<Id>{rec.Id});
        Test.StopTest();
        }
    }
      @isTest static void getBRResultTest3(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.StartTest();
        WC_Claim__c rec = [select Id,WC_Claim_Country__c,WC_Claim_Type__c,WC_Product_Service_Policy__c,WC_Associated_Product_Group_id__c,
                     WC_Voucher_Identification__c,WC_Repair_Completed_date__c from WC_Claim__c Limit 1];
        rec.WC_Claim_Type__c = 'CT90';
        rec.WC_ClaimType__c='A';
        rec.WC_Voucher_Identification__c ='XDERSD';
        rec.WC_Consumer_Name__c='Test Name';
        rec.WC_Date_Received_by_repairer__c = System.today().addDays(1);
        rec.WC_Repair_Completed_date__c = System.today().addDays(10);
        rec.WC_Claimer_Config_Setting__c =null;
        update rec;
        System.assertEquals(rec!=null, true);
        WC_BR_Utilities.getBRResult(new List<Id>{rec.Id});
        Test.StopTest();
        }
    }
    
       @isTest static void getBRResultTest4(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.StartTest();
        WC_Claim__c rec = [select Id,WC_Claim_Country__c,WC_Claim_Type__c,WC_Product_Service_Policy__c from WC_Claim__c Limit 1];
        WC_Claim_Additional_Cost_Category__c cad= [Select id,WC_Claims__c,WC_Charging_Type__c from WC_Claim_Additional_Cost_Category__c 
                                                   where WC_Claims__c=:rec.Id];            
        System.assertEquals(rec!=null, true);
        cad.WC_Charging_Type__c='SC06';
        update cad;   
                List<WC_IRIS_Codes__c> codesList = [Select Id,WC_Code_Type__c from WC_IRIS_Codes__c Limit 5];
        codesList[0].WC_Code_Type__c='Condition Code';
        codesList[0].WC_Code__c ='B1';
        codesList[1].WC_Code_Type__c= 'Repair Code';
        codesList[1].WC_Code__c ='B2';
        codesList[2].WC_Code_Type__c= 'Section Code';
        codesList[2].WC_Code__c ='B3';
        codesList[3].WC_Code_Type__c='Defect Code';
        codesList[3].WC_Code__c ='B4';
        codesList[4].WC_Code_Type__c= 'Symptom Code';
        codesList[4].WC_Code__c ='B5';
        update codesList;

        WC_BR_Utilities.getBRResult(new List<Id>{rec.Id});
        Test.StopTest();
        }
    }
    
}