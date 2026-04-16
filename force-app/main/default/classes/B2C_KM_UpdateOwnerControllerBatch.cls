/****************************************************************************************
* Create By     :   PIL Sustain KM Team
* Create Date   :   30-06-2020 
* Description   :  US773412 batch class for updating draft & published articles with new creator 
* Modification Log:
*    
*   Developer           Date          Description
*    
*  Sujit N/Prasad S    30-06-2020       Created  
Nithin Vemula      02-11-2024       Moved DML out side the for loop to fix SonarQube issues (US-3432439)
*****************************************************************************************/
global class B2C_KM_UpdateOwnerControllerBatch implements 
Database.Batchable<sObject>, Database.Stateful{
    private Id oldUsr;
    private Id newUsr;
    public static boolean kmc;
    List <ChangeOwnerErrorLog> lstErrors = new List<ChangeOwnerErrorLog>();
    public B2C_KM_UpdateOwnerControllerBatch(ID OwnerId, Id OldOwnerId) {
        oldUsr = OldOwnerId;
        newUsr = OwnerId;
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query;
        try{
            query = 'SELECT ID,Title,KnowledgeArticleId,ArticleNumber,isMasterLanguage,Language,publishstatus,Grant_Group__c, Owner__r.Name  FROM Knowledge_Article__kav WHERE Owner__c=:oldUsr';   
            system.debug('Query::'+query);
            system.debug('Old user::'+oldUsr);
            system.debug('new user::'+newUsr);
            
        }catch(Exception e){
            lstErrors.add(new ChangeOwnerErrorLog('Start Method',e.getMessage(),e.getStackTraceString()));
        }
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<Knowledge_Article__kav> scope) { 
        Knowledge_Article__kav newVers;
        List<Knowledge_Article__kav> publishedList = new List<Knowledge_Article__kav>();
        try{
            System.debug('Scope::'+Scope);
            system.debug('Inside executed method');
            B2C_KM_UpdateOwnerControllerBatch.kmc=true;
            String stat = 'Draft';
            String StatO ='Online';
            List<String> arKIDLst = new List<String>();
            List<Knowledge_Article__kav> updateOwner = new List<Knowledge_Article__kav>();
            Boolean isPublished; 
            String newMasterId; //added for ATHR
            String newTransId; //added for ATHR
            For(Knowledge_Article__kav kRec : scope){
                //Added by Nithin Vemula
                Knowledge_Article__kav knowledgeArtRec = new Knowledge_Article__kav();
                
                if(kRec.publishstatus==stat){
                    isPublished = FALSE;
                    system.debug('new user2::'+newUsr);
                    knowledgeArtRec.id = kRec.id;
                    knowledgeArtRec.Owner__C = newUsr;
                    system.debug('changed user::'+kRec.Owner__C);
                    updateOwner.add(knowledgeArtRec); //(US-3432439)
                }
                
                else if(kRec.publishstatus==StatO)
                {
                    isPublished = TRUE;
                    String recId = kRec.KnowledgeArticleId;
                    
                    if(kRec.isMasterLanguage == TRUE){
                        String articleId = kRec.KnowledgeArticleId;
                        newMasterId = KbManagement.PublishingService.editOnlineArticle (articleId,true);
                        
                    }
                    else{
                        String articleId = kRec.KnowledgeArticleId;
                        String language = kRec.Language;
                        newTransId = KbManagement.PublishingService.editPublishedTranslation(articleId, language, true);
                        
                    }
                    
                }  
                
                
            }
            //added for ATHR report
            if(newMasterId!=null){
                Knowledge_Article__kav newMaster = [SELECT ID,Title,KnowledgeArticleId,ArticleNumber,isMasterLanguage,Language,publishstatus,Grant_Group__c, Owner__c From Knowledge_Article__kav Where Id = :newMasterId];
                newMaster.Owner__c = newUsr;
                updateOwner.add(newMaster);
                publishedList.add(newMaster);
                newVers = newMaster;
            }
            //added for ATHR report
          else  if(newTransId!=null){
                Knowledge_Article__kav newTrans = [SELECT ID,Title,KnowledgeArticleId,ArticleNumber,isMasterLanguage,Language,publishstatus,Grant_Group__c, Owner__c From Knowledge_Article__kav Where Id = :newTransId];
                newTrans.Owner__c = newUsr;
                updateOwner.add(newTrans);
                publishedList.add(newTrans);
                newVers = newTrans;
            }
            
            //added by Nithin Vemula to fix sonarQube issues (US-3432439)
            if(!updateOwner.isEmpty()){
                UPDATE updateOwner;
                if(!publishedList.isEmpty()){
                    for(Knowledge_Article__kav pbList : publishedList){
                        if(pbList.IsMasterLanguage == TRUE){
                            String id = pbList.KnowledgeArticleId;
                            KbManagement.PublishingService.publishArticle(id, false);
                        }
                        else if(pbList.IsMasterLanguage == FALSE){
                            KbManagement.PublishingService.completeTranslation(pbList.id);
                            String ids = pbList.KnowledgeArticleId;
                            KbManagement.PublishingService.publishArticle(ids, false);
                        }
                    }
                }
            }
            
        }catch(Exception e)
        {
            if(newVers == null){
                lstErrors.add(new ChangeOwnerErrorLog(scope[0].Id + ' - '+scope[0].ArticleNumber+' - ',e.getMessage(),e.getStackTraceString()));
            }else{
                lstErrors.add(new ChangeOwnerErrorLog(newVers.Id + ' - '+newVers.ArticleNumber+' - ',e.getMessage(),e.getStackTraceString()));
            }
        }
        //count= count + newMaster.size() + newTrans.size();
    }
    global void finish(Database.BatchableContext BC) {
        System.debug('lstErrors size ' + lstErrors.size());
        System.debug('Error : '+lstErrors);
        if(lstErrors.size() > 0){
            String errorJSON = JSON.serialize(lstErrors);
            System.debug('errorJSON - '+errorJSON);
            Document d = new Document(); 
            d.Name = 'Change Creator '+ oldUsr+ ' To '+newUsr;
            d.Body = Blob.valueOf(errorJSON);
            d.ContentType = 'text/plain';
            d.Type = 'txt';
            List<Folder> fList = [SELECT DeveloperName,Id,Name FROM Folder WHERE Name = 'Change Creator Logs' Limit 1];
            d.FolderId = fList[0].Id;
            insert d;
            
            system.debug('Inside finish');
            AsyncApexJob a = [Select Id, Status,ExtendedStatus,NumberOfErrors,     JobItemsProcessed,
                              TotalJobItems, CreatedBy.Email
                              from AsyncApexJob where Id =:BC.getJobId()];
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {a.CreatedBy.Email};
                mail.setToAddresses(toAddresses);
            mail.setEntityAttachments(new ID[]{d.id});
            mail.setSubject('Change Creator Batch Result ' + a.Status);
            mail.setPlainTextBody('Dear colleague,'+'\n'+'\n'+'Your request for changing the knowledge article creator is completed with some exceptions.'+'\n'+'Please find attached the log file with the knowledge articles that failed to have their creator updated.'+'\n'+'In case that further assistance is needed please create an incident via :'+'\n'+'https://philips.service-now.com/itportal.'+'\n'+'\n'+'Regards,'+'\n'+'Salesforce Knowledge Management Team');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });  
        }  
        else{
            system.debug('Inside finish');
            AsyncApexJob a = [Select Id, Status,ExtendedStatus,NumberOfErrors,     JobItemsProcessed,
                              TotalJobItems, CreatedBy.Email
                              from AsyncApexJob where Id =:BC.getJobId()];
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {a.CreatedBy.Email};
                mail.setToAddresses(toAddresses);
            mail.setSubject('Change Creator Batch Result ' + a.Status);
            mail.setPlainTextBody('Dear colleague,'+'\n'+'\n'+'Your request for changing the knowledge article creator is completed successfully.'+'.'+'\n'+'\n'+'Regards,'+'\n'+'Salesforce Knowledge Management Team');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });  
        }     
    }    
}