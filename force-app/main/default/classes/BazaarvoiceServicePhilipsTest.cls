@isTest
private class BazaarvoiceServicePhilipsTest {

    @TestSetup
    static void makeData(){
        BV2__Bazaarvoice_Setting__c bs = new BV2__Bazaarvoice_Setting__c(BV2__Auto_Create_Case_Record_Type__c='test',
        BV2__Hostname_new__c = 'Production',
        BV2__Allow_Case_Creation__c=true,
        BV2__Heroku_Hostname__c='https://dev-bv-sfdc-crypto.herokuapp.com',
        BV2__Hostname__c='http://api.bazaarvoice.com', 
        BV2__PassKey__c='test', 
        BV2__Email_Shared_Key__c='test',
        BV2__Client_Response_Passkey__c='test',
        BV2__Hubname__c='test',
        BV2__Shared_Key_User_Auth__c = 'test',
        BV2__LMDT_Review_mS__c = Double.Valueof('44444444'),
        BV2__Rating__c = 'test',
        BV2__Moderation_Status__c='Approved, Rejected, Submitted and RemovedByClient',
        BV2__Locale_Filter_Data_Import__c = 'en_CA (Canada - English)');
        insert bs;

        BV2__Interaction__c intr = new BV2__Interaction__c();
        intr.BV2__Bazaarvoice_Setting__c = bs.Id;
        intr.Name = '1071386716';
        intr.BV2__External_Id__c = 'R-'+intr.Name+'-'+((String)(bs.Id)).substring(0,15);
        intr.BV2__Interaction_Type__c = 'Review';
        intr.BV2__Moderation_Status__c = 'SUBMITTED';
        insert intr;
    }

    private testMethod static  void interactionUpdatedTest() {
        Test.setMock(HttpCalloutMock.class, new BazaarvoiceServicePhilipsMock.InteractionMock()); 
        List<BazaarvoiceTypesPhilips.BatchInfo> allContents = new List<BazaarvoiceTypesPhilips.BatchInfo>(); 
        BazaarvoiceTypesPhilips.BatchInfo reviewBatch = new BazaarvoiceTypesPhilips.BatchInfo();
        reviewBatch.setting = [select id, BV2__LMDT_Review_mS__c, BV2__Hostname__c, BV2__PassKey__c, BV2__Rating__c,
                               BV2__Moderation_Status__c, BV2__Locale_Filter_Data_Import__c from BV2__Bazaarvoice_Setting__c where BV2__Hostname_new__c = 'Production' limit 1];
        
        reviewBatch.filters = new BazaarvoiceTypesPhilips.Filters();
        reviewBatch.filters.startTimeSec = (reviewBatch.setting.BV2__LMDT_Review_mS__c).longValue() - Long.Valueof('3600000')*2;
        reviewBatch.filters.startTime = DateTime.newInstance(reviewBatch.filters.startTimeSec);
        reviewBatch.filters.endTime = DateTime.now();
        reviewBatch.filters.endTimeSec = reviewBatch.filters.endTime.getTime();
        reviewBatch.filters.contentType = 'reviews';
        reviewBatch.filters.ids =  new Set<String>{'test'};
        allContents.add(reviewBatch);
        BatchGetAllContentsPhilips getAllContents = new BatchGetAllContentsPhilips();
        getAllContents.batchInfo = allContents;
        Test.startTest();       
        Database.executeBatch(getAllContents, 1); 
        Test.stopTest();
        System.assertEquals('Approved', [select BV2__Moderation_Status__c from BV2__Interaction__c limit 1].BV2__Moderation_Status__c);
    }
    
    private testMethod static void interactionUpdatedWithOffsetTest() {
        Test.setMock(HttpCalloutMock.class, new BazaarvoiceServicePhilipsMock.InteractionMock()); 
        List<BazaarvoiceTypesPhilips.BatchInfo> allContents = new List<BazaarvoiceTypesPhilips.BatchInfo>(); 
        BazaarvoiceTypesPhilips.BatchInfo reviewBatch = new BazaarvoiceTypesPhilips.BatchInfo();
        reviewBatch.setting = [select id, BV2__LMDT_Review_mS__c, BV2__Hostname__c, BV2__PassKey__c, BV2__Rating__c,
                               BV2__Moderation_Status__c, BV2__Locale_Filter_Data_Import__c from BV2__Bazaarvoice_Setting__c where BV2__Hostname_new__c = 'Production' limit 1];
        
        reviewBatch.filters = new BazaarvoiceTypesPhilips.Filters();
        reviewBatch.filters.startTimeSec = (reviewBatch.setting.BV2__LMDT_Review_mS__c).longValue() - Long.Valueof('3600000')*2;
        reviewBatch.filters.startTime = DateTime.newInstance(reviewBatch.filters.startTimeSec);
        reviewBatch.filters.endTime = DateTime.now();
        reviewBatch.filters.endTimeSec = reviewBatch.filters.endTime.getTime();
        reviewBatch.filters.contentType = 'reviews';
        reviewBatch.filters.ids =  new Set<String>{'test'};
        reviewBatch.filters.Offset = 1;
        allContents.add(reviewBatch);
        BatchGetAllContentsPhilips getAllContents = new BatchGetAllContentsPhilips();
        getAllContents.batchInfo = allContents;
        Test.startTest();       
        Database.executeBatch(getAllContents, 1); 
        Test.stopTest();
        System.assertEquals('Approved', [select BV2__Moderation_Status__c from BV2__Interaction__c limit 1].BV2__Moderation_Status__c);
    }
    
    private testMethod static void noInteractionUpdatedTest() {
        BV2__Bazaarvoice_Setting__c bs = [select BV2__Rating__c from BV2__Bazaarvoice_Setting__c limit 1];
        bs.BV2__Rating__c = 'All Contents';
        update bs;
        Test.setMock(HttpCalloutMock.class, new BazaarvoiceServicePhilipsMock.NoInteractionMock()); 
        List<BazaarvoiceTypesPhilips.BatchInfo> allContents = new List<BazaarvoiceTypesPhilips.BatchInfo>(); 
        BazaarvoiceTypesPhilips.BatchInfo reviewBatch = new BazaarvoiceTypesPhilips.BatchInfo();
        reviewBatch.setting = [select id, BV2__LMDT_Review_mS__c, BV2__Hostname__c, BV2__PassKey__c, BV2__Rating__c,
                               BV2__Moderation_Status__c, BV2__Locale_Filter_Data_Import__c from BV2__Bazaarvoice_Setting__c where BV2__Hostname_new__c = 'Production' limit 1];
        
        reviewBatch.filters = new BazaarvoiceTypesPhilips.Filters();
        reviewBatch.filters.startTimeSec = (reviewBatch.setting.BV2__LMDT_Review_mS__c).longValue() - Long.Valueof('3600000')*2;
        reviewBatch.filters.startTime = DateTime.newInstance(reviewBatch.filters.startTimeSec);
        reviewBatch.filters.endTime = DateTime.now();
        reviewBatch.filters.endTimeSec = reviewBatch.filters.endTime.getTime();
        reviewBatch.filters.contentType = 'reviews';
        reviewBatch.filters.ids =  new Set<String>{'test'};
        reviewBatch.filters.Offset = 1;
        allContents.add(reviewBatch);
        BatchGetAllContentsPhilips getAllContents = new BatchGetAllContentsPhilips();
        getAllContents.batchInfo = allContents;
        Test.startTest();       
        Database.executeBatch(getAllContents, 1); 
        Test.stopTest();
        System.assertEquals('SUBMITTED', [select BV2__Moderation_Status__c from BV2__Interaction__c limit 1].BV2__Moderation_Status__c);
    }
    
    private testMethod static void moreinteractionsUpdatedTest() {
        Test.setMock(HttpCalloutMock.class, new BazaarvoiceServicePhilipsMock.InteractionMock()); 
        List<BazaarvoiceTypesPhilips.BatchInfo> allContents = new List<BazaarvoiceTypesPhilips.BatchInfo>(); 
        BazaarvoiceTypesPhilips.BatchInfo reviewBatch = new BazaarvoiceTypesPhilips.BatchInfo();
        reviewBatch.setting = [select id, BV2__LMDT_Review_mS__c, BV2__Hostname__c, BV2__PassKey__c, BV2__Rating__c,
                               BV2__Moderation_Status__c, BV2__Locale_Filter_Data_Import__c from BV2__Bazaarvoice_Setting__c where BV2__Hostname_new__c = 'Production' limit 1];
        
        reviewBatch.filters = new BazaarvoiceTypesPhilips.Filters();
        reviewBatch.filters.startTimeSec = (reviewBatch.setting.BV2__LMDT_Review_mS__c).longValue() - Long.Valueof('3600000')*2;
        reviewBatch.filters.startTime = DateTime.newInstance(reviewBatch.filters.startTimeSec);
        reviewBatch.filters.endTime = DateTime.now();
        reviewBatch.filters.endTimeSec = reviewBatch.filters.endTime.getTime();
        reviewBatch.filters.contentType = 'reviews';
        reviewBatch.filters.ids =  new Set<String>{'test'};
        reviewBatch.filters.Offset = null;
        reviewBatch.filters.pageNumber = 1;
        reviewBatch.filters.pageSize = 1;
        allContents.add(reviewBatch);
        BatchGetAllContentsPhilips getAllContents = new BatchGetAllContentsPhilips();
        getAllContents.batchInfo = allContents;
        Test.startTest();       
        Database.executeBatch(getAllContents, 1); 
        Test.stopTest();
        System.assertEquals('Approved', [select BV2__Moderation_Status__c from BV2__Interaction__c limit 1].BV2__Moderation_Status__c);
    }
}