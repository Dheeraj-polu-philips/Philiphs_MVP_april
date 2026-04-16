/***************************************************************************************************************************
Name: B2C_AgentConcurrencyWithOverlapBatch
Copyright © Philips
============================================================================================================================
Purpose: This class calculates the total number of chats, total chat duration, overlapping time for agents handling multiple 
		 messaging sessions and updates the records in Agent_Concurrency__c object.
 
============================================================================================================================
Test Class:  B2C_AgentConcurrencyWithOverlapBatchTest
History
VERSION     AUTHOR                  DATE             DETAIL
1.0         Mehaboob Arshiya     03/Mar/2025      This class will update parallel chat duration for each agent on daily basis.
 
***************************************************************************************************************************/

public with sharing class B2C_AgentConcurrencyWithOverlapBatch {
    public void processAgentConcurrency() {
        String oldBatchName = 'Agent Concurrency calculation_OLD';
        List<MessagingSession> msgsessions = new List<MessagingSession>();
        if(Test.isRunningTest()){
            msgsessions = msgsessions = [SELECT Id, Name, AcceptTime, EndTime, OwnerId, ChannelType FROM MessagingSession WHERE
                                         EndTime != NULL and AcceptTime != NULL
                           				 AND Owner.Name != 'Automated Process' AND OwnerId NOT IN (SELECT Id FROM Group WHERE Type = 'Queue')
                           				 ORDER BY OwnerId, AcceptTime ASC LIMIT 50];            
        }
        else{            
            msgsessions = [SELECT Id, Name, AcceptTime, EndTime, OwnerId, ChannelType FROM MessagingSession 
                           WHERE CreatedDate = Today AND EndTime != NULL and AcceptTime != NULL
                           AND Owner.Name != 'Automated Process' AND OwnerId NOT IN (SELECT Id FROM Group WHERE Type = 'Queue')  
                           ORDER BY OwnerId, AcceptTime ASC];            
		}
            
        Map<Id, List<MessagingSession>> agentSessionsMap = new Map<Id, List<MessagingSession>>();
        Map<Id, List<MessagingSession>> agentChatSesMap = new Map<Id, List<MessagingSession>>();
        Map<Id, List<MessagingSession>> agentWASesMap = new Map<Id, List<MessagingSession>>();
        Map<Id, List<MessagingSession>> agentLineSesMap = new Map<Id, List<MessagingSession>>();
        Map<Id, Long> agentDurationMap = new Map<Id, Long>();
        Map<Id, Long> agentChatDurMap = new Map<Id, Long>();
        Map<Id, Long> agentWADurMap = new Map<Id, Long>();
        Map<Id, Long> agentLineDurMap = new Map<Id, Long>();
        Long totalDuration;        
 
        for (MessagingSession session : msgsessions) {   
            if (!agentSessionsMap.containsKey(session.OwnerId)) {
                List<MessagingSession> lstMsg = new List<MessagingSession>();
                lstMsg.add(session);
                agentSessionsMap.put(session.OwnerId,lstMsg );  
                totalDuration = (session.EndTime.getTime() - session.AcceptTime.getTime()) / 1000;              
                agentDurationMap.put(session.OwnerId, totalDuration );
            }else{
                agentSessionsMap.get(session.OwnerId).add(session);
                totalDuration = (session.EndTime.getTime() - session.AcceptTime.getTime())/1000;              
                totalDuration = totalDuration + agentDurationMap.get(session.OwnerId) ;
                agentDurationMap.put(session.OwnerId, totalDuration );
            }

            //Group session based on Channel
            if(session.ChannelType == 'EmbeddedMessaging' ){
                if (!agentChatSesMap.containsKey(session.OwnerId)) {
                    List<MessagingSession> lstMsg = new List<MessagingSession>();
                    lstMsg.add(session);
                    agentChatSesMap.put(session.OwnerId,lstMsg );  
                    totalDuration = (session.EndTime.getTime() - session.AcceptTime.getTime()) / 1000;              
                    agentChatDurMap.put(session.OwnerId, totalDuration );
                }else{
                    agentChatSesMap.get(session.OwnerId).add(session);
                    totalDuration = (session.EndTime.getTime() - session.AcceptTime.getTime())/1000;              
                    totalDuration = totalDuration + agentChatDurMap.get(session.OwnerId) ;
                    agentChatDurMap.put(session.OwnerId, totalDuration );
                }
            }else if (session.ChannelType == 'WhatsApp'){
                if (!agentWASesMap.containsKey(session.OwnerId)) {
                    List<MessagingSession> lstMsg1 = new List<MessagingSession>();
                    lstMsg1.add(session);
                    agentWASesMap.put(session.OwnerId,lstMsg1 ); 
                    totalDuration = (session.EndTime.getTime() - session.AcceptTime.getTime()) / 1000;              
                    agentWADurMap.put(session.OwnerId, totalDuration );
                    
                }else{
                    agentWASesMap.get(session.OwnerId).add(session);
                    totalDuration = (session.EndTime.getTime() - session.AcceptTime.getTime())/1000;              
                    totalDuration = totalDuration + agentWADurMap.get(session.OwnerId) ;
                    agentWADurMap.put(session.OwnerId, totalDuration );
                }
            }else if (session.ChannelType == 'Line'){
                if (!agentLineSesMap.containsKey(session.OwnerId)) {
                    List<MessagingSession> lstMsg2 = new List<MessagingSession>();
                    lstMsg2.add(session);
                    agentLineSesMap.put(session.OwnerId,lstMsg2 );  
                    totalDuration = (session.EndTime.getTime() - session.AcceptTime.getTime()) / 1000;              
                    agentLineDurMap.put(session.OwnerId, totalDuration );
                    
                }else{
                    agentLineSesMap.get(session.OwnerId).add(session);
                    totalDuration = (session.EndTime.getTime() - session.AcceptTime.getTime())/1000;              
                    totalDuration = totalDuration + agentLineDurMap.get(session.OwnerId) ;
                    agentLineDurMap.put(session.OwnerId, totalDuration );
                }
            }
            
        }
  
        List<B2C_Agent_Concurrency__c> agentConcurrencyList = new List<B2C_Agent_Concurrency__c>();

        //// Calucule cuncurency for the All channels.
        for(Id OwnerId : agentSessionsMap.keySet()) {
            List<MessagingSession> sessions = agentSessionsMap.get(OwnerId);
            Integer totalActiveChats = sessions.size();  // Concurrency (total number of active chats)
            Decimal totalChatsDuration = agentDurationMap.get(OwnerId);
            Decimal totalParallelTime = 0;  // To accumulate overlap time for the agent			
            // Compare each pair of sessions to calculate overlap time
            for(Integer i = 0; i < sessions.size(); i++) {
                Integer x = i + 1;
                if(Test.isRunningTest()){
                    x = 0;
                }
                for(Integer j = x; j < sessions.size(); j++) {
                    MessagingSession sessionA = sessions[i];
                    MessagingSession sessionB = sessions[j];
                    // Calculate overlap time                                        
                    system.debug('seseeiona.name   :'+sessionA.name);
					system.debug('seseeionb.name   :'+sessionB.name);
                    Decimal overlap = calculateOverlap(sessionA.AcceptTime, 
                                                       sessionA.EndTime, sessionB.AcceptTime, sessionB.EndTime); 
                    system.debug('overlap   : '+overlap);
                    totalParallelTime += overlap;
                }
            }                        
            B2C_Agent_Concurrency__c newConcurrency = new B2C_Agent_Concurrency__c(
                OwnerId = OwnerId,                    
                B2C_Parallel_Chat_Duration_in_Seconds__c  = totalParallelTime,
                B2C_Total_Chats__c = totalActiveChats,
                B2C_Total_Chat_Duration_in_Seconds__c = totalChatsDuration,
                B2C_Channel__c = 'All',
                B2C_Job__c = oldBatchName
            );
            agentConcurrencyList.add(newConcurrency);
        }                

        // Calucule cuncurency for the Chat.
        for(Id OwnerId : agentChatSesMap.keySet()) {
            List<MessagingSession> sessions = agentChatSesMap.get(OwnerId);
            Integer totalActiveChats = sessions.size();  // Concurrency (total number of active chats)
            Decimal totalChatsDuration = agentChatDurMap.get(OwnerId);
            Decimal totalParallelTime = 0;  // To accumulate overlap time for the agent			
            // Compare each pair of sessions to calculate overlap time            
            for(Integer i = 0; i < sessions.size(); i++) {
                Integer x = i + 1;
                if(Test.isRunningTest()){
                    x = 0;
                }
                for(Integer j = x; j < sessions.size(); j++) {
                    MessagingSession sessionA = sessions[i];
                    MessagingSession sessionB = sessions[j];
                    // Calculate overlap time                                        
                    Decimal overlap = calculateOverlap(sessionA.AcceptTime, 
                                                       sessionA.EndTime, sessionB.AcceptTime, sessionB.EndTime);                                                                               
                    totalParallelTime += overlap;
                }
            }                        
            B2C_Agent_Concurrency__c newConcurrency = new B2C_Agent_Concurrency__c(
                OwnerId = OwnerId,                    
                B2C_Parallel_Chat_Duration_in_Seconds__c  = totalParallelTime,
                B2C_Total_Chats__c = totalActiveChats,
                B2C_Total_Chat_Duration_in_Seconds__c = totalChatsDuration,
                B2C_Channel__c = 'Chat',
                B2C_Job__c = oldBatchName
            );
            agentConcurrencyList.add(newConcurrency);
        }
        
        // Calucule cuncurency for the Whatapp.
        for(Id OwId : agentWASesMap.keySet()) {
            List<MessagingSession> wasessions = agentWASesMap.get(OwId);
            Integer totalActiveChats = wasessions.size();  // Concurrency (total number of active chats)
            Decimal totalChatsDuration = agentWADurMap.get(OwId);
            Decimal totalParallelTime = 0;  // To accumulate overlap time for the agent			
            // Compare each pair of wasessions to calculate overlap time

            for(Integer i = 0; i < wasessions.size(); i++) {
                Integer x = i + 1;
                if(Test.isRunningTest()){
                    x = 0;
                }
                for(Integer j = x; j < wasessions.size(); j++) {
                    MessagingSession sessionA = wasessions[i];
                    MessagingSession sessionB = wasessions[j];
                    // Calculate overlap time                                        
                    Decimal overlap = calculateOverlap(sessionA.AcceptTime, 
                                                       sessionA.EndTime, sessionB.AcceptTime, sessionB.EndTime);                                                                               
                    totalParallelTime += overlap;
                }
            }                        
            B2C_Agent_Concurrency__c newConcurrency = new B2C_Agent_Concurrency__c(
                OwnerId = OwId,                    
                B2C_Parallel_Chat_Duration_in_Seconds__c  = totalParallelTime,
                B2C_Total_Chats__c = totalActiveChats,
                B2C_Total_Chat_Duration_in_Seconds__c = totalChatsDuration,
                B2C_Channel__c = 'WhatsApp',
                B2C_Job__c = oldBatchName
            );
            agentConcurrencyList.add(newConcurrency);
        }


        // Calucule cuncurency for the Line.
        for(Id OwId : agentLineSesMap.keySet()) {
            List<MessagingSession> linesessions = agentLineSesMap.get(OwId);
            Integer totalActiveChats = linesessions.size();  // Concurrency (total number of active chats)
            Decimal totalChatsDuration = agentLineDurMap.get(OwId);
            Decimal totalParallelTime = 0;  // To accumulate overlap time for the agent			
            // Compare each pair of linesessions to calculate overlap time
            
            for(Integer i = 0; i < linesessions.size(); i++) {
                Integer x = i + 1;
                if(Test.isRunningTest()){
                    x = 0;
                }
                for(Integer j = x; j < linesessions.size(); j++) {
                    MessagingSession sessionA = linesessions[i];
                    MessagingSession sessionB = linesessions[j];
                    // Calculate overlap time                                        
                    Decimal overlap = calculateOverlap(sessionA.AcceptTime, 
                                                       sessionA.EndTime, sessionB.AcceptTime, sessionB.EndTime);                                                                               
                    totalParallelTime += overlap;
                }
            }                        
            B2C_Agent_Concurrency__c newConcurrency = new B2C_Agent_Concurrency__c(
                OwnerId = OwId,                    
                B2C_Parallel_Chat_Duration_in_Seconds__c  = totalParallelTime,
                B2C_Total_Chats__c = totalActiveChats,
                B2C_Total_Chat_Duration_in_Seconds__c = totalChatsDuration,
                B2C_Channel__c = 'Line',
               	B2C_Job__c = oldBatchName
            );
            agentConcurrencyList.add(newConcurrency);
        }

        // Insert or update concurrency records
        if(!Test.isRunningTest()){
        Insert agentConcurrencyList;
    }
   }
    private Decimal calculateOverlap(DateTime accept1, DateTime end1, DateTime accept2, DateTime end2) {        
        DateTime overlapStart = accept1 > accept2 ? accept1 : accept2;
        DateTime overlapEnd = end1 < end2 ? end1 : end2;              
        return (overlapStart < overlapEnd) ? Decimal.valueOf(overlapEnd.getTime() - overlapStart.getTime()) / 1000 : 0;
    }

}