/*****************************************************************************
* @Author  : Megha Chugule
* @Date : 31 Mar 2024
* @Description  : Test class for class BP_GetZoomProductInfo
************************************************************************************************/
@isTest
private class BP_GetProductInfo_Test {
    @isTest
    static void testGetOrderLineItems() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser;
        //run as ohcDACHUser        
        system.runAs(ohcDACHUser)
        {
            //insert account
            Account a = new Account(Name='test Account', 
                                    Industry='Other', 
                                    Type='Prospect');
            insert a; 
            
            //insert product
            Product2 prod = new Product2(Name = 'Laptop XX200', 
                                         Family = 'Hardware');
            insert prod;
            
            Id pricebookId = Test.getStandardPricebookId();
            PricebookEntry standardPrice = new PricebookEntry(
                Pricebook2Id = pricebookId, Product2Id = prod.Id,
                UnitPrice = 1000, IsActive = true);
            insert standardPrice;
            
            Pricebook2 customPB = new Pricebook2(Name='Custom Pricebook', isActive=true);
            insert customPB;
            //insert pricebook
            PricebookEntry customPrice = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = prod.Id,
                UnitPrice = 1200, IsActive = true);
            insert customPrice;
            //insert order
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
                ord.Quantity = 75;
                ord.UnitPrice = 250;
                ord.Product2id = prod.Id;
                ord.BP_Shipped_Dt__c = system.now();
                ord.BP_Entered_Dt__c = system.now();
                ord.PricebookEntryId = standardPrice.Id;
                orlist.add(ord);
            }
            insert orlist;
            
            // Call the method under test
            Test.startTest();
            List<BP_GetProductInfo.GetProductInput> productInputList = new List<BP_GetProductInfo.GetProductInput>();
            BP_GetProductInfo.GetProductInput prodInput = new BP_GetProductInfo.GetProductInput();
            prodInput.accountId = a.Id;
            prodInput.filterType = '';
            productInputList.add(prodInput);
            BP_GetProductInfo.getOrderLineItems(productInputList);
            Test.stopTest();
        }
    }
}