/*===================================================================================
* Class :          	D2B_WebToCaseService 
* Author :          Srijan Saurya 
* Version :         1.0
* Description :     D2B Web to Case logic for attaching the Business Account, Creating/Updating Contact and Send Email
* Created Date :    10-November-2021
* Iteration :       1
* Date Modified             Modified By             Description of the update
*10-November-2021 			Srijan Saurya			US#1654133 - Creating the class
*11-January-2022 			Srijan Saurya			US#1729080 - Added the logic of creation of Business Account
*01-April-2022				Srijan Saurya			US#1921977 - Added SystemModStamp in Account query to make query fast
16/05/2024  : Nandan S    : US 3165768 : XCARE Simplification: Optimize the "B2C_CaseTrigger" Case Trigger code.

==================================================================================*/
public class D2B_WebToCaseService {
    /*
*param:List<Case>
*Description: To attach Business Account from the case which is created by Web to case and also create/update contact
*Return:Void.
*/
    public static void attachBusinessAccount(List<Case> d2bCaseList){
        
        //Storing B2B_Sold_to_Cust_Id__c and Email_Address__c from case to query further to minimize the records
        List<String> b2bSoldCustIdSet = new List<String>();
        Set<String> contEmailSet = new Set<String>();
        List<String> b2bSoldToCustName = new List<String>();
        String d2bSysMod = System.Label.D2B_SystemModStamp;
        DateTime d2bSysModStamp = Datetime.valueOf(d2bSysMod);
        For(Case csc : d2bCaseList){
            b2bSoldCustIdSet.add(csc.B2B_Sold_to_Cust_Id__c);
            contEmailSet.add(csc.Email_Address__c);
            b2bSoldToCustName.add(csc.B2B_Sold_to_Cust_Name__c);
        }
        //Creating Business Account when Not in Salesforce on the basis of B2B_Sold_to_Cust_Id__c (SAP Id)
        //US#1729080 
        if(b2bSoldCustIdSet.size() > 0){
            Account[] acc =  [Select Id, Name, IsPersonAccount, B2B_Sold_to_Cust_Id__c, D2B_type__c, B2B_Sold_to_Cust_Name__c from Account Where B2B_Sold_to_Cust_Id__c IN : b2bSoldCustIdSet AND B2B_Sold_to_Cust_Id__c != null AND IsPersonAccount = false AND SystemModStamp > :d2bSysModStamp Limit 50000];{
                RecordType accRT = [SELECT Id FROM RecordType WHERE sObjectType='Account' AND Name='Business Account'];//check if recordtype is available in 1st query then use it    
                if(acc.isEmpty()){
                    Account newacc = new Account();
                    newacc.Name = b2bSoldToCustName[0];
                    newacc.B2B_Sold_to_Cust_Name__c = b2bSoldToCustName[0];
                    newacc.B2B_Sold_to_Cust_ID__c = b2bSoldCustIdSet[0];
                    if(b2bSoldCustIdSet[0].containsIgnoreCase('DA') && b2bSoldCustIdSet[0] != null){
                        newacc.D2B_type__c = 'DA';
                    }else{
                        newacc.D2B_type__c = 'PH';
                    }
                    newacc.RecordTypeId = accRT.Id;
                    insert newacc;
                }
            }
        }
        //Fetching all D2B Business Account and Storing in Map to use in Case
        Map<String, Account> d2bAccMap = new Map<String, Account>();
        if(b2bSoldCustIdSet.size() > 0){
            For(Account acc: [Select Id, Name, IsPersonAccount, B2B_Sold_to_Cust_Id__c, D2B_type__c, B2B_Sold_to_Cust_Name__c from Account Where B2B_Sold_to_Cust_Id__c IN : b2bSoldCustIdSet AND B2B_Sold_to_Cust_Id__c != null AND SystemModStamp > :d2bSysModStamp /*AND IsPersonAccount = false*/  Limit 50000]){
                d2bAccMap.put(acc.B2B_Sold_to_Cust_Id__c, acc);
            }
        }
        
        //Fetching all D2B Contact and Storing in Map so that it can be updated or inserted if it is not there
        Map<String, Contact> d2bConMap = new Map<String, Contact>();
        if(contEmailSet.size() > 0){
            For(Contact con : [Select Id, FirstName, LastName, MobilePhone, Email From Contact Where Email IN : contEmailSet Limit 50000 ]){
                d2bConMap.put(con.Email, con);
            }
        }
        
        //Iterating the Case records coming from Case Trigger to create/update Contact on the basis of Email
        Map<Id,Contact> conMap = new Map<Id,Contact>();
        
        For(Case csc : d2bCaseList){
            if(csc.Case_Domain__c == 'B2B Online Shop' && csc.B2B_Sold_to_Cust_Id__c != null){
                Contact cont = new Contact();
                //Checking if the contact present then only updating the fields
                if(csc.Last_Name__c != null && d2bConMap.keyset().contains(csc.Email_Address__c)){
                    
                    cont.Id = d2bConMap.get(csc.Email_Address__c).Id;
                    cont.FirstName = csc.First_Name__c;
                    cont.LastName = csc.Last_Name__c;
                    cont.MobilePhone = csc.Home_Phone__c;
                    cont.Language__c = csc.Language__c;
                    conMap.put(csc.Id, cont);
                }else{ //Creating the contact if not present on the basis of Email
                    if(d2bAccMap.size() > 0 && d2bAccMap.keySet().contains(csc.B2B_Sold_to_Cust_Id__c)){
                        cont.AccountId = d2bAccMap.get(csc.B2B_Sold_to_Cust_Id__c).Id;
                    }
                    cont.FirstName = csc.First_Name__c;
                    cont.LastName = csc.Last_Name__c;
                    cont.MobilePhone = csc.Home_Phone__c;
                    cont.Email = csc.Email_Address__c ;
                    cont.Language__c = csc.Language__c;
                    conMap.put(csc.Id, cont);
                }
            }
        }
        try{
            upsert conMap.values();//keep null check before upsert - Saheli
        }catch(Exception e){
            System.debug('*** You have encountered an error *** '+e);
        }
        
        //Iterating the Case records coming from Case Trigger to attach with Business Account on the basis of B2B_Sold_to_Cust_Id__c
        List<Case> caseList = new List<Case>();
        
        For(Case csc : d2bCaseList){
            if(csc.Case_Domain__c == 'B2B Online Shop' && csc.B2B_Sold_to_Cust_Id__c != null){
                //To avoid read-only error creating new instance of Case
                Case cc = new Case();
                cc.Id = csc.Id;
                if(d2bAccMap.size() > 0 && d2bAccMap.keySet().contains(csc.B2B_Sold_to_Cust_Id__c)){
                    cc.AccountId = d2bAccMap.get(csc.B2B_Sold_to_Cust_Id__c).Id;
                }
                if(d2bConMap.size() > 0 && d2bConMap.keyset().contains(csc.Email_Address__c) ){
                    cc.ContactId = d2bConMap.get(csc.Email_Address__c).Id;
                }else{
                    cc.ContactId = conMap.get(csc.Id).Id;
                }
                caseList.add(cc);
            }
            
        }
        try{
            upsert caseList;//keep null check before upsert - Saheli
        }catch(Exception e){
            System.debug('*** You have encountered an error *** '+e);
        }
        
        //Getting all fields of case on the basis of Id which has been inserted in this Trigger scenario
        List<Case> caseToEmailist = new List<Case>();
        if(caseList.size() > 0){
            caseToEmailist = B2C_CaseDAO.d2bWebtocaseRecord(caseList[0].Id);
        }
        
        //calling sendD2BVerificationEmail method
        if(caseToEmailist.size() >0){ //add conmap null check - Saheli
            sendD2BVerificationEmail(caseToEmailist, conMap.values());
        }
    }
    
    /*created by Saheli Pal US2538258*/
    public static void attachOHCBusinessAccount(List<Case> d2bOHCCaseList) {  
        List<CaseToAccount> caseToAccountList = buildCaseToAccountMapping(d2bOHCCaseList);
        createNewOHCAccounts(caseToAccountList);
        //populateOwnerIdToQueue(caseToAccountList);//US 2630234:Create unique queue per market
        //populateOwnerId(caseToAccountList);
        upsertCase(d2bOHCCaseList, caseToAccountList);
    }
    
    private static List<CaseToAccount> buildCaseToAccountMapping(List<Case> d2bOHCCaseList) {
        String d2bSysMod = System.Label.D2B_SystemModStamp;
        DateTime d2bSysModStamp = Datetime.valueOf(d2bSysMod);
        
        List<String> b2bSoldCustIdList = new List<String>();
        for(Case cs: d2bOHCCaseList) {
            b2bSoldCustIdList.add(cs.B2B_Sold_to_Cust_Id__c);
        }
        
        List<CaseToAccount> caseToAccountList = new List<CaseToAccount>();
        if (b2bSoldCustIdList.size() > 0) {
            List<Account> accList = [Select Id, Name, IsPersonAccount,BP_Market__c ,B2B_Sold_to_Cust_Id__c, D2B_type__c, B2B_Sold_to_Cust_Name__c, BP_PowerCerv_Account_Id__c, Bp_PostalCode__c, BP_Territory__c from Account Where BP_PowerCerv_Account_Id__c IN :b2bSoldCustIdList AND IsPersonAccount = false AND SystemModStamp > :d2bSysModStamp Limit 50000];
            for (Case cs: d2bOHCCaseList) {
                CaseToAccount caseToAccount = new CaseToAccount();
                caseToAccount.caseNumber = cs.caseNumber;
                caseToAccount.b2B_Sold_to_Cust_Id = cs.B2B_Sold_to_Cust_Id__c;
                caseToAccount.b2B_Sold_to_Cust_Name = cs.B2B_Sold_to_Cust_Name__c;
                //trigger optimization (added accList size check)
                if (accList.size() > 0) {
                    for (Account acc: accList) {
                        if (acc.BP_PowerCerv_Account_Id__c == cs.B2B_Sold_to_Cust_Id__c) {
                            caseToAccount.account = acc;
                            caseToAccount.territoryName = acc.BP_Territory__c;
                            break;
                        }
                    }
                    caseToAccountList.add(caseToAccount);
                }
            }
        }
        return caseToAccountList;
    }
    
    class CaseToAccount {
        private String caseNumber {get;set;}
        private String b2B_Sold_to_Cust_Id {get;set;}
        private String b2B_Sold_to_Cust_Name {get;set;}
        private Account account {get;set;}
        private String territoryName {get;set;}
        private String ownerId {get;set;}
    }
    
    public static void createNewOHCAccounts(List<CaseToAccount> caseToAccountList) {
        Id accRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();        
        List<Account> accList = new List<Account>();
        try {
            for (CaseToAccount caseToAccount: caseToAccountList) {
                if (caseToAccount.account == null) {
                    Account newacc = new Account();
                    newacc.Name = caseToAccount.b2B_Sold_to_Cust_Name;
                    newacc.B2B_Sold_to_Cust_Name__c = caseToAccount.b2B_Sold_to_Cust_Name;
                    newacc.B2B_Sold_to_Cust_ID__c = caseToAccount.b2B_Sold_to_Cust_Id;
                    newacc.BP_PowerCerv_Account_Id__c = caseToAccount.b2B_Sold_to_Cust_Id;
                    newacc.BP_is_OHC_Account__c = true;
                    if (caseToAccount.b2B_Sold_to_Cust_Id!=null && caseToAccount.b2B_Sold_to_Cust_Id.containsIgnoreCase('DA')) {
                        newacc.D2B_type__c = 'DA';
                    } else {
                        newacc.D2B_type__c = 'PH';
                    }
                    newacc.RecordTypeId = accRT;
                    accList.add(newacc);
                    // caseToAccount.account = [select id, name, B2B_Sold_to_Cust_Name__c,BP_Market__c, BP_PowerCerv_Account_Id__c from Account where BP_PowerCerv_Account_Id__c =:caseToAccount.b2B_Sold_to_Cust_Id];
                }
            }
            //add size check
            insert accList;
            //BUG FIX 2797405 START
            map<String,Account> mapOfPowerIdAcc = new  map<String,Account>();
            for (Account a:accList) {
                mapOfPowerIdAcc.put(a.BP_PowerCerv_Account_Id__c, a);
                for (caseToAccount CasAcc : caseToAccountList) {
                    if (mapOfPowerIdAcc.get(CasAcc.b2B_Sold_to_Cust_Id) != null) {
                        CasAcc.account =mapOfPowerIdAcc.get(CasAcc.b2B_Sold_to_Cust_Id);
                    }
                }
            }//BUG FIX 2797405 END
        }
        catch (Exception ex) {
            system.debug('exception ocured while inserting account>>'+ex.getMessage()+','+ex.getLineNumber()+','+ex.getStackTraceString());
        } 
    }
    
    private static void upsertCase(List<Case> d2bOHCCaseList, List<CaseToAccount> caseToAccountList) {
        Map<String, Account> custIdToAccountMap = new Map<String, Account>();
        for(CaseToAccount caseToAccount: caseToAccountList) {
            custIdToAccountMap.put(caseToAccount.b2B_Sold_to_Cust_Id, caseToAccount.account);
        }
        
        Map<String, String> caseNumberToOwnerIdMap = new Map<String, String>();
        for(CaseToAccount caseToAccount: caseToAccountList) {
            caseNumberToOwnerIdMap.put(caseToAccount.caseNumber, caseToAccount.ownerId);
        }
        //trigger optimization (commented below query)
        //Id dentalCaseQueueId = [SELECT Id, Type,Name FROM Group WHERE Type = 'Queue' AND Name = 'D2B_DentalCases' LIMIT 1].Id;
        
        List<Case> caseList = new List<Case>();
        for (Case ohcCase: d2bOHCCaseList){
            if (ohcCase.B2B_Sold_to_Cust_Id__c != null && ohcCase.Case_Domain__c == 'B2B Online Shop') {
                Case newCase = new Case();
                newCase.Id = ohcCase.Id;
                newCase.AccountId = custIdToAccountMap.get(ohcCase.B2B_Sold_to_Cust_Id__c).Id;
                caseList.add(newCase);
            }
        }
        try {
            upsert caseList;
        } catch(Exception e) {
            System.debug('Error upserting caseList in OHC, ' + e);
        }
    }
    
    
    /*end of US2538258*/
    
    /*
*param:List<Case>, List<Contact>
*Description: To send email alert when the Hybris for get submitted on the basis of Contact language
*Return:Void.
*/
    
    public static void sendD2BVerificationEmail(list<Case> caseList, list<Contact> conList){
        
        //Getting all values from HybrisLanguage__c custom settings to match with Email Template
        Map<String,HybrisLanguage__c> hybrislanguageCSMap;
        hybrislanguageCSMap = HybrisLanguage__c.getAll();
        
        EmailTemplate et;
        
        //Creating Map to store all Contacts and corressponsing Cases coming in Parameters
        Map<Id, List<Case>> mapOfConVsCase = new Map<Id, List<Case>>();
        for (Case varC : caseList){
            if(!mapOfConVsCase.containsKey(varC.ContactId)){
                mapOfConVsCase.put(varC.ContactId, new List<Case>{varC});
            }else{
                mapOfConVsCase.get(varC.ContactId).add(varC);
            }
        }
        
        //Creating Map to query all Email Template
        Map<String,EmailTemplate> mapEmailTemplt = new Map<String,EmailTemplate>();
        For(EmailTemplate emtm: [Select Id, Name From EmailTemplate Limit 50000]){
            mapEmailTemplt.put(emtm.Name,emtm);
        }
        
        //This case list will store all related Contact's cases
        List<Case> caseList2 = new List<Case>();
        for (Contact varCon : conList){
            //Getting all case in List from mapOfConVsCase Map
            caseList2 = mapOfConVsCase.get(varCon.Id);
            
            if(caseList2[0].Case_Domain__c == 'B2B Online Shop'){
                
                //The HybrisLanguage__c is mapped below which will take care of all repective language and Hybris email template
                if(hybrislanguageCSMap.keySet().contains(varCon.Language__c)&&(varCon.Language__c!=null && varCon.Language__c!='')){
                    et = mapEmailTemplt.get(hybrislanguageCSMap.get(varCon.Language__c).Email_Template__c);
                }else{
                    et = mapEmailTemplt.get(Label.HybrisDefaultEnglishEmail);
                }
            } 
        }
        //add et null check - Saheli
        //Single Message email methods
        OrgWideEmailAddress[] oweaHybris = [select Id,DisplayName, Address from OrgWideEmailAddress where Address =: Label.B2C_D2BReplyToAddress];
        
        Messaging.SingleEmailMessage[] emailMessageList = new Messaging.SingleEmailMessage[]{};
            for (Case varCase :caseList) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                if(varCase.Case_Domain__c == 'B2B Online Shop') {
                    if (oweaHybris.size() > 0){
                        mail.setOrgWideEmailAddressId(oweaHybris.get(0).Id);
                    }
                }
                String[] toAddresses = new String[] {varCase.Email_Address__c}; 
                    mail.setTargetObjectId(varCase.ContactId);
                mail.setWhatId(varCase.Id);
                if(varCase.Case_Domain__c == 'B2B Online Shop') {
                    mail.setReplyTo(Label.B2C_D2BReplyToAddress);    
                }
                mail.setTemplateId(et.id);
                mail.setUseSignature(false);
                emailMessageList.add(mail);
            }
        try{
            Messaging.sendEmail(emailMessageList);
        }catch(Exception e){
            System.debug('**Exception occured in sending Email**'+e);
        }
    }
    
    
    
    
    //US 3165768 : To Optimize the "B2C_CaseTrigger" Case Trigger code. - Bulkified this method for Case Trigger
    public static void attachBusinessAccountNew(List<Case> d2bCaseList){
        
        //Storing B2B_Sold_to_Cust_Id__c and Email_Address__c from case to query further to minimize the records
        List<String> b2bSoldCustIdSet = new List<String>();
        Set<String> contEmailSet = new Set<String>();
        List<String> b2bSoldToCustName = new List<String>();
        String d2bSysMod = System.Label.D2B_SystemModStamp;
        DateTime d2bSysModStamp = Datetime.valueOf(d2bSysMod);
        
        Map<Id, String> caseToCustIdMap = new Map<Id, String>();
        
        For(Case csc : d2bCaseList){
            caseToCustIdMap.put(csc.Id, csc.B2B_Sold_to_Cust_Id__c);
            b2bSoldCustIdSet.add(csc.B2B_Sold_to_Cust_Id__c);
            contEmailSet.add(csc.Email_Address__c);
            b2bSoldToCustName.add(csc.B2B_Sold_to_Cust_Name__c);
        }
        //Creating Business Account when Not in Salesforce on the basis of B2B_Sold_to_Cust_Id__c (SAP Id)
        //US#1729080 
        if(b2bSoldCustIdSet.size() > 0){
            Map<String, Account> d2bAccExistMap = new Map<String, Account>();
            for(Account accRec: [Select Id, Name, IsPersonAccount, B2B_Sold_to_Cust_Id__c, D2B_type__c, B2B_Sold_to_Cust_Name__c from Account Where B2B_Sold_to_Cust_Id__c IN : b2bSoldCustIdSet AND B2B_Sold_to_Cust_Id__c != null AND IsPersonAccount = false AND SystemModStamp > :d2bSysModStamp Limit 50000]){
                d2bAccExistMap.put(accRec.B2B_Sold_to_Cust_Id__c, accRec);
            }
            //RecordType accRT = [SELECT Id FROM RecordType WHERE sObjectType='Account' AND Name='Business Account'];//check if recordtype is available in 1st query then use it    
            Id accRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();        
            List<Account> accToInsertLst = new List<Account>();
            for(Case cs : d2bCaseList){
                if(cs.B2B_Sold_to_Cust_Id__c != NULL && !d2bAccExistMap.containsKey(cs.B2B_Sold_to_Cust_Id__c)) {
                    Account newacc = new Account();
                    newacc.Name = cs.B2B_Sold_to_Cust_Name__c;
                    newacc.B2B_Sold_to_Cust_Name__c = cs.B2B_Sold_to_Cust_Name__c;
                    newacc.B2B_Sold_to_Cust_ID__c = cs.B2B_Sold_to_Cust_Id__c;
                    if(cs.B2B_Sold_to_Cust_Id__c != null && cs.B2B_Sold_to_Cust_Id__c.containsIgnoreCase('DA')){
                        newacc.D2B_type__c = 'DA';
                    }else{
                        newacc.D2B_type__c = 'PH';
                    }
                    newacc.RecordTypeId = accRT;
                    accToInsertLst.add(newacc);
                }
            }
            insert accToInsertLst;           
        }
        //Fetching all D2B Business Account and Storing in Map to use in Case
        Map<String, Account> d2bAccMap = new Map<String, Account>();
        if(b2bSoldCustIdSet.size() > 0){
            For(Account acc: [Select Id, Name, IsPersonAccount, B2B_Sold_to_Cust_Id__c, D2B_type__c, B2B_Sold_to_Cust_Name__c from Account Where B2B_Sold_to_Cust_Id__c IN : b2bSoldCustIdSet AND B2B_Sold_to_Cust_Id__c != null AND SystemModStamp > :d2bSysModStamp /*AND IsPersonAccount = false*/  Limit 50000]){
                d2bAccMap.put(acc.B2B_Sold_to_Cust_Id__c, acc);
            }
        }
        
        //Fetching all D2B Contact and Storing in Map so that it can be updated or inserted if it is not there
        Map<String, Contact> d2bConMap = new Map<String, Contact>();
        if(contEmailSet.size() > 0){
            For(Contact con : [Select Id, FirstName, LastName, MobilePhone, Email From Contact Where Email IN : contEmailSet Limit 50000 ]){
                d2bConMap.put(con.Email, con);
            }
        }
        
        //Iterating the Case records coming from Case Trigger to create/update Contact on the basis of Email
        Map<Id,Contact> conMap = new Map<Id,Contact>();
        
        For(Case csc : d2bCaseList){
            if(csc.B2B_Sold_to_Cust_Id__c != null){
                Contact cont = new Contact();
                //Checking if the contact present then only updating the fields
                if(csc.Last_Name__c != null && d2bConMap.containsKey(csc.Email_Address__c)){
                    
                    cont.Id = d2bConMap.get(csc.Email_Address__c).Id;
                    cont.FirstName = csc.First_Name__c;
                    cont.LastName = csc.Last_Name__c;
                    cont.MobilePhone = csc.Home_Phone__c;
                    cont.Language__c = csc.Language__c;
                    conMap.put(csc.Id, cont);
                }else{ //Creating the contact if not present on the basis of Email
                    if(d2bAccMap.size() > 0 && d2bAccMap.containsKey(csc.B2B_Sold_to_Cust_Id__c)){
                        cont.AccountId = d2bAccMap.get(csc.B2B_Sold_to_Cust_Id__c).Id;
                    }
                    cont.FirstName = csc.First_Name__c;
                    cont.LastName = csc.Last_Name__c;
                    cont.MobilePhone = csc.Home_Phone__c;
                    cont.Email = csc.Email_Address__c;
                    cont.Language__c = csc.Language__c;
                    conMap.put(csc.Id, cont);
                }
            }
        }
        try{
            if(!conMap.isEmpty()){
                upsert conMap.values();//keep null check before upsert - Saheli
            }
        }catch(Exception e){
            System.debug('*** You have encountered an error *** '+e);
        }
        
        //Iterating the Case records coming from Case Trigger to attach with Business Account on the basis of B2B_Sold_to_Cust_Id__c
        List<Case> caseList = new List<Case>();
        
        For(Case csc : d2bCaseList){
            if(csc.B2B_Sold_to_Cust_Id__c != null){
                //To avoid read-only error creating new instance of Case
                Case cc = new Case();
                cc.Id = csc.Id;
                if(d2bAccMap.size() > 0 && d2bAccMap.containsKey(csc.B2B_Sold_to_Cust_Id__c)){
                    cc.AccountId = d2bAccMap.get(csc.B2B_Sold_to_Cust_Id__c).Id;
                }
                if(d2bConMap.size() > 0 && d2bConMap.containsKey(csc.Email_Address__c)){
                    cc.ContactId = d2bConMap.get(csc.Email_Address__c).Id;
                }else{
                    cc.ContactId = conMap.get(csc.Id).Id;
                }
                caseList.add(cc);
            }
            
        }
        try{
            if(!caseList.isEmpty()){
                upsert caseList;//keep null check before upsert - Saheli
            }
        }catch(Exception e){
            System.debug('*** You have encountered an error *** '+e);
        }
        
        //Getting all fields of case on the basis of Id which has been inserted in this Trigger scenario
        List<Case> caseToEmailist = new List<Case>();
        if(caseList.size() > 0){
            Set<Id> casIdLst = new Set<Id>();
            for(Case cs: caseList){
                casIdLst.add(cs.Id);
            }
            caseToEmailist = d2bWebtocaseRecordNew(casIdLst);
        }
        
        //calling sendD2BVerificationEmail method
        if(caseToEmailist.size() >0){ //add conmap null check - Saheli
            sendD2BVerificationEmailNew(caseToEmailist, conMap.values());
        }
    }
    
    public static List<Case> d2bWebtocaseRecordNew(Set<Id> casIdLst){
        List<Case> caseList = new List<Case>();
        try {
            caseList = [Select Id, OwnerId, First_Name__c, Case_Domain__c, Home_Zip_Postal_Code__c, Home_State_Province__c, Email_Address__c, Home_City__c, Home_Street_Number__c, Home_Country__c,Language__c, Home_Phone__c, Salutation__c, Middle_Name__c, AccountId, Last_Name__c, IsJanRain__c, ContactId,Opt_In__c,Other_Phone__c,Home_House_Number__c,B2B_Sold_to_Cust_Id__c,B2B_Sold_to_Cust_Name__c from Case where Id IN :casIdLst];
        }Catch(QueryException e){
            //  catcherror(e);
        }
        return caseList;
    }
    
    public static void sendD2BVerificationEmailNew(list<Case> caseList, list<Contact> conList){
        
        //Getting all values from HybrisLanguage__c custom settings to match with Email Template
        Map<String,HybrisLanguage__c> hybrislanguageCSMap;
        hybrislanguageCSMap = HybrisLanguage__c.getAll();
                
        //Creating Map to store all Contacts and corressponsing Cases coming in Parameters
        Map<Id, List<Case>> mapOfConVsCase = new Map<Id, List<Case>>();
        for (Case varC : caseList){
            if(!mapOfConVsCase.containsKey(varC.ContactId)){
                mapOfConVsCase.put(varC.ContactId, new List<Case>{varC});
            }else{
                mapOfConVsCase.get(varC.ContactId).add(varC);
            }
        }
        
        //Creating Map to query all Email Template
        Map<String,EmailTemplate> mapEmailTemplt = new Map<String,EmailTemplate>();
        For(EmailTemplate emtm: [Select Id, Name From EmailTemplate Limit 50000]){
            mapEmailTemplt.put(emtm.Name,emtm);
        }
        
        //This case list will store all related Contact's cases
        List<Case> caseList2 = new List<Case>();
        Map<Id, EmailTemplate> contToTemplateMap = new Map<Id, EmailTemplate>();
        for (Contact varCon : conList){
            EmailTemplate et;
            //Getting all case in List from mapOfConVsCase Map
            caseList2 = mapOfConVsCase.get(varCon.Id);
            
            //The HybrisLanguage__c is mapped below which will take care of all repective language and Hybris email template
            if(hybrislanguageCSMap.keySet().contains(varCon.Language__c)&&(varCon.Language__c!=null && varCon.Language__c!='')){
                et = mapEmailTemplt.get(hybrislanguageCSMap.get(varCon.Language__c).Email_Template__c);
            }else{
                et = mapEmailTemplt.get(Label.HybrisDefaultEnglishEmail);
            }
            contToTemplateMap.put(varCon.Id, et);
        }
        //add et null check - Saheli
        //Single Message email methods
        OrgWideEmailAddress[] oweaHybris = [select Id,DisplayName, Address from OrgWideEmailAddress where Address =: Label.B2C_D2BReplyToAddress];
        
        Messaging.SingleEmailMessage[] emailMessageList = new Messaging.SingleEmailMessage[]{};
            for (Case varCase :caseList) {
                if(varCase.ContactId != NULL && contToTemplateMap.get(varCase.ContactId) != NULL){
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    if(varCase.Case_Domain__c == 'B2B Online Shop') {
                        if (oweaHybris.size() > 0){
                            mail.setOrgWideEmailAddressId(oweaHybris.get(0).Id);
                        }
                    }
                    String[] toAddresses = new String[] {varCase.Email_Address__c}; 
                        mail.setTargetObjectId(varCase.ContactId);
                    mail.setWhatId(varCase.Id);
                    if(varCase.Case_Domain__c == 'B2B Online Shop') {
                        mail.setReplyTo(Label.B2C_D2BReplyToAddress);    
                    }
                    mail.setTemplateId(contToTemplateMap.get(varCase.ContactId).Id);
                    mail.setUseSignature(false);
                    emailMessageList.add(mail);
                }
            }
        try{
            if(emailMessageList.size()>0){
                Messaging.sendEmail(emailMessageList);
            }
        }catch(Exception e){
            System.debug('**Exception occured in sending Email**'+e);
        }
    }
}