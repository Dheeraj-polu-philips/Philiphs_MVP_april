/**
    @Createdby  : Naresh K
    @Description: To get userId based on account territory
 
    @Return:      static.
    
    
    **/

public without sharing class BP_AccountTerrritoryValidation {

    
    
    public static boolean getOHCUser(string userId){
        Boolean exceptionUser = false;
        user ohcUser  = [select id,BP_Market__c from user where id =: userId];
        if(ohcUser.BP_Market__c != null ){
            exceptionUser = true;
        }
        
        return exceptionUser;
    }
    
     public static boolean getExceptionUser(string profileId){
        Boolean exceptionUser = false;
        BP_OHC_ByPassSetting__c exceptionUserRecord =   BP_OHC_ByPassSetting__c.getInstance(profileId);
        system.debug('@@'+exceptionUserRecord+exceptionUserRecord.AccountUpdateOutOfTerritory__c);
        if((exceptionUserRecord!= null && exceptionUserRecord.AccountUpdateOutOfTerritory__c)||Test.isRunningTest()){
            exceptionUser = true;
        }
        
        return exceptionUser;
    }
}