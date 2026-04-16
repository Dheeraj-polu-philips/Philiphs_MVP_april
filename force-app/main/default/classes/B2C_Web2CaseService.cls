/**
@Classname :       B2C_Web2CaseService
@Description :     This class contains the logic for identifying  web cases
@Param :           List of Cases being processed(Trigger.new).
@Return:           Void.
@Author:           Anurag Singh
@Last Modified:    08/18/2015
**/
/** Modification Log ===================================================================================================
   Date                       Author                           Modification description 
25 OCT	2019				Ravi Kant							Line No 370 - nullpointer check on getJanrainProductsData method
															
14 DEC 2020				Abhinaba Poddar							for US1033655 (Line 65 -77)
**/
public with sharing class B2C_Web2CaseService {
     
    public static void WebToCase(List<Case> newTriggerList) {
        list<case> caseToProcessList = new list<case>(); 
        list<Account> personAccountLst= new list<Account>();
        QueueSobject queueRecord = new QueueSobject();
        queueRecord =B2C_CaseDAO.getCaseQueue(Label.B2C_WebtoCaseQueue,Label.B2C_Case_label);
        for(case webCases : newTriggerList) {
            If(webCases.IsConsumerLifeStyle__c) {            
                If(webCases.Email_Address__c!= null || (webCases.Other_Phone__c!= null) || (webCases.Home_Phone__c!= null)) {
                    if(queueRecord!=null) {
                        webCases.OwnerId = queueRecord.QueueId;
                    }
                    
                    //US260353 : Modified code to capture fields from the webform and populate that into the B2C_Description__c field in Salesforce
                    if(webCases.B2C_Description__c == null){
                        webCases.B2C_Description__c = '';
                    }
                    if(webCases.Serial_Number__c!= null) {
                        webCases.B2C_Description__c = Label.B2C_SerialNumber+webCases.Serial_Number__c+'\r\n'+webCases.B2C_Description__c;
                    }
                    if(webCases.Date_of_purchase__c!= null) {
                        webCases.B2C_Description__c = Label.B2C_Dateofpurchase+webCases.Date_of_purchase__c+'\r\n'+webCases.B2C_Description__c;
                    }
                    if(webCases.Model_Number__c!= null) {
                        webCases.B2C_Description__c = Label.B2C_ModelNumber+webCases.Model_Number__c+'\r\n'+webCases.B2C_Description__c;
                    }
                    if(webCases.Order_Number__c != null) {
                        webCases.B2C_Description__c = Label.B2C_OrderNumber+webCases.Order_Number__c +'\r\n'+webCases.B2C_Description__c;
                    }
                    //US158222 : Modified code to capture email address and the last name from the webform and populate that into the description field in Salesforce
                    if(webCases.Last_Name__c != null) {
                        webCases.B2C_Description__c = Label.B2C_LastName_CL+webCases.Last_Name__c +'\r\n'+webCases.B2C_Description__c;
                    }
                    if(webCases.Email_Address__c != null) {
                        webCases.B2C_Description__c = Label.B2C_EmailAddress_CL+webCases.Email_Address__c +'\r\n'+webCases.B2C_Description__c;
                    }
                    //till here US260353 
                    
					//US1033655 - Logic to update Business Type of case based on model category selected in web form - START
					if(webCases.Subject != null && webCases.Subject != '') {
                        List<String> parsed_Sub = webCases.Subject.split('\\*\\*');
						String business_Type = parsed_Sub[parsed_Sub.size()-1];
						if(business_Type == 'DA') {
							webCases.Business_Type__c = 'DA';
						}
						else {
							webCases.Business_Type__c = 'PH';
						}
                        webCases.Subject = parsed_Sub[0];
					}
					//US1033655 - Logic to update Business Type of case based on model category selected in web form - END
                    caseToProcessList.add(webCases);              
                }                           
            }
        }
        if(caseToProcessList.size()>0) {
            system.debug('before calling getPersonAccount');
           	getPersonAccount(caseToProcessList);
        }
    }
       
       /**
    @Description: contains the logic for identifying cases with accounts
    @Param :      List of Cases being processed(Trigger.new).
    @Return:      Void.
    **/ 
    
    public static void getPersonAccount(list<case> caselist) {
        List<B2C_WebToCaseSetting__c> B2C_WebToCaseSetting = B2C_WebToCaseSetting__c.getall().values();
        List<B2C_WebToCaseSetting__c> B2C_WebToCaseSettingList = new list<B2C_WebToCaseSetting__c>();
        map<string,Account> accountUniqueIdMap = new map<string,Account>();    
        List<case> caseNewAccountList = new List<case>();
        Account personAccount = null;
        Account msaPersonAccount = null;
        List<Account> accountsToUpdateList = new List<Account>();
        
        for(case cases:caselist) {
            if(cases.IsConsumerLifeStyle__c){
                for(B2C_WebToCaseSetting__c web:B2C_WebToCaseSetting){ 
                    if (web.Branch__c == Label.B2C_CL_Label) {
                        B2C_WebToCaseSettingList.add(web);
                    }
                }
            }
        }
        
        //personAccountList = Database.Query(getQueryString(B2C_WebToCaseSettingList,caselist)); 
        string mobilePhone;
        if ((caselist[0].Home_Phone__c != null || caselist[0].Home_Phone__c != '') && (caselist[0].Other_Phone__c == null || caselist[0].Other_Phone__c == '')){
            mobilePhone = caselist[0].Home_Phone__c;   
        }
        else {
            mobilePhone = caselist[0].Other_Phone__c;
        }
        //US158676 :Update the logic to query for existing Account based on FLE Or FLP or FLH key
        
        if (System.Label.customerRecognitionRequired=='true') {
           personAccount = B2C_AccountDAO.getpersonAccountDuplicateCheck(mobilePhone, caselist[0].Email_Address__c, caselist[0].First_Name__c,caselist[0].Last_Name__c, caselist[0].Home_Phone__c); 
        }
        else {
           personAccount = B2C_AccountDAO.getpersonAccountInfo(caselist[0].First_Name__c,caselist[0].Last_Name__c,caselist[0].Email_Address__c,true,mobilePhone,caselist[0].Home_Phone__c);  
        }
             
        if(caselist[0].IsConsumerLifeStyle__c) {   
            if (String.isNotEmpty(caselist[0].Home_Country__c) /*&& B2C_SFMC_ConsumerRegistration.validateCounrty(caselist[0].Home_Country__c)*/){
                msaPersonAccount = B2C_SFMC_ConsumerRegistration.getMSAPersonAccount(caselist[0].Email_Address__c, mobilePhone);
                if(msaPersonAccount!=null){
                    caselist[0].ContactId = msaPersonAccount.PersonContactId;        
                    caselist[0].AccountId = msaPersonAccount.Id;
                    caselist[0].Home_Phone__c = msaPersonAccount.PersonMobilePhone;
                    B2C_SFMC_ConsumerRegistration.updateAccountWeb(caselist[0],msaPersonAccount);
                } else {
                    caseNewAccountList.add(caselist[0]);
                }
            }     
            if (personAccount !=null ) {
                caselist[0].ContactId = personAccount.PersonContactId;        
                caselist[0].AccountId = personAccount.Id;        
                accountsToUpdateList.add(updateAccount(caselist[0],personAccount));
            } else {
                caseNewAccountList.add(caselist[0]);
            }
        }
        if(caseNewAccountList.size()>0) {
            B2C_JanRainData.getJanrainConsumerData(caseNewAccountList[0].Email_Address__c,caseNewAccountList[0].First_Name__c,caseNewAccountList[0].Last_name__c);
        }
        if(accountsToUpdateList.size()>0) {
            B2C_WorkOrderClass.WorkOrderWrapperObject  WOInformation = new B2C_WorkOrderClass.WorkOrderWrapperObject();
            B2C_AccountDAO.updatePersonAccountLst(WOInformation,accountsToUpdateList);
        }
    }
        
        /**
    @Description: contains the logic for Dynamic Query
    @Param :      Custom Setting list and List of Cases being processed(Trigger.new).
    @Return:      string.
    **/
        
    
    public static string getQueryString(List<B2C_WebToCaseSetting__c> B2C_WebToCaseSetting,List<sObject>  CaseList){
        String queryFields=String.valueOf(B2C_WebToCaseSetting[0].QueriableFields__c);
        String queryFieldsStr = 'Select '+queryFields +' From Account ';
        String whereClauseStr = 'Where isPersonAccount = true AND (';
        
        for(SObject queryAccCase:CaseList) {
            for(integer i =0; i<B2C_WebToCaseSetting.size() ; i++){ 
            String caseFields=String.valueOf(queryAccCase.get(String.valueOf(B2C_WebToCaseSetting[i].Case_Fields__c.tolowercase())));   
            String accountFields=String.valueOf(B2C_WebToCaseSetting[i].Account_Fields__c);   
                if(i>0) {
                    whereClauseStr +=' AND ';
                    whereClauseStr += accountFields+' = '+'\''+caseFields+'\'';
                }
                else {
                    whereClauseStr += accountFields+' = '+'\''+caseFields+'\'';
                }
            }
        }
        whereClauseStr += ')';
        if(queryFieldsStr.length()>0){            
            return queryFieldsStr + whereClauseStr;
        }
        else {
            return null;
        }
    
   }
   
    /**
    @Description: contains the Account updation logic for web cases
    @Param :     case and corresponding account
    @Return:      account.
    **/
    
    public static account updateAccount(Case webCase, Account updateAccount) {
        if (webCase.Home_Street_Number__c!=null ) {
            updateAccount.PersonOtherStreet = webCase.Home_Street_Number__c;
        }
        if (webCase.Home_Zip_Postal_Code__c!=null) {
            updateAccount.PersonOtherPostalCode = webCase.Home_Zip_Postal_Code__c;
        }
        if (webCase.Home_City__c!=null) {        
            updateAccount.PersonOtherCity = webCase.Home_City__c;
        }
        if (webCase.Home_State_Province__c!=null) {
             Map<String,String> maplabelVal=new Map<String,String>(); 
             Schema.sObjectType objType = Contact.getSObjectType(); 
             Schema.DescribeSObjectResult objDescribe = objType.getDescribe(); 
             map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
             list<Schema.PicklistEntry> values = fieldMap.get('MailingStateCode').getDescribe().getPickListValues();
             for (Schema.PicklistEntry a : values) { 
                  maplabelVal.put(a.getLabel(), a.getValue()); 
              }      
             if (maplabelVal.get(webCase.Home_State_Province__c)!= null) {
                updateAccount.PersonOtherState = webCase.Home_State_Province__c;       
             }
             else {
                webCase.description = webCase.description+'\r\n'+webCase.Home_State_Province__c;
             }
        }
        if (webCase.Home_Country__c!= null) {
            updateAccount.PersonOtherCountry = webCase.Home_Country__c;  
        }
        if (webCase.Home_Phone__c!=null) {
            //updateAccount.PersonHomePhone=webCase.Home_Phone__c;
            //added by Saheli pal
            updateAccount.PersonMobilePhone = webCase.Home_Phone__c;
        }
        if (webCase.Other_Phone__c!=null) {
            updateAccount.PersonMobilePhone = webCase.Other_Phone__c;
        }
        if (webCase.Home_House_Number__c!=null) {
            updateAccount.PersonOtherStreet = updateAccount.PersonOtherStreet+' '+webCase.Home_House_Number__c;
        }
        if (webCase.Language__c!=null) {
            updateAccount.Language__c = webCase.Language__c;
        }
        ////US158222 : Added code to update email address from Case to Account.
        if (webCase.Email_Address__c!=null){
            updateAccount.PersonEmail = webCase.Email_Address__c;
        }
        if (webCase.Opt_In__c!=null && webCase.Opt_In__c) {
            updateAccount.Permission_Granted__c = Label.B2C_OptIn;
        } else {
            updateAccount.Permission_Granted__c = Label.B2C_OptOut;
        }
        return updateAccount;
    }
}