/**
@Classname:		B2C_KM_WebsiteURL 
@Description:	This class is written to run a one time batch to update Article URL field in object-public knowledge base history.
@Author:		Piyush Sharma
@Modified: 		01/10/2021 - Created
**/
global class B2C_KM_WebsiteURL implements Database.Batchable<sObject>,Database.Stateful
{
    global List<Knowledge_Article__kav> listKM = new List<Knowledge_Article__kav>();
    global List<AEM_Article_Publication_Check__c> pkbhRecords = new List<AEM_Article_Publication_Check__c>();
    global Database.QueryLocator start(Database.BatchableContext BC) {  
        String ArticleId = System.Label.B2C_KM_PostfixURL_Article_Id;
        if(ArticleId == 'Batch') {
            return Database.getQueryLocator([SELECT Id, Knowledge_Article__c, Article_Number__c, Article_URL__c, Name, Locale__c, Status__c,
                           Publication_Date__c, Knowledge_Article__r.IsMasterLanguage, Knowledge_Article__r.IsLatestVersion
                           FROM AEM_Article_Publication_Check__c WHERE Publication_Date__c != null AND Article_URL__c = null 
                           AND Knowledge_Article__r.IsMasterLanguage = true AND Knowledge_Article__r.IsLatestVersion = true]);
        } else {
            return Database.getQueryLocator([SELECT Id, Knowledge_Article__c, Article_Number__c, Article_URL__c, Name, Locale__c, Status__c,
                           Publication_Date__c, Knowledge_Article__r.IsMasterLanguage, Knowledge_Article__r.IsLatestVersion
                           FROM AEM_Article_Publication_Check__c WHERE Publication_Date__c != null
                           AND Knowledge_Article__r.IsMasterLanguage = true AND Knowledge_Article__r.IsLatestVersion = true
                           AND Knowledge_Article__r.Id = :ArticleId]);
        }
    }  
    
    //Execute method 
    global void execute(Database.BatchableContext BC, List<AEM_Article_Publication_Check__c> scope) {
        // Fetch Metadata to update the website details.
        List<B2C_KM_Website_URL__mdt> websiteURLs = [SELECT DeveloperName, MasterLabel, URL__c FROM B2C_KM_Website_URL__mdt];
        Map<String, String> urlByLocale = new Map<String, String>();
        for(B2C_KM_Website_URL__mdt web : websiteURLs) {
            urlByLocale.put(web.MasterLabel, web.URL__c);
        }
        
        List<AEM_Article_Publication_Check__c> recordsToUpdate = new List<AEM_Article_Publication_Check__c>();
        
        for(AEM_Article_Publication_Check__c pkbh : scope) {
            if(urlByLocale.containsKey(pkbh.Locale__c)) {
                pkbh.Article_URL__c = urlByLocale.get(pkbh.Locale__c) + System.Label.B2C_KM_PostfixURL + 'XC' + pkbh.Article_Number__c;
                recordsToUpdate.add(pkbh);
            }
        }
        update recordsToUpdate;
    }
    
    //Finish method  
    global void finish(Database.BatchableContext BC) {
    }
}