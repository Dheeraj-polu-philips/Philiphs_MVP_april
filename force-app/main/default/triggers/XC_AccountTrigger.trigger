trigger XC_AccountTrigger on Account (before insert,after insert,before update,after update) {
    if(!AccountTriggerHandler.IsTriggerBypass('XC_AccountTrigger')){
      new AccountTriggerHandler().run();    
    } 
}