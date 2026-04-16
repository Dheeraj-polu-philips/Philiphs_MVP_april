/**
@Classname      :   B2C_KM_SyncMAGCode
@Description    :   This class is written to update MAG Code on Master and It's translations.
@Author         :   Piyush Sharma - August 23, 2021.
@Note		  	:   This code is to fix some wrong values. (One time to be done manually.)
**/
public class B2C_KM_SyncMAGCode {
    @AuraEnabled
    public static void UpdateMAGCode(String strArticleNumbers, String newMAGCode) {
        List<String> artNumbers = new List<String>();
        if(strArticleNumbers != '') {
            artNumbers = strArticleNumbers.split(',');
        } else {
            return;
        }
        
        Set<String> articleNumbers = new Set<String>();
        for(String an : artNumbers) {
            String str =  an.trim();
            if(str.Length() == 9 && str.isNumeric()) {
                articleNumbers.add(str);
            } 
        }
        
        System.debug(articleNumbers);
        
        List<Knowledge_Article__kav> kavArticles = [SELECT Id, KnowledgeArticleId FROM Knowledge_Article__kav
                                                    WHERE ArticleNumber IN :articleNumbers AND IsMasterLanguage = True
                                                    AND IsLatestVersion = True AND PublishStatus = 'Online' LIMIT 1000];
        if(kavArticles != null && kavArticles.Size() > 0) {
            Set<Id> knIds = new Set<Id>();
            for(Knowledge_Article__kav kav : kavArticles) {
                knIds.add(kav.KnowledgeArticleId);
            }
            
            if(knIds != null && knIds.Size() > 0) {
                System.debug('>>> knIds.Size() >> ' + knIds.Size());
                System.debug('>>> knIds >> ' + knIds);
                List<Knowledge_Article__kav> kavArticls = [SELECT KnowledgeArticleId FROM Knowledge_Article__kav WHERE KnowledgeArticleId IN :knIds LIMIT 10000]; 
                UpdateMAGCodeByKnID(kavArticls, newMAGCode);
                // Execute batch with size 1
            }
        }
    }
    
    @AuraEnabled
    public static void UpdateMAGCodeByKnID(List<Knowledge_Article__kav> kavArticls, String newMAGCode) {
        List<String> articleNumbers = new List<String>();
        
        // Created List to Fix SONAR issues 3490958-Anshuman
        List<Knowledge_Article__kav> kalistTran = new List<Knowledge_Article__kav>();
        List<Knowledge_Article__kav> kalisttranMaster = new List<Knowledge_Article__kav>();
        List<Id> kaList = new List<ID>();
        
        if(kavArticls != null && kavArticls.Size() > 0) {
            for(Knowledge_Article__kav kav : kavArticls) {
                kaList.add(kav.KnowledgeArticleId);
            }
        }
        Knowledge_Article__kav masKA;
        List<Knowledge_Article__kav> tranKA = new List<Knowledge_Article__kav>();
        try{
            List<Knowledge_Article__kav> kavArticlsWithTranslations = [SELECT Id, isMasterLanguage, Language,
                                                                       KnowledgeArticleId, PublishStatus, VersionNumber,
                                                                       ArticleNumber, Main_Article_Group_Code__c
                                                                       FROM Knowledge_Article__kav
                                                                       WHERE KnowledgeArticleId = :kaList[0]
                                                                       AND IsLatestVersion= :True
                                                                       LIMIT 1000];
            System.debug('@@@kavArticlsWithTranslations'+kavArticlsWithTranslations);
            //Below variable will bypass trigger
            B2C_KM_UpdateOwnerControllerBatch.kmc = True; 
            
            for(Knowledge_Article__kav ka : kavArticlsWithTranslations) {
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
            
            Boolean isMasterUpdation = true;
            Set<String> idList; //added for ATHR report
            for(Knowledge_Article__kav ka : tranKA) {
                if(masKA.Main_Article_Group_Code__c != newMAGCode){
                    if(isMasterUpdation) {
                        String masterNewId = KbManagement.PublishingService.editOnlineArticle(masKA.KnowledgeArticleId, false);
                        Knowledge_Article__kav newTranMaster = [Select Id,KnowledgeArticleId,Main_Article_Group_Code__c From Knowledge_Article__kav WHERE Id =: masterNewId];
                        newTranMaster.Main_Article_Group_Code__c = newMAGCode;
                        kalisttranMaster.add(newTranMaster);
                        System.debug('@@@@kalisttranMaster'+kalisttranMaster);
                        KbManagement.PublishingService.publishArticle(newTranMaster.KnowledgeArticleId, true);
                        isMasterUpdation = false;
                    }
                    String id = KbManagement.PublishingService.editPublishedTranslation(ka.KnowledgeArticleId, ka.Language, false);
                    idList.add(id); 
                }
            }
            // added for ATHR report
            if(idList!=null){
                List<Knowledge_Article__kav> newTran = [Select Id,Main_Article_Group_Code__c From Knowledge_Article__kav WHERE Id IN: idList];
                if(!newTran.isEmpty()){
                    for(Knowledge_Article__kav newTranKa : newTran){
                        newTranKa.Main_Article_Group_Code__c = newMAGCode;
                        kalistTran.add(newTranKa);
                        System.debug('@@@@kalistTran'+kalistTran);
                        KbManagement.PublishingService.completeTranslation(newTranKa.Id);
                    }
                }
            }
            //added to fix SONAR Qube issues
            if(!kalisttranMaster.isEmpty()){
                update kalisttranMaster;
            }
            if(!kalistTran.isEmpty()){
                update kalistTran;
                
            }
            
        } catch(Exception e) {
            System.debug('Failed - ' + e);
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'MAG Code Change Failed', Error_Status__c = 'New', 
                                                      Error_Description__c = e.getMessage(), Internal_ID__c =masKA.Id , Interface_Field_1__c = masKA.ArticleNumber, 
                                                      Interface_Field_2__c = masKA.Language, Interface_Field_3__c = masKA.PublishStatus, Interface_Field_4__c = String.valueOf(masKA.VersionNumber));
            insert errLogRec;
        }
        
    }    
}