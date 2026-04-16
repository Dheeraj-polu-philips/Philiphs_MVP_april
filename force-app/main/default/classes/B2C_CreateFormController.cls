public without sharing class B2C_CreateFormController {
    @AuraEnabled
    public static Id createCaseActionMethod(String caseJSON){
        Id caseId;
        Case caseValues;
        caseValues = String.isNotBlank(caseJSON) ? (Case) JSON.deserialize(caseJSON, Case.class) : NULL;
        caseId = createCaseMethod(caseValues);
        return caseId;
    }
    public static Asset getAsetCheckMethod(Date purchDate, String accId, Id prodId, String serialNo) {
        if(String.isNotBlank(accId) && String.isNotBlank(prodId) && ( purchDate != NULL || String.isNotBlank(serialNo) )){
            String query = 'SELECT Id,AccountId,Product2Id,SerialNumber,PurchaseDate FROM Asset WHERE Product2Id =:prodId AND AccountId =:accId ';
            String purchDateStr='AND PurchaseDate =:purchDate ';
            String serialNoStr='AND SerialNumber =:serialNo ';
            String orderByStr='ORDER BY LastModifiedDate DESC LIMIT 1';
            if(purchDate != NULL &&  String.isNotBlank(serialNo)){
                query += purchDateStr + serialNoStr;
            }else if(purchDate != NULL && String.isBlank(serialNo)){
                query += purchDateStr;
            }else if(purchDate== NULL && String.isNotBlank(serialNo)){
                query += serialNoStr;
            }
            query += orderByStr;
            List<Asset> astList  = dataBase.query(query);
            if(astList.size()>0)
                return astList[0];
        }
        return null;
    }
    public static Date convertToDateMethod(String dateString) {
        if (validDateFormat(dateString)) 
            return Date.valueOf(dateString);
        return null;
    }
    public static Boolean validDateFormat(String dateString) {
        if(String.isNotBlank(dateString)){
            String str = dateString;
            String dateFormatPattern = '\\d{4}-\\d{2}-\\d{2}'; // Regex pattern for YYYY-MM-DD format
            Pattern p = Pattern.compile(dateFormatPattern);
            Matcher pm = p.matcher(str);
            return pm.matches();
        }
        return false;
    }
    @AuraEnabled
    public static pageRefDataWrap accBasedOnPageRefId(String pageRefId, String prodId, String assetPurchDate, String assetSerialNo) {
        pageRefDataWrap astWrapData = new pageRefDataWrap();
        String objName = getObjectTypeName(pageRefId);
        if(objName != NULL && objName == 'Account'){
            astWrapData.accRecId = pageRefId;
            Date purchDate;
            Asset assetData;
            purchDate = String.isNotBlank(assetPurchDate) ? convertToDateMethod(assetPurchDate) : NULL;
            if(String.isNotBlank(prodId) && (purchDate != NULL || String.isNotBlank(assetSerialNo))){
                assetData = getAsetCheckMethod(purchDate, pageRefId, prodId, assetSerialNo);
            }
            if(assetData != NULL){
                astWrapData.astRecord = assetData;
            }
        }else if(objName != NULL && objName == 'Asset'){
            List<Asset> astLst = [SELECT Id,SerialNumber,PurchaseDate,
                                  Product2Id,Product2.Name,Product2.Group_Code__c,Product2.Category_Code__c,Product2.SubCategory_Code__c,Product2.Medical_Device__c,
                                  AccountId, Account.PersonMobilePhone, Account.FirstName, Account.LastName, Account.PersonOtherCountryCode, Account.Salutation, Account.Permission_Granted__c, Account.PersonEmail, Account.Gender__c, Account.Language__c, Account.Other_Email__c 
                                  FROM Asset WHERE Id =:pageRefId];            
            if(astLst.size()>0){
                astWrapData.astRecord = astLst[0];
                if(astLst[0].Product2Id != NULL){
                    Product2 prodData = new Product2();
                    prodData.Id = astLst[0].Product2Id;
                    prodData.Name = astLst[0].Product2.Name;
                    prodData.Group_Code__c = astLst[0].Product2.Group_Code__c;
                    prodData.Category_Code__c = astLst[0].Product2.Category_Code__c;
                    prodData.SubCategory_Code__c = astLst[0].Product2.SubCategory_Code__c;
                    prodData.Medical_Device__c = astLst[0].Product2.Medical_Device__c;
                    astWrapData.prodRecord = prodData;
                }
                if(astLst[0].AccountId != NULL){
                    astWrapData.accRecId = astLst[0].AccountId;
                }
            }
        }
        return astWrapData;
    }
    public static String getObjectTypeName(String pageRefId) {
        if(String.isNotBlank(pageRefId)){
            Id currentRecordId = Id.valueOf(pageRefId);
            String objName = currentRecordId.getSObjectType().getDescribe().getName();
            return objName;
        }
        return null;
    }
    public static Id createCaseMethod(Case caseData) {
        if(caseData != NULL){
            Database.DMLOptions dmlOpts = new Database.DMLOptions();
            dmlOpts.assignmentRuleHeader.useDefaultRule = true;
            caseData.setOptions(dmlOpts);
            insert caseData;
            return caseData.Id;
        }
        return null;
    }
   
    public class pageRefDataWrap{
        @AuraEnabled
        public String accRecId{get;set;}
        @AuraEnabled
        public Asset astRecord{get;set;}
        @AuraEnabled
        public Product2 prodRecord{get;set;}
    }
        /*
    @Description  : US-3133671: This class method in  Case B2C_CaseTrigger which summarize the totaltime spent from B2C_Case_Time_Tracker__c records
    @Author       : Nandan S
    @Param        : Map of New Case
    */
    public static void timeTrackerSummaryCalc(Map<Id,Case> csMap) {
        if(!csMap.isEmpty()){
            List<AggregateResult> groupedResults = new List<AggregateResult>();
            groupedResults = [SELECT SUM(B2C_Time_Spent_Hours__c) spentHours, B2C_Case__c, B2C_New_Value__c from B2C_Case_Time_Tracker__c where B2C_Case__c!= NULL AND B2C_Case__c IN : csMap.KeySet() and B2C_Type__c ='Status' group by B2C_Case__c, B2C_New_Value__c order by B2C_Case__c]; 
            Case cs;
            Decimal inProgressVal = 0.0;
            Decimal totalSpentHours = 0.0;
            String prevCase;
            for(AggregateResult ar : groupedResults){
                cs = new Case();
                cs = csMap.get((String) ar.get('B2C_Case__c'));
                if(prevCase != (String) ar.get('B2C_Case__c')){
                    prevCase = (String) ar.get('B2C_Case__c');
                    totalSpentHours = 0.0;
                    inProgressVal = 0.0;
                }
                totalSpentHours = totalSpentHours + (Decimal) ar.get('spentHours');
                if((String) ar.get('B2C_New_Value__c') == 'New'){
                    cs.B2C_TotalTime_New__c = (Decimal) ar.get('spentHours');
                }
                else if((String) ar.get('B2C_New_Value__c') == 'In Progress' || (String) ar.get('B2C_New_Value__c') == 'Inprogress' ){
                    inProgressVal = inProgressVal + (Decimal) ar.get('spentHours');
                    cs.B2C_TotalTime_InProgress__c = inProgressVal;
                }
                else if((String) ar.get('B2C_New_Value__c') == 'Escalated'){
                    cs.B2C_TotalTime_Escalated__c = (Decimal) ar.get('spentHours');
                }
                else if((String) ar.get('B2C_New_Value__c') == 'Recall'){
                    cs.B2C_TotalTime_Recall__c = (Decimal) ar.get('spentHours');
                }
                else if((String) ar.get('B2C_New_Value__c') == 'Waiting for consumer'){
                    cs.B2C_TotalTime_WaitingConsumer__c = (Decimal) ar.get('spentHours');
                }
                else if((String) ar.get('B2C_New_Value__c') == 'To Be Assigned'){
                    cs.B2C_TotalTime_ToBeAssigned__c = (Decimal) ar.get('spentHours');
                }
                cs.B2C_Total_Time_Spent_Hours__c = totalSpentHours;
            }
        }
        
    }
    
    @AuraEnabled(cacheable=true)
    public static String getCaseDomainFromKey(String domKey){
       return String.isNotBlank(domKey) ? B2C_Domain_Key__mdt.getInstance(domKey)?.B2C_Case_Domain__c : NULL;
    }
        
}