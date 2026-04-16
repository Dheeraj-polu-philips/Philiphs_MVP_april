public with sharing class BatchGetAllContentsPhilips implements Database.Batchable<BazaarvoiceTypesPhilips.BatchInfo>, Database.AllowsCallouts, Database.Stateful {
    
    public List<BazaarvoiceTypesPhilips.BatchInfo> batchInfo;
    public Map<Integer, Integer> fetchedItems; 
    
    public BatchGetAllContentsPhilips() 
    {
        fetchedItems = new Map<Integer, Integer>();
    }
    
    public Iterable<BazaarvoiceTypesPhilips.BatchInfo> start(database.batchablecontext BC) 
    {   
        return batchInfo;    
    } 
    
    public void execute(Database.BatchableContext BC, List<BazaarvoiceTypesPhilips.BatchInfo> scope) 
    {
        for(BazaarvoiceTypesPhilips.BatchInfo bi : scope) 
        {
            BazaarvoiceServicePhilips bs = new BazaarvoiceServicePhilips(bi.setting);
            Integer itemsFetched = bs.getAllContentByFilter(bi.filters);
            fetchedItems.put(bi.guid, itemsFetched); 
        } 
    }
    
    public void finish(Database.BatchableContext info) 
    {
        List<BazaarvoiceTypesPhilips.BatchInfo> ongoingBatches = new List<BazaarvoiceTypesPhilips.BatchInfo>();
        for (BazaarvoiceTypesPhilips.BatchInfo bi : batchInfo) {
            if (fetchedItems.get(bi.guid) == bi.filters.pageSize) {
                if (bi.filters.offset != null) bi.filters.offset += bi.filters.pageSize;
                else if (bi.filters.pageNumber != null) bi.filters.pageNumber++;
                ongoingBatches.add(bi);
            }
        }
        if (!Test.isRunningTest() && ongoingBatches.size() > 0) {
            BatchGetAllContentsPhilips nextBatch = new BatchGetAllContentsPhilips();
            nextBatch.batchInfo = ongoingBatches;
            Database.executeBatch(nextBatch, 1);      
        }
    }
}