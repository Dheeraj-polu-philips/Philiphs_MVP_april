/************************************************************************************************
Name: B2C_SafetyKeywordCheck
Copyright © Philips
=================================================================================================
Purpose: Validaiton Safety key in Messaging session and assign the case to Agent.
=================================================================================================

Test Class: B2C_SafetyKeywordCheck , Method: B2C_SafetyKeywordCheckTest
History 
VERSION     AUTHOR       DATE           USNO		DETAIL					
1.0         Vedha S     03/10/2023       			This class will validate Safety key on Messaging Session.
1.1         Vedha S     17/06/2024      3201127		PIL : WhatsApp - Enable existing safety key identification apex logic in APAC Bot
1.2			Vedha S 	01/08/2024		3224120		PIL : WhatsApp Rollout for LATAM - Argentina
1.3         Vedha S     08/10/2024      3422587Bug  Case is not associated with Messaging session for images send directly
************************************************************************************************/
public Without Sharing class B2C_SafetyKeywordCheck {
    
    //Shared a class access in sfdc.chatbot.service.permset
    public class chatBotOutput{
        @InvocableVariable (required=true)
        public Boolean isSafety = FALSE;
        
         @InvocableVariable(label='original Input') 
        public String originalInput;
    }
    
    public class chatBotInput{
        @InvocableVariable(label='Customer Input') // removed required=true to fix 3422587Bug
        public String lastCustomerInput;
        
        @InvocableVariable(label='Messaging session Id' required=true)
        public Id messagingsessionId;
        
        @InvocableVariable(label='originalInputMsg')
        public String originalInputMsg;
        
        @InvocableVariable(label='Channel Name')    
        public String channelName;
        
        @InvocableVariable(label='country')
        public String country;
    }  
    
    @InvocableMethod(label='SafetyKey Check')    
    public static list<chatBotOutput> checkMSKey(List<chatBotInput> details){
        
        String msgChannelName;
        //String consumerInput = details[0].lastCustomerInput;
        
         String consumerInput = details[0].lastCustomerInput +  (details[0].originalInputMsg != null ? details[0].originalInputMsg : '');
         system.debug('consumerInput-->'+consumerInput);
        
        //MIAW-Safety Check Start
        system.debug('outside if-->');
        if(details[0].channelName == 'Philips Chat Messaging Channel LT') {
            system.debug('inside if-->'+details[0].country.toLowerCase());
            String language = [Select id, country__c, language__c,IsBotRequired__c from B2C_MIAW_Setting__mdt where country__c=: details[0].country.toLowerCase() and Channel_Name__c = 'Philips Chat Messaging Channel LT' limit 1].language__c;
            msgChannelName = language;
        }
        //MIAW-Safety Check End
        else {
            //Custom setting
            wa_Channel_vs_Country__c mappingRecords = wa_Channel_vs_Country__c.getValues(details[0].channelName);
            if(mappingRecords!= null && mappingRecords.Country__c == 'AR'){
                msgChannelName = 'ARG';
            }  else if(mappingRecords!= null){
                msgChannelName = mappingRecords.Country__c;
            }
        }
        
        List<String> safetykeywrds= new List<String>();
        if(msgChannelName != ''){
            Safety_Word_By_Language__c strKey = Safety_Word_By_Language__c.getValues(msgChannelName); 
            if(strKey != NULL && strKey.Name != NULL ){ //&& strKey.Name == channelFrenchOnly
                safetykeywrds.addAll((strKey.Word_Set_1__c + ',' + strKey.Word_Set_2__c + ',' + strKey.Word_Set_3__c + ',' + strKey.Word_Set_4__c + ',' + strKey.Word_Set_5__c + ',' + strKey.Word_Set_6__c + ',' + strKey.Word_Set_7__c + ',' + strKey.Word_Set_8__c + ',' + strKey.Word_Set_9__c + ',' + strKey.Word_Set_10__c + ',' + strKey.Word_Set_11__c + ',' + strKey.Word_Set_12__c + ',' + strKey.Word_Set_13__c + ',' + strKey.Word_Set_14__c + ',' + strKey.Word_Set_15__c).toLowerCase().Split(','));   
            }
        }
        
        List<chatBotOutput> copList = new List<chatBotOutput>(); 
        chatBotOutput cop = new chatBotOutput();        
        
        for(String strW : safetykeywrds){   
            List<String> wordList = new List<String>();
            wordList.addall(strW.split('\\+'));
            system.debug('WordList-->'+wordList);
            
            Map<String,Boolean> multiWords = new Map<String, Boolean>();
            
            for(String word: wordList){	
                String spcChar =  word.replace('^',' '); //contains(rust) / equals(rust)    
                if((consumerInput.toLowerCase()).contains(spcChar) && spcChar != ''){  
                    multiWords.put(spcChar,true);
                }
                else{
                    multiWords.put(spcChar,false); 
                } 
            }           
            if(multiWords.values().contains(false)){
               cop.issafety = false;
            }
            else{
                cop.issafety = TRUE;
                break;
            }            
        }        
        copList.add(cop); 
        return copList;
    }    
}