/**
*Classname :       B2C_SendEmailService 
*Description :     This class is written to send emails to web cases
*Author:           Anurag Singh NS

*Date Modified             	Modified By             Description of the update
*08-04-2014					NA						NA
*24-02-2021					Srijan Saurya			US #1199098: Optimize the sendVerificationEmail() method. Taken out SOQL and One FOR LOOP from Another FOR loop.
*04-03-2021					Srijan Saurya			Added HybrisLanguage__c custom settings and mapped with Account language which will shoot Email accordingly
*01-04-2021					Srijan Saurya			US #1255505 - Added logic for B2B Onlineshop from Address
**/

public with sharing class B2C_SendEmailService { 
    /*
*param:List of cases(Trigger.new)
*Description: pulls out only the web cases for further processing
*Return:Void.
*/   
    public static Boolean RecursiveEmailCheckIFU = true;//Trigger Bypass Variable 
    public static boolean sendEmailRecursiveCheck(){
    	if(RecursiveEmailCheckIFU){
        	RecursiveEmailCheckIFU=false;
            return true;
        }
		else{
            return RecursiveEmailCheckIFU;
        }
     } 

    public static void sendEmailWebCases (list<Case> newTriggerList,Map<ID, Case> oldTriggerMap,Boolean isInsert,Boolean isAfter){
        list<case> casesToProcessList = new list<case>();
        list<case> casesProcessList = new list<case>();
        set<Id> caseAccountId = new set<Id>();
        list<account> personAccountList = new list<account>();
        //Case After Insert Context
        if(Isinsert && Isafter ){
            for (case webcase :newTriggerList) {
                if(!webcase.IsJanRain__c && !webcase.IsHomeMonitoring__c && webcase.IsConsumerLifestyle__C){
                    casesProcessList.add(webcase);
                }
                
                if(webcase.IsHomeMonitoring__c && webcase.Case_Domain__c == 'AL/DL'){
                    casesProcessList.add(webcase);
                }
            }
        }
        /* Moved this logic from Before Update to After Update of Case to handle recursive error on B2C_CaseTrigger US-2855452.
        if(B2C_CheckRecursive.sendEmailRecursiveCheck()) {  
            if( !Isinsert && !Isafter) {
                for (case webcase :newTriggerList) {
                    if(webcase.IsJanRain__c && webcase.ownerid == oldTriggerMap.get(webcase.ID).ownerid && oldTriggerMap.get(webcase.ID).accountid == null && !webcase.IsHomeMonitoring__c && webcase.Case_Domain__c != 'IFU') {
                        casesProcessList.add(webcase);
                    }
                }
            }
        }
		*/
        //Case After Update Context
        if(!isInsert && isAfter){
            for (case webcase :newTriggerList) {
                Boolean validateCheck = (webcase.IsJanRain__c && webcase.ownerid == oldTriggerMap.get(webcase.ID).ownerid && oldTriggerMap.get(webcase.ID).accountid == null && !webcase.IsHomeMonitoring__c);
                if(validateCheck && webcase.Case_Domain__c == 'IFU' && webcase.RecordTypeID == Schema.SObjectType.case.getRecordTypeInfosByName().get('Products').getRecordTypeId() ) {
                    casesProcessList.add(webcase);
                }else if(validateCheck && webcase.Case_Domain__c != 'IFU') {   
                    //Moved this logic from Before Update to After Update of Case to handle recursive error on B2C_CaseTrigger BUG-2855452.
                    casesProcessList.add(webcase);
                }
            }
        }

        for(case webcase:casesProcessList) {
            if(((webcase.Email_Address__c!= null && webcase.Email_Address__c!='') || (webcase.SuppliedEmail != null && webcase.SuppliedEmail !='' && webcase.Case_Domain__c == 'AL/DL')) && webcase.AccountId!= null) {
                casesToProcessList.add(webcase);  
                caseAccountId.add(webcase.AccountId);
            }
        } 
        if(!caseAccountId.isEmpty()){
            if(B2C_SendEmailService.sendEmailRecursiveCheck()){
                personAccountList=B2C_AccountDAO.getcaseAccountLst(caseAccountId); 
            }
        }
        if(personAccountList.size()>0 && casesToProcessList.size()>0 ) {
            sendVerificationEmail(casesToProcessList,personAccountList);
        } 
    }
    
    /*
*param:List of cases and corresponding accounts
*Description: sendVerificationEmail Method sends an email to the contact of new web cases
*Return:Void.
*/   
    public static void sendVerificationEmail(list<Case> InsertedCases,list<Account> personAccountList){ 
        //Getting all values from Language__c custom settings to match with Email Template
        Map<String,Language__c> languageCSMap;
        languageCSMap = Language__c.getAll();
        
        Map<String,HybrisLanguage__c> hybrislanguageCSMap;
        hybrislanguageCSMap = HybrisLanguage__c.getAll();
        
        EmailTemplate et = new EmailTemplate();
        
        //US #1199098: For Optimization Of This Method
        //Creating Map to store all Cases coming in Parameters
        Map<Id, List<Case>> mapOfAccVsCase = new Map<Id, List<Case>>();
        for (Case varC : InsertedCases){
            if(!mapOfAccVsCase.containsKey(varC.AccountId)){
                mapOfAccVsCase.put(varC.AccountId, new List<Case>{varC});
            }else{
                mapOfAccVsCase.get(varC.AccountId).add(varC);
            }
        }
        System.debug('mapOfAccVsCase-->'+mapOfAccVsCase);
        //US #1199098: For Optimization Of This Method
        //Creating Map to query all Email Template
        Map<String,EmailTemplate> mapEmailTemplt = new Map<String,EmailTemplate>();
        For(EmailTemplate emtm: [Select Id, Name From EmailTemplate Limit 50000]){
            mapEmailTemplt.put(emtm.Name,emtm);
        }
        system.debug('mapEmailTemplt-->'+mapEmailTemplt);
        //This case list will store all related Account's cases
        List<Case> caseList = new List<Case>();
        for (Account varAcc : personAccountList){
            caseList = mapOfAccVsCase.get(varAcc.Id);
            system.debug('caseList-->'+caseList);
            if(caseList[0].Case_Domain__c == 'B2B Online Shop'){ 
                
                //Optimised by Srijan Saurya on 24-02-2021 - US #1199098
                //The if-else logic country wise for france, spain, germany removed because it is covered in below conditions with custom setting
                //The below conditions is added just to avoid several if-else logic for each country
                //The new custom setting HybrisLanguage__c is created and mapped below which will take care of all repective language and Hybris email template
                if(hybrislanguageCSMap.keySet().contains(varAcc.Language__c)&&(varAcc.Language__c!=null && varAcc.Language__c!='')){
                    et = mapEmailTemplt.get(hybrislanguageCSMap.get(varAcc.Language__c).Email_Template__c);
                }else{
                    et = mapEmailTemplt.get(Label.HybrisDefaultEnglishEmail);
                }
            }
            // Added by Pranoti. US #980123 PIL :: Web2Case IFU Site   
            else if(caseList[0].Request_Type__c == 'Paper' || caseList[0].Request_Type__c == 'Digital' ) {
                et = mapEmailTemplt.get(languageCSMap.get('English(IFU)').Email_Template__c);
                
            } //End 
            else{
                if(!languageCSMap.isEmpty() && languageCSMap.keySet().contains(varAcc.Language__c)&&(varAcc.Language__c!=null && varAcc.Language__c!='')&&(varAcc.personothercountry!=Label.AustraliaISo && varAcc.personothercountry!=Label.SingaporeISO && varAcc.personothercountry!=Label.PhilippinesISO)&&(varAcc.personothercountry!=Label.IndiaISO && varAcc.personothercountry!=Label.SouthAfricaISo) ){
                  // et = mapEmailTemplt.get(languageCSMap.get(varAcc.Language__c).Email_Template__c);
                    //US 2296309:START: Web to Case - Automated Response for Arabic Countries 
                    if(varAcc.Language__c == 'Arabic'){
                        if(varAcc.personOthercountry == 'United Arab Emirates'){
                            et = mapEmailTemplt.get(languageCSMap.get('Arabic (United Arab Emirates)').Email_Template__c);
                        }if(varAcc.personOthercountry == 'Saudi Arabia'){
                        et = mapEmailTemplt.get(languageCSMap.get('Arabic (Saudi Arabia)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Iraq'){
                        et = mapEmailTemplt.get(languageCSMap.get('Arabic (Iraq)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Kuwait'){
                        et = mapEmailTemplt.get(languageCSMap.get('Arabic (Kuwait)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Oman'){
                        et = mapEmailTemplt.get(languageCSMap.get('Arabic (Oman)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Qatar'){
                        et = mapEmailTemplt.get(languageCSMap.get('Arabic (Qatar)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Bahrain'){
                        et = mapEmailTemplt.get(languageCSMap.get('Arabic (Bahrain)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Lebanon'){
                        et = mapEmailTemplt.get(languageCSMap.get('Arabic (Lebanon)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Jordan'){
                        et = mapEmailTemplt.get(languageCSMap.get('Arabic (Jordan)').Email_Template__c);
                        }
                    }
					else if(varAcc.Language__c == 'English' && (varAcc.personOthercountry != null && varAcc.personOthercountry != '') && (varAcc.personOthercountry == 'United Arab Emirates' || varAcc.personOthercountry == 'Saudi Arabia' ||
																varAcc.personOthercountry == 'Iraq' || varAcc.personOthercountry == 'Kuwait' ||
																varAcc.personOthercountry == 'Oman' || 	varAcc.personOthercountry == 'Qatar' ||
																varAcc.personOthercountry == 'Bahrain' || 	varAcc.personOthercountry == 'Lebanon' ||
                                                                varAcc.personOthercountry == 'Jordan')){
                    	 if(varAcc.personOthercountry == 'United Arab Emirates'){
                           et = mapEmailTemplt.get(languageCSMap.get('English (United Arab Emirates)').Email_Template__c);
                        }
						if(varAcc.personOthercountry == 'Saudi Arabia'){
                                et = mapEmailTemplt.get(languageCSMap.get('English (Saudi Arabia)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Iraq'){
                              et = mapEmailTemplt.get(languageCSMap.get('English (Iraq)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Kuwait'){
                              et = mapEmailTemplt.get(languageCSMap.get('English (Kuwait)').Email_Template__c);
                        }
                         if(varAcc.personOthercountry == 'Oman'){
                              et = mapEmailTemplt.get(languageCSMap.get('English (Oman)').Email_Template__c);
                        }
                         if(varAcc.personOthercountry == 'Qatar'){
                              et = mapEmailTemplt.get(languageCSMap.get('English (Qatar)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Bahrain'){
                              et = mapEmailTemplt.get(languageCSMap.get('English (Bahrain)').Email_Template__c);
                        }
                        if(varAcc.personOthercountry == 'Lebanon'){
                              et = mapEmailTemplt.get(languageCSMap.get('English (Lebanon)').Email_Template__c);
                        }
                         if(varAcc.personOthercountry == 'Jordan'){
                              et = mapEmailTemplt.get(languageCSMap.get('English (Jordan)').Email_Template__c);
                        }
                    }
                    else{
                         et = mapEmailTemplt.get(languageCSMap.get(varAcc.Language__c).Email_Template__c);//added this existing line of fetching emailtemplate from custom setting in the else part.
                    }
                     //US 2296309:END: Web to Case - Automated Response for Arabic Countries */
                }
                else if((varAcc.personothercountry==Label.AustraliaISo) && !languageCSMap.isEmpty())
                {
                    et = mapEmailTemplt.get(languageCSMap.get('English (Australia)').Email_Template__c);
                }       
                else if((varAcc.personothercountry==Label.SingaporeISO || varAcc.personothercountry==Label.PhilippinesISO) && !languageCSMap.isEmpty())
                {
                    et = mapEmailTemplt.get(languageCSMap.get('English (Singapore)').Email_Template__c);
                }
                else if(varAcc.personothercountry==Label.IndiaISO && !languageCSMap.isEmpty())
                {
                    et = mapEmailTemplt.get(languageCSMap.get('English (India)').Email_Template__c);
                }
                else if(varAcc.personothercountry==Label.SouthAfricaISo && !languageCSMap.isEmpty())
                {
                    et = mapEmailTemplt.get(languageCSMap.get('English (South Africa)').Email_Template__c);
                }
                else{
                    et = mapEmailTemplt.get(Label.B2C_Default_Email_Template_English);
                }
            }
            
        }
        
        for (case c :InsertedCases){
            if(c.IsHomeMonitoring__c && c.Case_Domain__c == 'AL/DL'){
                et = mapEmailTemplt.get(Label.B2C_DirectLife_Email_Template);
            }
        }
        
        OrgWideEmailAddress[] owea = [select Id,DisplayName, Address from OrgWideEmailAddress where Address =: Label.B2C_ReplyToAddress];
        OrgWideEmailAddress[] oweaIFU = [select Id,DisplayName, Address from OrgWideEmailAddress where Address =: Label.B2C_ReplyToIFU];
        OrgWideEmailAddress[] oweaHybris = [select Id,DisplayName, Address from OrgWideEmailAddress where Address =: Label.B2C_D2BReplyToAddress];
        Messaging.SingleEmailMessage[] emailMessageList = new Messaging.SingleEmailMessage[]{};
            for (case newcase :InsertedCases) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                //set Orgwide email for IFU
                if(newcase.Request_Type__c == 'Paper' || newcase.Request_Type__c == 'Digital' ) {
                    if (oweaIFU.size() > 0){
                        mail.setOrgWideEmailAddressId(oweaIFU.get(0).Id);
                    }
                }
                //Added by Srijan Saurya on 01-04-2021
                //US #1255505 - Added logic for B2B Onlineshop from Address
                else if(newcase.Case_Domain__c == 'B2B Online Shop') {
                    if (oweaHybris.size() > 0){
                        mail.setOrgWideEmailAddressId(oweaHybris.get(0).Id);
                    }
                }
                else if(owea.size() > 0){
                    mail.setOrgWideEmailAddressId(owea.get(0).Id);
                }
                
                String[] toAddresses = new String[] {newcase.Email_Address__c}; 
                    mail.setTargetObjectId(newcase.ContactId);
                
                mail.setWhatId(newcase.Id);
                if(newcase.Request_Type__c == 'Paper' || newcase.Request_Type__c == 'Digital') {
                    mail.setReplyTo(Label.B2C_ReplyToIFU);    
                }
                else if(newcase.Case_Domain__c == 'B2B Online Shop') {
                    mail.setReplyTo(Label.B2C_D2BReplyToAddress);    
                }
                else{
                    mail.setReplyTo(Label.B2C_ReplyToAddress);
                }
                mail.setTemplateId(et.id);
                mail.setUseSignature(false);
                emailMessageList.add(mail);
            }
        try{
            system.debug('emailMessageList--->'+emailMessageList);
            Messaging.sendEmail(emailMessageList);
        }catch(Exception e){
            System.debug('**Exception occured in sending Email**'+e);
        }
    }
}