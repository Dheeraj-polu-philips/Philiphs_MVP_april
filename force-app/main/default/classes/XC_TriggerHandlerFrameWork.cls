public virtual with sharing class XC_TriggerHandlerFrameWork {
    private static boolean run = true;
    public  boolean isACGAccount = false;
    public  boolean isPTPAccount = false;
    public  boolean isOHCAccount = false;
    public  List<SObject> newList = new List<sObject>();
    public  Map<ID, SObject> newMap = new Map<ID, SObject>();
    public  Map<ID, SObject> oldMap = new Map<ID, SObject>();
    public  list<sObject> ohc_list = new list<sObject>();
    public  list<sObject> acg_list = new list<sObject>();
    public  list<sObject> ptp_list = new list<sObject>();
    public  map<id,sObject> ohc_newMap = new map<id,sObject>();
    public  map<id,sObject> ohc_oldMap = new map<id,sObject>();
    public  map<id,sObject> acg_newMap = new map<id,sObject>();
    public  map<id,sObject> acg_oldMap = new map<id,sObject>();
    public  map<id,sObject> ptp_newMap = new map<id,sObject>();
    public  map<id,sObject> ptp_oldMap = new map<id,sObject>();
    
    public void addAttributes(){
        newList = trigger.New;
        newMap = trigger.NewMap;
        oldMap = trigger.OldMap;
    }
    
     //Identify Account 
    public void getAccountrecord(list<account> newAccList){
        for(Account acc:newAccList){
            System.debug('Acc>>>>>>>>'+acc);
            if(acc.BP_is_OHC_Account__c){ // OHC Account check
                assignData('OHC',acc);
            }           
            else if(acc.PTP_User__c){
                System.debug('Inside PTPUSER');
                assignData('PTP',acc);  
            }
            else{
                // Rest ACG Account 
                assignData('ACG',acc);
            }
        }
    }
    
    
    public void assignData(string trackName,sObject data){
        if(trigger.isInsert){
            switch on trackName{
                when 'OHC'{
                    ohc_list.add(data); 
                    if(string.isNotBlank(data.Id)){
                        ohc_newMap.put(data.id,trigger.NewMap.get(data.id));
                    }
                }
                when 'ACG'{
                    acg_list.add(data); 
                    if(string.isNotBlank(data.Id)){
                        acg_newMap.put(data.id,newMap.get(data.id));
                    }
                }
                when 'PTP'{
                    System.debug('ptp_list>>insert>>>'+ptp_list);
                    ptp_list.add(data); 
                    if(string.isNotBlank(data.Id)){
                        ptp_newMap.put(data.id,newMap.get(data.id));
                    }
                }
            }   
        }
        else if(trigger.isUpdate){
            switch on trackName{
                when 'OHC'{
                    ohc_list.add(data); 
                    ohc_newMap.put(data.id,newMap.get(data.id));
                    ohc_oldMap.put(data.id,oldMap.get(data.id));
                }
                when 'ACG'{
                    acg_list.add(data); 
                    acg_newMap.put(data.id,newMap.get(data.id));
                    acg_oldMap.put(data.id,oldMap.get(data.id));
                }
                when 'PTP'{
                    System.debug('ptp_list>>update>>>'+ptp_list);
                    ptp_list.add(data);
                    ptp_newMap.put(data.id,newMap.get(data.id));
                    ptp_oldMap.put(data.id,oldMap.get(data.id));
                }
            }   
        }
        else if(trigger.isDelete){
            switch on trackName{
                when 'OHC'{
                    ohc_oldMap.put(data.id,oldMap.get(data.id));
                }
                when 'ACG'{
                    acg_oldMap.put(data.id,oldMap.get(data.id));
                }
                when 'PTP'{
                    ptp_oldMap.put(data.id,oldMap.get(data.id));
                }
            }   
        }
        else if(trigger.isUndelete){
            switch on trackName{
                when 'OHC'{
                    ohc_newMap.put(data.id,newMap.get(data.id));
                }
                when 'ACG'{
                    acg_newMap.put(data.id,newMap.get(data.id));
                }
                when 'PTP'{
                    ptp_newMap.put(data.id,newMap.get(data.id));
                }
            }   
        }
    } 
    
    
    //Bypass Trigger Logic
    public static boolean IsTriggerBypass(String className){
        Boolean isActive = [SELECT Id, DeveloperName, MasterLabel, Language, NamespacePrefix, Label, QualifiedApiName, Is_ByPass__c FROM XC_ByPassTrigger__mdt
                           WHERE Label =: className ].Is_ByPass__c;
       return isActive;
    }
    
    //ACG Portal User Type Logic
    public static boolean ACGPortalUserType(){
        Boolean isPotalUserType = false;
        List<User> lstuser = [Select Id,UserType From User where Id=:userinfo.getUserId() and UserType =: B2B2C_Utility.portalUSerType];
        if(LstUser.size()>0) {
          isPotalUserType = true;
        }
        return isPotalUserType;
    }
    
    
    
    //Recursive handler
    public static boolean runOnce(){
        if(run){
            run=false;
            return true;
        }else{
            return run;
        }
    }
        
    public void run() {
        system.debug(''+trigger.isInsert);
        system.debug(''+trigger.isUpdate);
        system.debug(''+trigger.isDelete);
        system.debug(''+trigger.isBefore);
        system.debug(''+trigger.isAfter);
        addAttributes();
        if(trigger.isInsert || trigger.isUpdate || trigger.isUndelete){
            getAccountrecord(trigger.new);
        }
        else if(trigger.isDelete){
            getAccountrecord(trigger.old);
        }
        
        // dispatch to the correct handler method
        if(Trigger.isBefore) {
            if (Trigger.isInsert) {
                this.beforeInsert();
            }
            else if(Trigger.isUpdate) {
                this.beforeUpdate();
            }
            else if(Trigger.isDelete) {
                this.beforeDelete();
            }
        }
        // Is After
        else {
            if(Trigger.isInsert) {
                this.afterInsert();
            }
            else if(Trigger.isUpdate) {
                this.afterUpdate();
            }
            else if(Trigger.isDelete) {
                this.afterDelete();
            }
            else if(Trigger.isUndelete) {
                this.afterUndelete();
            }
        }
    }
    
    protected virtual void beforeInsert() {}
    protected virtual void beforeUpdate() {}
    protected virtual void beforeDelete() {}
    protected virtual void afterInsert() {}
    protected virtual void afterUpdate() {}
    protected virtual void afterDelete() {}
    protected virtual void afterUnDelete() {}
    
}