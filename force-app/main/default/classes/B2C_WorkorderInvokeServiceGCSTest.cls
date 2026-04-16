/**
@Classname :      B2C_WorkorderInvokeServiceGCSTest
@Description :    This class is written for web service call to TNT Workshops.
@Author:           Kunal Mannan
**/

@isTest(SeeAllData=False)
public with sharing Class B2C_WorkorderInvokeServiceGCSTest{
    @isTest
    static void B2C_WorkorderInvokeServiceGCSTest()
    {
       //person Account
        Account peracc= new Account();
        peracc.LastName = 'TestLastName1';
        peracc.Permission_Granted__c= 'TestPermission';
        peracc.Salutation= 'Mr';
        peracc.FirstName= 'TestFirstName1';
        peracc.PersonEmail= 'a1@b.com';
        peracc.PersonOtherCountry= 'United States';
        peracc.PersonOtherStreet= 'test street';
        peracc.PersonOtherPostalCode= '12345';
        peracc.PersonOtherCity= 'Test city';
        peracc.PersonOtherState= 'California';
        peracc.PersonHomePhone = '3547464531';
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
               
        Map<Id,Boolean> insertoperation= new Map<Id,Boolean>();
        insertoperation.put(c1.id,true);
    
       B2C_WorkorderInvokeServiceGCS gcs= new B2C_WorkorderInvokeServiceGCS();
       //CaseHistory[] ah =  [Select Field,CaseId from CaseHistory where CaseId  = :CaseId];
       B2C_WorkorderInvokeServiceGCS.sendGCSRequest(CaseId ,insertoperation);
        
    }
    static testMethod void B2C_WorkorderInvokeServiceGCSTest1()
    {
        //Business Account
        Account acc1= new Account();
        acc1.Name = 'Test';
        acc1.BillingStreet = 'Test Street';
        acc1.BillingPostalCode = '12345';
        acc1.BillingCity = 'Test city';
        acc1.BillingState = 'California';
        acc1.BillingCountry = 'United States';
        acc1.Phone = '7564736456';
        acc1.Other_Email__c = 'a@b.com';
        acc1.Type = 'Workshop';
        acc1.Inactive__c = False;
        insert acc1;
        
         Asset ass1= new Asset();
        ass1.name='Test asset';
        ass1.accountid=acc1.id;
        ass1.SerialNumber= '12345';
        ass1.PurchaseDate= System.Today();
        ass1.Extended_Warranty__c= True;
        ass1.Contract_Number__c = '5463746534';
        insert ass1;    
        
        Product2 pro1= new Product2();
        pro1.productcode= '12345';
        pro1.Product_Country__c = 'US';
        pro1.Brand__c= 'TestBrand';
        pro1.Name= 'Test product';
        insert pro1;
        
        B2C_CheckRecursive.TNTexecuteonce=true; 
        
        Case c= new Case();
        c.Accountid= acc1.id;
        c.Product__c = pro1.id;
        c.Origin = 'Phone';
        c.Status = 'New';
        c.Assetid= ass1.id;
        c.Workshop__c = acc1.id;
        c.Work_Order_Type__c = 'Repair';
        c.Work_Order_No__c = '12345';
        c.Forwarder_Data__c = 'TestForward';
        c.Tracking_Number__c= '12345';
        c.Work_Order_Creation_Date__c= System.Today();
        c.External_Work_Order_Number__c= '12345';
        c.Work_Order_Warranty__c= 'Leniancy';
        c.Service_Scenario__c= 'Carry In';
        c.Error_Description__c= 'TestError';
        c.Appointment_Date__c= System.today();
        c.Appointment_Time__c= '8';
        c.Work_Order_Status__c= 'R57 – Refund - Product will be refunded, finalize repair/exchange';
        c.External_Comments__c= 'Test comment';
        c.Internal_Comments__c= 'Test commnet';
        c.Condition_Code__c= 'Test Condition';
        c.Symptom_Code__c= 'Test symptom';
        c.Repair_Code__c= 'Test repair';
        c.Replacement_Order_Status__c='R55 - Product Shipped';
        c.Currency_Code__c='USD';
        c.Consumer_Contribution_Amount__c=1234;
        c.External_Work_Order_Number__c='WO-12345';
        c.Exchange_By_Model__c=pro1.Id;
        c.Claim_ID__c='1234er';
        c.recordtypeid = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        insert c;   
        
        
        boolean IsInsert= false;
        set<Id> caseid=new set<Id>();
        
        caseid.add(c.id);
        Map<Id,Boolean> insertoperation= new Map<Id,Boolean>();
        insertoperation.put(c.id,true);
    
        B2C_WorkorderInvokeServiceGCS gcs= new B2C_WorkorderInvokeServiceGCS();
        B2C_WorkorderInvokeServiceGCS.sendGCSRequest(caseid,insertoperation);
        
   } 
   
   @isTest
   static void B2C_WorkorderInvokeServiceGCS_NoFutureTest(){
     
       //person Account
        Account peracc= new Account();
        peracc.LastName = 'TestLastName2';
        peracc.Permission_Granted__c= 'TestPermission';
        peracc.Salutation= 'Mr';
        peracc.FirstName= 'TestFirstName2';
        peracc.PersonEmail= 'a2@b.com';
        peracc.PersonOtherCountry= 'United States';
        peracc.PersonOtherStreet= 'test street';
        peracc.PersonOtherPostalCode= '12345';
        peracc.PersonOtherCity= 'Test city';
        peracc.PersonOtherState= 'California';
        peracc.PersonHomePhone = '3547464532';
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
        c1.Replacement_Order_Status__c='R55 - Product Shipped';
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
               
        Map<Id,Boolean> insertoperation= new Map<Id,Boolean>();
        insertoperation.put(c1.id,false);
    
       B2C_WorkorderInvokeServiceGCS gcs= new B2C_WorkorderInvokeServiceGCS();
       B2C_WorkorderInvokeServiceGCS.sendGCSRequest_NoFuture(CaseId ,insertoperation);
        
    
   }
   
    @isTest
   static void B2C_WorkorderInvokeServiceGCS_NoFutureTest1(){
     
       //person Account
        Account peracc= new Account();
        peracc.LastName = 'TestLastName3';
        peracc.Permission_Granted__c= 'TestPermission';
        peracc.Salutation= 'Mr';
        peracc.FirstName= 'TestFirstName3';
        peracc.PersonEmail= 'a3@b.com';
        peracc.PersonOtherCountry= 'United States';
        peracc.PersonOtherStreet= 'test street';
        peracc.PersonOtherPostalCode= '12345';
        peracc.PersonOtherCity= 'Test city';
        peracc.PersonOtherState= 'California';
        peracc.PersonHomePhone = '3547464533';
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
        c1.Work_Order_Status__c= 'R57 - Refund';
        c1.External_Comments__c= 'Test comment';
        c1.Work_Order_Status_Consumer__c= 'Home service repair';
        c1.Internal_Comments__c= 'Test commnet';
        c1.Condition_Code__c= 'Test Condition';
        c1.Symptom_Code__c= 'Test symptom';
        c1.Repair_Code__c= 'Test repair';
        c1.Replacement_Order_Status__c='R57 - Product Shipped';
        c1.Currency_Code__c='USD';
        c1.Consumer_Contribution_Amount__c=1234;
        c1.External_Work_Order_Number__c='WO-12345';
        c1.Exchange_By_Model__c=pro.Id;
        c1.Claim_ID__c='1234er';
        c1.Refund_Amount__c = 10;
        c1.recordtypeid = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        
        insert c1;
                
                             
        set<Id> caseid=new set<Id>();
        caseid.add(c1.id);
               
        Map<Id,Boolean> insertoperation= new Map<Id,Boolean>();
        insertoperation.put(c1.id,false);
        
    
       B2C_WorkorderInvokeServiceGCS gcs= new B2C_WorkorderInvokeServiceGCS();
       B2C_WorkorderInvokeServiceGCS.sendGCSRequest_NoFuture(CaseId ,insertoperation);
        
    
   }
   
}