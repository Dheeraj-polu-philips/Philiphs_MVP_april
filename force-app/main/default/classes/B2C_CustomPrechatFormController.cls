/*
  @Author  : Saheli Pal
* @Date : 24/09/2024
* @Project: Oral Health care
* @Description  : This controller class used to Prechat related functionality for MIAW. 
@Test Class : B2C_CustomPrechatFormControllerTest

VERSION     AUTHOR                  DATE             DETAIL 
1.5			Hrishikesh Upadhye		13-Oct-2025		 Changes related to US3990965 
1.5.        Nithin Vemula			27-Oct-2025 	 created fetchDCFRecords method and updated createNewCase method (US-4013427 )
 * */
public without sharing class B2C_CustomPrechatFormController {
    public static List<String> houseHoldList;
    @AuraEnabled(cacheable = true)
    public static List<B2C_MIAW_Translations_mdt_Wrapper> getMetadataRecords(String country, String language) {  
        List<B2C_MIAW_Records__c> customMetadataMIAWlist = new List<B2C_MIAW_Records__c>();
        if(country != '' && language == '') {
            customMetadataMIAWlist = [select id, sequence__c, country__c,isHomePage__c, Label__c, line1__c, line2__c, 
                                      line3__c, line4__c, line5__c, isActive__c, isOOBH__c, button_name__c, country_code__c, isHeader__c, 
                                      isCallPage__c, isWhatsappPage__c, emailURL__c,  sparepartsURL__c, facebookURL__c, lineURL__c, zaloURL__c,
									  chatButton__c, isChatPage__c, BusinessHours__c,
                                      emailField1__c, emailField2__c, emailField3__c, emailField4__c,emailField5__c, emailField6__c, 
                                      emailField7__c, emailField8__c, emailField9__c,emailField10__c, emailField11__c,emailField12__c,
                                      emailField13__c, emailerror__c, isEmailPage__c,Reason_for_contact__c,domain__c,language__c, 
                                      errorMsg__c, waitMsg__c, validationerror__c, emailnewLogic__c,isCountryPicklistRequired__c,
                                      isDualCountry__c,isProductTypeRequired__c, countryList__c,isHomePreviousPage__c,ProductType__c,
                                      productType_Text__c,isSecondary__c,dualCountryText__c,languageList__c,selectCountryText__c,
                                      isNewCallPage__c,callField1__c,callField2__c,callField3__c,callField4__c,callField5__c,
                                      callField6__c,callField7__c, callField8__c, callHeader1__c,callHeader2__c,mainReason__c,
                                      option1DependentPicklist__c,option2DependentPicklist__c, option2_1DependentPicklist__c,
                                      option2_2DependentPicklist__c,option2_3DependentPicklist__c, existingOpenCaseHeader__c, 
                                      existingClosedCaseHeader__c, careNumber__c,onlineshopNumber__c,householdUrl__c,lightningUrl__c,
                                      deflectText1__c,deflectText2__c,deflectText3__c,yesBtn__c,Nobtn__c, closeBtn__c
                                      from B2C_MIAW_Records__c 
                                      where country__c=:country and isActive__c = true and isSecondary__c = false order by sequence__c];
            
        }
        if(country != '' && language != '') {
            customMetadataMIAWlist = [select id, sequence__c, country__c,isHomePage__c, Label__c, line1__c, line2__c, 
                                      line3__c, line4__c, line5__c, isActive__c, isOOBH__c, button_name__c, country_code__c, isHeader__c, 
                                      isCallPage__c, isWhatsappPage__c, emailURL__c,  sparepartsURL__c, facebookURL__c, lineURL__c, zaloURL__c,
									  chatButton__c, isChatPage__c, BusinessHours__c,
                                      emailField1__c, emailField2__c, emailField3__c, emailField4__c,emailField5__c, emailField6__c, 
                                      emailField7__c, emailField8__c, emailField9__c,emailField10__c, emailField11__c, emailField12__c,
                                      emailField13__c, emailerror__c, isEmailPage__c,Reason_for_contact__c,domain__c, language__c, 
                                      errorMsg__c, waitMsg__c, validationerror__c, emailnewLogic__c,isCountryPicklistRequired__c,
                                      isDualCountry__c,isProductTypeRequired__c, countryList__c,isHomePreviousPage__c,ProductType__c,
                                      productType_Text__c, isSecondary__c, dualCountryText__c, languageList__c,selectCountryText__c,
                                      isNewCallPage__c,callField1__c,callField2__c,callField3__c,callField4__c,callField5__c,
                                      callField6__c,callField7__c,callField8__c,callHeader1__c,callHeader2__c,mainReason__c,
                                      option1DependentPicklist__c,option2DependentPicklist__c, option2_1DependentPicklist__c,
                                      option2_2DependentPicklist__c,option2_3DependentPicklist__c,existingOpenCaseHeader__c, 
									  existingClosedCaseHeader__c, careNumber__c,onlineshopNumber__c,householdUrl__c,lightningUrl__c,
                                      deflectText1__c,deflectText2__c,deflectText3__c,yesBtn__c,Nobtn__c,closeBtn__c
                                      from B2C_MIAW_Records__c 
                                      where country__c=:country and isActive__c = true and language__c=:language order by sequence__c];
            
        }
                
        List<B2C_MIAW_Translations_mdt_Wrapper> recordWrapperList = new List<B2C_MIAW_Translations_mdt_Wrapper>();
        for (B2C_MIAW_Records__c record: customMetadataMIAWlist) {
            B2C_MIAW_Translations_mdt_Wrapper recordWrapper = new B2C_MIAW_Translations_mdt_Wrapper();
            recordWrapper.id = record.id;
            recordWrapper.label = record.label__c;
            recordWrapper.sequence = record.sequence__c;
            recordWrapper.country = record.country__c;
            recordWrapper.buttonname = record.button_name__c;
            recordWrapper.isOOBH = record.isOOBH__c;
            recordWrapper.isHomePage = record.isHomePage__c;
            recordWrapper.isHeader = record.isHeader__c;
            recordWrapper.isCallPage = record.isCallPage__c;
            recordWrapper.isWhatsappPage = record.isWhatsappPage__c;
            recordWrapper.isChatPage = record.isChatPage__c;
            recordWrapper.emailURL = record.emailURL__c;
            recordWrapper.sparepartsURL = record.sparepartsURL__c;
            recordWrapper.facebookURL = record.facebookURL__c;
            recordWrapper.lineURL = record.lineURL__c;
            recordWrapper.zaloURL = record.zaloURL__c;
            recordWrapper.countryCode = record.country_code__c;
            recordWrapper.chatButton = record.chatButton__c;
            recordWrapper.language = record.language__c;            
            recordWrapper.emailnewLogic = record.emailnewLogic__c;
            recordwrapper.isCountryPicklistRequired = record.isCountryPicklistRequired__c;
            recordwrapper.isDualCountry = record.isDualCountry__c;
            recordwrapper.isProductTypeRequired = record.isProductTypeRequired__c;
            recordWrapper.isHomePreviousPage = record.isHomePreviousPage__c;
            recordWrapper.isNewCallPage = record.isNewCallPage__c;
            
            if (record.sequence__c != 0) {
                recordWrapper.line1List = (record.line1__c != null) ? record.line1__c.split(';') : null;
                recordWrapper.line2List = (record.line2__c != null) ? record.line2__c.split(';') : null;
                recordWrapper.line3List = (record.line3__c != null) ? record.line3__c.split(';') : null;
                recordWrapper.line4List = (record.line4__c != null) ? record.line4__c.split(';') : null;
                recordWrapper.line5List = (record.line5__c != null) ? record.line5__c.split(';') : null;
            }
            if (record.sequence__c == 0){
                recordWrapper.headerline1 = record.line1__c;
                recordWrapper.headerline2 = record.line2__c;   
            }
            if (record.isCallPage__c == true && record.line2__c != null){
                recordWrapper.line2List = (record.line2__c != null) ? record.line2__c.split(';;') : null;
                if(recordWrapper.line2List.size() > 0) {
                    for(String line : recordWrapper.line2List) {
                        List<String> txtList = line.split(';');
                        callDetails cd = new callDetails();
                        cd.callText = txtList[0];
                        cd.callLink = txtList[1];
                        cd.phNumber = txtList[2];
                        recordWrapper.callCustomList.add(cd);
                	}
                }
            }
            if(record.BusinessHours__c != null) {
                BusinessHours bh = [select id from BusinessHours where name=:record.BusinessHours__c limit 1];
                Datetime dt = DateTime.now();
                Boolean isWithin = System.BusinessHours.isWithin(bh.id, dt);
                recordWrapper.isBusinessHours = isWithin;
            }
            if(record.isEmailPage__c == true) {
                recordWrapper.reasonForContact = (record.Reason_for_contact__c != null) ? record.Reason_for_contact__c.split(';') : null;
                recordWrapper.domain = (record.domain__c != null) ? record.domain__c.split(';') : null;
                recordWrapper.errorMsgList = (record.errorMsg__c != null) ? record.errorMsg__c.split(';') : null;
                recordWrapper.emailField1 = record.emailField1__c;
                recordWrapper.emailField2 = record.emailField2__c;
                recordWrapper.emailField3 = record.emailField3__c;
                recordWrapper.emailField4 = record.emailField4__c;
                recordWrapper.emailField5 = record.emailField5__c;
                recordWrapper.emailField6 = record.emailField6__c;
                recordWrapper.emailField7 = record.emailField7__c;
                recordWrapper.emailField8 = record.emailField8__c;
                recordWrapper.emailField9 = record.emailField9__c;
                recordWrapper.emailField10 = record.emailField10__c;
                recordWrapper.emailField11 = record.emailField11__c;
                recordWrapper.emailField12 = record.emailField12__c;
                recordWrapper.emailField13 = record.emailField13__c;
                recordWrapper.isEmailPage = record.isEmailPage__c;
                recordWrapper.emailerror = record.emailerror__c;
                recordWrapper.waitMsg = record.waitMsg__c;
            	recordWrapper.validationerror = record.validationerror__c;
            }
            if(record.isHomePreviousPage__c == true) {                
                recordWrapper.countryPicklist = (record.countryList__c != null) ? record.countryList__c.split(';') : null;
                recordWrapper.productType = (record.ProductType__c != null) ? record.ProductType__c.split(';') : null;
                recordWrapper.productTypeText = record.productType_Text__c;
                recordWrapper.dualCountryText = record.dualCountryText__c;
                recordWrapper.languagePicklist = (record.languageList__c != null) ? record.languageList__c.split(';') : null;
                recordWrapper.selectCountryText = record.selectCountryText__c;
            }
            if(record.isNewCallPage__c == true) {
                recordWrapper.callField1 = record.callField1__c;
                recordWrapper.callField2 = record.callField2__c;
                recordWrapper.callField3 = record.callField3__c;
                recordWrapper.callField4 = record.callField4__c;
                recordWrapper.callField5 = record.callField5__c;
                recordWrapper.callField6 = record.callField6__c;
                recordWrapper.callField7 = record.callField7__c;
                recordWrapper.callField8 = record.callField8__c;
                recordWrapper.mainReasonList = (record.mainReason__c != null) ? record.mainReason__c.split(';') : null;
                recordWrapper.option1List = (record.option1DependentPicklist__c != null) ? record.option1DependentPicklist__c.split(';') : null;
                recordWrapper.option2List = (record.option2DependentPicklist__c != null) ? record.option2DependentPicklist__c.split(';') : null;
                recordWrapper.option2_1List = (record.option2_1DependentPicklist__c != null) ? record.option2_1DependentPicklist__c.split(';') : null;
                recordWrapper.option2_2List = (record.option2_2DependentPicklist__c != null) ? record.option2_2DependentPicklist__c.split(';') : null;
                recordWrapper.option2_3List = (record.option2_3DependentPicklist__c != null) ? record.option2_3DependentPicklist__c.split(';') : null;
                recordWrapper.callHeader1 = record.callHeader1__c;
                recordWrapper.callHeader2 = record.callHeader2__c;
                recordWrapper.existingOpenCaseHeader = record.existingOpenCaseHeader__c;
                recordWrapper.existingClosedCaseHeader = record.existingClosedCaseHeader__c;
                recordWrapper.validationerror = record.validationerror__c;
                recordWrapper.emailerror = record.emailerror__c;
                recordWrapper.carenumber = record.careNumber__c;
                recordWrapper.onlineshopnumber = record.onlineshopNumber__c;
                recordWrapper.label = record.Label__c;
                recordWrapper.line1 = record.line1__c;
                recordWrapper.line2 = record.line2__c;
                recordWrapper.line3 = record.line3__c;
                recordWrapper.line4 = record.line4__c;
                recordWrapper.line5 = record.line5__c;
                recordWrapper.householdURL = record.householdUrl__c;
                recordWrapper.lightningURL = record.lightningUrl__c;
                recordWrapper.deflectText1 = record.deflectText1__c;
                recordWrapper.deflectText2 = record.deflectText2__c;
                recordWrapper.deflectText3 = record.deflectText3__c;
                recordWrapper.yesBtn = record.yesBtn__c;
                recordWrapper.noBtn = record.noBtn__c;
                recordWrapper.closeBtn = record.closeBtn__c;
            }
            recordWrapperList.add(recordWrapper);
        }
        system.debug('recordWrapperList>>'+recordWrapperList);
        return recordWrapperList;
    }
    
    @AuraEnabled(cacheable = true) 
    public static boolean getBusinessHours(String country) {
        String countryBH = [select id, country__c, BusinessHours__c from B2C_MIAW_Setting__mdt where country__c =:country and Channel_Type__c='EmbeddedMessaging' limit 1].BusinessHours__c;
        BusinessHours bh = [select id from BusinessHours where name=:countryBH limit 1];
        Datetime dt = DateTime.now();
        Boolean isWithin = System.BusinessHours.isWithin(bh.id, dt);
        return isWithin;
    }
    
    public class B2C_MIAW_Setting_mdt_Wrapper {
        @AuraEnabled public String isWithinBH{get;set;}
    }
    
    public class B2C_MIAW_Translations_mdt_Wrapper {
        @AuraEnabled public String id{get;set;}
        @AuraEnabled public String label{get;set;}
        @AuraEnabled public boolean isHomePage{get;set;}
        @AuraEnabled public boolean isHeader{get;set;}
        @AuraEnabled public boolean isChatPage{get;set;}
        @AuraEnabled public boolean isCallPage{get;set;}
        @AuraEnabled public boolean isWhatsappPage{get;set;}
        @AuraEnabled public decimal sequence{get;set;}
        @AuraEnabled public String country{get;set;}
        @AuraEnabled public boolean isOOBH{get;set;}
        @AuraEnabled public String buttonname{get;set;}
        @AuraEnabled public String countryCode{get;set;}
        @AuraEnabled public String headerline1{get;set;}
        @AuraEnabled public String headerline2{get;set;}
        @AuraEnabled public String emailURL{get;set;}
        @AuraEnabled public String sparepartsURL{get;set;}
        @AuraEnabled public String facebookURL{get;set;}
        @AuraEnabled public String lineURL{get;set;}
        @AuraEnabled public String zaloURL{get;set;}
        @AuraEnabled public String chatButton{get;set;}
        @AuraEnabled public boolean isBusinessHours{get; set;}
        @AuraEnabled public List<String> line1List{get;set;}
        @AuraEnabled public List<String> line2List{get;set;}
        @AuraEnabled public List<String> line3List{get;set;}
        @AuraEnabled public List<String> line4List{get;set;}
        @AuraEnabled public List<String> line5List{get;set;}
        @AuraEnabled public String emailField1{get;set;}
        @AuraEnabled public String emailField2{get;set;}
        @AuraEnabled public String emailField3{get;set;}
        @AuraEnabled public String emailField4{get;set;}
        @AuraEnabled public String emailField5{get;set;}
        @AuraEnabled public String emailField6{get;set;}
        @AuraEnabled public String emailField7{get;set;}
        @AuraEnabled public String emailField8{get;set;}
        @AuraEnabled public String emailField9{get;set;}
        @AuraEnabled public String emailField10{get;set;}
        @AuraEnabled public String emailField11{get;set;}
        @AuraEnabled public String emailField12{get;set;}
        @AuraEnabled public String emailField13{get;set;}
        @AuraEnabled public String emailerror{get;set;}
        @AuraEnabled public boolean isEmailPage{get;set;}
        @AuraEnabled public List<callDetails> callCustomList = new List<callDetails>();
        @AuraEnabled public List<String> reasonForContact{get;set;}
        @AuraEnabled public List<String> domain{get;set;}
        @AuraEnabled public String language{get;set;}
        @AuraEnabled public List<String> errorMsgList{get;set;}
        @AuraEnabled public String waitMsg{get;set;}
        @AuraEnabled public String validationerror{get;set;}
        @AuraEnabled public boolean emailnewLogic{get;set;}
        @AuraEnabled public boolean isCountryPicklistRequired{get;set;}
        @AuraEnabled public boolean isDualCountry{get;set;}
        @AuraEnabled public boolean isProductTypeRequired{get;set;}
        @AuraEnabled public List<String> countryPicklist{get;set;}
        @AuraEnabled public List<String> productType{get;set;}
        @AuraEnabled public String productTypeText{get;set;}
        @AuraEnabled public String dualCountryText{get;set;}
        @AuraEnabled public boolean isHomePreviousPage{get;set;}
        @AuraEnabled public List<String> languagePicklist{get;set;}
        @AuraEnabled public String selectCountryText{get;set;}
        @AuraEnabled public String callField1{get;set;}
        @AuraEnabled public String callField2{get;set;}
        @AuraEnabled public String callField3{get;set;}
        @AuraEnabled public String callField4{get;set;}
        @AuraEnabled public String callField5{get;set;}
        @AuraEnabled public String callField6{get;set;}
        @AuraEnabled public String callField7{get;set;}
        @AuraEnabled public String callField8{get;set;}
        @AuraEnabled public List<String> mainReasonList{get;set;}
        @AuraEnabled public List<String> option1List{get;set;}
        @AuraEnabled public List<String> option2List{get;set;}
        @AuraEnabled public List<String> option2_1List{get;set;}
        @AuraEnabled public List<String> option2_2List{get;set;}
        @AuraEnabled public List<String> option2_3List{get;set;}
        @AuraEnabled public String callHeader1{get;set;}
        @AuraEnabled public String callHeader2{get;set;}
        @AuraEnabled public boolean isNewCallPage{get;set;}
        @AuraEnabled public String existingOpenCaseHeader{get;set;}
        @AuraEnabled public String existingClosedCaseHeader{get;set;}
        @AuraEnabled public String carenumber{get;set;}
        @AuraEnabled public String onlineshopnumber{get;set;}
        @AuraEnabled public String line1{get;set;}
        @AuraEnabled public String line2{get;set;}
        @AuraEnabled public String line3{get;set;}
        @AuraEnabled public String householdURL{get;set;}
        @AuraEnabled public String lightningURL{get;set;}
        @AuraEnabled public String deflectText1{get;set;}
        @AuraEnabled public String deflectText2{get;set;}
        @AuraEnabled public String deflectText3{get;set;}
        @AuraEnabled public String line4{get;set;}
        @AuraEnabled public String line5{get;set;}
        @AuraEnabled public String yesBtn{get;set;}
        @AuraEnabled public String noBtn{get;set;}
        @AuraEnabled public String closeBtn{get;set;}
    }
    
    public class CallDetails {
        @AuraEnabled public String callText{get;set;} 
        @AuraEnabled public String callLink{get;set;}              
        @AuraEnabled public String phNumber{get;set;}              
    }
    
    //used for Email to Case : as of now not live iun PROD
    @AuraEnabled(cacheable = false)
    public static String insertCase(String reason, String domain, String description, String email, String lname, String country, String language) {
        id accid = insertNewAccount(lname, email, country, language);
        Case cs = new Case();
        cs.origin = 'Web';
        cs.Business_Type__c = 'PH';
        cs.IsConsumerLifeStyle__c = true;
        QueueSobject queueRecord = new QueueSobject();
        queueRecord = B2C_CaseDAO.getCaseQueue(Label.B2C_WebtoCaseQueue,Label.B2C_Case_label);
        if(queueRecord != null) 
            cs.OwnerId = queueRecord.QueueId;
        if(reason != null)
            cs.Case_Reason__c = reason;
        if(domain != null)
            cs.Case_Domain__c = domain;
        if(description != null)
            cs.Description = description;
        if(email != null)
            cs.Email_Address__c = email;
        if(accid != null)
            cs.AccountId = accid;
        if(country != null)
            cs.Home_Country__c = country;
        
        AssignmentRule ar = new AssignmentRule();
        ar = [select id from AssignmentRule where SobjectType = 'Case' and Active = true limit 1];
        //Creating the DMLOptions for "Assign using active assignment rules" checkbox
        Database.DMLOptions dmlOpts = new Database.DMLOptions();
        dmlOpts.assignmentRuleHeader.assignmentRuleId= ar.id;
        //Setting the DMLOption on Case instance
        cs.setOptions(dmlOpts);
        
        
        insert cs;
        String casenumber = [select id, casenumber from case where id=:cs.id].casenumber;
        return casenumber;
    }
    
    //used for Email to Case : as of now not live in PROD
    public static Id insertNewAccount(String lname, String email, String country, String language) {
        Account acc;
        acc = B2C_AccountDAO.getpersonAccountDuplicateCheck(null, email, null, null, null);
        if(acc == null) {
            Account account = new Account();
            account.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
            account.Permission_Granted__c = 'Opt In';
            if(lname!= null)
                account.LastName = lname;
            account.PersonEmail = email;
            if(country != null) {
                String accCountryCode = country.toUpperCase();
                if(accCountryCode =='UK') {
                    accCountryCode = 'GB';
                }
                account.PersonOtherCountryCode = accCountryCode;
            }
            if(language != null) 
                account.Language__c = language;
            insert account; 
            return account.id;
        }
        else {
            return acc.Id;
        } 
    }
    
    @AuraEnabled(cacheable = true)
    public static AccountCaseWrapper checkPersonAccount(String domain, String reason, String email, String fname, 		
														String lname,String phone, String subject, String description, String country) {        
        if(email != null) {
            Account existingAccountPresent = B2C_AccountDAO.getpersonAccountDuplicateCheck(phone, email, fname, lname, phone);
            List<Case> caseList = [select id, casenumber, subject, Email_Address__c, ContactEmail, status 
                                   from case 
                                   where (Email_Address__c =: email OR ContactEmail =: email) and status !='closed' order by createddate desc limit 1];            
            AccountCaseWrapper dataWrapper = new AccountCaseWrapper();
            
            if(caseList.size() > 0 && existingAccountPresent!= null) {
                dataWrapper.isAccountExists = true;
                dataWrapper.isCaseExists = true;
                dataWrapper.caseSubject = caseList[0].subject;
                dataWrapper.caseNumber = caseList[0].CaseNumber;
                dataWrapper.isClosedCase = false;
            }
            else if (caseList.size() > 0 && existingAccountPresent == null) {
                dataWrapper.isAccountExists = false;
                dataWrapper.isCaseExists = true;
                dataWrapper.caseSubject = caseList[0].subject;
                dataWrapper.caseNumber = caseList[0].CaseNumber;
                dataWrapper.isClosedCase = false;
            }
            else {
                List<Case> caseClosedList = [select id, casenumber, subject, Email_Address__c, ContactEmail, status 
                                             from case 
                                             where (Email_Address__c =: email OR ContactEmail =: email) and status ='closed' order by createddate desc limit 1];
                if(caseClosedList.size() > 0 && existingAccountPresent!= null) {
                    dataWrapper.isAccountExists = true;
                    dataWrapper.isCaseExists = true;
                    dataWrapper.caseSubject = caseClosedList[0].subject;
                    dataWrapper.caseNumber = caseClosedList[0].CaseNumber;
                    dataWrapper.isClosedCase = true; 
                }
                else if(caseClosedList.size() > 0 && existingAccountPresent == null) {
                    dataWrapper.isAccountExists = false;
                    dataWrapper.isCaseExists = true;
                    dataWrapper.caseSubject = caseClosedList[0].subject;
                    dataWrapper.caseNumber = caseClosedList[0].CaseNumber;
                    dataWrapper.isClosedCase = true;
                }
                else {
                    dataWrapper.isAccountExists = false;
                    dataWrapper.isCaseExists = false;
                    dataWrapper.isClosedCase = false;
                }
            }
            return dataWrapper;
        }
        return null;
    }
    
    public class AccountCaseWrapper {
        @AuraEnabled public boolean isAccountExists {get;set;}
        @AuraEnabled public boolean isCaseExists {get;set;}
        @AuraEnabled public string caseSubject {get;set;}
        @AuraEnabled public string caseNumber {get;set;}
        @AuraEnabled public boolean isClosedCase {get;set;}
    }
    
    @AuraEnabled
    public static void updateCaseDescription(String email, String description, String country, String domain) {
        boolean isSafety;
        List<Case> caseData = [select id, Email_Address__c, ContactEmail, description, subject 
                               from case 
                               where (Email_Address__c =: email OR ContactEmail =: email) and status !='closed' order by createddate desc limit 1];
        if(description != null && description != '') {
        	isSafety = safetyKeywordCheck(country, description);   
        }
        
        if(caseData.size() > 0) {       
            case cs = new case();
            cs.id = caseData[0].id;
            if(isSafety == true) {
                cs.Potential_Safety_Case__c = true;
                cs.Status='Escalated';
                cs.Escalation_Type__c='Safety Escalation';
            }	
            update cs;
        }
        
        /*else if(caseData.size() == 0) {
           	List<Case> closedCaseData = [select id, Email_Address__c, ContactEmail, description, subject 
                                         from case 
                                         where (Email_Address__c =: email OR ContactEmail =: email) and status ='closed' order by createddate desc limit 1]; 
            case cs = new case();
            cs.Status = 'In Progress';
            cs.id = closedCaseData[0].id;
            if(isSafety == true) {
                cs.Potential_Safety_Case__c = true;
            }
            update cs;
        }*/
    }
    
    //To create new case from Dynamic form (Call i.e. customPrechatFormCall lwc)
    @AuraEnabled
    public static String createNewCase(String phone, String email, String fname, String lname, 
                                       String domain, String casetype, String productCategory, 
                                       String subject, String description, String country) {
        String domainn;
        String casetypee;
        //Added By Nithin
        List<String> prodCategoriesList = new List<String>();
        Map<String, List<String>> categoryMap = new Map<String, List<String>>();
        List<B2C_DCF_Setup__c> dcfList = B2C_CustomPrechatFormController.fetchDCFRecords(country,domain);
        B2C_DCF_Setup__c dcRec;
        if(dcfList!=null && !dcfList.isEmpty()){
                    dcRec = dcfList[0];
					houseHoldList = dcRec.B2C_Household_ProdCategories__c.split(',');
                    List<String> lightningUrlList = dcRec.B2C_LightningUrl_ProdCategories__c.split(',');
                    prodCategoriesList.addAll(houseHoldList);
                    prodCategoriesList.addAll(lightningUrlList);

                    //Assigning Domain Value
                    domainn = (dcRec.B2C_Domain_Mapping__c !=null)?(dcRec.B2C_Domain_Mapping__c.split(':')[0]).trim():'';
                
           		List<String> pairs = dcRec.B2C_Case_Type_Mapping__c.split(';'); 
            if(pairs!=null){
                for (String pair : pairs) {
            	List<String> keyValue = pair.split(':', 2); // limit to 2 in case values contain ':'
            	if (keyValue.size() == 2) {
                	String key = keyValue[0].trim();
                	List<String> values = keyValue[1].split(',');
                	for (Integer i = 0; i < values.size(); i++) {
                    values[i] = values[i].trim();
                	}
                	categoryMap.put(key, values);
            		}
        		}
            }

        	// Check if caseType exists in any of the value lists
            if(categoryMap!=null){
              for (String key : categoryMap.keySet()) {
            	if (categoryMap.get(key).contains(casetype)) {
                    //Assigning Case Type Value
                	casetypee = key;
            		}
        		}
            }
        	
		}                               
        // End 
        Account existingAccountPresent = B2C_AccountDAO.getpersonAccountDuplicateCheck(phone, email, fname, lname, phone);
        //Added By Nithin
        if(prodCategoriesList.contains(productCategory)) {
              String casenumber = createDeflectCase(productCategory); 
              if (casenumber != null)
				return casenumber;
            else
                return null;
        }                                  
        
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
                                          
		boolean isSafety;
        if(description != null && description != '') {
        	isSafety = safetyKeywordCheck(country, description);   
        }
        
        if(existingAccountPresent != null) {
            case cs = new case();
            cs.Origin = 'Phone';
            if(domainn != '')
            	cs.Case_Domain__c = domainn;
            else {
               cs.Case_Domain__c = domain; 
            }
            if(casetypee != '')
            	cs.case_type__c = casetypee;
            else {
               cs.case_type__c = casetype; 
            }
            cs.Email_Address__c = email;
            cs.Business_Type__c = 'PH';
            cs.AccountId = existingAccountPresent.id;
            cs.subject = subject;
            cs.description = description;
            cs.RecordTypeId = caseProdRecordTypeId;
            if(isSafety == true) {
                cs.Potential_Safety_Case__c = true;
                if(domainn == 'CARE') //Added By Nithin
                
                {
                    cs.case_type__c = 'SAFETY ISSUE';
                    cs.Status='Escalated';
                    cs.Escalation_Type__c='Safety Escalation';
                }
            }
            insert cs;
            
            String casenumber = [select id, casenumber from case where id=:cs.id].casenumber;
            if(casenumber != null || casenumber != '')
        		return casenumber;
        	else 
            	return null;
        }
        else {
            Account account = new Account();
            account.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
            account.LastName = lname;
            account.FirstName = fname;
            account.PersonEmail = email;
            account.Phone = phone;
            account.PersonMobilePhone = phone;
            if(country != null) {
                String accCountryCode = country.toUpperCase();
                if(accCountryCode =='UK') {
                    accCountryCode = 'GB';
                }
                account.PersonOtherCountryCode = accCountryCode;
            }
            insert account; 
            
            case cs = new case();
            cs.Origin = 'Phone';
            cs.Case_Domain__c = (domainn != null) ? domainn : domain;
            cs.case_type__c = (casetypee != null) ? casetypee : casetype;
            cs.Email_Address__c = email;
            cs.Business_Type__c = 'PH';
            cs.AccountId = account.id;
            cs.subject = subject;
            cs.Description = description;
            cs.RecordTypeId = caseProdRecordTypeId;
            if(isSafety == true) {
                cs.Potential_Safety_Case__c = true;
                if(domainn == 'CARE')//Added by Nithin
                
                {
                    cs.case_type__c = 'SAFETY ISSUE';
                    cs.Status='Escalated';
                    cs.Escalation_Type__c='Safety Escalation';
                }
            }
            insert cs;
            
            String casenumber = [select id, casenumber from case where id=:cs.id].casenumber;
            if(casenumber != null || casenumber != '')
        		return casenumber;
        	else 
            	return null;
        }  
    }
    
    @TestVisible
    private static Boolean safetyKeywordCheck(String country, String description) {
        Boolean isSafety = false;
        String language = [Select id, country__c, language__c, Channel_Type__c from B2C_MIAW_Setting__mdt where country__c=:country and Channel_Type__c='EmbeddedMessaging' limit 1].language__c;
        
        List<String> safetykeywrds= new List<String>();
        if(language != '') {
            system.debug('language--'+language);
            Safety_Word_By_Language__c strKey = Safety_Word_By_Language__c.getValues(language); 
            if(strKey != NULL && strKey.Name != NULL ) {
                safetykeywrds.addAll((strKey.Word_Set_1__c + ',' + strKey.Word_Set_2__c + ',' + strKey.Word_Set_3__c + ',' + strKey.Word_Set_4__c + ',' + 
                                      strKey.Word_Set_5__c + ',' + strKey.Word_Set_6__c + ',' + strKey.Word_Set_7__c + ',' + strKey.Word_Set_8__c + ',' + 
                                      strKey.Word_Set_9__c + ',' + strKey.Word_Set_10__c + ',' + strKey.Word_Set_11__c + ',' + strKey.Word_Set_12__c + ',' + 
                                      strKey.Word_Set_13__c + ',' + strKey.Word_Set_14__c + ',' + strKey.Word_Set_15__c).toLowerCase().Split(','));                
            }
        }
                
        for(String strW : safetykeywrds) {   
            List<String> wordList = new List<String>();
            wordList.addall(strW.split('\\+'));
                        
            Map<String,Boolean> multiWords = new Map<String,Boolean>();
            
            for(String word: wordList) {	
                String spcChar =  word.replace('^',' ');    
                if((description.toLowerCase()).contains(spcChar) && spcChar != '') {  
                    multiWords.put(spcChar,true);
                }
                else {
                    multiWords.put(spcChar,false); 
                } 
            }           
            if(multiWords.values().contains(false)) {
               isSafety = false;
            }
            else {
                isSafety = true;
                break;
            }            
        }
        return isSafety;
    }
    
    @TestVisible
    private static String createDeflectCase(String productCategory) {
        case cs = new case();
        cs.Origin = 'Phone';
        cs.Case_Domain__c = 'CARE';
        cs.Case_Type__c = 'Contact for Other Company (incl. BL) - Product Support';
        if(houseHoldList.contains(productCategory)) {
            cs.Case_Reason__c = 'Domestic appliances';
            cs.B2C_Case_Issue__c = 'Domestic appliances';
        }
        else {
            cs.Case_Reason__c = 'Other';
            cs.B2C_Case_Issue__c = 'Other';
        }
        cs.Case_Action_Resolution__c = 'Referral';
        cs.Status = 'Closed';
        cs.Deflected__c = true;
        insert cs; 
        String casenumber = [select id, casenumber from case where id=:cs.id].casenumber;
        if(casenumber != null || casenumber != '')
        	return casenumber;
        else 
            return null;
    }
    
    //Added By Nithin 
    @AuraEnabled(cacheable = true) 
    public static List<B2C_DCF_Setup__c> fetchDCFRecords(String countryCode, String domain){
        List< B2C_DCF_Setup__c> dcfList = new List< B2C_DCF_Setup__c>();
        String query = 'SELECT id, Name, B2C_Country__c , B2C_Domain__c ,B2C_Show_Case_Type1__c ,B2C_Show_Case_Type2__c, ';
        query+='B2C_Show_Case_Type3__c , B2C_Show_Case_Type4__c, B2C_Show_Product_Category__c, ';
        query+='B2C_Show_Care_Number__c,B2C_Household_ProdCategories__c, B2C_LightningUrl_ProdCategories__c, ';
        query+='B2C_Case_Types_For_Optional_Email__c, B2C_PC_Not_Requiring_CaseType__c,B2C_Domain_Mapping__c,B2C_Case_Type_Mapping__c ';
        query+='FROM B2C_DCF_Setup__c WHERE B2C_Country__c =:countryCode';
        if(domain!=null){
           query+=' AND B2C_Domain__c =:domain'; 
        }
        dcfList = Database.query(query);
        if(!dcfList.isEmpty()){
            return dcfList;
        }else{
            return null;
        }
    }
}