/*===================================================================================
* Class :           WC_TestDataFactory 
* Author :          Nikhil Patle
* Version :         1.0
* Description :     
* Created Date :    27-Aug-2024
* Iteration :       1 
* Date Modified             Modified By             Description of the update
==================================================================================*/
@isTest
public class WC_TestDataFactory {
    Static Id patnerRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
    Static Id busineAccRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();
    Static Id customerRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
    Static Id claimerRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Claimer').getRecordTypeId();
    Static Id vendorRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Vendor').getRecordTypeId();
    Static string name =   'Test Customer Account';      
    Static string lang = 'Dutch';
    Static string partnerFun  = 'WE';
    Static string sapIdentification = '101161392';
    
    //Create a Account record for 'Customer' Record Type.-
    Public Static List<Account> createAccountForCustomerRT(Boolean doInsert, Integer noOfRecords){
        List<Account> accList = new List<Account>();
        
        for(Integer counter = 0; counter < noOfRecords ; counter++){
            Account objCustomerAccount = new Account();
            objCustomerAccount.name = name +counter;
            objCustomerAccount.RecordTypeId = customerRT;
            objCustomerAccount.WC_Home_Address__CountryCode__s = 'IN';
            objCustomerAccount.WC_Home_District__c = 'Pune';
            objCustomerAccount.WC_Home_Address__StateCode__s = 'MH';
            objCustomerAccount.WC_Home_Address__PostalCode__s = '411057';
            objCustomerAccount.WC_Home_Address__City__s = 'Pune';
            objCustomerAccount.WC_Home_Address__Street__s = 'Hinjewadi';
            objCustomerAccount.WC_Group_Code__c = 'GRUP';
            objCustomerAccount.Tax_Number__c = '123';
            objCustomerAccount.WC_Customer_Classification_Code__c = 'C1';
            objCustomerAccount.WC_Reporting_Organization__c = 'PH';
            objCustomerAccount.Language__c = lang;
            objCustomerAccount.WC_Deletion_Flag__c = False;
            objCustomerAccount.WC_Country__c = 'US';           
            objCustomerAccount.WC_SAP_Identification__c = sapIdentification +counter;
            objCustomerAccount.WC_Claimer_Class__c = 'Class A';
            objCustomerAccount.WC_Deletion_Flag_for_Master_Record_CCL__c = False;
            objCustomerAccount.WC_Block_Key_for_Payment__c = 'C1';
            accList.add(objCustomerAccount);
        }
        if(doInsert){
            Insert accList;
        }
        return accList;
    }
    
    //Create a Sales Area Record.-
    Public Static List<WC_Sales_Area__c> createSalesArea(Boolean doInsert, Integer noOfRecords){
        List<Account> getCustAcc = createAccountForCustomerRT(True, noOfRecords);
        List<WC_Sales_Area__c> lstSA= new List<WC_Sales_Area__c>();     
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Sales_Area__c objSalArea = new WC_Sales_Area__c();  
            objSalArea.WC_Company_Code__c = 'US18';
            objSalArea.WC_deletion_flag__c = False;
            objSalArea.WC_Sales_Organization__c = 'US18';
            objSalArea.WC_Distribution_Channel__c = '05';
            objSalArea.WC_Division__c = 'PH';
            objSalArea.WC_Order_Block_Sales_Organization__c = 'OB';
            objSalArea.WC_Customer_Id__c = getCustAcc[counter].Id;
            objSalArea.WC_Customer_delivery_block_sales_area__c = 'Delivery Block';         
            objSalArea.WC_Shipping_Conditions__c = 'OK';
            objSalArea.WC_BillingBlockForCustomer_Sales_dist__c = 'Sales Dist';
            objSalArea.WC_Sales_block_for_customer_sales_area__c = 'Sales Area';
            objSalArea.WC_Posting_block_for_company_code__c = ' Company Code';
            objSalArea.WC_DeletionBlockMasterRec_CompCodeLevel__c = 'Code Level';
            lstSA.add(objSalArea);        
        }
        if(doInsert){
            Insert lstSA;
        } 
        return lstSA;     
    }
    
    //Create a Account record for 'Partner' Record Type.-
    public Static List<Account> createAccountForPartnerRT(Boolean doInsert, Integer noOfRecords){
        List<WC_Sales_Area__c> getSalAreaId = createSalesArea(True, noOfRecords); //getting Sales Area & customer record Id.
        List<Account> accList = new List<Account>();
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            Account objPartnerAccount = new Account();
            objPartnerAccount.name = 'Test Partner Account '+counter;
            objPartnerAccount.WC_PartnerID__c = 'C111';
            objPartnerAccount.WC_Deletion_Flag__c = False;
            objPartnerAccount.WC_Partner_Function__c = partnerFun;
            objPartnerAccount.RecordTypeId = patnerRT;
            objPartnerAccount.WC_Sales_Area__c = getSalAreaId[counter].Id;
            objPartnerAccount.WC_Default_Partner__c = true;
            objPartnerAccount.WC_Customer_Name__c = getSalAreaId[counter].WC_Customer_Id__c;
            objPartnerAccount.WC_SAP_Identification__c = sapIdentification +counter;
            objPartnerAccount.Language__c = lang;
            objPartnerAccount.WC_Home_Address__CountryCode__s = 'IN';
            objPartnerAccount.WC_Home_Address__StateCode__s = 'MH';
            objPartnerAccount.WC_Home_Address__PostalCode__s = '411057';
            objPartnerAccount.WC_Home_Address__City__s = 'Pune';
            objPartnerAccount.WC_Home_Address__Street__s = 'Hinjewadi';
            objPartnerAccount.WC_Home_District__c = 'CH';
            
            accList.add(objPartnerAccount);            
        } 
        if(doInsert){
            Insert accList;
        }
        return accList;
    }
    
    //Create a Account record for 'Vendor' Record Type.=
    Public Static List<Account> createAccountForVendorRT(Boolean doInsert, Integer noOfRecords){
        List<Account> getPatnerAcc = createAccountForPartnerRT(True ,noOfRecords);
        List<Account> accList = new List<Account>();
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            system.debug('Inside For loop');
            Account objVendorAccount = new Account();
            objVendorAccount.name = 'Test Vendor Account '+counter;
            objVendorAccount.RecordTypeId = vendorRT;
            objVendorAccount.WC_Customer__c = getPatnerAcc[counter].WC_Customer_Name__c;
            objVendorAccount.WC_Group_Code__c = '1234';
            objVendorAccount.WC_Partner_Function__c = partnerFun;
            objVendorAccount.WC_SAP_Identification__c =  sapIdentification +counter;
            accList.add(objVendorAccount);
        }
        if(doInsert){
            insert accList;
        }
        system.debug('outside For loop'+accList[0].Id);
        return accList;
    }
    
    //Create a Account record for 'Claimer' Record Type.
    Public Static List<Account> createAccountForClaimerRT(Boolean doInsert, Integer noOfRecords){
        List<Account> getVendorAcc = createAccountForVendorRT(True, noOfRecords); 
        List<Account> accList = new List<Account>();
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            Account objClaimerAccount = new Account();
            objClaimerAccount.name = 'Test Claimer Account '+counter;
            objClaimerAccount.RecordTypeId = claimerRT;
            objClaimerAccount.WC_Authorization_AYS_RMS__c = 'Dealer';
            objClaimerAccount.WC_Claimer_Category__c = 'CA05';
            objClaimerAccount.WC_Group_Code__c = 'Y001';
            objClaimerAccount.WC_Country__c = 'US';
            objClaimerAccount.WC_Vendor__c = getVendorAcc[counter].Id;
            objClaimerAccount.WC_Customer__c = getVendorAcc[counter].WC_Customer__c;
            objClaimerAccount.WC_Status__c = 'Active';           
            objClaimerAccount.WC_Reporting_Organization__c ='PH';    
            objClaimerAccount.WC_Start_Date__c = System.today();
            objClaimerAccount.WC_SAP_Identification__c =  sapIdentification +counter;
            objClaimerAccount.WC_Partner_Function__c = partnerFun;
            objClaimerAccount.WC_Credit_Exchange_allowed__c = True;
            objClaimerAccount.WC_Start_Date__c = System.today();
            objClaimerAccount.WC_Return_Process__c = True;
            objClaimerAccount.WC_Authorization_Process__c = true;
            objClaimerAccount.WC_NTF_Check__c=true;
            objClaimerAccount.WC_SPM_Customer_Group__c = 'APS';
            accList.add(objClaimerAccount);   
        }
        if(doInsert){
            insert accList;
        }
        system.debug('Outside For Loop'+accList[0].Id);
        return accList;
    }   
    
    //Create a Account record for 'Business Account' Record Type.-
    Public Static List<Account> createAccountForBusAccRT(Boolean doInsert, Integer noOfRecords){
        List<Account> accList = new List<Account>();
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            Account objBusinessAccount = new Account();
            objBusinessAccount.name = 'Test Buisness Account '+ counter;
            objBusinessAccount.RecordTypeId = busineAccRT;
            objBusinessAccount.WC_Home_Address__CountryCode__s = 'IN';
            objBusinessAccount.WC_Country__c = 'IN'; 
            objBusinessAccount.WC_Claimer_Class__c = 'Class A';
            objBusinessAccount.WC_Reporting_Organization__c = 'PH';
            accList.add(objBusinessAccount);
            system.debug('no of accountsssss');
        }
        if(doInsert){
            insert accList;
        }
        return accList;
    }
    
    //create a Product Hierarchy Record.
    public Static List<WC_Product_Hierarchy__c> createProductHierarchy(Boolean doInsert, Integer noOfRecords){
        List<WC_Product_Hierarchy__c> productHirarchyList = new List<WC_Product_Hierarchy__c>();
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Product_Hierarchy__c objPH = new WC_Product_Hierarchy__c();
            objPH.WC_Status__c = 'Active';
            objPH.WC_Prod_Hier__c = '10421071BV70995'+counter;
            objPH.WC_PD__c = '0900';
            objPH.WC_BU__c = '3439';
            objPH.WC_MAG__c = 'X10';
            objPH.WC_AG__c = '2863';
            objPH.WC_BG__c = '6801';
            objPH.WC_Reporting_Organization__c = 'PH';
            objPH.WC_BG_Description__c = 'PH Service Parts';
            objPH.WC_MAG_Description__c = 'Service Undivided';
            objPH.WC_AG_Description__c = 'PH Service HSS Undivided';
            objPH.WC_BU_Description__c = 'Service Undivided';
            productHirarchyList.add(objPH);
        }
        if(doInsert){
            Insert productHirarchyList;
            system.debug('Product Hierarchy Created = '+productHirarchyList[0].Id);
        }
        return productHirarchyList;
    }
    
    //Create a Product Group Record.-
    Public Static List<WC_Product_Group__c> createProductGroup(Boolean doInsert, Integer noOfRecords){
        List<WC_Product_Group__c> productGrpList = new List<WC_Product_Group__c>();
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Product_Group__c objPG = new WC_Product_Group__c();
            objPG.Name = 'Test Product Group '+ counter;
            objPG.WC_Description__c = 'Created PG';
            productGrpList.add(objPG);
        } 
        if(doInsert){
            Insert productGrpList;
        }
        return productGrpList;
        
    }
    
    //Create a Master Product Record. -
    Public Static List<Master_Product__c> createMasterProd(Boolean doInsert, Integer noOfRecords ){
        List<Master_Product__c> masterProList = new List<Master_Product__c>();
        List<WC_Product_Group__c> lstPrGroup = createProductGroup(True, noOfRecords);
        List<WC_Product_Hierarchy__c> getProductHirarchy = createProductHierarchy(True, noOfRecords);
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            Master_Product__c objMP = new Master_Product__c();
            objMP.Name = 'Basic Material '+ counter;
            objMP.WC_Model_Number__c = '1150X/45';
            objMP.WC_Product_Hierarchy__c = getProductHirarchy[counter].Name;
            objMP.Main_Article_Group_Code__c = 'E01';
            objMP.WC_Product_Group__c= lstPrGroup[counter].Id;            
            system.debug('get PH ID = '+getProductHirarchy[0].Id);
            masterProList.add(objMP);
        }
        if(doInsert){
            Insert masterProList;
           system.debug('Get Master Product Id = '+masterProList[0].Id); 
        }
        return MasterProList;
    }
    
    //create SAP Product Reference Record.
    public Static List<WC_SAP_Product_Reference__c> createSAPProdReference(boolean doInsert, Integer noOfRecords){
        List<WC_SAP_Product_Reference__c> lstSAP = new List<WC_SAP_Product_Reference__c>();
        List<Master_Product__c> getMasterProduct = createMasterProd(true, noOfRecords);
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_SAP_Product_Reference__c objSAP = new WC_SAP_Product_Reference__c();
            objSAP.Name = 'Test SAP'+counter;
            objSAP.WC_Model_Number__c = getMasterProduct[counter].Id;
            objSAP.CurrencyIsoCode = 'USD';
            objSAP.WC_Material_Group__c = '32000000';
            objSAP.WC_Material_Type__c = 'Y001';
            objSAP.WC_Model_Description__c = 'BBRQ1150/40T03 RQ1150/40 UNIQ. UPC HD';
            objSAP.WC_Hazardous_Material_Number__c = 'M1542';
            objSAP.WC_Flag_for_Deletion_at_Client__c = True;
            objSAP.WC_Category_of_International_Article_Num__c = '87654';
            objSAP.WC_Main_EAN__c = 'Main EAN';
            lstSAP.add(objSAP);
        }
        if(doInsert){
            Insert lstSAP;
        }
        return lstSAP;
    } 
    
    //create Price Sales Area Record.
    public Static List<WC_Price_Sales_Area__c> createPriceSalesArea(boolean doInsert, Integer noOfRecords){
        List<WC_Price_Sales_Area__c> priceSalesAreaList = new List<WC_Price_Sales_Area__c>();
        List<WC_SAP_Product_Reference__c> getSAPProductReference = createSAPProdReference(True, noOfRecords);
         
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Price_Sales_Area__c objPSA = new WC_Price_Sales_Area__c();
            objPSA.WC_Division__c ='PH';
            objPSA.WC_Type__c = 'Product Sales Area';
            objPSA.WC_Distribution_Channel__c = 'dc';
            objPSA.WC_Sales_Organization__c = 'SO';
            objPSA.WC_Material_Name__c = getSAPProductReference[counter].Id;
            objPSA.WC_Assignment_group__c = 'AG';
            objPSA.WC_DChain_Specification_Status__c = '10';
            objPSA.WC_Flag_for_Deletion_at_DistrChainLevel__c = false;
            objPSA.WC_Date_from_Distr_chain_spec_mat_Valid__c = System.today();
            objPSA.WC_Sales_Unit__c = 'UNT';
            objPSA.WC_Status_Date__c = System.today();
            priceSalesAreaList.add(objPSA);
        }
        if(doInsert){
            Insert priceSalesAreaList;
        }
        return priceSalesAreaList;
    } 
    
    //Create Product Service Policy Record. -
    Public Static List<WC_Product_Service_Policy__c> createProductServicePolicy(Boolean doInsert, Integer noOfRecords){
        List<WC_Product_Service_Policy__c> productServicePolicyList = new List<WC_Product_Service_Policy__c>();
        List<Master_Product__c> getMasterProduct = createMasterProd(true, noOfRecords);
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Product_Service_Policy__c objPSP = new WC_Product_Service_Policy__c();
            objPSP.WC_Service_Policy__c = 'Repair';
            objPSP.WC_Country__c = 'IN';
            objPSP.WC_Master_Product__c = getMasterProduct[counter].Id;
            productServicePolicyList.add(objPSP);            
        }
        if(doInsert){
            Insert productServicePolicyList;
            system.debug('Product Service Policy Record ID = '+productServicePolicyList[0].Id);
        } 
        return productServicePolicyList;     
    }
    
    //Create a Product Group Country Record. -
    Public Static List<WC_Product_Group_Country__c> createProductGroupCountry(Boolean doInsert, Integer noOfRecords){
        List<WC_Product_Group_Country__c> lstPGC = new List<WC_Product_Group_Country__c>();
        List<WC_Product_Group__c> lstPrGroup = createProductGroup(True, noOfRecords);
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            system.debug('Inside For Loop');
            WC_Product_Group_Country__c objpgc = new WC_Product_Group_Country__c();
            objpgc.Name = 'Test PGC '+counter;
            objpgc.WC_Product_Group__c = lstPrGroup[counter].Id;
            objpgc.WC_Leniency_Period__c = 10;
            objpgc.WC_Pipeline_Without_Purchase_Proof__c = 6;
            objpgc.WC_Country__c = 'IN';
            objpgc.WC_Warranty_Period_Months__c = 24;
            objpgc.WC_Pipeline_months__c = 24;
            objpgc.WC_Service_Policy__c = 'Exchange';
            objpgc.WC_Additional_Warranty__c = 6;
            objpgc.WC_Pipeline_Distribution_channel_03__c = 0;
            objpgc.WC_Pipeline_Distribution_channel_04__c = 2;
            objpgc.WC_Pipeline_Distribution_channel_05__c = 2;
            objpgc.WC_Pipeline_Distribution_channel_90__c = 2;  
            lstPGC.add(objpgc);
        }
        if(doInsert){
            Insert lstPGC;
        }
        system.debug('outside For Loop' +lstPGC);
        return lstPGC;
    }
    
    //Create Claimer Class Record. - 
    public Static List<WC_Claimer_Class__c> createClaimerClass(Boolean doInsert, Integer noOfRecords){
        List<WC_Claimer_Class__c> claimerClassList = new List<WC_Claimer_Class__c>();
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Claimer_Class__c objClaimerClass = new WC_Claimer_Class__c();
            objClaimerClass.Name = '54hh' +counter;
            objClaimerClass.WC_Claimer_Class_Code__c = '4234';
            objClaimerClass.WC_Cluster__c = 'BENELUX';
            objClaimerClass.WC_Country__c = 'BE';
            objClaimerClass.WC_Region__c = 'PH Central & Eastern Europe Region';
            objClaimerClass.WC_Description__c = 'Test Description';
            claimerClassList.add(objClaimerClass);
        }
        if(doInsert){
            Insert claimerClassList;
            system.debug('Claimer Class ID = '+claimerClassList[0].Id);
        }
        return claimerClassList;
    }
    
    //Create Associated Product Group Record. -
    public Static List<WC_Associated_Product_Group__c> createAssociateProdGrp(Boolean doInsert, Integer noOfRecords){
        List<WC_Associated_Product_Group__c> associateProGrpList = new List<WC_Associated_Product_Group__c>();
        List<WC_Claimer_Class__c> getClaimerClass = createClaimerClass(true, noOfRecords);
        List<WC_Product_Group_Country__c> getProGroupCountry =  createProductGroupCountry(true, noOfRecords);
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Associated_Product_Group__c objAssProductGrp = new WC_Associated_Product_Group__c();
            objAssProductGrp.WC_Start_Date__c = date.parse('7/29/2024');
            objAssProductGrp.WC_Claimer_Class__c = getClaimerClass[counter].Id;
            objAssProductGrp.WC_Product_Group_Country__c = getProGroupCountry[counter].Id;
            objAssProductGrp.WC_Small_Material_In_Warranty__c = 78.00;
            objAssProductGrp.WC_Small_Material_Out_of_Warranty__c = 65.00;
            objAssProductGrp.WC_Credit_Percent_for_Exchange__c = 0;
            objAssProductGrp.WC_Handling_IW_Allowance_For_Exchange__c = 0.00;    
            objAssProductGrp.WC_Handling_IW_Allowance_For_Repair__c = 0.00;
            objAssProductGrp.WC_Handling_IW_Allowance_for_Collection__c = 0.00;
            objAssProductGrp.WC_Handling_IW_Allowance_for_Refund__c = 0.00;
            objAssProductGrp.WC_Labr_IW_Allowance_When_Price_Greater__c = 0.00;
            objAssProductGrp.WC_Labour_IW_Amount_Field_Repair__c = 0.00;
            objAssProductGrp.WC_Handling_OOW_Allowance_For_Exchange__c = 0.00;
            objAssProductGrp.WC_Handling_OOW_Allowance_For_Repair__c = 0.00;
            objAssProductGrp.WC_Handling_OOW_Allowance_for_Collection__c = 0.00;
            objAssProductGrp.WC_Handling_OOW_Allowance_for_Refund__c =0.00;
            objAssProductGrp.WC_Labr_OOW_Allowance_When_Price_Greater__c = 0.00;
            objAssProductGrp.WC_Labour_OW_Amount_Field_Repair__c = 0.00;
            associateProGrpList.add(objAssProductGrp);
        }       
        if(doInsert){
            Insert associateProGrpList;
            system.debug('Associate Product Group Id = '+associateProGrpList[0].Id);
        }
        return associateProGrpList;
    }  
    
    //Create Additional Cost Category Record. -
    public Static List<WC_Additional_Cost_Category__c> createAddCostCategory(Boolean doInsert, Integer noOfRecords){
        List<WC_Additional_Cost_Category__c> addCostList = new  List<WC_Additional_Cost_Category__c>();
        List<WC_Associated_Product_Group__c> getAssociateProductGroup = createAssociateProdGrp(true, noOfRecords);
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Additional_Cost_Category__c objAddCos = new WC_Additional_Cost_Category__c();
            objAddCos.WC_Additional_Cost_Category__c = 'SC02';
            objAddCos.WC_Associated_Product_Group__c = getAssociateProductGroup[counter].Id;
            addCostList.add(objAddCos);
        }
        if(doInsert){
            Insert addCostList;
            system.debug('Getting ACC Id = '+addCostList[0].Id);
        }
        return addCostList;
    }
    
    //Create a Purchase Organization Record. -
    Public Static List<WC_Purchase_Organization__c> createPurchaseOrg(Boolean doInsert, Integer noOfRecords, Id partnerAccId){
        List<WC_Purchase_Organization__c> lstPO = new List<WC_Purchase_Organization__c>();
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Purchase_Organization__c objPO = new WC_Purchase_Organization__c();
            objPO.WC_Purchasing_Group__c = '002';
            objPO.WC_Vendor_Id__c = partnerAccId;
            objPO.WC_Company_Code__c = 'AE11';
            lstPO.add(objPO);  
        }
        if(doInsert){
            Insert lstPO;
            system.debug('Get Purchase Organization Id = '+lstPO[0].Id);
        }
        return lstPO;
    }
    
    
    //Create a Claim Record. -
    public Static List<wc_Claim__c> createClaim(Boolean doInsert, Integer noOfRecords){
        List<wc_Claim__c> claimList = new List<wc_Claim__c>();
        List<Master_Product__c> getMasterProduct = createMasterProd(True, noOfRecords);      
        List<Account> getClaimerAcc =createAccountForClaimerRT(true, noOfRecords);
        List<Account> getAccId = createAccountForPartnerRT(true, noOfRecords);
        List<Q_R_Symptom_Coding__c> getSymptomId = createSymptomCoding(True, noOfRecords);
        
        for(Integer counter= 0; counter < noOfRecords; counter++){  
            wc_Claim__c objClaim = new wc_Claim__c();
            objClaim.Name = 'Test Claim ' +counter;
            objClaim.WC_of_Units__c = 1;
            objClaim.WC_Value__c = 2;
            objClaim.WC_Weight__c = 8.90;
            objClaim.WC_Package_Type__c = 'Crate';
            objClaim.WC_Exchange_by_Product__c = getMasterProduct[counter].Id;
            objClaim.WC_Date_Received_From_Consumer__c = date.parse('8/15/2024');
            objClaim.WC_Date_Received_by_repairer__c = System.today();
            objClaim.WC_Product_Model__c = getMasterProduct[counter].Id;
            objClaim.WC_Summary__c = 'Consumer Complaint';
            objClaim.WC_Dealer_Sold_To_Identification__c = getAccId[counter].Id;
            objClaim.WC_Dealer_Ship_To_Identification__c =  getAccId[counter].Id;
            objClaim.WC_Dealer_Seller_To_Identification__c =  getAccId[counter].Id;
            objClaim.WC_Production_number__c = '2223'; 
            objClaim.Account__c = getClaimerAcc[counter].Id; 
            objClaim.WC_Q_R_Symptom_Coding_Id__c = getSymptomId[counter].Id;
            objClaim.WC_Symptom_Code_1__c = 'SP0002';
            objClaim.WC_Symptom_Code_2__c = 'SP0001';
            objClaim.WC_Symptom_Code_3__c = 'SP0007';
            claimList.add(objClaim);    
        }
        if(doInsert){
            Insert claimList;
        }
        system.debug('Outside For Loop = '+claimList[0].Id);
        return claimList;
    }
    
    //Create claim Additional cost Category.
    public Static List<WC_Claim_Additional_Cost_Category__c> createClaimAddCostCategory(Boolean doInsert, Integer noOfRecords){
        List<WC_Claim_Additional_Cost_Category__c> lstCACC = new List<WC_Claim_Additional_Cost_Category__c>();
        List<wc_Claim__c> getClaimId = createClaim(true, noOfRecords);
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Claim_Additional_Cost_Category__c objCACC = new WC_Claim_Additional_Cost_Category__c();
            objCACC.WC_Claims__c = getClaimId[counter].id;
            objCACC.WC_Charging_Type__c = 'SC01';
            lstCACC.add(objCACC);
        }
        return lstCACC;
    }
   
    //create Claim Reimbursment Record.-
    public Static List<WC_ClaimReimbursement__c> createClaimReimbursement(Boolean doInsert, Integer noOfRecords){
        List<WC_ClaimReimbursement__c> claimRemList = new List<WC_ClaimReimbursement__c>();
        List<WC_Claim__c> getClaimId = createClaim(true, noOfRecords);
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_ClaimReimbursement__c objClaimRem = new WC_ClaimReimbursement__c();
            objClaimRem.WC_Claims__c = getClaimId[counter].Id;
            objClaimRem.WC_Labour_Charges__c = 521.89;
            objClaimRem.WC_Handling_Repair_Charges__c = 888.30;
            objClaimRem.WC_Spare_Part_charges__c = 863.30;
            objClaimRem.WC_Additional_Cost_Categories_Charges__c = 626.66;
            objClaimRem.WC_Spare_Part_CoNQ__c = 436.27;
            objClaimRem.WC_List_Price__c = 116.71;
            objClaimRem.WC_Net_Price__c = 711.21;
            objClaimRem.WC_Inter_Company_Price__c = 396.32;
            objClaimRem.WC_Conversion_Rate__c = 0.54465;
            objClaimRem.WC_Product_Cost__c = 0.94;
            objClaimRem.WC_Handling_Product_Exchange_Charges__c = 842.97;
            objClaimRem.WC_Home_Service_charges__c = 526.36;
            objClaimRem.WC_Small_Material_Charges__c = 894.83;
            objClaimRem.WC_Handling_Voucher_Charges__c = 459.25; 
            objClaimRem.WC_Handling_Collection_Point_charges__c =729.24;
            objClaimRem.WC_Transport_Charges__c = 316.97;
            objClaimRem.WC_Factory_Cost_Price_Plus__c = 782.90;
            objClaimRem.WC_Handling_Refund_Charges__c = 827.51;
            claimRemList.add(objClaimRem);
            
        }
        if(doInsert){
            Insert claimRemList;
            system.debug('Claim Reimbursement Id = '+claimRemList[0].Id);
        }
        return claimRemList;
    }
    
    //Create Claim Repair Data Record
    public Static List<WC_Claim_Repair_Data__c> createClaimRepairData(Boolean doInsert, Integer noOfRecords){
        List<WC_Claim_Repair_Data__c> claimRepairDataList = new List<WC_Claim_Repair_Data__c>();
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            WC_Claim_Repair_Data__c objClaimRD = new WC_Claim_Repair_Data__c();
            objClaimRD.WC_Condition__c = 'OK';
            claimRepairDataList.add(objClaimRD);
        }
        if(doInsert){
            Insert claimRepairDataList;
        }
        return claimRepairDataList;
    }
    
    //Create Symptom Coding Record. -
    public Static List<Q_R_Symptom_Coding__c> createSymptomCoding(Boolean doInsert, integer noOfRecords){
        List<Q_R_Symptom_Coding__c> symptomCodingList = new List<Q_R_Symptom_Coding__c>();
        
        for(Integer counter= 0; counter < noOfRecords; counter++){
            Q_R_Symptom_Coding__c objQRSymC = new Q_R_Symptom_Coding__c();
            objQRSymC.Name = 'Test Symptom Coding'+counter;        
            symptomCodingList.add(objQRSymC);
        }  
        if(doInsert){
            Insert symptomCodingList;
            system.debug('QR ID = '+symptomCodingList[0].Id);
        }
        return symptomCodingList;
        
    }
    
    //Create Callout Configuration Record
    public static List<WC_CalloutConfigurations__c> createCalloutConfig(Boolean doInsert){
        List<WC_CalloutConfigurations__c> lstCC=new List<WC_CalloutConfigurations__c>();
        
        WC_CalloutConfigurations__c objCC = new WC_CalloutConfigurations__c();
        objCC.Base_URL__c='callout:Material_Price_Stock_Token';
        objCC.Client_Id__c='TestClientId';
        objCC.Client_Secret__c='TestClientSecret';
        objCC.End_Point_URL__c='/oauth2/v2.0/token';
        objCC.Grant_Type__c='client_credentials';
        objCC.Header_Content__c='application/x-www-form-urlencoded';
        objCC.Name='MaterialPriceStockToken';
        objCC.Scope__c='api://itaap-digitalit-material-price-stock-non-prod/.default';
        lstCC.add(objCC);
        
        WC_CalloutConfigurations__c objCC1 = new WC_CalloutConfigurations__c();
        objCC1.Base_URL__c='callout:Material_Price_Stock'; 
        objCC1.Correlation_Id__c='123-456-789';
        objCC1.End_Point_URL__c='/digitalit/wcms-material-price-stock';
        objCC1.Header_Content__c='application/json';
        objCC1.Name='MaterialPriceStockDigital';
        lstCC.add(objCC1);
        
        if(doInsert){
            insert lstCC;
        }
        return lstCC;
    }
    
}