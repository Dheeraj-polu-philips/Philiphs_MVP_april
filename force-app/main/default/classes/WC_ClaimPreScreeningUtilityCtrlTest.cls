@isTest(SeeAllData=false)
public class WC_ClaimPreScreeningUtilityCtrlTest {
    static wc_Claim__c objClaim;
     static wc_Claim__c objClaim1;
    static WC_Additional_Cost_Category__c objAddCC;
    static WC_Product_Service_Policy__c objPSP;
    static WC_Associated_Product_Group__c objAPG;
    static Account consumerAcc;
    static String strCoun = 'DE';
    static String strEmail = 'abc@xyz.com';
    static String strPDSN = '22102024';
    static String strSC1 = 'SP0001';
    static String strSC2 = 'SP0002';
    
   // @TestSetup
    static void testSetupData() {
        // Create a WC_Product_Service_Policy__c
        objPSP=WC_TestDataFactory.createProductServicePolicy(true,1)[0];
        // Create a WC_Additional_Cost_Category__c
        objAddCC=WC_TestDataFactory.createAddCostCategory(true,1)[0];
        // Create a Associated Product group
        objAPG=WC_TestDataFactory.createAssociateProdGrp(true,1)[0];       
        // Create a Claim
        objClaim=WC_TestDataFactory.createClaim(false, 1)[0];
        objClaim.WC_Internal_Claimer_Acc__c = objClaim.Account__c;
        objClaim.WC_ClaimType__c = 'R';
        insert objClaim;
        objClaim1=[select id from WC_Claim__c limit 1];
        
    }

    @isTest
    static void testMethod1() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            testSetupData();
            B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
            if(mycs == null) { 
                mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
                mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
                mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
                mycs.B2C_URL__c= 'https://philips.dev.janraincapture.com/entity.find?type_name=user';
                insert mycs;
            } 
            Test.startTest();
            List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
            lstClaim =[Select id,Account__c,WC_Associated_Product_Group_id__c,WC_Claim_Class__c,WC_Claim_Origin_Country_Code__c,WC_Claim_Country__c,WC_Consumer__c,WC_Consumer_Country__c,
                        WC_Consumer_EmailAddr__c,WC_Credit_Domain__c,CurrencyISOCode,WC_Date_Received_From_Consumer__c,WC_Derived_Purchase_Date__c,WC_ClaimType__c,WC_Exchange_by_Product__c,
                        WC_Exchange_Domain__c,WC_Extended_Warranty_Date__c,WC_Dealer_Ship_To_Identification__c,WC_Has_Extended_Warranty__c,WC_productDataSerialNumber__c,WC_Product_Model__c,
                        WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Associated_Product_Group_Vendor__c,WC_Internal_Claimer_Acc__c,WC_Claim_Origin__c,
                        WC_Purchase_Date__c,WC_Reimbursement_Domain__c,WC_Return_Domain__c,wc_Status__c,WC_Total_Credit_Amount_Cur__c,wc_With_Return__c,
                        WC_Product_Model__r.WC_Product_Group__c,WC_Extended_Warranty_Identification__c,WC_ConfigSetting_Vendor__c,
                        WC_Claimer_Config_Setting__c from wc_Claim__c limit 1];
            if(lstClaim.size()>0){
                lstClaim[0].wc_ClaimType__c='R';
                lstClaim[0].wc_With_Return__c=True;
                lstClaim[0].WC_Claim_Origin__c='EXCEL';
                lstClaim[0].WC_Consumer_Country__c=strCoun;
                lstClaim[0].WC_Consumer_EmailAddr__c= strEmail;
                lstClaim[0].WC_productDataSerialNumber__c=strPDSN;
                lstClaim[0].WC_Q_R_Symptom_Coding_Id__c=null;
                lstClaim[0].WC_Symptom_Code_1__c=strSC1;
                lstClaim[0].WC_Symptom_Code_2__c=strSC1;
                lstClaim[0].WC_Symptom_Code_3__c=strSC2;
                lstClaim[0].WC_Product_Model__c=objPSP.WC_Master_Product__c;
                lstClaim[0].WC_Has_Extended_Warranty__c=True;
                lstClaim[0].WC_Extended_Warranty_Date__c=System.Today()+2;
                lstClaim[0].WC_Date_Received_From_Consumer__c=System.Today()-30;
                lstClaim[0].WC_Associated_Product_Group_Vendor__c=objAPG.id;
                WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(lstClaim);
                wc_Claim__c objClaimNew=new wc_Claim__c();
                WC_ClaimPreScreeningUtilityCtrl.createClaimReimbursementRecord(objClaimNew,'EUR');
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testMethod2() {
        user testuser2=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser2){
            testSetupData();
            Test.startTest();
            List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
            lstClaim =[Select id,Account__c,WC_Associated_Product_Group_id__c,WC_Claim_Class__c,WC_Claim_Origin_Country_Code__c,WC_Claim_Country__c,WC_Consumer__c,WC_Consumer_Country__c,
                        WC_Consumer_EmailAddr__c,WC_Credit_Domain__c,CurrencyISOCode,WC_Date_Received_From_Consumer__c,WC_Derived_Purchase_Date__c,WC_ClaimType__c,WC_Exchange_by_Product__c,
                        WC_Exchange_Domain__c,WC_Extended_Warranty_Date__c,WC_Dealer_Ship_To_Identification__c,WC_Has_Extended_Warranty__c,WC_productDataSerialNumber__c,WC_Product_Model__c,
                        WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Associated_Product_Group_Vendor__c,WC_Internal_Claimer_Acc__c,WC_Selling_Dealer_Ship_To_Country__c,
                        WC_Purchase_Date__c,WC_Reimbursement_Domain__c,WC_Return_Domain__c,wc_Status__c,WC_Total_Credit_Amount_Cur__c,wc_With_Return__c,
                        WC_Extended_Warranty_Identification__c,WC_ConfigSetting_Vendor__c,WC_Claim_Origin__c,WC_Claimer_Config_Setting__c from wc_Claim__c limit 1];
            if(lstClaim.size()>0){
                lstClaim[0].wc_ClaimType__c='R';
                lstClaim[0].wc_With_Return__c=True;
                //lstClaim[0].WC_Consumer_Country__c=strCoun;
                lstClaim[0].WC_Consumer_EmailAddr__c=strEmail;
                lstClaim[0].WC_productDataSerialNumber__c=strPDSN;
                lstClaim[0].WC_Q_R_Symptom_Coding_Id__c=null;
                lstClaim[0].WC_Symptom_Code_1__c=strSC1;
                lstClaim[0].WC_Symptom_Code_2__c=strSC1;
                lstClaim[0].WC_Symptom_Code_3__c=strSC2;
                lstClaim[0].WC_Dealer_Ship_To_Identification__c=null;
                //lstClaim[0].WC_Has_Extended_Warranty__c=True;
                //lstClaim[0].WC_Extended_Warranty_Date__c=System.Today()+2;
                lstClaim[0].WC_Date_Received_From_Consumer__c=System.Today()-30;
                lstClaim[0].WC_Purchase_Date__c=System.Today()-60;
                lstClaim[0].WC_Derived_Purchase_Date__c=System.Today()-55;
                WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(lstClaim);
                WC_ClaimPreScreeningUtilityCtrl.createClaimReimbursementRecord(lstClaim[0],'EUR');
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testMethod3() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            testSetupData();
            Test.startTest();
            Q_R_Symptom_Coding__c objQRSC = new Q_R_Symptom_Coding__c();
            objQRSC.Next_Action__c='Safety Escalation';
            insert objQRSC;
            List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
            lstClaim =[Select id,Account__c,WC_Associated_Product_Group_id__c,WC_Claim_Class__c,WC_Claim_Origin_Country_Code__c,WC_Claim_Country__c,WC_Consumer__c,WC_Consumer_Country__c,
                        WC_Consumer_EmailAddr__c,WC_Credit_Domain__c,CurrencyISOCode,WC_Date_Received_From_Consumer__c,WC_Derived_Purchase_Date__c,WC_ClaimType__c,WC_Exchange_by_Product__c,
                        WC_Exchange_Domain__c,WC_Extended_Warranty_Date__c,WC_Dealer_Ship_To_Identification__c,WC_Has_Extended_Warranty__c,WC_productDataSerialNumber__c,WC_Product_Model__c,
                        WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Associated_Product_Group_Vendor__c,WC_Internal_Claimer_Acc__c,WC_Selling_Dealer_Ship_To_Country__c,
                        WC_Purchase_Date__c,WC_Reimbursement_Domain__c,WC_Return_Domain__c,wc_Status__c,WC_Total_Credit_Amount_Cur__c,wc_With_Return__c,WC_Product_Model__r.WC_Product_Group__c,
                        WC_Extended_Warranty_Identification__c,WC_ConfigSetting_Vendor__c,WC_Claim_Origin__c,WC_Claimer_Config_Setting__c from wc_Claim__c  limit 1];
            if(lstClaim.size()>0){
                lstClaim[0].wc_With_Return__c=True;
                lstClaim[0].WC_Consumer_Country__c=strCoun;
                lstClaim[0].WC_Consumer_EmailAddr__c=strEmail;
                lstClaim[0].WC_productDataSerialNumber__c=strPDSN;
                lstClaim[0].WC_Q_R_Symptom_Coding_Id__c=null;
                lstClaim[0].WC_Symptom_Code_1__c=strSC1;
                lstClaim[0].WC_Symptom_Code_2__c=strSC1;
                lstClaim[0].WC_Symptom_Code_3__c=strSC2;
                lstClaim[0].WC_Dealer_Ship_To_Identification__c=null;
                lstClaim[0].WC_Q_R_Symptom_Coding_Id__c=objQRSC.id;
                WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(lstClaim);
                List<WC_Associated_Product_Group__c> lstAPG=new List<WC_Associated_Product_Group__c>([Select id,WC_Credit_Percent_for_Exchange__c,Name,WC_Claimer_Account__c,
                                                       WC_Claimer_Class__r.WC_Claimer_Class_Code__c,
                                                       WC_Product_Group_Country__r.WC_Additional_Warranty__c,WC_Product_Group_Country__r.WC_Leniency_Period__c,
                                                       WC_Product_Group_Country__r.WC_Pipeline_months__c,WC_Product_Group_Country__r.WC_Warranty_Period_Months__c
                                                       from WC_Associated_Product_Group__c limit 1]);
                WC_ClaimPreScreeningUtilityCtrl.getAssociatedProductGroup('IN',lstClaim[0].Account__c,lstClaim[0].WC_Claim_Class__c,lstClaim[0].WC_Product_Model__r.WC_Product_Group__c);
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testMethod4() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            testSetupData();
            Test.startTest();
            List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
            lstClaim =[Select id,Account__c,WC_Associated_Product_Group_id__c,WC_Claim_Class__c,WC_Claim_Origin_Country_Code__c,WC_Claim_Country__c,WC_Consumer__c,WC_Consumer_Country__c,
                        WC_Consumer_EmailAddr__c,WC_Credit_Domain__c,CurrencyISOCode,WC_Date_Received_From_Consumer__c,WC_Derived_Purchase_Date__c,
                        WC_Exchange_Domain__c,WC_Extended_Warranty_Date__c,WC_Dealer_Ship_To_Identification__c,WC_Has_Extended_Warranty__c,WC_productDataSerialNumber__c,WC_Product_Model__c,
                        WC_Product_Model__r.WC_Product_Group__c,WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Associated_Product_Group_Vendor__c,WC_Internal_Claimer_Acc__c,
                        WC_Purchase_Date__c,WC_Reimbursement_Domain__c,WC_Return_Domain__c,wc_Status__c,WC_Total_Credit_Amount_Cur__c,wc_With_Return__c from wc_Claim__c limit 1];
            if(lstClaim.size()>0){
                lstClaim[0].WC_Internal_Claimer_Acc__c=null;
                WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(lstClaim);
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testMethod5() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            testSetupData();
            Test.startTest();
            List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
            lstClaim =[Select id,Account__c,WC_Associated_Product_Group_id__c,WC_Claim_Class__c,WC_Claim_Origin_Country_Code__c,WC_Claim_Country__c,WC_Consumer__c,WC_Consumer_Country__c,
                        WC_Consumer_EmailAddr__c,WC_Credit_Domain__c,CurrencyISOCode,WC_Date_Received_From_Consumer__c,WC_Derived_Purchase_Date__c,
                        WC_Exchange_Domain__c,WC_Extended_Warranty_Date__c,WC_Dealer_Ship_To_Identification__c,WC_Has_Extended_Warranty__c,WC_productDataSerialNumber__c,WC_Product_Model__c,
                        WC_Product_Model__r.WC_Product_Group__c,WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Associated_Product_Group_Vendor__c,WC_Internal_Claimer_Acc__c,
                        WC_Purchase_Date__c,WC_Reimbursement_Domain__c,WC_Return_Domain__c,wc_Status__c,WC_Total_Credit_Amount_Cur__c,wc_With_Return__c from wc_Claim__c limit 1];
            if(lstClaim.size()>0){
                lstClaim[0].Account__c=null;
                WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(lstClaim);
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testMethod6() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            testSetupData();
            Test.startTest();
            List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
            lstClaim =[Select id,Account__c,WC_Associated_Product_Group_id__c,WC_Claim_Class__c,WC_Claim_Origin_Country_Code__c,WC_Claim_Country__c,WC_Consumer__c,WC_Consumer_Country__c,
                        WC_Consumer_EmailAddr__c,WC_Credit_Domain__c,CurrencyISOCode,WC_Date_Received_From_Consumer__c,WC_Derived_Purchase_Date__c,
                        WC_Exchange_Domain__c,WC_Extended_Warranty_Date__c,WC_Dealer_Ship_To_Identification__c,WC_Has_Extended_Warranty__c,WC_productDataSerialNumber__c,WC_Product_Model__c,
                        WC_Product_Model__r.WC_Product_Group__c,WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Associated_Product_Group_Vendor__c,WC_Internal_Claimer_Acc__c,
                        WC_Purchase_Date__c,WC_Reimbursement_Domain__c,WC_Return_Domain__c,wc_Status__c,WC_Total_Credit_Amount_Cur__c,wc_With_Return__c from wc_Claim__c limit 1];
            if(lstClaim.size()>0){
                lstClaim[0].WC_ClaimType__c='E';
                lstClaim[0].WC_Dealer_Ship_To_Identification__c=null;
                WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(lstClaim);
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testMethod7() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            testSetupData();
            Test.startTest();
            List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
            lstClaim =[Select id,Account__c,WC_Associated_Product_Group_id__c,WC_Claim_Class__c,WC_Claim_Origin_Country_Code__c,WC_Claim_Country__c,WC_Consumer__c,WC_Consumer_Country__c,
                        WC_Consumer_EmailAddr__c,WC_Credit_Domain__c,CurrencyISOCode,WC_Date_Received_From_Consumer__c,WC_Derived_Purchase_Date__c,
                        WC_Exchange_Domain__c,WC_Extended_Warranty_Date__c,WC_Dealer_Ship_To_Identification__c,WC_Has_Extended_Warranty__c,WC_productDataSerialNumber__c,WC_Product_Model__c,
                        WC_Product_Model__r.WC_Product_Group__c,WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Associated_Product_Group_Vendor__c,WC_Internal_Claimer_Acc__c,
                        WC_Purchase_Date__c,WC_Reimbursement_Domain__c,WC_Return_Domain__c,wc_Status__c,WC_Total_Credit_Amount_Cur__c,wc_With_Return__c from wc_Claim__c limit 1];
            if(lstClaim.size()>0){
                lstClaim[0].WC_ClaimType__c='E';
                lstClaim[0].WC_Exchange_by_Product__c=null;
                WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(lstClaim);
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testMethod8() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            testSetupData();
            Test.startTest();
            List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
            lstClaim =[Select id,Account__c,WC_Associated_Product_Group_id__c,WC_Claim_Class__c,WC_Claim_Origin_Country_Code__c,WC_Claim_Country__c,WC_Consumer__c,WC_Consumer_Country__c,
                        WC_Consumer_EmailAddr__c,WC_Credit_Domain__c,CurrencyISOCode,WC_Date_Received_From_Consumer__c,WC_Derived_Purchase_Date__c,
                        WC_Exchange_Domain__c,WC_Extended_Warranty_Date__c,WC_Dealer_Ship_To_Identification__c,WC_Has_Extended_Warranty__c,WC_productDataSerialNumber__c,WC_Product_Model__c,
                        WC_Product_Model__r.WC_Product_Group__c,WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Associated_Product_Group_Vendor__c,WC_Internal_Claimer_Acc__c,
                        WC_Purchase_Date__c,WC_Reimbursement_Domain__c,WC_Return_Domain__c,wc_Status__c,WC_Total_Credit_Amount_Cur__c,wc_With_Return__c from wc_Claim__c limit 1];
            if(lstClaim.size()>0){
                lstClaim[0].WC_ClaimType__c='R';
                lstClaim[0].WC_Product_Model__c=null;
                WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(lstClaim);
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testMethod9() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            testSetupData();
            Test.startTest();
            List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
            lstClaim =[Select id,Account__c,WC_Associated_Product_Group_id__c,WC_Claim_Class__c,WC_Claim_Origin_Country_Code__c,WC_Claim_Country__c,WC_Consumer__c,WC_Consumer_Country__c,
                        WC_Consumer_EmailAddr__c,WC_Credit_Domain__c,CurrencyISOCode,WC_Date_Received_From_Consumer__c,WC_Derived_Purchase_Date__c,
                        WC_Exchange_Domain__c,WC_Extended_Warranty_Date__c,WC_Dealer_Ship_To_Identification__c,WC_Has_Extended_Warranty__c,WC_productDataSerialNumber__c,WC_Product_Model__c,
                        WC_Product_Model__r.WC_Product_Group__c,WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Associated_Product_Group_Vendor__c,WC_Internal_Claimer_Acc__c,
                        WC_Purchase_Date__c,WC_Reimbursement_Domain__c,WC_Return_Domain__c,wc_Status__c,WC_Total_Credit_Amount_Cur__c,wc_With_Return__c from wc_Claim__c limit 1];
            if(lstClaim.size()>0){
                lstClaim[0].WC_ClaimType__c='R';
                lstClaim[0].WC_Exchange_by_Product__c=null;
                WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(lstClaim);
            }
            Test.stopTest();
        }
    }
         @isTest static void getClaim11(){
       
              user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
             testSetupData();
          WC_Claim__c claim1 = [select id, WC_ACC_Rule__c,WC_ASE_Rule__c,WC_ASR_Rule__c,WC_AUT_Rule__c,WC_AYS_Claim_Status__c,
                                WC_Authorization_Type__c,WC_BLK_Rule__c,WC_CCA_Rule__c,WC_CCL_Rule__c,WC_CLA_Rule__c,WC_CLD_Rule__c,
                                WC_CLR_Rule__c,WC_CON_Rule__c,WC_CQE_Rule__c,WC_CSX_Rule__c,WC_CTR_Rule__c,WC_ClaimType__c,WC_Claim_Class__c,
                                WC_Claim_Details_Indicator__c,WC_Claim_Origin__c,WC_Claim_Result__c,WC_Claim_Type__c,WC_Credit_Order_Status__c,
                                WC_DAT_Rule__c,WC_DCC_Rule__c,
                                      WC_DCD_Rule__c,WC_DEF_Rule__c,WC_EBM_Rule__c,WC_EXN_Rule__c,WC_Exchange_Reasons__c,
                                WC_FOC_Order_Status__c,
                                      WC_ICC_Rule__c,WC_Interim_Status__c,WC_MCC_Rule__c,WC_MNI_Rule__c,WC_MNR_Rule__c,WC_OWA_Rule__c,
                                WC_PRI_Rule__c,
                                      WC_Package_Type__c,WC_RDA_Rule__c,WC_RIW_Order_Status__c,WC_RPC_Rule__c,WC_Ref_Claim_Status__c,
                                WC_Repair_Location__c,
                                      WC_Repair_Type__c,WC_Reporting_organization__c,WC_Return_Shipment_Type__c,WC_SEC_Rule__c,
                                WC_SNP_Rule__c,WC_SPM_Rule__c,
                                      WC_SPQ_Rule__c,WC_Shipment__c,WC_Status__c,WC_Stock_Repair__c,WC_TCC_Rule__c,
                                WC_Type_of_Packaging__c,WC_Unit_of_measure__c,
                                      WC_VOC_Rule__c,WC_VOU_Rule__c,WC_VOV_Rule__c,WC_VOX_Rule__c,WC_Warranty_Code__c,
                                WC_Way_of_Sending__c,WC_XPU_Rule__c,
                                      WCClaim_Additional_Cost_Category_Charges__c,Account__c,FCP__c,SO_Request_sent_to_SAP__c,
                                Total_Amount_CoNQ_EUR_del__c,
                                      WC_12_CN_Number__c,WC_Article_Group_Code__c,WC_AssetUsageValue__c,WC_Associated_Product_Group_id__c,
                                WC_Availability_Date__c,
                                      WC_Availability_Quantity__c,WC_Batch_Identification__c,WC_Batch_Number__c,WC_Batch_Reference_ID__c,
                                WC_Business_Group_Code__c,
                                      WC_Business_Unit_Code__c,WC_CalloutError__c,WC_Case__c,WC_Claim_Country__c,WC_Claim_Id__c,
                                WC_Claim_Origin_Country_Code__c,
                                      WC_Claim_Rejection_reason__c,WC_Claim_Reviewer__c,WC_Claim_number__c,WC_Claimant_Address__c,
                                      WC_Claimed_Product_Pickup__c,WC_Claimer_Class_Code__c,WC_Condition__c,WC_Consumer_Address2__c,
                                WC_Consumer_Address__c,
                                      WC_Consumer_City__c,WC_Consumer_Country__c,WC_Consumer_District__c,WC_Consumer_EmailAddr__c,
                                WC_Consumer_Name__c,WC_Consumer_Phone_Number__c,WC_Consumer_Refund_Amount__c,WC_Consumer_Refund__c,
                                WC_Consumer_Region__c,WC_Consumer_Zip_Code__c,WC_Consumer__c,
                                      WC_Credit_Billing_Number__c,WC_Credit_Domain__c,WC_Credit_Order_Date__c,WC_Credit_Order_Number__c,
                                WC_Credit_Status_DateTime__c,
                                      WC_Customer_Material_Number__c,WC_Date_Received_From_Consumer__c,WC_Date_Received_by_repairer__c,
                                WC_Dealer_Seller_To_Identification__c,
                                      WC_Dealer_Ship_To_Identification__c,WC_Dealer_Sold_To_Identification__c,WC_Dealer_Sold_To_Name__c,
                                WC_Dealer_Sold_To_Zip_Code__c,
                                      WC_Dealer_Sold_to_Address2__c,WC_Dealer_Sold_to_Address__c,WC_Dealer_Sold_to_City__c,
                                WC_Dealer_Sold_to_Country__c,WC_Dealer_Sold_to_Town__c,
                                      WC_Defect__c,WC_Derived_Purchase_Date__c,WC_Description__c,WC_Device_fault_Confirmation__c,
                                WC_Eligible_for_RIW__c,WC_Exchange_Domain__c,
                                      WC_Exchange_Product_to_consumer__c,WC_Exchange_by_Product__c,WC_Exchange_by_model__c,
                                WC_Exchange_production_number__c,WC_Extended_Codes__c,
                                      WC_Extended_Condition_Codes__c,WC_Extended_Warranty_Date__c,WC_Extended_Warranty_Identification__c,
                                WC_FCP_Plus_Price__c,WC_FCR_Relevant__c
                                      ,WC_FOC_Actual_Delivery_Date__c,WC_FOC_Carrier_Country__c,WC_FOC_Carrier_Name__c,WC_FOC_Delivery_Date__c,
                                WC_FOC_Document_Number__c,
                                      WC_FOC_Order_Date__c,WC_FOC_Order_Number__c,WC_FOC_Requested_Delivery_Date__c,WC_FOC_Status_DateTime__c,
                                WC_FOC_Track_Info__c
                                      ,WC_Functional_Area__c,WC_General_Description__c,WC_Has_Extended_Warranty_Leniency__c,
                                WC_Has_Extended_Warranty__c
                                      ,WC_Has_Subscription__c,WC_In_Warranty__c,WC_MSP_Response__c,WC_Main_Article_Group_Code__c,
                                WC_Manual_Review_flag__c,
                                      WC_NTF_Description__c,WC_No_Technical_Fault_Found__c,WC_OrderCreateDate_CO__c,WC_OrderCreateDate_FOC__c,
                                WC_OrderCreateDate_RIW__c,
                                      WC_Out_of_Warranty__c,WC_POCA__c,WC_PickupApprovedBy__c,WC_Pickup_Date__c,WC_Pickup_Time__c,
                                WC_Previous_Exchange_Date__c,
                                      WC_Product_Division_Code__c,WC_Product_Group_Name__c,WC_Product_Model_Number__c,WC_Product_Model__c,
                                WC_Product_Net_Price__c,
                                      WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Production_Nr_Unique__c,
                                WC_Production_number__c,
                                      WC_Proof_of_Purchase__c,WC_Purchase_Date__c,WC_Q_R_Symptom_Coding_Id__c,WC_Quantity__c,
                                WC_RIW_Actual_Delivery_Date__c,WC_RIW_Carrier_Country__c,
                                      WC_RIW_Carrier_Name__c,WC_RIW_Delivery_Date__c,WC_RIW_Document_Number__c,WC_RIW_Order_Date__c,
                                WC_RIW_Order_Number__c,
                                      WC_RIW_Requested_Delivery_Date__c,WC_RIW_Status_DateTime__c,WC_RIW_Track_Info__c,WC_RMA_Number__c,
                                WC_RTA_Acc_code_door_opening__c,WC_RTA_Addnl_info_flat_data__c,WC_RTA_Addnl_region_info__c,WC_RTA_City__c,
                                WC_RTA_Contact_person__c,WC_RTA_Country__c,WC_RTA_Customer_group__c,WC_RTA_Email_of_contact__c,
                                WC_RTA_Fax_num_of_cntct__c,WC_RTA_Firstname__c,WC_RTA_Id_num_cust_SOFI_CPF__c,WC_RTA_Lang_cntct_person__c,
                                WC_RTA_Name__c,WC_RTA_Phone_of_contact__c,WC_RTA_Salutation__c,WC_RTA_State__c,WC_RTA_Street_No__c,
                                WC_RTA_Street__c,WC_RTA_Title__c,WC_RTA_ZipCode__c,WC_RTA_addnl_name__c,WC_RTA_addnl_phone_of_cntct__c,
                                WC_RTA_ext_id_Num_of_cust__c,WC_Re_Triggering_Claim__c,WC_Ref_Created_Date__c,WC_Refusal_Count__c,
                                WC_Reimbursement_Domain__c,WC_Reimbursement_Number__c,WC_Repair_Completed_date__c,WC_Repair__c,
                                WC_Return_Domain__c,WC_Review_Done_By__c,WC_Reviewed_Date__c,WC_SO_Request_Status__c,WC_SO_Type_Credit__c,
                                WC_SO_Type_FOC__c,WC_SO_Type_RIW__c,WC_SR_Eval_Key__c,WC_Safety_Issue__c,WC_Safety_Symptom_Coding_1__c,
                                WC_Safety_Symptom_Coding_2__c,WC_Safety_Symptom_Coding_3__c,WC_Section__c,WC_ShipLabel_Date__c,
                                WC_Ship_Received_Dt_DO__c,WC_Ship_To_SAP_Identification__c,WC_Shipment_Actual_Delivery_Date__c,
                                WC_Shipment_Inbound_Carrier_Name__c,WC_Shipment_Label_Tracking__c,WC_Shipment_Label__c,
                                WC_Sold_To_SAP_Identification__c,WC_Spare_Part_charges__c,WC_Special_Account_Assignment__c,
                                WC_Start_Repair_Date__c,WC_Subscription_identification__c,WC_Summary__c,WC_Symptom_Code_1__c,
                                WC_Symptom_Code_2__c,WC_Symptom_Code_3__c,WC_Symptom__c,WC_Symtom_Codes_Description__c,
                                WC_Total_Credit_Amount_Cur__c,WC_Total_Credit_Amount__c,WC_Total_Number_of_Claims__c,WC_UI_Created__c,
                                WC_Value__c,WC_Voucher_Identification__c,WC_Weight__c,WC_Weight_of_Packaging__c,WC_Your_Reference__c,
                                WC_of_Units__c,WC_productDataSerialNumber__c,wc_Additional_Cost_Categories_Charges__c,
                                wc_Additional_Cost_Categories_Charges_cu__c,wc_FCP_plus_price_EUR__c,wc_Handling_Collection_Point_charges__c,
                                wc_Handling_Collection_Point_charges_cur__c,wc_Handling_Product_Exchange_Charges__c,
                                wc_Handling_Product_Exchange_charges_cur__c,wc_Handling_Refund_Charges__c,wc_Handling_Refund_Charges_cur__c,
                                wc_Handling_Repair_Charges__c,wc_Handling_repair_charges_cur__c,wc_Home_Service_charges__c,
                                wc_Home_Service_charges_cur__c,wc_Is_Deleted__c,wc_Labour_Charges__c,wc_Labour_charges_cur__c,
                                wc_Small_Material_Charges__c,wc_Small_Material_Charges_cur__c,wc_Spare_Part_charges_CONQ_EUR_cur__c,
                                wc_Spare_Part_charges_CONQ__c,wc_Spare_Part_charges_cur__c,wc_Total_Amount_CoNQ__c,
                                wc_Total_Amount_CoNQ_cur__c,wc_Total_Amount__c,wc_Total_Amount_cur__c,wc_Valorisation_Deleted_Date__c,
                                wc_With_Return__c,WC_Claim_Closure__c,WC_Claimant_Name__c,WC_Dealer_ShipTo_Name__c,
                                WC_Dealer_Ship_To_Zip_Code__c,WC_Dealer_Ship_to_Address__c,WC_Dealer_Ship_to_City__c,
                                WC_Dealer_Shipto_Country__c,WC_FOC_Tracking_URL__c,WC_Is_Safety__c,WC_RIW_Tracking_URL__c,
                                FOC_Tracking_URL_New__c,WC_Addi_Labor_EUR__c,WC_Amount_Addi_Labor__c,WC_Amount_Home_service__c,
                                WC_Amount_NTF_Check__c,WC_Amount_Other_Per_Unit__c,WC_Amount_Other_Per_Value__c,
                                WC_Amount_Pickup_service_per_unit__c,WC_Amount_Public_Transport_Consumer__c,WC_Amount_Refund_per_unit__c,
                                WC_Associated_Product_Group_Vendor__c,WC_Case_Name__c,WC_Claimer_Config_Setting__c,WC_Claimer_Id__c,
                                WC_ConfigSetting_Vendor__c,WC_Consumer_Contribution_Amount__c,WC_Credit_Exclusion__c,
                                WC_Customer_Business_Area__c,WC_Distribution_Channel__c,WC_FOC_Exclusion__c,WC_FOC_Tracking_URL_New__c,
                                WC_File_Name__c,WC_Handling_Voucher_Charges__c,WC_Handling_Voucher_charges_EUR__c,WC_Home_service_EUR__c,
                                WC_Internal_Claimer_Acc__c,WC_Invalid_Extended_Warranty_Details__c,WC_Management_Fees_EUR__c,
                                WC_Management_Fees__c,WC_Miscellaneous__c,WC_NTF_Check_EUR__c,WC_NTF_Check__c,WC_Others_Per_Unit_EUR__c,
                                WC_Others_Per_Value_EUR__c,WC_POExclusion__c,WC_PO_Date__c,WC_PO_End_Date__c,WC_PO_Exclusion__c,
                                WC_PO_Number__c,WC_PO_Start_Date__c,WC_Pick_Up_Service_per_value_EUR__c,WC_Pick_Up_Service_per_value__c,
                                WC_Pickup_service_per_unit_EUR__c,WC_Previous_CaseId__c,WC_Previous_Status__c,WC_Product_Model_Name__c,
                                WC_Proven_Purchase_Date__c,WC_Public_Transport_Consumer_EUR__c,WC_Purchase_Order_Confirmation_Date__c,
                                WC_Purchase_Organization__c,WC_RIW_Exclusion__c,WC_Refund_per_unit_EUR__c,WC_Rejected__c,
                                WC_Repair_Description__c,WC_SO_Pause__c,WC_SYM_Rule__c,WC_Sales_Organization__c,
                                WC_Selling_Dealer_Ship_To_Address__c,WC_Selling_Dealer_Ship_To_City__c,WC_Selling_Dealer_Ship_To_Country__c,
                                WC_Selling_Dealer_Ship_To_Identification__c,WC_Selling_Dealer_Ship_To_Name__c,
                                WC_Selling_Dealer_Ship_To_Zip_Code__c,WC_Selling_Dealer_Sold_To_Address__c,WC_Selling_Dealer_Sold_To_City__c,
                                WC_Selling_Dealer_Sold_To_Country__c,WC_Selling_Dealer_Sold_To_Identification__c,
                                WC_Selling_Dealer_Sold_To_Name__c,WC_Selling_Dealer_Sold_To_Zip_Code__c,
                                WC_Spare_Part_sundries_per_unit__c,WC_Spare_part_sundries_Per_Value_EUR__c,
                                WC_Spare_part_sundries_Per_Value__c,WC_Spare_part_sundries_per_unit_EUR__c,
                                WC_Transport_Voucher_1_EUR__c,WC_Transport_Voucher_1__c,WC_Transport_per_Unit_EUR__c,
                                WC_Transport_per_Unit__c,WC_Transport_per_Value_EUR__c,WC_Transport_per_Value__c,
                                WC_Vendor_SAP_Identification__c,My_Claims__c,WC_Claimant_Identification__c,WC_Financial_month__c,
                                WC_Is_Claim_Closure_Applicable__c,WC_PO_Confirmation_Date__c,WC_PO_Status__c,WC_PO_concat_fields__c,
                                WC_Purchase_Organisation__c,WC_Sales_Organisation__c,WC_Total_amount_sundries__c,WC_Vendor_Purchaseorg__c,
                                WC_Visible_Claim__c
                                         from WC_Claim__c limit 1];
             claim1.WC_ClaimType__c = 'R';
    claim1.WC_Status__c = 'Valorised';
    claim1.WC_Claim_Origin__c = 'EACEM';
    update claim1;
       
       WC_Claim_Repair_Data__c crd= new WC_Claim_Repair_Data__c(WC_Claims__c=Claim1.id);
             insert crd;
                    system.debug('Claim in repair'+claim1) ;     
             Test.startTest();             
             WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(new List<WC_claim__c>{claim1}); 
             test.stopTest();
      }
         }
     /*@isTest
    static void getClaim10(){
          user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
             
          WC_Claim__c claim1 = [select id, WC_ACC_Rule__c,WC_ASE_Rule__c,WC_ASR_Rule__c,WC_AUT_Rule__c,WC_AYS_Claim_Status__c,
                                WC_Authorization_Type__c,WC_BLK_Rule__c,WC_CCA_Rule__c,WC_CCL_Rule__c,WC_CLA_Rule__c,WC_CLD_Rule__c,
                                WC_CLR_Rule__c,WC_CON_Rule__c,WC_CQE_Rule__c,WC_CSX_Rule__c,WC_CTR_Rule__c,WC_ClaimType__c,WC_Claim_Class__c,
                                WC_Claim_Details_Indicator__c,WC_Claim_Origin__c,WC_Claim_Result__c,WC_Claim_Type__c,WC_Credit_Order_Status__c,
                                WC_DAT_Rule__c,WC_DCC_Rule__c,
                                      WC_DCD_Rule__c,WC_DEF_Rule__c,WC_EBM_Rule__c,WC_EXN_Rule__c,WC_Exchange_Reasons__c,
                                WC_FOC_Order_Status__c,
                                      WC_ICC_Rule__c,WC_Interim_Status__c,WC_MCC_Rule__c,WC_MNI_Rule__c,WC_MNR_Rule__c,WC_OWA_Rule__c,
                                WC_PRI_Rule__c,
                                      WC_Package_Type__c,WC_RDA_Rule__c,WC_RIW_Order_Status__c,WC_RPC_Rule__c,WC_Ref_Claim_Status__c,
                                WC_Repair_Location__c,
                                      WC_Repair_Type__c,WC_Reporting_organization__c,WC_Return_Shipment_Type__c,WC_SEC_Rule__c,
                                WC_SNP_Rule__c,WC_SPM_Rule__c,
                                      WC_SPQ_Rule__c,WC_Shipment__c,WC_Status__c,WC_Stock_Repair__c,WC_TCC_Rule__c,
                                WC_Type_of_Packaging__c,WC_Unit_of_measure__c,
                                      WC_VOC_Rule__c,WC_VOU_Rule__c,WC_VOV_Rule__c,WC_VOX_Rule__c,WC_Warranty_Code__c,
                                WC_Way_of_Sending__c,WC_XPU_Rule__c,
                                      WCClaim_Additional_Cost_Category_Charges__c,Account__c,FCP__c,SO_Request_sent_to_SAP__c,
                                Total_Amount_CoNQ_EUR_del__c,
                                      WC_12_CN_Number__c,WC_Article_Group_Code__c,WC_AssetUsageValue__c,WC_Associated_Product_Group_id__c,
                                WC_Availability_Date__c,
                                      WC_Availability_Quantity__c,WC_Batch_Identification__c,WC_Batch_Number__c,WC_Batch_Reference_ID__c,
                                WC_Business_Group_Code__c,
                                      WC_Business_Unit_Code__c,WC_CalloutError__c,WC_Case__c,WC_Claim_Country__c,WC_Claim_Id__c,
                                WC_Claim_Origin_Country_Code__c,
                                      WC_Claim_Rejection_reason__c,WC_Claim_Reviewer__c,WC_Claim_number__c,WC_Claimant_Address__c,
                                      WC_Claimed_Product_Pickup__c,WC_Claimer_Class_Code__c,WC_Condition__c,WC_Consumer_Address2__c,
                                WC_Consumer_Address__c,
                                      WC_Consumer_City__c,WC_Consumer_Country__c,WC_Consumer_District__c,WC_Consumer_EmailAddr__c,
                                WC_Consumer_Name__c,WC_Consumer_Phone_Number__c,WC_Consumer_Refund_Amount__c,WC_Consumer_Refund__c,
                                WC_Consumer_Region__c,WC_Consumer_Zip_Code__c,WC_Consumer__c,
                                      WC_Credit_Billing_Number__c,WC_Credit_Domain__c,WC_Credit_Order_Date__c,WC_Credit_Order_Number__c,
                                WC_Credit_Status_DateTime__c,
                                      WC_Customer_Material_Number__c,WC_Date_Received_From_Consumer__c,WC_Date_Received_by_repairer__c,
                                WC_Dealer_Seller_To_Identification__c,
                                      WC_Dealer_Ship_To_Identification__c,WC_Dealer_Sold_To_Identification__c,WC_Dealer_Sold_To_Name__c,
                                WC_Dealer_Sold_To_Zip_Code__c,
                                      WC_Dealer_Sold_to_Address2__c,WC_Dealer_Sold_to_Address__c,WC_Dealer_Sold_to_City__c,
                                WC_Dealer_Sold_to_Country__c,WC_Dealer_Sold_to_Town__c,
                                      WC_Defect__c,WC_Derived_Purchase_Date__c,WC_Description__c,WC_Device_fault_Confirmation__c,
                                WC_Eligible_for_RIW__c,WC_Exchange_Domain__c,
                                      WC_Exchange_Product_to_consumer__c,WC_Exchange_by_Product__c,WC_Exchange_by_model__c,
                                WC_Exchange_production_number__c,WC_Extended_Codes__c,
                                      WC_Extended_Condition_Codes__c,WC_Extended_Warranty_Date__c,WC_Extended_Warranty_Identification__c,
                                WC_FCP_Plus_Price__c,WC_FCR_Relevant__c
                                      ,WC_FOC_Actual_Delivery_Date__c,WC_FOC_Carrier_Country__c,WC_FOC_Carrier_Name__c,WC_FOC_Delivery_Date__c,
                                WC_FOC_Document_Number__c,
                                      WC_FOC_Order_Date__c,WC_FOC_Order_Number__c,WC_FOC_Requested_Delivery_Date__c,WC_FOC_Status_DateTime__c,
                                WC_FOC_Track_Info__c
                                      ,WC_Functional_Area__c,WC_General_Description__c,WC_Has_Extended_Warranty_Leniency__c,
                                WC_Has_Extended_Warranty__c
                                      ,WC_Has_Subscription__c,WC_In_Warranty__c,WC_MSP_Response__c,WC_Main_Article_Group_Code__c,
                                WC_Manual_Review_flag__c,
                                      WC_NTF_Description__c,WC_No_Technical_Fault_Found__c,WC_OrderCreateDate_CO__c,WC_OrderCreateDate_FOC__c,
                                WC_OrderCreateDate_RIW__c,
                                      WC_Out_of_Warranty__c,WC_POCA__c,WC_PickupApprovedBy__c,WC_Pickup_Date__c,WC_Pickup_Time__c,
                                WC_Previous_Exchange_Date__c,
                                      WC_Product_Division_Code__c,WC_Product_Group_Name__c,WC_Product_Model_Number__c,WC_Product_Model__c,
                                WC_Product_Net_Price__c,
                                      WC_Product_Service_Policy__c,WC_Product_Warranty_Period__c,WC_Production_Date__c,WC_Production_Nr_Unique__c,
                                WC_Production_number__c,
                                      WC_Proof_of_Purchase__c,WC_Purchase_Date__c,WC_Q_R_Symptom_Coding_Id__c,WC_Quantity__c,
                                WC_RIW_Actual_Delivery_Date__c,WC_RIW_Carrier_Country__c,
                                      WC_RIW_Carrier_Name__c,WC_RIW_Delivery_Date__c,WC_RIW_Document_Number__c,WC_RIW_Order_Date__c,
                                WC_RIW_Order_Number__c,
                                      WC_RIW_Requested_Delivery_Date__c,WC_RIW_Status_DateTime__c,WC_RIW_Track_Info__c,WC_RMA_Number__c,
                                WC_RTA_Acc_code_door_opening__c,WC_RTA_Addnl_info_flat_data__c,WC_RTA_Addnl_region_info__c,WC_RTA_City__c,
                                WC_RTA_Contact_person__c,WC_RTA_Country__c,WC_RTA_Customer_group__c,WC_RTA_Email_of_contact__c,
                                WC_RTA_Fax_num_of_cntct__c,WC_RTA_Firstname__c,WC_RTA_Id_num_cust_SOFI_CPF__c,WC_RTA_Lang_cntct_person__c,
                                WC_RTA_Name__c,WC_RTA_Phone_of_contact__c,WC_RTA_Salutation__c,WC_RTA_State__c,WC_RTA_Street_No__c,
                                WC_RTA_Street__c,WC_RTA_Title__c,WC_RTA_ZipCode__c,WC_RTA_addnl_name__c,WC_RTA_addnl_phone_of_cntct__c,
                                WC_RTA_ext_id_Num_of_cust__c,WC_Re_Triggering_Claim__c,WC_Ref_Created_Date__c,WC_Refusal_Count__c,
                                WC_Reimbursement_Domain__c,WC_Reimbursement_Number__c,WC_Repair_Completed_date__c,WC_Repair__c,
                                WC_Return_Domain__c,WC_Review_Done_By__c,WC_Reviewed_Date__c,WC_SO_Request_Status__c,WC_SO_Type_Credit__c,
                                WC_SO_Type_FOC__c,WC_SO_Type_RIW__c,WC_SR_Eval_Key__c,WC_Safety_Issue__c,WC_Safety_Symptom_Coding_1__c,
                                WC_Safety_Symptom_Coding_2__c,WC_Safety_Symptom_Coding_3__c,WC_Section__c,WC_ShipLabel_Date__c,
                                WC_Ship_Received_Dt_DO__c,WC_Ship_To_SAP_Identification__c,WC_Shipment_Actual_Delivery_Date__c,
                                WC_Shipment_Inbound_Carrier_Name__c,WC_Shipment_Label_Tracking__c,WC_Shipment_Label__c,
                                WC_Sold_To_SAP_Identification__c,WC_Spare_Part_charges__c,WC_Special_Account_Assignment__c,
                                WC_Start_Repair_Date__c,WC_Subscription_identification__c,WC_Summary__c,WC_Symptom_Code_1__c,
                                WC_Symptom_Code_2__c,WC_Symptom_Code_3__c,WC_Symptom__c,WC_Symtom_Codes_Description__c,
                                WC_Total_Credit_Amount_Cur__c,WC_Total_Credit_Amount__c,WC_Total_Number_of_Claims__c,WC_UI_Created__c,
                                WC_Value__c,WC_Voucher_Identification__c,WC_Weight__c,WC_Weight_of_Packaging__c,WC_Your_Reference__c,
                                WC_of_Units__c,WC_productDataSerialNumber__c,wc_Additional_Cost_Categories_Charges__c,
                                wc_Additional_Cost_Categories_Charges_cu__c,wc_FCP_plus_price_EUR__c,wc_Handling_Collection_Point_charges__c,
                                wc_Handling_Collection_Point_charges_cur__c,wc_Handling_Product_Exchange_Charges__c,
                                wc_Handling_Product_Exchange_charges_cur__c,wc_Handling_Refund_Charges__c,wc_Handling_Refund_Charges_cur__c,
                                wc_Handling_Repair_Charges__c,wc_Handling_repair_charges_cur__c,wc_Home_Service_charges__c,
                                wc_Home_Service_charges_cur__c,wc_Is_Deleted__c,wc_Labour_Charges__c,wc_Labour_charges_cur__c,
                                wc_Small_Material_Charges__c,wc_Small_Material_Charges_cur__c,wc_Spare_Part_charges_CONQ_EUR_cur__c,
                                wc_Spare_Part_charges_CONQ__c,wc_Spare_Part_charges_cur__c,wc_Total_Amount_CoNQ__c,
                                wc_Total_Amount_CoNQ_cur__c,wc_Total_Amount__c,wc_Total_Amount_cur__c,wc_Valorisation_Deleted_Date__c,
                                wc_With_Return__c,WC_Claim_Closure__c,WC_Claimant_Name__c,WC_Dealer_ShipTo_Name__c,
                                WC_Dealer_Ship_To_Zip_Code__c,WC_Dealer_Ship_to_Address__c,WC_Dealer_Ship_to_City__c,
                                WC_Dealer_Shipto_Country__c,WC_FOC_Tracking_URL__c,WC_Is_Safety__c,WC_RIW_Tracking_URL__c,
                                FOC_Tracking_URL_New__c,WC_Addi_Labor_EUR__c,WC_Amount_Addi_Labor__c,WC_Amount_Home_service__c,
                                WC_Amount_NTF_Check__c,WC_Amount_Other_Per_Unit__c,WC_Amount_Other_Per_Value__c,
                                WC_Amount_Pickup_service_per_unit__c,WC_Amount_Public_Transport_Consumer__c,WC_Amount_Refund_per_unit__c,
                                WC_Associated_Product_Group_Vendor__c,WC_Case_Name__c,WC_Claimer_Config_Setting__c,WC_Claimer_Id__c,
                                WC_ConfigSetting_Vendor__c,WC_Consumer_Contribution_Amount__c,WC_Credit_Exclusion__c,
                                WC_Customer_Business_Area__c,WC_Distribution_Channel__c,WC_FOC_Exclusion__c,WC_FOC_Tracking_URL_New__c,
                                WC_File_Name__c,WC_Handling_Voucher_Charges__c,WC_Handling_Voucher_charges_EUR__c,WC_Home_service_EUR__c,
                                WC_Internal_Claimer_Acc__c,WC_Invalid_Extended_Warranty_Details__c,WC_Management_Fees_EUR__c,
                                WC_Management_Fees__c,WC_Miscellaneous__c,WC_NTF_Check_EUR__c,WC_NTF_Check__c,WC_Others_Per_Unit_EUR__c,
                                WC_Others_Per_Value_EUR__c,WC_POExclusion__c,WC_PO_Date__c,WC_PO_End_Date__c,WC_PO_Exclusion__c,
                                WC_PO_Number__c,WC_PO_Start_Date__c,WC_Pick_Up_Service_per_value_EUR__c,WC_Pick_Up_Service_per_value__c,
                                WC_Pickup_service_per_unit_EUR__c,WC_Previous_CaseId__c,WC_Previous_Status__c,WC_Product_Model_Name__c,
                                WC_Proven_Purchase_Date__c,WC_Public_Transport_Consumer_EUR__c,WC_Purchase_Order_Confirmation_Date__c,
                                WC_Purchase_Organization__c,WC_RIW_Exclusion__c,WC_Refund_per_unit_EUR__c,WC_Rejected__c,
                                WC_Repair_Description__c,WC_SO_Pause__c,WC_SYM_Rule__c,WC_Sales_Organization__c,
                                WC_Selling_Dealer_Ship_To_Address__c,WC_Selling_Dealer_Ship_To_City__c,WC_Selling_Dealer_Ship_To_Country__c,
                                WC_Selling_Dealer_Ship_To_Identification__c,WC_Selling_Dealer_Ship_To_Name__c,
                                WC_Selling_Dealer_Ship_To_Zip_Code__c,WC_Selling_Dealer_Sold_To_Address__c,WC_Selling_Dealer_Sold_To_City__c,
                                WC_Selling_Dealer_Sold_To_Country__c,WC_Selling_Dealer_Sold_To_Identification__c,
                                WC_Selling_Dealer_Sold_To_Name__c,WC_Selling_Dealer_Sold_To_Zip_Code__c,
                                WC_Spare_Part_sundries_per_unit__c,WC_Spare_part_sundries_Per_Value_EUR__c,
                                WC_Spare_part_sundries_Per_Value__c,WC_Spare_part_sundries_per_unit_EUR__c,
                                WC_Transport_Voucher_1_EUR__c,WC_Transport_Voucher_1__c,WC_Transport_per_Unit_EUR__c,
                                WC_Transport_per_Unit__c,WC_Transport_per_Value_EUR__c,WC_Transport_per_Value__c,
                                WC_Vendor_SAP_Identification__c,My_Claims__c,WC_Claimant_Identification__c,WC_Financial_month__c,
                                WC_Is_Claim_Closure_Applicable__c,WC_PO_Confirmation_Date__c,WC_PO_Status__c,WC_PO_concat_fields__c,
                                WC_Purchase_Organisation__c,WC_Sales_Organisation__c,WC_Total_amount_sundries__c,WC_Vendor_Purchaseorg__c,
                                WC_Visible_Claim__c
                                         from WC_Claim__c 
                                      limit 1];
                 claim1.WC_ClaimType__c = '1';
    claim1.WC_Status__c = 'Valorised';
    claim1.WC_Claim_Origin__c = 'EACEM';
    update claim1;
            
            WC_Claim_Additional_Cost_Category__c crd= new WC_Claim_Additional_Cost_Category__c(WC_Claims__c=Claim1.id);
             insert crd;
                    system.debug('Claim in repair'+claim1) ;     
             Test.startTest();             
             WC_ClaimPreScreeningUtilityCtrl.claimRecPreScreening(new List<WC_claim__c>{claim1}); 
             test.stopTest();
      }
    }
     */
    }