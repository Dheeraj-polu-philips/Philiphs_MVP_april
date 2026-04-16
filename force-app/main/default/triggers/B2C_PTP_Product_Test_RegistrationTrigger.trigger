trigger B2C_PTP_Product_Test_RegistrationTrigger on Product_Test_Registration__c (before insert, before update, After update, After insert, Before Delete){
B2B2C_ByPassClass b= new B2B2C_ByPassClass();
   B2C_PTP_ByPassSetting__c bp=b.checkBypass();

    if(!bp.Trigger_Bypass__c){
    System.Debug('++++Inside Trigger Logic');
    if((Trigger.isBefore && Trigger.isUpdate) || (Trigger.isBefore && Trigger.isInsert)){
        B2C_PTP_Product_Test_Registration.updateEnlistmentQuestionAndAnswers(Trigger.new);
        
        B2C_PTP_Product_Test_Registration ptrReg=new B2C_PTP_Product_Test_Registration();
        ptrReg.checkRegistrationForPreviousTests(Trigger.new);
        B2C_PTP_Product_Test_Registration.updateVoucherStatustoClosed(Trigger.new);
    }

    if(Trigger.isBefore && Trigger.isInsert)
    {
      //Chiranjeeb Dhar 23.10.2018
      B2C_PTP_Product_Test_Registration.EnlistmentValidation(Trigger.new);
    }
    
    if((Trigger.isAfter && Trigger.isUpdate) || (Trigger.isAfter && Trigger.isInsert)){
        B2C_PTP_Product_Test_Registration.markPTRAccountBlacklisted(Trigger.new);
    }

    if(Trigger.isAfter && Trigger.isUpdate){
        B2C_PTP_PTR_StatusApproved.statusApproved(Trigger.new);
        B2C_PTP_Product_Test_Registration.CheckPersonAccountActive(Trigger.new);
        B2C_PTP_Product_Test_Registration.ParticipatedEarlier(Trigger.new);
        B2C_PTP_Product_Test_Registration.createAsset(Trigger.new);
        B2C_PTP_Product_Test_Registration.markBlacklistedPTRAsRejected(Trigger.new);
    }
    
    if((trigger.isDelete) && trigger.isBefore)
    {       
      Id profileId=userinfo.getProfileId();
       String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
       system.debug('ProfileName'+profileName);
     
        for(Product_Test_Registration__c ptr: Trigger.Old){
        if(profileName =='Customer Community Login Profile' || profileName =='Philips Product Tester Program Profile')
        ptr.addError('You are not allowed to delete.');
      }
    }
    
     //Added below code to get review platform names @Rahul Sharma, PTP
    
    if(Trigger.isAfter && Trigger.isUpdate && B2C_UtilityClass.ptrupdate != 1){
        B2C_UtilityClass.ptrupdate = 1;
        B2C_PTP_Product_Test_Registration.reviewsNotSubmitted(Trigger.new);
    }
    } 
    else{
    
    System.debug('+++Inside Bypass Logic');
    }
}