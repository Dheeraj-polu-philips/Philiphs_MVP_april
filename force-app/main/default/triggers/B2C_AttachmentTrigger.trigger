trigger B2C_AttachmentTrigger on Attachment (before insert, before update, After insert,After update)
{
    if(trigger.isInsert && trigger.isAfter)
    {
        B2C_OneContact_SendChatTranscriptService.getAttachmentList(trigger.new);
    }
    
    if((trigger.isInsert || trigger.isUpdate) && trigger.isBefore)
    {
        B2C_TriggerToStopMaliciousFilesService.stopMaliciousFileUpload(trigger.new);
    }
    
    if((trigger.isInsert || trigger.isUpdate) && trigger.isAfter)
    {
      
        B2C_PTP_TriggerToFetchAttacmentUrlID.FetchAttacmentUrlID(trigger.new);
        //added below to call helper class to prepopulate two custom field US306755 @Rahul SHarma
       B2C_PTP_TriggerToFetchAttacmentUrlID.FetchReviewAttacmentUrlID(trigger.new);
    }
}