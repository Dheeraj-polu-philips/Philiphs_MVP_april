/*ClassName: B2C_AccountTriggerService
Description:This is a service class for AccountTrigger
Author: Dipali Vijapure
@Last Modified: 09/24/2014

* Modification Log ===================================================================================================
Date                       Author                           Modification description 
14 March 2016      Vishnu Dewarkonda     Userstory US181999, For updating the Account billing address to Service role address
23 Aug  2019        Ravi Kant               Line No 316- Adding check for future method
04 Jun 2021    Abhinaba Poddar/Prashant Chordia      US1341792:Updated the de-duplication logic in the methods: accountNameFormatted & phoneDuplicateCheckForAccount
04 Jun 2021     Abhinaba Poddar         US1370375: Added Gender field in the method accountDuplicateCheck
02 Dec 2024     PratapSingh Anshuman   US3490958: Moved below piece of code out of the loop to fix SONAR errors
04 Aug 2025     Shanvi Kayal   			US3874109: Optimized code per ApexGuru recommendations and standards.
28 Nov 2025    Mehaboob Arshiya        US4045090: PIL : ATHR Apex P1 US -4


**/

public with sharing class B2C_AccountTriggerService{
    //ststic variable declaration
    static final string noneReported = 'None Reported';
    public static string acctinfo;
    public static string personemailid;
    public static boolean chkFlag = true;
    public static set<string>accountvalues  = new set<string>();
    public static string HCB2BManager = 'HC B2B Manager';
    public static string HCB2BSupport = 'HC B2B Support';
    public static string HCConsumerExperienceManager = 'HC Consumer Experience Manager';
    public static string HCReportingManager= 'HC Reporting Manager';
    public static string HCSupportAgent= 'HC Support Agent';
    public static string HCConsumerExperienceAdmin= 'HC Consumer Experience Admin';
    public static string PHMReadOnly= 'PHM Read Only';
    public static string SRCConsumerAdministrator= 'SRC Consumer Administrator';
    public static string SRCConsumerExperienceManager= 'SRC Consumer Experience Manager';
    public static string SRCConsumerSalesAgent= 'SRC Consumer Sales Agent';
    public static string HCPartnerAdminLoginBased= 'HC Partner Admin Login Based';
    public static string HCPartnerAgentLoginBased= 'HC Partner Agent Login Based';
    public static string HCPartnerAdmin= 'HC Partner Admin';
    public static string HCPartnerAgent= 'HC Partner Agent';
    public static string ENCD = 'AES256';
    
    //US107201 : This method is used to encrypt Account Information
    public static void encryptData(list<Account> accountList) {
        try {
            string allergies;
            string medicalConditionsAL;
            string medicalConditionsMZ;
            string birthDate;            
            for(Account acc:accountList){
                //Get the existing values on person account
                List<string>encrpytDataList = new List<string>();
                allergies = acc.Allergies__pc;
                medicalConditionsAL = acc.Medical_Conditions_A_L__pc;
                medicalConditionsMZ = acc.Medical_Conditions_M_Z__pc;
                birthDate = String.valueOf(acc.PersonBirthdate);
                //Copy the value for encryption
                
                acc.Allergies_Encrypted__pc = allergies;                
                acc.Medical_Conditions_A_L_Encrypted__pc = medicalConditionsAL;                
                acc.Medical_Conditions_M_Z_Encrypted__pc = medicalConditionsMZ;                
                acc.Birthdate_Encrypted__pc = birthDate;
                //Add the data to be encrypted to the list
                encrpytDataList.add(medicalConditionsAL);
                encrpytDataList.add(medicalConditionsMZ);
                encrpytDataList.add(allergies);
                encrpytDataList.add(birthDate);
                
                //verify that List is not null
                if(encrpytDataList!= Null && !encrpytDataList.isEmpty()){
                    for(integer i = 0; i<encrpytDataList.size();i++){
                        //Encrypt the data
                        Blob key = Blob.valueOf('J4Oq5Drxj09ctrLW5k6y6fjl2N5Er8iW');
                        if(encrpytDataList[i] != null){
                            Blob data = Blob.valueOf(encrpytDataList[i]);
                            Blob encryptedData = Crypto.encryptWithManagedIV(ENCD, key, data);
                            String encodedCipherText = EncodingUtil.base64Encode(encryptedData);
                            //Copy the encrypted data in the new fields created for outbound message
                            if(i==0)
                                acc.Medical_Conditions_A_L_Encrypted__pc  =  encodedCipherText;
                            if(i==1)
                                acc.Medical_Conditions_M_Z_Encrypted__pc = encodedCipherText; 
                            if(i==2)
                                acc.Allergies_Encrypted__pc = encodedCipherText;
                            if(i==3)
                                acc.Birthdate_Encrypted__pc = encodedCipherText;
                        }
                    }
                }
            }            
        } 
        catch(Exception e){
            system.debug('!e'+e);
        }        
    }
    //B2C:R2:US113505 This method is used to decrypt Account information coming from SSP
    public static void decryptData(list<Account> accountList) {
        try{
            //Variable Declaration
            /*string userId;
String profileId; 
List<Profile> profile = [Select Id from Profile where Name = 'Integration Agent' limit 1];
string integrationProfileId;*/
            map<Id,Account> lastModifiedByIdAccountMap = new map<Id,Account>();
            List<Account>decryptAccountList = new List<Account>();
            
            
            //Check if the Accounts are being updated by integration user    
            //US3874109 Replaced explicit loop with addAll() to efficiently copy all accounts from accountList to decryptAccountList at once -Shanvi Kayal
            decryptAccountList.addAll(accountList);
            
            if(decryptAccountList!= Null && !decryptAccountList.isEmpty()){
                for(Account decryptAcc:decryptAccountList){
                    List<string>decrpytDataList = new List<string>();
                    
                    decrpytDataList.add(decryptAcc.Medical_Conditions_A_L_Encrypted__pc);
                    
                    decrpytDataList.add(decryptAcc.Medical_Conditions_M_Z_Encrypted__pc);
                    
                    decrpytDataList.add(decryptAcc.Allergies_Encrypted__pc);
                    
                    decrpytDataList.add(decryptAcc.Birthdate_Encrypted__pc);
                    
                    if(decrpytDataList!= Null && !decrpytDataList.isEmpty()){
                        for(integer j = 0; j<decrpytDataList.size();j++){
                            //Decrypt the data
                            Blob key = Blob.valueOf('J4Oq5Drxj09ctrLW5k6y6fjl2N5Er8iW');
                            if(decrpytDataList[j] != null && decrpytDataList[j] != ''){
                                Blob data = EncodingUtil.base64Decode(decrpytDataList[j]);
                                Blob decryptedData = Crypto.decryptWithManagedIV(ENCD, key, data);
                                string decryptedString = decryptedData.toString();
                                //Copy the decrypted data in the back in the Account fields
                                if(j==0)
                                    decryptAcc.Medical_Conditions_A_L__pc = decryptedString;
                                if(j==1)
                                    decryptAcc.Medical_Conditions_M_Z__pc = decryptedString; 
                                if(j==2)
                                    decryptAcc.Allergies__pc = decryptedString;
                                if(j==3){
                                    Date myDate = Date.valueOf(decryptedString);
                                    decryptAcc.PersonBirthdate = myDate;
                                }
                            }else{
                                if(j==0)
                                    decryptAcc.Medical_Conditions_A_L__pc = null;
                                if(j==1)
                                    decryptAcc.Medical_Conditions_M_Z__pc = null; 
                                if(j==2)
                                    decryptAcc.Allergies__pc = null;
                                if(j==3){
                                    decryptAcc.PersonBirthdate = null;
                                }
                                
                            }
                        }    
                    }
                }
            }
            // }
        }
        catch(Exception e){
            system.debug('!e'+e);
        }
        
    }
    
    // Method for US97424: Account De-duplication check   
    public static void accountDuplicateCheck(list<Account> duplicatecheckAccountList) {
        try {
            //variable Declaration
            Set<String> firstNameSet = new Set<String>();
            Set<String> lastNameSet = new Set<String>();
            Set<String> personEmailSet = new Set<String>();
            Set<String> mobilePhoneSet = new Set<String>();
            Set<String> homePhoneSet = new Set<String>();
            Set<String> otherPhoneSet = new Set<String>();
            Set<Date> PersonBirthdateSet = new Set<Date>();
            List<Account>accountQueryList = new List<Account>();
            List<Account>duplicateAccountList = new List<Account>();
            List<Account>potentialDuplicateAccountList = new List<Account>();
            Map<String,String> key1Map = new Map<String,String>();
            Map<String,String> key2Map = new Map<String,String>();
            Map<String,String> key3Map = new Map<String,String>();
            Map<String,String> key4Map = new Map<String,String>();
            Map<String,String> key5Map = new Map<String,String>();
            Map<ID,String> customerIdMap= new Map<ID,String>();
            
            
            //null Check
            if (duplicatecheckAccountList!= Null && !duplicatecheckAccountList.isEmpty()) {
                //loop through the list
                for (Account dupacc : duplicatecheckAccountList) {
                    if (dupacc.IsPersonAccount == true) {
                        if (dupacc.FirstName != Null && dupacc.FirstName != '') {
                            firstNameSet.add(dupacc.FirstName);
                        }
                        if (dupacc.LastName != Null && dupacc.LastName != '') {
                            lastNameSet.add(dupacc.LastName);
                        }
                        if (dupacc.PersonEmail != Null && dupacc.PersonEmail != '') {
                            personEmailSet.add(dupacc.PersonEmail);
                        }
                        if (dupacc.PersonMobilePhone != Null && dupacc.PersonMobilePhone != '') {
                            mobilePhoneSet.add((dupacc.PersonMobilePhone));
                        }
                        if (dupacc.PersonHomePhone!= Null && dupacc.PersonHomePhone!= '') {
                            homePhoneSet.add((dupacc.PersonHomePhone));
                        }
                        if (dupacc.PersonBirthdate != Null) {
                            PersonBirthdateSet.add(dupacc.PersonBirthdate);
                        }   
                        if (dupacc.PersonOtherPhone != Null) {
                            otherPhoneSet.add(dupacc.PersonOtherPhone);
                        }
                    }               
                }
            }

            try {
            accountQueryList= [SELECT Id,FirstName,LastName,PersonEmail,PersonMobilePhone,PersonHomePhone,PersonBirthdate,PersonOtherPhone,Customer_ID__c FROM Account where 
                ((FirstName IN:firstNameSet AND LastName IN:lastNameSet AND PersonEmail IN:personEmailSet) 
                OR (FirstName IN:firstNameSet AND LastName IN:lastNameSet AND PersonMobilePhone IN:mobilePhoneSet)
                OR (FirstName IN:firstNameSet AND LastName IN:lastNameSet AND PersonHomePhone IN:homePhoneSet) 
                OR (FirstName IN:firstNameSet AND LastName IN:lastNameSet AND PersonOtherPhone IN:otherPhoneSet) 
                OR (PersonEmail IN:personEmailSet))AND (IsPersonAccount = true) limit 50000];
        }
        catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
            
            //null check   
            if (accountQueryList!= Null && !accountQueryList.isEmpty()) {
                //Populate the Maps with unique key
                for (Account dupacclist : accountQueryList) {
                    if (dupacclist.PersonEmail != '' && dupacclist.PersonEmail != null) {
                        key1Map.put(dupacclist.FirstName+dupacclist.LastName+dupacclist.PersonEmail,dupacclist.Id);
                    }
                    if (dupacclist.PersonMobilePhone != '' && dupacclist.PersonMobilePhone != null) {
                        key2Map.put(dupacclist.FirstName+dupacclist.LastName+dupacclist.PersonMobilePhone,dupacclist.Id);
                    }
                    if (dupacclist.PersonHomePhone != '' && dupacclist.PersonHomePhone != null) {
                        key3Map.put(dupacclist.FirstName+dupacclist.LastName+dupacclist.PersonHomePhone,dupacclist.Id);
                    }
                    if (dupacclist.PersonEmail != '' && dupacclist.PersonEmail != null) {
                        key4Map.put(dupacclist.PersonEmail,dupacclist.Id);
                    }
                    if (dupacclist.PersonOtherPhone != '' && dupacclist.PersonOtherPhone != null) {
                        key5Map.put(dupacclist.FirstName+dupacclist.LastName+dupacclist.PersonOtherPhone,dupacclist.Id);
                    }
                    customerIdMap.put(dupacclist.Id, dupacclist.Customer_ID__c);  
                } 
            }
            
            if (duplicatecheckAccountList!= Null && !duplicatecheckAccountList.isEmpty()) {
                //Check for potential duplicates
                for (Account potentialdupaccchek : duplicatecheckAccountList) {
                    if (potentialdupaccchek.IsPersonAccount == true) {   
                        if (potentialdupaccchek.personemail != null && (!key1Map.containskey(potentialdupaccchek.FirstName+potentialdupaccchek.LastName+potentialdupaccchek.PersonEmail))&&
                            (key4Map.containskey(potentialdupaccchek.PersonEmail))) {
                                potentialdupaccchek.Potential_Duplicate__c = true;  

                            }
                    }
                }
                //Check for duplicates
                Integer i= 0;
                string customerId;
                string sfdcId;
                
                for (Account dupaccchek : duplicatecheckAccountList) { 
                    if (dupaccchek.IsPersonAccount == true) {
                        if (key1Map.containskey(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonEmail)) {
                            customerId = customerIdMap.get((key1Map.get(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonEmail)));
                            sfdcId = (key1Map.get(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonEmail));
                            string dob = '';
                            if (dupaccchek.PersonBirthdate != null) {
                                dob = string.valueof(dupaccchek.PersonBirthdate);
                            }
                            acctinfo = sfdcid+':'+dupaccchek.personhomePhone+':'+ dupaccchek.Home_Phone_Ext__pc+':'+
                                dupaccchek.PersonMobilePhone+':'+dupaccchek.personOtherphone+
                                ':'+dupaccchek.Phone_Type__pc +':'+ dupaccchek.Other_Phone_Ext__pc +':'
                                +dupaccchek.personemail+':'+dupaccchek.Home_Complex_Facility_Name__pc+':'+
                                +dupaccchek.PersonOtherStreet+':'+dupaccchek.PersonOtherCity + ':'+
                                dupaccchek.PersonOtherState +':'+dupaccchek.PersonOtherCountry+':'+
                                dupaccchek.PersonOtherPostalCode+':'+dupaccchek.Language__c +':'+
                                dob+':'+dupaccchek.Gender__c;  //US1370375: Added Gender field                       
                            accountvalues.add(acctinfo);
                            
                            //***DONT NOT CHANGE THE ERROR MESSAGE - ERROR MESSAGE - DUPLICATE_ACCOUNT - IS DEPENDANCY ON ACG EXTERNAL SYSTEM
                            trigger.new[i].adderror('DUPLICATE_ACCOUNT  ' + dupaccchek.FirstName + ' ' + dupaccchek.LastName + ' ' + 'already exists as an Account with Customer ID as ' + customerId  + ' ' + ' and Record Id : ' + sfdcId);  
                        }
                        else if (key2Map.containskey(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonMobilePhone)) {
                            customerId = customerIdMap.get((key2Map.get(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonMobilePhone)));                         
                            sfdcId = (key2Map.get(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonMobilePhone));
                            string dob = '';
                            if (dupaccchek.PersonBirthdate != null) {
                                dob = string.valueof(dupaccchek.PersonBirthdate);
                            }
                            acctinfo = sfdcid+':'+dupaccchek.personhomePhone+':'+ dupaccchek.Home_Phone_Ext__pc+':'+
                                dupaccchek.PersonMobilePhone+':'+dupaccchek.personOtherphone+
                                ':'+dupaccchek.Phone_Type__pc +':'+ dupaccchek.Other_Phone_Ext__pc +':'
                                +dupaccchek.personemail+':'+dupaccchek.Home_Complex_Facility_Name__pc+':'+
                                +dupaccchek.PersonOtherStreet+':'+dupaccchek.PersonOtherCity + ':'+
                                dupaccchek.PersonOtherState +':'+dupaccchek.PersonOtherCountry+':'+
                                dupaccchek.PersonOtherPostalCode+':'+dupaccchek.Language__c +':'+
                                dob+':'+dupaccchek.Gender__c;  //US1370375: Added Gender field                       
                            accountvalues.add(acctinfo);
                            //***DONT NOT CHANGE THE ERROR MESSAGE - ERROR MESSAGE - DUPLICATE_ACCOUNT - IS DEPENDANCY ON ACG EXTERNAL SYSTEM
                            trigger.new[i].adderror('DUPLICATE_ACCOUNT  ' + dupaccchek.FirstName + ' ' + dupaccchek.LastName + ' ' + 'already exists as an Account with Customer ID as ' + customerId  + ' ' + ' and Record Id : ' + sfdcId);
                        }
                        else if (key3Map.containskey(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonHomePhone)) {
                            customerId = customerIdMap.get((key3Map.get(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonHomePhone)));
                            sfdcId = (key3Map.get(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonHomePhone));
                            string dob = '';
                            if (dupaccchek.PersonBirthdate != null) {
                                dob = string.valueof(dupaccchek.PersonBirthdate);
                            }
                            acctinfo = sfdcid+':'+dupaccchek.personhomePhone+':'+ dupaccchek.Home_Phone_Ext__pc+':'+
                                dupaccchek.PersonMobilePhone+':'+dupaccchek.personOtherphone+
                                ':'+dupaccchek.Phone_Type__pc +':'+ dupaccchek.Other_Phone_Ext__pc +':'
                                +dupaccchek.personemail+':'+dupaccchek.Home_Complex_Facility_Name__pc+':'+
                                +dupaccchek.PersonOtherStreet+':'+dupaccchek.PersonOtherCity + ':'+
                                dupaccchek.PersonOtherState +':'+dupaccchek.PersonOtherCountry+':'+
                                dupaccchek.PersonOtherPostalCode+':'+dupaccchek.Language__c +':'+
                                dob+':'+dupaccchek.Gender__c;   //US1370375: Added Gender field
                            accountvalues.add(acctinfo);
                            //***DONT NOT CHANGE THE ERROR MESSAGE - ERROR MESSAGE - DUPLICATE_ACCOUNT - IS DEPENDANCY ON ACG EXTERNAL SYSTEM
                            trigger.new[i].adderror('DUPLICATE_ACCOUNT  ' + dupaccchek.FirstName + ' ' + dupaccchek.LastName + ' ' + 'already exists as an Account with Customer ID as ' + customerId  + ' ' + ' and Record Id : ' + sfdcId); 
                        }
                        else if (key5Map.containskey(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonOtherPhone)) {
                            customerId = customerIdMap.get((key5Map.get(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonOtherPhone)));
                            sfdcId = (key5Map.get(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonOtherPhone));
                            string dob = '';
                            if (dupaccchek.PersonBirthdate != null) {
                                dob = string.valueof(dupaccchek.PersonBirthdate);
                            }
                            acctinfo = sfdcid+':'+dupaccchek.personhomePhone+':'+ dupaccchek.Home_Phone_Ext__pc+':'+
                                dupaccchek.PersonMobilePhone+':'+dupaccchek.personOtherphone+
                                ':'+dupaccchek.Phone_Type__pc +':'+ dupaccchek.Other_Phone_Ext__pc +':'
                                +dupaccchek.personemail+':'+dupaccchek.Home_Complex_Facility_Name__pc+':'+
                                +dupaccchek.PersonOtherStreet+':'+dupaccchek.PersonOtherCity + ':'+
                                dupaccchek.PersonOtherState +':'+dupaccchek.PersonOtherCountry+':'+
                                dupaccchek.PersonOtherPostalCode+':'+dupaccchek.Language__c +':'+
                                dob+':'+dupaccchek.Gender__c;   //US1370375: Added Gender field
                            accountvalues.add(acctinfo);
                            //***DONT NOT CHANGE THE ERROR MESSAGE - ERROR MESSAGE - DUPLICATE_ACCOUNT - IS DEPENDANCY ON ACG EXTERNAL SYSTEM
                            trigger.new[i].adderror('DUPLICATE_ACCOUNT  ' + dupaccchek.FirstName + ' ' + dupaccchek.LastName + ' ' + 'already exists as an Account with Customer ID as ' + customerId  + ' ' + ' and Record Id : ' + sfdcId);  
                        }
                        i++ ;                    
                    }                 
                }
                if (!System.isFuture()) {
                    B2C_AccountFutureClass.updateAccountInformation(accountvalues);
                }
            } 
        }
        catch(Exception e) {
            system.debug('!e'+e);
        }
    }
    
    //Start-US181999
    /*public static void copyAddress2ServiceRole(Set<Id> accountId) {
        try{
            ID rectypeid = Schema.SObjectType.Service_Role__c.getRecordTypeInfosByName().get('Payer').getRecordTypeId(); 
            List<Service_role__c> srvRoleList = B2C_ServiceRolesDAO.copyAddressFromAccount(accountId,rectypeid);
            Map<Id,Account> accMap = new Map<Id,Account>();
            List<account> accList = B2C_AccountDAO.getAccountListAddress(accountId);
            
            for(Account acc : accList){
                accMap.put(acc.Id,acc);
            }
            
            Map<Id,List<Service_role__c>> accSrvcMap = new Map<Id,List<Service_role__c>>();
            for (Service_role__c sr :srvRoleList){
                if (accSrvcMap.containskey(sr.Person_Account__c)){
                    accSrvcMap.get(sr.Person_Account__c).add(sr);
                }
                else{
                    accSrvcMap.put(sr.Person_Account__c,new List<Service_role__c>());
                    accSrvcMap.get(sr.Person_Account__c).add(sr);
                }
            }
            
            List<Service_role__c> srvUpdateList = new List<Service_role__c>();
            for (Id i : accSrvcMap.keyset()){
                Account acc = accMap.get(i);//trigger.newMap.get(i);
                for (Service_role__c s  : accSrvcMap.get(i)){
                    s.City__c=acc.BillingCity;
                    s.Country__c=acc.BillingCountryCode;
                    s.State__c=acc.BillingStateCode;
                    s.Street__c=acc.BillingStreet ;
                    s.PostalCode__c= acc.BillingPostalCode;
                    srvUpdateList.add(s);
                }
                
            }
            if(srvUpdateList!=null || !srvUpdateList.isEmpty() )
                    update srvUpdateList;
        }
        Catch(Exception e){
            System.debug('An Error occurs'+ e.getMessage());
        }
    } */
    
    //End-US181999
    
    //US-666011 Restrictions on First and Last Name
    public static void accountNameFormatted(List<account> accList) {
        try{
            if(UserInfo.getUserId() != null){
                Id currrentUserId = UserInfo.getProfileId();
                //Code fix to avoid the Query exception in sprint : SP_2111, workitem=1241694
                //When Spain bot creates Cases and Account it will created through Automated Process User, which do not have any profile assigned.
                String currentProfileName;
                if(UserInfo.getName() == 'Automated Process'){
                    currentProfileName = 'System Administrator';
                }else{
                    currentProfileName = [SELECT Name FROM Profile WHERE Id =: currrentUserId LIMIT 1].Name;
                }
                
                /*List<PermissionSetAssignment> permissionSetList = [SELECT PermissionSetId 
FROM PermissionSetAssignment 
WHERE AssigneeId= :UserInfo.getUserId() AND PermissionSet.Name = 'ACG_Integration_User_Permission_Set' LIMIT 1];*/
                
                //US1341792:Commented above code and added below profile check - START
                List<String> ACGProfiles = System.Label.ACGProfiles_for_Phone_DedupCheck.Split(',');
                for(integer i =0; i<ACGProfiles.size(); i++){
                    ACGProfiles[i] = ACGProfiles[i].trim();
                }
                
                if(ACGProfiles.contains(currentProfileName))
                    //US1341792:Commented above code and added below profile check - END
                {
                    string accFirstLetter = accList[0].FirstName.substring(0,1).touppercase();
                    string accRemainingFirstNameLetter = accList[0].FirstName.substring(1,accList[0].FirstName.length()).toLowercase();
                    string accLastNameLetter = accList[0].LastName.substring(0,1).touppercase();
                    string accRemainingLastNameLetter = accList[0].LastName.substring(1,accList[0].LastName.length()).toLowercase();
                    accList[0].FirstName = accFirstLetter + accRemainingFirstNameLetter;
                    accList[0].LastName = accLastNameLetter + accRemainingLastNameLetter;
                }
            }
        }
        Catch(Exception e){
            System.debug('An Error occurs:'+e.getLineNumber()+''+ e.getMessage());
        }
        
    }
    
    //US-686407
    public static void DOBMandatory(List<account> accList) {
        try{
            if(UserInfo.getUserId() != null){
                Id currrentUserId = UserInfo.getProfileId();
                String currentProfileName;
                if(UserInfo.getName() == 'Automated Process'){
                    currentProfileName = 'System Administrator';
                }else{
                    currentProfileName = [SELECT Name FROM Profile WHERE Id =: currrentUserId LIMIT 1].Name;
                }
                
                Id accountRecordType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
                List<ServiceContract> serviceContractList = [SELECT Id,AccountId FROM ServiceContract WHERE AccountId =:accList[0].Id];
                
                for(account acc: accList){
                    if(currentProfileName == HCB2BManager || currentProfileName == HCB2BSupport || currentProfileName == HCConsumerExperienceManager ||
                       currentProfileName == HCReportingManager || currentProfileName == HCSupportAgent || currentProfileName == HCConsumerExperienceAdmin ||
                       currentProfileName == PHMReadOnly || currentProfileName == SRCConsumerAdministrator || currentProfileName == SRCConsumerExperienceManager || currentProfileName == SRCConsumerSalesAgent ||
                       currentProfileName == HCPartnerAdminLoginBased || currentProfileName == HCPartnerAgentLoginBased || currentProfileName == HCPartnerAdmin || currentProfileName == HCPartnerAgent){
                           if(acc.RecordTypeId == accountRecordType && serviceContractList.size()>0){
                               if((acc.PersonBirthdate == null)){
                                   acc.addError('Date of Birth field is mandatory for an Account linked to a Medical alert service.');
                               }
                               
                           }
                       }
                }
            }
            
        }
        catch(Exception e)
        {
            system.debug('An Error occurs:'+e.getLineNumber()+''+ e.getMessage());
        }     
    }
    //US686406
    public static void phoneDuplicateCheckForAccount(list<Account> duplicatecheckAccountList) {
        try{
            if(UserInfo.getUserId() != null){
                Id currrentUserId = UserInfo.getProfileId();
                String currentProfileName;
                if(UserInfo.getName() == 'Automated Process'){
                    currentProfileName = 'System Administrator';
                }else{
                    currentProfileName = [SELECT Name FROM Profile WHERE Id =: currrentUserId LIMIT 1].Name;
                }
                
                //US1341792:Added below profile check - START
                List<String> ACGProfiles = System.Label.ACGProfiles_for_Phone_DedupCheck.Split(',');
                for(integer i =0; i<ACGProfiles.size(); i++){
                    ACGProfiles[i] = ACGProfiles[i].trim();
                }
                
                if(ACGProfiles.contains(currentProfileName))
                    //US1341792:Added below profile check - END
                {
                    Id accountRecordType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
                    
                    List<account> duppCheckList = [SELECT Id, FirstName, LastName,PersonBirthdate, personhomePhone, PersonMobilePhone, personOtherphone,Customer_ID__c, PersonEmail 
                                                   FROM account 
                                                   WHERE (FirstName =: duplicatecheckAccountList[0].FirstName 
                                                          AND LastName =: duplicatecheckAccountList[0].LastName
                                                          /*AND PersonBirthdate =: duplicatecheckAccountList[0].PersonBirthdate
AND Customer_ID__c !=: duplicatecheckAccountList[0].Customer_ID__c*/
                                                          //US1341792: Commented above code and updated the below phone checks
                                                          AND((PersonMobilePhone!= null AND PersonMobilePhone!= '' AND (PersonMobilePhone =: duplicatecheckAccountList[0].personhomePhone OR PersonMobilePhone =: duplicatecheckAccountList[0].personOtherphone OR PersonMobilePhone =: duplicatecheckAccountList[0].personMobilephone))
                                                              OR (personhomePhone!= null AND personhomePhone!= '' AND (personhomePhone =: duplicatecheckAccountList[0].PersonMobilePhone OR personhomePhone =: duplicatecheckAccountList[0].personOtherphone OR personhomePhone =: duplicatecheckAccountList[0].personHomephone))
                                                              OR (personOtherphone!=null AND personOtherphone!='' AND (personOtherphone =: duplicatecheckAccountList[0].personhomePhone OR personOtherphone =: duplicatecheckAccountList[0].PersonMobilePhone OR personOtherphone =: duplicatecheckAccountList[0].PersonOtherPhone))
                                                              OR (PersonEmail!=null AND PersonEmail!='' AND (PersonEmail =: duplicatecheckAccountList[0].PersonEmail))))];
                    
                    if(duppCheckList != null && duppCheckList.size() > 0){
                        if(duplicatecheckAccountList[0].RecordtypeId == accountRecordType){
                            for(account acc : duppCheckList){
                                //duplicatecheckAccountList[0].adderror('Duplicate Account found, existing Customer Id ' +acc.Customer_ID__c);
                                //US1341792: Updated the above error message as below
                                duplicatecheckAccountList[0].adderror('DUPLICATE_ACCOUNT - ' + acc.FirstName + ' ' + acc.LastName + ' ' + 'already exists as an Account with Customer ID as ' + acc.Customer_ID__c  + ' ' + ' and Record Id : ' + acc.Id);
                            }
                        }
                    }
                }
            }
        }
        Catch(Exception e){
            System.debug('An Error occurs:'+e.getLineNumber()+''+ e.getMessage());
        }
    }
    
    public static boolean acgAccountCheck(list<account> accList) {        
        Set<id> accIds = new Set<id>();
        for(account acc :accList) { 
            accIds.add(acc.id);
        }        
        List<ServiceContract> SCList = [Select id from ServiceContract where accountId in : accIds and account.IsPersonAccount = true];
        List<Service_Role__c> SRList = [SELECT id FROM Service_Role__c where Person_Account__c in : accIds and Person_Account__r.IsPersonAccount = false];
        if (SCList.size()>0  || SRList.size()>0) {
            chkFlag = false;
        }
        else {
            chkFlag = true;             
        }
        return chkFlag;
    }
    
    public static void accountDuplicateCheckNew(List<Account> accountList) {
        if (accountList == null || accountList.isEmpty()) {
            return;
        }
        
        List<Account> personAccounts = new List<Account>();
        for (Account acc : accountList) {
            if (acc.IsPersonAccount) {
                personAccounts.add(acc);
            }
        }
        if (personAccounts.isEmpty()) {
            return;
        }
        
        Set<String> mobilePhones = new Set<String>();
        Set<String> homePhones = new Set<String>();
        Set<String> otherPhones = new Set<String>();
        Set<String> emails = new Set<String>();
        Set<String> firstLastHomePhoneKeys = new Set<String>();
        
        for (Account acc : personAccounts) {
            if (String.isNotBlank(acc.PersonMobilePhone)) {
                mobilePhones.add(acc.PersonMobilePhone);
            }
            if (String.isNotBlank(acc.PersonHomePhone)) {
                homePhones.add(acc.PersonHomePhone);
            }
            if (String.isNotBlank(acc.PersonOtherPhone)) {
                otherPhones.add(acc.PersonOtherPhone);
            }
            if (String.isNotBlank(acc.PersonEmail)) {
                emails.add(acc.PersonEmail.toLowerCase());
            }
            if (String.isNotBlank(acc.FirstName) && String.isNotBlank(acc.LastName) && String.isNotBlank(acc.PersonHomePhone)) {
                firstLastHomePhoneKeys.add(acc.FirstName.toLowerCase() + '|' + acc.LastName.toLowerCase() + '|' + acc.PersonHomePhone);
            }
        }
        
        List<Account> existingAccounts = [SELECT Id, PersonMobilePhone, PersonHomePhone, PersonOtherPhone, PersonEmail, FirstName, LastName FROM Account WHERE IsPersonAccount = TRUE
            AND (PersonMobilePhone IN :mobilePhones OR PersonHomePhone IN :homePhones OR PersonOtherPhone IN :otherPhones OR PersonEmail IN :emails)];
        
        Map<String, Account> phoneEmailMap = new Map<String, Account>();
        Map<String, Account> namePhoneMap = new Map<String, Account>();
        
        for (Account acc : existingAccounts) {
            if (String.isNotBlank(acc.PersonEmail)) {
                phoneEmailMap.put(acc.PersonEmail.toLowerCase(), acc);
            }
            if (String.isNotBlank(acc.PersonMobilePhone)) {
                phoneEmailMap.put(acc.PersonMobilePhone, acc);
            }
            if (String.isNotBlank(acc.PersonHomePhone)) {
                phoneEmailMap.put(acc.PersonHomePhone, acc);
            }
            if (String.isNotBlank(acc.PersonOtherPhone)) {
                phoneEmailMap.put(acc.PersonOtherPhone, acc);
            }
            if (String.isNotBlank(acc.FirstName) && String.isNotBlank(acc.LastName) && String.isNotBlank(acc.PersonHomePhone)) {
                String key = acc.FirstName.toLowerCase() + '|' + acc.LastName.toLowerCase() + '|' + acc.PersonHomePhone;
                namePhoneMap.put(key, acc);
            }
        }
        
        for (Account acc : personAccounts) {
            Boolean hasEmail = String.isNotBlank(acc.PersonEmail);
            Boolean hasMobile = String.isNotBlank(acc.PersonMobilePhone);
            String accEmailLower = hasEmail ? acc.PersonEmail.toLowerCase() : null;
            
            if (hasEmail && hasMobile) {
                for (Account existingAcc : existingAccounts) {
                    if (existingAcc.Id != acc.Id && existingAcc.PersonEmail != null && existingAcc.PersonEmail.equalsIgnoreCase(acc.PersonEmail) &&
                        (existingAcc.PersonMobilePhone == acc.PersonMobilePhone || existingAcc.PersonHomePhone == acc.PersonMobilePhone || existingAcc.PersonOtherPhone == acc.PersonMobilePhone)) {
                        acc.addError('DUPLICATE_ACCOUNT: Person account already exists with same Email & Mobile Number.');
                        break;
                    }
                }
            }
            else if (hasEmail) {
                Account existing = phoneEmailMap.get(accEmailLower);
                if (existing != null && existing.Id != acc.Id) {
                    acc.addError('DUPLICATE_ACCOUNT: Person account already exists with same Email.');
                }
            }
            else if (hasMobile) {
                Account existing = phoneEmailMap.get(acc.PersonMobilePhone);
                if (existing != null && existing.Id != acc.Id) {
                    acc.addError('DUPLICATE_ACCOUNT: Person account already exists with same Mobile Number.');
                }
            }
            else if (String.isNotBlank(acc.FirstName) && String.isNotBlank(acc.LastName) && String.isNotBlank(acc.PersonHomePhone)) {
                String key = acc.FirstName.toLowerCase() + '|' + acc.LastName.toLowerCase() + '|' + acc.PersonHomePhone;
                Account existing = namePhoneMap.get(key);
                if (existing != null && existing.Id != acc.Id) {
                    acc.addError('DUPLICATE_ACCOUNT: Person account already exists with same First Name, Last Name and Home Phone.');
                }
            }
        }
    }
    
    public static void validateAccountMultiSelectPickLists(List<Account>newTriggerList) {
         //SOQL Optimization changes
         /*Id UserId=UserInfo.getUserId();
         list<User> UserProfileIdList= new List<User>();
         If(UserId!=null) {
            UserProfileIdList=[select Id,ProfileID from user where id=:UserId limit 1];
         }
         List<Profile> integrationAgentProfileList= new List<Profile>();
         integrationAgentProfileList=[SELECT Id,Name FROM Profile WHERE Name =:Label.B2C_Integration_Agent_Profile_Name Limit 1];
         */
         Id currentUserProfileId = UserInfo.getProfileId();
         if(currentUserProfileId !=  System.Label.B2C_IntegrationAgentProfileId) {   
             for(Account accLoopVar:newTriggerList) {
                 if( accLoopVar.Medical_Conditions_A_L__pc!=null && accLoopVar.Medical_Conditions_A_L__pc.contains(noneReported) && accLoopVar.Medical_Conditions_A_L__pc.contains(';') ) {
                     accLoopVar.addError(Label.B2C_Medical_Conditions_A_L_Validation_Message);
                 }
                 if(accLoopVar.Medical_Conditions_M_Z__pc!=null && accLoopVar.Medical_Conditions_M_Z__pc.contains(noneReported) && accLoopVar.Medical_Conditions_M_Z__pc.contains(';') ) {
                     accLoopVar.addError(Label.B2C_Medical_Conditions_M_Z_Validation_Message);
                 }
                 if(accLoopVar.Allergies__pc!=null && accLoopVar.Allergies__pc.contains(noneReported) && accLoopVar.Allergies__pc.contains(';') ) {
                     accLoopVar.addError(Label.B2C_Allergies_Validation_Message);
                 }    
             
             
            }
        }
    }
}