trigger B2C_ContentVersionTrigger on ContentVersion (after insert) {
	//US-3064121:19-March-2024:Abhinaba Poddar:Added if-check    
    if(System.Label.SkipMaliciousFileCheck=='false'){
        B2C_TriggerToStopMaliciousFilesService.stopMaliciousContentVersionUpload(trigger.new);
    }
}