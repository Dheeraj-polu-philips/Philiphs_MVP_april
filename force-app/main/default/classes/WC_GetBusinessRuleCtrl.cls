public without sharing class WC_GetBusinessRuleCtrl {
  @InvocableMethod(callout=true label='Get Rule Result')   
    public static List<Results> showBRRules(List<InputVariable> inputVar){
    
        String profileName=[Select Id,Name from Profile where Id=:userinfo.getProfileId()].Name;
        inputVariable input;
        for(inputVariable rec : inputVar){
            input=rec;
        }
        String recordId = input.claimId;
        List<WC_BR_Config_Setting__mdt> refusedList = new List<WC_BR_Config_Setting__mdt> ();
        List<WC_BR_Config_Setting__mdt> rejectedList = new List<WC_BR_Config_Setting__mdt> ();
        List<WC_BR_Config_Setting__mdt> reviewedList = new List<WC_BR_Config_Setting__mdt> ();
        List<WC_BR_Config_Setting__mdt> acceptedList = new List<WC_BR_Config_Setting__mdt> ();
        List<Results> resultList = new List<Results>();
        Map<string,WC_BR_Config_Setting__mdt> ruleResult = new Map<string,WC_BR_Config_Setting__mdt>();
        List<String> fields=new List<String>();
        for(Schema.FieldSetMember fld :SObjectType.WC_Claim__c.FieldSets.WC_BR_Field_Set.getFields()) {
            fields.add(fld.getFieldPath());
        }
        String query = 'select WC_Claim_Country__c, ' + String.join(fields, ', ') + ' from WC_Claim__c where id =:recordId';
        SObject records = Database.query(String.escapeSingleQuotes(query));
        // Need a country for filtring the data 
        List<WC_BR_Config_Setting__mdt> activeRuleList=[Select Id,WC_Country__c,WC_Result__c,WC_Rule_Desc_Int__c,WC_Rule_Desc_Ext__c,
                                                        WC_Rule_Name__c,WC_Status__c from WC_BR_Config_Setting__mdt 
                                                        where WC_Country__c =:string.valueOf(records.get('WC_Claim_Country__c'))];
        for(WC_BR_Config_Setting__mdt record : activeRuleList){
            ruleResult.put(record.WC_Rule_Name__c,record);
        }
        
        for(String key : ruleResult.keySet()){
            String apiName = 'WC_'+key+'_Rule__c';
            if(records.get(apiName) !='Not Applicable' && records.get(apiName) !=Null ){
                WC_BR_Config_Setting__mdt wrapper = new WC_BR_Config_Setting__mdt();
                wrapper.WC_RName_Col__c = Key;
                if(profileName == 'WC_ReadOnly' || profileName == 'WC_Reviewer' || profileName == 'WC BusinessAdminProfile' || profileName == 'System Administrator'){
                    wrapper.WC_Des_Col__c = ruleResult.get(Key).WC_Rule_Desc_Int__c;
                }else{
                    wrapper.WC_Des_Col__c = ruleResult.get(Key).WC_Rule_Desc_Ext__c;
                }
                wrapper.WC_Result_Col__c = string.valueOf(records.get(apiName));
              
                if(string.valueOf(records.get(apiName)) == 'Refused'){
                    refusedList.add(wrapper);
                }else if(string.valueOf(records.get(apiName)) == 'Rejected'){
                    rejectedList.add(wrapper);
                }else if(string.valueOf(records.get(apiName)) == 'To be Reviewed'){
                    reviewedList.add(wrapper);
                }else{
                    acceptedList.add(wrapper);
                }   
            }
        }
        refusedList.addAll(rejectedList);
        refusedList.addAll(reviewedList);
        refusedList.addAll(acceptedList);
        resultList.add(new Results(refusedList));
        return resultList;
    }
    
    Public class InputVariable{
        @InvocableVariable
        public String claimId;
    }
    
    public class Results {
        @InvocableVariable
        @AuraEnabled
        public List<WC_BR_Config_Setting__mdt> output;    // *** Apex-Defined Class Descriptor Name ***
        public Results(List<WC_BR_Config_Setting__mdt> res) {this.output = res;}
    }    
}