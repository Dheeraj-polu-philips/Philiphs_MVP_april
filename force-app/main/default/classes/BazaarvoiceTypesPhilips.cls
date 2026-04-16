public with sharing class BazaarvoiceTypesPhilips {
    public class BatchInfo {
        public BV2__Bazaarvoice_Setting__c setting {get; set;}
        public Filters filters {get; set;}
        public Integer guid {get; set;}
        
        public BatchInfo() {
            guid = (Integer)(Math.random() * 10000000);
            filters = new Filters();
        }
    }
    
    public class Filters {
        public DateTime startTime {get; set;}
        public DateTime endTime {get; set;}
        public Integer pageSize {get; set;}
        public Integer pageNumber {get; set;}
        public Integer offset {get; set;}
        public Set<String> ids {get; set;}
        public Long startTimeSec{get; set;}
        public Long endTimeSec{get; set;}
        
        public String contentType {get; set;}
        
        public Filters() {
            pageNumber = 0;
            pageSize = 50;
        }
    }
}