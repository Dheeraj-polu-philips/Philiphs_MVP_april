@isTest 
public class BP_OrderTriggerHandler_Test {
    
    @isTest 
    static void testCountryCode() {
        
        Account acc = BP_TestSetup.businessAccRec('testAccount', 'NAM','AU'); 
        acc.Industry='Other';
        acc.Type='Prospect';
        insert acc;

        
        BP_OHC_Market__c market = new BP_OHC_Market__c();
        market.Name = 'NAM';
        market.BP_CurrencyIsoCode__c = 'USD';
        insert market;
        Product2 prod = new Product2(Name = 'Laptop X200', 
                                     Family = 'Hardware');
        insert prod;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry standardPrice = new PricebookEntry(
            Pricebook2Id = pricebookId, Product2Id = prod.Id,
            UnitPrice = 10000, IsActive = true);
        insert standardPrice;
        
        
        Pricebook2 customPB = new Pricebook2(Name='Custom Pricebook', isActive=true);
        insert customPB;
        
        PricebookEntry customPrice = new PricebookEntry(
            Pricebook2Id = customPB.Id, Product2Id = prod.Id,
            UnitPrice = 12000, IsActive = true);
        insert customPrice;
        Product2 newProduct = new Product2();
        newProduct.Id = prod.Id;
        Id priceblkId = customPB.Id;
        Order newOrder = new Order();
        newOrder.AccountId = acc.Id;
        newOrder.EffectiveDate = system.today();
        newOrder.Status = 'Draft';
        newOrder.Pricebook2Id = Test.getStandardPricebookId();
        insert newOrder; 
        List<Order> updatedOrder = [SELECT Id,CurrencyIsoCode FROM Order WHERE Id =: newOrder.Id];
        Test.startTest();
        system.assertEquals(updatedOrder[0].CurrencyIsoCode,'USD');
        Test.stopTest();
    }
    
     @isTest 
    static void testWebShop() {
        
        Account acc =  BP_TestSetup.businessAccRec('testAccount1', 'DACH','DE'); 
        acc.Industry='Other';
        acc.Type='Prospect';
        insert acc;
        BP_OHC_Market__c market = new BP_OHC_Market__c();
        market.Name = 'DACH';
        market.BP_CurrencyIsoCode__c = 'EUR';
        insert market;
        Product2 prod = new Product2(Name = 'Laptop X200', 
                                     Family = 'Hardware');
        insert prod;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry standardPrice = new PricebookEntry(
            Pricebook2Id = pricebookId, Product2Id = prod.Id,
            UnitPrice = 10000, IsActive = true);
        insert standardPrice;
        
        
        Pricebook2 customPB = new Pricebook2(Name='Custom Pricebook', isActive=true);
        insert customPB;
        
        PricebookEntry customPrice = new PricebookEntry(
            Pricebook2Id = customPB.Id, Product2Id = prod.Id,
            UnitPrice = 12000, IsActive = true);
        insert customPrice;
        Product2 newProduct = new Product2();
        newProduct.Id = prod.Id;
        Id priceblkId = customPB.Id;
        Order newOrder = new Order();
        newOrder.AccountId = acc.Id;
        newOrder.EffectiveDate = system.today();
        newOrder.Status = 'Draft';
        newOrder.Type = 'Ecommerce order';
        newOrder.Pricebook2Id = Test.getStandardPricebookId();
        Test.startTest();
        insert newOrder; 
        List<Order> updatedOrder = [SELECT Id,CurrencyIsoCode FROM Order WHERE Id =: newOrder.Id];
        List<Account> updatedacc = [SELECT Id,BP_WebShop__c FROM Account WHERE Id=:newOrder.AccountId];
        system.assertEquals(updatedOrder[0].CurrencyIsoCode,'EUR');
        Test.stopTest();
    } 
}