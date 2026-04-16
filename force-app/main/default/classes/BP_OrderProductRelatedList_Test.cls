/**
* @Author  : 
* @Date : 01/06/2024
* @Project: Oral Health care
* @Description  : Hadler of Bp_OrderProductRelatedList LWC       
@Test Class : BP_OrderProductRelatedList_Test
@description: Test class of BP_OrderProductRelatedList.
*
* */
@isTest
public class BP_OrderProductRelatedList_Test {
    static string integrationProfile = 'BP_OHC Integration Agent';
    @isTest 
    static void testTaskPriority() {
        Profile pf=BP_TestSetup.profileName(integrationProfile);        
        User ohcUser1 = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser1;
        system.runAs(ohcUser1)
        {
            //insert Account
            Account a = new Account(Name='Test Account', 
            Industry='Other', 
            Type='Prospect');
            insert a;
        
         
        //insert product
        Product2 prod = new Product2(Name = 'Laptop X200', 
                                     Family = 'Hardware');
        insert prod;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry standardPrice = new PricebookEntry(
            Pricebook2Id = pricebookId, Product2Id = prod.Id,
            UnitPrice = 10000, IsActive = true);
        insert standardPrice;
        
        //add to pricebook
        Pricebook2 customPB = new Pricebook2(Name='Custom Pricebook', isActive=true);
        insert customPB;
        
        PricebookEntry customPrice = new PricebookEntry(
            Pricebook2Id = customPB.Id, Product2Id = prod.Id,
            UnitPrice = 11000, IsActive = true);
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
            ord.Quantity = 72;
            ord.UnitPrice = 230;
            ord.Product2id = p.id;
            ord.BP_Shipped_Dt__c = system.now();
            ord.BP_Entered_Dt__c = system.now();
            ord.PricebookEntryId = standardPrice.Id;
            orlist.add(ord);
        }
        insert orlist;
        }
        Test.startTest();
        List<Account> accList = [Select id from Account];
        BP_OrderProductRelatedList.getOrderProductDetails(accList[0].Id);
        BP_OrderProductRelatedList.getOrderProductDetails('');
        Test.stopTest();
    }
}