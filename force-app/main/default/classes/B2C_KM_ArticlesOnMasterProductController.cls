/*
 * Class Name:		B2C_KM_ArticlesOnMasterProductController
 * Description:		This class is written to get Knowledge Articles which having the record page Master CTN added in it.
 * Author: 			Piyush Sharma
 * Created on:		03 Nov 2022
 * Modified Log ******************
 * Modified:		13 Dec 2022 // Fixed the heap size issue
 * Modified: 		05 June 2024 // 3049780 PIL : Investigating Incorrect Article Assignments
*/
public without sharing class B2C_KM_ArticlesOnMasterProductController {
	@AuraEnabled  
    public static Map<String, List<sObject>> GetArticlesOfMasterProduct(String mpId) {
        Map<String, List<sObject>> keysAndArticles = new Map<String, List<sObject>>();
        String mpName = '';
        List<Master_Product__c> mProducts = [SELECT Id, Name FROM Master_Product__c WHERE Id =: mpId LIMIT 1];
        if(!mProducts.isEmpty()) {
            mpName = mProducts[0].Name;
        }
        List<sObject> articlesToReturn = new List<sObject>();
        
        List<B2C_KM_Master_Product_Fields__mdt> mdFields = [SELECT MasterLabel, Field_API__c, DeveloperName FROM B2C_KM_Master_Product_Fields__mdt ORDER BY DeveloperName ASC LIMIT 500];
        
        List<String> fields = new List<String>();
        if(!mdFields.isEmpty()) {
            List<sObject> mdRecords = new List<sObject>();
            for(B2C_KM_Master_Product_Fields__mdt mpf : mdFields) {
                mdRecords.add(mpf);
                if(mpf.Field_API__c != 'ArticleNumber' && mpf.Field_API__c != 'All_CTN_Information__c' && mpf.Field_API__c != 'PublishStatus' && mpf.Field_API__c != 'LastModifiedDate' && mpf.Field_API__c != 'CreatedDate') {
                    fields.add(mpf.Field_API__c);
                }
            }
            keysAndArticles.put('headers' , mdRecords);
        }
        
        String query = 'SELECT Id, All_CTN_Information__c, ArticleNumber, ToLabel(PublishStatus), format(LastModifiedDate), format(CreatedDate), ';
        query += String.join(fields, ', ');
        query += ' FROM Knowledge_Article__kav WHERE isMasterLanguage = true LIMIT 50000';

        for(sObject sObj : Database.query(query)) {
			if((String) sObj.get('All_CTN_Information__c') != 'n/a' && (String) sObj.get('All_CTN_Information__c') != 'N/A' 
               && (String) sObj.get('All_CTN_Information__c') != '' && String.isNotBlank((String) sObj.get('All_CTN_Information__c'))){
             	String ctns = (String) sObj.get('All_CTN_Information__c');				   
				if(ctns.split(',').contains(' ' +mpName) || ctns.split(',').contains(mpName)){
					articlesToReturn.add(sObj);					
				}
			}
        }
        keysAndArticles.put('articles' , articlesToReturn); 
        return keysAndArticles;
    }
}