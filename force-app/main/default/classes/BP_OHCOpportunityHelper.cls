/**
* @Author  : Sameer Rath
* @Date : 01/06/2020
* @Project: Oral Health care
* @Description  : Helper class for BP_OHCOpportunity to check the close date to autofill OHC Close date and close according to OHC 
*                  Calender. Before delete any opportunity it will check of Order products and restrict it accordingly.        
@Test Class : BP_OHCTestCheck

@updated on: 03/09/2020
@description: Market creation for auto opportunities and validation for cam users for all market
@developer: Sameer Rath
@updated on: 15/09/2022
@description: update countryisocode depends on the ohc market
@developer: Vinoth panneer Selvam
* */
public with sharing class BP_OHCOpportunityHelper {
    // before delete any opportunity check for orderline
    public static void restrictSORelatedOpp(list<opportunity> deletedOppList){
        try{
            String oppRTID = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('BP_Oral_Health_Opportunity').getRecordTypeId();
            set<id> deleteOP = new set<id>();
            for(Opportunity op :deletedOppList){
                if(op.recordTypeID == oppRTID)
                    deleteOP.add(op.id);
            }
            set<id> relatedOP = new set<id>();
            if(deleteOP.size() > 0){
                for(Orderitem temp : [SELECT id,BP_Opportunity__c FROM Orderitem where BP_Opportunity__c in :deleteOP]){
                    system.debug('----->'+temp);
                    relatedOP.add(temp.BP_Opportunity__c);
                }       
            }
            if(relatedOP.size() > 0){
                for(Opportunity op:deletedOppList){
                    if(relatedOP.contains(op.id)){
                        op.addError(System.Label.BP_Opportunity_Delete_Error);
                    }
                }
            }
        }catch(Exception e){//try catch added by Ayan
            BP_OrderitemTriggerHelper.captureErrorLog('BP_OHCOpportunityHelper.restrictSORelatedOpp',+e.getMessage(),'restrictSORelatedOpp');
        }
    }
    
    // while creating opportunity check and auto populate the OHC fiscal year for close date.
    public static void insertOpp(list<opportunity> newOppList){
        List<Opportunity> toUpdateQuota = new List<Opportunity>();
        try{
            
            List<Profile> tempProfile = [SELECT Id, Name FROM Profile WHERE Id=:userinfo.getProfileId() LIMIT 1];
            List<GroupMember> accL = [select id,UserOrGroupId from GroupMember where group.name like '%CAM Group%' and UserOrGroupId = :userinfo.getUserId()];
            integer oppSize = 0;
            string accID = '';
            
            List<BP_Fiscal_Year__mdt> fiscals = [SELECT FY_Month__c, Month_End_Date__c, Month_Start_Date__c FROM BP_Fiscal_Year__mdt]; //added US3119664
            
            String oppRTID = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('BP_Oral_Health_Opportunity').getRecordTypeId();
            for(opportunity temp :newOppList){
                if(temp.recordTypeID == oppRTID && !temp.BP_Auto_Opportunity__c){  
                    temp.BP_Close_Date__c = temp.CloseDate ;
                    //temp.CloseDate = sendFYDate(temp.BP_Close_Date__c);
                      temp.CloseDate = sendFYDate(fiscals, temp.BP_Close_Date__c);  //added US3119664
                    oppSize++;
                    if(oppSize == 1 && temp.accountId != null){
                        accID = temp.accountId;
                    }
                }
                else if(temp.recordTypeID == oppRTID && temp.BP_Auto_Opportunity__c){
                    updateMarket(newOppList);
                }
                if(temp.IsClosed == true && temp.BP_Market__c == 'NAM')
                    toUpdateQuota.add(temp);
            }
            if(oppSize == 1 && accID != '' && tempProfile[0].name != 'BP_OHC Integration Agent' && accL.size() == 0 ){
                list<AccountUserTerritory2View> validateUser = [select id,UserId from AccountUserTerritory2View where AccountId = :accID AND userId = :userinfo.getUserId()];
                showError(newOppList,validateUser.size());
            }
        }catch(Exception e){//try catch added by Ayan
            BP_OrderitemTriggerHelper.captureErrorLog('BP_OHCOpportunityHelper.insertOpp',+e.getMessage(),'insertOpp');
        }
        assignAccountQuota(toUpdateQuota);
    }
    
    public static List<Opportunity> assignAccountQuota(List<Opportunity> newop){
        
        
        Set<Id> accountSet = new Set<Id>();
        for(opportunity a1 : newop)
        {
            accountSet.add(a1.AccountId);
            
        }
        List<Account> all_ChildAccount = [Select Id,ParentId from Account where BP_is_OHC_Account__c = TRUE AND Id in :accountSet AND ParentID != NULL];
        Map<Id,Id> child_Parent= new Map<Id,Id>();
        
        for(Account a3 : all_ChildAccount)
        {
            accountSet.remove(a3.Id);
            accountSet.add(a3.ParentId);
            if(!child_Parent.containsKey(a3.Id)){
                child_Parent.put(a3.Id,a3.ParentId);}
        }
        Map<Id,List<BP_Quota__c>> quotaMap = getQuotaMap(accountSet);
        if(quotaMap != null && quotaMap.size()>0 ){
            updateOpporQuota(  quotaMap, child_Parent, newop);
        }
        else {
            for(opportunity op2 : newop)
                op2.Account_Quota__c = null;      
        }
        return newop; //latest
        
    }
    Public static Map<Id,List<BP_Quota__c>> getQuotaMap(Set<id> accountSet)
    {
        Map<Id,List<BP_Quota__c>> quotaMap = new map<Id,List<BP_Quota__c>>();
        if(accountSet != null && accountSet.size()>0){
            for(BP_Quota__c qt : [Select Id,Period__c,BP_Account__c from BP_Quota__c where BP_Account__c IN :accountSet ])
            {
                if(!quotaMap.containsKey(qt.BP_Account__c)){
                    quotaMap.put(qt.BP_Account__c,new List<BP_Quota__c> {qt});  
                }
                else{
                    List<BP_Quota__c> temp=quotaMap.get(qt.BP_Account__c);
                    temp.add(qt);
                    quotaMap.put(qt.BP_Account__c,temp);
                }
                
            }}
        return quotaMap;
    }
    
    
    Public static void updateOpporQuota( Map<Id,List<BP_Quota__c>> quotaMap,Map<Id,Id> child_Parent, List<Opportunity> newop)
    {
        
        if(quotaMap != null && quotaMap.size()>0 ){
            
            for(opportunity op2 : newop)
            {
                String period = quota_period(op2.closeDate);
                Id accountID =  op2.AccountId;
                if (child_Parent.containsKey(op2.AccountId))
                    accountID = child_Parent.get(op2.AccountId);
                
                if( quotaMap.containsKey(accountID))
                    setQuota(op2,quotaMap.get(accountID) , period);
                else op2.Account_Quota__c = null;    
                
            }
        }
        
    }
    
    Public Static void setQuota(Opportunity op2,List<BP_Quota__c> quotaList,String period)
    {
        op2.Account_Quota__c = null;
        for(BP_Quota__c qt1 : quotaList)
        {
            if(qt1.Period__c == period)
            {
                op2.Account_Quota__c = qt1.Id;
                break;
            }
        }
        
    }
    public static String quota_period (Date op1)
    {
        String year = String.valueOf(op1.year());
        Integer month =  op1.month();
        String opp_period = '';
        
        switch on month {
            when 1,2,3 {
                opp_period = year + ' Q1';    
            }
            when 4,5,6 {
                opp_period = year + ' Q2';    
            }
            when 7,8,9  {
                opp_period = year + ' Q3';    
            }
            when 10,11,12 {
                opp_period = year + ' Q4';    
            } 
            when else {
                System.debug('Wrong period value in Account Quota');
            }                                                        
        }
        
        return opp_period;
    }
    public static void quotaCheckOnUpdate (List<Opportunity> newOpp, map<id,opportunity> oldOppMap)
    {
        
        List<Opportunity> toUpdate = new List<Opportunity>();
        for(Opportunity opp : newOpp)
        { 
            
            if( ((oldOppMap.get(opp.id).isClosed!= true) && (opp.isClosed==true)) || ((opp.isClosed==true) && (opp.AccountId != oldOppMap.get(opp.id).AccountId)))
            {
                opp.Account_Quota__c = null;
                toUpdate.add(opp);
            }  
        }
        if(toUpdate != null && toUpdate.size()>0)
            assignAccountQuota(toUpdate);
        
    }
    public static void updateMarket(list<opportunity> newOppList){
        list<id> accountIds = new list<id>();
        for(opportunity temp :newOppList){
            accountIds.add(temp.accountID);
        }   
        map<id,string> marketList = new map<id,string>();
        for(account acc : [select id,BP_Market__c from account where id in :accountIds]){
            marketList.put(acc.id,acc.BP_Market__c);
        }
        for(opportunity temp :newOppList){
            temp.BP_Market__c = marketList.get(temp.accountId);
        }
    }
    
    // check for close date and auto populate the opportunity OHC close date 
    public static void updateCloseDate(list<opportunity> newOppList, map<id,opportunity> oldOppMap){
        try{
            String oppRTID = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('BP_Oral_Health_Opportunity').getRecordTypeId();
            List<BP_Fiscal_Year__mdt> fiscals =
				 [SELECT FY_Month__c, Month_End_Date__c, Month_Start_Date__c FROM BP_Fiscal_Year__mdt];
            for(opportunity temp :newOppList){
                if(temp.recordTypeID == oppRTID && !oldOppMap.get(temp.id).isClosed && !temp.BP_Auto_Opportunity__c){
                    if(temp.CloseDate != oldOppMap.get(temp.id).CloseDate){
                        temp.BP_Close_Date__c = temp.CloseDate ;
                        //temp.CloseDate = sendFYDate(temp.BP_Close_Date__c);
                        temp.CloseDate = sendFYDate(fiscals, temp.BP_Close_Date__c); //added US3119664

                    }
                    if(!oldOppMap.get(temp.id).isClosed && temp.isClosed){
                        temp.BP_Close_Date__c = system.today();
                        //temp.CloseDate = sendFYDate(temp.BP_Close_Date__c);
                        temp.CloseDate = sendFYDate(fiscals, temp.BP_Close_Date__c);  //added US3119664
                    }
                    
                }   
            }  
        }catch(Exception e){//try catch added by Ayan
            BP_OrderitemTriggerHelper.captureErrorLog('BP_OHCOpportunityHelper.updateCloseDate',+e.getMessage(),'updateCloseDate');
        }
    }
    
     private static date sendFYDate( list<BP_Fiscal_Year__mdt> getFYData, date tempDate){	 //added US3119664
       for(BP_Fiscal_Year__mdt gs : getFYData) {
 		 if(gs.Month_End_Date__c >= tempDate
 			 && gs.Month_Start_Date__c <= tempDate) {
 						 return gs.FY_Month__c;
					}            
				 }
			return tempDate;
		}
    
    private static void showError(list<opportunity> newOppList,integer sizeFlag){
        for(opportunity temp :newOppList){
            if(sizeFlag == 0){
                temp.addError(System.Label.BP_Oppotuniry_Access_Error);
            }
        }
    }
    
    @InvocableMethod(label='Convert DateTime' description='Convert date time in for flow input')
    public static list<dateTime> convertDateTimeForFlow(list<string> inputData){
        list<dateTime> outputData = new list<dateTime>();
        for(string ss: inputData){
            dateTime temp =  BP_OrderitemTriggerHelper.convertDateTime(ss);
            outputData.add(temp);
        }
        return outputData;
    }
    
    //update countryisocode depends on the ohc market
    public static void assignCountryISOCode(List<Opportunity> newOppList) {
        for(Opportunity oppRec : newOppList) {
            if(oppRec.BP_Market__c != NULL && oppRec.BP_Is_OHC_Opportunity__c==true) {
                BP_OHC_Market__c ohcMarket = BP_OHC_Market__c.getInstance( oppRec.BP_Market__c);
                if(ohcMarket != NULL) {
                    //oppRec.CurrencyIsoCode = ohcMarket.BP_CurrencyIsoCode__c; 
                    //US-2705876:31-July-2023:Commented above line and added below if-else condition:START
                   oppRec.CurrencyIsoCode = ohcMarket.BP_CurrencyIsoCode__c; 
                    //US-2705876:31-July-2023:Commented above line and added below if-else condition:END                    
                } 
            }
            if(oppRec.BP_Account_Country__c=='CH' || oppRec.BP_Account_Country__c=='LI'){
                       oppRec.CurrencyIsoCode = 'CHF';  // added US3367078
                    }
            if(oppRec.BP_Account_Country__c=='CA'){        // added to get the CAD Currency for Canada
                        oppRec.CurrencyIsoCode = 'CAD';
                    }
             if(oppRec.BP_Account_Country__c=='AT'){        
                        oppRec.CurrencyIsoCode = 'EUR';
                    }
             if(oppRec.BP_Account_Country__c=='DE'){        
                        oppRec.CurrencyIsoCode = 'EUR';
                    }
             if(oppRec.BP_Account_Country__c=='GB'){        
                        oppRec.CurrencyIsoCode = 'GBP';
                    }
                         if(oppRec.BP_Account_Country__c=='NL'){        
                        oppRec.CurrencyIsoCode = 'EUR';
                    }
        }
    }
}