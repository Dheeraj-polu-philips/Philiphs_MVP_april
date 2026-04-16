/**
@Classname :       B2B2C_UpdateUserLicenseBatch
@Description :     US254782:This class is written to update User license whenever the user's login count is more than 4 in 30 days.
@Author:           Riddhi
@Last Modified:    7-jul-2017
Depricated on 31-1-2018 : US275393 
**/
global class B2B2C_UpdateUserLicenseBatch implements Database.Batchable<sObject>{
   public string Query;
   /*public map<id,profile> mapProfile;
   Map<String, B2B2C_CommunityUserLicenseUpdate__c> profileDataSet = B2B2C_CommunityUserLicenseUpdate__c.getAll();
   public set<String> proName;*/
   global database.QueryLocator start(database.BatchableContext BC){
    //proName = new set<String>(profileDataSet.keyset());
    Query = 'select id, ProfileId, Profile.Name from user Limit 1';
    return database.getQueryLocator(Query);
   }
       
   global void execute(Database.BatchableContext BC, List<user> userList){
  
   /*Map<Id,User> userDetailMap = new Map<Id,User>();
    Set<id> setUserId = new Set<id>();
    List<User> updateUserList =new List<User>();
    for(user s : userList){
       setUserId.add(s.id);
       userDetailMap.put(s.id,s);
    }  
    List<AggregateResult> FetchList = [SELECT count(id) loginCount, status, userid FROM LoginHistory WHERE LoginTime <=: system.now() AND LoginTime >: (system.now()-profileDataSet.values()[0].Days__c) and Userid  in : setUserId group by userId, status];
    user ur;
    for(AggregateResult usr : FetchList){
       
       if((integer.valueOf(usr.get('loginCount')) >= profileDataSet.values()[0].Count__c) && String.valueOf(usr.get('status')) == 'Success' && (userDetailMap.containsKey(string.valueOf(usr.get('userid'))))){
         ur = userDetailMap.get(string.valueOf(usr.get('userid')));
         ur.profileId = profileDataSet.get(ur.Profile.Name).ProfileId_to_update__c;
         updateUserList.add(ur);
       }
       
    }
    if(updateUserList.size()>0){
        // try{
          Database.SaveResult[] urList = Database.update(updateUserList, false);
         //  }
         //catch(System.DmlException ex){
           //   system.debug(ex); 
       
        // } 
     }*/    
   }
  
   global void finish(Database.BatchableContext BC){
   }
 }