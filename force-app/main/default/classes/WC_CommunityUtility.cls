public without sharing class WC_CommunityUtility {  
    public static final string  repairCode ='Repair Code'; 
    public static final string  sectionCode ='Section Code'; 
    public static final string  defectCode ='Defect Code'; 
    public static final string  symptomCode ='Symptom Code'; 
    public static final string  conditionCode ='Condition Code'; 

     // Method returning IRIS Coding 
    @AuraEnabled(cacheable=true)
    public static List<WC_IRIS_Codes__c> getIRISCode() {
        string currentUserLang=UserInfo.getLocale().split('_')[0];
        List<WC_IRIS_Codes__c> codeList = [SELECT Id,Name,WC_Code_Type__c,WC_Language__c,WC_Code_Description__c,WC_Code__c,WC_Comments__c,Preference__c FROM
                                           WC_IRIS_Codes__c WHERE WC_Language__c=:currentUserLang ORDER BY Preference__c DESC,WC_Code__c ASC Limit 5000];
        System.debug('codeList--'+codeList);
        return codeList;
    }
    
     @AuraEnabled(cacheable = true)
    public static List<CodeWrapper> getIRISCodeResultLWC(string claimId){
        List<CodeWrapper> result = new List<CodeWrapper>();
        string currentUserLang=UserInfo.getLocale().split('_')[0];
        Map<String,WC_IRIS_Codes__c> irisCodeMap = new Map<String,WC_IRIS_Codes__c>();
        Map<String,Schema.SObjectField> mfields = Schema.WC_Claim__c.SObjectType.getDescribe().fields.getMap();
        String fields = 'WC_Symptom__c,WC_Condition__c,WC_Section__c,WC_Defect__c,WC_Repair__c';
        WC_Claim__c clm = new WC_Claim__c();
        if(!string.IsBlank(claimId)){
            clm= [Select Id,WC_Symptom__c,WC_Section__c,WC_Defect__c,WC_Repair__c,WC_Condition__c from WC_Claim__c where Id =:claimId];
        }
        List<WC_IRIS_Codes__c> codelist=[Select Id,Name,WC_Code_Type__c,WC_Language__c,WC_Code_Description__c,
                                         WC_Code__c,WC_Comments__c,Preference__c FROM WC_IRIS_Codes__c 
                                         WHERE WC_Language__c=:currentUserLang AND
                                         ((WC_Code__c=:clm.WC_Symptom__c AND WC_Code_Type__c=:symptomCode)
                                          OR (WC_Code__c=:clm.WC_Condition__c AND WC_Code_Type__c=:conditionCode) OR
                                          (WC_Code__c=:clm.WC_Section__c AND WC_Code_Type__c=:sectionCode) OR 
                                          (WC_Code__c=:clm.WC_Repair__c AND WC_Code_Type__c =:repairCode) OR 
                                          (WC_Code__c=:clm.WC_Defect__c AND WC_Code_Type__c =:defectCode)) ];
        
        if(codelist.size()>0){
            for(WC_IRIS_Codes__c rec : codelist){
                irisCodeMap.put(rec.WC_Code_Type__c,rec);                                 
            } 
        }
        try{
                for(string rec : fields.split(',')){
                    CodeWrapper codeWrapper = new CodeWrapper();
                    codeWrapper.codeType = mfields.get(rec).getDescribe().getLabel();
                    if(rec == 'WC_Symptom__c'){
                        codeWrapper.code = irisCodeMap.get(symptomCode) != null ? irisCodeMap.get(symptomCode).WC_Code__c +'-'+ irisCodeMap.get(symptomCode).WC_Code_Description__c : ''; 
                        codeWrapper.description = irisCodeMap.get(symptomCode) != null ? irisCodeMap.get(symptomCode).WC_Comments__c : '';
                    }
                    if(rec == 'WC_Condition__c'){
                        codeWrapper.code = irisCodeMap.get(conditionCode) !=null ? irisCodeMap.get(conditionCode).WC_Code__c +'-'+irisCodeMap.get(conditionCode).WC_Code_Description__c : '';
                        codeWrapper.description = irisCodeMap.get(conditionCode) !=null ? irisCodeMap.get(conditionCode).WC_Comments__c : '';
                    }
                    if(rec == 'WC_Repair__c'){
                        codeWrapper.code = irisCodeMap.get(repairCode) !=null ? irisCodeMap.get(repairCode).WC_Code__c +'-'+ irisCodeMap.get(repairCode).WC_Code_Description__c : ''; 
                        codeWrapper.description = irisCodeMap.get(repairCode) != null ? irisCodeMap.get(repairCode).WC_Comments__c : '';
                    }
                    if(rec == 'WC_Section__c'){
                        codeWrapper.code =  irisCodeMap.get(sectionCode) !=null ? irisCodeMap.get(sectionCode).WC_Code__c +'-'+irisCodeMap.get(sectionCode).WC_Code_Description__c : ''; 
                        codeWrapper.description = irisCodeMap.get(sectionCode) !=null ? irisCodeMap.get(sectionCode).WC_Comments__c :'';
                    }
                    if(rec == 'WC_Defect__c'){
                        codeWrapper.code = irisCodeMap.get(defectCode) !=null ? irisCodeMap.get(defectCode).WC_Code__c +'-'+irisCodeMap.get(defectCode).WC_Code_Description__c : '';
                        codeWrapper.description = irisCodeMap.get(defectCode)!= null  ? irisCodeMap.get(defectCode).WC_Comments__c : '';
                    }
                    result.add(codeWrapper);
                }
        }
        catch(Exception ex){
            System.debug('ex----'+ex.getLineNumber());
            
        }
        return result;
        
    }
    
    Public class CodeWrapper {
        @AuraEnabled Public String codeType { get; set; }
        @AuraEnabled Public String code { get; set; }
        @AuraEnabled Public String description { get; set; }
    }    
    
     // Method returning news Records 
    @AuraEnabled(cacheable=true)
    public static List<WC_News__c> getNews() {
        List<string> countryStr=new List<string>(); 
        string typeG='Global';
        string typeL='Local';
        user userCountry=[select Id,AccountId,Account.WC_Country__c from user where Id =:UserInfo.getUserId()];
		List<WC_Claimer_Configuration__c> claimerConfig=[Select Id,WC_Account_Claimer__c,WC_Country__c from WC_Claimer_Configuration__c
                                                         where WC_Account_Claimer__c=:userCountry.AccountId];
        if(claimerConfig.size()>0){
            for(WC_Claimer_Configuration__c rec :claimerConfig){
                if(rec.WC_Country__c!=null){
                    countryStr.add(rec.WC_Country__c);
                }
            }
        }
        if(!string.isBlank(userCountry.Account.WC_Country__c)){
            countryStr.add(userCountry.Account.WC_Country__c);
        }
        String value = '(\'' + String.join(countryStr, '\',\'') + '\')';
        string queryStr= 'Select Id,WC_Type__c,WC_Subject__c,WC_Body__c,WC_Country__c from WC_News__c where WC_Archival_Date__c  >TODAY AND WC_Activation_Date__c <= TODAY AND (WC_Type__c =:typeG OR (WC_Type__c =:typeL AND WC_Country__c INCLUDES'+ value +'))Order By CreatedDate DESC';
        List<WC_News__c> newsList =DataBase.query(queryStr); 
        return newsList; 
    }
    //This function is used to get Label transaltion from given string
    public static map<string,object> getLabelUtility(String strObjName,String strfieldList) {
        map<string,object> fieldLabelMap= new Map<string,object>();
    	map<String,Schema.SObjectField> mfields = Schema.getGlobalDescribe().get(strObjName).getDescribe().fields.getMap();
            for(string rec : strfieldList.split(',')){
                fieldLabelMap.put(rec,mfields.get(rec).getDescribe().getLabel());
            }    
        return fieldLabelMap;
    } 
    
    //This function is used to get specific picklist value translation from a particular object and field name
    public static Map<String, object> getPicklistTranslations(String objectName, String fieldName, List<String> lstForTranslation){
        Map<String, object> translatedValues = new Map<String, String>();

        try {
            // Get the describe information for the object
            Schema.SObjectType objType = Schema.getGlobalDescribe().get(objectName);
            Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
            
            // Get the describe information for the picklist field
            Schema.DescribeFieldResult fieldDescribe = objDescribe.fields.getMap().get(fieldName).getDescribe();
            
            // Get picklist values
            for (Schema.PicklistEntry entry : fieldDescribe.getPicklistValues()) {
                if(lstForTranslation.contains(entry.getValue())){
                	translatedValues.put(entry.getValue(),entry.getLabel());
                }
            }
        } catch (Exception e) {
            System.debug('Error fetching picklist translations: ' + e.getMessage());
        }

        return translatedValues;
    }

}