/***************************************************************************
Created Date: Feb 2023
Created By:   Sayali Jogee
Description:  This is the test class for BP_ZoomFinderFinal class.
****************************************************************************/

@isTest
public class BP_ZoomFinderFinalTest {
    public static final String profileName = 'System Administrator';

    @isTest
    static void testMethod1(){   
        Profile pfAdmin = BP_TestSetup.profileName(profileName);
        User adminUser = BP_TestSetup.createUser('firstName', 'LastName', pfAdmin.Id);
        System.runAs(adminUser){
          Account testAcc = BP_TestSetup.businessAccRec('Test Acc', 'DACH','DE');
            testAcc.BillingStreet = 'Gatan 1';
            testAcc.BillingCity = 'Stockholm';
            testAcc.BillingLatitude= 48.74647575502826;
            testAcc.BillingLongitude = 9.17019079319497;        
            insert testAcc;  
        }
        
        
        // Initialize Rest Context
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/getZoomFinderAcc';
        req.params.put('lattitude','48.74647575502826');
        req.params.put('longitude','9.17019079319497');
        req.params.put('distance','5');
        req.params.put('countryCode','DE');
        req.httpMethod = 'GET';
        req.addHeader('Content-Type', 'application/json');
        RestContext.request = req;
        RestContext.response = res;
        Test.startTest();
        BP_ZoomFinderFinal.doGet();
        Test.stopTest();   
    }
    
    @isTest
    static void testMethod2(){
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        
        User ohcUser = BP_TestSetup.createUser('Integration', 'User', pf.Id);
        insert ohcUser;
        
        system.runAs(ohcUser){
        Account au = new Account();
        au.Name = 'Test';
        au.Type = 'Customer';
        au.BillingStreet = 'Gatan 1';
        au.BillingCity = 'Stockholm';
        au.BillingCountry = 'Germany';
        au.BillingCountryCode ='DE';
        au.BillingPostalCode='92342';
        au.BillingLatitude= 52.03871662172776;
        au.BillingLongitude = 7.475083936354746;
        au.BP_is_OHC_Account__c = true;
        au.BP_Market__c = 'DACH';
        Insert au;
        
        //custom setting
        BP_OHCZoomFinderProducts__c cs = new BP_OHCZoomFinderProducts__c();
        cs.Name='90509686L008014 ';
        cs.BP_ProductCategory__c = 'Zoom';
        insert cs;
        
        ID recId = Schema.SObjectType.Product2.getRecordTypeInfosByDeveloperName().get('BP_Product_Hierarchy').getRecordTypeId();
        product2 pr = new product2(BP_Class_Description__c='Zoom', BP_Class_No__c='SC5', 
                                   BP_Commodity_Description__c='Zoom', BP_Commodity_No__c='SC51', 
                                   BP_Part_No__c='881648150030', BP_Product_Line__c='Zoom', Name='881648150030',
                                   recordTypeId=recId, BP_ProductHierarchy__c = '90509686L008014' ,
                                   BP_ProdHierarchyDescription__c = 'Zoom Take Home Kits');
        insert pr;
        
        Id pricebookId = Test.getStandardPricebookId();
        Pricebook2 pb = new Pricebook2(name='BP_Pricebook',isActive=true); 
        insert pb;
        
        list<PricebookEntry> priceList = new list<PricebookEntry>();
        //Abhinaba Poddar:07-Mar-2023:Added CurrencyISOCode for US-2545180
        PriceList.add(new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = pr.Id,UnitPrice = 10000, 
        IsActive = true, CurrencyISOCode = 'EUR'));
        //Abhinaba Poddar:07-Mar-2023:Added CurrencyISOCode for US-2545180
        PriceList.add(new PricebookEntry(Pricebook2Id = pb.Id, Product2Id = pr.Id,UnitPrice = 10000, 
                        IsActive = true, CurrencyISOCode = 'EUR'));	
        insert PriceList;
        
        PricebookEntry tempPBE = [SELECT id FROM PricebookEntry where Product2.BP_Part_No__c = '881648150030' and Pricebook2.Name = 'BP_Pricebook'];
        
        list<order> ordList = new list<order>();
        ordList.add(BP_TestSetup.ohcOrder(au.id,'75647362',pb.id));
        insert ordList;
        
        list<orderItem> orlList = new list<orderItem>();
        DateTime dt= Datetime.now();
        DateTime dt1= dt.addMonths(-18);
        orlList.add(BP_TestSetup.ohcOrderItem(dateMaker(dt,true),dateMaker(dt,false),tempPBE.id,'10001-1',pr.Id,ordList[0].Id));
        
        orlList[0].BP_FY_Shipping_Dt__c = date.today().addMonths(-10);  
        orlList[0].Quantity = 3;
        insert orlList;
        }
        
        
        // Initialize Rest Context
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/getZoomFinderAcc';
        req.params.put('lattitude','49.80855');
        req.params.put('longitude','9.87428');
        req.params.put('range','300');
        req.params.put('limit','50');
        req.params.put('categoryId','Zoom');
        req.httpMethod = 'GET';
        req.addHeader('Content-Type', 'application/json');
        RestContext.request = req;
        RestContext.response = res;
        Test.startTest();
        BP_ZoomFinderFinal.doGet();
        Test.stopTest();
    }
    
    static string dateMaker(DateTime dt, boolean flag)
    {
        if(flag){
            return dt.year()+'-'+dt.month()+'-'+dt.day()+' '+dt.hour()+':'+dt.minute()+':'+dt.second();
        }
        else{
            return dt.year()+'-'+dt.month()+'-'+dt.day()+'-'+dt.hour()+'-'+dt.minute()+'-'+dt.second();
        }
    }

}