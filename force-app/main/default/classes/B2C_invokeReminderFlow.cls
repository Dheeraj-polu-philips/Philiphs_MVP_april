/************************************************************************************************
Name: B2C_invokeReminderFlow
Copyright © Philips
=================================================================================================
Purpose: To execute enhanced subflows for auto reminder messages.
=================================================================================================

Test Class:B2C_invokeReminderFlow_Test  , Method: testInhancedFlow
History 
VERSION     AUTHOR                   ModifiedDATE     USNO			DETAIL					
1.0		   Anshuman Pratap Singh	 22/JAN/2025	 3564646		XCARE Simplification: [Implementation] LINE Auto Reminder

************************************************************************************************/
public with sharing class B2C_invokeReminderFlow {
    
    //Invocable variable
    public class Flowinput{
        @InvocableVariable(label='Case Id')
        public Id CaseId;
        @InvocableVariable(label='Case Number')
        public String CaseNumber;
        @InvocableVariable(label='Status')
        public String Status;
        @InvocableVariable(label='MessagingSessionId')
        public Id MessagingSessionId;
        @InvocableVariable(label='MessagingEndUserId')
        public Id MessagingEndUserId;
        @InvocableVariable(label='MessagingChannelId')
        public Id MessagingChannelId;
        
    }
    @InvocableMethod(label='Invoke Reminder flow')
    public static void invokeEnhancedSubflowsAsync(List<Flowinput>params){
        try{
            Map<String,Object> flowInputs=new Map<String,Object>();
            for(Flowinput pa:params){
                flowInputs.put('CaseId',pa.CaseId);
                flowInputs.put('CaseNumber',pa.CaseNumber);
                flowInputs.put('Status',pa.Status);
                flowInputs.put('MessagingSessionId',pa.MessagingSessionId);
                flowInputs.put('MessagingEndUserId',pa.MessagingEndUserId);
                flowInputs.put('MessagingChannelId',pa.MessagingChannelId);
                
                System.debug('@@caseId'+pa.CaseId);
                System.debug('@@casenumber'+pa.CaseNumber);
                System.debug('@@casestatus'+pa.Status);
            }
            
            Flow.Interview enhancedSubFlow= Flow.Interview.createInterview('B2C_Send_Auto_Reminder_Messages_Flow',flowInputs);
            enhancedSubFlow.start();
            
        }
        catch(Exception e){
            System.debug('Error executing subflow:' +e.getMessage());
        }
    }
}