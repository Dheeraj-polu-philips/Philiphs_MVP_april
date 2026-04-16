/**
@Classname		:	B2C_KM_SyncCTNs
@Description	:	This class is written to update CTNs on translations if different than master.
@Author			:	Piyush Sharma - May 19, 2021
@Note		  	:   Use batch size 1 alwyas due to Articles publication is a DML and it takes Id one by one.
**/
global class B2C_KM_SyncCTNs implements Database.Batchable<sObject>,Database.Stateful
{
    global List<KnowledgeArticle> listKM = new List<KnowledgeArticle>();
    global List<KnowledgeArticle> start(Database.BatchableContext BC) {  
        listKM = [SELECT Id FROM KnowledgeArticle WHERE MasterLanguage = :'en_US']; 
        
        return listKM;
    }  
    
    //Execute method 
    global void execute(Database.BatchableContext BC, List<KnowledgeArticle> scope) {
        
        List<Knowledge_Article__kav> kaList = new List<Knowledge_Article__kav>();
        List<Id> kaIdsList = new List<Id>();
        for(KnowledgeArticle ka : scope) {
            kaIdsList.add(ka.Id);
        }
        
        Knowledge_Article__kav masKA;
        List<Knowledge_Article__kav> tranKA = new List<Knowledge_Article__kav>();
        try {
            kaList = [SELECT
                      Id, isMasterLanguage, Language, Grant_Group__c,All_CTN_Information__c,
                      Assigned_Products_Count__c, IsLatestVersion, KnowledgeArticleId, PublishStatus,
                      VersionNumber, ArticleNumber, Business_Group_Code__c
                      FROM Knowledge_Article__kav
                      WHERE KnowledgeArticleId = :kaIdsList[0]
                      AND IsLatestVersion= :True
                     ];
            
            //Below variable will bypass trigger
            B2C_KM_UpdateOwnerControllerBatch.kmc = True;  
            
            Boolean errorFlag = False;
            for(Knowledge_Article__kav ka : kaList) {
                
                if(ka.isMasterLanguage == True) {
                    if(ka.PublishStatus == 'Online') {
                        if(masKA == null) {
                            masKA = ka;
                        }
                    } else {
                        //Do nothing if Master is in Draft
                        return;
                    }
                } else {
                    if(ka.PublishStatus == 'Online'){
                        tranKA.add(ka);
                    } else {
                        //Do nothing if translation is in Draft
                        return;
                    }
                }
            }
            // Created List to Fix SONAR issues 3490958-Anshuman
            List<Knowledge_Article__kav> kalistTran = new List<Knowledge_Article__kav>();
            Boolean isMasterUpdation = true;
            for(Knowledge_Article__kav ka : tranKA) {
                if(masKA.All_CTN_Information__c != ka.All_CTN_Information__c){
                    if(isMasterUpdation) {
                        String masterNewId = KbManagement.PublishingService.editOnlineArticle(masKA.KnowledgeArticleId, false);
                        Knowledge_Article__kav newTranMaster = [Select Id,KnowledgeArticleId From Knowledge_Article__kav WHERE Id =: masterNewId];
                        KbManagement.PublishingService.publishArticle(newTranMaster.KnowledgeArticleId, true);
                        isMasterUpdation = false;
                    }
                    
                    
                    String id = KbManagement.PublishingService.editPublishedTranslation(ka.KnowledgeArticleId, ka.Language, false);
                    Knowledge_Article__kav newTran = [Select Id,Assigned_Products_Count__c,All_CTN_Information__c From Knowledge_Article__kav WHERE Id =: id];
                    newTran.All_CTN_Information__c = masKA.All_CTN_Information__c;
                    newTran.Assigned_Products_Count__c = masKA.Assigned_Products_Count__c;
                    kalistTran.add(newTran);
                    
                }
            }
            //added to fix SONAR Qube issues
            if(!kalistTran.isEmpty()){
                update kalistTran;
                for(Knowledge_Article__kav kav : kalistTran){
                    KbManagement.PublishingService.completeTranslation(kav.Id);                    
                }
            }
        } catch(Exception e) {
            System.debug('Failed - ' + e);
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'CTN Sync Failed', Error_Status__c = 'New', Error_Description__c = e.getMessage(), Internal_ID__c =masKA.Id , Interface_Field_1__c = masKA.ArticleNumber, Interface_Field_2__c = masKA.Language, Interface_Field_3__c = masKA.PublishStatus, Interface_Field_4__c = String.valueOf(masKA.VersionNumber));
        }
    }   
    
    //Finish method  
    global void finish(Database.BatchableContext BC) {
    }
}