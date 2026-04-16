/**
* @Author  : Ayan Chawdhury
* @Date : 17/08/2020
*  @Description  : 1. This class is used for update Last connected date on account field based on grater activity date
*                  2. Populate ohc fields value on outbound activity insert 
* Test class : BP_AccountTriggerTest
* */
public without sharing class BP_StdActivityTrigHelper {
    public static set<id> idActivitySet= new set<id>();
    public static Map<id,account> accountMarketMap = new Map<id,account>(); 
    public static void updateLastContactedOnAccount(List<BP_Activities__c> stdAct, Map<id,BP_Activities__c> oldMap, boolean isUpdate,boolean isAfter){
        set<id> accoutIDSet = new set<id>();
        accoutIDSet=getAccountID(stdAct,oldMap,isUpdate,isAfter);
        if(accoutIDSet!=NULL && accoutIDSet.size()>0){
            Map<id,date> mapActiviy = new Map<id,date>();
            List<account> accList = new List<account>();
            mapActiviy = getActivityRecord(accoutIDSet,idActivitySet);
            for(account acc : [select id,BP_Last_Accessed__c from account where id in : accoutIDSet]){
                Boolean condition1 = mapActiviy!=NULL && mapActiviy.containsKey(acc.Id);
                Boolean condition2 = (acc.BP_Last_Accessed__c == NULL || acc.BP_Last_Accessed__c < mapActiviy.get(acc.Id));
                if(condition1 && condition2){
                    system.debug(':::'+acc.id+':::::'+mapActiviy.get(acc.Id));
                    accList.add(new account(id=acc.id, BP_Last_Accessed__c=mapActiviy.get(acc.Id)));
                }
            }
            if(accList!=NULL && accList.size()>0)
            {
                update accList;
            }
        }
    }
    
    public static set<id> getAccountID(List<BP_Activities__c> stdAct,Map<id,BP_Activities__c> oldMap, boolean isUpdate,boolean isAfter){
        set<id> accIDSet = new set<id>(); 
        for(BP_Activities__c act: stdAct)
        {
           
            if(act.BP_Activity_Date__c!=NULL && act.BP_Account__c!=NULL && isAfter==true && (isUpdate==false ||(isUpdate==true &&( (act.BP_Activity_Date__c!=oldMap.get(act.id).BP_Activity_Date__c)||(act.BP_Account__c!=oldMap.get(act.id).BP_Account__c)))))
            {
                accIDSet.add(act.BP_Account__c);
                idActivitySet.add(act.id);
            }
            //standard Market Populate(before)
            else if(act.BP_Account__c!=NULL && isAfter==false && (isUpdate==false ||(isUpdate==true && (act.BP_Account__c!=oldMap.get(act.id).BP_Account__c))))
            {
                accIDSet.add(act.BP_Account__c);
            }
        }
        return accIDSet;
    }
    
    private static map<id,date> getActivityRecord(set<id> accIDSet,set<id> idActivitySet){
        map<id,date> activityWithDateMap = new map<id,date>();
        if(accIDSet!=NULL && accIDSet.size()>0 && idActivitySet!=NULL && idActivitySet.size()>0){
            for(BP_Activities__c act :[select id,BP_Account__c,BP_Activity_Date__c 
                                       from BP_Activities__c where BP_Account__c in :accIDSet
                                       and id in: idActivitySet 
                                       order by BP_Activity_Date__c desc]){
                                           if(!activityWithDateMap.containskey(act.BP_Account__c)&& act.BP_Activity_Date__c.date() <= system.today()){
                                               activityWithDateMap.put(act.BP_Account__c,act.BP_Activity_Date__c.date());}
                                       }
        }
        return activityWithDateMap;
    }
    
    // Populate the outbound activity OHC fields
    public static void ohcFieldPopulate(List<BP_Activities__c> newActivity,Map<id,BP_Activities__c> oldMap, boolean isUpdate,boolean isAfter){
        accountMarketMap = new Map<id,account>([select id ,BP_Market__c from account where id in :getAccountID(newActivity,oldMap,isUpdate,isAfter)]);
        user curUser = [select id,firstname,lastname,email,name from user where id=:UserInfo.getUserId()];
        for(BP_Activities__c act:newActivity )
        {
             if(act.BP_Inbound_Activity__c  ){
                if(act.BP_DLS_Activity_Date__c!=NULL)
                {
                    act.BP_Activity_Date__c = BP_OrderitemTriggerHelper.convertDateTime(act.BP_DLS_Activity_Date__c);
                    act.BP_DLS_Activity_Date__c='';  
                }
                if(act.BP_DLS_Created_Date__c!=NULL )
                {
                    act.BP_Created_Date__c = BP_OrderitemTriggerHelper.convertDateTime(act.BP_DLS_Created_Date__c);
                    act.BP_DLS_Created_Date__c='';                     
                }
            }
            if(act.BP_Inbound_Activity__c==true && act.BP_Account__c!=NULL && accountMarketMap!=NULL && accountMarketMap.containsKey(act.BP_Account__c)){
                act.BP_Market__c = accountMarketMap.get(act.BP_Account__c).BP_Market__c;
            }
            
            else if(act.BP_Inbound_Activity__c==false && isUpdate==False && isAfter==false){
                if(curUser.firstname==NULL && curUser.lastname!=NULL)
                    act.BP_OHC_Created_User_Name__c=curUser.lastname.trim();
                else if (curUser.firstname!=NULL && curUser.lastname!=NULL){
                    act.BP_OHC_Created_User_Name__c=curUser.firstname.trim()+' '+curUser.lastname.trim();
                 }
                act.BP_Created_By_User_Email__c=curUser.Email;
                act.BP_Created_Date__c= system.now();
            }
        }
    }
    
    public static void unmergePrimaryActivity(Set<id> accountIdSet){
        Map<id,Account> accountMapUpdate = new Map<id,Account>();
        for(BP_Activities__c act :[Select BP_Account__c,BP_Activity_Date__c  from BP_Activities__c where BP_Account__c in :accountIdSet order by BP_Activity_Date__c desc]){
            if(!accountMapUpdate.containsKey(act.BP_Account__c) && act.BP_Activity_Date__c !=NULL && System.today()>=act.BP_Activity_Date__c.date()){
                accountMapUpdate.put(act.BP_Account__c,new account(id=act.BP_Account__c, BP_Last_Accessed__c= act.BP_Activity_Date__c.date()));
            }
        }
        if(accountMapUpdate!=NULL )
        {
            Update accountMapUpdate.values();
        }
        
    }
    
   
}