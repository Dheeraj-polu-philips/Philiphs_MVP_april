/*
* Description   -  Test Class for WC_Claim_ReviewScreen_Test    Date
* ---------------------------------------------------------------------------
* @author           Sanjay Jangid				              21-02-2025
* @version          1.0						
* @Created By       Sanjay Jangid
* Modified By       Sanjay Jangid				              21-02-2025
* ---------------------------------------------------------------------------
* 
*/

public without sharing class WC_Claim_ReviewScreen {
    
    @AuraEnabled(cacheable=true)
    public static List<WC_Claim__c> getToBeRevieiwedClaims(){
        List<WC_Claim__c> resultList = new List<WC_Claim__c>();
        List<String> countryLst = new List<String>();
        User reviewerInfo = [SELECT Id,AccountId,ContactId,Account.WC_Claimer_Category__c,Account.WC_Vendor_SAP_Id__c,
        Account.WC_SAP_Identification__c FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        //getting Reviewer Info from table
        WC_Claim_Review_Setting__c reviewSetting = [Select Id,WC_Channel__c,WC_Claimer__c,WC_Country__c,WC_Reviewer__c from WC_Claim_Review_Setting__c 
                                                    where WC_Reviewer__c=:UserInfo.getUserId() OR (WC_Claimer__c = :reviewerInfo.AccountId AND WC_Claimer__c!= Null) Limit 1];
        
        if(!string.isBlank(reviewSetting.WC_Country__c)){
           countryLst = reviewSetting.WC_Country__c.split(';');  
        }
        // if logged in user is not a Reviewer 
        if(reviewSetting == Null){
            return null;
        }
        if(reviewerInfo.ContactId == Null){
            if(reviewSetting.WC_Channel__c =='05'){
                resultList = [Select Id,Name,ToLabel(WC_ClaimType__c),WC_Product_Model__r.Name,WC_Claimant_Name__c,Account__r.WC_Claimer_Category__c,Account__c,
                              WC_Vendor_SAP_Identification__c,Account__r.WC_Distribution_Channel__c,LastModifiedDate from WC_Claim__c where
                              WC_Status__c = 'To be Reviewed' AND Account__r.WC_Distribution_Channel__c = :reviewSetting.WC_Channel__c
                              AND WC_Claim_Country__c IN :countryLst AND CreatedById !=:UserInfo.getUserId()];
            }else {
                resultList = [Select Id,Name,ToLabel(WC_ClaimType__c),WC_Product_Model__r.Name,WC_Claimant_Name__c,Account__r.WC_Claimer_Category__c,Account__c,
                              WC_Vendor_SAP_Identification__c,Account__r.WC_Distribution_Channel__c,LastModifiedDate from WC_Claim__c where
                              WC_Status__c = 'To be Reviewed' AND Account__r.WC_Claimer_Category__c != 'CA07' AND
                              WC_Claim_Country__c IN :countryLst];
            }
        }else  {
            if(reviewerInfo.Account.WC_Claimer_Category__c =='CA06'){ // Claimer Category Hub
                resultList = [Select Id,Name,ToLabel(WC_ClaimType__c),WC_Product_Model__r.Name,WC_Claimant_Name__c,Account__r.WC_Claimer_Category__c,Account__c,
                              WC_Vendor_SAP_Identification__c,Account__r.WC_Distribution_Channel__c,LastModifiedDate from WC_Claim__c where
                              WC_Status__c = 'To be Reviewed' AND WC_Vendor_SAP_Identification__c = :reviewerInfo.Account.WC_Vendor_SAP_Id__c AND
                              Account__r.WC_Claimer_Category__c = 'CA07'];
                              
            }else {
                resultList = [Select Id,Name,ToLabel(WC_ClaimType__c),WC_Product_Model__r.Name,WC_Claimant_Name__c,Account__r.WC_Claimer_Category__c,Account__c,
                              WC_Vendor_SAP_Identification__c,Account__r.WC_Distribution_Channel__c,LastModifiedDate from WC_Claim__c where
                              WC_Status__c = 'To be Reviewed' AND Account__r.WC_Claimer_Category__c !='CA07' AND Account__r.WC_Claimer_Category__c != 'CA06'AND 
                              Account__c != :reviewerInfo.AccountId AND
                              WC_Claim_Country__c IN :countryLst];
            }
            
        }
        return resultList;
    }
    
    @AuraEnabled(Cacheable=true)
    public static map<string,string> getColoumnLabel(){
        String fields = 'Name,WC_ClaimType__c,WC_Product_Model__c,CreatedById,LastModifiedDate,WC_Claimant_Name__c';
        map<string,string> fieldLabelMap= new Map<string,string>();
        Map<String,Schema.SObjectField> mfields = Schema.WC_Claim__c.SObjectType.getDescribe().fields.getMap();
        for(string rec : fields.split(',')){
            fieldLabelMap.put(rec,mfields.get(rec).getDescribe().getLabel());
        }
        return fieldLabelMap;
        
    }    
    
    @AuraEnabled(cacheable=true)
    public static boolean getReviewTableStatus() {
        List<WC_Claim_Review_Setting__c> reviewList = new List<WC_Claim_Review_Setting__c>();
        boolean result = false;
        List<User> userClaimer = [SELECT Id,AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        reviewList = [SELECT Id,WC_Reviewer__c,WC_Claimer__c FROM WC_Claim_Review_Setting__c WHERE 
        (WC_Claimer__c = :userClaimer[0].AccountId AND WC_Claimer__c != Null) OR (WC_Reviewer__c = :userClaimer[0].Id AND WC_Reviewer__c!= Null)];
        if(reviewList.size()>0){
            result=true;
        }
        return result ;
    }
    
    
    
}