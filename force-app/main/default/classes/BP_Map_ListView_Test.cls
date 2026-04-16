/*************************************************************
* @Project: Oral Health care
* @Description  : Test class for BP_Map_ListView class
*****************************************************************/
@isTest
public With Sharing class BP_Map_ListView_Test {
    
    //This methos will test the code with Valid Profile such as from Bp Admin, Bp MAnager and BP Sales Agent 
    @isTest Static void test_PageReference_Valid_Profile ()
    {
        List<Account> accList = new List<Account>();
        Account acc1 = BP_TestSetup.businessAccRec('Test1', 'NAM','US');
        acc1.BillingPostalCode = '37010-0003';
        acc1.BillingCity = 'Stockholm';
        acc1.BillingLatitude= 33.8899;
        acc1.BillingLongitude = -118.4024;      
        acc1.BillingGeocodeAccuracy = 'Zip';
        insert acc1;
        accList.add(acc1);
        Profile p = [SELECT Id FROM Profile WHERE Name='BP_Administrator'];
        User u1 = new User(Alias = 'Map_Test',Country='United States',
                    Email='test@test.com', LastName='Testing',
                    ProfileId = p.Id,EmailEncodingKey='UTF-8', 
                    LanguageLocaleKey='en_US',LocaleSidKey='en_US',
                    TimeZoneSidKey='America/Los_Angeles', 
                    UserName='Test@maps.com.1');
        insert u1;
        
        System.runAs(u1)
        {
            
            Test.startTest();
            Test.setCurrentPage(Page.BP_Account_Maps_ListView);
            ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(accList);
            ssc.setSelected(accList);
            BP_Map_ListView cont = new BP_Map_ListView(ssc);
            
            PageReference ref = cont.Redirect_to_Maps();
            Test.stopTest();
            
            
            String a = System.Label.BP_Maps_Base_Object + cont.Account_IDs;
            PageReference b = new PageReference(a);
            
            System.assertEquals(b.getUrl(),ref.getUrl());
            
        }
        
    }
    @isTest static void test_PageReference_Invalid_Profile()
    {
        List<Account> accList = new List<Account>();
        Account acc1 = BP_TestSetup.businessAccRec('Test2', 'NAM','US');
        acc1.BillingPostalCode = '37010-0003';
        acc1.BillingCity = 'Stockholm';
        acc1.BillingLatitude= 33.8899;
        acc1.BillingLongitude = -118.4024;      
        acc1.BillingGeocodeAccuracy = 'Zip';
        insert acc1;
        accList.add(acc1);
        
        Profile p = [SELECT Id FROM Profile WHERE Name='BP_Administrator' LIMIT 1];
        User u2 = new User(Alias = 'Map_Test',Country='United States',
                            Email='test22@test.com', LastName='Testing22',ProfileId = p.Id,
                            EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US',
                            LocaleSidKey='en_US',TimeZoneSidKey='America/Los_Angeles', 
                            UserName='Test@maps.com.1');
        insert u2;
        
        System.runAs(u2)
        {
            Test.startTest();
            Test.setCurrentPage(Page.BP_Account_Maps_ListView);
            ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(accList);
            ssc.setSelected(accList);
            BP_Map_ListView cont = new BP_Map_ListView(ssc);
            
            PageReference ref = cont.Redirect_to_Maps();
            Test.stopTest();
           
            System.assertNotEquals(null, ref, 'ASSERT FAILED ! Expected a PageReference but got NULL.');
        }
    }
}