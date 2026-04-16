/************************************************************************************************
Name: B2C_Enhanced_bot2messagingsession
Copyright © Philips
=================================================================================================
Purpose: Validaiton Safety key in Messaging session and assign the case to Agent.
=================================================================================================

Test Class: B2C_Enhanced_bot2messagingsession_Test , Method: B2C_Enhanced_bot2messagingsession_Test
History 
VERSION     AUTHOR       ModifiedDATE     USNO			DETAIL					
1.1			Shrivatsa S	 29/OCT/2024	 2944502		SIMP : Whatsapp_Enhanced_Same_as_Standard
1.2			Vedha S		13/Feb/2024		3605134   		Deflected should be true for Autoclosed cases and update false whenever case is re-opened cases.
************************************************************************************************/
public Without Sharing class B2C_Enhanced_bot2messagingsession {
    
    public class chatBotOutput{
        @InvocableVariable (required=true)
        public Boolean isUpdated;
                
        @InvocableVariable ()
        public String mccCase;
    }
    
    //Invocable variables which will take the value from Bot to this apex
    public class chatBotInput{
        @InvocableVariable(label='Enhanced Messaging session Id' required=true)
        public Id messagingsessionId;
        
        @InvocableVariable(label='Enhanced End User ID')
        public Id endUserId;   
        
        @InvocableVariable(label='Enhanced Channel Name')
        public String Channel_Name;
        
        @InvocableVariable(label='Enhanced isSafety')
        public Boolean isSafety;  
        //3016649
        @InvocableVariable(label='Enhanced Old_CaseNumber')
        public String Old_CaseNumber; 
        
        @InvocableVariable(label='Enhanced isOld_Case')
        public Boolean isOld_Case;
        
        //3382992 copy the existing open case ownerid
        @InvocableVariable(label='Enhanced Old_CaseOwner')
        public String Old_CaseOwner;
        
    }
    
    @InvocableMethod(label='Enhanced Update MS')    
    public static list<chatBotOutput> checkMS(List<chatBotInput> details){
        
        List<chatBotOutput> copList = new List<chatBotOutput>();
        chatBotInput od = new chatBotInput();
        String waCountry;
        List<Case> casRec = new List<Case>();
        List<Case> casRec1 = new List<Case>();
        List<Case> caseList = new List<Case>();
        
        try{ 
        
        if(details != null && details.size() > 0){
            od = details[0];            
        }
        
        MessagingEndUser MSuser = [select id,Name,contactid,accountid,
                                   (select id,caseid,MessagingChannelId,ChannelType from MessagingSessions  
                                    where id =:od.messagingsessionId limit 1)                                    
                                   from MessagingEndUser where id=:od.endUserId limit 1];
        
        MessagingSession MS = MSuser.MessagingSessions;
         Boolean isMCC = False; //3417068
        
        
            if(od.isOld_Case){ //3016649
                chatBotOutput cop = new chatBotOutput();
                
                MS.caseid=od.Old_CaseNumber;
                update MS;            
                
                //3417068
                isMCC = getisMCC(od.Old_CaseNumber);
                     
                Case updateCase = new Case(ID=od.Old_CaseNumber);
                updateCase.Status = 'In Progress';  
                updateCase.Deflected__c = false; //Deflected should be false , if case get re-opens
                
                if(!isMCC){
                    updateCase.ownerid=[select id,FallbackQueueId from MessagingChannel where id =: MS.MessagingChannelId limit 1].FallbackQueueId;
                	cop.mccCase = 'Care'; 
                }else{
                    cop.mccCase = 'MCC'; 
                }
                //3417068
                update updateCase;   
                             
                cop.isUpdated = False;
                //copy the existing open case ownerid
                copList.add(cop);            
            }  
            else{
                if(od.Channel_Name != null){            
                    wa_Channel_vs_Country__c MappingRecords = wa_Channel_vs_Country__c.getValues(od.Channel_Name);
                    waCountry = MappingRecords.Country__c;
                } 
                caseList = [select id,status,accountid,account.PersonContactId,contactid,B2C_Messaging_User__c,OwnerID,Owner.Name from case 
                            where B2C_Messaging_User__c =: od.endUserId and CreatedDate=LAST_90_DAYS order by CreatedDate desc];
                
                //calling DB once and running forloop 
                for(Case csrd : caseList){
                    if(csrd.status !='Closed'){ //only not closed
                        casRec.add(csrd);
                        break;
                    }
                }
                
                for(Case csrd : caseList){
                    if(csrd.accountid != null ){ //Closed and Not closed cases enters
                        casRec1.add(csrd);
                        break;
                    }
                } 
                chatBotOutput cop = new chatBotOutput();
                
                if(!casRec.isempty()){                
                    casRec[0].WA_Country__c = waCountry;
                    //2944502: 11-Jan-2024: Vedha S: START
                    casRec[0].Potential_Safety_Case__c = od.isSafety;
                    //2944502: 11-Jan-2024: Vedha S: END
                    update casRec[0];               
                    
                    // Associating the existing case to Messaging Session
                    MS.caseid=casRec[0].id;                    
                    update MS;               
                    
                    if(casRec[0].accountid != null && MSuser.accountid == null)
                    {
                        MSuser.accountid=casRec[0].accountid;
                    }
                    if(casRec[0].account.PersonContactId != null && MSuser.ContactId == null)
                    {
                        MSuser.ContactId=casRec[0].account.PersonContactId;
                    }
                    Update MSuser;

                    //3417068
                    isMCC = getisMCC(casRec[0].Id);
                     
                    //Updating ChatBot Output variable to False if messaging user have existing case
                    cop.isUpdated = false;

                    if(!isMCC){
                        cop.mccCase = 'Care'; //3417068
                    }else{
                        cop.mccCase = 'MCC'; //3417068
                    }
                    copList.add(cop);
                } 
                else{     
                    //Updating ChatBot Output variable to True if messaging user with no case
                    if(!casRec1.isempty())
                    {
                        if(casRec1[0].accountid != null && MSuser.accountid == null)
                        {
                            MSuser.accountid=casRec1[0].accountid;
                        }
                        if(casRec1[0].account.PersonContactId != null && MSuser.ContactId == null)
                        {
                            MSuser.ContactId=casRec1[0].account.PersonContactId;
                        }
                        Update MSuser;
                    }
                    
                    //Creating New case if messaging user with no case
                    case cs = new case();
                    cs.status='New';
                    cs.WA_Country__c = waCountry;
                    if(!casRec1.isempty()){
                        if(casRec1[0].accountid != null)
                        {
                            cs.AccountId= casRec1[0].accountid;
                        }                  
                    }
                    cs.B2C_Messaging_User__c=od.endUserId;
                    cs.Origin = MS.ChannelType;
                    cs.Business_Type__c='PH';
                    //2944502
                    cs.Potential_Safety_Case__c = od.isSafety;
                    insert cs;
                    
                    CS.ownerid=  [select id,FallbackQueueId from MessagingChannel where id =: MS.MessagingChannelId limit 1].FallbackQueueId;
                    update CS;
                    
                    // Associating the new case to Messaging Session
                    MS.CaseId=cs.id; 
                    update MS;
                    cop.mccCase = 'Care'; //3417068 copy the existing open case ownerid
                    cop.isUpdated = true;
                    copList.add(cop);
                }
            }
        }
        catch(Exception e)
        {   
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'B2C_Enhanced_bot2messagingsession', Message_Body__c = 'CheckMS', Error_Status__c = 'New', Error_Description__c = e.getMessage()+' '+e.getStackTraceString());
            insert errLogRec;            
        }        
        return copList;       
    }
    
    //3417068
    public Static Boolean getisMCC(Id caseId){
        Boolean isMCC = False;
        List<CaseHistory> caseHisLst = new List<CaseHistory>();
        caseHisLst = [select id,OldValue, NewValue, CaseId from CaseHistory 
                        where CaseId =: caseId AND Case.Origin = 'WhatsApp' AND field = 'Owner'];
                    
        for(CaseHistory CaseHis : caseHisLst){
            if(String.valueOf(CaseHis.OldValue).contains('MCC') || String.valueOf(CaseHis.NewValue).contains('MCC')){
                isMCC = True;
            }
        }
        return isMCC;
    }
}