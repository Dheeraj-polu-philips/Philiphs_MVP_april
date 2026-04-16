/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   24-05-2019 
* Description   :  server side class for getting data from user object
* Modification Log:
*    
*   Developer           Date          Description
*    
*    SKundu         24-05-2019       Created  
*****************************************************************************************/
public with sharing class B2C_KM_UpdateOwnerController {
    @AuraEnabled
    public static List < User > fetchUser(String searchKeyWord) {
    	String searchKey = searchKeyWord + '%';
  		List < User > returnList = new List < User > ();
 		List < User > usrLst = [select id, Name from User where Name LIKE: searchKey];
		for (User usr: usrLst) {
        	returnList.add(usr);
        }
        return returnList;
 	}
    @AuraEnabled
    public static integer updateRecord(ID OwnerId, String OldOwner) {
        System.debug('---params---'+OwnerId+'----'+oldowner);
    	String phPrf = 'PH Content Specialist';
        String phlps = 'PHILIPS';
        String semi = ';';
        String comma = ',';
        List<id> kaIds = new List<id>();
        List<Id> articleIDs = new List<Id>();
        LIST<ID> arTKIDLst = new List<ID>();
        List<String> arKIDLst = new List<String>();
        List<String> arId = new List<String>();  
        Map<Id,List<Id>> draftKAMap = new Map<Id,List<Id>>();
        Map<Id,List<Id>> pubKAMap = new Map<Id,List<Id>>();
        List<Knowledge_Article__kav> finalKADTLst = new List<Knowledge_Article__kav>();
        List<Knowledge_Article__kav> finalKAPLst = new List<Knowledge_Article__kav>(); 
        List<Knowledge_Article__kav> finalKAPubLst = new List<Knowledge_Article__kav>(); 
        List<id> idLst = New List<id>();
        LIST<Knowledge_Article__kav> upsertLst = new LIST<Knowledge_Article__kav>();
        LIST<Knowledge_Article__kav> upsertNewLst= new LIST<Knowledge_Article__kav>();
        LIST<Knowledge_Article__kav> upsertTrKALst= new LIST<Knowledge_Article__kav>();
        List<Knowledge_Article__kav> knDTLst = new List<Knowledge_Article__kav>();
        List<Knowledge_Article__kav> knPBLst = new List<Knowledge_Article__kav>();
        if(System.UserInfo.getProfileId() == [SELECT ID FROM PROFILE WHERE NAME =:phPrf].ID){
        	knDTLst=  [SELECT ID,Title,KnowledgeArticleId,ArticleNumber,isMasterLanguage,Language,publishstatus,Grant_Group__c,
                                               Owner__r.Name  FROM Knowledge_Article__kav WHERE Owner.Name =:oldOwner AND 
                                               PUBLISHSTATUS='DRAFT' AND Grant_Group__c =:phlps ];
        	knPBLst= [SELECT ID,Title,KnowledgeArticleId,ArticleNumber,Language,isMasterLanguage,publishstatus,Grant_Group__c,
                                               Owner__r.Name   FROM Knowledge_Article__kav WHERE Owner.Name =:oldOwner AND 
                                               PUBLISHSTATUS='ONLINE' AND Grant_Group__c =:phlps];
        }
        else{
            knDTLst=  [SELECT ID,Title,KnowledgeArticleId,ArticleNumber,isMasterLanguage,Language,publishstatus,
                                               Owner__r.Name  FROM Knowledge_Article__kav WHERE Owner.Name =:oldOwner AND 
                                               PUBLISHSTATUS='DRAFT' ];
        	knPBLst= [SELECT ID,Title,KnowledgeArticleId,ArticleNumber,Language,isMasterLanguage,publishstatus,
                                               Owner__r.Name   FROM Knowledge_Article__kav WHERE Owner.Name =:oldOwner AND 
                                               PUBLISHSTATUS='ONLINE'];
        }
        System.debug('--knDTLst--'+knDTLst);
        //creating map of kaid and list of draft articles
        For(Knowledge_Article__kav kRec : knDTLst){
            if(draftKAMap.containsKey(kRec.KnowledgeArticleId)){
                idLst.add(kRec.Id);
                draftKAMap.put(kRec.KnowledgeArticleId,idLst); 
            }
            else{
                idLst = new List<Id>();
                idLst.add(kRec.Id);
                draftKAMap.put(kRec.KnowledgeArticleId,idLst);
            }  
        }
        System.debug('---draftKAMap---'+draftKAMap);
        //creating map of kaid and list of published articles
        For(Knowledge_Article__kav kRec : knPBLst){
            if(pubKAMap.containsKey(kRec.KnowledgeArticleId)){
                idLst.add(kRec.Id);
                pubKAMap.put(kRec.KnowledgeArticleId,idLst); 
            }
            else{
                idLst = new List<Id>();
                idLst.add(kRec.Id);
                pubKAMap.put(kRec.KnowledgeArticleId,idLst);
            } 
        }
        //checking the published articles if any draft version present remove from main list
        For(Knowledge_Article__kav kRec : knPBLst){
            if(!draftKAMap.containsKey(kRec.KnowledgeArticleId)){
            	finalKAPLst.add(kRec);    
            }
        }
        
        List<Id> kartId = new List<Id>();
        //getting KNOWLEDGEARTICLEID of the translated articles
        For(Knowledge_Article__kav kRec :finalKAPLst){
            kartId.add(kRec.KnowledgeArticleId);
        }
        //getting the list of all translated articles for published one
        For(Knowledge_Article__kav kaRec :[SELECT ID,LANGUAGE,Title,KnowledgeArticleId,ArticleNumber,IsMasterLanguage FROM 
                                               Knowledge_Article__kav where PUBLISHSTATUS='ONLINE' 
                                               AND KNOWLEDGEARTICLEID IN:kartId]){
            	finalKAPubLst.add(kaRec);                                                   
        }
        //checking if draft version of published article present then to exclude
        For(Knowledge_Article__kav kRec : knDTLst){
            if(!pubKAMap.containsKey(kRec.KnowledgeArticleId)){
            	finalKADTLst.add(kRec);    
            }
        }
        //draft articles updated with owner
        FOR(Knowledge_Article__kav knRec : finalKADTLst){
            knRec.Owner__C = OwnerId;
            upsertLst.add(knRec);
        }
        System.debug('---upsertLst---size----'+upsertLst.size());
        System.debug('---upsertLst---'+upsertLst);
        //edit published master article
        FOR(Knowledge_Article__kav knRec : finalKAPLst){
            String recId = knRec.KnowledgeArticleId;
            try{
            	String kbId = KbManagement.PublishingService.editOnlineArticle(recId, false);
              	arKIDLst.add(knRec.KnowledgeArticleId);
            }
            catch(Exception ex){
                System.debug('Error :'+ex.getMessage());
            }
        }
        
        //Looking for draft articles of published ones
        FOR(Knowledge_Article__kav knRec : [SELECT ID, OWNER__c,KnowledgeArticleId,ArticleNumber,publishstatus,IsMasterLanguage 
                                            FROM Knowledge_Article__kav where KnowledgeArticleId IN:arKIDLst 
                                            AND publishstatus='DRAFT']){
            knRec.Owner__c = OwnerId;
            articleIDs.add(knRec.KnowledgeArticleId);  
            upsertNewLst.add(knRec);
        }
        try{
            if(Schema.sObjectType.Knowledge_Article__kav.fields.Owner__C.isUpdateable()){
                List<Database.SaveResult> result = Database.update(upsertLst,false);
                System.debug('---result Draft---'+result);
                List<Database.SaveResult> resultLst = Database.update(upsertNewLst,false);
        	}
        }
        catch(Exception ex){
              throw new AuraHandledException('Error: You are unauthorized to update the owner'+ex.getMessage());
        }
        //publish the updated articles - master article
        For(Knowledge_Article__kav knRec : upsertNewLst){
            String id = knRec.KnowledgeArticleId;
            try{
                KbManagement.PublishingService.publishArticle(id, false);
            }
            Catch(Exception ex){
                System.debug('Error:'+ex.getMessage());
            }
    
        }
        
        //edit published article- translated 
        FOR(Knowledge_Article__kav knRec : finalKAPubLst){
            String recId = knRec.KnowledgeArticleId;
            try{
                if(knRec.isMasterLanguage==false){
            		String kbId = KbManagement.PublishingService.editPublishedTranslation(recId,knRec.Language, false);
                    arTKIDLst.add(knRec.KnowledgeArticleId);
                }
            }
            catch(Exception ex){
                System.debug('Error :'+ex.getMessage());
            }
        }
        //Looking for draft articles of published translated ones
        FOR(Knowledge_Article__kav knRec : [SELECT ID, OWNER__c,KnowledgeArticleId,ArticleNumber,IsMasterLanguage,publishstatus 
                                            FROM Knowledge_Article__kav where KnowledgeArticleId IN:arTKIDLst AND 
                                            publishstatus='DRAFT']){
            knRec.Owner__c = OwnerId;
            articleIDs.add(knRec.KnowledgeArticleId);  
            upsertTrKALst.add(knRec);
        }
        try{
            if(Schema.sObjectType.Knowledge_Article__kav.fields.Owner__C.isUpdateable()){
                List<Database.SaveResult> resultTKA = Database.update(upsertTrKALst,false);
        	}
        }
        catch(Exception ex){
              throw new AuraHandledException('Error: You are unauthorized to update the owner'+ex.getMessage());
        }
        For(Knowledge_Article__kav knRec : upsertTrKALst){
        	kaIds.add(knRec.KnowledgeArticleId);	
        }
        For(Knowledge_Article__kav knRec : [SELECT ID,KnowledgeArticleId FROM Knowledge_Article__kav 
                                            WHERE PUBLISHSTATUS='DRAFT' AND KnowledgeArticleId=:kaIds]){
			KbManagement.PublishingService.completeTranslation(knRec.id);
        }
        return upsertLst.size()+upsertNewLst.size()+upsertTrKALst.size();
    }
}