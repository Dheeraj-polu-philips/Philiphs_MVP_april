/**
@Classname :      B2C_MakeGCSCallout_R55StatusBatchTest
@Description :    This class is written for web service call to B2C_MakeGCSCallout_R55Status batch class.
@Author:          Ajay Chandraferi
@Modified Date : 29th Jan 2016
**/

@isTest(SeeAllData=False)
public with sharing Class B2C_MakeGCSCallout_R55StatusBatchTest{
    @isTest
    static void B2C_MakeGCSCallout_R55StatusTest1()
    {
       //person Account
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
        peracc.PersonOtherState= 'California';
        peracc.PersonHomePhone = '3547464537';
        peracc.Fax= 'Test fax';
        insert peracc;
        
        //WorkShop Account
        Account acc= new Account();
        acc.Name = 'Test';
        acc.BillingStreet = 'Test Street';
        acc.BillingPostalCode = '12345';
        acc.BillingCity = 'Test city';
        acc.Phone = '7564736456';
        acc.Other_Email__c = 'a@b.com';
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
        pro.productcode= '12345';
        pro.Product_Country__c = 'US';
        pro.Brand__c= 'TestBrand';
        pro.Name= 'Test product';
        insert pro;
        System.debug('zqu_SKU'+pro.zqu__SKU__c);
        B2C_CheckRecursive.TNTexecuteonce=true; 
        
        Case c1= new Case();
        c1.Accountid= peracc.id;
        c1.Product__c= pro.id;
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
        c1.Work_Order_Status__c= 'R55 - Product Shipped';
        c1.External_Comments__c= 'Test comment';
        c1.Work_Order_Status_Consumer__c= 'Home service repair';
        c1.Internal_Comments__c= 'Test commnet';
        c1.Condition_Code__c= 'Test Condition';
        c1.Symptom_Code__c= 'Test symptom';
        c1.Repair_Code__c= 'Test repair';
        c1.Replacement_Order_Status__c='R11 - Product Shipped';
        c1.Currency_Code__c='USD';
        c1.Consumer_Contribution_Amount__c=1234;
        c1.External_Work_Order_Number__c='WO-12345';
        c1.Exchange_By_Model__c=pro.Id;
        c1.Claim_ID__c='1234er';
        c1.recordtypeid = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        
        insert c1;
        
        c1.Work_Order_Status__c= 'R57 – Refund - Product will be refunded, finalize repair/exchange';
        update c1;
                             
        set<Id> caseid=new set<Id>();
        caseid.add(c1.id);
                     
       B2C_MakeGCSCallout_R55StatusBatch batch = new B2C_MakeGCSCallout_R55StatusBatch(caseid);       
       Database.executeBatch(batch,1);
        
    }
}