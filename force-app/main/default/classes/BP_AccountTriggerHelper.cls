/****************************************************************************************
* @Author: Sameer Rath & Ayan Chawdhury 
* @Date : 03/04/2020
* @Project: Oral Health care
* @Description: 1. This is the helper class for BP_AccountTrigger.
               2. Used for Assignment of territory to account and auto fill Region, district and territory for OHC accounts
* @Test Class: BP_AccountTriggerTest
*****************************************************************************************/
public without sharing class BP_AccountTriggerHelper{
    public static map<string,list<string>> mergeAccComb;
    public static map<string,BP_Territory__c> ohcTerritoryMap;
    /*@Desc: This will run for before DML action*/
    public static void beforeOpperation(list<account> newAccList,map<id,account> oldMap,boolean isInsert){
        Map<string,string> billingCodeMap = new Map<string,string>();
        billingCodeMap = billingCodeMap();
        list<account> updateAccList = new list<account>();
        list<account> inpAccList = new list<account>();
        for(account acc :newAccList){        
            if(acc.BP_Market__c != NULL && acc.BP_is_OHC_Account__c==true && (trigger.isInsert || trigger.isUpdate) ){
                //Added IsUpdate in above condition as a part of US 3315242
                acc = getAccountcurrency(acc);
            }
            
            if(isInsert && acc.BP_is_OHC_Account__c &&(string.isNotBlank(acc.BillingPostalCode) && string.isNotBlank(acc.BillingCountryCode))){
                updateAccList.add(acc);
            }else if(!isInsert && acc.BP_is_OHC_Account__c && ( (string.isNotBlank(acc.BillingPostalCode) 
                   && acc.BillingPostalCode!=oldMap.get(acc.id).BillingPostalCode ) || 
				   ( string.isNotBlank(acc.BillingCountryCode) && 
				   acc.BillingCountryCode!=oldMap.get(acc.id).BillingCountryCode )))
			{
                updateAccList.add(acc);
            }
            
            else if((string.isBlank(acc.BillingPostalCode)|| string.isBlank(acc.BillingCountryCode)) && acc.BP_is_OHC_Account__c){ 
                acc.BP_District__c = acc.BP_Region__c = acc.BP_Territory__c = acc.BP_VisitApproach__c = '';
            }
            if(acc.BP_DLS_OHC_Created_Date__c != null && acc.BP_is_OHC_Account__c){
                acc.BP_OHC_Created_Date__c = BP_OrderitemTriggerHelper.convertDateTime(acc.BP_DLS_OHC_Created_Date__c);
                acc.BP_DLS_OHC_Created_Date__c = '';
                inpAccList.add(acc);
            }
        }
        
        if(updateAccList.size() > 0){
            mapAccountWithTerritory(updateAccList);
        }
        createAnnouncement(inpAccList);
        
    }

    //Sonar issue fix
    public static Account getAccountcurrency(Account accRec){
        BP_OHC_Market__c ohcMarket = BP_OHC_Market__c.getInstance( accRec.BP_Market__c);
        if(ohcMarket != NULL) {       
            //US-2705872:31-July-2023:Commented above line and added below if-else condition:START
            if(accRec.BillingCountryCode=='CH' || accRec.BillingCountryCode=='LI' ){
                accRec.CurrencyIsoCode = 'CHF';  // added US3367078
            }else if(accRec.BillingCountryCode=='CA'){        // added to get the CAD Currency for Canada
                accRec.CurrencyIsoCode = 'CAD';
            }
            else{
                accRec.CurrencyIsoCode = ohcMarket.BP_CurrencyIsoCode__c;        
            }
            //US-2705872:31-July-2023:Commented above line and added below if-else condition:END
        }
        return accRec;
    }
    
    
    /*@Desc: this method will excute for all the trigger context(before insert, before update and after update)*/
    public static void getAccountTerritory(list<account> newAccList,map<id,account> oldAccList,boolean insertOp, boolean updateOp, boolean beforeOp, boolean afterOp){
        list<account> updateAccList = new list<account>();
        list<string> accIdRunAssignment = new list<string>();
        mergeAccComb = new map<string,list<string>>();
        /*Created date day light saving added dt: 14/08/2020*/
        for(account acc :newAccList){
            
            if(beforeOp && updateOp && acc.BP_is_OHC_Account__c && 
               acc.BillingPostalCode != oldAccList.get(acc.id).BillingPostalCode && string.isNotBlank(acc.BillingPostalCode)){
                   updateAccList.add(acc);
               }
            else if((afterOp && updateOp) && acc.BP_is_OHC_Account__c && 
                    ((acc.BP_District__c != oldAccList.get(acc.id).BP_District__c) || 
                     (acc.BP_Region__c != oldAccList.get(acc.id).BP_Region__c) || 
                     (acc.BP_Territory__c != oldAccList.get(acc.id).BP_Territory__c))){
                         accIdRunAssignment.add(acc.id);
                     }
            else if(afterOp && updateOp && acc.BP_Account_Winning_ID__c != null && 
                    acc.BP_Account_Winning_ID__c != oldAccList.get(acc.id).BP_Account_Winning_ID__c && 
                    acc.BP_is_OHC_Account__c && (!acc.BP_Merge_Error__c)){
                        mergeSetup(acc.id,acc.BP_Account_Winning_ID__c);
                    }   
        }
        if(mergeAccComb.keySet().size()>0){
            for(string wId :mergeAccComb.keySet()){
                mergeCall(wId,mergeAccComb.get(wId));
            }
        }
        if(updateAccList.size() > 0){
            system.debug('Inside update ---');
            mapAccountWithTerritory(updateAccList);
        }
        if(accIdRunAssignment.size() > 0){
            BP_RunTerritoryAssignmentRules.assignTerritoriesToAccount(accIdRunAssignment);
        }
        
    }
    //this method will merge account
    public static void mergeSetup(string lId, string wId){
        if(mergeAccComb.containsKey(wId)){
            mergeAccComb.get(wId).add(lId);
        }
        else{
            mergeAccComb.put(wId,new list<string>{lId});
        }
    }
    
    @future
    public static void mergeCall(string wId, list<string> lIds){
        System.enqueueJob(new BP_AccountMergerHelper(wId, lIds));
    }
    
    //@desc: Utility method to assign the territory, district and region related to billing zipcode
    private static void mapAccountWithTerritory(list<account> accList){
        set<string> allBillingCodes = new Set<string>();// territory chanages for ANZ Ayan 
        ohcTerritoryMap = new map<string,BP_Territory__c>();
        
        for(account acc :accList){
            //** New block Added By Ayan for canada 6 digitzip code**/
            if(acc.BillingCountryCode=='GB' && (acc.BillingPostalCode.trim().length()>=2)){
                allBillingCodes.add((acc.BillingPostalCode.trim().substring(0,2)+acc.BillingCountryCode.trim()+acc.BP_Market__c.touppercase()));
            }
            else if(acc.BillingCountryCode=='CA' && (acc.BillingPostalCode.trim().length()>=3)){
                allBillingCodes.add((acc.BillingPostalCode.trim().substring(0,3)+acc.BillingCountryCode.trim()+acc.BP_Market__c.touppercase()));
            }else if(acc.BillingCountryCode=='US' && (acc.BillingPostalCode.trim().length()>=5)){
                system.debug('Inside condition---');
                allBillingCodes.add((acc.BillingPostalCode.trim().substring(0,5)+acc.BillingCountryCode.trim()+acc.BP_Market__c.touppercase()));
            }
            else{
                if(acc.BillingCountryCode!=NULL && acc.BillingPostalCode!=NULL){
                    allBillingCodes.add((acc.BillingPostalCode.trim().replaceAll('\\s+','')+acc.BillingCountryCode.trim()+acc.BP_Market__c.touppercase())); 
                    //BUG-2571441:Abhinaba Poddar:23-March-2023:Commented above code and added this code
                }
            }
        }
        //BP_Unique_Code__c is used for to store 
        if(allBillingCodes.size() > 0){
            for(BP_Territory__c tempOh: [SELECT BP_District__c,BP_Unique_Code__c,BP_country__c,BP_Region__c,BP_Territory__c,BP_Zip_Code__c,BP_Market__c,BP_VisitApproach__c 
                                         FROM BP_Territory__c where BP_Unique_Code__c in :allBillingCodes ]){
                                             ohcTerritoryMap.put(tempOh.BP_Unique_Code__c.touppercase(), tempOh);
                                         }
        }
        
        for(account acc :accList){
            assignTerritoryMapping(acc);
        }
    }
    
    public static void chkForUnmerge(List<Account> lstNewAcc){
        Map<String,String> mapAccountIds = new Map<String, String>();
        for(Account acc : lstNewAcc){
            if(acc.BP_is_OHC_Account__c && acc.BP_IsUnmerge__c && acc.BP_PowerCerv_Account_Id__c != null){
                mapAccountIds.put(acc.BP_PowerCerv_Account_Id__c, acc.Id);
            }
        }
        if(mapAccountIds!=null && !mapAccountIds.isEmpty() && !Test.isRunningTest()){
            System.enqueueJob(new BP_ActivityUnmergeHelper(mapAccountIds));
        } 
    }
    
    public static void constructSaveResultMap(List<Database.SaveResult> objUpdateResults, List<sObject> objUpdateList, String className){
        Map<String,String> mapFailedSaveResult = new Map<String,String>();
        for(Integer i=0;i<objUpdateResults.size();i++){
            if (objUpdateResults.get(i).isSuccess()){
                System.debug('Successfully inserted records: '+objUpdateResults.get(i).getId());                        
            }
            else if(!objUpdateResults.get(i).isSuccess()){
                Database.Error error = objUpdateResults[i].getErrors().get(0);
                String failedDML = error.getMessage();
                mapFailedSaveResult.put(objUpdateList[i].Id,failedDML);
            }                    
        }
        if(mapFailedSaveResult!=Null && !mapFailedSaveResult.isEmpty()){
            BP_OrderitemTriggerHelper.captureErrorLog(className,String.valueof(mapFailedSaveResult),className);   
        }
    } 
    
    public static boolean ohcAccountCheck(list<account> accList){
        boolean chkFlag = true;
        for(account acc :accList){
            if(acc.BP_is_OHC_Account__c){
                chkFlag = false;
                break;
            }
        }
        return chkFlag;
    }
    
    //At the time of insert record is not generating BillingCountryCode, below method will fetch the id
    //At the time of update it will take the billingcountrycode  
    //billingCodeMap add by Ayan
    public static map<String, String> billingCodeMap(){
        Map<String,String> maplabelVal=new Map<String,String>();
        Schema.sObjectType objType = Account.getSObjectType();
        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
        map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();
        list<Schema.PicklistEntry> values = fieldMap.get('BillingCountryCode').getDescribe().getPickListValues();
        for (Schema.PicklistEntry a : values){
            maplabelVal.put(a.getLabel(), a.getValue());
        }
        return maplabelVal;
    }
    private static void territoryAssignment(account acc,boolean substring,integer firstIndex,integer lastIndex){
        BP_Territory__c tempOH = new  BP_Territory__c();
        if(substring==true){
            tempOH= ohcTerritoryMap.get(acc.BillingPostalCode.trim().substring(firstIndex,lastIndex).touppercase()+acc.BillingCountryCode.touppercase()+acc.BP_Market__c.touppercase()) ;
        }
        else{
            tempOH = ohcTerritoryMap.get(acc.BillingPostalCode.trim().replaceAll('\\s+','').touppercase()+acc.BillingCountryCode.touppercase()+acc.BP_Market__c.touppercase());
            //BUG-2571441:Abhinaba Poddar:23-March-2023:Commented above code and added this code
        }
        if(tempOH!=NULL && tempOH.BP_Territory__c!='')
        {
            acc.BP_District__c = tempOH.BP_District__c;
            acc.BP_Region__c = tempOH.BP_Region__c;
            acc.BP_Territory__c = tempOH.BP_Territory__c ;
            acc.BP_VisitApproach__c = tempOH.BP_VisitApproach__c ;
        }
    }
    
    //Break the below method for 15 line
    private static void assignTerritoryMapping(account acc) {
        //US-932848 if Block added for UKI market 2 digit zip code
        if (acc.BillingCountryCode!=NULL && (acc.BillingCountryCode=='GB') && 
            string.isNotBlank(acc.BillingPostalCode) && ohcTerritoryMap!=NULL && 
            ohcTerritoryMap.size()>0 && ohcTerritoryMap.containsKey(acc.BillingPostalCode.substring(0,2).touppercase()+acc.BillingCountryCode.touppercase()+acc.BP_Market__c.touppercase()) ){  
            territoryAssignment(acc,true,0,2);
        }   
        else if (acc.BillingCountryCode!=NULL && acc.BillingCountryCode=='CA' && 
                 string.isNotBlank(acc.BillingPostalCode) && ohcTerritoryMap!=NULL &&
                 ohcTerritoryMap.size()>0 && 
                 ohcTerritoryMap.containsKey(acc.BillingPostalCode.trim().substring(0,3).touppercase()+acc.BillingCountryCode.touppercase()+acc.BP_Market__c.touppercase()) ){  
            territoryAssignment(acc,true,0,3);
            
        }
        else if (acc.BillingCountryCode!=NULL && acc.BillingCountryCode=='US' && 
                 string.isNotBlank(acc.BillingPostalCode) && ohcTerritoryMap!=NULL &&
                 ohcTerritoryMap.size()>0 && 
                 ohcTerritoryMap.containsKey(acc.BillingPostalCode.trim().substring(0,5).touppercase()+acc.BillingCountryCode.touppercase()+acc.BP_Market__c.touppercase()) ){  
            territoryAssignment(acc,true,0,5);
            
        }
        else if(acc.BillingCountryCode!=NULL && acc.BillingPostalCode!=NULL && 
                ohcTerritoryMap!=NULL && ohcTerritoryMap.size()>0 && 
                ohcTerritoryMap.containsKey(acc.BillingPostalCode.trim().replaceAll('\\s+','').touppercase()+acc.BillingCountryCode.touppercase()+acc.BP_Market__c.touppercase()) ){ 
                    //BUG-2571441:Abhinaba Poddar:23-March-2023:Commented above code and added this code    
         
            territoryAssignment(acc,false,0,0);
            
        }
        else{
            acc.BP_District__c = acc.BP_Region__c = acc.BP_Territory__c= acc.BP_VisitApproach__c = '';
        }
    }
    //added for announcement functionality by Divyanshu
    public static void createAnnouncement(List<Account> accs)
    {
        if(accs.size()>0){
            set<Id> parentAcc = new set<Id>();
            for(Account acc:accs)
            {
                if(acc.ParentId!=null)
                {
                    parentAcc.add(acc.ParentId);
                }
            }
            Map<String,Account> announcementCombo =new Map<String,Account>
            ([Select Id,ParentId,BP_Announcement__c from Account where id in :parentAcc]);
            for(Account acc2:accs)
            {
                if(announcementCombo.containsKey(acc2.ParentId) && announcementCombo.get(acc2.parentId).BP_Announcement__c != null)
                {
                    acc2.BP_Announcement__c=announcementCombo.get(acc2.parentId).BP_Announcement__c;
                }
            }
        }
    }
    
    
    public static void updateAnnouncement(map<id,Account> oldMap, map<id,Account> newMap)
    {
        set<id> childAccounts = new set<id>();
        set<string> parentAnnouncement = new set<string>();
        if(newMap.keySet().size() > 0){
            for(id accId :newMap.keySet()){
                if(newMap.get(accId).parentID != null && newMap.get(accId).parentID != oldMap.get(accId).parentID && newMap.get(accId).bp_is_ohc_account__c){
                    parentAnnouncement.add(newMap.get(accId).parentID); 
                    childAccounts.add(accId);
                }
                else if( newMap.get(accId).parentID != oldMap.get(accId).parentID && 
                        newMap.get(accId).parentID == null && oldMap.get(accId).BP_Announcement__c != null && newMap.get(accId).bp_is_ohc_account__c ){
                    newMap.get(accId).BP_Announcement__c ='';
                }
            }
        }
        map<id,account> accAnnouncementcombo = new map<id,account>([select id,BP_Announcement__c from Account where id in :parentAnnouncement]);
 
        for(id temp :childAccounts){
            if(accAnnouncementcombo.containsKey(newMap.get(temp).parentId) && accAnnouncementcombo.get(newMap.get(temp).parentId).BP_Announcement__c != null){
                newMap.get(temp).BP_Announcement__c = accAnnouncementcombo.get(newMap.get(temp).parentId).BP_Announcement__c;
            }
        }
        
    }
    public static void updateOpportunityAccountQuota(map<id,Account> oldMap, map<id,Account> newMap)
    {   
        Set<Id> childAccount = new Set<Id>();
        for(id accId :newMap.keySet()){
            if((newMap.get(accId).BP_is_OHC_Account__c==true)&& (newMap.get(accId).BP_Market__c == 'NAM') && (newMap.get(accId).parentID != oldMap.get(accId).parentID)){
                childAccount.add(accId);
            }}
        List<Opportunity> childOpp = [Select Id,closeDate,isClosed,AccountId,Account_Quota__c from Opportunity where AccountId in :childAccount AND isClosed = true];
        if(childOpp!=null && childOpp.size()>0){  
            List<Opportunity> updatedOppList = BP_OHCOpportunityHelper.assignAccountQuota(childOpp);
            List<Opportunity> toUpdate = new List<Opportunity>();
            For(opportunity opp : updatedOppList )
            {
                toUpdate.add(opp);  
                if(toUpdate.size() == 150){
                    updateOpp(json.serialize(toUpdate));
                    toUpdate.clear();
                }
                
            }
            if(toUpdate.size() > 0){
                updateOpp(json.serialize(toUpdate));
                toUpdate.clear();
            }      
        }}
    
    @future
    public static void updateOpp(string inputString){
        list<Opportunity> oppList = (list<Opportunity>)JSON.deserialize(inputString, list<Opportunity>.class);
        update oppList;
    }
    
    public static void assignTerritoryOnOpptunity(map<id,Account> newMap, map<id,Account> oldMap){
        set<id> accUKISet= new set<id>();
        Map<string,string> accountTerritoryMap = new Map<string,string>();
        Map<string,string> accountUserGroup = new Map<string,string>();
        
        for(Account acc:newMap.values()){
            //commented below UKI check as part of US 3506324
            if(acc.BP_is_OHC_Account__c==true && acc.BP_Territory__c!=oldMap.get(acc.Id).BP_Territory__c )
            
            {
                accUKISet.add(acc.id); 
            }
        }
        if(accUKISet!=NULL && accUKISet.size()>0){
            for(AccountShare ashare : [select AccountId,UserOrGroupId from AccountShare where AccountId in:accUKISet and RowCause='Territory']){
                accountUserGroup.put(ashare.AccountId, ashare.UserOrGroupId);
            }
        }
        if(accountUserGroup!=NULL){
            for(group gp : [Select Id, RelatedId from Group where Type='Territory' and Id IN:accountUserGroup.values()]){
                accountTerritoryMap.put(gp.id,gp.RelatedId);
            }
        }
        
        oppTerritoryUpdate(accountTerritoryMap,accountUserGroup,accUKISet);
    }
    
    public static void oppTerritoryUpdate(Map<string,string> accountTerritoryMap,Map<string,string> accountUserGroup,set<id> accUKISet){
        List<opportunity> updateOppTerritoryList = new List<opportunity>();
        
        if(accountTerritoryMap!=NULL && accountUserGroup!=NULL && accUKISet!=NULL && accUKISet.SIZE()>0){
            for(Opportunity opp: [select id,accountId,Territory2Id from opportunity where accountId in :accUKISet ])
            {
                if(accountUserGroup.containsKey(opp.AccountId) && accountTerritoryMap.containsKey(accountUserGroup.get(opp.AccountId))){
                    updateOppTerritoryList.add(new opportunity(id=opp.Id,Territory2Id=accountTerritoryMap.get(accountUserGroup.get(opp.AccountId))));
                }
            }
            
            if(updateOppTerritoryList!=NULL && updateOppTerritoryList.size()>0)
                update updateOppTerritoryList;
        }
    }
    
    // Added by Sameer. Date : 4/11/2020 Description: Used in flow to update all child accounts 
    @InvocableMethod(label='Announcement update' description='update announcements')
    public static void updateChildAccounts(List<account> parentAcc){
        list<account> childList = new list<account>();
        for(Account acc : [select id from account where parentId = :parentAcc[0].id]){
            childList.add(new account(id=acc.id,BP_Announcement__c=parentAcc[0].BP_Announcement__c));
            if(childList.size() == 100){
                updateAccount(json.serialize(childList));
                childList.clear();
            }   
        }
        if(childList.size() > 0){
            updateAccount(json.serialize(childList));
            childList.clear();
        }   
    }
    
    @future
    public static void updateAccount(string inputString){
        list<Account> accList = (list<Account>)JSON.deserialize(inputString, list<Account>.class);
        update accList;
    }
}