/*===================================================================================
* Class :           DA_B2C_OmniSLADashboardServer_VT
* Author :          Anustup Biswal
* Version :         1.0
* Description :     Class for Domestic Appliances OmniSLA Dashboard
* Created Date :    30-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update

 

==================================================================================*/
public class DA_B2C_OmniSLADashboardServer_VT {
    public String countryCode{get;set;}
    
    @AuraEnabled
    public static List<String> getWrapCareOnlineProactive(String countryCode){
        String wrapCare;
        String wrapOnline;
        String wrapProactive;
        List<String> listWrapCareOnlineProactive = new List<String>();
        // get Care values
        wrapCare = careButtonValues(countryCode);
        if (wrapCare != null || wrapCare != ''){
            listWrapCareOnlineProactive.add(wrapCare);
        }else{
            listWrapCareOnlineProactive.add('');
        }
        //get online values
        wrapOnline = onlineButtonValues(countryCode);
        if (wrapOnline != null || wrapOnline != ''){
            listWrapCareOnlineProactive.add(wrapOnline);
        }else{
            listWrapCareOnlineProactive.add('');
        }
        //get proactive values
        B2C_Country_Buttons_Mapping__mdt metadataResult = getCountryWiseDashboardSettings(countryCode);
        if(metadataResult.DA_Proactive_Button__c != null)
        {
            wrapProactive = proActiveButtonValues(countryCode);
        }
        else
        {
            wrapProactive = wrapCare;
        }
        if (wrapProactive != null || wrapProactive != ''){
            listWrapCareOnlineProactive.add(wrapProactive);
        }else{
            listWrapCareOnlineProactive.add('');
        }
        return listWrapCareOnlineProactive;
    }

    @AuraEnabled
    public static String getWrapCare(String countryCode){
        String wrapCare;
        wrapCare = careButtonValues(countryCode);
        return wrapCare;
    }
    @AuraEnabled
    public static String getWrapOnline(String countryCode){
        String wrapOnline;
        wrapOnline = onlineButtonValues(countryCode);
        return wrapOnline;
    }
    @AuraEnabled
    public static String getwrapProactive(String countryCode, String wrapCare){
        String wrapProactive;
        B2C_Country_Buttons_Mapping__mdt metadataResult = getCountryWiseDashboardSettings(countryCode);
        if(metadataResult.DA_Proactive_Button__c != null)
        {
            wrapProactive = proActiveButtonValues(countryCode);
        }
        else
        {
            wrapProactive = wrapCare;
        }
        return wrapProactive;
    }


    @AuraEnabled
    public static List<String> getCountries()
    {
        List<B2C_Country_Buttons_Mapping__mdt> lstCountries = [SELECT MasterLabel FROM B2C_Country_Buttons_Mapping__mdt order by MasterLabel asc];
       List<String> countryList = new List<String>();
        for(B2C_Country_Buttons_Mapping__mdt country : lstCountries){
            countryList.add(country.MasterLabel);
        }
        System.debug('countryList.size()='+countryList.size()+'countryList: '+countryList); 
        return countryList;
    }

    /**
@MethodName :       getCalculationsButton
@Description :   Method to fetch the formulas and data that needs to be displayed in Custom Dashboard
@ReturnType:        wrapperClass
**/    
    @AuraEnabled
    public static OmniDashboardWrapper getCalculationsButton(String ButtonName,Integer SLAThreshold, String wrapperList) {
        
        String buttonType;   
        
        Integer SLAThresholdInt = Integer.valueOf(SLAThreshold);
        
        List<String> buttonListMultipleLanguages = new List<String>();
        OmniDashboardWrapper returnwrapperClass = new  OmniDashboardWrapper ();
        System.debug('getCalculationsButton-ButtonName='+ButtonName);
        System.debug('getCalculationsButton-SLAThreshold='+SLAThreshold);
        if(ButtonName.contains(','))
            buttonListMultipleLanguages = ButtonName.split(',');
        else
            buttonListMultipleLanguages.add(ButtonName);
        
        
        List<GroupMember> recs = [SELECT UserOrGroupId FROM GroupMember where Group.Name in :buttonListMultipleLanguages];
        
        
        
        if(buttonListMultipleLanguages[0].startsWith(Label.DA_Care_Button))
        { buttonType = ' '+Label.DA_Care_Button;}
        else if(buttonListMultipleLanguages[0].startsWith(Label.DA_Proactive_Button))
        {
            buttonType = ' '+Label.DA_Proactive_Button; 
        }
        
        else
        { buttonType = ' '+Label.DA_Online_Button;}
        
        returnwrapperClass.LongestWaiting = getLongestWaiting(buttonListMultipleLanguages);
        returnwrapperClass.LongestWaitingDateTime = getLongestWaitingDateTime(buttonListMultipleLanguages);       
        system.debug('LongestWaitingDateTime: '+returnwrapperClass.LongestWaitingDateTime);
        returnwrapperClass.AvailableUsersCount = getAvailableUsersCount(buttonListMultipleLanguages,recs);       
        returnwrapperClass.LongestAvailable = getLongestAvailable(buttonListMultipleLanguages,recs);       
        returnwrapperClass.ButtonType = buttonType; 


        System.debug('getCalculationsButton wrapperList:'+wrapperList);
        wrapperList = wrapperList.removeStart('"');
        wrapperList = wrapperList.removeEnd('"');
        wrapperList = wrapperList.remove('\\');
        System.debug('getCalculationsButton CHANGED wrapperList:'+wrapperList);
        returnwrapperClass.wrapperList = (OmniDashboardWrapperOnline) System.JSON.deserialize(wrapperList, OmniDashboardWrapperOnline.class); 


        System.debug('returnwrapperClass: '+returnwrapperClass);
        return returnwrapperClass;
    }
    
    
    /**
@MethodName :    getLongestWaiting
@Description : Method to get the Longest waiting time from all the customers that are in waiting state
@ReturnType:     String
**/ 
    @AuraEnabled
    public static String getLongestWaiting(List<String> buttonListMultipleLanguages) 
    {
        
        DateTime currentTime = system.now();
        list<AggregateResult> reqDateTime = new list<AggregateResult>();    
        reqDateTime = [SELECT   Min(RequestTime) FROM LiveChatTranscript WHERE 
                       LiveChatButton.DeveloperName in :buttonListMultipleLanguages and CreatedDate = Today AND Status = :Label.Waiting];
        if(DateTime.valueOf(reqDateTime[0].get(Label.expr0))  != null)
        {
            DateTime str = DateTime.valueOf(reqDateTime[0].get(Label.expr0)) ;
            Long seconds = (currentTime.getTime() - str.getTime()) / 1000;
            String realTimeLongestWaitTime = DateTime.valueOf(seconds*1000).formatGMT('HH:mm:ss');
            return realTimeLongestWaitTime;
        }
        
        else
        {
            return Label.DefaultDateTime;
        }
    }
    
    @AuraEnabled
    public static DateTime getLongestWaitingDateTime(List<String> buttonListMultipleLanguages) 
    {
        
        //DateTime currentTime = system.now();
        list<AggregateResult> reqDateTime = new list<AggregateResult>();    
        reqDateTime = [SELECT   Min(RequestTime) FROM LiveChatTranscript WHERE 
                       LiveChatButton.DeveloperName in :buttonListMultipleLanguages and CreatedDate = Today AND Status = :Label.Waiting];
        system.debug('reqDateTime: '+reqDateTime);
        if(DateTime.valueOf(reqDateTime[0].get(Label.expr0))  != null)
        {
            DateTime returnDateTime = DateTime.valueOf(reqDateTime[0].get(Label.expr0)) ;
            //Long seconds = (currentTime.getTime() - str.getTime()) / 1000;
            //String realTimeLongestWaitTime = DateTime.valueOf(seconds*1000).formatGMT('HH:mm:ss');
            return returnDateTime;
        }
        
        else
        {
            return system.now();
        }
    }
    
    /**
@MethodName :  getAvailableUsersCount
@Description : Method to get the no of Available Agents for Customer Support.
@ReturnType:   Integer
**/ 
    @AuraEnabled
    public static Integer getAvailableUsersCount(List<String> buttonListMultipleLanguages,List<GroupMember> recs) {
        
        Set<Id> userIdSet = new Set<Id>();
        Set<Id> userIdSetCount = new Set<Id>();
        String status = Label.Available;
        
        
        for(GroupMember agentWorkRec : recs )
        {
            userIdSet.add(agentWorkRec.UserOrGroupId);
        }
        /*for(Id AvailableuserId : userIdSet)
        {
            for(UserServicePresence iduser : [Select  UserId from UserServicePresence where userId = :AvailableuserId and 
                                              createdDate = Today and ServicePresenceStatus.DeveloperName = :status 
                                              and statusEndDate = null and statusDuration = null])
            {
                userIdSetCount.add(iduser.userId);
            }
            
        }
        return userIdSetCount.size();
       */ 
        //Optimized for SOQL 101 error->Anustup : BUG 1569112
        integer c = [Select  count() from UserServicePresence where userId = :userIdSet and 
                                              createdDate = Today and ServicePresenceStatus.DeveloperName = :status 
                                              and statusEndDate = null and statusDuration = null];
        return c;
    } 
    
    /**
@MethodName :  getLongestAvailable
@Description : Method to get the Longest Available time of Agent from all available agents.
@ReturnType:   String
**/ 
    @AuraEnabled
    public static String getLongestAvailable(List<String> buttonListMultipleLanguages,List<GroupMember> recs) 
    { 
        
        Set<Id> userIdSet = new Set<Id>();
        String status = Label.Available;
        
        for(GroupMember agentWorkRec : recs )
        {
            userIdSet.add(agentWorkRec.UserOrGroupId);
        }
        
        DateTime currentTime = system.now();
        list<AggregateResult> availableTime = new list<AggregateResult>();  
        availableTime  = [Select Min(StatusStartDate) from UserServicePresence where  userId in :userIdSet and statusDuration = null and createdDate = Today and ServicePresenceStatus.DeveloperName = :status];
        if(availableTime[0].get(Label.expr0) != null)
        {
            DateTime str = DateTime.valueOf(availableTime[0].get(Label.expr0)) ;
            
            Long seconds = (currentTime.getTime() - str.getTime()) / 1000;
            
            String availableTimeactual =  DateTime.valueOf(Integer.valueOf(seconds)*1000).formatGMT('HH:mm:ss');
            return availableTimeactual;
        }
        else
        {
            return Label.DefaultDateTime;
        }
        
    }
    
    /**
@MethodName :       getCountryWiseDashboardSettings
@Description :     Method to fetch the Custom metadata records for B2C_Country_Buttons_Mapping__mdt 
@ReturnType:        B2C_Country_Buttons_Mapping__mdt
**/
    @AuraEnabled
    public static B2C_Country_Buttons_Mapping__mdt getCountryWiseDashboardSettings( String countryCode) {
        
        B2C_Country_Buttons_Mapping__mdt metadataResult;
        try{
            metadataResult =  [SELECT MasterLabel,DA_Care_Button__c,DA_Online_Button__c,DA_Proactive_Button__c,SLA_Threshold__c FROM 
                               B2C_Country_Buttons_Mapping__mdt WHERE MasterLabel=:countryCode];
            
        }
        Catch(Exception exe)
        {
            
        }
        
        return metadataResult;
        
    }
    /**
@MethodName :       careButtonValues
@Description :     Method to fetch the SLA,Waiting,Received,Abandoed% values for care button 
@ReturnType:        String
**/
    public  static String careButtonValues( String countryCode)
    {
        List<Id> allChatIds_Care = new List<Id>();
        List<Id> total_chats_inSLA_Care = new List<Id>();
        List<Id> total_chats_abandoned_Care = new List<Id>();
        List<Id> total_chats_waiting_Care = new List<Id>();
        List<Id> total_chats_missed_Care = new List<Id>();
        
        Decimal  SLAPercentCare = 0.00;
        Decimal  abandonedPercentCare = 0.00;
        OmniDashboardWrapperOnline returnwrapperClass = new OmniDashboardWrapperOnline();
        B2C_Country_Buttons_Mapping__mdt metadataResult = getCountryWiseDashboardSettings(countryCode);
        
        List<String> buttonListMultipleLanguages = new List<String>();
        if((metadataResult.DA_Care_Button__c).contains(','))
            buttonListMultipleLanguages = (metadataResult.DA_Care_Button__c).split(',');
        else
            buttonListMultipleLanguages.add(metadataResult.DA_Care_Button__c);
        for(LiveChatTranscript lct : [Select Id,in_SLA__c,status,Abandoned,LiveChatButton.DeveloperName from LiveChatTranscript  
                                      WHERE LiveChatButton.DeveloperName in :buttonListMultipleLanguages 
                                      and CreatedDate = Today] )
        {
            allChatIds_Care.add(lct.Id);
            if(lct.in_SLA__c == 1 && lct.status == Label.Completed)
            {
                total_chats_inSLA_Care.add(lct.Id);
            }
            if(lct.Abandoned <= metadataResult.SLA_Threshold__c )
            {
                total_chats_abandoned_Care.add(lct.Id);
            }
            if(lct.status == Label.Waiting)
            {
                total_chats_waiting_Care.add(lct.Id)   ;
            }
            if(lct.status ==  Label.Missed && lct.Abandoned > metadataResult.SLA_Threshold__c)
            {
                total_chats_missed_Care.add(lct.Id);
            }
        }
        integer chats_abandoned_care = total_chats_abandoned_Care.size();
        integer chats_inSLA_care = total_chats_inSLA_Care.size(); 
        integer chats_waiting_care = total_chats_waiting_Care.size();
        integer chats_missed_care = total_chats_missed_Care.size();
        integer total_chats_care = allChatIds_Care.size();
        
        if(total_chats_care != 0 && total_chats_care != chats_abandoned_care)
        {
            SLAPercentCare =  ((chats_inSLA_care*100)/(total_chats_care - chats_abandoned_care)) ;
            
            abandonedPercentCare =  ((chats_missed_care*100)/total_chats_care) ;
        }
        System.debug('chats_abandoned_care'+chats_abandoned_care);
        System.debug('chats_inSLA_care'+chats_inSLA_care);
        System.debug('chats_waiting_care'+chats_waiting_care);
        System.debug('chats_missed_care'+chats_missed_care);
        System.debug('total_chats_care'+total_chats_care);
        System.debug('SLAPercentCare'+SLAPercentCare);
        System.debug('abandonedPercentCare'+abandonedPercentCare);
        
        returnwrapperClass.SLAPercent = SLAPercentCare.setScale(2);
        returnwrapperClass.WaitingCount = chats_waiting_care;        
        
        returnwrapperClass.CountOfReceivedChats = total_chats_care;       
        returnwrapperClass.AbandonedPercent = abandonedPercentCare.setScale(2);
        String returnval =  JSON.serialize(returnwrapperClass);
        
        return returnval;
        
    }
    /**
@MethodName :       onlineButtonValues
@Description :     Method to fetch the SLA,Waiting,Received,Abandoed% values for online button 
@ReturnType:        String
**/
    
    public static String onlineButtonValues( String countryCode)
    {
        List<Id> allChatIds_Online= new List<Id>();
        List<Id> total_chats_inSLA_Online = new List<Id>();
        List<Id> total_chats_abandoned_Online = new List<Id>();
        List<Id> total_chats_waiting_Online = new List<Id>();
        List<Id> total_chats_missed_Online = new List<Id>();
        Decimal  SLAPercentOnline = 0.00;
        Decimal  abandonedPercentOnline = 0.00;
        
        OmniDashboardWrapperOnline returnwrapperClass = new OmniDashboardWrapperOnline();
        B2C_Country_Buttons_Mapping__mdt metadataResult = getCountryWiseDashboardSettings(countryCode);
        
        List<String> buttonListMultipleLanguages = new List<String>();
        if((metadataResult.DA_Online_Button__c).contains(','))
            buttonListMultipleLanguages = (metadataResult.DA_Online_Button__c).split(',');
        else
            buttonListMultipleLanguages.add(metadataResult.DA_Online_Button__c);
        for(LiveChatTranscript lct : [Select Id,in_SLA__c,status,Abandoned,LiveChatButton.DeveloperName from LiveChatTranscript  
                                      WHERE LiveChatButton.DeveloperName in :buttonListMultipleLanguages 
                                      and CreatedDate = Today] )
        {
            allChatIds_Online.add(lct.Id);
            if(lct.in_SLA__c == 1 && lct.status == Label.Completed)
            {
                total_chats_inSLA_Online.add(lct.Id);
            }
            if(lct.Abandoned <= metadataResult.SLA_Threshold__c )
            {
                total_chats_abandoned_Online.add(lct.Id);
            }
            if(lct.status == Label.Waiting)
            {
                total_chats_waiting_Online.add(lct.Id)   ;
            }
            if(lct.status ==  Label.Missed && lct.Abandoned > metadataResult.SLA_Threshold__c)
            {
                total_chats_missed_Online.add(lct.Id);
            }
        }
        integer chats_abandoned_Online = total_chats_abandoned_Online.size();
        integer chats_inSLA_Online = total_chats_inSLA_Online.size(); 
        integer chats_waiting_Online = total_chats_waiting_Online.size();
        integer chats_missed_Online = total_chats_missed_Online.size();
        integer total_chats_Online = allChatIds_Online.size();
        
        if(total_chats_Online != 0 && total_chats_Online != chats_abandoned_Online  )
        {
            SLAPercentOnline =  ((chats_inSLA_Online*100)/(total_chats_Online - chats_abandoned_Online)) ;
            
            abandonedPercentOnline =  ((chats_missed_Online*100)/total_chats_Online) ;
        }
        System.debug('chats_abandoned_Online'+chats_abandoned_Online);
        System.debug('chats_inSLA_Online'+chats_inSLA_Online);
        System.debug('chats_waiting_Online'+chats_waiting_Online);
        System.debug('chats_missed_Online'+chats_missed_Online);
        System.debug('total_chats_Online'+total_chats_Online);
        System.debug('SLAPercentOnline'+SLAPercentOnline);
        System.debug('abandonedPercentOnline'+abandonedPercentOnline);
        returnwrapperClass.SLAPercent = SLAPercentOnline.setScale(2);
        returnwrapperClass.WaitingCount = chats_waiting_Online;        
        
        returnwrapperClass.CountOfReceivedChats = total_chats_Online;       
        returnwrapperClass.AbandonedPercent = abandonedPercentOnline.setScale(2);
        String returnval =  JSON.serialize(returnwrapperClass);
        
        return returnval;
        
        
    }
    
    /**
@MethodName :       proActiveButtonValues
@Description :     Method to fetch the SLA,Waiting,Received,Abandoed% values for proactive button 
@ReturnType:        String
**/
    public static String proActiveButtonValues( String countryCode)
    {
        List<Id> allChatIds_Proactive = new List<Id>();
        List<Id> total_chats_inSLA_Proactive = new List<Id>();
        List<Id> total_chats_abandoned_Proactive = new List<Id>();
        List<Id> total_chats_waiting_Proactive = new List<Id>();
        List<Id> total_chats_missed_Proactive = new List<Id>();
        
        Decimal  SLAPercentProactive = 0.00;
        Decimal  abandonedPercentProactive = 0.00;
        OmniDashboardWrapperOnline returnwrapperClass = new OmniDashboardWrapperOnline();
        B2C_Country_Buttons_Mapping__mdt metadataResult = getCountryWiseDashboardSettings(countryCode);
        
        List<String> buttonListMultipleLanguages = new List<String>();
        if((metadataResult.DA_Proactive_Button__c).contains(','))
            buttonListMultipleLanguages = (metadataResult.DA_Proactive_Button__c).split(',');
        else
            buttonListMultipleLanguages.add(metadataResult.DA_Proactive_Button__c);
        for(LiveChatTranscript lct : [Select Id,in_SLA__c,status,Abandoned,LiveChatButton.DeveloperName from LiveChatTranscript  
                                      WHERE LiveChatButton.DeveloperName in :buttonListMultipleLanguages 
                                      and CreatedDate = Today] )
        {
            allChatIds_Proactive.add(lct.Id);
            if(lct.in_SLA__c == 1 && lct.status == Label.Completed)
            {
                total_chats_inSLA_Proactive.add(lct.Id);
            }
            if(lct.Abandoned <= metadataResult.SLA_Threshold__c )
            {
                total_chats_abandoned_Proactive.add(lct.Id);
            }
            if(lct.status == Label.Waiting)
            {
                total_chats_waiting_Proactive.add(lct.Id)   ;
            }
            if(lct.status ==  Label.Missed && lct.Abandoned > metadataResult.SLA_Threshold__c)
            {
                total_chats_missed_Proactive.add(lct.Id);
            }
        }
        integer chats_abandoned_Proactive = total_chats_abandoned_Proactive.size();
        integer chats_inSLA_Proactive = total_chats_inSLA_Proactive.size(); 
        integer chats_waiting_Proactive = total_chats_waiting_Proactive.size();
        integer chats_missed_Proactive = total_chats_missed_Proactive.size();
        integer total_chats_Proactive = allChatIds_Proactive.size();
        
        if(total_chats_Proactive != 0 && total_chats_Proactive != chats_abandoned_Proactive)
        {
            SLAPercentProactive =  ((chats_inSLA_Proactive*100)/(total_chats_Proactive - chats_abandoned_Proactive)) ;
            
            abandonedPercentProactive =  ((chats_missed_Proactive*100)/total_chats_Proactive) ;
        }
        returnwrapperClass.SLAPercent = SLAPercentProactive.setScale(2);
        returnwrapperClass.WaitingCount = chats_waiting_Proactive;        
        
        returnwrapperClass.CountOfReceivedChats = total_chats_Proactive;       
        returnwrapperClass.AbandonedPercent = abandonedPercentProactive.setScale(2);
        String returnval =  JSON.serialize(returnwrapperClass);
        
        return returnval;
        
    }
    /**
@MethodName :       refresh
@Description :     Method to refresh the VF Page
@ReturnType:        Void
**/
    public  void refresh() {
        String countryCode = Apexpages.currentPage().getParameters().get('countryCode');
        B2C_Country_Buttons_Mapping__mdt metadataResult = getCountryWiseDashboardSettings(countryCode);
        onlineButtonValues(countryCode);
        careButtonValues(countryCode);
        if(metadataResult.DA_Proactive_Button__c != null)
        {
            proActiveButtonValues(countryCode);
        }
        
    }
    
    
    
    /**
@ClassName :  OmniDashboardWrapper
@Description : Wrapper Class for SLA Dashboard
**/
    public class OmniDashboardWrapper{
        
        @AuraEnabled public String LongestWaiting{get;set;}
        @AuraEnabled public DateTime LongestWaitingDateTime{get;set;}
        
        @AuraEnabled public Integer AvailableUsersCount{get;set;}        
        @AuraEnabled public String LongestAvailable{get;set;}        
        @AuraEnabled public String ButtonType{get;set;}
        @AuraEnabled public OmniDashboardWrapperOnline wrapperList{get;set;}
        
    }
    /**
@ClassName :  OmniDashboardWrapperOnline
@Description : Wrapper Class for SLA Dashboard
**/
    public class OmniDashboardWrapperOnline{
        @AuraEnabled  public Double SLAPercent{get;set;}       
        @AuraEnabled   public Integer WaitingCount{get;set;}      
        
        @AuraEnabled  public Integer CountOfReceivedChats{get;set;}        
        @AuraEnabled  public Double AbandonedPercent{get;set;}        
        
    }
    
    
    @AuraEnabled
    public static OmniDashboardWrapperOnline getinWrapperForm( String wrapperList) {
        System.debug('OmniDashboardWrapperOnline.getinWrapperForm wrapperList:'+wrapperList);
        wrapperList = wrapperList.removeStart('"');
        wrapperList = wrapperList.removeEnd('"');
        wrapperList = wrapperList.remove('\\');
        System.debug('OmniDashboardWrapperOnline.getinWrapperForm CHANGED wrapperList:'+wrapperList);
        return (OmniDashboardWrapperOnline) System.JSON.deserialize(wrapperList, OmniDashboardWrapperOnline.class); 
    }
    
    
}