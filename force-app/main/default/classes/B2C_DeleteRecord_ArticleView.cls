/**
* @Class Name    : B2C_DeleteRecord_ArticleView
* @Description   : This batch class is written to remove data older than 3 months at run time on Article View object
* @Author        : Karan Arora
* @Last Modified : 27/02/2017
**/

global class B2C_DeleteRecord_ArticleView implements Schedulable,Database.Batchable<sObject>{
    
    Global Date startDate;
    global List<Article_View__c> start(Database.BatchableContext BC) 
    {
        startDate = Date.today().addDays(-Integer.valueOf(Label.B2C_Article_View_Auto_Delete_Days));
        
        List<Article_View__c> LstArt = new List<Article_View__c>();
        LstArt = [select Id FROM Article_View__c WHERE Created_Date_Time__c <= :startDate];
                     system.debug('BatchClass'+LstArt);                   
        return LstArt;
    }  
    
    global void execute(SchedulableContext SC) {
             B2C_DeleteRecord_ArticleView batchInstance = new B2C_DeleteRecord_ArticleView();
             database.executebatch(batchInstance);
    }
              
    global void execute(Database.BatchableContext BC, List<Article_View__c> scope) 
    {
     if(scope.size()>0 && !scope.IsEmpty())
     delete scope;
    }
     global void finish(Database.BatchableContext BC) 
    {}
}