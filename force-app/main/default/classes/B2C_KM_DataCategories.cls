/***************************************************************************************************************************
Name: B2C_KM_DataCategories
Copyright © Philips
============================================================================================================================
Purpose: This class is used to get the Data Categories custom categories records
============================================================================================================================
Test Class:  B2C_KM_DataCategoriesTest
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula	     19/Mar/2025      This class is used to get the Data Categories custom categories records
***************************************************************************************************************************/

public with sharing class B2C_KM_DataCategories {
    
    @AuraEnabled
    public static WrapperKM getSelectedCategories(Id articleId) {
        List<B2C_Data_Category__c > dcList = new List<B2C_Data_Category__c >();
        WrapperKM sfKM = new WrapperKM();
        sfKM.dtCatList = dcList;
        Knowledge_Article__kav article = [SELECT Id, B2C_Data_Categories__c, PublishStatus, IsMasterLanguage FROM Knowledge_Article__kav WHERE Id = :articleId LIMIT 1];
        if(article.B2C_Data_Categories__c !=null){
            List<String> str = article.B2C_Data_Categories__c.split(';');
            List<String> dcIds = new List<String>();
            for(String st:str){
                dcIds.add(st.trim());
            }
            dcList = [SELECT Id, Name, B2C_Parent_Data_Category__c, B2C_KM_XML_Path__c, B2C_Top_Level_Category__c FROM B2C_Data_Category__c WHERE Id IN:dcIds];
            sfKM.dtCatList = dcList;
        }
        if(article.IsMasterLanguage && article.PublishStatus == 'Draft'){
            sfKM.disableButton = false;
        }else{
            sfKM.disableButton = true;
        }
        return sfKM;
    
    }
    
    // Fetch Data Categories and the selected categories for a Knowledge Article
    @AuraEnabled
    public static Map<String, Object> getArticleData(Id articleId) {
        
        Map<String, Object> result = new Map<String, Object>();
        Knowledge_Article__kav article = [SELECT Id, B2C_Data_Categories__c FROM Knowledge_Article__kav WHERE Id = :articleId LIMIT 1];
        result.put('selectedCategoryIds', article.B2C_Data_Categories__c); 
        List<B2C_Data_Category__c> categories = [SELECT Id, Name, B2C_Parent_Data_Category__c, B2C_KM_XML_Path__c, B2C_Top_Level_Category__c FROM B2C_Data_Category__c 
                                                WHERE B2C_Active__c  = TRUE ORDER BY Name];
        result.put('categories', categories);
        return result;
    }
    
    // Apex method to update 'B2C_Data_Categories__c' field
    @AuraEnabled
    public static void updateB2CDataCategories(String articleId, String categoryIds) {
       
		Knowledge_Article__kav article = new Knowledge_Article__kav();
        article.Id = articleId;
        article.B2C_Data_Categories__c = categoryIds;
        try {
            update article;
        } catch (Exception e) {
            throw new AuraHandledException('Error updating the Knowledge Article: ' + e.getMessage());
        }
    }
    
        public static void updateCategoryField(List<Knowledge_Article__kav> newArticles, Map<Id, Knowledge_Article__kav> oldMap, boolean isInsert) {        
        List<Knowledge_Article__kav> newKMArticles = new List<Knowledge_Article__kav>();
        Map<Id, Knowledge_Article__kav> oldKMMap = new Map<Id, Knowledge_Article__kav>();
        for(Knowledge_Article__kav ka : newArticles) {                
            if(ka.IsMasterLanguage == true &&  isInsert ) {
                newKMArticles.add(ka);                
                oldKMMap = null;                
            }
            if(ka.IsMasterLanguage == true &&  !isInsert &&( (ka.article_category__c != oldMap.get(ka.ID).article_category__c) 
			  || (ka.Grant_Group__c != oldMap.get(ka.ID).Grant_Group__c )|| 
			(ka.Main_Article_Group_Code__c != oldMap.get(ka.ID).Main_Article_Group_Code__c ))) {
                    newKMArticles.add(ka);            
                    oldKMMap.put(ka.Id, oldMap.get(ka.Id));                 
            }			            
        }
        if(!newKMArticles.isEmpty() ) {
			B2C_KM_DataCategories.updateCategoryFields(newKMArticles,oldKMMap);            
        }
    }
    
    
    // Apex method to update 'B2C_Data_Categories__c' field with article category, Grant Group and Product Category Values
    public static void updateCategoryFields(List<Knowledge_Article__kav> newArticles, Map<Id, Knowledge_Article__kav> oldMap) {
        Set<String> apiNamesToMatch = new Set<String>();
        Set<Id> existingCategoryIds = new Set<Id>();
		User userprof = [Select Id,Country,profile.name,Name from User where Id=:Userinfo.getUserId()];
        String uRoleId = UserInfo.getUserRoleId();
        String role;
        if(uRoleId!=null){
            UserRole managerRole = [select Id, DeveloperName from UserRole where id=:uRoleId];
			role = managerRole.DeveloperName;
        }
        
        List<String> magCodeLst = new List<String>();
        
        for (Knowledge_Article__kav article : newArticles) {
            Boolean grantGroupChanged = isChanged(article.grant_group__c, oldMap != null ? oldMap.get(article.Id).grant_group__c : null);
            Boolean articleCategoryChanged = isChanged(article.article_category__c, oldMap != null ? oldMap.get(article.Id).article_category__c : null);
			Boolean productCategoryChanged = isChanged(article.Main_Article_Group_Code__c, oldMap != null ? oldMap.get(article.Id).Main_Article_Group_Code__c : null);
            
            if (grantGroupChanged && article.grant_group__c != null) {
                
                if(!(article.Grant_Group__c).equalsIgnoreCase('Philips')
              			&& userprof.profile.Name != 'BL Content Specialist'){
                         String grantGroup = article.grant_group__c.replace(' ', '_');
                		apiNamesToMatch.add(grantGroup);   
                    
                }
                else if((!(article.Grant_Group__c).equalsIgnoreCase('Philips') &&
                         !(article.Grant_Group__c).equalsIgnoreCase('Philips ACG'))){ 
                             
                             String grantGroup = article.grant_group__c.replace(' ', '_');
                             if(role == grantGroup){
                                 apiNamesToMatch.add(grantGroup); 
                             }     
                }
                else if((article.Grant_Group__c).equalsIgnoreCase('Philips')){
                    apiNamesToMatch.add('Philips_PH');
                }
                
            }

            if (articleCategoryChanged && article.article_category__c != null) {
                String artType = article.article_category__c.replace(' ', '_').replace('&', '').replace('__', '_');
                apiNamesToMatch.add(artType);
            }
            if(productCategoryChanged && article.Main_Article_Group_Code__c != null){
                magCodeLst.add(article.Main_Article_Group_Code__c);
            }

            if ((grantGroupChanged || articleCategoryChanged || productCategoryChanged) && article.B2C_Data_Categories__c != null) {
                for (String idStr : article.B2C_Data_Categories__c.split(';')) {
                    try {
                        existingCategoryIds.add(Id.valueOf(idStr.trim()));
                    } catch (Exception e) {
                        // Skip invalid IDs
                    }
                }
            }
        }
		
        if (apiNamesToMatch.isEmpty() && existingCategoryIds.isEmpty()) return;
        
		map<String,String> magCodeMap = new map<String,String>();
        for(MAG_Product_Category_Mapping__c pcm: [select Product_Group__c,MAG_Code__c from 
                                                  MAG_Product_Category_Mapping__c  where 
                                                  MAG_Code__c in: magCodeLst])
        {
            magCodeMap.put(pcm.MAG_Code__c, pcm.Product_Group__c);
            apiNamesToMatch.add(pcm.Product_Group__c.replace(' ','_'));
        }
        
        Map<String, B2C_Data_Category__c> apiNameToCategory = new Map<String, B2C_Data_Category__c>();
        Map<Id, B2C_Data_Category__c> idToCategory = new Map<Id, B2C_Data_Category__c>();

        for (B2C_Data_Category__c cat : [
            SELECT Id, B2C_API_Name__c, B2C_Top_Level_Category__c
            FROM B2C_Data_Category__c
            WHERE B2C_API_Name__c IN :apiNamesToMatch OR Id IN :existingCategoryIds
        ]) {
            apiNameToCategory.put(cat.B2C_API_Name__c, cat);
            idToCategory.put(cat.Id, cat);
        }
		Map<String, Boolean> changedCat = new Map<String, Boolean>();
        for (Knowledge_Article__kav article : newArticles) {
            Boolean grantGroupChanged = isChanged(article.grant_group__c, oldMap != null ? oldMap.get(article.Id).grant_group__c : null);
            changedCat.put('Grant Group',grantGroupChanged);
            Boolean articleCategoryChanged = isChanged(article.article_category__c, oldMap != null ? oldMap.get(article.Id).article_category__c : null);
            changedCat.put('Article Category',articleCategoryChanged);
            Boolean productCategoryChanged = isChanged(article.Main_Article_Group_Code__c, oldMap != null ? oldMap.get(article.Id).Main_Article_Group_Code__c : null);
            changedCat.put('Product Category',productCategoryChanged);

            if (!grantGroupChanged && !articleCategoryChanged && !productCategoryChanged) continue;

            article.B2C_Data_Categories__c = buildUpdatedCategory(
                article,
                apiNameToCategory,
                idToCategory,
                changedCat,
                userprof,
                role,
                magCodeMap
            );

        }
    }

    private static Boolean isChanged(String newVal, String oldVal) {
        return newVal != oldVal;
    }

    private static String buildUpdatedCategory(
        Knowledge_Article__kav article,
        Map<String, B2C_Data_Category__c> apiNameToCategory,
        Map<Id, B2C_Data_Category__c> idToCategory,
        Map<String, Boolean> changedCat,
        User userprof,
        String role,
        map<String,String> magCodeMap
    ) {
        Set<Id> updatedIds = new Set<Id>();
        String ggCat = 'Grant Group';
        String artCat = 'Article Category';
        String prodCat = 'Product Category';
        Boolean grantGroupChanged = changedCat.get(ggCat);
        Boolean articleCategoryChanged = changedCat.get(artCat);
        Boolean productCategoryChanged = changedCat.get(prodCat);
        // Retain existing IDs that are not being replaced
        if (article.B2C_Data_Categories__c != null) {
            for (String idStr : article.B2C_Data_Categories__c.split(';')) {
                try {
                    Id catId = Id.valueOf(idStr.trim());
                    B2C_Data_Category__c cat = idToCategory.get(catId);
                    if (cat != null) {
                        if ((grantGroupChanged && cat.B2C_Top_Level_Category__c == ggCat) ||
                            (articleCategoryChanged && cat.B2C_Top_Level_Category__c == artCat) ||
                           (productCategoryChanged && cat.B2C_Top_Level_Category__c == prodCat)) {
                            continue; // remove
                        }
                        updatedIds.add(catId); // keep
                    }
                } catch (Exception e) {
                    continue;
                }
            }
        }

        // Add new grant group match
        if (grantGroupChanged && article.grant_group__c != null) {
            String grantGroup;
            if(!(article.Grant_Group__c).equalsIgnoreCase('Philips')
               && userprof.profile.Name != 'BL Content Specialist'){
                   grantGroup = article.grant_group__c.replace(' ', '_');
            }
            else if((!(article.Grant_Group__c).equalsIgnoreCase('Philips') &&
                         !(article.Grant_Group__c).equalsIgnoreCase('Philips ACG'))){ 
                             
                    String gtgroup = article.grant_group__c.replace(' ', '_');
                             if(role == gtgroup){
                                 grantGroup = article.grant_group__c.replace(' ', '_');
                             }     
                }
            else if((article.Grant_Group__c).equalsIgnoreCase('Philips')){
                 grantGroup = 'Philips_PH';
           	}
            
            if (apiNameToCategory.containsKey(grantGroup)) {
                B2C_Data_Category__c cat = apiNameToCategory.get(grantGroup);
                if (cat.B2C_Top_Level_Category__c == ggCat) {
                    updatedIds.add(cat.Id);
                }
            }
        }

        // Add new article category match
        if (articleCategoryChanged && article.article_category__c != null) {
            String artType = article.article_category__c.replace(' ', '_').replace('&', '').replace('__', '_');
            if (apiNameToCategory.containsKey(artType)) {
                B2C_Data_Category__c cat = apiNameToCategory.get(artType);
                if (cat.B2C_Top_Level_Category__c == artCat) {
                    updatedIds.add(cat.Id);
                }
            }
        }

        //Add new product Category match
        if(productCategoryChanged && article.Main_Article_Group_Code__c != null && magCodeMap.size()>0){
            String prodType = magCodeMap.get(article.Main_Article_Group_Code__c).replace(' ','_');
            if (apiNameToCategory.containsKey(prodType)) {
                B2C_Data_Category__c cat = apiNameToCategory.get(prodType);
                if (cat.B2C_Top_Level_Category__c == prodCat) {
                    updatedIds.add(cat.Id);
                }
            } 
        }

        List<String> idStrings = new List<String>();
        for (Id idVal : updatedIds) {
            idStrings.add(String.valueOf(idVal));
        }

        return String.join(idStrings, ';');
    }

    public class WrapperKM{
        @AuraEnabled
        public List<B2C_Data_Category__c > dtCatList{get;set;}
        @AuraEnabled
        public Boolean disableButton{get;set;}
    }
    
    

}