/************************************************************************************************
Name: B2C_InfoTipCaseSafetyCheck
Copyright © Philips
=================================================================================================
Purpose: Validaiton Safety key based on email subject and description
=================================================================================================

Test Class: B2C_InfoTipCaseSafetyCheck
History 
VERSION     AUTHOR       	 DATE            			DETAIL					
1.0         Nithin Vemula    28/07/2025       			Initial Creation (US-3862886)

************************************************************************************************/
public with sharing class B2C_InfoTipCaseSafetyCheck {

    public class SafetyCheckInput {
        @InvocableVariable
        public String country;

        @InvocableVariable
        public String description;

        @InvocableVariable
        public String subject;
    }

    public class SafetyCheckOutput {
        @InvocableVariable
        public Boolean isSafety;
    }

    @InvocableMethod(label='Verify Safety Check' description='Checks if the case passes safety validation based on country and language keywords')
    public static List<SafetyCheckOutput> verifySafetyCheck(List<SafetyCheckInput> inputs) {
        List<SafetyCheckOutput> results = new List<SafetyCheckOutput>();

        for (SafetyCheckInput input : inputs) {
            SafetyCheckOutput output = new SafetyCheckOutput();       
            string consumerInput = input.subject + ' , ' + input.description;
            output.isSafety = checkSafety(input.country, consumerInput);
            results.add(output);
        }

        return results;
    }

    private static Boolean checkSafety(String country, String consumerInput) {
        String language;
        Boolean issafety = false;
		if(consumerInput == null || consumerInput == '')
        return issafety;
        
        if (String.isNotBlank(country) && country!=null) {
            List<B2C_MIAW_Setting__mdt> mdList = [SELECT Id, Country__c, Language__c FROM B2C_MIAW_Setting__mdt WHERE Country__c = :country AND Language__c !=NULL LIMIT 1];
            if (!mdList.isEmpty()) {
                language = mdList[0].Language__c;
            }
        }
        if (language == null){
			return issafety;
        }
	
        List<String> safetyKeywords = new List<String>();
        if (String.isNotBlank(language)) {
            Safety_Word_By_Language__c strKey = Safety_Word_By_Language__c.getValues(language);
            if (strKey != null && strKey.Name != null) {
                safetyKeywords.addAll((strKey.Word_Set_1__c + ',' + strKey.Word_Set_2__c + ',' + strKey.Word_Set_3__c + ',' + strKey.Word_Set_4__c + ',' + strKey.Word_Set_5__c + ',' 
                                      + strKey.Word_Set_6__c + ',' + strKey.Word_Set_7__c + ',' + strKey.Word_Set_8__c + ',' + strKey.Word_Set_9__c + ',' 
                                      + strKey.Word_Set_10__c + ',' + strKey.Word_Set_11__c  + ',' + strKey.Word_Set_12__c  + ',' + strKey.Word_Set_13__c  + ',' 
                                      + strKey.Word_Set_14__c + ',' + strKey.Word_Set_15__c).toLowerCase().split(','));
            }
        }

        for (String strW : safetyKeywords) {
            List<String> wordList = new List<String>();
            wordList.addAll(strW.split('\\+'));

            Map<String, Boolean> multiWords = new Map<String, Boolean>();

            for (String word : wordList) {
                String spcChar = word.replace('^', ' ');
                if(consumerInput!=null && consumerInput.toLowerCase().contains(spcChar) && spcChar != '')
                {
                    multiWords.put(spcChar, true);
                }
                
                else {
                    multiWords.put(spcChar, false);
                }
            }

            if (multiWords.values().contains(false)) {
                issafety = false;
            } else {
                issafety = true;
                break;
            }
        }

        return issafety;
    }
}