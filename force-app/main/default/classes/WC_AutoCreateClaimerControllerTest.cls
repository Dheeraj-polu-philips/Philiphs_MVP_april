/**
* @description: Testclass for  WC_AutoCreateClaimerController class
* @Author :     Pratima Sethi
* @Created Date :    08-July-2025
*/
@isTest
public class WC_AutoCreateClaimerControllerTest {
    Static Id customerRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
    
    Static Id claimerRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Claimer').getRecordTypeId();
    Static Id vendorRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Vendor').getRecordTypeId();
    Static Id patnerRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();     
    Static string lang = 'Dutch';
    Static string sapIdentification = '101161392';
    
    @TestSetup
    static void testUpdateCreateClaimerRecordInsert(){
        
            List<Account> partnerAccList = new List<Account>(); 
            Account objPartnerAccount1 = new Account();
            objPartnerAccount1.name = 'Partner test1';
            objPartnerAccount1.WC_PartnerID__c = 'C111';
            objPartnerAccount1.WC_Deletion_Flag__c = False;
            objPartnerAccount1.WC_Partner_Function__c = 'WE';
            objPartnerAccount1.RecordTypeId = patnerRT;
            objPartnerAccount1.WC_Default_Partner__c = true;
            objPartnerAccount1.WC_SAP_Identification__c = sapIdentification;
            objPartnerAccount1.Language__c = lang;
            objPartnerAccount1.WC_Home_Address__CountryCode__s = 'IN';
            objPartnerAccount1.WC_Home_Address__StateCode__s = 'MH';
            objPartnerAccount1.WC_Home_Address__PostalCode__s = '411057';
            objPartnerAccount1.WC_Home_Address__City__s = 'Pune';
            objPartnerAccount1.WC_Home_Address__Street__s = 'Hinjewadi';
            objPartnerAccount1.WC_Home_District__c = 'CH';
            
            partnerAccList.add(objPartnerAccount1); 
        
            Account objPartnerAccount2 = new Account();
            objPartnerAccount2.name = 'Partner Test2';
            objPartnerAccount2.WC_PartnerID__c = 'C111';
            objPartnerAccount2.WC_Deletion_Flag__c = False;
            objPartnerAccount2.WC_Partner_Function__c = 'WL';
            objPartnerAccount2.RecordTypeId = patnerRT;
            objPartnerAccount2.WC_Default_Partner__c = true;
            objPartnerAccount2.WC_SAP_Identification__c = sapIdentification;
            objPartnerAccount2.Language__c = lang;
            objPartnerAccount2.WC_Home_Address__CountryCode__s = 'IN';
            objPartnerAccount2.WC_Home_Address__StateCode__s = 'MH';
            objPartnerAccount2.WC_Home_Address__PostalCode__s = '411057';
            objPartnerAccount2.WC_Home_Address__City__s = 'Pune';
            objPartnerAccount2.WC_Home_Address__Street__s = 'Hinjewadi';
            objPartnerAccount2.WC_Home_District__c = 'CH';
        
            partnerAccList.add(objPartnerAccount2); 
          
            insert partnerAccList;
        
           //Create a Account record for 'Vendor' Record Type.
           List<Account> accVenderAccList = new List<Account>();
            Account objVendorAccount1 = new Account();
            objVendorAccount1.name = 'Vender Test1 Acc';
            objVendorAccount1.RecordTypeId = vendorRT;
            objVendorAccount1.WC_Customer__c = partnerAccList[0].WC_Customer_Name__c;
            objVendorAccount1.WC_Group_Code__c = '1234';
            //objVendorAccount.WC_Vendor_Name__c = getPatnerAcc[counter].WC_Vendor__c;
            objVendorAccount1.WC_Partner_Function__c =  'WE'; 
            objVendorAccount1.WC_SAP_Identification__c =  sapIdentification;
         
            accVenderAccList.add(objVendorAccount1);
        
            Account objVendorAccount2 = new Account();
            objVendorAccount2.name = 'Vender Test2 Acc';
            objVendorAccount2.RecordTypeId = vendorRT;
            objVendorAccount2.WC_Group_Code__c = '1234';
            objVendorAccount2.WC_Partner_Function__c =  'WL'; 
            objVendorAccount2.WC_SAP_Identification__c =  '100309772';
            accVenderAccList.add(objVendorAccount2);
            
            insert accVenderAccList;      
        
         // Create a claimer Account
            List<Account> accClaimerAccList = new List<Account>();
            Account objClaimerAccount1 = new Account();
            objClaimerAccount1.name = 'Test Claimer Account1';
            objClaimerAccount1.RecordTypeId = claimerRT;
            objClaimerAccount1.WC_Authorization_AYS_RMS__c = 'Dealer';
            objClaimerAccount1.WC_Claimer_Category__c = 'CA05';
            objClaimerAccount1.WC_Group_Code__c = 'Y001';
            objClaimerAccount1.WC_Country__c = 'US';
            objClaimerAccount1.WC_Vendor__c = accVenderAccList[0].Id;
            objClaimerAccount1.WC_Customer__c = accVenderAccList[0].WC_Customer__c;
            objClaimerAccount1.WC_Status__c = 'Active';           
            objClaimerAccount1.WC_Reporting_Organization__c ='PH';    
            objClaimerAccount1.WC_Start_Date__c = System.today();
            objClaimerAccount1.WC_SAP_Identification__c =  sapIdentification;
            objClaimerAccount1.WC_Partner_Function__c = 'WE';
            objClaimerAccount1.WC_Credit_Exchange_allowed__c = True;
            objClaimerAccount1.WC_Start_Date__c = System.today();
            objClaimerAccount1.WC_Return_Process__c = True;
            objClaimerAccount1.WC_Authorization_Process__c = true;
            objClaimerAccount1.WC_NTF_Check__c=true;
            objClaimerAccount1.WC_SPM_Customer_Group__c = 'APS';
            accClaimerAccList.add(objClaimerAccount1);  
        
            Account objClaimerAccount2 = new Account();
            objClaimerAccount2.name = 'Test Claimer Account2';
            objClaimerAccount2.RecordTypeId = claimerRT;
            objClaimerAccount2.WC_Authorization_AYS_RMS__c = 'Dealer';
            objClaimerAccount2.WC_Claimer_Category__c = 'CA05';
            objClaimerAccount2.WC_Group_Code__c = 'Y001';
            objClaimerAccount2.WC_Country__c = 'US';
            objClaimerAccount2.WC_Vendor__c = accVenderAccList[1].Id;
            objClaimerAccount2.WC_Customer__c = accVenderAccList[1].WC_Customer__c;
            objClaimerAccount2.WC_Status__c = 'Active';           
            objClaimerAccount2.WC_Reporting_Organization__c ='PH';    
            objClaimerAccount2.WC_Start_Date__c = System.today();
            objClaimerAccount2.WC_SAP_Identification__c =  sapIdentification;
            objClaimerAccount2.WC_Partner_Function__c = 'WL';
            objClaimerAccount2.WC_Credit_Exchange_allowed__c = True;
            objClaimerAccount2.WC_Start_Date__c = System.today();
            objClaimerAccount2.WC_Return_Process__c = True;
            objClaimerAccount2.WC_Authorization_Process__c = true;
            objClaimerAccount2.WC_NTF_Check__c=true;
            objClaimerAccount2.WC_SPM_Customer_Group__c = 'APS';
            accClaimerAccList.add(objClaimerAccount2);
        
            Insert accClaimerAccList;
        
           //Create Purchase Org Record
            WC_Purchase_Organization__c objPO = new WC_Purchase_Organization__c();
            objPO.WC_Purchasing_Group__c = '002';
            objPO.WC_Vendor_Id__c = accVenderAccList[1].Id; //partnerAccList[1].Id;
            objPO.WC_Company_Code__c = 'AE11';
            objPO.WC_Purchase_Organisation_Name__c = 'AEB0';
            insert objPO;
         
            List<Account> accList = new List<Account>();
        
            Account objCustomerAccount = new Account();
            objCustomerAccount.name = 'Test customer Acc';
            objCustomerAccount.RecordTypeId = customerRT;
            objCustomerAccount.WC_Home_Address__CountryCode__s = 'IN';
            objCustomerAccount.WC_Home_District__c = 'Bangalore';
            objCustomerAccount.WC_Home_Address__StateCode__s = 'MH';
            objCustomerAccount.WC_Home_Address__PostalCode__s = '411057';
            objCustomerAccount.WC_Home_Address__City__s = 'Pune';
            objCustomerAccount.WC_Home_Address__Street__s = 'Hoodi';
            objCustomerAccount.WC_Group_Code__c = 'GRUP';
            objCustomerAccount.Tax_Number__c = '123';
            objCustomerAccount.WC_Customer_Classification_Code__c = 'C1';
            objCustomerAccount.WC_Reporting_Organization__c = 'PH';
            objCustomerAccount.Language__c = lang;
            objCustomerAccount.WC_Deletion_Flag__c = False;
            objCustomerAccount.WC_Country__c = 'US';           
            objCustomerAccount.WC_SAP_Identification__c = sapIdentification;
            objCustomerAccount.WC_Claimer_Class__c = 'Class A';
            objCustomerAccount.WC_Deletion_Flag_for_Master_Record_CCL__c = False;
            objCustomerAccount.WC_Block_Key_for_Payment__c = 'C1';
            accList.add(objCustomerAccount);

            insert accList;
        
            //Create a sales area record
            List<WC_Sales_Area__c> lstSA= new List<WC_Sales_Area__c>();     
        
            WC_Sales_Area__c objSalArea = new WC_Sales_Area__c();  
            objSalArea.WC_Company_Code__c = 'US18';
            objSalArea.WC_deletion_flag__c = False;
            objSalArea.WC_Sales_Organization__c = 'US18';
            objSalArea.WC_Distribution_Channel__c = '05';
            objSalArea.WC_Division__c = 'PH';
            objSalArea.WC_Customer_Id__c = accVenderAccList[1].Id;
            objSalArea.WC_Order_Block_Sales_Organization__c = 'OB';
            objSalArea.WC_Customer_delivery_block_sales_area__c = 'Delivery Block';         
            objSalArea.WC_Shipping_Conditions__c = 'OK';
            objSalArea.WC_BillingBlockForCustomer_Sales_dist__c = 'Sales Dist';
            objSalArea.WC_Sales_block_for_customer_sales_area__c = 'Sales Area';
            objSalArea.WC_Posting_block_for_company_code__c = ' Company Code';
            objSalArea.WC_DeletionBlockMasterRec_CompCodeLevel__c = 'Code Level';
            lstSA.add(objSalArea);
            
            insert lstSA;
        
            accVenderAccList[1].WC_Vendor__c = accClaimerAccList[1].Id;
            Update accVenderAccList;
        
            partnerAccList[1].WC_Vendor_Name__c= accVenderAccList[1].Id;
            partnerAccList[1].WC_Purchase_Organization__c = objPO.Id;
            Update partnerAccList;
       
              accClaimerAccList[0].WC_Ship_To_Partner__c = partnerAccList[0].Id;
              accClaimerAccList[1].WC_Goods_Supplier__c = partnerAccList[1].Id;
              update accClaimerAccList;

    }
    
     @isTest
    static void testUpdateCreateClaimerRecordUpdate(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.startTest();
             
            List<WC_Domain_Classification__mdt> metaDataRec = [select WC_Company_Code__c,WC_Purchase_Organization__c from 
                                                         WC_Domain_Classification__mdt];// where Developername = //AE_AE11_AE11_03_AEB0_AE00
            List<Account> listClaimerRecords = [Select id, Name, WC_Authorization_AYS_RMS__c, WC_Claimer_Category__c,WC_Claimer_Class__c,WC_Customer_Name__r.WC_Country__c,
                                            WC_Customer_Name__r.WC_Home_Address__CountryCode__s,WC_Credit_Exchange_allowed__c,WC_Customer_Name__c,
                                            WC_Group_Code__c,WC_Home_Address__City__s,WC_Home_Address__CountryCode__s,WC_Home_Address__PostalCode__s,WC_Home_Address__StateCode__s,
                                            WC_Home_Address__Street__s,WC_Customer_Name__r.WC_Language__c,WC_Physical_Exchange_allowed__c,RecordType.Name,WC_Reporting_Organization__c,
                                            WC_Sales_Area__c,WC_Sales_Area__r.WC_Distribution_Channel__c, WC_SAP_Identification__c, WC_Ship_To_Partner__c,WC_Start_Date__c,WC_Status__c
                                            FROM Account where RecordTypeId = :claimerRT];
            List<Account> listPartnerRecords = [Select id, Name, WC_Authorization_AYS_RMS__c, WC_Claimer_Category__c,WC_Claimer_Class__c,WC_Customer_Name__r.WC_Country__c,
                                            WC_Customer_Name__r.WC_Home_Address__CountryCode__s,WC_Credit_Exchange_allowed__c,WC_Customer_Name__c,
                                            WC_Group_Code__c,WC_Home_Address__City__s,WC_Home_Address__CountryCode__s,WC_Home_Address__PostalCode__s,WC_Home_Address__StateCode__s,
                                            WC_Home_Address__Street__s,WC_Customer_Name__r.WC_Language__c,WC_Physical_Exchange_allowed__c,RecordType.Name,WC_Reporting_Organization__c,
                                            WC_Sales_Area__c,WC_Sales_Area__r.WC_Distribution_Channel__c, WC_SAP_Identification__c, WC_Ship_To_Partner__c,WC_Start_Date__c,WC_Status__c
                                            FROM Account where RecordTypeId = :patnerRT];
            
           List<Account> listVenderAccRecords = [Select id, Name, WC_Authorization_AYS_RMS__c, WC_Claimer_Category__c,WC_Claimer_Class__c,WC_Customer_Name__r.WC_Country__c,
                                            WC_Customer_Name__r.WC_Home_Address__CountryCode__s,WC_Credit_Exchange_allowed__c,WC_Customer_Name__c,
                                            WC_Group_Code__c,WC_Home_Address__City__s,WC_Home_Address__CountryCode__s,WC_Home_Address__PostalCode__s,WC_Home_Address__StateCode__s,
                                            WC_Home_Address__Street__s,WC_Customer_Name__r.WC_Language__c,WC_Physical_Exchange_allowed__c,RecordType.Name,WC_Reporting_Organization__c,
                                            WC_Sales_Area__c,WC_Sales_Area__r.WC_Distribution_Channel__c, WC_SAP_Identification__c, WC_Ship_To_Partner__c,WC_Start_Date__c,WC_Status__c
                                            FROM Account where RecordTypeId = :vendorRT];
            if(!listClaimerRecords.isEmpty()){
                listClaimerRecords[0].WC_Home_Address__Street__s='Test Street';
                listClaimerRecords[1].WC_Home_Address__Street__s='Test Street'; 
            }
            update listClaimerRecords;
            
            if(!listVenderAccRecords.isEmpty()){
                listVenderAccRecords[0].WC_Home_Address__Street__s='Test Street';
                listVenderAccRecords[1].WC_Home_Address__Street__s='Test Street';
              }
            update listVenderAccRecords;
            
            if(!listPartnerRecords.isEmpty()){
                listPartnerRecords[0].WC_Home_Address__Street__s='Test Street';
                listPartnerRecords[1].WC_Home_Address__Street__s='Test Street';
            }
            update listPartnerRecords;
            Test.stopTest();
            
        }
    }
}