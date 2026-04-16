@isTest
public with sharing class BP_ZoomClassificationBatchTest {
    public static String CRON_EXP = '0 0 0 ? * MON *';
    public static String DACH_Market = 'DACH';
     public static String ORDER_ITEM_CATAGORY1 = '10001-1';
    public static String ORDER_ITEM_CATAGORY2 = '10002-1';
    
    @testSetup 
    static void setup() {
        Profile pf = BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcUser = BP_TestSetup.createUser('OHC', 'Integration User', pf.Id);
        ohcUser.BP_Market__c = DACH_Market;
        insert ohcUser;
        
        System.runAs(ohcUser) {
            List<Account> accList = BP_TestSetup.ohcAccount();
            assignMarketToAccounts(accList, DACH_Market);
            insert accList;
            
            Pricebook2 pb = new Pricebook2(name='BP_PriceBook', isActive=true); 
            insert pb;
            
            Id pricebookId = Test.getStandardPricebookId();
            Product2 pr = createProductWithHierarchy(System.Label.BP_ZoomClassification_12NC.split(',')[0], System.Label.BP_ZoomInOfficeProductLabel);
            Product2 pr1 = createProductWithHierarchy(System.Label.BP_ZoomClassification_12NC.split(',')[1], System.Label.BP_ZoomTakeHomeProductLabel);
            insert new List<Product2>{pr, pr1};
                
                List<PricebookEntry> tempPBE = createPricebookEntries(pb, pricebookId, pr, pr1);
            insert tempPBE; 
            
            List<Order> ordList = createOrdersForAccounts(accList, pb.id);
            insert ordList;
            
            List<OrderItem> orlList = createOrderItems(ordList, pr, pr1,tempPBE);
            insert orlList;
            
            List<BP_Segmentation__c> segList = createSegmentationRecords(DACH_Market);
            insert segList;
        }
    }
    
    // Assign market to each account
    private static void assignMarketToAccounts(List<Account> accList, String market) {
        for (Account acc : accList) {
            acc.BP_Market__c = market;
        }
        accList[0].BP_Sales_Group__c = market;
        accList[1].BP_Sales_Group__c = market;
    }
    
    // Create a product with a specific hierarchy label
    private static Product2 createProductWithHierarchy(String partNo, String hierarchyLabel) {
        Product2 product = BP_TestSetup.ohcProduct(partNo);
        product.BP_ProductHierarchy__c = hierarchyLabel;
        return product;
    }
    
    // Create pricebook entries for both products in standard and custom price books
    private static List<PricebookEntry> createPricebookEntries(Pricebook2 customPb, Id standardPbId, Product2 pr, Product2 pr1) {
        List<PricebookEntry> priceList = new List<PricebookEntry>();
        priceList.add(new PricebookEntry(Pricebook2Id = standardPbId, Product2Id = pr.Id, UnitPrice = 10000, IsActive = true));
        priceList.add(new PricebookEntry(Pricebook2Id = standardPbId, Product2Id = pr1.Id, UnitPrice = 5000, IsActive = true));
        priceList.add(new PricebookEntry(Pricebook2Id = customPb.Id, Product2Id = pr.Id, UnitPrice = 10000, IsActive = true));
        priceList.add(new PricebookEntry(Pricebook2Id = customPb.Id, Product2Id = pr1.Id, UnitPrice = 5000, IsActive = true));
       
        return priceList;
    }
    
    // Create orders for specific accounts
    private static List<Order> createOrdersForAccounts(List<Account> accList, Id pbId) {
        List<Order> ordList = new List<Order>();
        ordList.add(BP_TestSetup.ohcOrder(accList[2].id, '0001', pbId));
        ordList.add(BP_TestSetup.ohcOrder(accList[2].id, '0002', pbId));
        ordList.add(BP_TestSetup.ohcOrder(accList[0].id, '0003', pbId));
        ordList.add(BP_TestSetup.ohcOrder(accList[3].id, '0004', pbId));
        ordList.add(BP_TestSetup.ohcOrder(accList[1].id, '0005', pbId));
        return ordList;
    }
    
    // Create order items and set specific shipping dates and quantities
    private static List<OrderItem> createOrderItems(List<Order> ordList, Product2 pr, Product2 pr1,List<PricebookEntry> tempPBE) {
        DateTime dt = DateTime.now();
        DateTime dt1 = dt.addMonths(-18);
        
        List<OrderItem> orlList = new List<OrderItem>();
        // Add order items to the list using predefined setup methods, setting shipping dates and other properties
        orlList.add(BP_TestSetup.ohcOrderItem(dateMaker(dt, true), dateMaker(dt, false), tempPBE[2].id, ORDER_ITEM_CATAGORY1, pr.Id, ordList[0].Id));
        orlList.add(BP_TestSetup.ohcOrderItem(dateMaker(dt, true), dateMaker(dt, false), tempPBE[2].id, ORDER_ITEM_CATAGORY2, pr.Id, ordList[2].Id));
        orlList.add(BP_TestSetup.ohcOrderItem(dateMaker(dt1, true), dateMaker(dt1, false), tempPBE[3].id, ORDER_ITEM_CATAGORY1, pr1.Id, ordList[1].Id));
        orlList.add(BP_TestSetup.ohcOrderItem(dateMaker(dt1, true), dateMaker(dt1, false), tempPBE[3].id, ORDER_ITEM_CATAGORY2, pr1.Id, ordList[3].Id));
        orlList.add(BP_TestSetup.ohcOrderItem(dateMaker(dt1, true), dateMaker(dt1, false), tempPBE[3].id, ORDER_ITEM_CATAGORY2, pr1.Id, ordList[4].Id));
        
        orlList[0].BP_FY_Shipping_Dt__c = date.today().addMonths(-18);  
        orlList[0].Quantity = 3;
        orlList[1].BP_FY_Shipping_Dt__c = date.today(); 
        orlList[2].BP_FY_Shipping_Dt__c = date.today().addMonths(-18);
        orlList[2].Quantity = 6;
        orlList[3].BP_FY_Shipping_Dt__c = date.today();
        orlList[3].Quantity = 12;
        orlList[4].BP_FY_Shipping_Dt__c = date.today().addMonths(-20);
        
        return orlList;
    }
    
    // Create segmentation records
    private static List<BP_Segmentation__c> createSegmentationRecords(String market) {
        return new List<BP_Segmentation__c>{
            new BP_Segmentation__c(BP_Execution_Order__c = 1, BP_Type__c = 'Zoom', BP_Tier__c = 'A', BP_Market__c = market, BP_Zoom_Low__c = 20),
                new BP_Segmentation__c(BP_Execution_Order__c = 1, BP_Type__c = 'Zoom', BP_Tier__c = 'B', BP_Market__c = market, BP_Zoom_Low__c = 6, BP_Zoom_High__c = 19)
                };
                    }
    
    static String dateMaker(DateTime dt, boolean flag) {
        return flag ? dt.format('yyyy-MM-dd HH:mm:ss') : dt.format('yyyy-MM-dd-HH-mm-ss');
    }
    
    @isTest 
    static void segmentationTest() {
        Test.startTest();
        Database.executeBatch(new BP_ZoomClassificationBatch(DACH_Market), 10);
        System.schedule('ScheduledZoomClassificationTest', CRON_EXP, new BP_ZoomClassificationSchedule(DACH_Market));
        
        List<Account> accList = [SELECT Id, BP_ZoomClassification__c FROM Account 
                                 WHERE bp_is_OHC_Account__c = true 
                                 AND BP_Market__c = :DACH_Market 
                                 AND BP_ZoomClassification__c != ''];
        
        System.assertEquals(0, accList.size(), 'Account exist before job has run');
        Test.stopTest();
    }  
}