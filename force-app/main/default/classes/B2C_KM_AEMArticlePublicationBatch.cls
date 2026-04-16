/**
@Classname:		B2C_KM_AEMArticlePublicationBatch 
@Description:	This class is written to schedule and batch AEM publication tracker.
@Author:		Sujit Nirkhe
@Modified: 		22/01/2020 - Created
@Modified: 		18/03/2021 - Piyush Sharma - US1237492 - KM:: Public Knowledge Base History - Logic Upgrade - added status Approved and Deleted logic.
@Modified: 		01/10/2021 - Piyush Sharma - US1529516 - KM:: URLs of each web article available in SFKM - added Metadata and url update part.
@Modified: 		12/10/2021 - Piyush Sharma - US1608999 - KM:: Update logic on the public knowledge base history - New field to check latest version and update records accordingly.
@Modified:      02-12-2025   Shanvi     -    US4045093 - ATHR issues:: - Avoid using Soql / Sosl queries without filters and limits
**/
global class B2C_KM_AEMArticlePublicationBatch  implements Schedulable, Database.Batchable<sObject>, Database.stateful, Database.AllowsCallouts{
    global void execute(SchedulableContext sc)
    {
        // US1237492, US2738221 - modified where clause.
        List<AEM_Article_Publication_Check__c> listAEMrecords = [SELECT Article_Number__c,Locale__c,Name,Publication_Date__c,Status__c FROM AEM_Article_Publication_Check__c WHERE (Status__c =:'New' OR Status__c = null) AND CreatedDate = LAST_N_DAYS:30];
        Set<String> validLocales = new Set<String>();
        for(AEM_Article_Publication_Check__c rec : listAEMrecords){
            validLocales.add(rec.Locale__c);
        }
        List<AEM_Article_Publication_Locale__c > locales = new List<AEM_Article_Publication_Locale__c >();
        for(String localeVar : validLocales){
            AEM_Article_Publication_Locale__c loc = new AEM_Article_Publication_Locale__c();
            loc.Locale__c = localeVar;
            locales.add(loc);
        }
        if(locales.size() > 0){
            insert locales;
        }
        B2C_KM_AEMArticlePublicationBatch batchInstance = new B2C_KM_AEMArticlePublicationBatch();
        database.executebatch(batchInstance,1);
    }
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, Name, Locale__c FROM AEM_Article_Publication_Locale__c' ;
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext bc, List<AEM_Article_Publication_Locale__c> records){
        // US1529516 - Fetching Metadata values and creating a Map of locale to url.
        List<B2C_KM_Website_URL__mdt> websiteURLs = [SELECT DeveloperName, MasterLabel, URL__c FROM B2C_KM_Website_URL__mdt LIMIT 10000];
        Map<String, String> urlByLocale = new Map<String, String>();
        for(B2C_KM_Website_URL__mdt web : websiteURLs) {
            urlByLocale.put(web.MasterLabel, web.URL__c);
        }
        
        List<String> localeList = new List<String>(); 
        for(AEM_Article_Publication_Locale__c loc : records){
            localeList.add(loc.Locale__c);
        }
        // US1237492 - modified where clause. AND // US1608999 - Added new field to check Latest article.
        List<AEM_Article_Publication_Check__c> listAEMrecords = [SELECT Article_Number__c, Locale__c, Name, Publication_Date__c,
                                                                 Status__c, Article_URL__c, Knowledge_Article__r.IsLatestVersion
                                                                 FROM AEM_Article_Publication_Check__c
                                                                 WHERE (Status__c =:'New' OR Status__c = null)
                                                                 AND Locale__c IN :localeList
                                                                ];
        Map<string,List<AEM_Article_Publication_Check__c>> publCheckMap = new Map <String, List<AEM_Article_Publication_Check__c>>();
        for(AEM_Article_Publication_Check__c rec : listAEMrecords){
            List<AEM_Article_Publication_Check__c> newPkbh = new List<AEM_Article_Publication_Check__c>();
            if(publCheckMap.ContainsKey(rec.Article_Number__c + rec.Locale__c)) {
                newPkbh.addAll(publCheckMap.get(rec.Article_Number__c + rec.Locale__c));
            } 
            newPkbh.add(rec);
            publCheckMap.put(rec.Article_Number__c + rec.Locale__c, newPkbh);
        }
        
        List<AEM_Article_Publication_Check__c> pkbhToUpdate = new List<AEM_Article_Publication_Check__c>();
        for(AEM_Article_Publication_Locale__c loc : records){
            B2C_KM_AEMArticlePublicationResp resp = B2C_KM_AEMArticlePublicationChecker.makeCallout(loc.Locale__c);
            // B2C_KM_AEMArticlePublicationResp resp = B2C_KM_FakeResponse.ReturnResponse(loc.Locale__c);
            if(resp.success == true) {
                for(B2C_KM_AEMArticlePublicationResp.Articles rec : resp.data.articles) {
                    if(publCheckMap.containsKey(rec.articleId.substring(2)+rec.locale)) {
                        // Get the list of Public Knowledge Base History
                        List<AEM_Article_Publication_Check__c> pkbhByMap = publCheckMap.get(rec.articleId.substring(2)+rec.locale);
                        
                        for(AEM_Article_Publication_Check__c pkbhRec: pkbhByMap) {
                            // US1237492 - added published and archived status.
                            // US1608999 - Checking article is latest or not.
                            if(rec.status == 'DELETED' && pkbhRec.Knowledge_Article__r.IsLatestVersion) {
                                pkbhRec.Status__c = 'Archived';
                            } else {
                                if(rec.status == 'APPROVED' || rec.status == 'DELETED') {
                                    pkbhRec.Status__c = 'Published';
                                    // US1237492 - update URL field for approved articles.
                                    if(urlByLocale.containsKey(rec.locale)) {
                                        pkbhRec.Article_URL__c = urlByLocale.get(rec.locale) + System.Label.B2C_KM_PostfixURL + rec.articleId; 
                                    }
                                } 
                            }
                            pkbhRec.Publication_Date__c = rec.publishedDate;
                            pkbhToUpdate.add(pkbhRec);
                        }
                    }       
                }
            }
        }
        update pkbhToUpdate;
    }
    global void finish(Database.BatchableContext bc){
        delete [SELECT Id, Name, Locale__c FROM AEM_Article_Publication_Locale__c LIMIT 5000];
    }
}