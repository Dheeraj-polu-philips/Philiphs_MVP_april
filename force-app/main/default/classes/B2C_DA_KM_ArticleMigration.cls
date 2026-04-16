/*===================================================================================
* Class       :  B2C_DA_KM_ArticleMigration 
* Author       : Abhinaba Poddar
* Version       : 1.0
*Description      : US869859 - This class is written to update GrantGroup to 'Domestic Appliances' for existing articles having Business Group Code as 9042 or 9051.
* Created Date     : 08-October-2020
* Iteration :       1.0
* Date Modified             Modified By             Description of the update
14-Oct-2020             Abhinaba Poddar         Added logic to store errors in Error Log object as per US958852
30-Mar-2021             Sujit Nirkhe            Updated batch logic
28-Nov-2025            Mehaboob Arshiya     User Story 4067578: XCARE Simplification: [SonarQube] SonarQube fixes P1 Classes
12-Dec-2025            Shanvi Kayal         US4045092 :ATHR issues - Avoid using Soql / Sosl queries without filters and limits  
==================================================================================*/
global class B2C_DA_KM_ArticleMigration implements Database.Batchable<sObject>,Database.Stateful
{
    global List<KnowledgeArticle> listKM = new List<KnowledgeArticle>();
    global List<KnowledgeArticle> start(Database.BatchableContext BC) 
    {  
         listKM = [Select Id from KnowledgeArticle where MasterLanguage= :'en_US' ]; 
         System.debug('listKM in start '+listKM );
         return listKM;
    }  
     
    //Execute method 
    global void execute(Database.BatchableContext BC, List<KnowledgeArticle> scope) 
    {
        System.debug('In execute for '+scope);
        List<Knowledge_Article__kav> kaList = new List<Knowledge_Article__kav>();
        List<Id> kaIdsList = new List<Id>();
        for(KnowledgeArticle ka : scope){
            kaIdsList.add(ka.Id);
        }
        System.debug('kaIdsList ' +kaIdsList);
        try{
            kaList = [Select Id,isMasterLanguage,Language,Grant_Group__c,IsLatestVersion,KnowledgeArticleId,PublishStatus,VersionNumber,ArticleNumber,Business_Group_Code__c From Knowledge_Article__kav WHERE KnowledgeArticleId = :kaIdsList[0] AND IsLatestVersion= :True];
            //Set<B2C_DA_BusinessGroupCodes__mdt> set_DA_BGCodes = null; 
            //set_DA_BGCodes = B2C_DA_Utility.fetch_DA_BGCodes();
            //System.debug(set_DA_BGCodes );
			List<B2C_DA_BusinessGroupCodes__mdt> lst_DA_BGCodes = B2C_DA_BusinessGroupCodes__mdt.getAll().values();
			Set<B2C_DA_BusinessGroupCodes__mdt> set_DA_BGCodes = new Set<B2C_DA_BusinessGroupCodes__mdt>();
			set_DA_BGCodes.addAll(lst_DA_BGCodes);
            Set<String> set_DA_BGCodes_str = new Set<String>();
            for(B2C_DA_BusinessGroupCodes__mdt s:set_DA_BGCodes){
            set_DA_BGCodes_str.add(s.Business_Group_Code__c);
            }
            //System.debug(set_DA_BGCodes_str);
            Knowledge_Article__kav masKA;
            List<Knowledge_Article__kav> tranKA = new List<Knowledge_Article__kav>();
            B2C_KM_UpdateOwnerControllerBatch.kmc=true;  
            List<Error_Log__c> errorLogs = new List<Error_Log__c>();
            Boolean errorFlag = False;
            for(Knowledge_Article__kav ka : kaList){
                if(!set_DA_BGCodes_str.contains(ka.Business_Group_Code__c) && ka.isMasterLanguage==True ){
                    //Returning as we do not need to migrate non DA related articles
                    return;
                }
                System.debug('ka is :'+ka);
                if(ka.isMasterLanguage == True){
                    if(ka.PublishStatus == 'Online'){
                        if(masKA == null){
                            masKA = ka;
                        }
                    }
                    else{
                        Error_Log__c errLogRec = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'Draft Master', Error_Status__c = 'New', Error_Description__c = 'Draft Master', Internal_ID__c = ka.Id, Interface_Field_1__c = ka.ArticleNumber, Interface_Field_2__c = ka.Language, Interface_Field_3__c = ka.PublishStatus, Interface_Field_4__c = String.valueOf(ka.VersionNumber));
                        errorLogs.add(errLogRec);
                        errorFlag = true;
                        break;
                    }
                }
                else{
                    if(ka.PublishStatus == 'Online'){
                        tranKA.add(ka);
                    }
                    else{
                        Error_Log__c errLogRec = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'Draft Translation', Error_Status__c = 'New', Error_Description__c = 'Draft Translation', Internal_ID__c = ka.Id, Interface_Field_1__c = ka.ArticleNumber, Interface_Field_2__c = ka.Language, Interface_Field_3__c = ka.PublishStatus, Interface_Field_4__c = String.valueOf(ka.VersionNumber));
                        errorLogs.add(errLogRec);
                        errorFlag = true;
                        break;
                    }
                }
            }
            if(!errorLogs.isEmpty()){
                insert errorLogs;
            }
            if(errorFlag == true){
                return;
            }
            if(masKA != NULL){
                String articleId = masKA.KnowledgeArticleId;
                String id = KbManagement.PublishingService.editOnlineArticle (articleId, false);
                List<Knowledge_Article__DataCategorySelection> dcListDelete = new List<Knowledge_Article__DataCategorySelection>();
                Knowledge_Article__kav newMasKA = [Select Id From Knowledge_Article__kav Where Id=:id];
                newMasKA.Grant_Group__c = 'Domestic Appliances';
                update newMasKA;
                KbManagement.PublishingService.publishArticle(articleId, true);
                for(Knowledge_Article__DataCategorySelection dks: [SELECT id,DataCategoryGroupName,DataCategoryName  FROM Knowledge_Article__DataCategorySelection 
                WHERE ParentId =: newMasKA.Id]){
                        //System.debug('Data Category : ' +dks );
                    if(dks.DataCategoryGroupName=='Grant_Group'){
                        dcListDelete.add(dks);
                    }
                }
                if(dcListDelete!=null && dcListDelete.size()>0){
                    delete dcListDelete;
                }
                Knowledge_Article__DataCategorySelection newDC = new Knowledge_Article__DataCategorySelection();
                newDC.DataCategoryGroupName = 'Grant_Group';
                newDC.DataCategoryName = 'Domestic_Appliances';
                newDC.ParentId = newMasKA.Id;
                insert newDC;
            }
            if(tranKA.size()>0){
                List<Knowledge_Article__kav> updatelist = new List<Knowledge_Article__kav>();
                for(Knowledge_Article__kav ka : tranKA){
                    String id = KbManagement.PublishingService.editPublishedTranslation(ka.KnowledgeArticleId, ka.Language, false);
                    Knowledge_Article__kav newTran = new Knowledge_Article__kav();
                    newTran.Id = Id;
                    newTran.Grant_Group__c = 'Domestic Appliances';
                    updatelist.add(newTran);
                }
                if(!updatelist.isEmpty()){
                    List<Database.SaveResult> result = database.update(updatelist, false);
                    for(Database.SaveResult res: result){
                        if(res.isSuccess()){
                            KbManagement.PublishingService.completeTranslation(res.getId());
                        }
                        else{
                                Error_Log__c errLogRecs = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'DA Migration ', Error_Status__c = 'New',Error_Description__c = 'Failed to update Knowledge_Article__kav record for ' + res.getId(), Internal_ID__c = kaList[0].Id, Interface_Field_1__c = kaList[0].ArticleNumber, Interface_Field_2__c = kaList[0].Language,Interface_Field_3__c = kaList[0].PublishStatus,Interface_Field_4__c = String.valueOf(kaList[0].VersionNumber));
            			}
                    }
                }
            }
            }catch(Exception e){
                System.debug('Failed - '+e);
                Error_Log__c errLogRec = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'DA Migration ', Error_Status__c = 'New', Error_Description__c = e.getMessage(), Internal_ID__c =kaList[0].Id , Interface_Field_1__c = kaList[0].ArticleNumber, Interface_Field_2__c = kaList[0].Language, Interface_Field_3__c = kaList[0].PublishStatus, Interface_Field_4__c = String.valueOf(kaList[0].VersionNumber));
            }
    }   
    
    //Finish method  
    global void finish(Database.BatchableContext BC) 
    {
    }
}