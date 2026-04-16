/**
* @ClassName         : B2C_WorkorderInvokeServiceTest 
* @Description       : This class is the test class which is covering the code of B2C_WorkorderInvokeServiceTest.
* @Author            : Subhrajyoti
*/
@isTest(SeeAllData=False)
public with sharing Class B2C_WorkorderInvokeServiceTest
{
    @isTest
    static void B2C_WorkorderInvokeServiceTest()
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
        peracc.Language__c = 'Bosnian';
        peracc.PersonOtherState= 'California';
        peracc.PersonHomePhone = '3547464537';
        peracc.PersonMobilePhone = '9876543210';
        peracc.Fax= '789456';
        peracc.Tax_Number__c = 'test';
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
        
        
        // B2C_CheckRecursive.TNTexecuteonce=true; 
        
        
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
        
        //c1.CreatedDate = DateTime.Now();
        c1.recordtypeid = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        insert c1;
        
        List<Case>listofCaseupdate = new List<Case>();
        
        c1.External_Work_Order_Number__c ='117 - Order is created';
        update c1;
        
        set<Id> caseid=new set<Id>();
        caseid.add(c1.id);
               
        Map<Id,Boolean> insertoperation= new Map<Id,Boolean>();
        insertoperation.put(c1.id,true);
        
        Map<Id,Datetime> mapofWOStatusDateValue = new Map<Id,DateTime>();
        mapofWOStatusDateValue.put(c1.id,c1.CreatedDate);
        
        List<CaseHistory> casehis = new List<CaseHistory>();
        casehis  = [select OldValue, NewValue,field,createddate,caseid from CaseHistory where field='Work_Order_Status__c' and caseid in:caseid];
        insert casehis ;
        
       B2C_WorkorderInvokeService wis= new B2C_WorkorderInvokeService();
       B2C_WorkorderInvokeService.sendWorkOrderRequest(CaseId ,insertoperation);
    }
    
    
    @isTest
    static void B2C_WorkorderInvokeService_NoFutureTest()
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
        peracc.Language__c = 'Bosnian';
        peracc.PersonOtherState= 'California';
        peracc.PersonHomePhone = '3547464537';
        peracc.PersonMobilePhone = '9876543210';
        peracc.Fax= '789456';
        peracc.Tax_Number__c = 'test';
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
        
        
        // B2C_CheckRecursive.TNTexecuteonce=true; 
        
        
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
        
        //c1.CreatedDate = DateTime.Now();
        c1.recordtypeid = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        insert c1;
        
        List<Case>listofCaseupdate = new List<Case>();
        
        c1.External_Work_Order_Number__c ='117 - Order is created';
        update c1;
        
        set<Id> caseid=new set<Id>();
        caseid.add(c1.id);
               
        Map<Id,Boolean> insertoperation= new Map<Id,Boolean>();
        insertoperation.put(c1.id,true);
        
        Map<Id,Datetime> mapofWOStatusDateValue = new Map<Id,DateTime>();
        mapofWOStatusDateValue.put(c1.id,c1.CreatedDate);
        
        List<CaseHistory> casehis = new List<CaseHistory>();
        casehis  = [select OldValue, NewValue,field,createddate,caseid from CaseHistory where field='Work_Order_Status__c' and caseid in:caseid];
        insert casehis ;
        
       B2C_WorkorderInvokeService wis= new B2C_WorkorderInvokeService();
       
       Map<Id,Case> mapCasesToUpdate = new Map<Id,Case>();
       mapCasesToUpdate.put(c1.id,c1);
       B2C_WorkorderInvokeService.sendWorkOrderRequest_NoFuture(mapCasesToUpdate ,insertoperation);
    }

   
    @isTest
    static void B2C_WorkorderInvokeService_WithBusinessAccount_NoFututreTest(){
    	
        Account businessAc= new Account();
        businessAc.Name = 'Test';
        businessAc.BillingStreet = 'Test Street';
        businessAc.BillingPostalCode = '12345';
        businessAc.BillingCity = 'Test city';
        businessAc.BillingCountry = 'United States';
        businessAc.BillingState = 'California';
        businessAc.Phone = '7564736456';
        businessAc.Other_Email__c = 'a@b.com';
        businessAc.Language__c = 'Bosnian';
        businessAc.Type = 'Workshop';
        businessAc.Fax = '7564736456';
        businessAc.Inactive__c = False;
        businessAc.recordtypeid = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId();
        insert businessAc;
        //WorkShop Account
        Account acc= new Account();
        acc.Name = 'Test';
        acc.BillingStreet = 'Test Street';
        acc.Requires_Combined_Address__c = false;
        acc.BillingPostalCode = '12345';
        acc.BillingCity = 'Test city';
        acc.Phone = '7564736456';
        acc.Other_Email__c = 'a@b.com';
        acc.Language__c = 'Bosnian';
        acc.Type = 'Workshop';
        acc.Inactive__c = False;
        acc.Legacy_Id__c = 'ACC001';
        
        
        insert acc;
        
        Asset ass= new Asset();
        ass.name='Test asset';
        ass.accountid=businessAc.id;
        ass.SerialNumber= '12345';
        ass.PurchaseDate= System.Today();
        ass.Extended_Warranty__c= false;
        ass.Contract_Number__c = '5463746534';
        
        insert ass;    
        
        Product2 pro= new Product2();
        pro.ProductCode= '58PFL9956H/12';
        pro.Product_Country__c= 'ES';
        pro.Brand__c= 'Lenovo Pro';
        pro.Name= '58PFL9956H/12';
        insert pro;
        
        
        // B2C_CheckRecursive.TNTexecuteonce=true; 
        
        
        Case c1= new Case();
        
        c1.Accountid= businessAc.id;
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
        c1.Refund_Amount__c= 20;
        c1.Consumer_Contribution_Amount__c= 98745;
        c1.Currency_Code__c= 'AED';
        c1.Work_Order_Status__c= 'C35 – Notification';
        c1.External_Comments__c= 'Test comment';
        c1.Internal_Comments__c= 'Test commnet';
        c1.Condition_Code__c= 'Test Condition';
        c1.Symptom_Code__c= 'Test symptom';
        c1.Repair_Code__c= 'Test repair';
        c1.Replacement_Order_Status__c='111 - Order created partly';
        c1.Ship_To_Consumer__c=false;
        c1.recordtypeid = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        System.debug('====Case c1======='+c1);
        insert c1;
        list<Case>listofCaseupdate = new list<Case>();
        
        c1.External_Work_Order_Number__c ='117 - Order is created';
        update c1;
        set<Id> caseid=new set<Id>();
        caseid.add(c1.id);
               
        Map<Id,Boolean> insertoperation= new Map<Id,Boolean>();
        insertoperation.put(c1.id,true);
        insertoperation.put(c1.id,false);
        Map<Id,Datetime> mapofWOStatusDateValue = new Map<Id,DateTime>();
        mapofWOStatusDateValue.put(c1.id,c1.CreatedDate);
        
        List<CaseHistory> casehis = new List<CaseHistory>();
        casehis  = [select OldValue, NewValue,field,createddate,caseid from CaseHistory where field='Work_Order_Status__c' and caseid in:caseid];
        insert casehis ;
       	Map<Id,Case> mapCasesToUpdate = new Map<Id,Case>();
       	
       	mapCasesToUpdate.put(c1.id,c1);
       	B2C_WorkorderInvokeService.sendWorkOrderRequest_NoFuture(mapCasesToUpdate ,insertoperation);
    	
    
    	
    }
    
    @isTest
    static void B2C_WorkorderInvokeServiceTest1()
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
        acc1.Language__c = 'Bosnian';
        acc1.Type = 'Workshop';
        acc1.Inactive__c = False;
        acc1.Fax= '789456';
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
        pro1.ProductCode= '58PFL9956H/12';
        pro1.Product_Country__c = 'ES';
        pro1.Brand__c= 'Lenovo';
        pro1.Name= '58PFL9956H/12';
        insert pro1;
        
        B2C_CheckRecursive.TNTexecuteonce=true; 
        
        Case c= new Case();
        c.Accountid= acc1.id;
        c.Productid= pro1.id;
        c.Origin = 'Phone';
        c.Status = 'New';
        c.Assetid= ass1.id;
        c.Workshop__c = acc1.id;
        c.Work_Order_Type__c = 'Repair';
        c.Work_Order_No__c = '12345';
        c.Forwarder_Data__c = 'TestForward';
        c.Tracking_Number__c= '12345';
        c.Work_Order_Creation_Date__c= System.Today();
        c.External_Work_Order_Number__c= 'NULL';
        c.Work_Order_Warranty__c= 'Leniancy';
        c.Refund_Amount__c= NULL;
        c.Consumer_Contribution_Amount__c= 98745;
        c.Currency_Code__c= 'AED';
        c.Service_Scenario__c= 'Carry In';
        c.Error_Description__c= 'TestError';
        c.Appointment_Date__c= System.today();
        c.Appointment_Time__c= '8';
        c.Work_Order_Status__c= '111 – Order created partly';
        c.External_Comments__c= 'Test comment';
        c.Internal_Comments__c= 'Test commnet';
        c.Condition_Code__c= 'Test Condition';
        c.Symptom_Code__c= 'Test symptom';
        c.Repair_Code__c= 'Test repair';
        insert c;
        
        
    }
    
}