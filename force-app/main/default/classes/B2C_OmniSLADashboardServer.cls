/**
@Classname :       B2C_OmniSLADashboardServer
@Description :     This class is used to fetch the formulas and data that needs to be displayed in Custom Dashboard. 
@author:           Rohit Middha
**/
public class B2C_OmniSLADashboardServer {
    public String countryCode{get;set;}
    public String wrapOnline {get; set;}
    public String wrapCare {get; set;}
    public String wrapProactive {get; set;}
    //constructor
    public B2C_OmniSLADashboardServer(){
        String countryCode = Apexpages.currentPage().getParameters().get('countryCode');
        B2C_Country_Buttons_Mapping__mdt metadataResult = getCountryWiseDashboardSettings(countryCode);
        wrapOnline = onlineButtonValues(countryCode);
        wrapCare = careButtonValues(countryCode);
        if(metadataResult.Proactive_Button__c != null)
        {
            wrapProactive = proActiveButtonValues(countryCode);
        }
        else
        {
            wrapProactive = wrapCare;
        }
    }  
    
    /**
@MethodName :       getCalculationsButton
@Description :   Method to fetch the formulas and data that needs to be displayed in Custom Dashboard
@ReturnType:        wrapperClass
**/    
    @AuraEnabled
    public static OmniDashboardWrapper getCalculationsButton(String ButtonName,Integer SLAThreshold) {
        
        String buttonType;   
        
        Integer SLAThresholdInt = Integer.valueOf(SLAThreshold);
        
        List<String> buttonListMultipleLanguages = new List<String>();
        OmniDashboardWrapper returnwrapperClass = new  OmniDashboardWrapper ();
        if(ButtonName.contains(','))
            buttonListMultipleLanguages = ButtonName.split(',');
        else
            buttonListMultipleLanguages.add(ButtonName);
        
        
        List<GroupMember> recs = [SELECT UserOrGroupId FROM GroupMember where Group.Name in :buttonListMultipleLanguages];
        
        
        
        if(buttonListMultipleLanguages[0].startsWith(Label.Care_Button))
        { buttonType = ' '+Label.Care_Button;}
        else if(buttonListMultipleLanguages[0].startsWith(Label.Proactive_Button))
        {
            buttonType = ' '+Label.Proactive_Button;
        }
        else
        { buttonType = ' '+Label.Online_Button;}
        
        returnwrapperClass.LongestWaiting = getLongestWaiting(buttonListMultipleLanguages);       
        
        returnwrapperClass.AvailableUsersCount = getAvailableUsersCount(buttonListMultipleLanguages,recs);       
        returnwrapperClass.LongestAvailable = getLongestAvailable(buttonListMultipleLanguages,recs);       
        returnwrapperClass.ButtonType = buttonType; 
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
            
        }*/
        for(UserServicePresence iduser : [Select  UserId from UserServicePresence where userId IN: userIdSet and 
                                              createdDate = Today and ServicePresenceStatus.DeveloperName = :status 
                                              and statusEndDate = null and statusDuration = null])
            {
                userIdSetCount.add(iduser.userId);
            }
        return userIdSetCount.size();
        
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
            metadataResult =  [SELECT MasterLabel,Care_Button__c,Online_Button__c,Proactive_Button__c,SLA_Threshold__c FROM 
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
    public  String careButtonValues( String countryCode)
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
        if((metadataResult.Care_Button__c).contains(','))
            buttonListMultipleLanguages = (metadataResult.Care_Button__c).split(',');
        else
            buttonListMultipleLanguages.add(metadataResult.Care_Button__c);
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
    public  String onlineButtonValues( String countryCode)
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
        if((metadataResult.Online_Button__c).contains(','))
            buttonListMultipleLanguages = (metadataResult.Online_Button__c).split(',');
        else
            buttonListMultipleLanguages.add(metadataResult.Online_Button__c);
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
    public  String proActiveButtonValues( String countryCode)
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
        if((metadataResult.Proactive_Button__c).contains(','))
            buttonListMultipleLanguages = (metadataResult.Proactive_Button__c).split(',');
        else
            buttonListMultipleLanguages.add(metadataResult.Proactive_Button__c);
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
        if(metadataResult.Proactive_Button__c != null)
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
        
        
        @AuraEnabled public Integer AvailableUsersCount{get;set;}        
        @AuraEnabled public String LongestAvailable{get;set;}        
        @AuraEnabled public String ButtonType{get;set;}
        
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
        return (OmniDashboardWrapperOnline) System.JSON.deserialize(wrapperList, OmniDashboardWrapperOnline.class); 
    }
    
    
}