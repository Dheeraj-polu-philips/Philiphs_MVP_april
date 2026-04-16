public class ScheduleBazaarvoiceSyncPhilips implements Schedulable {
    public void execute(SchedulableContext SC) {
        List<BazaarvoiceTypesPhilips.BatchInfo> allContents = new List<BazaarvoiceTypesPhilips.BatchInfo>(); 
        BazaarvoiceTypesPhilips.BatchInfo reviewBatch = new BazaarvoiceTypesPhilips.BatchInfo();
        //Production
        //reviewBatch.setting = [select id, BV2__LMDT_Review_mS__c, BV2__Hostname__c, BV2__PassKey__c, BV2__Rating__c, BV2__Moderation_Status__c, BV2__Locale_Filter_Data_Import__c from BV2__Bazaarvoice_Setting__c where BV2__PassKey__c = 'caVxr7bMfMhFqWnRUrojeILiLU0EGDMiIzJXg7ULLbQfg' limit 1];
        //Staging
        //reviewBatch.setting = [select id, BV2__LMDT_Review_mS__c, BV2__Hostname__c, BV2__PassKey__c, BV2__Rating__c, BV2__Moderation_Status__c, BV2__Locale_Filter_Data_Import__c from BV2__Bazaarvoice_Setting__c where BV2__PassKey__c = 'caVtVnsZNsJ0iBUOfLuhfj3g4ahwXDTPRK4pwDa7EvVcM' limit 1];
                reviewBatch.setting = [select id, BV2__LMDT_Review_mS__c, BV2__Hostname__c, BV2__PassKey__c, BV2__Rating__c, BV2__Moderation_Status__c, BV2__Locale_Filter_Data_Import__c from BV2__Bazaarvoice_Setting__c  limit 1];

        reviewBatch.filters = new BazaarvoiceTypesPhilips.Filters();
        reviewBatch.filters.startTimeSec = (reviewBatch.setting.BV2__LMDT_Review_mS__c).longValue() - Long.Valueof('3600000')*3;
        reviewBatch.filters.startTime = DateTime.newInstance(reviewBatch.filters.startTimeSec);
        reviewBatch.filters.endTime = DateTime.now().addHours(-1);
        reviewBatch.filters.endTimeSec = reviewBatch.filters.endTime.getTime();
        reviewBatch.filters.contentType = 'reviews';
        allContents.add(reviewBatch);
        BatchGetAllContentsPhilips getAllContents = new BatchGetAllContentsPhilips();
        getAllContents.batchInfo = allContents;
        Database.executeBatch(getAllContents, 1);  
    }
}