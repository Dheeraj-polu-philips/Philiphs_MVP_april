/**
@Classname :       B2C_SymptomCodeCheck_Class
@Description :     This class is written to render data on Aura page for selecting Symptom codes for case.
@Author:           Anjali Shukla
@Last Modified:    30/06/2017
@Last Modified:    7/7/2017 @ Anjali Shukla
@Last Modified:    19/7/2017 @ Anjali Shukla
@Last Modified:    23/4/2021 @Anustup Biswal - Modified all Q&R symptom Codings SOQL to populate Symptom coding based on MAG code instead of Product SubCategory code: US1226527
@Last Modified:    14/04/2021 by Srijan Saurya - US#1183581 - First_Safety_Timestamp__c should get filled only for symptom code 1-7 and for first time only
@Last Modified:    15/01/2026 by Mehaboob Arshiya - US4094152:XCARE Simplification:[Tech] Handle products without “/ ” in the product name
**/
global inherited sharing class B2C_SymptomCodeCheck_Class {
        
/**
@Description: Wrapper class to wrap selected symptom value and list of all available values.
US 246644   
**/ 
    public class SelectOptionsWrapper{
        
        @AuraEnabled 
        public String defaultValue {get; set;}
        @AuraEnabled 
        public List<String> selectValues {get; set;}
        
        public SelectOptionsWrapper(String defaultValue, List<String> selectValues){            
            this.defaultValue = defaultValue;
            this.selectValues = selectValues;            
        }
    }
    
    /**
@Description: Wrapper class to wrap case id and the exceptions while updating case.
US 246644   
**/ 
    
    public class caseExceptionWrapper{
        @AuraEnabled 
        public String cs;
        @AuraEnabled 
        public String exceptionMessage;
        
        public caseExceptionWrapper(String cs, String exceptionMessage){            
            this.cs = cs;
            this.exceptionMessage = exceptionMessage;            
        }
    }
    
    
    /**
@Description: Method to render values in 'Select code1' field
@Param :   case ID
@return : List<String>
@Author : Anjali Shukla
**/ 
    @AuraEnabled
    public static List<String> checkCode1(Id caseId) {
        Boolean hasLangRecord = false;
        Set<String> oldValues = new Set<String>();
        String lang = UserInfo.getLanguage();
        Set<String> code1Set = new Set<String>();
        Boolean addValue = false;
        List<String> code1 = new List<String>();
        List<Q_R_Symptom_Coding__c> symptomCodeList = new List<Q_R_Symptom_Coding__c>();
        Case c = [Select Id,Case_Type__c, Product__c, Symptom_Key__c, Product_Category__c, Product_Sub_Category__c,Origin, Symptom_Code_1__c, Symptom_Code_2__c, Symptom_Code_3__c, Symptom_code_required__c from Case where Id = :caseId];
        
        if(c.Symptom_code_required__c){
            List<Product2> prodDetail = [Select Id, Product_Type__c, SubCategory_Code__c, Product_Name__c, Category__c, SubCategory__c, Group__c,Main_Article_Group_Code__c from Product2 where ID = :c.Product__c];
            if(prodDetail!=null && prodDetail.size()>0)
                symptomCodeList  = [select Id, Id__c, Name, Code_1__c, Code_2__c, Code_3__c, Language__c, Next_Action__c, Product_Category_Name__c, Rationale__c, Additional_Information__c,IsActive__c,Main_Article_Group_Code__c from Q_R_Symptom_Coding__c where Main_Article_Group_Code__c =: prodDetail[0].Main_Article_Group_Code__c  and IsActive__c =:True And (Language__c =: lang or Language__c = 'en_US')  LIMIT 50000];
            //if Product doesnot have MAG code the Generic code are shown 
            
                        
            if(symptomCodeList.size()<1 && c.Product__c!=null){
                System.debug('Inside code 1 generic');
                symptomCodeList  = [select Id, Id__c, Name, Code_1__c, Code_2__c, Code_3__c, Language__c, Next_Action__c, Product_Category_Name__c, Rationale__c, Additional_Information__c,IsActive__c,Main_Article_Group_Code__c from Q_R_Symptom_Coding__c where Main_Article_Group_Code__c =:Label.B2C_Generic_Symptom_Code  and IsActive__c =:True And (Language__c =: lang or Language__c = 'en_US')  LIMIT 50000];
                
            }    
            if(symptomCodeList.size()>0){
                for(Q_R_Symptom_Coding__c qLang : symptomCodeList){
                    if(qLang.Name == c.Symptom_Key__c){
                        oldValues.add(qLang.Code_1__c);
                    } 
                    if(qLang.Language__c != 'en_US'){
                        hasLangRecord = true;                        
                    }  
                }
                
                for(Q_R_Symptom_Coding__c q : symptomCodeList){                    
                    if(hasLangRecord){                        
                        if(q.Language__c != 'en_US'){
                            code1Set.add(q.Code_1__c);
                        }
                    }
                    if(!hasLangRecord){
                        if(q.Language__c == 'en_US')
                            code1Set.add(q.Code_1__c);
                    }                        
                }
                String defaultV = checkDefaultCode1(caseId);
                
                for(String s : code1Set){
                    if(s != defaultV && defaultV != 'None')
                        addValue = true;
                }
                if (addValue == true)
                    code1Set.add(defaultV);
                
                for(String s : code1Set) {
                    code1.add(s);
                } 
                code1.sort();
            }           
        }
        return code1;
    }
    
    /**
@Description: Method to check if case already has symptom code values
@Param :   case ID
@return : Boolean
@Author : Anjali Shukla
**/ 
    @AuraEnabled
    public static Boolean checkDefault(String caseId){
        Case c = [Select Id, Product__c, Product_Category__c, Product_Sub_Category__c, Symptom_Code_1__c, Symptom_Code_2__c, Symptom_Code_3__c, Symptom_code_required__c from Case where Id = :caseId];
        if(String.isBlank(c.Symptom_Code_3__c)) {
            return false;
        }
        else
            return true;
    }
    @AuraEnabled
    public static String chekbox(String caseId){
        Case c = [Select Id,Symptom_code_required__c,Asset.SerialNumber,case.Product__r.ProductId__r.IsMedicalDevice__c  from Case where Id = :caseId];
        if(c.Symptom_code_required__c == true && c.Asset.SerialNumber != NULL ) {
            return '1';//it will populate values in picklist on symptom code
        }
        else if(c.Symptom_code_required__c == true && c.Asset.SerialNumber == NULL &&  c.Product__r.ProductId__r.IsMedicalDevice__c == true){
            return '2';//alert message
        }
        else if(c.Symptom_code_required__c == true && c.Asset.SerialNumber == NULL &&  c.Product__r.ProductId__r.IsMedicalDevice__c == false){
            
            return '1';//it will populate values in picklist on symptom code
        }
        else{
            return '3';
        }
    }
    @AuraEnabled
    public static Boolean checkboxcheck(String caseId){
        Case c = [Select Id,Symptom_code_required__c from Case where Id = :caseId];
        if(c.Symptom_code_required__c == true) {
            return true;
        }
        else
            return false;
    }
    /**
@Description: Method to render default value in 'Select code1' field
@Param :   case ID
@return : String
@Author : Anjali Shukla
**/ 
    @AuraEnabled
    public static String checkDefaultCode1(String caseId){
        String lang = UserInfo.getLanguage();
        Boolean hasLangRecord = false;
        string valueLang;
        string valueEng;
        List<Q_R_Symptom_Coding__c> symptomCodeList = new List<Q_R_Symptom_Coding__c>();
        Case c = [Select Id, Product__c, Symptom_Key__c, Product_Category__c, Product_Sub_Category__c, Symptom_Code_1__c, Symptom_Code_2__c, Symptom_Code_3__c, Symptom_code_required__c from Case where Id = :caseId];
        
        List<Product2> p = [select SubCategory_Code__c,Main_Article_Group_Code__c from Product2 where ID = :c.Product__c];
        if(p!=null && p.size()>0)
            symptomCodeList  = [select Id, Id__c, Language__c, Code_1__c, Code_2__c, Code_3__c from Q_R_Symptom_Coding__c where Name =: c.Symptom_Key__c and Main_Article_Group_Code__c =: p[0].Main_Article_Group_Code__c and IsActive__c =:True and (Language__c =: lang or Language__c = 'en_US') LIMIT 50000];
        if(symptomCodeList.size()<1) {
            symptomCodeList  = [select Id, Id__c, Language__c, Code_1__c, Code_2__c, Code_3__c from Q_R_Symptom_Coding__c where Name =: c.Symptom_Key__c and Main_Article_Group_Code__c =: Label.B2C_Generic_Symptom_Code and IsActive__c =:True and (Language__c =: lang or Language__c = 'en_US') LIMIT 50000];
        }
        
        if(String.isBlank(c.Symptom_Code_1__c)) {
            return 'None';
        }
        else{
            if(symptomCodeList.size()>0){
                for(Q_R_Symptom_Coding__c sym : symptomCodeList) {
                    if(sym.Language__c == lang){
                        hasLangRecord =true;
                        valueLang = sym.Code_1__c;
                    }
                    if(sym.Language__c == 'en_US')
                        valueEng = sym.Code_1__c;
                }
                if(hasLangRecord == true)
                    return valueLang;                
                else
                    return valueEng;
            }
            else
                return c.Symptom_Code_1__c;
        }
    }
    
    /**
@Description: Method to render default value in 'Select code2' field
@Param :   case ID
@return : List<SelectOptionsWrapper>
@Author : Anjali Shukla
**/ 
    @AuraEnabled
    public static List<SelectOptionsWrapper> checkDefaultCode2(String caseId){
        
        List<SelectOptionsWrapper> listSelectOptions = new List<SelectOptionsWrapper>();
        String lang = UserInfo.getLanguage();
        Boolean hasLangRecord = false;
        string valueLang;
        string valueEng;
        string dValue;
        String oldCode1;
        List<String> allValues = new List<String>();
        Set<String> allSetValues = new Set<String>();
        List<Q_R_Symptom_Coding__c> symptomCodeList = new List<Q_R_Symptom_Coding__c>();
        List<Q_R_Symptom_Coding__c> symptomCodeListAll = new List<Q_R_Symptom_Coding__c>();
        Case c = [Select Id, Product__c, Product_Category__c, Symptom_Key__c, Product_Sub_Category__c, Symptom_Code_1__c, Symptom_Code_2__c, Symptom_Code_3__c, Symptom_code_required__c from Case where Id = :caseId];
        
        List<Product2> p = [select SubCategory_Code__c,Main_Article_Group_Code__c from Product2 where ID = :c.Product__c];
        if(p!=null && p.size()>0)
            symptomCodeListAll  = [select Id, Id__c, Name, Language__c, Code_1__c, Code_2__c, Code_3__c from Q_R_Symptom_Coding__c where Main_Article_Group_Code__c =: p[0].Main_Article_Group_Code__c and IsActive__c =:True and (Language__c =: lang or Language__c = 'en_US') LIMIT 50000];
                
        if(symptomCodeListAll.size()<1) {
            symptomCodeListAll  = [select Id, Id__c, Name, Language__c, Code_1__c, Code_2__c, Code_3__c from Q_R_Symptom_Coding__c where Main_Article_Group_Code__c =: Label.B2C_Generic_Symptom_Code and IsActive__c =:True and (Language__c =: lang or Language__c = 'en_US') LIMIT 50000];
        }
        
        if(String.isBlank(c.Symptom_Code_2__c)) {
            dValue =  null;
        }
        else{
            if(symptomCodeListAll.size()>0){                
                for(Q_R_Symptom_Coding__c q : symptomCodeListAll){
                    if(q.Name == c.Symptom_Key__c){
                        symptomCodeList.add(q);
                    }
                }
                if(symptomCodeList.size()>0){                    
                    for(Q_R_Symptom_Coding__c sym : symptomCodeList) {
                        if(sym.Language__c == lang){
                            hasLangRecord =true;
                            valueLang = sym.Code_2__c;
                            oldCode1 = sym.Code_1__c;
                        }
                        if(sym.Language__c == 'en_US'){
                            valueEng = sym.Code_2__c;
                            oldCode1 = sym.Code_1__c;
                        }
                    }
                    for(Q_R_Symptom_Coding__c q : symptomCodeListAll){                        
                        if(q.Code_1__c == oldCode1){
                            allSetValues.add(q.Code_2__c);
                        }
                    }
                    
                    if(hasLangRecord == true){
                        dValue = valueLang;                          
                    }                                       
                    else{
                        dValue = valueEng;                       
                    }
                }}
            else{
                dValue = c.Symptom_Code_2__c;                
            }
            if(dValue == null){
                dValue = c.Symptom_Code_2__c;  
            }
            
            if(allSetValues.size() < 1) {
                allSetValues.add(c.Symptom_Code_2__c);    
            }
            
        }
        for(String s : allSetValues){
            allValues.add(s);
        }
        
        listSelectOptions.add( new SelectOptionsWrapper(dValue,allValues));           
        return listSelectOptions;
    }
    
    
    /**
@Description: Method to render default value in 'Select code3' field
@Param :   case ID
@return : List<SelectOptionsWrapper>
@Author : Anjali Shukla
**/ 
    @AuraEnabled
    public static List<SelectOptionsWrapper> checkDefaultCode3(String caseId){
        
        List<SelectOptionsWrapper> listSelectOptions = new List<SelectOptionsWrapper>();
        String lang = UserInfo.getLanguage();
        Boolean hasLangRecord = false;
        string valueLang;
        string valueEng;
        string dValue;
        String oldCode1;
        String oldCode2;
        List<String> allValues = new List<String>();
        Set<String> allSetValues = new Set<String>();
        List<Q_R_Symptom_Coding__c> symptomCodeList = new List<Q_R_Symptom_Coding__c>();
        List<Q_R_Symptom_Coding__c> symptomCodeListAll = new  List<Q_R_Symptom_Coding__c>();
        Case c = [Select Id, Product__c, Product_Category__c, Symptom_Key__c, Product_Sub_Category__c, Symptom_Code_1__c, Symptom_Code_2__c, Symptom_Code_3__c, Symptom_code_required__c from Case where Id = :caseId];
        
        List<Product2> p = [select SubCategory_Code__c,Main_Article_Group_Code__c from Product2 where ID = :c.Product__c];
        if(p!=null && p.size()>0)
            symptomCodeListAll  = [select Id, Id__c, Name, Language__c, Code_1__c, Code_2__c, Code_3__c from Q_R_Symptom_Coding__c where Main_Article_Group_Code__c =: p[0].Main_Article_Group_Code__c and IsActive__c =:True and (Language__c =: lang or Language__c = 'en_US') LIMIT 50000];
        if(symptomCodeListAll.size()<1) {
            symptomCodeListAll  = [select Id, Id__c, Name, Language__c, Code_1__c, Code_2__c, Code_3__c from Q_R_Symptom_Coding__c where Main_Article_Group_Code__c =: Label.B2C_Generic_Symptom_Code and IsActive__c =:True and (Language__c =: lang or Language__c = 'en_US') LIMIT 50000];
        }
        
        if(String.isBlank(c.Symptom_Code_3__c)) {
            dValue =  null;
        }
        else{
            if(symptomCodeListAll.size()>0){
                for(Q_R_Symptom_Coding__c q : symptomCodeListAll){
                    if(q.Name == c.Symptom_Key__c){
                        symptomCodeList.add(q);
                    }
                }
                if(symptomCodeList.size()>0){
                    
                    for(Q_R_Symptom_Coding__c sym : symptomCodeList) {
                        if(sym.Language__c == lang){
                            hasLangRecord =true;
                            valueLang = sym.Code_3__c;
                            oldCode1= sym.Code_1__c;
                            oldCode2 = sym.Code_2__c;
                        }
                        if(sym.Language__c == 'en_US'){
                            valueEng = sym.Code_3__c;
                            oldCode1= sym.Code_1__c;
                            oldCode2 = sym.Code_2__c;
                        }
                    }
                    
                    for(Q_R_Symptom_Coding__c q : symptomCodeListAll){
                        if(q.Code_1__c == oldCode1 && q.Code_2__c == oldCode2){
                            allSetValues.add(q.Code_3__c);
                        }
                    }
                    
                    if(hasLangRecord == true)
                        dValue = valueLang;
                    else
                        dValue = valueEng;
                }}
            else
                dValue = c.Symptom_Code_3__c;
        }
        if(dValue == null) {
            dValue = c.Symptom_Code_3__c;  
        }
        
        if(allSetValues.size() < 1) {
            allSetValues.add(c.Symptom_Code_3__c);    
        }
        
        for(String s : allSetValues){
            allValues.add(s);   
        }        
        listSelectOptions.add( new SelectOptionsWrapper(dValue,allValues));
        return listSelectOptions;
    }
    
    /**
@Description: Method to render all values in 'Select code2' field
@Param :   code1 selected and case ID
@return : List<String>
@Author : Anjali Shukla
**/ 
    @AuraEnabled
    public static List<String> checkCode2(String code1Selected, String caseId) {
        List<String> code2= new List<String>();
        Set<String> code2Set = new Set<String>();
        List<Q_R_Symptom_Coding__c> symptomCode2List = new List<Q_R_Symptom_Coding__c>();
        List<Q_R_Symptom_Coding__c> code2Symptom = new List<Q_R_Symptom_Coding__c>();
        case c = [Select Id, Product__c, Product_Category__c, Product_Sub_Category__c, Symptom_Code_1__c, Symptom_Code_2__c, Symptom_Code_3__c, Symptom_code_required__c from case where id =: caseId];
        String lang = UserInfo.getLanguage();
        List<Product2> p = [select SubCategory_Code__c,Main_Article_Group_Code__c from Product2 where ID = :c.Product__c]; 
        if(p!=null && p.size()>0)
            symptomCode2List  = [select Id, Id__c, Code_1__c, Code_2__c, Code_3__c, Language__c, Next_Action__c, Product_Category_Name__c, Rationale__c, Additional_Information__c from Q_R_Symptom_Coding__c where Code_1__c =: code1Selected and Main_Article_Group_Code__c =: p[0].Main_Article_Group_Code__c and IsActive__c =:True LIMIT 50000];
        if(symptomCode2List.size()<1) {
            symptomCode2List  = [select Id, Id__c, Name, Code_1__c, Code_2__c, Code_3__c, Language__c, Next_Action__c, Product_Category_Name__c, Rationale__c, Additional_Information__c,IsActive__c,Main_Article_Group_Code__c from Q_R_Symptom_Coding__c where Code_1__c =: code1Selected and Main_Article_Group_Code__c =:Label.B2C_Generic_Symptom_Code  and IsActive__c =:True And (Language__c =: lang or Language__c = 'en_US')  LIMIT 50000];            
        }
        if(symptomCode2List.size()>0){
            for(Q_R_Symptom_Coding__c code2List : symptomCode2List){
                code2Set.add(code2List.Code_2__c);
            }
        }
        code2.add('--None--');
        for(String s : code2Set) {
            code2.add(s);
            code2.sort();            
        }
        return code2;        
    }
    
    /**
@Description: Method to render all values in 'Select code3' field
@Param :  code1 selected, code2 selected and case ID
@return : List<String>
@Author : Anjali Shukla
**/ 
    @AuraEnabled
    public static List<String> checkCode3(String code2Selected, String code1Selected, String caseId) {
        List<String> code3= new List<String>();
        Set<String> code3Set = new Set<String>();
        List<Q_R_Symptom_Coding__c> symptomCode3List = new List<Q_R_Symptom_Coding__c>();
        case c = [Select Id, Product__c, Product_Category__c, Product_Sub_Category__c, Symptom_Code_1__c, Symptom_Code_2__c, Symptom_Code_3__c, Symptom_code_required__c from case where id =: caseId];
        
        List<Product2> p = [select SubCategory_Code__c,Main_Article_Group_Code__c from Product2 where ID = :c.Product__c];
        
        String lang = UserInfo.getLanguage();
        if(p!=null && p.size()>0){       
            symptomCode3List  = [select Id, Id__c, Code_1__c, Code_2__c, Code_3__c, Language__c, Next_Action__c, Product_Category_Name__c, Rationale__c, Additional_Information__c from Q_R_Symptom_Coding__c where Code_2__c =: code2Selected and Code_1__c =: code1Selected and Main_Article_Group_Code__c =: p[0].Main_Article_Group_Code__c and IsActive__c =:True LIMIT 50000]; 
        }
        if(symptomCode3List.size()<1) {
            symptomCode3List  = [select Id, Id__c, Code_1__c, Code_2__c, Code_3__c, Language__c, Next_Action__c, Product_Category_Name__c, Rationale__c, Additional_Information__c from Q_R_Symptom_Coding__c where Code_2__c =: code2Selected and Code_1__c =: code1Selected and Main_Article_Group_Code__c =:Label.B2C_Generic_Symptom_Code and IsActive__c =:True LIMIT 50000];             
        }
        if(symptomCode3List.size()>0){
            for(Q_R_Symptom_Coding__c code3List : symptomCode3List){
                code3Set.add(code3List.Code_3__c);
            }
        }
        code3.add('--None--');
        for(String s : code3Set) {
            code3.add(s);
            code3.sort();           
        }
        return code3;        
    }
    
    /**
@Description: Method to Show warning methods if case needs to be escalated or product return is needed.
@Param :  code1 selected, code2 selected, code3 selected and case ID
@return : List<String>
@Author : Anjali Shukla
US246644
**/ 
    @AuraEnabled
    public Static List<String> escalateCase(String code1Selected, String code2Selected, String code3Selected, String caseId) {
        List<String> errorMessage = new List<String>();
        Boolean escalate = false;
        List<Q_R_Symptom_Coding__c> symptomList = new List<Q_R_Symptom_Coding__c>();
        case c = [select Id, Country__c, Escalation_Type__c, Account.PersonContact.OtherCountry, CaseNumber, Product__c, Symptom_Key__c, Symptom_Code_1__c, Symptom_Code_2__c, Symptom_Code_3__c, Follow_Up_Questions__c, Additional_Information__c from case where id =: caseId];
        
        List<Product2> p = [select SubCategory_Code__c,Main_Article_Group_Code__c from Product2 where ID = :c.Product__c];
        if(p!=null && p.size()>0)
            symptomList  = [select Id, Id__c, Name, Code_1__c, Code_2__c, Code_3__c, Requires_Product_Return__c, Language__c, Next_Action__c, Follow_up_Instructions__c, Additional_Information__c, Product_Category_Name__c, Rationale__c from Q_R_Symptom_Coding__c where Code_2__c =: code2Selected and Code_1__c =: code1Selected and Code_3__c =: code3Selected and Main_Article_Group_Code__c =: p[0].Main_Article_Group_Code__c and IsActive__c =:True LIMIT 50000];
        
        if(symptomList.size()<1) {
            symptomList  = [select Id, Id__c, Name, Code_1__c, Code_2__c, Code_3__c, Requires_Product_Return__c, Language__c, Next_Action__c, Follow_up_Instructions__c, Additional_Information__c, Product_Category_Name__c, Rationale__c from Q_R_Symptom_Coding__c where Code_2__c =: code2Selected and Code_1__c =: code1Selected and Code_3__c =: code3Selected and Main_Article_Group_Code__c =:Label.B2C_Generic_Symptom_Code and IsActive__c =:True LIMIT 50000];            
        }
        
        if(symptomList != null && symptomList.size()>0){
            if(symptomList[0].Next_Action__c != null)
                escalate = symptomList[0].Next_Action__c.CONTAINS('Escalation');
            
            String countryField = c.Account.PersonContact.OtherCountry;
            if(escalate){                
                errorMessage.add(Label.B2C_Case_Escalation_Warning);                
            }
            if(symptomList[0].Requires_Product_Return__c){                
                errorMessage.add(Label.B2C_Product_Return_Warning);
            }
            
        }else 
            errorMessage.add('Error');
        
        return errorMessage;
    } 
    
    /**
@Description: Method to Submit selected Symptom values and update the case
@Param :  code1 selected, code2 selected, code3 selected and case ID
@return : List<caseExceptionWrapper>
@Author : Anjali Shukla
**/ 
    public class InputVariables{
        @InvocableVariable
        public String code1Selected;
       
        @InvocableVariable
        public String code2Selected;
       
        @InvocableVariable
        public String code3Selected;
       
        @InvocableVariable
        public String caseId;
    }
    @InvocableMethod(label='SubmitCodesWrapper' description='B2C_SymptomCodingCheck')
    public static void submitCodesWrapper(List<InputVariables> inputVariables) {
       
        String code1Selected ;
        String code2Selected;
        String code3Selected;
        String caseId;
        for (InputVariables input : inputVariables){
            code1Selected = input.code1Selected;
            code2Selected = input.code2Selected;
            code3Selected = input.code3Selected;
            caseId =input.caseId;
        }
        List<caseExceptionWrapper> excWrapper = submitCodes(code1Selected, code2Selected, code3Selected, caseId);
    }
    @AuraEnabled
    public Static List<caseExceptionWrapper> submitCodes(String code1Selected, String code2Selected, String code3Selected, String caseId) {
        //Long startTime = System.currentTimeMillis();
        List<caseExceptionWrapper> ExcWrapper = new  List<caseExceptionWrapper>();
        String exc;
        List<Q_R_Symptom_Coding__c> symptomList = new List<Q_R_Symptom_Coding__c>();
        case c = [select Id, CaseNumber, Product__c, Status, First_Safety_Timestamp__c, Escalation_Type__c, Warning__c, Symptom_Key__c, Symptom_Code_1__c, Symptom_Code_2__c, Symptom_Code_3__c, Follow_Up_Questions__c, Additional_Information__c, Rationale__c, Product__r.Name, Business_Unit__c, MCC_Return_Eligibility__c, Asset.PurchaseDate, CreatedDate from case where id =: caseId];
        
        List<Product2> p = [select SubCategory_Code__c,Main_Article_Group_Code__c from Product2 where ID = :c.Product__c];
        if(p!=null && p.size()>0)
            symptomList  = [select Id, Id__c, Name,Translation_Priority__c, Code_1__c, Code_2__c, Code_3__c, Requires_Product_Return__c, Language__c, Next_Action__c, Follow_up_Instructions__c, Additional_Information__c, Product_Category_Name__c, Rationale__c, Applicable_CTNs__c,Start_Date__c, End_Date__c from Q_R_Symptom_Coding__c where Code_2__c =: code2Selected and Code_1__c =: code1Selected and Code_3__c =: code3Selected and Main_Article_Group_Code__c =: p[0].Main_Article_Group_Code__c and IsActive__c =:True LIMIT 1];
        
        if(symptomList.size()<1) { 
            symptomList  = [select Id, Id__c, Name,Translation_Priority__c, Code_1__c, Code_2__c, Code_3__c, Requires_Product_Return__c, Language__c, Next_Action__c, Follow_up_Instructions__c, Additional_Information__c, Product_Category_Name__c, Rationale__c, Applicable_CTNs__c,Start_Date__c,End_Date__c from Q_R_Symptom_Coding__c where Code_2__c =: code2Selected and Code_1__c =: code1Selected and Code_3__c =: code3Selected and Main_Article_Group_Code__c =:Label.B2C_Generic_Symptom_Code and IsActive__c =:True LIMIT 1];
        }
        if(symptomList.size()>0) {
            c.Symptom_Code_1__c = symptomList[0].Code_1__c;
            c.Symptom_Code_2__c = symptomList[0].Code_2__c;
            c.Symptom_Code_3__c = symptomList[0].Code_3__c;
            c.Symptom_Key__c = symptomList[0].Name;
            c.Additional_Information__c = symptomList[0].Additional_Information__c;
            c.Follow_Up_Questions__c = symptomList[0].Follow_up_Instructions__c;
            c.TW_Translation_Priority__c = symptomList[0].Translation_Priority__c;
            c.Q_R_Symptom_Coding__c = symptomList[0].id;
            
            
            //Added By Srijan Saurya for US#1183581 - First_Safety_Timestamp__c should get filled only for symptom code 1-7 and for first time only
            String code1 = symptomList[0].Code_1__c.left(2);
            Map<String,SymptomCode1__c> symptCode1Map;
            symptCode1Map = SymptomCode1__c.getAll();
            if(symptCode1Map.keySet().contains(code1) && c.First_Safety_Timestamp__c == null){
                c.First_Safety_Timestamp__c = System.now();
            }
            
            /** @Description: Populating value in Rationale field on case US262756 **/ 
            
            c.Rationale__c = symptomList[0].Rationale__c;
            if(symptomList[0].Next_Action__c != null && symptomList[0].Next_Action__c.CONTAINS('Escalation')){
                //commented below nested if and added same condition in above if as a part of US 2545186 :PIL : Technical Debt - Optimize the code for synchronus functions
                //if(symptomList[0].Next_Action__c.CONTAINS('Escalation')){
                c.Escalation_Type__c = symptomList[0].Next_Action__c; 
                c.Status = 'Escalated';
                // }
            }
            if(symptomList[0].Requires_Product_Return__c == true)
                c.Warning__c = Label.B2C_Product_Return_Warning;        
            /**@Description: To Reset Warning field on case US262748**/ 
            else {
                c.Warning__c = null;
            }
            //added logic for MCC return - Saheli Pal
            if(symptomList[0].Applicable_CTNs__c!= '' && symptomList[0].Applicable_CTNs__c!= null) {
                String ctn = symptomList[0].Applicable_CTNs__c;
                list<String> ctns = ctn.split(',');               
                String productCode; 
                if(c.Product__r.Name.contains('/')){
                    productCode = c.Product__r.Name.substring(0,c.Product__r.Name.indexof('/'));
                }
                else{
                    productCode = c.Product__r.Name;
                }
                boolean ispresent = ctns.contains(productCode);
                if(symptomList[0].Start_Date__c != null && symptomList[0].End_Date__c != null) {
                    Date startDate = symptomList[0].Start_Date__c;
                    Date endDate = symptomList[0].End_Date__c; 
                    system.debug('created date--'+c.createdDate);
                    system.debug('start date--'+startDate);
                    system.debug('end date--'+endDate);
                    if(c.CreatedDate >= startDate && c.CreatedDate <= endDate) {
                        system.debug('condition matches--');
                    }
                    system.debug(startDate.day()+','+startDate.month()+','+startDate.year());
                    if(symptomList[0].Requires_Product_Return__c && c.Business_Unit__c == 'Mother Child Care' && ispresent && c.createdDate >= startDate && c.createdDate <= endDate) {
                        c.MCC_Return_Eligibility__c = true;
                    }
                }
            }
        }
        //MCC logic ends
        try {
            update c;  
        } catch(exception e) {
            exc =  e.getMessage();
        }
        if(exc != null) {
            exc = exc.substringAfter('first error:');
        }
        ExcWrapper.add(new caseExceptionWrapper(c.id, exc));
        return ExcWrapper;        
    }
    /**
@Description: Method to display value of Follow_up_Instructions__c field on the UI @Param :  code1 selected, code2 selected, code3 selected and case ID
@return : String
@Author :Sayali Jogee //Added for US 2250023
**/ 
    @AuraEnabled
    public Static String fetchFollowUpInstruction(String code1Selected, String code2Selected, String code3Selected, String caseId) {
        
        String followInstructn;
        List<Q_R_Symptom_Coding__c> symptomList = new List<Q_R_Symptom_Coding__c>();
        case c = [select Id, CaseNumber, Product__c, Status, First_Safety_Timestamp__c, Escalation_Type__c, Warning__c, Symptom_Key__c, Symptom_Code_1__c, Symptom_Code_2__c, Symptom_Code_3__c, Follow_Up_Questions__c, Additional_Information__c, Rationale__c from case where id =: caseId];
        
        List<Product2> p = [select SubCategory_Code__c,Main_Article_Group_Code__c from Product2 where ID = :c.Product__c];
        if(p!=null && p.size()>0)
            symptomList  = [select Id, Id__c, Name,Translation_Priority__c, Code_1__c, Code_2__c, Code_3__c, Requires_Product_Return__c, Language__c, Next_Action__c, Follow_up_Instructions__c, Additional_Information__c, Product_Category_Name__c, Rationale__c from Q_R_Symptom_Coding__c where Code_2__c =: code2Selected and Code_1__c =: code1Selected and Code_3__c =: code3Selected and Main_Article_Group_Code__c =: p[0].Main_Article_Group_Code__c and IsActive__c =:True LIMIT 50000];
        
        if(symptomList.size()<1)
        {
            
            symptomList  = [select Id, Id__c, Name,Translation_Priority__c, Code_1__c, Code_2__c, Code_3__c, Requires_Product_Return__c, Language__c, Next_Action__c, Follow_up_Instructions__c, Additional_Information__c, Product_Category_Name__c, Rationale__c from Q_R_Symptom_Coding__c where Code_2__c =: code2Selected and Code_1__c =: code1Selected and Code_3__c =: code3Selected and Main_Article_Group_Code__c =:Label.B2C_Generic_Symptom_Code and IsActive__c =:True LIMIT 50000];
        }
        
        System.debug('*****'+symptomList);
        
        followInstructn = symptomList[0].Follow_up_Instructions__c;
        return followInstructn;
        
        
    }
    /**
@Description: Method to display existing value on case of Follow up questions
@return : String
@Author :Sayali Jogee //Added for US 2250023
**/ 
    @AuraEnabled
    public Static String fetchFollowUpCaseDetails(String caseId) {
        String followUpQues;
        Case cs = [Select id,Follow_Up_Questions__c  from Case where id  =: caseId];
        
        if(cs != null){
            followUpQues = cs.Follow_Up_Questions__c;
        }
        return followUpQues;
        
    }
}