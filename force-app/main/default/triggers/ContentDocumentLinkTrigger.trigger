trigger ContentDocumentLinkTrigger on ContentDocumentLink (before insert,before Update,after insert) {
    //This trigger will share all Chatter files with Community Users
     for(ContentDocumentLink l:Trigger.new) {
     //    l.Visibility='AllUsers';
     }
     Set<id> docid = new Set<Id>();
     Set<Id> linkedId = new Set<Id>();
     Set<Id> linkedId1 = new Set<Id>(); 
     Set<id> docid1 = new Set<Id>();
     List<ContentDocumentLink> docLink = new List<ContentDocumentLink>();
     String casId;
     String ptId;
     List<Case> casLst = new List<Case>();
     list<ContentDocument> contDocumentList2 = new list<ContentDocument>(); 
     if(trigger.isAfter && trigger.isInsert){
         linkFilesToCase();
         for(ContentDocumentLink cLink: trigger.new){
             
             docid.add(cLink.ContentDocumentId);
             casId = cLink.LinkedEntityId;
             if(casId.substring(0,3) == '500')
             linkedId.add(cLink.LinkedEntityId);
             System.debug('***'+cLink);
 
             linkedId1.add(cLink.LinkedEntityId);
 
             String sObjName = cLink.LinkedEntityId.getSObjectType().getDescribe().getName();
             system.debug('Object Name is ' + sObjName);
             if (sObjname=='Case_Escalation__c')
             {
                 docLink.add(cLink);
             }
         }
        
         System.debug('**DocId**'+docid);
         System.debug('**linkedId**'+linkedId);
         //US-3035800:Abhinaba Poddar:Added below Code:START
         if(linkedId.size()>0){
             for(Case c:[Select Id,Attachment_available_in_source_system__c From Case
                         Where Id in :linkedId AND Attachment_available_in_source_system__c=false AND CreatedDate > 2020-01-01T00:00:00.000+00:00]){
                 Case contentDocCase = new Case();
                 contentDocCase.Id = c.Id;
                 contentDocCase.Attachment_available_in_source_system__c = true;
                 casLst.add(contentDocCase);
             }
         }
         //US-3035800:Abhinaba Poddar:Added below Code:END
 
         //PTP @ Rahul Sharma
         List<Product_Test__c> ptLst = [Select Id,Admin_use_product_ctn__c From Product_Test__c where id in: linkedId1];
         if(ptLst.size() > 0){
             for(Product_Test__c pt : ptLst){
                 for(ContentDocumentLink cdl: trigger.new){
                     if(cdl.LinkedEntityId == pt.Id){
                         ContentDocument cd = new ContentDocument(id = cdl.ContentDocumentId);
                         cd.Description = pt.Admin_use_product_ctn__c;
                         contDocumentList2.add(cd);
                     }
                 }
             }
         }
         if(contDocumentList2.size() > 0)
             update contDocumentList2;
 
         //Added for Case Escaltion Notes and Attachments---@anustup
         if(!docLink.isEmpty() && docLink != null) {
             B2C_ContentDocumentLinkHandler.sendCaseEscFiles(docLink);
         }
     }
         //US-3035800:Abhinaba Poddar:Added below Code:START
         /*List<Case> casLst = new List<Case>();
         String idcase;
         for(Id ids:linkedId){
             idcase = ids;
             if(idcase.substring(0,3) == '500'){
                 Case cas = new Case();
                 cas.id = ids;
                 cas.Attachment_available_in_source_system__c = True;
                 casLst.add(cas);
             }
         }*/
         //US-3035800:Abhinaba Poddar:Added below Code:END
     try{
         if(casLst.size()>0)
             database.update(casLst);
     }catch(exception e){
         system.debug('Issue'+e);
     }
     
     /*
     *Code wrtiter : Leena Naphade
     *US: 647756 Part II - Create View to track notes on lead
     *Date : 4/3/2020
     *Purpose: This code will stamp the latest note date on lead as created date of note.(System.now())
     */
     //if(Trigger.isInsert && Trigger.isAfter)
     //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
     /*if(Trigger.isBefore &&  Trigger.isUpdate)
     {
         Set<Id> SetLeadlinkedId = new Set<Id>();
         String LeadId;
         for(ContentDocumentLink cdLink:Trigger.new) {
             LeadId=cdLink.LinkedEntityId;
             system.debug('LeadId====>'+LeadId);
             if(LeadId!=null && LeadId.substring(0,3) == '00Q')
             SetLeadlinkedId.add(LeadId);
         }
         if(!SetLeadlinkedId.isEmpty())
         {
             B2C_SRC_NoteHandler.updateLatestNoteDateOnLead(SetLeadlinkedId);
         }
         
     }*/
    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
    // Logic to link files with case when user/agent tag file to messaging session - US3530512 by Mehaboob Arshiya
    private static void linkFilesToCase(){
        map<Id, Id> mapLinkedIds = new map<Id,Id>();
        for(ContentDocumentLink cdLink:Trigger.new){
            if(cdLink.LinkedEntityId != null && string.valueOf(cdLink.LinkedEntityId).startsWith('0Mw')){
                mapLinkedIds.put(cdLink.LinkedEntityId, cdLink.ContentDocumentId);
            }
        }
        if(!mapLinkedIds.isEmpty()){
            List<MessagingSession> msgRecs = [SELECT Id, CaseId FROM MessagingSession WHERE Id IN: mapLinkedIds.keyset() and CaseId != null];
            if(!msgRecs.isEmpty()){
                map<Id, Id> mapContDocIdCaseId = new map<Id, Id>();
                for(MessagingSession ms: msgRecs){
                    mapContDocIdCaseId.put(mapLinkedIds.get(ms.Id), ms.CaseId);                    
                }                
                List<ContentDocumentLink> cdlrecs = new List<ContentDocumentLink>();
                for(Id contDocId : mapContDocIdCaseId.keyset()){
                    ContentDocumentLink cDL = new ContentDocumentLink();
                    cDL.LinkedEntityId = mapContDocIdCaseId.get(contDocId);
                    cDL.ContentDocumentId = contDocId;
                    cdlrecs.add(cDL);
                }
                if(!cdlrecs.isEmpty()){
                    database.Insert(cdlrecs, false);
                }
                
            }
        }
    }
        
 }