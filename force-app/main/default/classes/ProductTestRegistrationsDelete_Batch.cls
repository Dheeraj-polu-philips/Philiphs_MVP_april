global class ProductTestRegistrationsDelete_Batch implements Schedulable,Database.Batchable<sObject>{
	global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        DateTime oneDayAgo=System.now().addHours(-24);   
        String query = 'SELECT Id FROM Product_Test_Registration__c WHERE Status__c = \'Rejected\' and CreatedDate<=:oneDayAgo';
        return Database.getQueryLocator(query);
	}
    global void execute(SchedulableContext SC){
    	ProductTestRegistrationsDelete_Batch batch = new ProductTestRegistrationsDelete_Batch();
        Database.executeBatch(batch,100) ;
    }
    global void execute(Database.BatchableContext BC, List<Product_Test_Registration__c> scopes){
        if(!scopes.isEmpty()){
            database.delete(scopes, false);
        }
    }    
    global void finish(Database.BatchableContext BC){
        
    }
}