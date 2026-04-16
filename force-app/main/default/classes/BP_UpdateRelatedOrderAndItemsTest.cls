/*************************************************************************************************************
Created Date: Aug 2024
Created By: Sayali Jogee
User story::3315242:OHC | Auto Currency update when Account's Address is updated_Part2
Description:This class will will cover the code coverage of BP_UpdateRelatedOrderAndItems.
**************************************************************************************************************/
@isTest
public class BP_UpdateRelatedOrderAndItemsTest {
    
    
    @IsTest
    static void testOrderUpdater() {
        Profile pro = [SELECT Id FROM Profile WHERE Name='BP_Administrator'];
        User u1 = new User(Alias = 'Test',Country='United States',Email='test@test.com', LastName='Testing',
                           ProfileId = pro.Id,EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US',TimeZoneSidKey='America/Los_Angeles', UserName='Test@maps.com.1');
        insert u1;
         
        System.runAs(u1)
        {
        
        Account a = new Account(Name='testAccount', 
                                Industry='Other', 
                                Type='Prospect');
        insert a; 
        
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
        
        Product2 p = new Product2();
        p.Id = prod.Id;
        
        
        Order newOrder = new Order();
        newOrder.AccountId = a.Id;
        newOrder.EffectiveDate = system.today();
        newOrder.Status = 'Draft';
        newOrder.Pricebook2Id = Test.getStandardPricebookId();
        insert newOrder;  
        
        List<OrderItem> orlist = new List<OrderItem>();
        for(Integer i=0;i<3;i++) {
            OrderItem ord = new OrderItem();
            ord.OrderId = newOrder.Id;
            ord.Quantity = 74;
            ord.UnitPrice = 240;
            ord.Product2id = p.id;
            ord.BP_Shipped_Dt__c = system.now();
            ord.BP_Entered_Dt__c = system.now();
            ord.PricebookEntryId = standardPrice.Id;
            orlist.add(ord);
        }
        insert orlist;
        
        
        List<Id> accIdLst = new List<Id>();
        accIdLst.add(a.Id);
        
            
            Test.startTest();
            BP_UpdateRelatedOrderAndItems.updateOrderAndItems(accIdLst);
            Test.stopTest();
        }
    }
    
}