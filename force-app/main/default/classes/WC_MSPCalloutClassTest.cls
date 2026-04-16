@isTest(SeeAllData=False)
public class WC_MSPCalloutClassTest{
    @TestSetup
    static void testWC_MSPCalloutClass(){
        //Create Account Record of Patner record Type
        List<wc_Claim__c> lstClaim=new List<wc_Claim__c>();
        lstClaim=WC_TestDataFactory.createClaim(False,1);
        lstClaim[0].WC_ClaimType__c='E';
        lstClaim[0].wc_Status__c='Wait';
        insert lstClaim;
        //Create Callout Configuration Records
        List<WC_CalloutConfigurations__c> lstCC=new List<WC_CalloutConfigurations__c>();
        lstCC=WC_TestDataFactory.createCalloutConfig(True);
        //Create Associated Product Group Record
        List<WC_Associated_Product_Group__c> lstAPG=new List<WC_Associated_Product_Group__c>();
        lstAPG=WC_TestDataFactory.createAssociateProdGrp(True,1);
        //Create Price Sales Area Record
        List<WC_Price_Sales_Area__c> lstPSA = WC_TestDataFactory.createPriceSalesArea(False,1);
        lstPSA[0].WC_Division__c = 'PH';
        lstPSA[0].WC_Sales_Organization__c = 'US18';
        lstPSA[0].WC_Distribution_Channel__c = '05'; 
        lstPSA[0].WC_Type__c = 'Product Sales Area';
        lstPSA[0].WC_DChain_Specification_Status__c = 'AC';
        insert lstPSA;
    }
    
    @isTest
    static void testWC_MSPCalloutClass1(){
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,
            WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c FROM wc_Claim__c limit 1];
            Test.setMock(HttpCalloutMock.class, new WC_MSPCalloutClassResMock());
            Test.startTest();
                if(lstClaimRecs.size()>0){
                    lstClaimRecs=WC_MSPCalloutClass.invokeMSPFromUI(lstClaimRecs[0].Id,lstClaimRecs[0].WC_Dealer_Ship_To_Identification__c,
                    lstClaimRecs[0].WC_Exchange_by_Product__c,'E','US',False);
                }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWC_MSPCalloutClass2(){
        user testuser2=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser2){
            List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c, 
                                            WC_ClaimType__c FROM wc_Claim__c limit 1];
            Test.setMock(HttpCalloutMock.class, new WC_MSPCalloutClassResMock());
            Test.startTest();
                if(lstClaimRecs.size()>0){
                    
                    WC_MSPCalloutClass.invokeMSPFromFuture(lstClaimRecs[0].Id,lstClaimRecs[0].WC_Dealer_Ship_To_Identification__c,
                                                           lstClaimRecs[0].WC_Exchange_by_Product__c,'1','US',False,lstClaimRecs[0].Id);    
                }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWC_MSPCalloutClass3(){
        user testuser3=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser3){
            List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c 
                                            FROM wc_Claim__c limit 1];
            Test.startTest();
                if(lstClaimRecs.size()>0){
                    lstClaimRecs=WC_MSPCalloutClass.invokeMSPFromUI(lstClaimRecs[0].Id,lstClaimRecs[0].WC_Dealer_Ship_To_Identification__c,lstClaimRecs[0].WC_Exchange_by_Product__c,'1','US',False);
                }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWC_MSPCalloutClass4(){
        user testuser4=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser4){
            List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c 
                                            FROM wc_Claim__c limit 1];
            Test.startTest();
                if(lstClaimRecs.size()>0){
                    WC_MSPCalloutClass.invokeMSPFromFuture(lstClaimRecs[0].Account__c,null,lstClaimRecs[0].WC_Exchange_by_Product__c,'1','US',False,lstClaimRecs[0].Id);
                }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWC_MSPCalloutClass5(){
        user testuser5=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser5){
            List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c 
                                            FROM wc_Claim__c limit 1];
            Test.setMock(HttpCalloutMock.class, new WC_MSPCalloutClassResMock());
            Test.startTest();
                if(lstClaimRecs.size()>0){
                    lstClaimRecs=WC_MSPCalloutClass.invokeMSPFromUI(lstClaimRecs[0].WC_Dealer_Ship_To_Identification__c,null,lstClaimRecs[0].WC_Exchange_by_Product__c,'E','US',True);    
                }
                WC_MSPCalloutClass.checkAndConvertPrice('USD','EUR');
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWC_invokefileupload(){
        user testuser5=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser5){
            List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Internal_Claimer_Acc__c, WC_Dealer_Ship_To_Identification__c,WC_Exchange_by_Product__c,WC_Product_Model__c, 
                                            WC_Q_R_Symptom_Coding_Id__c FROM wc_Claim__c limit 1];
            Test.startTest();
               WC_MSPCalloutClass.invokefileupload(lstClaimRecs);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWC_MSPCalloutClass_Mak(){
        user testuser2=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser2){
            List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c, 
                                            WC_ClaimType__c FROM wc_Claim__c limit 1];
            Test.setMock(HttpCalloutMock.class, new WC_MSPCalloutClassResMock());
            Test.startTest();
                if(lstClaimRecs.size()>0){
                    
                    WC_MSPCalloutClass.invokeMSPFromFuture(lstClaimRecs[0].Id,lstClaimRecs[0].WC_Dealer_Ship_To_Identification__c,
                                                           lstClaimRecs[0].WC_Exchange_by_Product__c,'R','IN',False,lstClaimRecs[0].Id);    
                }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWC_MSPCalloutClass_Mak2(){
        user testuser2=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser2){
            List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c, 
                                            WC_ClaimType__c FROM wc_Claim__c limit 1];
            Test.setMock(HttpCalloutMock.class, new WC_MSPCalloutClassResMockFailed());
            Test.startTest();
                if(lstClaimRecs.size()>0){
                    
                    WC_MSPCalloutClass.invokeMSPFromFuture(lstClaimRecs[0].Id,lstClaimRecs[0].WC_Dealer_Ship_To_Identification__c,
                                                           lstClaimRecs[0].WC_Exchange_by_Product__c,'1','US',False,lstClaimRecs[0].Id);    
                }
            Test.stopTest();
        }
    }

}