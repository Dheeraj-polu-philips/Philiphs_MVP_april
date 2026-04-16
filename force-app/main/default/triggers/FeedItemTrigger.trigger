trigger FeedItemTrigger on FeedItem (after insert) {
String s = 'Test';
System.debug('Test String ***' +s +'*** '+ trigger.new[0]);
    B2C_TriggerToStopMaliciousFilesService.stopMaliciousChatterFileUpload(trigger.new);
}