/**
@Classname    :  B2C_KM_BLMigrationGeneric
@Description  :  This class is written to migrate Brand Licenses using gereric approach.
@Author       :  Piyush Sharma - June 1, 2021
@Note		  :  Batch will be excute with size 1 only.
@Last Modified:
Name                 Date                         Description
Shanvi              02-12-2025                    US4045093 ATHR issues - Avoid using Soql / Sosl queries without filters and limits
**/
global class B2C_KM_BLMigrationGeneric implements Database.Batchable<sObject>,Database.Stateful
{
    global static boolean isBLMigration = false;
    global List<KnowledgeArticle> listKM = new List<KnowledgeArticle>();
    global List<KnowledgeArticle> start(Database.BatchableContext BC) {  
        listKM = [SELECT Id FROM KnowledgeArticle WHERE MasterLanguage = :'en_US']; 
        return listKM;
    }  
    
    //Execute method 
    global void execute(Database.BatchableContext BC, List<KnowledgeArticle> scope) {
        // isBLMigration used to stop execution of Process builder calling Class (B2C_Knowledge_GrantGroup_Update_XC)
        isBLMigration = true;
        
        List<Knowledge_Article__kav> kaList = new List<Knowledge_Article__kav>();
        List<Id> kaIdsList = new List<Id>();
        for(KnowledgeArticle ka : scope){
            kaIdsList.add(ka.Id);
        }
        try{
            kaList = [SELECT
                      Id, isMasterLanguage, Language, Grant_Group__c,
                      IsLatestVersion, KnowledgeArticleId, PublishStatus,
                      VersionNumber, ArticleNumber, Business_Group_Code__c
                      FROM Knowledge_Article__kav
                      WHERE KnowledgeArticleId = :kaIdsList[0]
                      AND IsLatestVersion= :True
                      AND Grant_Group__c = :Label.B2C_KM_BLMigrationFrom
                     ];
            
            Knowledge_Article__kav masKA;
            List<Knowledge_Article__kav> tranKA = new List<Knowledge_Article__kav>();
            //Below variable will bypass trigger
            B2C_KM_UpdateOwnerControllerBatch.kmc = True;  
            Boolean errorFlag = False;
            Error_Log__c errLogRec;
            for(Knowledge_Article__kav ka : kaList) {
                if(ka.isMasterLanguage == True) {
                    if(ka.PublishStatus == 'Online') {
                        if(masKA == null) {
                            masKA = ka;
                        }
                    } else {
                        errLogRec = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'BL Migration Failed - Draft/Archieved Master', Error_Status__c = 'New',
                                                     Error_Description__c = 'BL Migration Failed - Draft/Archieved Master',
                                                     Internal_ID__c = ka.Id, Interface_Field_1__c = ka.ArticleNumber, Interface_Field_2__c = ka.Language,
                                                     Interface_Field_3__c = ka.PublishStatus, Interface_Field_4__c = String.valueOf(ka.VersionNumber));
                        errorFlag = true;
                        break;
                    }
                } else {
                    if(ka.PublishStatus == 'Online') {
                        tranKA.add(ka);
                    } else {
                        errLogRec = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'BL Migration Failed - Draft Translation', Error_Status__c = 'New',
                                                     Error_Description__c = 'BL Migration Failed - Draft Translation', Internal_ID__c = ka.Id, Interface_Field_1__c = ka.ArticleNumber,
                                                     Interface_Field_2__c = ka.Language, Interface_Field_3__c = ka.PublishStatus, Interface_Field_4__c = String.valueOf(ka.VersionNumber));
                        errorFlag = true;
                        break;
                    }
                }
            }
            if(errorFlag == true) {
                insert errLogRec;
                return;
            }
            if(masKA != NULL) {
                String articleId = masKA.KnowledgeArticleId;
                String id = KbManagement.PublishingService.editOnlineArticle(articleId, false);
                
                // Remove old Data Category Selection
                List<Knowledge_Article__DataCategorySelection> dcListDelete = new List<Knowledge_Article__DataCategorySelection>();
                Knowledge_Article__kav newMasKA = [Select Id, Grant_Group__c From Knowledge_Article__kav Where Id = :id];
                newMasKA.Grant_Group__c = Label.B2C_KM_BLMigrationTo;
                update newMasKA;
                
                for(Knowledge_Article__DataCategorySelection dks: [SELECT id,DataCategoryGroupName,DataCategoryName
                                                                   FROM Knowledge_Article__DataCategorySelection 
                                                                   WHERE ParentId = :newMasKA.Id]) {
                                                                       if(dks.DataCategoryGroupName == 'Grant_Group') {
                                                                           dcListDelete.add(dks);
                                                                       }
                                                                   }
                if(dcListDelete != null && dcListDelete.size() > 0) {
                    delete dcListDelete;
                }
                
                // Add new Data Category Selection
                Knowledge_Article__DataCategorySelection newDC = new Knowledge_Article__DataCategorySelection();
                newDC.DataCategoryGroupName = 'Grant_Group';
                newDC.DataCategoryName = Label.B2C_KM_BLMigrationTo;
                newDC.ParentId = newMasKA.Id;
                insert newDC;
                KbManagement.PublishingService.publishArticle(articleId, true);
                
            }
            if(tranKA.size()>0) {
                List<Knowledge_Article__kav> updateNewTran = new List<Knowledge_Article__kav>();
                for(Knowledge_Article__kav ka : tranKA) {
                    String id = KbManagement.PublishingService.editPublishedTranslation(ka.KnowledgeArticleId, ka.Language, false);
                    Knowledge_Article__kav newTran = new Knowledge_Article__kav();
                    newTran.Id = id;
                    newTran.Grant_Group__c = Label.B2C_KM_BLMigrationTo;
                    updateNewTran.add(newTran);
                }
                if(!updateNewTran.isEmpty()){
                    List<Database.SaveResult> result = database.update(updateNewTran, false);
                    for(Database.SaveResult res: result){
                        if(res.isSuccess()){
                            KbManagement.PublishingService.completeTranslation(res.getId());
                        }
                        else{
                        	Error_Log__c errLogRecExp = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'BL Migration Failed', Error_Status__c = 'New', 
                                                                      Error_Description__c = 'Failed to update Knowledge_Article__kav record for ' + res.getId(), 
                                                                      Internal_ID__c =kaList[0].Id , 
                                                                      Interface_Field_1__c = kaList[0].ArticleNumber, 
                                                                      Interface_Field_2__c = kaList[0].Language, 
                                                                      Interface_Field_3__c = kaList[0].PublishStatus, 
                                                                      Interface_Field_4__c = String.valueOf(kaList[0].VersionNumber));
        				}
                    }
                }
                
            }
        }catch(Exception e){
            System.debug('Failed - '+e);
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'BL Migration Failed', Error_Status__c = 'New', Error_Description__c = e.getMessage(), Internal_ID__c =kaList[0].Id , Interface_Field_1__c = kaList[0].ArticleNumber, Interface_Field_2__c = kaList[0].Language, Interface_Field_3__c = kaList[0].PublishStatus, Interface_Field_4__c = String.valueOf(kaList[0].VersionNumber));
        }
    }   
    
    //Finish method  
    global void finish(Database.BatchableContext BC) 
    {
    }
}