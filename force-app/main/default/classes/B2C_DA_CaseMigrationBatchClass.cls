global class B2C_DA_CaseMigrationBatchClass implements Database.Batchable<sobject>,Database.Stateful {
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        Date dateSplit = Date.valueOf(System.Label.DA_PH_SplitDate);
        String query1 = 'Select id,Business_Type__c,Product__r.Group_Code__c from case where (Product__r.Group_Code__c='+'\''+'HOUSEHOLD_PRODUCTS_GR'+'\''+' or Product__r.Group_Code__c='+'\''+'KITCHEN_APPLIANCES_GR'+'\''+' or Product__r.Group_Code__c='+'\''+'SUA_COZINHA_GR'+'\') and createdDate >: dateSplit and Business_Type__c!='+'\'DA\'';
        System.debug('Query1'+query1);
         return Database.getQueryLocator(query1);
    }
	global void execute(Database.BatchableContext BC , List<Case> casesToUpdate)
    {
        System.debug('Total Count of cases '+casesToUpdate.size());System.debug('CaseRcvd'+casesToUpdate);
        if(casesToUpdate!=null && casesToUpdate.size()>0)    {
        for(case c : casesToUpdate)    
            {
                System.debug('Product gc'+c.Product__r.Group_Code__c);
               c.Business_Type__c='DA';
            }
        try{
           update casesToUpdate;
        }
        catch(Exception e)
        {
            System.debug('Error '+e.getMessage());
        }
        }
    }
    global void finish(Database.BatchableContext BC)
    {
        
    }
}