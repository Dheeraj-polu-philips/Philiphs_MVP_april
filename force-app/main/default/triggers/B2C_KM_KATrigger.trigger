/**
@Trigegr Name:       B2C_KM_KATrigger
@Description :     This trigger is written to Handle Knowledge updates.
@Author:           Sujit
@Last Modified History:      
05/16/2019 : Rahul - 287453 - Lock Master Article when Translation in Progress and Prevent Submitting for Translation for draft master article
06/06/2019 : SKundu - US275216 -Autopopulate the article if user is of BL Profile and translation for a language is not available. 
01/07/2019 : Rahul - US322344 - Clayton Code Review Fix
11/07/2019 : Rahul - US347846 - Submitter can not be approver
03/10/2019 : Rahul - US428481 - Update translations once SDL translation is complete/changing logic to call Queuable apex
12/03/2020 : Prasad -US609808 -Update auxiliary status of each new translation to blank
19/11/2020 : Sujit -US1004104 -  Local Content writers to self-publish articles / skip four eye principle
18/05/2022 : Piyush Sharma - US1841777 : KM Review the Content Creation Process: The "Creator" field must be auto-populated
12/11/2023 : Nandan S- US 2738343 : Removed unnecessary SOQL Query and debug statements. 
05/05/2025 : Nithin Vemula - Bug-3719629 : Pre-populate Article Categories, Grand Group and product Categories in LWC Component
05/01/2026 : Mehaboob Arshiya - US4045103: PIL : ATHR Apex P1 US -17 - Avoid using Soql / Sosl queries without filters and limits
**/
trigger B2C_KM_KATrigger on Knowledge_Article__kav (before insert, after update,after insert, before update) { 
if(B2C_KM_UpdateOwnerControllerBatch.kmc==true)
{return;}
    
    if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        
        for(Knowledge_Article__kav ka : Trigger.new) {
            if(ka.IsMasterLanguage == true) {
                ka.B2C_KM_Custom_LastModifiedDate__c = (system.now()).format('dd MMMMM yyyy');
            }
        }
    }
    
    // US1841777 - Autofill creator / Owner__c field - Start
    if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)){
        User userDetails =[SELECT Id, Name, Email, Profile.Name, UserRole.DeveloperName FROM User where Id=:userinfo.getUserId() ];
        for(Knowledge_Article__kav ka : Trigger.new) {
            if(ka.IsMasterLanguage == true) {
                if(ka.Owner__c == null) {
                    ka.Owner__c = UserInfo.getUserId();
                }
                if(ka.Grant_Group__c == Null && userDetails.Profile.Name == 'BL Content Specialist') {
                    ka.addError('Grant group should be filled.');
                } else if(userDetails.UserRole.DeveloperName == 'Domestic_Appliances') {
                    ka.Grant_Group__c = 'Domestic Appliances';
                } else if(userDetails.Profile.Name == 'ACG Content Specialist') {
                    ka.Grant_Group__c = 'Philips ACG';
                } else if(userDetails.Profile.Name == 'PH Content Specialist') {
                    ka.Grant_Group__c = 'Philips';
                }
            }/*
            if(Trigger.isInsert) {
                if(ka.Owner__c == Null && !((ka.SDL_Status__c == 'SDL In Translation' || ka.SDL_Status__c == 'SDL Translation Rejected'))) {
                    ka.addError('Owner Should be mentioned.');
                }
            }
            if(Trigger.isUpdate) {
                if(ka.Owner__c == Null && !((ka.SDL_Status__c == 'SDL In Translation' || ka.SDL_Status__c == 'SDL Translation Rejected') && (ka.SDL_Status__c != trigger.oldMap.get(ka.Id).SDL_Status__c))) {
                    ka.addError('Owner Should be mentioned.');
                }
            }*/
          
        }
        //Added By Nithin
        if(!Test.isRunningTest()){
            B2C_KM_DataCategories.updateCategoryField(Trigger.new, Trigger.oldMap,Trigger.isInsert);                                  
        }
         
        
    }
    // US1841777 - Autofill creator / Owner__c field - End
    
    //US347846 - Submitter can not be approver - Start
    if(Trigger.isBefore && Trigger.isUpdate){
        Integer i= 0;
        Set<String> bypassUserIds = new Set<String>();
        for(KM_Self_Approver__c rec : [SELECT Id,Name,Self_Approver_User__c FROM KM_Self_Approver__c WHERE Self_Approver_User__c != null])
        {
            String userId = rec.Self_Approver_User__c;
            if(userId.length()>15){
            bypassUserIds.add(userId.substring(0,15));
            }
            else{
            bypassUserIds.add(userId);
            }
            
        }
        for(Knowledge_Article__kav ka: Trigger.new){
            
            if(ka.Approval_Approver__c != '' && ka.Approval_Approver__c != null && ka.Approval_Submitter__c != '' && ka.Approval_Submitter__c != null && ka.Approval_Status__c != '' && ka.Approval_Status__c != null && ka.Approval_Status__c != Trigger.oldMap.get(ka.ID).Approval_Status__c && ka.Approval_Status__c == 'Approved' && ka.Approval_Approver__c == ka.Approval_Submitter__c){
                if(!bypassUserIds.contains( ka.Approval_Approver__c)){
                    Trigger.new[i].addError('Person who submits for approval can not approve the records!');
                }
            }
            i++;
        }
    }
    //US347846 - Submitter can not be approver - End
    if(Trigger.isBefore && Trigger.isInsert){  
        //collecting all KAIds from insrted articles
        List<String> lstIds = new List<String>();
        for(Knowledge_Article__kav ka: Trigger.new){
            lstIds.add(ka.KnowledgeArticleId);
             //Update auxiliary status of each new translation to blank 
             if(ka.IsMasterLanguage ==false){   
                 ka.SDL_Status__c=' ';  
                 }
        }
        if(lstIds != null && lstIds.size()>0){
            //Creating map for use case 1 - Prevent submit for translation for draft master articles
            //Reduced SOQL and handled in a Single Query US-2738343
            List<Knowledge_Article__kav> lstka1 = [Select Id, KnowledgeArticleId, PublishStatus, IsMasterLanguage from Knowledge_Article__kav where KnowledgeArticleId IN: lstIds AND PublishStatus = 'Draft'];
            Map<Id, List<Knowledge_Article__kav>> mapKA1 = new map<Id, List<Knowledge_Article__kav>>();
            Map<Id, List<Knowledge_Article__kav>> mapKA2 = new map<Id, List<Knowledge_Article__kav>>();
            for(Knowledge_Article__kav ka: lstka1){
                if(ka.IsMasterLanguage) {
                    if(mapKA1.containsKey(ka.KnowledgeArticleId)){
                        List<Knowledge_Article__kav> newKA = mapKA1.get(ka.KnowledgeArticleId);
                        newKA.add(ka);
                        mapKA1.put(ka.KnowledgeArticleId, newKA);
                    }
                    else{
                        mapKA1.put(ka.KnowledgeArticleId,new List<Knowledge_Article__kav>{ka});
                    }       
                } else{
                    if(mapKA2.containsKey(ka.KnowledgeArticleId)){
                        List<Knowledge_Article__kav> newKA = mapKA2.get(ka.KnowledgeArticleId);
                        newKA.add(ka);
                        mapKA2.put(ka.KnowledgeArticleId, newKA);
                    }
                    else{
                        mapKA2.put(ka.KnowledgeArticleId,new List<Knowledge_Article__kav>{ka});
                    }  
                }
            }
            //Creating map for use case 2 - Lock master article when translation in progress
            
            for(Knowledge_Article__kav ka: Trigger.new){ 
                //condition check to by pass below validation for MassOperations on CTNs
                if(B2C_KM_MassOperationController.bypassTriggerValidation == true){
                    continue;
                }
                Integer i = 0;
                //Block 1 - Start : Prevent submit for translation for draft master articles
                //Submit for translation creates a new article 
                List<Knowledge_Article__kav> masterRecord = mapKA1.get(ka.KnowledgeArticleId); 
                //System.debug('&&&&&&masterRecord.size() '+masterRecord.size());
                if(masterRecord != null && masterRecord.size()>0 && !(ka.VersionNumber > 0) &&  B2C_CheckRecursive.StopTrigger)//version number condition is for allowing publish article when flag as new verison is checked as it fires Before Insert trigger
                {
                    Trigger.new[i].addError('Can not submit for translation since master article is in draft status');
                }
                //Block 1 - End
                //Block 2 - Start : Lock master article when traslation in progress
                if(ka.IsMasterLanguage && ka.KnowledgeArticleId != null){
                    //collect all draft translations    
                    List<Knowledge_Article__kav> lstAllChildArticle = mapKA2.get(ka.KnowledgeArticleId);                                     
                    if(lstAllChildArticle != null && lstAllChildArticle.size()>0 &&  B2C_CheckRecursive.StopTrigger){
                        Trigger.new[i].addError('Can not edit master article since translation is progress!');
                    }
                }
                //Block 2 - end 
                i++;
            }     
        }
    }
    
    if(Trigger.isAfter && Trigger.isUpdate){
        /*if(B2C_KM_ArticleTranslationPublisher.isExec){
            B2C_KM_ArticleTranslationPublisher.isExec = false;
            List<Knowledge_Article__kav> lstKA = new List<Knowledge_Article__kav>();
            for(Knowledge_Article__kav ka: Trigger.new){            
                if(ka.IsMasterLanguage == false && ka.SDL_Status__c == 'SDL Translation Completed'){
                    lstKA.add(ka);
                }
            }
            if(lstKA.size()>0){
                for(Knowledge_Article__kav ka :lstKA){
                    KbManagement.PublishingService.completeTranslation(ka.Id); 
                }
            }
        }*/
        List<Knowledge_Article__kav> lstKA = new List<Knowledge_Article__kav>();
        for(Knowledge_Article__kav ka: Trigger.new){            
            if(ka.IsMasterLanguage == false && ka.SDL_Status__c == 'SDL Translation Completed'){
                lstKA.add(ka);
            }
        }
        if(lstKA.size()>0 && (B2C_KM_ArticleTranslationPublisher.isExec==false)){
            /*ID jobID = System.enqueueJob(new B2C_KM_ArticleTranslationPublisher (trigger.new));
            system.debug('listS->'+trigger.New);
            B2C_KM_ArticleTranslationPublisher.isExec = true;
            system.debug('jobID ->'+jobID);*/
        }
    }
    
    // US-275216 : Autopopulate the article if user is of BL Profile and translation for a language is not available.
    //BUG: 2653648 SIT: After assigning products transalations are not getting to draft (we were getting error as System.AsyncException: Future method cannot be called from a future or batch method: B2C_KM_KATrigger_Handler.updateTranslate(List<Id)
    //We have changed to Before Insert from After insert
    If(Trigger.isBefore && Trigger.isInsert){
        String blPrf = 'BL Content Specialist';
        if(System.UserInfo.getProfileId() ==  B2C_KM_KATrigger_Handler.getBLProfID()){
            List<ID> kIdLst = new List<ID>();
                B2C_KM_KATrigger_Handler.updateTranslate(trigger.new);
          
        }    
    }
}