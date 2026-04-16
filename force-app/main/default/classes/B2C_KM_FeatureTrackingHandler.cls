public with sharing class B2C_KM_FeatureTrackingHandler {
KM_Feature_Tracking__c kf =new KM_Feature_Tracking__c();
Public id CreateFeature(String feature,String action,String ArticleId){

   Knowledge_Article__kav  Article =[SELECT id,ArticleNumber FROM Knowledge_Article__kav
                                             WHERE Id = :ArticleId
                                             LIMIT 1];
   String ArticleNumber = Article.ArticleNumber;
   kf.Article_Number__c=ArticleNumber;
   kf.Feature__c= feature;
   kf.Usability_Status__c =action;
   kf.Start_Time__c=  Datetime.now();
   kf.End_Time__c=  Datetime.now();
   insert kf;
   Id kfid= kf.Id;
   return kfid;
}

Public id CreateFeatureMaster(String feature,String action,String MasterId){

   Master_Product__c Master=[SELECT id,Name FROM Master_Product__c 
                                             WHERE Id = :MasterId
                                             LIMIT 1];
   String Productctn= Master.Name;
   kf.Article_Number__c=Productctn;
   kf.Feature__c= feature;
   kf.Usability_Status__c =action;
   kf.Start_Time__c=  Datetime.now();
   kf.End_Time__c=  Datetime.now();
   insert kf;
   Id kfid= kf.Id;
   return kfid;
}
 
 Public void  UpdateFeature(String kfid,String action){
    
       if(kfid != null && kfid != '') {
    KM_Feature_Tracking__c kft =[SELECT id,Name,Usability_Status__c,Feature__c,End_Time__c FROM KM_Feature_Tracking__c
                                             WHERE Id = :kfid 
                                             LIMIT 1];
           Integer maxLength = 255;
           String compare = kft.Usability_Status__c+','+action;   
             if(compare != null && compare.length()>maxLength){
                kft.Usability_Status__c =compare.substring(0,(maxLength-1));
             }  
             else{
                kft.Usability_Status__c =kft.Usability_Status__c+','+action;
             }  
     kft.End_Time__c=  Datetime.now();
     update kft;                                        


 }
 }
 }