/**
@Classname :       B2C_KM_FeatureAdoptionCounter
@Description :     This class is written to track Knowledge Tabs Activity
@Author:           Prasad Suravkar
@Modified : 22/09/2020 - Created
**/


public class B2C_KM_FeatureAdoptionCounter {

    @InvocableMethod
    public static void increaseAdoptionCountInvocable(List<FeatureActionWrapper > featureActionList){

        //GET Current User
        Id userId = UserInfo.getUserId();
    
        //Create FeatureActionCompound Keyset
        Set<String> featureActionKeySet = new Set<String>();
        
        for(FeatureActionWrapper fAw:  featureActionList){
            featureActionKeySet.add(fAw.Feature+' '+fAw.Action);
        }
        
    }
       
    
       
    
    //Lightning Component Method
    @AuraEnabled
    public static void increaseAdoptionCount(String feature, String actionType,String recordid){
         Knowledge_Article__kav ka;
        if(recordid!=''&&recordid!=null){
            ka = [Select Id,ArticleNumber from Knowledge_Article__kav where Id =:recordid LIMIT 1];
        }
        KM_Feature_Tracking__c kf =new KM_Feature_Tracking__c();
        kf.Feature__c= feature;
        kf.Usability_Status__c= actionType;
        if(ka!=null)
        kf.Article_Number__c =ka.ArticleNumber;
        kf.Start_Time__c=  Datetime.now();
        insert kf;
        
    }

  
    
    public class FeatureActionWrapper {
        @InvocableVariable(required=true)
        public String feature;
        
        @InvocableVariable(required=true)
        public String action;
        
        @InvocableVariable(required=true)
        public String recordid;
        
              
    }  
}