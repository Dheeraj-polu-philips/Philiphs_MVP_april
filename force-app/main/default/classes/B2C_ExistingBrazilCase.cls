/*===================================================================================
* Class :           B2C_ExistingBrazilCase
* Author :          Deepanshu Soni
* Version :         1.0
* Description :     For Whatsapp Brazil Einstien bot, to fetch if the whatsapp user has an existing case with 'Waiting for consumer' status
* Created Date :    21-January-2021
* Iteration :       1
* Date Modified   : July 2022           Description of the update
*  Revisedfor  : 	US 2126016 WhatsApp 2.0 Phase 2 :Modified this class for brazil Case tagging logic. 
				It will check if messaging user has any existing case with waiting for consumer status then it will tag the same case to the new messaging session,otherwise it will crete new case and tag it to the messaging session.
===================================================================================*/


public class B2C_ExistingBrazilCase {
    
    public class OrderDetailsOutput {
        @InvocableVariable(required=true)
        public Boolean sIsExisting;
        
        @InvocableVariable(required=true)
        public Id sCaseId;
        
        @InvocableVariable(required=true)
        public String sCaseNo;
        
    }
    
    public class OrderDetailsInput {
        @InvocableVariable(required=true)
        public Id sMessagingId;
        
         @InvocableVariable(required=true)
        public String Channel_Name;
        
    }
    
    @InvocableMethod(label='Has Existing Brazil Case')
    public static List<OrderDetailsOutput> checkWaitingForConsumer(List<OrderDetailsInput> details) {
        
        OrderDetailsOutput orderdetails=new OrderDetailsOutput();
        List<OrderDetailsOutput> od = new List<OrderDetailsOutput>();
        id MessagingId=null;
        String WCountry;
        String WACountry ;
        
        
        for (OrderDetailsInput d : details) {
            MessagingId=d.sMessagingId;
            if(d.Channel_Name != null){
            WCountry=d.Channel_Name;
            }
        }        
        
        if(WCountry != null)
            {
               wa_Channel_vs_Country__c MappingRecords = [select Country__c from wa_Channel_vs_Country__c where Name =:WCountry Limit 1];   
                system.debug('MappingRecords' +MappingRecords);
                WACountry = MappingRecords.Country__c;
            }
        
        List<MessagingSession> msessions = new List< MessagingSession >();
        msessions = [SELECT Id, MessagingEndUserId  FROM MessagingSession WHERE ID=: MessagingId];
       // US 2126016 WhatsApp 2.0 Phase 2 :Modified this class for brazil Case tagging logic by Sayali Jogee : START
        List<case> csRec =[select id,status,CaseNumber,ownerid,B2C_Messaging_User__c,accountid,contactid,account.PersonContactId from case where B2C_Messaging_User__c=:msessions[0].MessagingEndUserId and status ='Waiting for consumer' and CreatedDate=LAST_N_DAYS:10 order by CreatedDate desc limit 1 ];
        
        List<MessagingSession> AllMsgSessions = new List< MessagingSession >();
        AllMsgSessions = [SELECT Id,caseId,Case_Status__c,Case_Number__c,MessagingChannelId,MessagingEndUserId FROM MessagingSession WHERE MessagingEndUserId=:msessions[0].MessagingEndUserId
                          order by createdDate DESC limit 1];
 		MessagingEndUser MSuser = [select id,Name,contactid,accountid from MessagingEndUser where id=: msessions[0].MessagingEndUserId limit 1];
        List<MessagingSession> msessionsUpd = new  List<MessagingSession>();
        try{
        if(!AllMsgSessions.isempty()){
            if(!csRec.isempty() && csRec[0].Status == 'Waiting for consumer'){
                orderdetails.sCaseId=csRec[0].Id;
                orderdetails.sIsExisting = true;
                orderdetails.sCaseNo = csRec[0].CaseNumber;
                od.add(orderdetails);
                
                 if(!csRec.isempty())
                {   
                    if(csRec[0].accountId !=null)
                    {
                        if(csRec[0].contactid ==null)
                        {
                            csRec[0].contactid = csRec[0].account.PersonContactId;
                     
                        }
                    }
                    if(WACountry != null){
                    csRec[0].WA_Country__c = WACountry;
                    }
                    update csRec[0];
                }
                
                MessagingSession msgng = new MessagingSession();
                msgng.Id = AllMsgSessions[0].Id;
                msgng.CaseId = csRec[0].Id;
              
                  if(csRec[0].accountid != null)
                    {
                       MSuser.accountid=csRec[0].accountid;
                    }
                    if(csRec[0].account.PersonContactId != null)
                    {
                        MSuser.ContactId=csRec[0].account.PersonContactId;
                    }
                    Update MSuser;
                
                msessionsUpd.add(msgng);
            }  	
            else{
                   List<case> CSrec1 =[select id,status,accountid,account.PersonContactId,contactid,B2C_Messaging_User__c from case 
                                        where B2C_Messaging_User__c=:MSuser.id and accountid != null order by CreatedDate desc limit 1];
                    
                    if(!CSrec1.isempty())
                    {
                    if(CSrec1[0].accountid != null)
                    {
                        MSuser.accountid=CSrec1[0].accountid;
                    }
                    if(CSrec1[0].account.PersonContactId != null)
                    {
                        MSuser.ContactId=CSrec1[0].account.PersonContactId;
                    }
                    Update MSuser;
                    }

                
                Case csc = new Case();
                csc.status='New';
                if(WACountry != Null){
                csc.WA_Country__c = WACountry;
                }
                if(!CSrec1.isempty())
                    {
                        if(CSrec1[0].accountid != null)
                        {
                            csc.AccountId= CSrec1[0].accountid;
                        }
                        if(CSrec1[0].account.PersonContactId != null)
                        {
                            csc.contactid= CSrec1[0].account.PersonContactId;
                        }                        
                    }
                csc.B2C_Messaging_User__c=AllMsgSessions[0].MessagingEndUserId;
                csc.Origin='WhatsApp';
                csc.Business_Type__c='PH';
                insert csc; 
                
                csc.ownerid=[select id,TargetQueueId from MessagingChannel where id =: AllMsgSessions[0].MessagingChannelId limit 1].TargetQueueId;
                update csc;
                
                MessagingSession msgng = new MessagingSession();
                msgng.Id = AllMsgSessions[0].Id;
                msgng.CaseId = csc.Id;
                msessionsUpd.add(msgng);
                
                /*orderdetails.sCaseId= null;
				orderdetails.sIsExisting = false;
				orderdetails.sCaseNo = null;
				od.add(orderdetails);*/
            }
        }
        
            update msessionsUpd;
        }
        Catch (Exception e){
            // List<OrderDetailsOutput> od = new List<OrderDetailsOutput>();
            system.debug('--Exception--'+ e.getMessage() + '--at line no--' + e.getLineNumber());
            //return od;
            
        }
        system.debug('od----->'+od);
        return od;
        
    }
     // US 2126016 WhatsApp 2.0 Phase 2 :Modified this class for brazil Case tagging logic by Sayali Jogee : END
}