@isTest(SeeAllData=false)
public class B2C_WorkOrderInformationIteratorTest
{
    static testMethod void testWO()
    {
        test.startTest();
        set<Id> caseId =  new set<Id>();
        Map<Id,Boolean> mapCase = new Map<Id,Boolean>();
        Account pAcc = B2C_TestDataUtility.getPersonAcc();      
            Account workShop = B2C_TestDataUtility.getWorkShop();
            product2 prod = B2C_TestDataUtility.getWOProd();
            Asset dAsset = B2C_TestDataUtility.getWOAsset(pAcc, prod);

            recordType prodRT = [select id, name from recordType where sObjectType = 'Case' and DeveloperName = 'Consumer_Lifestyle'];
            //case woCase = [select id, caseNumber from case where accountid != null and AssetId != null and Work_Order_No__c != null and recordTypeID =: prodRT.id limit 1];
            B2C_WorkOrderClass.WorkOrderWrapperObject newWOInfo = new B2C_WorkOrderClass.WorkOrderWrapperObject();
            newWOInfo = B2C_TestDataUtility.workOrderInfo(newWOInfo);

            Account peracc= new Account();
            peracc.LastName = 'TestLastName';
            peracc.Permission_Granted__c= 'TestPermission';
            peracc.Salutation= 'Mr';
            peracc.FirstName= 'TestFirstName';
            peracc.PersonEmail= 'a@b.com';
            peracc.PersonOtherCountry= 'United States';
            peracc.PersonOtherStreet= 'test street';
            peracc.PersonOtherPostalCode= '12345';
            peracc.PersonOtherCity= 'Test city';
            peracc.Language__c = 'Bosnian';
            peracc.PersonOtherState= 'California';
            peracc.PersonHomePhone = '3547464537';
            peracc.PersonMobilePhone = '9876543210';
            peracc.Fax= '789456';
            peracc.Tax_Number__c= 'test';
            insert peracc;
            
            //WorkShop Account
            Account acc= new Account();
            acc.Name = 'Test';
            acc.BillingStreet = 'Test Street';
            acc.BillingPostalCode = '12345';
            acc.BillingCity = 'Test city';
            acc.Phone = '7564736456';
            acc.Other_Email__c = 'a@b.com';
            acc.Language__c = 'Bosnian';
            acc.Type = 'Workshop';
            acc.Inactive__c = False;
            insert acc;
            
            Asset ass= new Asset();
            ass.name='Test asset';
            ass.accountid=peracc.id;
            ass.SerialNumber= '12345';
            ass.PurchaseDate= System.Today();
            ass.Extended_Warranty__c= True;
            ass.Contract_Number__c = '5463746534';
            insert ass;    
            
            Product2 pro= new Product2();
            pro.ProductCode= '58PFL9956H/12';
            pro.Product_Country__c= 'ES';
            pro.Brand__c= 'Lenovo';
            pro.Name= '58PFL9956H/12';
            insert pro;
        
            Case c1= new Case();
            
            c1.Accountid= peracc.id;
            c1.Productid= pro.id;
            c1.Origin = 'Phone';
            c1.Status = 'New';
            c1.Assetid= ass.id;
            c1.Workshop__c = acc.id;
            c1.Work_Order_Type__c = 'Repair';
            c1.Work_Order_No__c = '12345';
            c1.Forwarder_Data__c = 'TestForward';
            c1.Tracking_Number__c= '12345';
            c1.Work_Order_Creation_Date__c= System.Today();
            c1.External_Work_Order_Number__c= '12345';
            c1.Work_Order_Warranty__c= 'Leniancy';
            c1.Service_Scenario__c= 'Carry In';
            c1.Error_Description__c= 'TestError';
            c1.Appointment_Date__c= System.today();
            c1.Appointment_Time__c= '8';
            c1.Refund_Amount__c= NULL;
            c1.Consumer_Contribution_Amount__c= 98745;
            c1.Currency_Code__c= 'AED';
            c1.Work_Order_Status__c= 'C35 – Notification';
            c1.External_Comments__c= 'Test comment';
            c1.Internal_Comments__c= 'Test commnet';
            c1.Condition_Code__c= 'Test Condition';
            c1.Symptom_Code__c= 'Test symptom';
            c1.Repair_Code__c= 'Test repair';
            c1.Replacement_Order_Status__c='R55 - Product Shipped';
            c1.Ship_To_Consumer__c=True;
            c1.External_Work_Order_Number__c = '1234';
            insert c1;
            
            caseId.add(c1.Id);
            mapCase.put(c1.Id, false);
            
    
            
            B2C_CaseDAO.insertNewCase(newWOInfo,c1);
            B2C_WorkorderInvokeServiceGCS.sendGCSRequest(caseId, mapCase);
            B2C_ReplacementOrderInvokeService.sendReplacementOrderRequest (c1.Id); 
            test.stopTest();
            
     }
     static testMethod void test_WorkOrderIteratorOutBoundSAP() 
     {
        List<B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject> woInfoList = new List<B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject>();
        B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject woInfo = new B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject();
        woInfo.mainDataBatchDocumenttype = 'PAR';
        woInfo.mainDataCustomerIDCall = '';
        woInfo.mainDataIncidentNumberCall = '00123223';
        woInfo.mainDataIncidentNumberManufacturer = 'RO160-0000033986';
        woInfo.mainDataSystemResultInfo = '1234';
        woInfo.ownerAddressDataContactPhone = '6656776765';
        woInfo.ownerAddressDataCountry = 'IN';
        woInfo.ownerAddressDataCustomerGroup = 'D';
        woInfo.ownerAddressDataFirstName = 'Test';
        woInfo.ownerAddressDataName = 'AccountTest';
        woInfo.ownerAddressDataSocialFiscalnumber = '47864';
        woInfo.ownerAddressDataState = 'Maharashtra';
        woInfo.ownerAddressDataStreet = '312';
        woInfo.ownerAddressDataZipcode = '411057';
        woInfo.productDataProductTypeNumber = '01465 BLACK W';
        woInfo.productDataSecondSerialNumber = '7687664532';
        woInfo.productDataSerialNumber = '1231231';
        woInfo.repairDataCallCenterAgentID = '';
        woInfo.repairDataErrorDescription = 'Test the comment';
        woInfo.repairDataErrorRepairCode = '231';
        woInfo.repairDataHandlingCustomerGroup = 'D';
        woInfo.repairDataHandlingType = 'Home Service';
        
        woInfoList.add(woInfo);
        B2C_WorkOrderInformationIterator.WorkOrderIteratorOutBoundSAP(woInfoList,'test');
        
     }
}