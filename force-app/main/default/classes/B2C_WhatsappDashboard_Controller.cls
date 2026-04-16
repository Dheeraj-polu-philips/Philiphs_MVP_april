/**
@Classname :       	B2C_WhatsappDashboard_Controller 
@Description :     	This class is written for the whatsapp dashboard
@Author:           	Rohit Kumar
@Modified By : 		Pushkar Gangwar
@Last Modified:    	25/09/2020
@Modified By : 		Vedha S @Last Modified:    	25/07/2025
**/
public without sharing class B2C_WhatsappDashboard_Controller {
    
    /**
    @param: Country Code
    @Description: CountActiveMsgs method count the size of the active messagesing sessions for whatsapp
    @Return: Integer(the number of active messages)
    **/   
    @AuraEnabled
    public static Integer CountActiveMsgs(String countryCode){
        List<MessagingSession> mList = new List<MessagingSession>();
        try{
            if(!test.isrunningtest()){
            	mList = [SELECT CreatedDate From MessagingSession Where Status = 'Active' AND ChannelType = 'WhatsApp'
                	AND Country__c =:countryCode LIMIT 50000];
        	}
        	else{ 
            	mList = getTestRecords();
        	}        
        		return mList.size();
        }catch(Exception ex){
            System.debug('Exception Message : '+ ex.getMessage() + ' at line : ' + ex.getLineNumber() );
            return 0;
        }
    }
    
    /**
    	@param: Country Code , Queue(Care/OS)
    	@Description: UnansweredMessages method count the size of the waiting messagesing sessions for whatsapp
    	@Return: Integer(the number of Unanswered messages)
    **/   
    @AuraEnabled 
    public static Integer UnansweredMessages(String countryCode, String queueCode){
        List<MessagingSession> mList = new List<MessagingSession>();
        try{
            if(countryCode != null && queueCode != null){
                mList = [SELECT CreatedDate From MessagingSession Where Status = 'waiting' 
                                        AND ChannelType = 'WhatsApp' AND Country__c =:countryCode
                                       	AND CreatedDate = today  AND Domain__c = :queueCode LIMIT 50000];
       			return mList.size();
            }else{
                return 0;
            }
        }catch(Exception ex){
            System.debug('Exception Message : '+ ex.getMessage() + ' at line : ' + ex.getLineNumber() );
            return 0;
        }
    }
    
    /**
     * method name : AverageResponseTime
     * param: Country Code , Queue(Care/OS)
     * Description: Average reponse time for th messages came today in the system.
     * Return: String
    **/   
   @AuraEnabled
    public static String AverageResponseTime(String countryCode, String queueCode){
    	try{
            List<MessagingSession> mList= new List<MessagingSession> ();
           	if(!test.isrunningtest()){
                mList = [SELECT StartTime, AcceptTime From MessagingSession Where Status != 'Waiting' 
                                        AND ChannelType = 'WhatsApp' AND CreatedDate = today  AND Domain__c =:queueCode
                                        AND Country__c =:countryCode LIMIT 50000];
           	}else{
            	mList = getTestRecords();
           	}
        	Long VarStartTime=0;
        	Long VarAcceptTime=0; 
        	Long diffTime=0;
        	Long sumtime=0;
        	Long VarSeconds=0;
        	Long avgtime=0;
        	if(mList.size() > 0){
        	for(MessagingSession messagingSessionLoop : mList){
            	if(messagingSessionLoop.StartTime != null && messagingSessionLoop.AcceptTime != null){
                	VarStartTime = messagingSessionLoop.StartTime.getTime();
                	VarAcceptTime = messagingSessionLoop.AcceptTime.getTime();
            	}
            	diffTime = VarAcceptTime - VarStartTime;
            	VarSeconds = diffTime/1000;
            	sumtime = sumtime+VarSeconds;
                avgtime=sumtime/mList.size();
        		String averageResponseTime =  DateTime.valueOf(Integer.valueOf(avgtime)*1000).formatGMT('HH:mm:ss');
        		if(averageResponseTime != null){
        			return averageResponseTime;
        		}else{
            	 	return '00:00:00';
        		}
        	}
               return '00:00:00'; 
         }else{
            return '00:00:00';
        }}catch (Exception ex){
            System.debug('Exception Message : '+ ex.getMessage() + ' at line : ' + ex.getLineNumber() );
            return '00:00:00'; 
        }
    }
    
    /**
     * method name : ServiceLevel
     * param: Country Code , Queue(Care/OS)
     * Description: % of anwered messages which came today, 100% if answered within 4 hrs
     * Return: Decimal
    **/   
   @AuraEnabled
    public static Decimal ServiceLevel(String countryCode, String queueCode){
        List<MessagingSession> mList  = new List<MessagingSession>();
        List<Long> varCount = new List<Long>();
        try{
            if(!test.isrunningtest() && countryCode!= null && queueCode!=  null){
        	mList = [SELECT Id, StartTime, AcceptTime From MessagingSession Where Status != 'Waiting' AND ChannelType = 'WhatsApp' AND CreatedDate = today
                                       AND Country__c  =:countryCode AND Domain__c =:queueCode LIMIT 50000];
       		}else{
        		mList = getTestRecords();
            }
        	Decimal serviceLevelTime = 0.0;
       	 	Long seconds=0;
        	Long VarStartTime= 0;
        	Long VarAcceptTime= 0;
        	Long diffTime;
        	if(mList.size() > 0){
        	for(MessagingSession messagingSessionLoop : mList){
             	if(messagingSessionLoop.StartTime != null && messagingSessionLoop.AcceptTime != null){
                	VarStartTime = messagingSessionLoop.StartTime.getTime();
                	VarAcceptTime = messagingSessionLoop.AcceptTime.getTime();
            	}
            	diffTime = VarAcceptTime - VarStartTime;
            	seconds = diffTime/1000;
            	If(seconds <= 14400){
                	varCount.add(seconds);
            	}
        	}  
        	serviceLevelTime = (varCount.size() *100)/mList.size();
        	varCount.clear(); 
            	if(serviceLevelTime!= null){
               		return serviceLevelTime; 
            	}else{
                	return 0;
            	}
        	}else{
            	return 0;
        	}
        }catch(Exception ex){
            System.debug('Exception Message : '+ ex.getMessage() + ' at line : ' + ex.getLineNumber() );
            return 0;
        }
    }
     /**
     	* method name : LongestUnansweredMessage
     	* param: Country Code , Queue(Care/OS)
     	* Description: Longest Unanswered Message time
     	* Return: String
    **/   
    @AuraEnabled
    public static String LongestUnansweredMessage(String countryCode, String queueCode){
        List<MessagingSession> mList = new List<MessagingSession>();
        try{
            if(countryCode != null && queueCode!= null){
            	mList = [SELECT CreatedDate From MessagingSession Where Status = 'Waiting' 
                                        AND ChannelType = 'WhatsApp' AND CreatedDate = today  AND Domain__c = :queueCode 
                                        AND Country__c =:countryCode ORDER BY CreatedDate asc LIMIT 50000];
        
        		if(mList.size() > 0){
        		DateTime currentTime = system.now();
        		DateTime str = DateTime.valueOf(mList[0].createddate) ;
        		Long seconds = (currentTime.getTime() - str.getTime()) / 1000;
        		String availableTimeactual =  DateTime.valueOf(Integer.valueOf(seconds)*1000).formatGMT('HH:mm:ss');
        			return availableTimeactual;
        		}else{
           			return '00:00:00';
        		}
        	}
            return '00:00:00';
        }catch(Exception ex){
            System.debug('Exception Message : '+ ex.getMessage() + ' at line : ' + ex.getLineNumber() );
            return '00:00:00';
        }
        
    }
    
     /**
     	* method name : GetActiveTimeOfLatestMsg
     	* param: no params
     	* Description:  this method return Active Time Of the Latest Message
     	* Return: String
    **/       
   @AuraEnabled
    public static String GetActiveTimeOfLatestMsg(){        
        try{
            List<GroupMember> agentList = [SELECT UserOrGroupId FROM GroupMember Where Group.Name = 'Care_Netherlands_General'
                                      LIMIT 50000];
        Set<Id> userIdSet = new Set<Id>();
        String status = Label.Available;
        for(GroupMember agentWorkRec : agentList )
        {
            userIdSet.add(agentWorkRec.UserOrGroupId);
        }
        DateTime currentTime = system.now();
        list<AggregateResult> availableTime = new list<AggregateResult>();  
        availableTime  = [Select Min(StatusStartDate) from UserServicePresence where userId in :userIdSet and statusDuration = null 
                          and createdDate = Today and ServicePresenceStatus.DeveloperName = :status];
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
        }catch(Exception ex){
            System.debug('Exception Message : '+ ex.getMessage() + ' at line : ' + ex.getLineNumber() );
            return Label.DefaultDateTime;
        }
    }
    
      /**
     	* method name : CountActiveAgents
     	* param: Queue , Counrty code
     	* Description:  this method return the active agents for the specific queue and counrty
     	* Return: Integer
    **/     
    
	@AuraEnabled
    public static Integer CountActiveAgents(String queueName, string countryCode){
        try{
            if(queueName != null && countryCode != null){
                 String QName = '%'+queueName;
        		Map<String, string> CountryAndCode =  getCountriesByCode();
        		String countryName =  CountryAndCode.get(CountryCode);
        		List<Id> groupID = new List<Id>();
        		if (countryName != null){
            		countryName = '%'+countryName+ '%';
        		} 
        		List<GroupMember> agentList = [SELECT UserOrGroupId, Group.Name FROM GroupMember Where
                                         Group.Type = 'Queue'  AND Group.Name Like 'WhatsApp_Messaging_%'
                                        AND Group.Name Like :countryName AND  Group.Name Like :QName LIMIT 50000];
        
                Set<Id> userIdSet = new Set<Id>(); 
                Set<Id> userIdSetCount = new Set<Id>();
                String status = Label.Available;
                if(agentList!= null){ 
                    for(GroupMember agentWorkRec : agentList ){
                        if(String.valueOf(agentWorkRec.UserOrGroupId).startsWith('00G')){
                            groupID.add(agentWorkRec.UserOrGroupId);
                        }else{
                            userIdSet.add(agentWorkRec.UserOrGroupId);
                        }
                    } 
                }  
                if(groupID != null){
                    List<GroupMember> groupList = [SELECT UserOrGroupId, Group.Name FROM GroupMember WHERE GroupId=:groupID];
                    For(GroupMember agentWorkRec : groupList){
                        userIdSet.add(agentWorkRec.UserOrGroupId);
                    }
                }
                if(userIdSet!= null){
                    String availableMessageingAPI  = System.Label.Available_Messaging_API_name;
                    for(UserServicePresence iduser : [Select  UserId from UserServicePresence where userId IN :userIdSet and createdDate = Today and 
                    ServicePresenceStatus.DeveloperName =:availableMessageingAPI and statusEndDate = null and statusDuration = null LIMIT 50000])
                    {
                        userIdSetCount.add(iduser.userId);
                    }
                }
                return userIdSetCount.size();
            }
            return 0;
        }catch(Exception ex){
            System.debug('Exception Message : '+ ex.getMessage() + ' at line : ' + ex.getLineNumber() );
            return 0;
        }
    }    
    
    
    
   /**
     	* method name : getCountries
     	* param:No param
     	* Description:  this method return all the counties in the system (Stored in metadata)
     	* Return: List of String
    **/       
  @AuraEnabled
  public static List<String> getCountries()
  {
  	try{
       	List<B2C_Country_Buttons_Mapping__mdt> lstCountries = [SELECT MasterLabel FROM B2C_Country_Buttons_Mapping__mdt order by MasterLabel asc LIMIT 5000];
    	List<String> countryList = new List<String>();
    		for(B2C_Country_Buttons_Mapping__mdt country : lstCountries){
      			countryList.add(country.MasterLabel);
    		}
    	return countryList;
    }catch(Exception ex){
            System.debug('Exception Message : '+ ex.getMessage() + ' at line : ' + ex.getLineNumber() );
            return null;
     }
  }
     

   /**
     	* method name : getCountriesByCode
     	* param:No param
     	* Description: this method return all the counties name and its code
     	* Return: map of String & string
    **/       
  public static Map<String, string> getCountriesByCode()
  {
      try{
          	List<B2C_CountryName_VS_ISO_Code__mdt> lstCountries = [SELECT MasterLabel, B2C_ISO_Code__c FROM B2C_CountryName_VS_ISO_Code__mdt order by MasterLabel asc LIMIT 50000];
    		Map<String, string> countryAndCodeList = new Map<String, string>();
    		for(B2C_CountryName_VS_ISO_Code__mdt country : lstCountries){
      			countryAndCodeList.put( country.B2C_ISO_Code__c, country.MasterLabel);
    		}
      		if(countryAndCodeList != null){
          	return countryAndCodeList;
      		}
      		return null;
      }catch(Exception ex){
            System.debug('Exception Message : '+ ex.getMessage() + ' at line : ' + ex.getLineNumber() );
            return null;
     }
  }
    
    /** 
     	* method name : getTestRecords
     	* param:No param
     	* Description: to get th test record while test is running
     	* Return: list of MessagingSession
    **/           
    public static List<MessagingSession> getTestRecords(){
        List<MessagingSession>  mList = [SELECT StartTime, Country__c,AcceptTime ,CreatedDate From MessagingSession limit 2];
      	return mList;
    }

}