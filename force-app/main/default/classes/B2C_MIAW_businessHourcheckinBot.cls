/***************************************************************************************************************************
Name: B2C_MIAW_businessHourcheckinBot
Test Class:  B2C_MIAW_businessHourcheckinBot_Test
Copyright © Philips
============================================================================================================================
Purpose: This class will check country business hours and sends outside busness hour messages with respective channels. 

============================================================================================================================
History
VERSION     AUTHOR                  DATE             
1.0         Naresh Chenikkayala     27-March-2025   
***************************************************************************************************************************/

public without sharing class B2C_MIAW_businessHourcheckinBot {
    public class BotInput {
        @InvocableVariable (label='Business Hours')
        public String BusinessHours;
        
        @InvocableVariable (label='Messaging Session' required=true)
        public String MsgSession;
    }
    
    public class BotOutput {
        @InvocableVariable (required=true)
        public boolean MsgOutput ;
        @InvocableVariable 
        public String MsgOBHMsg ;
        @InvocableVariable 
        public String MsgWLMsg ;
        @InvocableVariable 
        public String MsgTransfer ;
        @InvocableVariable 
        public String ReopenMsg;
    }
    
    @InvocableMethod(label='Get Business Hours MIAW') 
    public static List<botOutput> checkHours(List<botInput> messChan) {
        botInput msg = new botInput();
        
        if(messChan.size() > 0){
            msg = messChan[0];
        }
        MessagingSession ms = [select id,StartTime,isOutOfBusinessHour__c , Country__c, ChannelType,Case.B2C_ProductCatelog__c  from MessagingSession where id=:msg.MsgSession];
        string country  = ms.Country__c;
        string channelType = ms.ChannelType;
        String ptoductType = ms.CaseId != null ?  ms.Case.B2C_ProductCatelog__c : 'None';
        system.debug('ptoductType:'+ptoductType);
        system.debug('country :'+country );
        system.debug('channelType :'+channelType );
        list<B2C_MIAW_Setting__mdt> miawSetting = [SELECT id, country__c, BusinessHours__c, OOBH_Msg__c, Transfer_Msg__c,  Product_Type__c, Welcome_Msg__c , Reopen_Msg__c  
                                            		FROM B2C_MIAW_Setting__mdt 
                                            		WHERE country__c =:country AND Channel_Type__c=:channelType AND Product_Type__c =: ptoductType  limit 1];
        
        string countryBH = miawSetting[0].BusinessHours__c;
        system.debug(countryBH);
        BusinessHours bh = [select id from BusinessHours where name=:countryBH limit 1];
        
        Datetime dt = DateTime.now();
        system.debug('dt-->' +dt);
        Boolean isWithin= BusinessHours.isWithin(bh.id,dt);
        system.debug('isWithin---> ' +isWithin);
      
        if(isWithin == false) {
            ms.isOutOfBusinessHour__c = true;
            try {
                update ms;
            } catch(Exception e) {
                 system.debug('--Exception--'+ e.getMessage() + '--at line no--' + e.getLineNumber());
            }
        }
        
        List<botOutput> msgOptList = new List<botOutput>();
        botOutput msgOpt = new botOutput();
        msgOpt.MsgOutput=isWithin;
        msgOpt.MsgOBHMsg=miawSetting[0].OOBH_Msg__c;
        msgOpt.MsgWLMsg=miawSetting[0].Welcome_Msg__c;
        msgOpt.MsgTransfer=miawSetting[0].Transfer_Msg__c;
        msgOpt.ReopenMsg = miawSetting[0].Reopen_Msg__c; 
        msgOptList.add(msgOpt);
        system.debug('msgOptList-->' +msgOptList);
        return msgOptList;        
    }
}