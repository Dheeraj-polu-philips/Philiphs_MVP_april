/**
@Classname		:       B2C_KM_SearchLatestKnowledgeArticle
@Description	:     	This class is written to generate XML for Knowledge Article.
@Author			:		Piyush Sharma - July 01, 2021
@Modify			:		Piyush Sharma - September 20, 2022
**/
public class B2C_KM_SearchLatestKnowledgeArticle {
    @AuraEnabled
    public static List<sObject> fetchLookUpValues(String searchKeyWord, String ObjectName, List<sObject> ExcludeitemsList) {
        String searchKey = '%' + searchKeyWord + '%';
        List <sObject> returnList = new List <sObject> ();
        String sQuery =  'SELECT id, ArticleNumber, Title, Language, PublishStatus, All_CTN_Information__c FROM Knowledge_Article__kav WHERE ArticleNumber LIKE: searchKey AND islatestVersion = true AND IsMasterLanguage = true order by ArticleNumber ASC limit 100';
        
        List <sObject> lstOfRecords = Database.query(sQuery);
        for (sObject obj: lstOfRecords) {
            returnList.add(obj);
        }
        
        return returnList;
    }
}