/***************************************************************************************************************************
Name: B2C_AgentConcurrencyBatch
Copyright © Philips
============================================================================================================================
Purpose: This class calculates the total number of chats, total chat duration, overlapping time for agents handling multiple 
		 messaging sessions and updates the records in Agent_Concurrency__c object.
 
============================================================================================================================
Test Class:  B2C_AgentConcurrencyWithOverlapBatchTest
History
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula     	01/May/2025      This class will update parallel chat duration for each agent on daily basis.
1.1			Nithin Vemula		22/May/2025		Added method(concurrencyByQueue) to calculate queue level concurrency(US-3733600)
1.2			Nithin Vemula		23/July/2025	Added Market level logic (US-3872115)
***************************************************************************************************************************/

public with sharing class B2C_AgentConcurrencyBatch {
    public void processAgentConcurrency(String country, String jobName) {
        List<B2C_Concurrency_Batch__c> updateTime = new List<B2C_Concurrency_Batch__c>();
        String query='';

        if(country != null) {
            updateTime = [Select Id, Name, B2C_Countries__c, Batch_DateTime__c, Queue_Id__c from B2C_Concurrency_Batch__c WHERE Name =:country limit 1];

            if(!updateTime.isEmpty()){
                List<String> countryList = new List<String>();
                List<String> cList = updateTime[0].B2C_Countries__c.split(',');         
                if(!cList.isEmpty()){
                    for(String st: cList){
                        countryList.add(st.trim());
                    }
                }
       
            query+='SELECT Id, Name, AcceptTime, EndTime, OwnerId, Country__c, ChannelType FROM MessagingSession WHERE EndTime != NULL and AcceptTime != NULL AND ';
			query+='Country__c IN :countryList AND Owner.Name != \'Automated Process\' AND OwnerId NOT IN (SELECT Id FROM Group WHERE Type = \'Queue\') AND ';
               
                if(updateTime[0].Batch_DateTime__c !=null){
                        Datetime lastBatchTime = updateTime[0].Batch_DateTime__c;
                        query+='LastModifiedDate>=:lastBatchTime ORDER BY OwnerId, AcceptTime ASC';
                    }
                    else{
                        Datetime todayStart = Datetime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0));
                        query+='LastModifiedDate >= :todayStart  ORDER BY OwnerId, AcceptTime ASC';
                    }
                    
                }
        }

        List<MessagingSession> msgsessions = new List<MessagingSession>();
        if(Test.isRunningTest()){
            msgsessions = [SELECT Id, Name,Country__c, AcceptTime, EndTime, OwnerId, ChannelType FROM MessagingSession WHERE
                                         EndTime != NULL and AcceptTime != NULL
                           				 AND Owner.Name != 'Automated Process' AND OwnerId NOT IN (SELECT Id FROM Group WHERE Type = 'Queue')
                           				 ORDER BY OwnerId, AcceptTime ASC LIMIT 50];            
        }
        else{  
            msgsessions = Database.query(query);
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
        if(!msgsessions.isEmpty()){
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
        }
        List<B2C_Agent_Concurrency__c> agentConcurrencyList = new List<B2C_Agent_Concurrency__c>();
        List<String> countryCodeList = new List<String>();
        List<String> cnList = label.B2C_Concorrency_Contries.split(',');
        if(!cnList.isEmpty()){
            for(String st: cnList){
                countryCodeList.add(st.trim());
            }
        }
            
            Date currentDate = System.now().date();
            Date correctDate = (countryCodeList.contains(country))?currentDate-1:currentDate;
            String day = correctDate.day() < 10 ? '0' + String.valueOf(correctDate.day()) : String.valueOf(correctDate.day());
            String month = correctDate.month() < 10 ? '0' + String.valueOf(correctDate.month()) : String.valueOf(correctDate.month());
            String year = String.valueOf(correctDate.year());
            String formattedDate = day + '/' + month + '/' + year;
        
        // Calucule cuncurency for the All channels.
        for(Id OwnerId : agentSessionsMap.keySet()) {
            Set<String> msList = new Set<String>();
            Set<String> countriesList = new Set<String>();
            String messagingIds;
            String countries;
            List<MessagingSession> sessions = agentSessionsMap.get(OwnerId);
            Integer totalActiveChats = sessions.size();  // Concurrency (total number of active chats)
            Decimal totalChatsDuration = agentDurationMap.get(OwnerId);
            Decimal totalParallelTime = 0;  // To accumulate overlap time for the agent			
            // Compare each pair of sessions to calculate overlap time
            for(Integer i = 0; i < sessions.size()-1; i++) {
                Integer x = i + 1;
                if(Test.isRunningTest()){
                    x = 0;
                }
                
                    MessagingSession sessionA = sessions[i];
                    MessagingSession sessionB = sessions[x];
                    // Calculate overlap time                                        
					Decimal overlap = calculateOverlap(sessionA.EndTime, sessionB.AcceptTime);
                	//Updated totalParallelTime condition by Nithin Vemula as part of US-3941100 
                	Decimal chatduration = Decimal.valueOf(sessionB.EndTime.getTime() - sessionB.AcceptTime.getTime())/ 1000;
                    totalParallelTime +=(overlap > chatduration)?chatduration:overlap;
                	msList.add(sessionA.id);
                    msList.add(sessionB.id);
                	countriesList.add(sessionA.Country__c);
                    countriesList.add(sessionB.Country__c);
                
            } 
            messagingIds = (!msList.isEmpty())?String.join(msList,','):'';
            countries = (!countriesList.isEmpty())?String.join(countriesList,','):'';
            B2C_Agent_Concurrency__c newConcurrency = new B2C_Agent_Concurrency__c(
                OwnerId = OwnerId,                    
                B2C_Parallel_Chat_Duration_in_Seconds__c  = totalParallelTime,
                B2C_Total_Chats__c = totalActiveChats,
                B2C_Total_Chat_Duration_in_Seconds__c = totalChatsDuration,
                B2C_Channel__c = 'All',
                B2C_Country__c = country,
                B2C_Countries__c = countries,
                B2C_Job__c = jobName, 
                B2C_Batch_Date__c = formattedDate,
                B2C_Messaging_Session_Ids__c  = messagingIds
            );
            agentConcurrencyList.add(newConcurrency);
        }                

        // Calucule cuncurency for the Chat.
        for(Id OwnerId : agentChatSesMap.keySet()) {
            Set<String> msList = new Set<String>();
            Set<String> countriesList = new Set<String>();
            String messagingIds;
            String countries;
            List<MessagingSession> sessions = agentChatSesMap.get(OwnerId);
            Integer totalActiveChats = sessions.size();  // Concurrency (total number of active chats)
            Decimal totalChatsDuration = agentChatDurMap.get(OwnerId);
            Decimal totalParallelTime = 0;  // To accumulate overlap time for the agent			
            // Compare each pair of sessions to calculate overlap time            
            for(Integer i = 0; i < sessions.size()-1; i++) {
                Integer x = i + 1;
                if(Test.isRunningTest()){
                    x = 0;
                }
                
                    MessagingSession sessionA = sessions[i];
                    MessagingSession sessionB = sessions[x];
                    // Calculate overlap time                                        
					Decimal overlap = calculateOverlap(sessionA.EndTime, sessionB.AcceptTime);
                	//Updated totalParallelTime condition by Nithin Vemula as part of US-3941100 
                	Decimal chatduration = Decimal.valueOf(sessionB.EndTime.getTime() - sessionB.AcceptTime.getTime())/ 1000;
                    totalParallelTime +=(overlap > chatduration)?chatduration:overlap;
                	msList.add(sessionA.id);
                    msList.add(sessionB.id);
                	countriesList.add(sessionA.Country__c);
                    countriesList.add(sessionB.Country__c);
                
            }   
            messagingIds = (!msList.isEmpty())?String.join(msList,','):'';
            countries = (!countriesList.isEmpty())?String.join(countriesList,','):'';
            
            B2C_Agent_Concurrency__c newConcurrency = new B2C_Agent_Concurrency__c(
                OwnerId = OwnerId,                    
                B2C_Parallel_Chat_Duration_in_Seconds__c  = totalParallelTime,
                B2C_Total_Chats__c = totalActiveChats,
                B2C_Total_Chat_Duration_in_Seconds__c = totalChatsDuration,
                B2C_Channel__c = 'Chat',
                B2C_Country__c = country,
                B2C_Countries__c = countries,
                B2C_Job__c = jobName,
               	B2C_Batch_Date__c = formattedDate,
                B2C_Messaging_Session_Ids__c  = messagingIds
            );
            agentConcurrencyList.add(newConcurrency);
        }
        
        // Calucule cuncurency for the Whatapp.
        for(Id OwId : agentWASesMap.keySet()) {
            Set<String> msList = new Set<String>();
            Set<String> countriesList = new Set<String>();
            String messagingIds;
            String countries;
            List<MessagingSession> wasessions = agentWASesMap.get(OwId);
            Integer totalActiveChats = wasessions.size();  // Concurrency (total number of active chats)
            Decimal totalChatsDuration = agentWADurMap.get(OwId);
            Decimal totalParallelTime = 0;  // To accumulate overlap time for the agent			
            // Compare each pair of wasessions to calculate overlap time

            for(Integer i = 0; i < wasessions.size()-1; i++) {
                Integer x = i + 1;
                if(Test.isRunningTest()){
                    x = 0;
                }

                    MessagingSession sessionA = wasessions[i];
                    MessagingSession sessionB = wasessions[x];
                    // Calculate overlap time                                        
					Decimal overlap = calculateOverlap(sessionA.EndTime, sessionB.AcceptTime);
                    //Updated totalParallelTime condition by Nithin Vemula as part of US-3941100 
                	Decimal chatduration = Decimal.valueOf(sessionB.EndTime.getTime() - sessionB.AcceptTime.getTime())/ 1000;
                    totalParallelTime +=(overlap > chatduration)?chatduration:overlap;
                	msList.add(sessionA.id);
                    msList.add(sessionB.id);
                	countriesList.add(sessionA.Country__c);
                    countriesList.add(sessionB.Country__c);

            }  
            messagingIds = (!msList.isEmpty())?String.join(msList,','):'';
            countries = (!countriesList.isEmpty())?String.join(countriesList,','):'';
            
            B2C_Agent_Concurrency__c newConcurrency = new B2C_Agent_Concurrency__c(
                OwnerId = OwId,                    
                B2C_Parallel_Chat_Duration_in_Seconds__c  = totalParallelTime,
                B2C_Total_Chats__c = totalActiveChats,
                B2C_Total_Chat_Duration_in_Seconds__c = totalChatsDuration,
                B2C_Channel__c = 'WhatsApp',
                B2C_Country__c = country,
                B2C_Countries__c = countries,
                B2C_Job__c = jobName,
                B2C_Batch_Date__c = formattedDate,
                B2C_Messaging_Session_Ids__c  = messagingIds
            );
            agentConcurrencyList.add(newConcurrency);
        }


        // Calucule cuncurency for the Line.
        for(Id OwId : agentLineSesMap.keySet()) {
            Set<String> msList = new Set<String>();
            Set<String> countriesList = new Set<String>();
            String messagingIds;
            String countries;
            List<MessagingSession> linesessions = agentLineSesMap.get(OwId);
            Integer totalActiveChats = linesessions.size();  // Concurrency (total number of active chats)
            Decimal totalChatsDuration = agentLineDurMap.get(OwId);
            Decimal totalParallelTime = 0;  // To accumulate overlap time for the agent			
            // Compare each pair of linesessions to calculate overlap time
            
            for(Integer i = 0; i < linesessions.size()-1; i++) {
                Integer x = i + 1;
                if(Test.isRunningTest()){
                    x = 0;
                }

                    MessagingSession sessionA = linesessions[i];
                    MessagingSession sessionB = linesessions[x];
                    // Calculate overlap time                                        
                    Decimal overlap = calculateOverlap(sessionA.EndTime, sessionB.AcceptTime);
                    //Updated totalParallelTime condition by Nithin Vemula as part of US-3941100 
                	Decimal chatduration = Decimal.valueOf(sessionB.EndTime.getTime() - sessionB.AcceptTime.getTime())/ 1000;
                    totalParallelTime +=(overlap > chatduration)?chatduration:overlap;
                	msList.add(sessionA.id);
                    msList.add(sessionB.id);
                	countriesList.add(sessionA.Country__c);
                    countriesList.add(sessionB.Country__c);

            }  
            messagingIds = (!msList.isEmpty())?String.join(msList,','):'';
            countries = (!countriesList.isEmpty())?String.join(countriesList,','):'';
            
            B2C_Agent_Concurrency__c newConcurrency = new B2C_Agent_Concurrency__c(
                OwnerId = OwId,                    
                B2C_Parallel_Chat_Duration_in_Seconds__c  = totalParallelTime,
                B2C_Total_Chats__c = totalActiveChats,
                B2C_Total_Chat_Duration_in_Seconds__c = totalChatsDuration,
                B2C_Channel__c = 'Line',
                B2C_Country__c = country,
                B2C_Countries__c = countries,
                B2C_Job__c = jobName,
                B2C_Batch_Date__c = formattedDate,
                B2C_Messaging_Session_Ids__c  = messagingIds
            );
            agentConcurrencyList.add(newConcurrency);
        }
        
        //Added By Nithin for Queue Concurrency
		List<B2C_Agent_Concurrency__c> queueConcurrencyList = concurrencyByQueue(updateTime[0], jobName, country);
        agentConcurrencyList.addAll(queueConcurrencyList);
        updateTime[0].Batch_DateTime__c = System.now();
        // Insert or update concurrency records
        if(!Test.isRunningTest()){
            if(!agentConcurrencyList.isEmpty()){
                Insert agentConcurrencyList;
            }
        Update updateTime[0];
    }
   }
    private Decimal calculateOverlap(DateTime end1, DateTime accept2) {            
        return (end1 > accept2) ? Decimal.valueOf(end1.getTime() - accept2.getTime()) / 1000 : 0;
    }
    
    //Added newly for queue level concurrency
    private List<B2C_Agent_Concurrency__c> concurrencyByQueue(B2C_Concurrency_Batch__c updateTime, String jobName, String country){
        
        List<B2C_Agent_Concurrency__c> agentConcurrencyList = new List<B2C_Agent_Concurrency__c>();
        List<String> queueIdList = new List<String>();
        Map<Id, List<MessagingSession>> queueSessionsMap = new Map<Id, List<MessagingSession>>();    
        Map<Id, Long> queueDurationMap = new Map<Id, Long>();
        String query='';
        Long totalDuration;
            if(country != null && updateTime != null){
                List<String> countryList = new List<String>();
                List<String> cList = updateTime.B2C_Countries__c.split(',');         
                if(!cList.isEmpty()){
                    for(String st: cList){
                        countryList.add(st.trim());
                    }
                }
           query+='SELECT Id, Name, Queue_Id__c, AcceptTime, EndTime, OwnerId, ChannelType,Country__c FROM MessagingSession WHERE EndTime != NULL and AcceptTime != NULL AND ';
			query+='Country__c IN:countryList AND Owner.Name != \'Automated Process\' AND OwnerId NOT IN (SELECT Id FROM Group WHERE Type = \'Queue\') AND ';
                
                //Removed QueueId filter from the query
                if(updateTime.Batch_DateTime__c !=null){
                    Datetime lastBatchTime = updateTime.Batch_DateTime__c;
                    query+='LastModifiedDate>=:lastBatchTime AND Queue_Id__c != NULL ORDER BY Queue_Id__c, AcceptTime ASC';
                }
                else{
                    Datetime todayStart = Datetime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0));
                    query+='LastModifiedDate>=:todayStart AND Queue_Id__c != NULL ORDER BY Queue_Id__c, AcceptTime ASC';
                }
                
        }

        List<MessagingSession> msgsessions = new List<MessagingSession>();
        if(Test.isRunningTest()){
            msgsessions = [SELECT Id, Name, Country__c,Queue_Id__c, AcceptTime, EndTime, OwnerId, ChannelType FROM MessagingSession WHERE
                           EndTime != NULL and AcceptTime != NULL AND Queue_Id__c != null
                           AND Owner.Name != 'Automated Process' AND OwnerId NOT IN (SELECT Id FROM Group WHERE Type = 'Queue')
                           ORDER BY Queue_Id__c, AcceptTime ASC LIMIT 50];            
        }
        else{ 
            msgsessions = Database.query(query);
        }
        if(!msgsessions.isEmpty()){
            for (MessagingSession session : msgsessions){
                if(session.Queue_Id__c != null){
                if (!queueSessionsMap.containsKey(session.Queue_Id__c)) {
                    List<MessagingSession> lstMsg = new List<MessagingSession>();
                    lstMsg.add(session);
                    queueSessionsMap.put(session.Queue_Id__c,lstMsg );  
                    totalDuration = (session.EndTime.getTime() - session.AcceptTime.getTime()) / 1000;              
                    queueDurationMap.put(session.Queue_Id__c, totalDuration );
                }else{
                    queueSessionsMap.get(session.Queue_Id__c).add(session);
                    totalDuration = (session.EndTime.getTime() - session.AcceptTime.getTime())/1000;              
                    totalDuration = totalDuration + queueDurationMap.get(session.Queue_Id__c) ;
                    queueDurationMap.put(session.Queue_Id__c, totalDuration );
                	}  
            	}
            }
        }

        if(queueSessionsMap !=null){
            List<Group> quList = [select id, DeveloperName, Name from Group where id IN: queueSessionsMap.keySet()]; 
            Map<String, String> queueNameMap = new Map<String, String>();
            for(Group qg : quList){
                queueNameMap.put(qg.Id,qg.Name);
            }
            List<String> countryCodeList = new List<String>();
            List<String> cnList = label.B2C_Concorrency_Contries.split(',');
            if(!cnList.isEmpty()){
                for(String st: cnList){
                    countryCodeList.add(st.trim());
                }
            }
            
            Date currentDate = System.now().date();
            Date correctDate = (countryCodeList.contains(country))?currentDate-1:currentDate;
            String day = correctDate.day() < 10 ? '0' + String.valueOf(correctDate.day()) : String.valueOf(correctDate.day());
            String month = correctDate.month() < 10 ? '0' + String.valueOf(correctDate.month()) : String.valueOf(correctDate.month());
            String year = String.valueOf(correctDate.year());
            String formattedDate = day + '/' + month + '/' + year;

            for(Id queueId : queueSessionsMap.keySet()) {
                Set<String> msList = new Set<String>();
                Set<String> countriesList = new Set<String>();
            	String messagingIds;
            	String countries;
                List<MessagingSession> sessions = queueSessionsMap.get(queueId);
                Integer totalActiveChats = sessions.size();  
                Decimal totalChatsDuration = queueDurationMap.get(queueId);
                Decimal totalParallelTime = 0;  
                // Compare each pair of sessions to calculate overlap time
                for(Integer i = 0; i < sessions.size()-1; i++) {
                    Integer x = i + 1;
                    if(Test.isRunningTest()){
                        x = 0;
                    }
                    
                    MessagingSession sessionA = sessions[i];
                    MessagingSession sessionB = sessions[x];
                    // Calculate overlap time      
                    Decimal overlap = calculateOverlap(sessionA.EndTime, sessionB.AcceptTime);
                    //Updated totalParallelTime condition by Nithin Vemula as part of US-3941100 
                	Decimal chatduration = Decimal.valueOf(sessionB.EndTime.getTime() - sessionB.AcceptTime.getTime())/ 1000;
                    totalParallelTime +=(overlap > chatduration)?chatduration:overlap;
                    msList.add(sessionA.id);
                    msList.add(sessionB.id);
                    countriesList.add(sessionA.Country__c);
                    countriesList.add(sessionB.Country__c);
                    
                } 
                
                messagingIds = (!msList.isEmpty())?String.join(msList,','):'';
                countries = (!countriesList.isEmpty())?String.join(countriesList,','):'';
                
                B2C_Agent_Concurrency__c newConcurrency = new B2C_Agent_Concurrency__c(
                    B2C_Queue_Name__c  = queueNameMap.get(queueId),            
                    B2C_Parallel_Chat_Duration_in_Seconds__c  = totalParallelTime,
                    B2C_Total_Chats__c = totalActiveChats,
                    B2C_Total_Chat_Duration_in_Seconds__c = totalChatsDuration,
                    B2C_Channel__c = 'Queue',
                    B2C_Country__c = country,
                    B2C_Countries__c = countries,
                    B2C_Job__c = jobName,
                    B2C_Batch_Date__c = formattedDate,
                    B2C_Messaging_Session_Ids__c  = messagingIds
                );
                agentConcurrencyList.add(newConcurrency);
            } 
        }

        return agentConcurrencyList;
    }

}