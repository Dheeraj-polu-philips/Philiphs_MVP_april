trigger B2C_PTP_Product_Test_Trigger on Product_Test__c (before insert, before update, After update, After insert, Before Delete) {
    B2B2C_ByPassClass b= new B2B2C_ByPassClass();
    B2C_PTP_ByPassSetting__c bp=b.checkBypass();
    
    if(!bp.Trigger_Bypass__c){
        System.Debug('++++Inside Trigger Logic');
        if((trigger.isUpdate) && trigger.isAfter)
        {       
            if(B2C_PTP_checkRecursiveExecution.isFirstExecution == true){
                B2C_PTP_Product_Test_TriggerHandler.DeleteImageAttachment(trigger.new);           
            }
        }
        
        if((trigger.isUpdate) && trigger.isBefore)
        {       
            B2C_PTP_Product_Test_TriggerHandler.updateBVPreviewLink(trigger.new); 
            //B2C_PTP_Product_Test_TriggerHandler.updateBVUserToken(trigger.new);
        }
        if((trigger.isInsert) && trigger.isBefore)
        {       
            B2C_PTP_Product_Test_TriggerHandler.removeBVPreviewLink(trigger.new); 
            //B2C_PTP_Product_Test_TriggerHandler.updateBVUserToken(trigger.new); 
        }
        
        if((trigger.isInsert) && trigger.isAfter)
        {       
           // B2C_PTP_Product_Test_TriggerHandler.shareProductTestwithGroup(trigger.new); 
        }
        
        if((trigger.isDelete) && trigger.isBefore)
        {       
            Id profileId=userinfo.getProfileId();
            String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
            system.debug('ProfileName'+profileName);
            
            for(Product_Test__c pt: Trigger.Old)
            {
                if(profileName =='Customer Community Login Profile' || profileName =='Philips Product Tester Program Profile')
                    pt.addError('You are not allowed to delete.');
            }
        }
    } 
    else{
        
        System.debug('+++Inside Bypass Logic');
    }
}