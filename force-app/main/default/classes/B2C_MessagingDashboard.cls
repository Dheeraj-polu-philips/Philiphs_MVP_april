/***************************************************************************************************************************
Name: B2C_MessagingDashboard
Copyright © Philips
============================================================================================================================
Purpose: This class is used to display Messaging session dashboard data
============================================================================================================================
Test Class:  B2C_MessagingDashboardTest
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula	     28/Jan/2025      This class is used to display Messaging session dashboard data
@Modified       08/07/2025 -  Shanvi Kayal  - SOQL in negative expressions fix.(US-3775402) 
***************************************************************************************************************************/

public without sharing class B2C_MessagingDashboard {
    
/**
@Description: Method to B2C_Messaging_Dashboard_Country_Setup__mdt
@Param :  countryCode
@return : List<B2C_Messaging_Dashboard_Country_Setup__mdt>
@Author : Nithin Vemula
**/ 
	@AuraEnabled(Cacheable=true)
    public static List<B2C_Messaging_Dashboard_Country_Setup__mdt> getMesDashboardRec(String countryCode)
    {
       List<B2C_Messaging_Dashboard_Country_Setup__mdt>  mdt = [SELECT MasterLabel, Channel_Type__c, Country_Code__c, Active__c, B2C_Channel_Name__c, Banner_Name__c, Sequence__c 
        FROM B2C_Messaging_Dashboard_Country_Setup__mdt WHERE Country_Code__c =:countryCode AND Active__c = true ORDER BY Sequence__c];
        if(!mdt.isEmpty()){
            return mdt;
        }
        else
        return null;
    }

//Used
	@AuraEnabled
    public static MessagingDashboardWrapper getMessagingSessionData(String channelType, String channelName, String countryCode){

        MessagingDashboardWrapper md = new MessagingDashboardWrapper();
        
        if(channelType != null && channelName!=null){
             md = getchannelData(channelType, channelName, countryCode);
        }
        if(md!=null){
            return md;
        }
        else 
           return null;
    }
    
      /**
@MethodName :  getqueue members
@Description : Method to get the queue members.
@ReturnType:   List<id>
**/ 
    @AuraEnabled
    public static MessagingDashboardWrapper getchannelData(String channelType, String channelName, string countryCode){
        List<Id> allCareChats = new List<Id>();
        List<Id> totalSLAChatsCare = new List<Id>();
        List<Id> totalSLAChatsOnline = new List<Id>();
        List<Id> allOnlineChats = new List<Id>();
        List<Id> totalWaitingCare = new List<Id>();
        List<Id> totalWaitingOnline = new List<Id>();
        List<Id> allChatIds = new List<Id>();
        Decimal  slaPercentCare = 100.00;
        Decimal  slaPercentOnline = 100.00;
        Boolean careValue=false;
        Boolean onlineValue = false;
        String onlineShop = 'onlineshop';
        String care = 'care';
        MessagingDashboardWrapper msWrapper = new MessagingDashboardWrapper();
        msWrapper.channelType = channelType;
        msWrapper.careSLAPercent = slaPercentCare;
        msWrapper.onlineSLAPercent = slaPercentOnline;
        msWrapper.careValue = careValue;
        msWrapper.onlineValue = onlineValue;
        
        List<B2C_MIAW_Setting__mdt>  miawMdt = [SELECT MasterLabel, Queue_Id__c, Country__c ,Domain__c ,Queue__c, Channel_Name__c, Channel_Type__c FROM B2C_MIAW_Setting__mdt 
            WHERE country__c =:countryCode.toLowerCase() AND Channel_Type__c =:channelType];
            
          if(!miawMdt.isEmpty()){
            
    		Set<Id> queueNames = new Set<Id>();
            Set<String> domainNames = new Set<String>();
    		for (B2C_MIAW_Setting__mdt md : miawMdt) {
        		queueNames.add(md.Queue_Id__c);
                domainNames.add(md.Domain__c);
    		}
              
              // Query all GroupMembers for the collected queue names
              List<GroupMember> allGroupMembers = [
                  SELECT UserOrGroupId, Group.Name, GroupId 
                  FROM GroupMember 
                  WHERE GroupId IN :queueNames
              ];
              
              Set<Id> publicGroupIds = new Set<Id>();
              Map<Id, List<GroupMember>> groupMembersByQueue = new Map<Id, List<GroupMember>>();
              
              // Organize initial GroupMembers and identify public groups
              for (GroupMember gm : allGroupMembers) {
                  if (!groupMembersByQueue.containsKey(gm.GroupId)) {
                      groupMembersByQueue.put(gm.GroupId, new List<GroupMember>());
                  }
                  groupMembersByQueue.get(gm.GroupId).add(gm);
                  
                  // Identify public groups
                  if (String.valueOf(gm.UserOrGroupId).startsWith('00G')) {
                      publicGroupIds.add(gm.UserOrGroupId);
                  }
              }
              
              // Query members of public groups
              List<GroupMember> publicGroupMembers = new List<GroupMember>();
              if (!publicGroupIds.isEmpty()) {
                  publicGroupMembers = [
                      SELECT UserOrGroupId, GroupId 
                      FROM GroupMember 
                      WHERE GroupId IN :publicGroupIds
                  ];
              }
              
              Map<Id, List<GroupMember>> publicGroupIdToMembers = new Map<Id, List<GroupMember>>();
              for (GroupMember pgm : publicGroupMembers) {
                  if (!publicGroupIdToMembers.containsKey(pgm.GroupId)) {
                      publicGroupIdToMembers.put(pgm.GroupId, new List<GroupMember>());
                  }
                  publicGroupIdToMembers.get(pgm.GroupId).add(pgm);
              }
              
              
              for (GroupMember gm : allGroupMembers) {
                  if (String.valueOf(gm.UserOrGroupId).startsWith('00G')) {
                      List<GroupMember> pgMembers = publicGroupIdToMembers.get(gm.UserOrGroupId);
                      if (pgMembers != null) {
                          groupMembersByQueue.get(gm.GroupId).addAll(pgMembers);
                      }
                  }
              }
            
            // Process each miawMdt record
    		for (B2C_MIAW_Setting__mdt md : miawMdt) {
                if(md.Channel_Type__c == 'EmbeddedMessaging'){
                   
                    if (md.Domain__c == 'care') {
                        careValue= true;
                        msWrapper.careValue = careValue;
                        List<GroupMember> recs = groupMembersByQueue.get(md.Queue_Id__c);
                        msWrapper.availableUsersCountCare = getAvailableUsersCount(recs);
                        msWrapper.longestAvailableCare = getLongestAvailable(recs);
                        msWrapper.longestWaitingCare = getLongestWaiting(channelName, care, countryCode);
                    } else if (md.Domain__c == 'onlineshop') {
                        onlineValue=true;
                        msWrapper.onlineValue = onlineValue;
                        List<GroupMember> recs = groupMembersByQueue.get(md.Queue_Id__c);
                        msWrapper.availableUsersCountOS = getAvailableUsersCount(recs);
                        msWrapper.longestAvailableOnline = getLongestAvailable(recs);
                        msWrapper.longestWaitingOnline = getLongestWaiting(channelName, onlineShop, countryCode);
                    } 
                }else{
                    List<GroupMember> recs = groupMembersByQueue.get(md.Queue_Id__c);
                    careValue= true;
                    onlineValue=true;
                    msWrapper.careValue = careValue;
                    msWrapper.onlineValue = onlineValue;
                    msWrapper.availableUsersCountCare = getAvailableUsersCount(recs);
                    msWrapper.availableUsersCountOS = msWrapper.availableUsersCountCare;
                    msWrapper.longestAvailableOnline = getLongestAvailable(recs);
                    msWrapper.longestAvailableCare = msWrapper.longestAvailableOnline;
                    msWrapper.longestWaitingOnline = getLongestWaiting(channelName,null, countryCode);
                    msWrapper.longestWaitingCare = msWrapper.longestWaitingOnline;
                }
        		
   			}
			          
        }
        
        String query = 'SELECT Id, In_SLA__c, Status, Case.Case_Domain__c, ChannelName, ProductType__c, CreatedDate  FROM MessagingSession WHERE Owner.Name !=\'Automated Process\' AND ';
        query+= 'OwnerId NOT IN (SELECT Id FROM Group WHERE Type = \'Queue\' ) AND ChannelName =: channelName AND ChannelType =:channelType AND Country__c =:countryCode AND ';
        query+='CreatedDate = Today AND ';

        if(channelType == 'EmbeddedMessaging' && careValue && onlineValue){
            query+= '(ProductType__c =:care OR ProductType__c =:onlineShop)';
        }
        else if(channelType == 'EmbeddedMessaging' && careValue){
            query+= 'ProductType__c =:care';
        }
        else if(channelType == 'EmbeddedMessaging' && onlineValue){
            query+= 'ProductType__c =:onlineShop';
        }
        else{
            query+= 'ProductType__c = null';
        }
        
        List<MessagingSession> msList = Database.query(query);
        for(MessagingSession ms : msList){
            allChatIds.add(ms.Id);
            if(careValue && ms.ProductType__c == care){
               allCareChats.add(ms.Id);
               if(ms.In_SLA__c == 1 && ms.status != 'Waiting')
            	{
                	totalSLAChatsCare.add(ms.Id);
            	}
            	if(ms.status == 'Waiting')
            	{
                	totalWaitingCare.add(ms.Id);
            	}  
            }
            
            else if(onlineValue && ms.ProductType__c == onlineShop){
              allOnlineChats.add(ms.Id); 
              
                if(ms.In_SLA__c == 1 && ms.status != 'Waiting')
            	{
                	totalSLAChatsOnline.add(ms.Id);
            	}
            	if(ms.status == 'Waiting')
            	{
                	totalWaitingOnline.add(ms.Id);
            	} 
            }
            else{
                //line & whatsapp
                allCareChats.add(ms.Id);
                allOnlineChats.add(ms.Id); 
                if(ms.In_SLA__c == 1 && ms.status != 'Waiting')
            	{
                	totalSLAChatsOnline.add(ms.Id);
                    totalSLAChatsCare.add(ms.Id);
            	}
            	if(ms.status == 'Waiting')
            	{
                	totalWaitingOnline.add(ms.Id);
                    totalWaitingCare.add(ms.Id);
            	} 
            }
        }        
        integer chats_inSLA_care = totalSLAChatsCare.size(); 
        integer chats_waiting_care = totalWaitingCare.size();
        integer chats_inSLA_online = totalSLAChatsOnline.size(); 
        integer chats_waiting_online = totalWaitingOnline.size();
        integer total_chats_care = allCareChats.size();
        integer total_chats_online = allOnlineChats.size();
        
        msWrapper.careWaitingCount = chats_waiting_care;
        msWrapper.onlineWaitingCount = chats_waiting_online;
        msWrapper.totalCountOfCareChats = total_chats_care;
        msWrapper.totalCountOfOnlineChats = total_chats_online;
        
        if(total_chats_care != 0){
            SLAPercentCare = ((Decimal)chats_inSLA_care / (Decimal)total_chats_care) * 100;
            msWrapper.careSLAPercent = SLAPercentCare.setScale(0);
        }
        if(total_chats_online !=0){
            SLAPercentOnline = ((Decimal)chats_inSLA_online/(Decimal)total_chats_online)*100;
            msWrapper.onlineSLAPercent = SLAPercentOnline.setScale(0);
        }

        return msWrapper;
        
    }
    
      /**
@MethodName :    getLongestWaiting
@Description : Method to get the Longest waiting time from all the customers that are in waiting state
@ReturnType:     String
**/ 
    @AuraEnabled
    public static String getLongestWaiting(String channelName, String domain, String countryCode) 
    {
        
        DateTime currentTime = system.now();
        String timeValue = Label.DefaultDateTime;
        list<AggregateResult> reqDateTime = new list<AggregateResult>(); 
        // Optimized SOQL by filtering directly on Owner.Name instead of using subquery on User for better readability and performance- (Shanvi)-US3775402
        List<MessagingSession> msList = [SELECT Id, OwnerId from MessagingSession where ChannelName = :channelName And 
                                         Country__c =: countryCode AND CreatedDate = TODAY AND Status = 'Waiting' AND ProductType__c =:domain AND
                                         OwnerId NOT IN (SELECT Id FROM User WHERE Name = 'Automated Process') AND OwnerId NOT IN (SELECT Id FROM Group WHERE Type = 'Queue')  order by StartTime 
                                         limit 1];
        
        if(!msList.isEmpty()){
            reqDateTime =  [select Min(CloseDateTime) from AgentWork where WorkItemId =: msList[0].Id AND BotId !=null ];
            
            if(DateTime.valueOf(reqDateTime[0].get(Label.expr0))  != null)
            {
                DateTime str = DateTime.valueOf(reqDateTime[0].get(Label.expr0)) ;
                Long seconds = (currentTime.getTime() - str.getTime()) / 1000;
                String realTimeLongestWaitTime = DateTime.valueOf(seconds*1000).formatGMT('HH:mm:ss');
                timeValue = realTimeLongestWaitTime;
            }
        }
        else
        {
            timeValue = Label.DefaultDateTime;
        }
        
        return timeValue;
        
    }
    
      /**
@MethodName :  getAvailableUsersCount
@Description : Method to get the no of Available Agents for Customer Support.
@ReturnType:   Integer
**/ 
    @AuraEnabled
    public static Integer getAvailableUsersCount(List<GroupMember> recs) {
        
        Set<Id> userIdSet = new Set<Id>();
        List<String> statusList = new List<String>();
        for(String st:Label.B2C_MessagingDashboard_Statuses.split(',')){
            statusList.add(st.trim());
        }
        
        for(GroupMember agentWorkRec : recs )
        {
            userIdSet.add(agentWorkRec.UserOrGroupId);
        }
      
        integer c = [Select  count() from UserServicePresence where userId IN : userIdSet and 
                                              createdDate = Today and ServicePresenceStatus.DeveloperName IN :statusList 
                                              and statusEndDate = null and statusDuration = null];
        return c;
    } 
    
       /**
@MethodName :  getLongestAvailable
@Description : Method to get the Longest Available time of Agent from all available agents.
@ReturnType:   String
**/ 
    @AuraEnabled
    public static String getLongestAvailable(List<GroupMember> recs) 
    { 
        
        Set<Id> userIdSet = new Set<Id>();
        List<String> statusList = new List<String>();
        for(String st:Label.B2C_MessagingDashboard_Statuses.split(',')){
            statusList.add(st.trim());
        }
        
        for(GroupMember agentWorkRec : recs )
        {
            userIdSet.add(agentWorkRec.UserOrGroupId);
        }
        
        DateTime currentTime = system.now();
        list<AggregateResult> availableTime = new list<AggregateResult>();  
        availableTime  = [Select Min(StatusStartDate) from UserServicePresence where  userId in :userIdSet and statusDuration = null and ServicePresenceStatus.DeveloperName IN :statusList];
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
@ClassName :  OmniDashboardWrapperOnline
@Description : Wrapper Class for SLA Dashboard
**/
    public class MessagingDashboardWrapper{
        @AuraEnabled public Double careSLAPercent{get;set;} 
        @AuraEnabled public Double onlineSLAPercent{get;set;}
        @AuraEnabled public Integer careWaitingCount{get;set;} 
        @AuraEnabled public Integer onlineWaitingCount{get;set;} 
        @AuraEnabled public Integer totalCountOfCareChats{get;set;}
        @AuraEnabled public Integer totalCountOfOnlineChats{get;set;}
        @AuraEnabled public Integer availableUsersCountCare{get;set;} 
        @AuraEnabled public Integer availableUsersCountOS{get;set;} 
        @AuraEnabled public String longestAvailableCare{get;set;} 
        @AuraEnabled public String longestWaitingCare{get;set;}
        @AuraEnabled public String longestAvailableOnline{get;set;} 
        @AuraEnabled public String longestWaitingOnline{get;set;}
        @AuraEnabled public String channelType{get;set;}
       	@AuraEnabled public Boolean careValue{get;set;}
        @AuraEnabled public Boolean onlineValue{get;set;}
    }
    
    

}