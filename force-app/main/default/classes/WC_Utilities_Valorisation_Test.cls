/**
* @description: Testclass for  WC_AutoCreateClaimerController class
* @Author :     Pratima Sethi
* @Modified Date : 09-July-2025
*/
@isTest
public class WC_Utilities_Valorisation_Test {
    
    @testSetup static void setupTestData() {
        
       List<WC_Claim__c> claimList= WC_TestDataFactory.createClaim(false,1);
        claimlist[0].WC_Total_Credit_Amount_Cur__c=100;
        claimlist[0].WC_FCP_Plus_Price__c=10;
        insert claimList;
        
        Master_Product__c objMP = new Master_Product__c();
        objMP.Id = claimlist[0].WC_Product_Model__c;
        objMP.Main_Article_Group_Code__c = 'BQ5';
        objMP.Article_Group_Code__c  = '0998';
        update objMP;
        
        Product2 objPrd= new Product2();
        Id prodRT = Schema.SObjectType.Product2.getRecordTypeInfosByDeveloperName().get('BP_Product_Hierarchy').getRecordTypeId();
        objPrd.Product_Name__c ='Test Product';
        objPrd.ProductCode ='37688';
        objPrd.Product_Type__c ='Test';
        objPrd.RecordTypeId = prodRT;
        objPrd.Name = 'Testing';
        insert objPrd;
        
        WC_Spare_Part__c objSP = new WC_Spare_Part__c();
        ObjSP.WC_Basic_Material_Name__c ='Test Spare Part';
        insert ObjSP;
        
        Account shipto = [SELECT Id, Wc_language__c,WC_Maximum_Amount_For_UpliftOfSpareParts__c,WC_Uplift_For_Spare_Parts__c,WC_SPM_Customer_Group__c
                          FROM ACcount WHERE Id=:claimList[0].WC_Dealer_Ship_To_Identification__c LIMIT 1];
        shipto.WC_Maximum_Amount_For_UpliftOfSpareParts__c=1;
        shipto.WC_Uplift_For_Spare_Parts__c=1;
        update shipto;
        
        WC_ClaimReimbursement__c objClaimReimbursement=new WC_ClaimReimbursement__c();
        objClaimReimbursement.WC_Claims__c=claimList[0].Id;
        objClaimReimbursement.currencyisocode='EUR';
        insert objClaimReimbursement;
        
    }
    
    @isTest
    static void testWC_claimupdates() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,wc_ClaimType__c, Account__r.id, WC_Claim_Origin_Country_Code__c,
                         CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c,
                         WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,
                         Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,wc_status__c, WC_Interim_Status__c,
                         WC_In_Warranty__c,(select id, WC_Associated_Product_Group__r.Id,WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                            , Labour_Amount__c,WC_Handling_Collection_Point__c,
                                            WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,
                                            WC_Handling_Repair_Amount__c, WC_Claims__c
                                            from Claim_Reimbursements1__r limit 1)   from WC_Claim__c limit 1];
            cl1.wc_ClaimType__c='1';
            cl1.WC_Claim_Country__c='GB';
            update cl1;
            Test.startTest();
            list<id> inputvar=new List<id>{cl1.id};
            WC_Utilities_Valorisation.invokeValorise(inputvar);
            System.assertEquals('1',cl1.wc_ClaimType__c);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWC_claimupdates1() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            list<Account> soldto = WC_TestDataFactory.createAccountForBusAccRT(false,1);
            list<Account> ship= WC_TestDataFactory.createAccountForPartnerRT(true,1);
            
            Product2 objPrd = [select id,name from Product2 where Product_Name__c ='Test Product' Limit 1];
            
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,WC_ClaimType__c, Account__r.id, 
                               WC_Claim_Origin_Country_Code__c,
                         CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c, Account__r.WC_Ship_To_Partner__c,
                         WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,WC_Dealer_Ship_To_Identification__r.WC_Sales_Area__r.WC_Sales_Organization__c,
                         Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,WC_Status__c, 
                               WC_Interim_Status__c,Account__r.WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Sales_Organization__c,
                         Account__r.WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Distribution_Channel__c,
                               Account__r.WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Division__c,
                         WC_Dealer_Ship_To_Identification__r.WC_Sales_Area__r.WC_Distribution_Channel__c,
                               WC_Dealer_Ship_To_Identification__r.WC_Sales_Area__r.WC_Division__c,
                         WC_In_Warranty__c,(select id, WC_Associated_Product_Group__r.Id,WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                            , Labour_Amount__c,WC_Handling_Collection_Point__c,
                                            WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,
                                            WC_Handling_Repair_Amount__c, WC_Claims__c
                                            from Claim_Reimbursements1__r limit 1)   from WC_Claim__c limit 1];
            
            
            cl1.WC_ClaimType__c='R';
            cl1.WC_Dealer_Sold_To_Identification__c=soldto[0].id;
            cl1.WC_Dealer_Ship_To_Identification__c=ship[0].id;
            cl1.WC_Claim_Country__c='GB';
            cl1.CurrencyIsoCode='EUR';
            update cl1;
            system.debug('in line 81');
            system.debug('cl1 '+cl1.WC_Dealer_Sold_To_Identification__c);
            WC_Spare_Part__c pro=[Select id from WC_Spare_Part__c Limit 1];
              system.debug('in line 83');
           // WC_Spare_Part__c pro=[Select
            List<WC_Sales_Area__c> sa=WC_TestDataFactory.createSalesArea(false,1);
            sa[0].WC_Sales_Organization__c='US18';
            sa[0].WC_Division__c='PH';
            sa[0].WC_Distribution_Channel__c='05';
            sa[0].WC_Customer_Id__c=ship[0].id;
            sa[0].CurrencyIsoCode = 'EUR';
            insert sa;
            system.debug('sales area is '+sa);
            
            Account shipto = [SELECT Id, Wc_language__c,WC_Maximum_Amount_For_UpliftOfSpareParts__c,WC_Uplift_For_Spare_Parts__c,WC_SPM_Customer_Group__c
                              FROM ACcount WHERE Id=:cl1.Account__c LIMIT 1];
            
            shipto.WC_Maximum_Amount_For_UpliftOfSpareParts__c=1;
            shipto.WC_Uplift_For_Spare_Parts__c=1;
            shipto.WC_Sales_Area__c=sa[0].id;
            shipto.WC_Country__c='GB';
            shipto.WC_Management_Fees__c=null;
            
              List< WC_Price_Sales_Area__c> psa =  WC_TestDataFactory.createPriceSalesArea(false,1);
            psa[0].WC_External_Price__c=10;
            psa[0].WC_Internal_Price__c=0;
            psa[0].WC_Distribution_Channel__c=sa[0].WC_Distribution_Channel__c;
            psa[0].WC_Sales_Organization__c=sa[0].WC_Sales_Organization__c;
            psa[0].WC_Division__c=sa[0].WC_Division__c;
            psa[0].WC_Product2__c = objPrd.Id;
            psa[0].currencyisocode='EUR';
            insert psa;
            
            WC_Claim_Repair_Data__c crd= new WC_Claim_Repair_Data__c();
            crd.WC_Spare_Part__c = pro.Id;
            crd.WC_Quantity__c=1;
            crd.WC_Claims__c=cl1.Id; 
            crd.WC_Claimable__c = True;
            crd.CurrencyIsoCode='EUR';
            crd.WC_Price_Sales_Area__c=psa[0].id;
            insert crd;
            
          
            
            
            WC_Claim_Additional_Cost_Category__c claimAddCostObj= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj.WC_Charging_Type__c= 'SC01';
            claimAddCostObj.CurrencyIsoCode = 'EUR';
            claimAddCostObj.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj;
            
            
            
            Test.startTest();
            list<id> inputvar=new List<id>{cl1.id};
            WC_Utilities_Valorisation.invokeValorise(inputvar);
            System.assertEquals('R',cl1.wc_ClaimType__c);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWC_claimupdates2() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,WC_ClaimType__c, Account__r.id, WC_Claim_Origin_Country_Code__c,
                         CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c,
                         WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,
                         Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,wc_status__c, WC_Interim_Status__c,
                         WC_In_Warranty__c,(select id, WC_Associated_Product_Group__r.Id,WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                            ,Labour_Amount__c,WC_Handling_Collection_Point__c,
                                            WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,
                                            WC_Handling_Repair_Amount__c, WC_Claims__c
                                            from Claim_Reimbursements1__r limit 1) from WC_Claim__c limit 1];
            cl1.WC_ClaimType__c='T';
            cl1.WC_Claim_Country__c='GB';
            cl1.CurrencyIsoCode='AED';
            update cl1;
            
            
              WC_Claim_Additional_Cost_Category__c claimAddCostObj= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj.WC_Charging_Type__c= 'SC01';
            claimAddCostObj.CurrencyIsoCode = 'AED';
            claimAddCostObj.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj;
            
              WC_Claim_Additional_Cost_Category__c claimAddCostObj1= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj1.WC_Charging_Type__c= 'SC02';
            claimAddCostObj1.CurrencyIsoCode = 'AED';
            claimAddCostObj1.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj1;
            
              WC_Claim_Additional_Cost_Category__c claimAddCostObj2= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj2.WC_Charging_Type__c= 'SC08';
            claimAddCostObj2.CurrencyIsoCode = 'AED';
            claimAddCostObj2.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj2;
            
            
              WC_Claim_Additional_Cost_Category__c claimAddCostObj3= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj3.WC_Charging_Type__c= 'SC94';
            claimAddCostObj3.CurrencyIsoCode = 'AED';
            claimAddCostObj3.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj3;
            
             WC_Claim_Additional_Cost_Category__c claimAddCostObj4= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj4.WC_Charging_Type__c= 'SC19';
            claimAddCostObj4.CurrencyIsoCode = 'AED';
            claimAddCostObj4.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj4;
            
            
              WC_Claim_Additional_Cost_Category__c claimAddCostObj5= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj5.WC_Charging_Type__c= 'SC93';
            claimAddCostObj5.CurrencyIsoCode = 'AED';
            claimAddCostObj5.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj5;
             
              WC_Claim_Additional_Cost_Category__c claimAddCostObj6= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj6.WC_Charging_Type__c= 'SC08';
            claimAddCostObj6.CurrencyIsoCode = 'AED';
            claimAddCostObj6.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj6;
             
              WC_Claim_Additional_Cost_Category__c claimAddCostObj7= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj7.WC_Charging_Type__c= 'SC07';
            claimAddCostObj7.CurrencyIsoCode = 'AED';
            claimAddCostObj7.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj7;
             
              WC_Claim_Additional_Cost_Category__c claimAddCostObj8= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj8.WC_Charging_Type__c= 'SC06';
            claimAddCostObj8.CurrencyIsoCode = 'AED';
            claimAddCostObj8.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj8;
             
              WC_Claim_Additional_Cost_Category__c claimAddCostObj9= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj9.WC_Charging_Type__c= 'SC03';
            claimAddCostObj9.CurrencyIsoCode = 'AED';
            claimAddCostObj9.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj9;
             
              WC_Claim_Additional_Cost_Category__c claimAddCostObj10= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj10.WC_Charging_Type__c= 'SC05';
            claimAddCostObj10.CurrencyIsoCode = 'AED';
            claimAddCostObj10.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj10;
            
            Test.startTest();
            list<id> inputvar=new List<id>{cl1.id};
            WC_Utilities_Valorisation.invokeValorise(inputvar);
            System.assertEquals('T',cl1.wc_ClaimType__c);
            Test.stopTest();
        }
    }
    @isTest
    static void testWC_claimupdates3() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,WC_ClaimType__c, Account__r.id, WC_Claim_Origin_Country_Code__c,
                         CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c,
                         WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,
                         Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,wc_status__c, WC_Interim_Status__c,
                         WC_In_Warranty__c,(select id, WC_Associated_Product_Group__r.Id,WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                            ,Labour_Amount__c,WC_Handling_Collection_Point__c,
                                            WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,
                                            WC_Handling_Repair_Amount__c, WC_Claims__c
                                            from Claim_Reimbursements1__r limit 1)   from WC_Claim__c limit 1];
            cl1.WC_ClaimType__c='C';
            cl1.WC_Claim_Country__c='GB';
            update cl1;
            Test.startTest();
            list<id> inputvar=new List<id>{cl1.id};
            WC_Utilities_Valorisation.invokeValorise(inputvar);
            System.assertEquals('C',cl1.wc_ClaimType__c);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testWC_claimupdates4() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,WC_ClaimType__c, Account__r.id, WC_Claim_Origin_Country_Code__c,
                         CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c,
                         WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,
                         Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,wc_status__c, WC_Interim_Status__c,
                         WC_In_Warranty__c,(select id, WC_Associated_Product_Group__r.Id,WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                            ,Labour_Amount__c,WC_Handling_Collection_Point__c,
                                            WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,
                                            WC_Handling_Repair_Amount__c, WC_Claims__c
                                            from Claim_Reimbursements1__r limit 1)   from WC_Claim__c limit 1];
            cl1.WC_ClaimType__c='F';
            cl1.WC_Claim_Country__c='GB';

            update cl1;
            Test.startTest();
            list<id> inputvar=new List<id>{cl1.id};
            WC_Utilities_Valorisation.invokeValorise(inputvar);
            System.assertEquals('F',cl1.wc_ClaimType__c);
            Test.stopTest();
        }
    }
     @isTest
    static void testWC_claimupdatesRWithRejectStatus() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,WC_ClaimType__c, Account__r.id, WC_Claim_Origin_Country_Code__c,
                         CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c,
                         WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,
                         Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,wc_status__c, WC_Interim_Status__c,
                         WC_In_Warranty__c,(select id, WC_Associated_Product_Group__r.Id,WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                            ,Labour_Amount__c,WC_Handling_Collection_Point__c,
                                            WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,
                                            WC_Handling_Repair_Amount__c, WC_Claims__c
                                            from Claim_Reimbursements1__r limit 1)   from WC_Claim__c limit 1];
            cl1.WC_ClaimType__c='R';
            cl1.WC_Status__c= 'Rejected';
            cl1.WC_Claim_Country__c='GB';
            update cl1;
            Test.startTest();
            list<id> inputvar=new List<id>{cl1.id};
            WC_Utilities_Valorisation.invokeValorise(inputvar);
            System.assertEquals('Rejected',cl1.WC_Status__c);
            Test.stopTest();
        }
    }
     @isTest
    static void testWC_claimupdatesA() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,WC_ClaimType__c, Account__r.id, WC_Claim_Origin_Country_Code__c,
                         CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c,
                         WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,
                         Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,wc_status__c, WC_Interim_Status__c,
                         WC_In_Warranty__c,(select id, WC_Associated_Product_Group__r.Id,WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                            ,Labour_Amount__c,WC_Handling_Collection_Point__c,
                                            WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,
                                            WC_Handling_Repair_Amount__c, WC_Claims__c
                                            from Claim_Reimbursements1__r limit 1)   from WC_Claim__c limit 1];
            cl1.WC_ClaimType__c='A';
            cl1.CurrencyIsoCode = 'EUR';
            cl1.WC_Claim_Country__c='GB';
            update cl1;
            
            WC_Claim_Additional_Cost_Category__c claimAddCostObj= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj.WC_Charging_Type__c= 'SC04';
            claimAddCostObj.CurrencyIsoCode = 'EUR';
            claimAddCostObj.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj;
            Test.startTest();
            list<id> inputvar=new List<id>{cl1.id};
            WC_Utilities_Valorisation.invokeValorise(inputvar);
            System.assertEquals('EUR',cl1.CurrencyIsoCode);
            Test.stopTest();
        }
    }
    
     @isTest
    static void testWC_claimupdatesEWithRejectStatus() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,WC_ClaimType__c, Account__r.id, WC_Claim_Origin_Country_Code__c,
                         CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c,
                         WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,
                         Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,wc_status__c, WC_Interim_Status__c,
                         WC_In_Warranty__c,(select id, WC_Associated_Product_Group__r.Id,WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                            ,Labour_Amount__c,WC_Handling_Collection_Point__c,
                                            WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,
                                            WC_Handling_Repair_Amount__c, WC_Claims__c
                                            from Claim_Reimbursements1__r limit 1)   from WC_Claim__c limit 1];
            cl1.WC_ClaimType__c='E';
            cl1.WC_Status__c= 'Rejected';
            cl1.WC_Claim_Country__c='GB';
            update cl1;
            Test.startTest();
            list<id> inputvar=new List<id>{cl1.id};
            WC_Utilities_Valorisation.invokeValorise(inputvar);
            System.assertEquals('Rejected',cl1.WC_Status__c);
            Test.stopTest();
        }
    }
    
     @isTest
    static void testWC_claimupdatesAWithRejectStatus() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,WC_ClaimType__c, Account__r.id, WC_Claim_Origin_Country_Code__c,
                         CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c,
                         WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,
                         Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,wc_status__c, WC_Interim_Status__c,
                         WC_In_Warranty__c,(select id, WC_Associated_Product_Group__r.Id,WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                            ,Labour_Amount__c,WC_Handling_Collection_Point__c,
                                            WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,
                                            WC_Handling_Repair_Amount__c, WC_Claims__c
                                            from Claim_Reimbursements1__r limit 1)   from WC_Claim__c limit 1];
            cl1.WC_ClaimType__c='A';
            cl1.WC_Status__c= 'Rejected';
            cl1.WC_Claim_Country__c='GB';
            update cl1;
            
            
            Test.startTest();
            list<id> inputvar=new List<id>{cl1.id};
            WC_Utilities_Valorisation.invokeValorise(inputvar);
            System.assertEquals('Rejected',cl1.WC_Status__c);
            System.assertEquals('A',cl1.WC_ClaimType__c);
            Test.stopTest();
        }
    }
    
     @isTest
    static void testWC_claimupdates10() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,WC_ClaimType__c, Account__r.id, WC_Claim_Origin_Country_Code__c,
                         CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c,
                         WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,
                         Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,wc_status__c, WC_Interim_Status__c,
                         WC_In_Warranty__c,(select id, WC_Associated_Product_Group__r.Id,WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                            ,Labour_Amount__c,WC_Handling_Collection_Point__c,
                                            WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,
                                            WC_Handling_Repair_Amount__c, WC_Claims__c
                                            from Claim_Reimbursements1__r limit 1) from WC_Claim__c limit 1];
            cl1.WC_ClaimType__c='T';
            cl1.WC_Claim_Country__c='GB';
            cl1.CurrencyIsoCode='EUR';
            update cl1;
            
            
              WC_Claim_Additional_Cost_Category__c claimAddCostObj= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj.WC_Charging_Type__c= 'SC01';
            claimAddCostObj.CurrencyIsoCode = 'AED';
            claimAddCostObj.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj;
            
              WC_Claim_Additional_Cost_Category__c claimAddCostObj1= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj1.WC_Charging_Type__c= 'SC02';
            claimAddCostObj1.CurrencyIsoCode = 'AED';
            claimAddCostObj1.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj1;
            
              WC_Claim_Additional_Cost_Category__c claimAddCostObj2= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj2.WC_Charging_Type__c= 'SC08';
            claimAddCostObj2.CurrencyIsoCode = 'AED';
            claimAddCostObj2.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj2;
            
            
              WC_Claim_Additional_Cost_Category__c claimAddCostObj3= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj3.WC_Charging_Type__c= 'SC94';
            claimAddCostObj3.CurrencyIsoCode = 'AED';
            claimAddCostObj3.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj3;
            
             WC_Claim_Additional_Cost_Category__c claimAddCostObj4= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj4.WC_Charging_Type__c= 'SC19';
            claimAddCostObj4.CurrencyIsoCode = 'AED';
            claimAddCostObj4.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj4;
            
            
              WC_Claim_Additional_Cost_Category__c claimAddCostObj5= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj5.WC_Charging_Type__c= 'SC93';
            claimAddCostObj5.CurrencyIsoCode = 'AED';
            claimAddCostObj5.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj5;
             
              WC_Claim_Additional_Cost_Category__c claimAddCostObj6= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj6.WC_Charging_Type__c= 'SC08';
            claimAddCostObj6.CurrencyIsoCode = 'AED';
            claimAddCostObj6.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj6;
             
              WC_Claim_Additional_Cost_Category__c claimAddCostObj7= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj7.WC_Charging_Type__c= 'SC07';
            claimAddCostObj7.CurrencyIsoCode = 'AED';
            claimAddCostObj7.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj7;
             
              WC_Claim_Additional_Cost_Category__c claimAddCostObj8= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj8.WC_Charging_Type__c= 'SC06';
            claimAddCostObj8.CurrencyIsoCode = 'AED';
            claimAddCostObj8.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj8;
             
              WC_Claim_Additional_Cost_Category__c claimAddCostObj9= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj9.WC_Charging_Type__c= 'SC03';
            claimAddCostObj9.CurrencyIsoCode = 'AED';
            claimAddCostObj9.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj9;
             
              WC_Claim_Additional_Cost_Category__c claimAddCostObj10= new WC_Claim_Additional_Cost_Category__c();
            claimAddCostObj10.WC_Charging_Type__c= 'SC05';
            claimAddCostObj10.CurrencyIsoCode = 'AED';
            claimAddCostObj10.WC_Claims__c = cl1.Id;
            Insert claimAddCostObj10;
            
            Test.startTest();
            list<id> inputvar=new List<id>{cl1.id};
            WC_Utilities_Valorisation.invokeValorise(inputvar);
            System.assertEquals('T',cl1.wc_ClaimType__c);
            Test.stopTest();
        }
    }
    
}