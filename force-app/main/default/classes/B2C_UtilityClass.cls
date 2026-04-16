/**
* @ClassName         : B2C_UtilityClass
* @Description       : This is utility class for storing the test data of B2C classes.
* @Last Modified     : 25/10/2014
* @Discussion points : No Information
* Modification Log ========================================
Ver      Date         Author             Modification description --- ---- ------ -------------
5.5     04/15/2016  Bijesh Kumar        Added utility method for error logging of class B2C_ErrorLogUtility (US183811)
6.5     05/11/2016  Sujit Nirkhe        Added utility method for error logging of class B2C_ErrorLogUtility for SAP interface (US183455)
6.5     05/12/2016  Vishnu Dewarkonda   Added utility method for Test Class 'B2C_ServicePlanAndMaterialNumberTest' (US193782)
6.5     05/25/2016  Vishnu Dewarkonda   Added utility method for Test Class 'B2C_ErrorLogTriggerTest'(US183069)
8       10/13/2016   Riddhi             Added utility method for Test Class 'B2C_CreateCaseTriggerTest'(US212855)

    
@isTest 
*/
public with sharing class B2C_UtilityClass
{
     public static Integer ptrupdate;
     public static Integer isInsert;

    /**
* @Description : This method creates Profile record.
* @param       : None
* @return      : Profile records.
**/ 
    public static profile getHomeMonitoringProfileId() {      
        Profile liprofile  = [select id from Profile where name = 'System Administrator'];     
        return liprofile;    
    }
    /**
* @Description : This method creates Profile record.
* @param       : None
* @return      : Profile records.
**/     
    public static profile getHomeMonitoringProfileId1() {      
        Profile liprofile1  = [select id from Profile where name = 'HC Consumer Experience Manager'];     
        return liprofile1;    
    }
    /**
* @Description : This method creates Profile record.
* @param       : None
* @return      : Profile records.
**/     
    public static profile getHomeMonitoringProfileId2() {      
        Profile liprofile2  = [select id from Profile where name = 'HC Support Agent'];     
        return liprofile2;    
    }
    /**
* @Description : This method creates Profile record.
* @param       : None
* @return      : Profile records.
**/ 
    
    public static profile integrationUserProfile() {      
        Profile intprofile  = [select id,lastmodifiedbyId,LastModifiedBy.Name from Profile where name = 'Integration Agent'];     
        return intprofile;    
    }
    
    
    /**
* @Description : This method creates Profile record.
* @param       : None
* @return      : Profile records.
**/ 
    
    public static profile getNonHomeMonitoringProfileId() {      
        Profile intprofile  = [select id,lastmodifiedbyId,LastModifiedBy.Name from Profile where name = 'Operations Manager'];     
        return intprofile;    
    }
    
    /**
* @Description : This method creates User record.
* @param       : Profile 
* @return      : User records.
**/
    public static User getUserRecord(Profile profileId) {
        User testUserRecord = new User(LastName = 'User',Username = 'test.user1.philips@philips.com' + System.currentTimeMillis(),
                                       Email = 'test.user@philips.com', Alias = 'tu1', CommunityNickname= 'tu11234561', 
                                       TimeZoneSidKey = 'America/Los_Angeles', LocaleSidKey='en_US',EmailEncodingKey= 'ISO-8859-1', 
                                       ProfileId = profileId.id, LanguageLocaleKey = 'en_US');      
        return testUserRecord;   
    }
    
    /**
* @Description : This method creates User record.
* @param       : Profile 
* @return      : User records.
**/
    public static User getUserRecord1(Profile profileId) {
        User testUserRecord = new User(LastName = 'Userhm',Username = 'test.hmuser.philips@philips.com',
                                       Email = 'testhm.user@philips.com', Alias = 'thmu1', CommunityNickname= 'hm11234561', 
                                       TimeZoneSidKey = 'America/Los_Angeles', LocaleSidKey='en_US',EmailEncodingKey= 'ISO-8859-1', 
                                       ProfileId = profileId.id, LanguageLocaleKey = 'en_US');      
        return testUserRecord;   
    }
    /**
* @Description : This method creates User record.
* @param       : Profile 
* @return      : User records.
**/                             
    public static User getUserRecord(String profileName) {
        
        Id profileId= [select Id from profile where name=:profileName].Id;
        User testUserRecord = new User(LastName = 'User',Username = 'test.user1.philips@philips.com'+ System.currentTimeMillis(), Email = 'test.user@philips.com',
                                       Alias = 'tu1', CommunityNickname= 'tu11234561', TimeZoneSidKey = 'America/Los_Angeles',
                                       LocaleSidKey='en_US',EmailEncodingKey= 'ISO-8859-1', ProfileId = profileId, LanguageLocaleKey = 'en_US');
        return testUserRecord;
    }                
    /**
* @Description : This method creates User record.
* @param       : Profile 
* @return      : User records.
**/                             
    public static User getUserRecord2(Profile profileId2) {
        User testUserRecord2 = new User(LastName = 'User1',Username = 'test.user3.philips@philips.com',
                                        Email = 'test.user@philips.com', Alias = 'tu1', CommunityNickname= 'tu11234562', 
                                        TimeZoneSidKey = 'America/Los_Angeles', LocaleSidKey='en_US',EmailEncodingKey= 'ISO-8859-1', 
                                        ProfileId = profileId2.id, LanguageLocaleKey = 'en_US');      
        return testUserRecord2; 
    }
    /**
* @Description : This method creates User record.
* @param       : Profile 
* @return      : User records.
**/                             
    public static User integrationUserRecord(Profile intprofile) {
        User integrationUserRecord= new User(LastName = 'User1',Username = 'test.user3.philips@philips.com',
                                             Email = 'test.user@philips.com', Alias = 'tu1', CommunityNickname= 'tu11234562', 
                                             TimeZoneSidKey = 'America/Los_Angeles', LocaleSidKey='en_US',EmailEncodingKey= 'ISO-8859-1', 
                                             ProfileId = intprofile.id, LanguageLocaleKey = 'en_US');      
        return integrationUserRecord; 
    }
    
    /**
/**
* @Description : This method creates Account(parent) record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static List<Account> getAccountRecord() {
        List<Account> lstAcc = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = 'Test' ;
            acc.LastName = 'Account' ;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454'+i;
            acc.Retype_Home_Phone__pc = '903443454'+i;
            acc.PersonMobilePhone = '123456789'+i;
            acc.Retype_Mobile_Phone__pc = '123456789'+i;
            acc.PersonOtherPhone = '234567890'+i;
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            lstAcc.add(acc);
        }
        return lstAcc ;
    }
    
    public static String generateRandomNumber() {
        Integer len = 10;
		String str = string.valueof(Math.abs(Crypto.getRandomLong()));
		String randomNumber = str.substring(0, len);
        return randomNumber;
    }

    
    /**
* @Description : This method creates Business Account(parent) records.
* @param       : List of Accounts
* @return      : Account records.
**/
    public static List<Account> getBusinessAccountListwithShipping() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Business Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            acc.Name = 'Test Account' ;
            acc.Is_Active_Shipping_Address__c = true;
            acc.Phone = '903443454'+i;
            acc.Gender__c = 'Female';            
          lstAcc1.add(acc);
            
        }
        return lstAcc1 ;
    }
 /**
* @Description : This method creates Business Account(parent) records.
* @param       : List of Accounts
* @return      : Account records.
**/
    public static List<Account> getBusinessAccountListwithHomeAddress() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Business Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            acc.Name = 'Test Account' ;
            acc.Is_Active_Home_Address__c = true;
            acc.Phone = '903443454'+i;
            acc.Gender__c = 'Female';            
          lstAcc1.add(acc);
            
        }
        return lstAcc1 ;
    }  
 /**
* @Description : This method creates Business Account(parent) records.
* @param       : List of Accounts
* @return      : Account records.
**/
    public static List<Account> getBusinessAccountListwithAltAddress() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Business Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            acc.Name = 'Test Account' ;
            acc.Is_Active_Alternate_Address__c = true;
            acc.Phone = '903443454'+i;
            acc.Gender__c = 'Female';            
          lstAcc1.add(acc);
            
        }
        return lstAcc1 ;
    }    
      
    /**
* @Description : This method creates Account(parent) record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static List<Account> getAccountRecordList1() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            acc.FirstName = 'Test' ;
            acc.LastName = 'Account';
            acc.Phone = '903443454'+i;
            acc.PersonOtherPhone ='903443454'+i;
            acc.Phone_Type__pc = 'Other Work';
            acc.Medical_Conditions_A_L_Encrypted__pc = 'Mr2Zte5xW7hjQ4tx61d/iYpad+gVg7pDdVrguJPfwUE=';
            acc.Medical_Conditions_M_Z_Encrypted__pc = 'bYPqPW0sytBcJombG8JYxzq3CHznQwKQlECQdDLXKqY=';
            acc.Birthdate_Encrypted__pc = 'GXCLRYflEWdOk1kirI95wuI1bMs5xUjLaZGZuqMGWFw=';
            acc.Allergies_Encrypted__pc = 'wIXabKZMcILPIXjDU8FQb3Dz8408KVBQigdA0sBairs=';
            lstAcc1.add(acc);
            
        }
        return lstAcc1 ;
    }
    
    /**
* @Description : This method creates Account(parent) record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static List<Account> getAccountRecordList2() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            acc.FirstName = 'Test' ;
            acc.LastName = 'Account';
            acc.Phone = '9034434543';
            acc.PersonHomePhone= '9034434544';
            acc.Retype_Home_Phone__pc = '9034434544';
            acc.PersonMobilePhone ='1234567890';
            acc.Retype_Mobile_Phone__pc = '1234567890';
            acc.PersonOtherPhone = '2345678901';
            acc.Phone_Type__pc = 'Other Work';
            acc.PersonOtherStreet = 'SB Road';
            acc.PersonOtherCity = 'Pune';
            acc.PersonOtherCountry = 'India';
            acc.PersonOtherState= 'Maharashtra';
            acc.PersonOtherPostalCode = '411038';
            acc.PersonOtherCountryCode = 'IN';
            acc.PersonOtherStateCode = 'MH';
            acc.Home_Complex_Facility_Name__pc = 'River Archeid';
            acc.Township_Borough_Municipality__c = 'PCMC';
            lstAcc1 .add(acc);
        }
        return lstAcc1 ;
    }
    
    /**
* @Description : This method creates Account(parent) record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static List<Account> getAccountRecordList3() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            //acc.FirstName = 'Test';
            //acc.LastName = 'Account';
            if(i == 0)
            {
                acc.FirstName = 'Test a';
                acc.LastName = 'Account a';
            }
            if(i == 1)
            {
                acc.FirstName = 'Test b';
                acc.LastName = 'Account b';
            }
            if(i == 2)
            {
                acc.FirstName = 'Test c';
                acc.LastName = 'Account c';
            }
            if(i == 3)
            {
                acc.FirstName = 'Test d';
                acc.LastName = 'Account d';
            }
            if(i == 4)
            {
                acc.FirstName = 'Test e';
                acc.LastName = 'Account e';
            }
            
            acc.Phone = '903443454' + i;
            acc.PersonHomePhone= '903443454' + i;
            acc.Retype_Home_Phone__pc = '903443454' + i;
            acc.PersonMobilePhone ='954442225' + i;
            acc.Retype_Mobile_Phone__pc = '954442225' + i;
            acc.PersonOtherPhone = '985285556' + i;
            acc.Phone_Type__pc = 'Other Work';
            acc.Home_Complex_Facility_Name__pc = 'River Archeid';
            acc.PersonMailingStreet = 'SB Road';
            acc.PersonMailingCity = 'Pune';
            acc.PersonMailingCountry = 'India';
            acc.PersonMailingState= 'Maharashtra';
            acc.PersonMailingPostalCode = '411038';
            lstAcc1 .add(acc);
        }
        return lstAcc1 ;
    }
    
    /**
* @Description : This method creates Account record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static Account getAccountRecordForDupCheck1() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        Account acc = new account(RecordTypeId = accRec.Id,FirstName = 'Onkar',LastName = 'Raj',PersonEmail = 'omi.raj@gmail.com',PersonHomePhone= '9561067335',Retype_Home_Phone__pc = '9561067335', PersonMobilePhone ='8600847563',Retype_Mobile_Phone__pc = '8600847563',Phone_Type__pc = 'Other Work');
        return acc;     
    }
    
    /**
* @Description : This method creates Account record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static Account getAccountRecordForDupCheck11() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        Account acc = new account(RecordTypeId = accRec.Id,FirstName = 'Sanskar',LastName = 'Rajiv',PersonEmail = 'sanskar.rajiv@gmail.com',PersonHomePhone= '9561067336',Retype_Home_Phone__pc = '9561067336', PersonMobilePhone ='8600847564',Retype_Mobile_Phone__pc = '8600847564',Phone_Type__pc = 'Other Work');
        return acc;     
    }
    
    /**
* @Description : This method creates Account record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static Account getAccountRecordForDupCheck111() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        Account acc = new account(RecordTypeId = accRec.Id,FirstName = 'Keyur',LastName = 'Datta',PersonEmail = 'keyur.datta@gmail.com',PersonHomePhone= '9561067337',Retype_Home_Phone__pc = '9561067337', PersonMobilePhone ='8600847565',Retype_Mobile_Phone__pc = '8600847565',
                                  PersonOtherCity = 'Sunnyvale',PersonOtherState = 'California',PersonOtherCountry = 'United States',PersonOtherPostalCode = '411029',Phone_Type__pc = 'Other Work');
        return acc;     
    }
    
    /**
* @Description : This method creates Account record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static List<Account> getAccountRecordForDupCheck2() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            acc.FirstName = 'Onkar' ;
            acc.LastName = 'Raj';
            acc.PersonEmail = 'omi.raj@gmail.com';
            acc.PersonOtherPhone = '7709962167';
            //acc.PersonBirthdate = '2/25/2015';
            acc.Home_Phone_Ext__pc = '1234';
            acc.Phone_Type__pc = 'Work';
            acc.Other_Phone_Ext__pc = '1234';
            acc.Home_Complex_Facility_Name__pc = 'Fair Oaks';
            acc.PersonOtherStreet = 'El Camino Real';
            acc.PersonOtherCity = 'Sunnyvale';
            acc.PersonOtherState = 'California';
            acc.PersonOtherCountry = 'United States';
            acc.PersonOtherPostalCode = '411029';
            acc.Language__c = 'English';
            acc.Phone_Type__pc = 'Other Work';
            lstAcc1.add(acc);
        }
        return lstAcc1 ;
    }
    
    /**
* @Description : This method creates Account record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static List<Account> getAccountRecordForDupCheckFuture() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        //string birthdate = '2/25/2015';
        //Date myDate = date.valueOf(birthdate);
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            acc.FirstName = 'Onkar' ;
            acc.LastName = 'Raj';
            acc.PersonEmail = 'omi.raj@gmail.com';
            acc.PersonOtherPhone = '7709962167';
            //acc.PersonBirthdate = myDate;
            acc.Home_Phone_Ext__pc = '1234';
            acc.Phone_Type__pc = 'Work';
            acc.Other_Phone_Ext__pc = '1234';
            acc.Home_Complex_Facility_Name__pc = 'Fair Oaks';
            acc.PersonOtherStreet = 'El Camino Real';
            acc.PersonOtherCity = 'Sunnyvale';
            acc.PersonOtherState = 'California';
            acc.PersonOtherCountry = 'United States';
            acc.PersonOtherPostalCode = '411029';
            acc.Language__c = 'English';
            acc.Phone_Type__pc = 'Other Work';
            acc.PersonHomePhone= '9561067337';
            acc.Retype_Home_Phone__pc = '9561067337';
            acc.PersonMobilePhone ='8600847565';
            acc.Retype_Mobile_Phone__pc = '8600847565';
            lstAcc1.add(acc);
        }
        return lstAcc1 ;
    }
    
    /**
* @Description : This method creates Account record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static List<Account> getAccountRecordForDupCheck3() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            acc.FirstName = 'Sanskar' ;
            acc.LastName = 'Rajiv';
            acc.PersonHomePhone= '9561067336';
            acc.Retype_Home_Phone__pc = '9561067336';
            //acc.PersonBirthdate = '2/25/2015';
            acc.Home_Phone_Ext__pc = '1234';
            acc.Phone_Type__pc = 'Work';
            acc.Other_Phone_Ext__pc = '1234';
            acc.Home_Complex_Facility_Name__pc = 'Fair Oaks';
            acc.PersonOtherStreet = 'El Camino Real';
            acc.PersonOtherCity = 'Sunnyvale';
            acc.PersonOtherState = 'California';
            acc.PersonOtherCountry = 'United States';
            acc.PersonOtherPostalCode = '411029';
            acc.Language__c = 'English';
            acc.Phone_Type__pc = 'Other Work';
            lstAcc1.add(acc);
        }
        return lstAcc1 ;
    }
    
    
    /**
* @Description : This method creates Account record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static List<Account> getAccountRecordForDupCheck4() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            acc.FirstName = 'Keyur' ;
            acc.LastName = 'Datta';
            acc.PersonMobilePhone = '8600847565';
            acc.Retype_Mobile_Phone__pc = '8600847565';
            //acc.PersonBirthdate = '2/25/2015';
            acc.Home_Phone_Ext__pc = '1234';
            acc.Phone_Type__pc = 'Work';
            acc.Other_Phone_Ext__pc = '1234';
            acc.Home_Complex_Facility_Name__pc = 'Fair Oaks';
            acc.PersonOtherStreet = 'El Camino Real';
            acc.PersonOtherCity = 'Sunnyvale';
            acc.PersonOtherState = 'California';
            acc.PersonOtherCountry = 'United States';
            acc.PersonOtherPostalCode = '411029';
            acc.Language__c = 'English';
            acc.Phone_Type__pc = 'Other Work';
            lstAcc1.add(acc);
        }
        return lstAcc1 ;
    }
    
    /**
* @Description : This method creates Account record.
* @param       : Account(apex)
* @return      : Account records.
**/
    public static List<Account> getAccountRecordForDupCheck5() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = accRec.Id;
            acc.FirstName = 'Onkara' ;
            acc.LastName = 'Raja';
            acc.PersonEmail = 'omi.raj@gmail.com';
            //acc.PersonBirthdate = '2/25/2015';
            acc.Home_Phone_Ext__pc = '1234';
            acc.Phone_Type__pc = 'Work';
            acc.Other_Phone_Ext__pc = '1234';
            acc.Home_Complex_Facility_Name__pc = 'Fair Oaks';
            acc.PersonOtherStreet = 'El Camino Real';
            acc.PersonOtherCity = 'Sunnyvale';
            acc.PersonOtherState = 'California';
            acc.PersonOtherCountry = 'United States';
            acc.PersonOtherPostalCode = '411029';
            acc.Language__c = 'English';
            acc.Phone_Type__pc = 'Other Work';
            
            lstAcc1.add(acc);
        }
        return lstAcc1 ;
    }        
    
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecord(Account accRec) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        Case testCase = new Case();
       
        testCase.accountID=accRec.id;
        testCase.Caller_Name__c=accRec.id;
        testCase.RecordTypeId = mSRecTypID.id;
        testCase.Origin = 'Inbound Call'; 
        testCase.Type= 'Update Information'; 
        testCase.Status = 'New';
        testCase.Case_Reason__c = 'Customer Details';
        testCase.Case_Detail__c = 'Existing Information';
        testCase.Case_Domain__c = 'Update Information';
        testCase.isCreatedForPersonAccountUpdate__c= true;
        testCase.Subject = 'Update Information after confirmation with Subscriber';
        testCase.Description = 'Fields changed';
        
        caseRecordList.add(testCase);                    
        return caseRecordList;
    }
    
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecordForHomeAddress(Account accRec) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        Case testCase = new Case();
        
        testCase.accountID=accRec.id;
        testCase.RecordTypeId = mSRecTypID.id;
        testCase.Same_as_Home_Address__c = True; 
        testCase.Name__c= accRec.id; 
        testCase.Complex_Facility_Name__c  = 'River Archeid';
        testCase.Street_Address__c = 'SB Road';
        testCase.City__c = 'Pune';
        testCase.Ship_To_Country__c = 'India';
        testCase.State__c= 'Maharashtra';
        testCase.Zip_Code__c = '411038';
        testCase.Same_as_Home_Address__c = False;
        testCase.Township_Borough_Municipality__c =  'PCMC';
        testCase.Requested_Product_1__c = getProductRecord1()[0].id;
        testCase.Requested_Product_2__c = getProductRecord1()[0].id;
        testCase.Requested_Product_3__c = getProductRecord1()[0].id;
        
        caseRecordList.add(testCase);                    
        return caseRecordList;
    }
    
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecordForMailingAddress(Account accRec) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        Case testCase = new Case();
        
        testCase.accountID=accRec.id;
        testCase.RecordTypeId = mSRecTypID.id;
        testCase.Same_as_Mailing_Address__c = True; 
        testCase.Name__c= accRec.id;
        testCase.Complex_Facility_Name__c  = 'River Archeid';
        testCase.Street_Address__c = 'SB Road';
        testCase.City__c = 'Pune';
        testCase.Ship_To_Country__c = 'India';
        testCase.State__c= 'Maharashtra';
        testCase.Zip_Code__c = '411038';
        testCase.Same_as_Mailing_Address__c = False; 
        
        caseRecordList.add(testCase);                    
        return caseRecordList;
    }
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecord1(Account accRec) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        
        for(integer i = 0; i < 5; i++)
        {
            Case testCase = new Case();
            testCase.accountID=accRec.id;
            testCase.RecordTypeId = mSRecTypID.id;
            testCase.Subscriber_Phone__c = '123456789' + i;
            testCase.Contact_Cell_Phone__c = '123456789' + i;
            testCase.Contact_Home_Phone__c = '234567890' + i;
            testCase.B2C_Call_Back_Date_Time__c =  date.newinstance(1950, 15, 1);
            testCase.HM_Subscriber_First_Name__c= 'Test' + i;
            testCase.HM_Subscriber_Last_Name__c= 'Demo' + i;
            testCase.IsHomeMonitoring__c = True;
            testCase.isSubscriberSameAsContact__c =True;
            testCase.Contact_First_Name__c = 'Test' + i;
            testCase.Contact_First_Name__c  = 'Test1' + i;
            testCase.HM_Web_Form_Query__c = 'I have a product question' + i;
            caseRecordList.add(testCase);
        }
        return caseRecordList;
    }
    
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecord2(Account accRec) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        Case testCase = new Case();
        
        testCase.accountID=accRec.id;
        testCase.RecordTypeId = mSRecTypID.id;
        testCase.Origin = 'Web';
        testCase.HM_Web_Form_Query__c = 'I have a product question';
        testCase.Case_Domain__c = 'Product Inquiry';   
        testCase.Description = 'Web to Case Information';  
        testCase.Status = 'New';
        testCase.No_Info_Account__c   = True;
        caseRecordList.add(testCase);                    
        return caseRecordList;
    }
    
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecord3(Account accRec) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        Case testCase = new Case();
        
        testCase.accountID=accRec.id;
        testCase.RecordTypeId = mSRecTypID.id;
        testCase.Origin = 'Web';
        testCase.HM_Web_Form_Query__c = 'I have a billing question';
        testCase.Case_Domain__c = 'Billing';   
        testCase.Description = 'Web to Case Information';  
        testCase.Status = 'New';
        testCase.No_Info_Account__c   = True;
        caseRecordList.add(testCase);                    
        return caseRecordList;
    }
    
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecord4(Account accRec) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        Case testCase = new Case();
        
        testCase.accountID=accRec.id;
        testCase.RecordTypeId = mSRecTypID.id;
        testCase.Origin = 'Web';
        testCase.HM_Web_Form_Query__c = 'I have a question about my account/log in';
        testCase.Case_Domain__c = 'Account/log-in';   
        testCase.Description = 'Web to Case Information';  
        testCase.Status = 'New';
        testCase.No_Info_Account__c   = True;
        caseRecordList.add(testCase);                    
        return caseRecordList;
    }
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecord5(Account accRec) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        Case testCase = new Case();
        
        testCase.accountID=accRec.id;
        testCase.RecordTypeId = mSRecTypID.id;
        testCase.Origin = 'Web';
        testCase.HM_Web_Form_Query__c = 'I need to update my information';
        testCase.Case_Domain__c = 'Update Information';   
        testCase.Description = 'Web to Case Information';  
        testCase.Status = 'New';
        testCase.No_Info_Account__c   = True;
        caseRecordList.add(testCase);                    
        return caseRecordList;
    }
    
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecord6(Account accRec) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        Case testCase = new Case();
        
        testCase.accountID=accRec.id;
        testCase.RecordTypeId = mSRecTypID.id;
        testCase.Origin = 'Web';
        testCase.HM_Web_Form_Query__c = 'I need to cancel service';
        testCase.Case_Domain__c = 'Cancellation';   
        testCase.Description = 'Web to Case Information';  
        testCase.Status = 'New';
        testCase.No_Info_Account__c   = True;
        caseRecordList.add(testCase);                    
        return caseRecordList;
    }
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecord7(Account accRec) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        Case testCase = new Case();
        testCase.Caller_Name__c=accRec.id;
        testCase.accountID=accRec.id;
        testCase.RecordTypeId = mSRecTypID.id;
        testCase.Origin = 'Web';
        testCase.HM_Web_Form_Query__c = 'Other';
        testCase.Case_Domain__c = 'Other';   
        testCase.Description = 'Web to Case Information';  
        testCase.Status = 'New';
        testCase.No_Info_Account__c   = True;
        caseRecordList.add(testCase);                    
        return caseRecordList;
    }
    /**
* @Description : This method creates Service Contract record.
* @param       : 
* @return      : 
**/
    public static list <ServiceContract> getServiceContractRecord(Account accRec) {
        list <ServiceContract> serviceContractList = new list <ServiceContract>();
        for(integer i=0; i<5; i++)
        {
            ServiceContract serviceContract = new ServiceContract(); 
            serviceContract.Name = 'testServiceContract';
            serviceContract.AccountId= accRec.id;
            //serviceContract.Service_Status__c = 'Cancle';
            serviceContract.Auxillary_Status__c = 'Pending Unit Assignment';
            serviceContract.Service_Status__c = 'New'; 
            serviceContract.Copy_Home_Address_to_Service__c = true;
            serviceContract.Address_status_1__c = 'Active';
            serviceContract.Home_Phone_1__c = '1234567890';
            serviceContract.Phone_Type_1__c = 'Additional Home';
            serviceContract.Retype_Home_Phone_1__c = '1234567890';
            serviceContract.Hidden_Key_Location_1__c = 'Under Door Mat';
            serviceContract.Hidden_Key_Location_2__c = 'Under Door Mat1';
            serviceContract.Household_Warnings_1__c = 'Ask to speak with sub';
            serviceContract.Household_Warnings_2__c = 'Ask to speak with sub';
            serviceContractList.add(serviceContract); 
        }
        
        return serviceContractList;
    }
    
    /**
* @Description : This method creates Service Contract record.
* @param       : 
* @return      : 
**/
    public static list <ServiceContract> getServiceContractRecord1(Account lstAcc ) {
        list <ServiceContract> serviceContractList = new list <ServiceContract>();
        ServiceContract serviceContract = new ServiceContract(); 
        serviceContract.Name = 'testServiceContract';
        serviceContract.AccountId=  lstAcc.id;
        serviceContract.Service_Status__c = 'Cancel';
        serviceContract.Copy_Home_Address_to_Service__c = true;
        serviceContract.Address_status_1__c = 'Active';
        serviceContract.Home_Phone_1__c = '1234567890';
        serviceContract.Retype_Home_Phone_1__c = '1234567890';
        serviceContract.Hidden_Key_Location_1__c = '    ';
        serviceContract.Hidden_Key_Location_2__c = '   ';
        serviceContract.Household_Warnings_1__c = '   ';
        serviceContract.Household_Warnings_2__c = '  ';
        serviceContract.Hidden_Key_Location_1_Encrypted__c = 'DlwvKYZ6ApSyshw5wQzGEzm1hSZwBbl1IZYRdAudmtw=';
        serviceContract.Hidden_Key_Location_2_Encrypted__c= 'TXeXGYl4iW6OJgPJ9hhDKprtc1r6C67HVqcl4R4fr+z6VVkzX9uyYgC0kZMZZ70F';
        serviceContract.Household_Warnings_1_Encrypted__c= 'eyLU75DDQx4Ywe6M1+cn6yBh6kglgZWe8vtKmQNEmt5HnlS1xsXfMYfuxQjUYmed';
        serviceContract.Household_Warnings_2_Encrypted__c= '79AExE26UhK+v02B+XJwH3u2q521wXL85PfdTzZ5lV41p8t+vZLv18VfxVADrec9PfL0POjFq5YNT/WSoThkJw==';
        serviceContractList.add(serviceContract); 
        
        return serviceContractList;
    } 
    /**
@Description: Creates a list of assets.
@Param :      Account and list of products
@Return:      List of assets.
**/
    public static List<Asset> getAssetList(Account personAccount,List<Product2> productList) {
        List<Asset> assetList = new List<asset>();
        asset newAsset;
        for(integer i=0;i< 5;i++) {
            newAsset = new Asset();
            newAsset.Name='Test'+i;
            newAsset.AccountId=personAccount.Id;
            newAsset.Product2Id=productList[i].id;
            if(i<50) {
                newAsset.Asset_Alert_Message__c='test'+i;
            }
            assetList.add(newAsset);
        }
        return assetList;
    }
    
    /**
* @Description : This method creates Queue object record.
* @param       : 
* @return      : 
**/
    public static list <QueueSobject> getQueueSobjectRecord() {
        list <QueueSobject> queueSobjectList = new list <QueueSobject>();
        QueueSobject testQueueSobject= new QueueSobject();
        //testQueueSobject.QueueId='00Gg0000000aLAA';
        testQueueSobject.QueueId = [select Id from Group where Name = 'B2C_Home_Monitoring' and Type = 'Queue'].id;
        testQueueSobject.SobjectType = 'Case';
        queueSobjectList.add(testQueueSobject);
        
        return queueSobjectList;
    }
    
    /**
* @Description : This method creates WebToCaseSetting record.
* @param       : None
* @return      : List of B2C_WebToCaseSetting__c records
**/
    public static list <B2C_WebToCaseSetting__c> getWebToCaseSettingRecord() {
        
        list <B2C_WebToCaseSetting__c> webToCaseSettingList= new list <B2C_WebToCaseSetting__c>();
        B2C_WebToCaseSetting__c testWebToCaseSetting = new B2C_WebToCaseSetting__c();
        testWebToCaseSetting.Name = 'testSetting'; 
        testWebToCaseSetting.Branch__c='Home Monitoring'; 
        testWebToCaseSetting.Account_Fields__c = 'Address';
        testWebToCaseSetting.QueriableFields__c = 'Domain'; 
        testWebToCaseSetting.Case_Fields__c = 'Status'; 
        webToCaseSettingList.add(testWebToCaseSetting);
        
        return webToCaseSettingList;
    }
    
    /**
* @Description : This method creates list of WebtoCaseQuery record.
* @param       : None
* @return      : List of B2C_WebToCaseQuery__c records
**/
    public static list <B2C_WebToCaseQuery__c> getWebToCaseQueryRecord() {
        
        list <B2C_WebToCaseQuery__c> webToCaseQueryList= new list <B2C_WebToCaseQuery__c>();
        B2C_WebToCaseQuery__c testWebToCasequery = new B2C_WebToCaseQuery__c();
        
        testWebToCaseQuery.Case_Query__c = 'Case query';
        testWebToCaseQuery.Name = 'testSetting'; 
        webToCaseQueryList.add(testWebToCaseQuery);
        
        return webToCaseQueryList;
    }    
    public static List<Product2> getProductRecord() {
        List<Product2> lstProd2 = new List<Product2>();
        for (integer l = 0; l < 3; l++)
        {
            Product2 Prod2 = new Product2();
            Prod2.name = 'Prod2' + l;
            Prod2.ProductCode = 'Prod2' + l;
            Prod2.Model_Number__c = 'Prod2' + l;
            Prod2.IsActive = true;
            Prod2.For_Calculation__c = true;
            if(l>=1) {
                Prod2.Group__c = 'Accesory';
                Prod2.Family__c = 'Accesory';
            }else{
                Prod2.Group__c = 'Home Communicator';
                Prod2.Family__c ='Home Communicator';
            }
            Prod2.For_Contract_Activation__c = true;
            lstProd2.add(Prod2);
        }
        return lstProd2;
    }
    
    public static List<Product2> getProductRecord1() {
        List<Product2> lstProd2 = new List<Product2>();
        for (integer l = 0; l < 3; l++)
        {
            Product2 Prod2 = new Product2();
            Prod2.name = 'Prod3' + l;
            Prod2.ProductCode = 'Prod3' + l;
            Prod2.Model_Number__c = 'Prod3' + l;
            Prod2.IsActive = true;
            Prod2.For_Calculation__c = true;
            Prod2.Group__c = 'Home Communicator';
            lstProd2.add(Prod2);
        }
        return lstProd2;
    }
    
    public static List<ContractLineItem> getContractLineItem(List<PricebookEntry> LstPricebookEntry, List<ServiceContract> LstServiceContract, List<Asset> LstAsset) {
        List<ContractLineItem> lstCLI = new List<ContractLineItem>();
        for (integer o = 1; o < 5; o++)
        {
            ContractLineItem cli = new ContractLineItem();
            cli.Quantity = 1 + o;
            cli.PricebookEntryId = LstPricebookEntry[o].id;
            cli.ServiceContractId= LstServiceContract[o].id;
            cli.UnitPrice = 100 + o;
            lstCLI.add(cli);
        }
        return lstCLI;
    }
    
    public static List<ContractLineItem> getContractLineItem2(List<PricebookEntry> LstPricebookEntry, ServiceContract srvc, List<Asset> LstAsset) {
        List<ContractLineItem> lstCLI = new List<ContractLineItem>();
        for (integer m = 1; m < 3; m++)
        {
            ContractLineItem cli = new ContractLineItem();
            cli.Quantity = 1;
            //cli.PricebookEntryId = LstPricebookEntry[o].id;
            cli.ServiceContractId= srvc.id;
            cli.UnitPrice = 10;
            //system.debug('assetId.....' + LstAsset[1]);
            cli.AssetId = LstAsset[1].id;
            lstCLI.add(cli);
        }
        return lstCLI;
    }
    
    public static List<ContractLineItem> getContractLineItem1(List<PricebookEntry> LstPricebookEntry, List<ServiceContract> LstServiceContract, List<Asset> LstAsset) {
        List<ContractLineItem> lstCLI = new List<ContractLineItem>();
        for (integer o = 1; o < 5; o++)
        {
            ContractLineItem cli = new ContractLineItem();
            cli.Quantity = 1 + o;
            cli.PricebookEntryId = LstPricebookEntry[o].id;
            cli.ServiceContractId= LstServiceContract[o].id;
            cli.UnitPrice = 100 + o;
            cli.AssetId = LstAsset[0].id;
            lstCLI.add(cli);
        }
        return lstCLI;
    }
    
    /**
* @Description : This method creates Task records.
* @param       : 
* @return      : 
**/    
    public static list <Task> getTaskRecord() {
        list <Task> taskList= new list <Task>();
        Task sampleTask = new Task(); 
        
        sampleTask.subject = 'Update the owner of Shared Asset';
        sampleTask.Ownerid = UserInfo.getUserId();
        sampleTask.type = 'Update Owner';
        sampleTask.Status = 'Not Started';
        sampleTask.Description = 'Please note that you need to change the owner of the shared asset to an additional sub and then complete the task';
        sampleTask.priority= 'High';
        taskList.add(sampleTask);
        
        return taskList;
    }
    
    /**
* @Description : This method creates Service Contract records.
* @param       : 
* @return      : 
**/
    public static list <ServiceContract> ServiceContractRecord(Account Acc) {    
        list <ServiceContract> serviceContractList = new list <ServiceContract>();
        ServiceContract serviceContract = new ServiceContract(); 
        serviceContract.Name = 'testServiceContract';
        serviceContract.AccountId= Acc.id;
        serviceContract.Service_Status__c = 'New';
        serviceContract.Home_Phone_1__c = '1234567890';
        serviceContract.Retype_Home_Phone_1__c = '1234567890';
        serviceContract.Auxillary_Status__c = 'Pending unit Assignment';
        serviceContractList.add(serviceContract);                  
        return serviceContractList;   
    }  
    
    /**
@Description: Creates Service Role records.
@Return:      List of Service Role records.
**/     
    public static List<Service_Role__c> getServiceRoleRecord(Account lstAcc, ServiceContract LstServiceContract) { 
        RecordType srvcRec = [Select Id From RecordType Where SObjectType ='Service_Role__c' and name = 'Multi-Sub' ];
        List<Service_Role__c> serviceRoleList = new List<Service_Role__c>();
        
        Service_Role__c srvcRole = new Service_Role__c();
        srvcRole.RecordTypeId = srvcRec.Id;
        srvcRole.Person_Account__c = lstAcc.id;
        srvcRole.Service_Agreement__c = LstServiceContract.id;
        serviceRoleList.add(srvcRole);
        return serviceRoleList ;
    }
    
    
    /**
* @Description : This method creates Service Contract records.
* @param       : 
* @return      : 
**/
    public static list <ServiceContract> ServiceContractRecord1(Account Acc) {    
        list <ServiceContract> serviceContractList1 = new list <ServiceContract>();
        ServiceContract serviceContract1 = new ServiceContract(); 
        serviceContract1.Name = 'testServiceContract';
        serviceContract1.AccountId= Acc.id;
        serviceContract1.Service_Status__c = 'New';
        serviceContract1.Auxillary_Status__c = 'Pending Unit Assignment';
        serviceContract1.StartDate = Date.ValueOf('2014-01-01');
        serviceContractList1.add(serviceContract1);                 
        return serviceContractList1;   
    }
    /**
@Description: Creates Pricebook record.
@Return:      List of Pricebook record.
**/ 
    public static  pricebook2 getHMPricebook() {
        Pricebook2 hmpricebook = new Pricebook2(); 
        hmpricebook.Name = 'Home Monitoring';
        hmpricebook.IsActive = true;
        return hmpricebook;
    } 
    
    /**
@Description: Creates HMPricebookEntry records.
@Return:      List of HMPricebookEntry records.
**/ 
    public static List<PricebookEntry> getHMPricebookEntryRecord(List<Product2> productList, pricebook2 pricebook ) {
        List<PricebookEntry> lstPrceBukNtry = new List<PricebookEntry>();
        for (integer m = 0; m < 3; m++)
        {
            PricebookEntry PrceBukNtry = new PricebookEntry();
            PrceBukNtry.Pricebook2Id = pricebook.id;
            PrceBukNtry.Product2Id = productList[m].id;
            PrceBukNtry.UnitPrice = m + 10;
            PrceBukNtry.IsActive = true;
            lstPrceBukNtry.add(PrceBukNtry);
        }
        return lstPrceBukNtry;
    } 
    /**
@Description: Creates PricebookEntry records.
@Return:      List of PricebookEntry records.
**/ 
    public static List<PricebookEntry> getPricebookEntryRecord(List<Product2> prodList) {
        List<PricebookEntry> lstPrceBukNtry = new List<PricebookEntry>();
      
        for (integer m = 0; m < 3; m++)
        {
            PricebookEntry PrceBukNtry = new PricebookEntry();
            PrceBukNtry.Pricebook2Id = Test.getStandardPricebookId();
            PrceBukNtry.Product2Id = prodList[m].id;
            PrceBukNtry.UnitPrice = m + 10;
            PrceBukNtry.IsActive = true;
            lstPrceBukNtry.add(PrceBukNtry);
        }
        return lstPrceBukNtry;
    } 
    
    /**
* @Description : This method creates Service Contract Line Item record.
* @param       : 
* @return      : 
**/
    public static list <ContractLineItem> getServiceContractLineItemRecord(ServiceContract SCRec, PricebookEntry PrceBukEntry) {
        list <ContractLineItem> contractLineItemList = new list <ContractLineItem>();
        ContractLineItem contractLineItem= new ContractLineItem(); 
        
        contractLineItem.UnitPrice = 300;
        contractLineItem.Quantity = 25.00;
        contractLineItem.ServiceContractId = SCRec.id;
        contractLineItem.PricebookEntryId = PrceBukEntry.id;
        contractLineItemList.add(contractLineItem);                   
        return contractLineItemList ;
    }   
    
    
    
    /**
@Description: Creates Service Contract records.
@Return:      List of Service Contract records.
**/
    public static List<ServiceContract> getServiceContractRecord(List<account> lstAcc) {
        List<ServiceContract> lstSrvceCntrct = new List<ServiceContract>();
        for (integer n = 0; n < 5; n++)
        {
            ServiceContract SrvceCntrct = new ServiceContract();
            SrvceCntrct.name = 'ServiceContract' + n;
            SrvceCntrct.AccountID = lstAcc[0].id; 
            SrvceCntrct.Pricebook2Id = Test.getStandardPricebookId();
            SrvceCntrct.Home_Phone_1__c = '1234567890';
            SrvceCntrct.Retype_Home_Phone_1__c = '1234567890';
            lstSrvceCntrct.add(SrvceCntrct);
        }
        return lstSrvceCntrct;
    }  
    
    /**
@Description: This method creates Asset records.
@Return:      List of Asset records.
**/      
    public static List<Asset> getAssetRecord(List<account> lstAcc, List<Product2> prodList) { 
        List<Asset> lstAst = new List<Asset>();
        for (integer j = 0; j < 5; j++)
        {
            Asset ast = new Asset();
            ast.name = 'Asset' + j;
            ast.AccountId = lstAcc[j].id;
            ast.Product2Id = prodList[j].id;
            ast.Status = 'Active';
            lstAst.add(ast);
        }
        return lstAst;
    } 
    
    /**
* @Description : This method creates Service Contract record.
* @param       : 
* @return      : 
**/
    public static ServiceContract getServiceContractRecordorder(Account acc) {
        ServiceContract serviceContract = new ServiceContract(); 
        serviceContract.Name = 'Medical Alert Service';
        serviceContract.AccountId= Acc.id;
        serviceContract.Service_Status__c = 'Active';
        serviceContract.Address_status_1__c = 'Active';
        serviceContract.Home_Phone_1__c = '1234567890';
        serviceContract.Retype_Home_Phone_1__c = '1234567890';
        serviceContract.Service_Plan__c = '';
        serviceContract.Auxillary_Status__c = 'Pending Unit Assignment';
        serviceContract.Service_Status__c = 'New';   
        return serviceContract;
    }
    
    
    // Method for Asset Management Test Class
     public static ServiceContract testAssetManagement(Account acc) {
        ServiceContract serviceContract = new ServiceContract(); 
        serviceContract.Name = 'Medical Alert Service';
        serviceContract.AccountId= Acc.id;
        serviceContract.Service_Status__c = 'New';
        serviceContract.Address_status_1__c = 'Active';
        serviceContract.Home_Phone_1__c = '1234567890';
        serviceContract.Retype_Home_Phone_1__c = '1234567890';
        serviceContract.Service_Plan__c = '';
        serviceContract.Auxillary_Status__c ='Pending Unit Assignment';
        return serviceContract;
    }
    
     public static ServiceContract testCaseManagement(Account acc) {
        ServiceContract serviceContract = new ServiceContract(); 
        serviceContract.Name = 'Medical Alert Service';
        serviceContract.AccountId= Acc.id;
        serviceContract.Service_Status__c = 'Cancel';
        serviceContract.Address_status_1__c = 'Active';
        serviceContract.Home_Phone_1__c = '1234567890';
        serviceContract.Retype_Home_Phone_1__c = '1234567890';
        serviceContract.Service_Plan__c = '';
        serviceContract.Auxillary_Status__c ='Pending Unit Assignment';
        return serviceContract;
    }
    
    /**
* @Description : This method creates Service Contract record.
* @param       : 
* @return      : 
**/
    public static ServiceContract getServiceContractRecordorder1(Account acc) {
        ServiceContract serviceContract = new ServiceContract(); 
        serviceContract.Name = 'Medical Alert Service';
        serviceContract.AccountId= Acc.id;
        serviceContract.Service_Status__c = 'New';
        serviceContract.Address_status_1__c = 'Active';
        serviceContract.Home_Phone_1__c = '1234567890';
        serviceContract.Retype_Home_Phone_1__c = '1234567890';
        serviceContract.Service_Plan__c = '';
        return serviceContract;
    }
    
    /**
@Description: This method creates Asset records.
@Return:      List of Asset records.
**/      
    public static List<Asset> getAssetRecord1(Account acc, List<Product2> prodList) { 
        List<Asset> lstAst = new List<Asset>();
        for (integer j = 0; j < 3; j++)
        {
            Asset ast = new Asset();
            ast.name = 'Asset' + j;
            ast.AccountId = acc.id;
            ast.Product2Id = prodList[j].id;
            ast.Status = 'Active';
            lstAst.add(ast);
        }
        return lstAst;
    } 
    
    /**
@Description: This method creates Asset records.
@Return:      List of Asset records.
**/      
    public static List<Asset> getAssetRecord2(Account acc, List<Product2> prodList) { 
        List<Asset> lstAst = new List<Asset>();
        for (integer j = 0; j < 3; j++)
        {
            Asset ast = new Asset();
            ast.name = 'Asset' + j;
            ast.AccountId = acc.id;
            ast.Model_Type__c = prodList[j].Model_Number__c;
            ast.Status = 'Active';
            ast.Product2Id = prodList[j].id;
            lstAst.add(ast);
        }
        return lstAst;
    } 
    
    /**
@Description: This method creates Asset records.
@Return:      List of Asset records.
**/      
    public static List<Asset> getAssetRecord3(Account acc, List<Product2> prodList) { 
        List<Asset> lstAst = new List<Asset>();
        for (integer j = 0; j < 3; j++)
        {
            Asset ast = new Asset();
            ast.name = 'Asset' + j;
            ast.AccountId = acc.id;
            ast.Model_Type__c = prodList[j].Model_Number__c;
            ast.Status = 'Pending Swap';
            lstAst.add(ast);
        }
        return lstAst;
    } 
    
    /**
@Description: This method creates Asset records.
@Return:      List of Asset records.
**/      
    public static List<Asset> getAssetRecord4(Account acc, List<Product2> prodList) { 
        List<Asset> lstAst = new List<Asset>();
        for (integer j = 0; j < 3; j++)
        {
            Asset ast = new Asset();
            ast.name = 'Asset' + j;
            ast.AccountId = acc.id;
            ast.Model_Type__c = prodList[j].Model_Number__c;
            ast.Status = 'Pending Install';
            lstAst.add(ast);
        }
        return lstAst;
    }
    
    /**
@Description: This method creates Asset records.
@Return:      List of Asset records.
**/      
    public static List<Asset> getAssetRecord5(Account acc, List<Product2> prodList) { 
        List<Asset> lstAst = new List<Asset>();
        for (integer j = 0; j < 3; j++)
        {
            Asset ast = new Asset();
            ast.name = 'Asset' + j;
            ast.AccountId = acc.id;
            ast.Model_Type__c = prodList[j].Model_Number__c;
            ast.Status = 'Deactive';
            lstAst.add(ast);
        }
        return lstAst;
    }
    
    
    /**
@Description: This method creates Asset records.
@Return:      List of Asset records.
**/      
    public static List<Asset> getModelTypeAssetRecord(Account acc, List<Product2> prodList,List<Product2> prodList1) { 
        List<Asset> lstAst = new List<Asset>();
        for (integer j = 0; j < 3; j++)
        {
            Asset ast = new Asset();
            ast.name = 'Asset' + j;
            ast.AccountId = acc.id;
            ast.Model_Type__c = prodList[j].Model_Number__c;
            ast.Reporting_Model_Type__c = prodList[j].Model_Number__c;
            ast.Product2Id = prodList[j].id;
            ast.Status = 'Active';            
            lstAst.add(ast);
        }
        return lstAst;
    } 
    
    /**
* @Description : This method creates Config Table record.
* @param       : 
* @return      : 
**/
    public static B2C_Config_Table__c getConfigTableRecord(List<Product2> prodList) {
        
        RecordType configRec = [Select Id From RecordType Where SObjectType ='B2C_Config_Table__c' and DeveloperName = 'B2C_Service_Plan' limit 1];
        B2C_Config_Table__c config = new B2C_Config_Table__c(); 
        config.Product_1__c = prodList[0].Id;
        config.Product_2__c = prodList[1].Id;
        config.Product_3__c = prodList[2].Id;
        config.Service_Plan__c = 'HomeSafe Wireless Standard';
        config.RecordTypeId = configRec.Id;
        return config;
    }
    
    /**
* @Description : This method creates Config Table record.
* @param       : 
* @return      : 
**/
    public static B2C_Config_Table__c getConfigTableRecord1(List<Product2> prodList) {
        
        RecordType configRec = [Select Id From RecordType Where SObjectType ='B2C_Config_Table__c' and DeveloperName = 'Material_Number' limit 1];
        B2C_Config_Table__c materialNumber = new B2C_Config_Table__c(); 
        materialNumber.Product_1__c = prodList[0].Id;
        materialNumber.Product_2__c = prodList[1].Id;
        materialNumber.Product_3__c = prodList[2].Id;
        materialNumber.RecordTypeId = configRec.Id;
        materialNumber.High_Level_BOM_No__c = 'R1900922';
        return materialNumber;
    }
    
    /**
* @Description : This method creates Config Table record.
* @param       : 
* @return      : 
**/
    public static B2C_Config_Table__c getConfigTableRecord2(List<Product2> prodList,List<Product2> prodList1) {
        
        RecordType configRec = [Select Id From RecordType Where SObjectType ='B2C_Config_Table__c' and DeveloperName = 'B2C_Maintenance_Alarm' limit 1];
        B2C_Config_Table__c mAlarm = new B2C_Config_Table__c(); 
        mAlarm.Product_1__c = prodList[0].Id;
        mAlarm.Product_2__c = prodList[0].Id;
        mAlarm.RecordTypeId = configRec.Id;
        mAlarm.Input_Message__c = 'AM001';
        mAlarm.Case_Domain__c = 'Medical Alert Service';
        mAlarm.Case_Origin__c = 'Device Initiated';
        mAlarm.Case_Reason__c = 'Unit - Low Battery';
        mAlarm.Case_Resolution__c = 'Ordered Equipment/ Accessory';
        mAlarm.Case_Type__c = 'Home Communicator';
        mAlarm.Manual_Case__c = false;
        mAlarm.Transaction_Type__c = 'Request Replacement';  
        mAlarm.Replacement__c = 'Home Communicator;Accessory'; 
        mAlarm.Shipping_Method__c = 'FFF_GROUND'; 
        mAlarm.Program_Channel__c = 'Base;GSD';            
        return mAlarm;
    }
    
    /**
* @Description : This method creates Config Table record.
* @param       : 
* @return      : 
**/
    public static B2C_Config_Table__c getConfigTableRecord3(List<Product2> prodList,List<Product2> prodList1) {
        
        RecordType configRec = [Select Id From RecordType Where SObjectType ='B2C_Config_Table__c' and DeveloperName = 'Material_Number' limit 1];
        B2C_Config_Table__c materialNumber = new B2C_Config_Table__c(); 
        materialNumber.Product_1__c = prodList[0].Id;
        materialNumber.Product_2__c = prodList[1].Id;
        materialNumber.Product_3__c = prodList[2].Id;
        materialNumber.RecordTypeId = configRec.Id;
        materialNumber.High_Level_BOM_No__c = 'R1900922';
        return materialNumber;
    }
    
    /**
* @Description : This method creates Config Table record.
* @param       : 
* @return      : 
**/
    public static B2C_Config_Table__c getConfigTableRecord4(List<Product2> prodList,List<Product2> prodList1) {
        
        RecordType configRec = [Select Id From RecordType Where SObjectType ='B2C_Config_Table__c' and DeveloperName = 'B2C_Service_Plan' limit 1];
        B2C_Config_Table__c config = new B2C_Config_Table__c(); 
        config.Product_1__c = prodList[0].Id;
        config.Product_2__c = prodList[1].Id;
        config.Product_3__c = prodList[2].Id;
        config.Service_Plan__c = 'HomeSafe Wireless Standard';
        config.RecordTypeId = configRec.Id;
        return config;
    }
    
    public static List<ContractLineItem> getContractLineItem(List<PricebookEntry> LstPricebookEntry, ServiceContract srvc, List<Asset> LstAsset) {
        List<ContractLineItem> lstCLI = new List<ContractLineItem>();
        for (integer o = 0; o < 3; o++)
        {
            ContractLineItem cli = new ContractLineItem();
            cli.Quantity = 1;
            cli.PricebookEntryId = LstPricebookEntry[o].id;
            cli.ServiceContractId= srvc.id;
            cli.UnitPrice = 1;
            cli.AssetId = LstAsset[o].id;
            lstCLI.add(cli);
        }
        return lstCLI;
    }
    
    public static List<ContractLineItem> getContractLineItem123(List<PricebookEntry> LstPricebookEntry, ServiceContract srvc, List<Asset> LstAsset) {
        List<ContractLineItem> lstCLI = new List<ContractLineItem>();
        for (integer o = 0; o < 3; o++)
        {
            ContractLineItem cli = new ContractLineItem();
            cli.Quantity = 1;
            cli.PricebookEntryId = LstPricebookEntry[o].id;
            cli.ServiceContractId= srvc.id;
            cli.UnitPrice = 1;
            cli.AssetId = LstAsset[o].id;
            lstCLI.add(cli);
        }
        return lstCLI;
    }
    
    
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecord(Account accRec,List<Product2> prodList) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        for(integer h=0; h<5; h++){
            Case testCase = new Case();
            testCase.accountID=accRec.id;
             testCase.Caller_Name__c=accRec.id;
            testCase.RecordTypeId = mSRecTypID.id;
            testCase.Origin = 'Inbound Call';
            testCase.Case_Domain__c = 'Medical Alert Service'; 
            testCase.Type= 'Accessory'; 
            testCase.Status = 'New';
            testCase.Case_Reason__c = 'Smoke Detector - Low Battery';
            testCase.isCreatedForPersonAccountUpdate__c= true;
            //testCase.Case_Action_Resolution__c = 'Ordered Equipment/ Accessory';
            //testCase.Requested_Product_1__c = prodList[0].Id;
            //testCase.Requested_Product_2__c = prodList[1].Id;
            //testCase.Requested_Product_3__c = prodList[2].Id;
            testCase.Home_Monitoring__c = true;
            testCase.Name__c = accRec.id;
            caseRecordList.add(testCase);
        }                    
        return caseRecordList;
    }  
    
 //Start US193782 Create case for TEst Class 'B2C_ServicePlanAndMaterialNumberTest'----- Vishnu Dewarkonda 
    
     /**
* @Description : This method creates Case record with Case Action/Resolution ='Sent Letter/Label'.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecord7(Account accRec,List<Product2> prodList) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        for(integer h=0; h<5; h++){
            Case testCase = new Case();
            testCase.Caller_Name__c=accRec.id;
            testCase.accountID=accRec.id;
            testCase.RecordTypeId = mSRecTypID.id;
            testCase.Origin = 'Inbound Call';
            testCase.Case_Domain__c = 'Medical Alert Service'; 
            testCase.Type= 'Accessory'; 
            testCase.Status = 'New';
            testCase.Case_Reason__c = 'Smoke Detector - Low Battery';
            testCase.isCreatedForPersonAccountUpdate__c= true;
            testCase.Case_Action_Resolution__c = 'Sent Letter / Label';
            testCase.Requested_Product_1__c = prodList[0].Id;
            testCase.Requested_Product_2__c = prodList[1].Id;
            testCase.Requested_Product_3__c = prodList[2].Id;
            testCase.Home_Monitoring__c = true;
            testCase.Name__c = accRec.id;
            caseRecordList.add(testCase);
        }                    
        return caseRecordList;
    }  
    
  //End US193782   
  
    
    /**
* @Description : This method creates Case record.
* @param       :
* @return      : 
**/
    public static list <Case> getCaseRecordList(List<Account> accList, List<servicecontract> srvcList) {
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        for(integer h=0; h<100; h++){
            Case testCase = new Case();
            testCase.accountID=accList[0].Id;
            testCase.RecordTypeId = mSRecTypID.id;
            testCase.Origin = 'Device Initiated';
            testCase.Case_Domain__c = 'Medical Alert Service'; 
            testCase.Case_Type__c= 'New installation'; 
            testCase.Status = 'New';
            testCase.Case_Reason__c = 'Field technician-rush';
            testCase.isCreatedForPersonAccountUpdate__c= true;
            testCase.Case_Action_Resolution__c = 'Assigned to field technician';
            testCase.Service_Contract__c = srvcList[0].Id;
            caseRecordList.add(testCase);
        }                    
        return caseRecordList;
    }
    
    /**
* @Description : This method creates Service Contract record.
* @param       : 
* @return      : 
**/
    public static List<ServiceContract> getServiceContractActive(List<Account> accList) {
        List<ServiceContract> srvcList = new List<ServiceContract>();
        for(integer n=0;n<5;n++){
            ServiceContract srvcon = new ServiceContract(); 
            srvcon.Name = 'Medical Alert Service';
            srvcon.AccountId= accList[n].id;
            srvcon.Service_Status__c = 'Active';
            srvcon.Address_status_1__c = 'Active';
            srvcon.Home_Phone_1__c = '1234567890';
            srvcon.Retype_Home_Phone_1__c = '1234567890';
            srvcon.Service_Plan__c = '';
            srvcList.add(srvcon);
        }
        return srvcList;
    }
    
    
    // Method for B2C_CaseOnPersonAccountUpdateServiceTest Test Class
     public static List<ServiceContract> testCasePersonAcc(List<Account> accList) {
        List<ServiceContract> srvcList = new List<ServiceContract>();
        for(integer n=0;n<5;n++){
            ServiceContract srvcon = new ServiceContract(); 
            srvcon.Name = 'Medical Alert Service';
            srvcon.AccountId= accList[n].id;
            srvcon.Service_Status__c = 'New';
            srvcon.Address_status_1__c = 'Active';
            srvcon.Home_Phone_1__c = '1234567890';
            srvcon.Retype_Home_Phone_1__c = '1234567890';
            srvcon.Service_Plan__c = '';
            srvcon.Auxillary_Status__c ='Pending Unit Assignment';
            srvcList.add(srvcon);
        }
        return srvcList;
    }
    
    /**
@Description: Creates a Program Account for CPA
@Param :      Business Account RecordtypeID
@Author:      Anurag Singh

**/
    public static Account getProgramAccountInfo(id businessAccountID)  {
        Account programAccount= new account();
        programAccount.RecordtypeID=businessAccountID;
        programAccount.Name='TestProgramAccount';
        programAccount.Program_Code__c='PA810';
        return programAccount;
    }
/**
@Description: Creates a Program Account for CPA with Active shipping and alternate address
@Param :      Business Account RecordtypeID
@Author:      Anurag Singh

**/
    public static Account getProgramAccountInfoWithShipDetails(id businessAccountID)  {
        Account programAccount= new account();
        programAccount.RecordtypeID=businessAccountID;
        programAccount.Is_Active_Shipping_Address__c = TRUE;  
        programAccount.Program_Code__c='PA810';
        return programAccount;
    }    
     
    /**
@Description: Creates a Subsriber Account for CPA
@Param :      Person Account RecordtypeID
@Author:      Anurag Singh

**/
    public static Account getSubsriberAccountInfo(id personAccountID)  {
        Account subsriberAccount= new account();
        subsriberAccount.RecordtypeID=personAccountID;
        subsriberAccount.LastName='TestProgramAccount';
        return subsriberAccount; 
    }
    
    
    /**
@Description: Creates a Accounts for CPA
@Param :      Person Account RecordtypeID
@Author:      Anurag Singh

**/
    public static list<Account> getServiceRoleAccountInfo(id personAccountID)  {
        List<Account>ServiceRoleAccountList = new List<Account>();
        String s = 'qwertyuiopasd';
        for(integer loopVar = 1; loopVar<10; loopVar++)  {
            Account ServiceRoleAccount= new account();
            ServiceRoleAccount.RecordtypeID=personAccountID;
            ServiceRoleAccount.LastName='TestProgram'+ s.subString(0,loopVar);
            ServiceRoleAccountList.add(ServiceRoleAccount);
        }
        return ServiceRoleAccountList ;  
    }
    
    /**
@Description: Creates a Service Vontract for CPA
@Param :     Account,Account
@Author:      Anurag Singh

**/
    
    public static ServiceContract getCarePlanServiceContractInfo(Account programAccount,Account subsriberAccount)  {
        ServiceContract ServiceContract = new ServiceContract();
        ServiceContract.Name='Medical Service Plan';
        ServiceContract.Address_status_1__c ='Active';
        ServiceContract.Accountid=subsriberAccount.id;
        ServiceContract.Program__c=programAccount.id;
        ServiceContract.PriceBook2Id=Test.getStandardPricebookId(); 
        ServiceContract.Home_Phone_1__c='1234567890';   
        return ServiceContract;
        
    }
    /* *
@Description: Creates a Service Rolefor CPA
@Param :     Service Contract ,Map of String and recordtypeId,List of AccountId's
@Author:      Anurag Singh

**/ 
    
    public static List<Service_Role__c> getServiceRoleInfo(ServiceContract ServiceContract,Map<String,Id> nameRecordTypeIDMap,List<Account>serviceRoleAccountInfoList)  {
        List<service_Role__C> ServiceRoleInfoList= new  List<service_Role__C>();
        for(integer loopVar=0;loopVar<=10;loopVar++) {
            if(loopVar<3) {
                service_Role__C ServiceRole= new service_Role__C();
                ServiceRole.RecordTypeID=nameRecordTypeIDMap.get('Notify');
                ServiceRole.Related_to_Service_Address__c='1';
                ServiceRole.Status__c='Active';
                ServiceRole.Person_Account__c=serviceRoleAccountInfoList[loopVar].id;
                ServiceRole.Service_Agreement__c=ServiceContract.ID;
                ServiceRoleInfoList.add(ServiceRole);
                service_Role__C Responder= new service_Role__C();
                Responder.RecordTypeID=nameRecordTypeIDMap.get('Responder');
                Responder.Related_to_Service_Address__c='1';
                Responder.Status__c='Active';
                Responder.Person_Account__c=serviceRoleAccountInfoList[loopVar].id;
                Responder.Service_Agreement__c=ServiceContract.ID;
                if(loopVar==0) {
                    Responder.Order_of_Contact__c='1';
                }else if(loopVar==1) {
                    Responder.Order_of_Contact__c='2';
                }else {
                    Responder.Order_of_Contact__c='3';
                }
                ServiceRoleInfoList.add(Responder); 
                
            }else if(loopVar==4) {
                service_Role__C ServiceRole= new service_Role__C();
                ServiceRole.RecordTypeID=nameRecordTypeIDMap.get('Referal');
                ServiceRole.Status__c='Active';
                ServiceRole.Person_Account__c=serviceRoleAccountInfoList[1].id;
                ServiceRole.Service_Agreement__c=ServiceContract.ID;
                ServiceRoleInfoList.add(ServiceRole);
            }else if(loopVar==5) {
                service_Role__C ServiceRole= new service_Role__C();
                ServiceRole.RecordTypeID=nameRecordTypeIDMap.get('Payer');
                ServiceRole.Status__c='Active';
                ServiceRole.Person_Account__c=serviceRoleAccountInfoList[2].id;
                ServiceRole.Service_Agreement__c=ServiceContract.ID;
                ServiceRoleInfoList.add(ServiceRole);
            }else if(loopVar==6) {
                service_Role__C ServiceRole= new service_Role__C();
                ServiceRole.RecordTypeID=nameRecordTypeIDMap.get('ThirdPartyNotifier');
                ServiceRole.Status__c='Active';
                ServiceRole.Related_to_Service_Address__c='1';
                ServiceRole.Person_Account__c=serviceRoleAccountInfoList[2].id;
                ServiceRole.Service_Agreement__c=ServiceContract.ID;
                ServiceRoleInfoList.add(ServiceRole);
            }else if(loopVar==7) {
                service_Role__C ServiceRole= new service_Role__C();
                ServiceRole.RecordTypeID=nameRecordTypeIDMap.get('ThirdPartyNotifierOrg');
                ServiceRole.Status__c='Active';
                ServiceRole.Related_to_Service_Address__c='1';
                ServiceRole.Person_Account__c=serviceRoleAccountInfoList[2].id;
                ServiceRole.Service_Agreement__c=ServiceContract.ID;
                ServiceRoleInfoList.add(ServiceRole);
            }else if(loopVar==8) {
                service_Role__C ServiceRole= new service_Role__C();
                ServiceRole.RecordTypeID=nameRecordTypeIDMap.get('MultiSub');
                ServiceRole.Status__c='Active';
                ServiceRole.Person_Account__c=serviceRoleAccountInfoList[2].id;
                ServiceRole.Related_to_Service_Address__c='1';
                ServiceRole.Service_Agreement__c=ServiceContract.ID;
                ServiceRoleInfoList.add(ServiceRole);
            }else if(loopVar==9) {
                service_Role__C ServiceRole= new service_Role__C();
                ServiceRole.RecordTypeID=nameRecordTypeIDMap.get('Primary');
                ServiceRole.Status__c='Active';
                ServiceRole.Person_Account__c=serviceRoleAccountInfoList[2].id;
                ServiceRole.Service_Agreement__c=ServiceContract.ID;
                ServiceRole.Related_to_Service_Address__c='1';
                ServiceRoleInfoList.add(ServiceRole);
            }else if(loopVar==10) {
                service_Role__C ServiceRole= new service_Role__C();
                ServiceRole.RecordTypeID=nameRecordTypeIDMap.get('Hospital');
                ServiceRole.Status__c='Active';
                ServiceRole.Person_Account__c=serviceRoleAccountInfoList[2].id;
                ServiceRole.Related_to_Service_Address__c='1';
                ServiceRole.Service_Agreement__c=ServiceContract.ID;
                ServiceRoleInfoList.add(ServiceRole);
            }
        }
        return ServiceRoleInfoList;
        
    }
    
    /**
@Description: Creates a Products for CPA
@Param :     void
@Author:      Anurag Singh        
**/ 
    
    public static List<Product2> getCpaProductInfo()  {
        List<product2 > product2InfoList= new  List<product2 >();
        for(integer loopVar=0;loopVar<=10;loopVar++) {
            if (loopvar<2) {
                product2 communicatorProd = new product2();
                communicatorProd.ProductCode='test'+loopvar;
                communicatorProd.Name='test'+loopvar;
                communicatorProd.category__c='Home Communicator';            
                product2InfoList.add(communicatorProd);
            }else if(loopvar>=2 && loopvar<=3) {
                product2 buttonProd= new product2();
                buttonProd.ProductCode='test'+loopvar;
                buttonProd.Name='test'+loopvar;
                buttonProd.category__c='PHB';
                product2InfoList.add(buttonProd);
            }else if(loopvar>3 && loopvar<=5) {
                product2 buttonProd= new product2();
                buttonProd.ProductCode='Smoke Detector';
                buttonProd.Name='test'+loopvar;
                buttonProd.category__c='Smoke Detector';
                buttonProd.Model_Number__C='23123';
                product2InfoList.add(buttonProd);
            }else if(loopvar>5 && loopvar<=7) {
                product2 buttonProd= new product2();
                buttonProd.ProductCode='Smoke f';
                buttonProd.Name='test'+loopvar;
                buttonProd.category__c='Accessory';
                buttonProd.Model_Number__C='23123';
                product2InfoList.add(buttonProd);
            }else if(loopvar>7 && loopvar<=9){
                product2 buttonProd= new product2();
                buttonProd.ProductCode='Smoke f';
                buttonProd.Name='test'+loopvar;
                buttonProd.category__c='Voice Extension';
                buttonProd.Model_Number__C='23123';
                product2InfoList.add(buttonProd);
            }
        }
        return product2InfoList;
    }
    
    /* *
@Description: Creates a assets for CPA
@Param :     List of products,  Account
@Author:      Anurag Singh
**/ 
    public static List<Asset> getCpaAssetInfo(List<Product2> product2InfoList,Account SubsriberAccount) {
        List<Asset> AssetInfoList= new  List<asset >();
        integer comm=0;
        integer button=0;
        for(integer loopVar=0;loopVar<product2InfoList.size();loopVar++) {
            Asset communicatorAsset = new Asset();
            communicatorAsset.Name='testAsset'+loopVar;
            communicatorAsset.AccountID=SubsriberAccount.id;
            communicatorAsset.Status='Active';
            communicatorAsset.SerialNumber=loopvar+'12312';
            communicatorAsset.Model_Type__c=loopvar+'12312';
            communicatorAsset.Product2ID=product2InfoList[loopvar].id;
            AssetInfoList.add(communicatorAsset);
        }
        return AssetInfoList;
    }
    
    /* *
@Description: Creates  PricebookEntry for CPA
@Param :     List of products
@Author:      Anurag Singh

**/ 
    public static List<PricebookEntry> getCpaPricebookEntryRecord(List<Product2> product2InfoList) {
        List<PricebookEntry> LstPrceBukNtry = new List<PricebookEntry>();
        for (integer m = 0; m < product2InfoList.size(); m++) {
            PricebookEntry PrceBukNtry = new PricebookEntry();
            PrceBukNtry.Pricebook2Id = Test.getStandardPricebookId();
            PrceBukNtry.Product2Id = product2InfoList[m].id;
            PrceBukNtry.UnitPrice = m + 10;
            PrceBukNtry.IsActive = true;
            LstPrceBukNtry.add(PrceBukNtry);
        }
        return LstPrceBukNtry;
    }
    
    /* *
@Description: Creates  Contract Line Items  for CPA
@Param :     List of products,List of assests,Service Contract,List of pricebook Entries
@Author:      Anurag Singh

**/ 
    public static List<contractLineItem> getCpaCliInfo(List<Product2> product2InfoList, List<Asset> AssetInfoList,ServiceContract ServiceContract ,List<PricebookEntry> PrceBukNtryList) {
        integer comm=0;
        integer button=0;
        List<contractLineItem> contractLineItemList = new List<contractLineItem>();
        for(integer loopVar=0;loopVar<AssetInfoList.size();loopVar++) {
            contractLineItem contractLineItem = new contractLineItem ();
            contractLineItem.ServiceContractId= ServiceContract.id;
            contractLineItem.UnitPrice = 100 + loopvar;
            contractLineItem.Quantity = 1;
            contractLineItem.PricebookEntryId = PrceBukNtryList[loopvar].id;       
            contractLineItem.Status_of_Asset__c = 'Active';
            contractLineItem.Order_Id__c = '123';
            contractLineItem.AssetId=AssetInfoList[loopvar].id;
            contractLineItemList.add(contractLineItem); 
        }
        return contractLineItemList; 
    }
    
    /**
@Description: Creates a case.
@Param :      Void.
@Return:      case.
**/
    public static case getcompletiondateCaseInfo(id servicecontractID) {
        Id newCasertid= Schema.SObjectType.case.getRecordTypeInfosByName().get(Label.B2C_Managed_Services).getRecordTypeId();
        case newCase= new case();
        newCase.origin='Email';
        newCase.Case_Domain__c='Medical Alert Service';
        newCase.Case_Type__c='New Installation';
        newCase.Case_Reason__c='Field technicain-rush';
        newCase.Case_Detail__c='CX-price';
        newCase.Case_Action_Resolution__c=Label.B2C_Case_Action_Resolution;
        newCase.Service_Contract__c=servicecontractID;
        newCase.recordtypeid=newCasertid;
        return newCase;
    }
    
    
    /**
@Description: Creates a List< B2C_SLA_Calculator__c>.
@Param :      Void.
@Return:      List< B2C_SLA_Calculator__c>.
**/
    public static List< B2C_SLA_Calculator__c>getslaCalculatorInfo() {
        List< B2C_SLA_Calculator__c> CustomSettingValuesList= new List<B2C_SLA_Calculator__c>();
        for(integer integerLoopvar=0;integerLoopvar<=4;integerLoopvar++) {
            B2C_SLA_Calculator__c CustomSettingValues= new B2C_SLA_Calculator__c();
            CustomSettingValues.Business_Hours_Name__c='Home Monitoring';
            if(integerLoopvar==2) {
                CustomSettingValues.Case_Reason__c='*'; 
            }else{
                
                CustomSettingValues.Case_Reason__c='Field technicain-rush';
            }
            if(integerLoopvar==0) {
                CustomSettingValues.Case_Type__c='*';
            }else {
                CustomSettingValues.Case_Type__c='New Installation';
            }
            if(integerLoopvar==1) {
                CustomSettingValues.Program_Channel__c='*';
            }else{
                CustomSettingValues.Program_Channel__c='GSDt';
            }
            if(integerLoopvar==4){
                CustomSettingValues.Case_Type__c='*';
                CustomSettingValues.Program_Channel__c='*';
                CustomSettingValues.Case_Reason__c='*'; 
            }
            CustomSettingValues.SLA_Days__c=2;
            CustomSettingValues.Service_Contract_Country__c='United States';
            CustomSettingValues.Working_Hours__c=9;
            CustomSettingValues.name='\''+integerLoopvar+'\'';
            CustomSettingValuesList.add(CustomSettingValues);
        }
        return CustomSettingValuesList;
    }
   // Start-Bijesh Kumar-Added utility method for error logging of class B2C_ErrorLogUtility (US183811) 
    /**
* @Description : This method creates Error log Record.
* @param       : Error Log
* @return      : Error log records.
**/                             
    public static Error_Log__c getErrorLog1() {
        Error_Log__c Err = New Error_Log__c();
        Err.Error_Description__c = 'Test Error Log';
        Err.Error_Status__c = 'New';
        Err.External_System__c = 'Event Publisher';
        String msgBody= '<p:Asset xsi:type="p:Asset" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:p="urn:sobject.enterprise.soap.sforce.com"> <p:AccountId>001w000001OjIgLAAV</p:AccountId> <p:Asset_External_Id__c>001w000001OjIgLAAV100010</p:Asset_External_Id__c> <p:Device_Id__c>100010</p:Device_Id__c> <p:Event_Code__c>DM008</p:Event_Code__c> <p:Model_Type__c>PHB-SlimNeck</p:Model_Type__c> <p:Reporting_Model_Type__c>6800AT</p:Reporting_Model_Type__c> <p:Source_System__c>GENESYS</p:Source_System__c> </p:Asset>';
        System.debug('Err Here : '+Err);
        msgBody.replace('<','&lt;');
        msgBody.replace('>','&gt;');
        msgBody='<![CDATA['+msgBody+']]>'; 
        Err.Message_Body__c = msgBody;
        try{
        insert Err;
        }
       Catch(Exception e){
        System.debug('An error occurs :-'+ e.getMessage());
           }
        return Err;
    }
    /**
* @Description : This method creates Error log Record.
* @param       : Error Log
* @return      : Error log records.
**/                             
    public static Error_Log__c getErrorLog2() {
        Error_Log__c Err = New Error_Log__c();
        Err.Error_Description__c = 'Test Error Log';
        Err.Error_Status__c = 'New';
        Err.External_System__c = 'Event Publisher';
        String msgBody= '<p:Asset xsi:type="p:Asset" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:p="urn:sobject.enterprise.soap.sforce.com"> <p:AccountId>001w000001OjIgLAAV</p:AccountId> <p:Asset_External_Id__c>001w000001OjIgLAAV100010</p:Asset_External_Id__c> <p:Device_Id__c>100010</p:Device_Id__c> <p:Event_Code__c>DM008</p:Event_Code__c> <p:Model_Type__c>PHB-SlimNeck</p:Model_Type__c> <p:Reporting_Model_Type__c>6800AT</p:Reporting_Model_Type__c> <p:Source_System__c>GENESYS</p:Source_System__c> </p:Asset>';
        System.debug('Err Here : '+Err);
        Err.Message_Body__c = msgBody;
        try{ insert Err;
        }
       Catch(Exception e){System.debug('An error occurs'+ e.getMessage());}
        return Err;
    }
    /**
* @Description : This method creates Error log Record.
* @param       : Error Log
* @return      : Error log records.
**/                             
    public static Error_Log__c getErrorLog3() {
        Error_Log__c Err = New Error_Log__c();
        Err.Error_Description__c = 'Test Error Log';
        Err.Error_Status__c = 'New';
        Err.External_System__c = 'Event Publisher';
        String msgBody= '<p:ContractLineItem xsi:type="p:ContractLineItem" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:p="urn:sobject.enterprise.soap.sforce.com"> <p:Asset> <p:Asset_External_Id__c>83295688</p:Asset_External_Id__c> </p:Asset> <p:Contract_Line_External_Id__c>?</p:Contract_Line_External_Id__c> <p:Event_Code__c>DM002</p:Event_Code__c> <p:ServiceContractId>810m00000000z</p:ServiceContractId></p:ContractLineItem>';
        System.debug('Err Here : '+Err);
        msgBody.replace('<','&lt;');
        msgBody.replace('>','&gt;');
        msgBody='<![CDATA['+msgBody+']]>'; 
        Err.Message_Body__c = msgBody;
        try{
        insert Err;
        }
       Catch(Exception e){
        System.debug('An error occurs'+ e.getMessage());
           }
        return Err;
    }
    /**
* @Description : This method creates Error log Record.
* @param       : Error Log
* @return      : Error log records.
**/                             
    public static Error_Log__c getErrorLog4() {
        Error_Log__c Err = New Error_Log__c();
        Err.Error_Description__c = 'Test Error Log API_DISABLED_FOR_ORG';
        Err.Error_Status__c = 'New';
        Err.External_System__c = 'PSAP';
        String msgBody= '<p:ServiceContract xsi:type="p:ServiceContract" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:p="urn:sobject.enterprise.soap.sforce.com"> <p:fieldsToNull>Central_Disptach_1__c</p:fieldsToNull> <p:Id>810m00000000z</p:Id> <p:Ambulance_1__c>6038902200</p:Ambulance_1__c> <p:Fire_1__c>6038902200</p:Fire_1__c> <p:Police_1__c>6038981911</p:Police_1__c></p:ServiceContract>';
        System.debug('Err Here : '+Err);
        msgBody.replace('<','&lt;');
        msgBody.replace('>','&gt;');
        msgBody='<![CDATA['+msgBody+']]>'; 
        Err.Message_Body__c = msgBody;
        try{ insert Err; }
       Catch(Exception e){System.debug('An error occurs'+ e.getMessage());}
        return Err;
    }
       // End-Bijesh Kumar-Added utility method for error logging of class B2C_ErrorLogUtility (US183811) 
       
   // Start-Sujit Nirkhe-Added utility method for error logging of class B2C_ErrorLogUtility (US183455)     
       /**
* @Description : This method creates Error log Record.
* @param       : Error Log
* @return      : Error log records.
**/                             
    public static Error_Log__c getErrorLogSAP() {
        Error_Log__c Err = New Error_Log__c();
        Err.Error_Description__c = 'Test Error Log';
        Err.Error_Status__c = 'New';
        Err.External_System__c = 'SAP';
        //msgBody needs to be updated with sample given by SAP team
        String msgBody= '<p:Case xsi:type="p:Case" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:p="http://XC2_SAP_SFDC_MM/ContextBO"> <Id>500m0000001zAL2AAM</Id> <Date_Shipped__c>2015-02-07</Date_Shipped__c> <SAP_Order_Number__c>0511922216</SAP_Order_Number__c> <Tracking_Number__c>145077881357334</Tracking_Number__c> <Case_Action_Resolution__c>Equipment Shipped</Case_Action_Resolution__c></p:Case>';
        msgBody.replace('>','&gt;');
        msgBody='<![CDATA['+msgBody+']]>'; 
        Err.Message_Body__c = msgBody;
         try{
        insert Err;
        }
       Catch(Exception e){
        System.debug('An error occurs'+ e.getMessage());
           }
        return Err;
    }
       // End-Sujit Nirkhe-Added utility method for error logging of class B2C_ErrorLogUtility (US183455)
       
       
/**
* @Description : This method creates Error log Record for SAP.
* @param       : Error Log
* @return      : Error log records.
 **/      
 
   // Start-Vishnu Dewarkonda-Added utility method for error logging of class B2C_ErrorLogUtility (US183069)
   public static Error_Log__c getErrorLogSAP2() {
        Error_Log__c Err = New Error_Log__c();
        Err.Error_Description__c = 'Test SAP API_DISABLED_FOR_ORG';
        Err.Error_Status__c = 'New';
        Err.External_System__c = 'SAP';
        //msgBody needs to be updated with sample given by SAP team
        String msgBody= '<p:Case xsi:type="p:Case" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:p="http://XC2_SAP_SFDC_MM/ContextBO"> <Id>500m0000001zAL2AAM</Id> <Date_Shipped__c>2015-02-07</Date_Shipped__c> <SAP_Order_Number__c>0511922216</SAP_Order_Number__c> <Tracking_Number__c>145077881357334</Tracking_Number__c> <Case_Action_Resolution__c>Equipment Shipped</Case_Action_Resolution__c></p:Case>';
        msgBody.replace('>','&gt;');
        msgBody='<![CDATA['+msgBody+']]>'; 
        Err.Message_Body__c = msgBody;
        try{
        insert Err;
        }
       Catch(Exception e){
        System.debug('An error occurs'+ e.getMessage());
           }
        return Err;
    }   
    // End-Vishnu Dewarkonda-Added utility method for error logging of class B2C_ErrorLogUtility (US183069)
 
/**   
* @Description : This method creates Custom setting with Owner_Group__c as SFDC.
* @param       : 
* @return      : setting
**/    
    // Start-Vishnu Dewarkonda-Added utility method for Custom Setting of class B2C_ErrorLogUtility (US183069)   
    public static B2C_Error_Assessment__c getGenericErrorLogAssessment() {
        B2C_Error_Assessment__c setting = new B2C_Error_Assessment__c(Name='Error_Qualification__c', Possible_Error_String__c='API_DISABLED_FOR_ORG', Owner_Queue_Name_User_Email__c= 'B2C SFDC Error Log Queue');
         try{   
        insert setting;
        }
       Catch(DmlException e){
        System.debug('An error occurs :-'+ e.getMessage());
           }
        return setting;
        } 
     // END-Vishnu Dewarkonda-Added utility method for Custom Setting of class B2C_ErrorLogUtility (US183069) 
        
/**
* @Description : This method creates Custom setting with Owner_Group__c as Business.
* @param       : 
* @return      : setting
**/     
     // Start-Vishnu Dewarkonda-Added utility method for Custom Setting of class B2C_ErrorLogUtility (US183069) 
     public static B2C_Error_Assessment__c getInterfaceErrorLogAssessment() {
       
      // This code runs as the system user
      Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator']; 
      User u = new User(Alias = 'standt', Email='testuserErrAss@testorg.com', 
      EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
      LocaleSidKey='en_US', ProfileId = p.Id, 
      TimeZoneSidKey='America/Los_Angeles', UserName='testuserErrAss@testorg.com');
      insert u;
        B2C_Error_Assessment__c setting = new B2C_Error_Assessment__c(Name='Error_Qualification__c', Possible_Error_String__c='API_DISABLED_FOR_ORG', Owner_Queue_Name_User_Email__c= u.email,Interface__c='PSAP');
          try{   
        insert setting;
        }
       Catch(Exception e){
        System.debug('An error occurs'+ e.getMessage());
           }
        return setting;
        } 
     // End-Vishnu Dewarkonda-Added utility method for Custom Setting of class B2C_ErrorLogUtility (US183069) 
    // Start-Sujit Nirkhe-Added utility method for error logging of class B2C_ErrorLogUtility (US207408)     
       /**
* @Description : This method creates Error log Record for MSODB Account.
* @param       : Error Log
* @return      : Error log records.
**/                             
    public static Error_Log__c getErrorLogMSODBAccount() {
        Error_Log__c Err = New Error_Log__c();
        Err.Error_Description__c = 'Test Error Log';
        Err.Error_Status__c = 'New';
        Err.External_System__c = 'MSODB';
        //msgBody needs to be updated with sample given by SAP team
        //String msgBody= '<p:createAccountResponseMsg xsi:type="imp:createAccountResponseMsg" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:imp="wsdl.http://XC2_SFDC_MSODB_MM/JDBC_MSODB_IMP" xmlns:p="http://XC2_SFDC_MSODB_MM/JDBC_MSODB_IMP">  <p:createAccountResponse>    <p:createAccountOutput>      <i_allergies>        <attribute1>13021</attribute1>      </i_allergies>      <i_allergies>        <attribute1>13033</attribute1>      </i_allergies>      <i_allergies>        <attribute1>13040</attribute1>      </i_allergies>      <i_allergies>        <attribute1>13362</attribute1>      </i_allergies>      <i_allergies>        <attribute1>13337</attribute1>      </i_allergies>      <i_allergies>        <attribute1>13037</attribute1>      </i_allergies>      <i_billingcity>Hanford</i_billingcity>      <i_billingcomplex>facility home</i_billingcomplex>      <i_billingstate>17065</i_billingstate>      <i_billingstreet1>792 Tony Dr</i_billingstreet1>      <i_billingzipcode>93230</i_billingzipcode>      <i_birthdate_ec>xLMQWpT/CAq6Jqm58Tb1o6tl+dCHDwurOaEkgnH3vI4=</i_birthdate_ec>      <i_birthdate>2015-02-20</i_birthdate>      <i_createdby>005m0000000iYTqAAM</i_createdby>      <i_createdate>2015-02-20T08:03:54.000Z</i_createdate>      <i_firstname>Defect Retest</i_firstname>      <i_gender>10383</i_gender>      <i_billingcountry>10001</i_billingcountry>      <i_homecity>Delray Beach</i_homecity>      <i_homecomplex>home good facility</i_homecomplex>      <i_homecountry>10001</i_homecountry>      <i_homestate>17009</i_homestate>      <i_homestreet1>2009 Nw 18th St</i_homestreet1>      <i_homezipcode>33445</i_homezipcode>      <i_homecounty>Manhattan</i_homecounty>      <i_homephone>(324) 510-2578</i_homephone>      <i_homephoneext>2020202020</i_homephoneext>      <i_homephonestatus>10352</i_homephonestatus>      <i_lastname>MS Fri</i_lastname>      <i_lastmodifiedby>005m0000000iYTqAAM</i_lastmodifiedby>      <i_lastmodifieddate>2016-02-25T20:38:10.000Z</i_lastmodifieddate>      <i_mailingcity>Shelton</i_mailingcity>      <i_mailingcomplex>mailing facility</i_mailingcomplex>      <i_mailingcountry>10001</i_mailingcountry>      <i_mailingstate>17065</i_mailingstate>      <i_mailingstreet1>47 Newport Ave</i_mailingstreet1>      <i_mailingzipcode>06484</i_mailingzipcode>      <i_medicalconditionsa_l>        <attribute1>13118</attribute1>      </i_medicalconditionsa_l>      <i_medicalconditionsa_l>        <attribute1>13149</attribute1>      </i_medicalconditionsa_l>      <i_medicalconditionsa_l>        <attribute1>13093</attribute1>      </i_medicalconditionsa_l>      <i_medicalconditionsa_l>        <attribute1>13096</attribute1>      </i_medicalconditionsa_l>      <i_medicalconditionsa_l>        <attribute1>13156</attribute1>      </i_medicalconditionsa_l>      <i_medicalconditionsa_l>        <attribute1>13104</attribute1>      </i_medicalconditionsa_l>      <i_medicalconditionsa_l>        <attribute1>13206</attribute1>      </i_medicalconditionsa_l>      <i_medicalconditionsm_z>        <attribute1>13313</attribute1>      </i_medicalconditionsm_z>      <i_medicalconditionsm_z>        <attribute1>13317</attribute1>      </i_medicalconditionsm_z>      <i_medicalconditionsm_z>        <attribute1>13149</attribute1>      </i_medicalconditionsm_z>      <i_medicalconditionsm_z>        <attribute1>13329</attribute1>      </i_medicalconditionsm_z>      <i_medicalconditionsm_z>        <attribute1>13253</attribute1>      </i_medicalconditionsm_z>      <i_medicalconditionsa_l_ec>2WJBCoXaKT6KqLpAgSsyx6/SAUoOdcnd7fvUjygPL3wPx5hhloVa5V+ac2eu49MQjOu2mUr0WOAQkXhGt5B+8qlxB7pixmd/4xV+0ylYVSgGmt2prvyUcPDaRUn8xNd9jSJ+pzDO4cvTBGaXVuEl4vBiaWoGvFNhGEgQlxC2L7I=</i_medicalconditionsa_l_ec>      <i_medicalconditionsm_z_ec>OaRQDeGokAxUDhXgnaXEpMeHyxNCqk/4TJRZXfC2yfbhctSTUIoKi1o5XyMyK4RJvYsv7LS5EGwtyg7ss5WtSWmNoCCXFhC2R0eu94EAuYgc48W42vQDimxfoV0dDov3</i_medicalconditionsm_z_ec>      <i_middlename>new</i_middlename>      <i_mobilephone>(654) 123-9870</i_mobilephone>      <i_mobilephonestatus>10352</i_mobilephonestatus>      <i_otherphone>(785) 960-4512</i_otherphone>      <i_otherphoneext>3333333333</i_otherphoneext>      <i_otherphonestatus>10352</i_otherphonestatus>      <i_phonetype>12512</i_phonetype>      <i_permissiontoaccessssp>12308</i_permissiontoaccessssp>      <i_preferredname>nnnew</i_preferredname>      <i_preferrednamesoundslike>new</i_preferrednamesoundslike>      <i_salutation>10472</i_salutation>      <i_sfdcid>001g000000mFjggAAC</i_sfdcid>      <i_shippingcity>Marshalltown</i_shippingcity>      <i_shippingcomplex>test facility</i_shippingcomplex>      <i_shippingcountry>10001</i_shippingcountry>      <i_shippingstate>17065</i_shippingstate>      <i_shippingstreet1>1206 W Lincoln Way</i_shippingstreet1>      <i_shippingzipcode>50158</i_shippingzipcode>      <i_ssplogincreated>12309</i_ssplogincreated>      <i_suffix>DR</i_suffix>      <i_customerid>30365</i_customerid>      <i_language>10104</i_language>      <i_name>Defect Retest MS Fri</i_name>      <i_personemail>defect@msodb.com</i_personemail>      <i_programchannel>12104</i_programchannel>      <i_townshipboroughmunicipality>ttown test</i_townshipboroughmunicipality>      <i_permissiongranted>10463</i_permissiongranted>      <i_ttyind>12308</i_ttyind>      <i_allergies_ec>n/C7WnzBd0IvRYiUHKtoJWmwvEE1tM95IcO8aWNCQKnIkIjfSbWYdotWA4XdYUivR5hZaP6ThlyosK2Be9Uyn+GQTNIs9lahj0jFiv7yyFQ=</i_allergies_ec>      <io_err_cd>-20000</io_err_cd>      <io_err_msg>In SFDC_TO_STG_LOAD.STG_ACCOUNT_LOAD-Merge to S_ACCOUNT - SFDCID : 001g000000mFjggAAC with error -ORA-20000: Recordtype id is not PERS</io_err_msg>    </p:createAccountOutput>  </p:createAccountResponse></p:createAccountResponseMsg>';
        String msgBody= '<p:SfstageSfdc_LdU46stg_Acct_Ld xsi:type="p:SfstageSfdc_LdU46stg_Acct_Ld" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:p="http://www.philips.com/msodb/sfstagesfdc_ldu46stg_acct_ld"> <i_allergies> <attribute1 xsi:nil="true"/> </i_allergies> <i_billingcity>Kennewick</i_billingcity> <i_billingstate>17054</i_billingstate> <i_billingstreet1>3 Donnelson Rd</i_billingstreet1> <i_billingzipcode>99336</i_billingzipcode> <i_birthdate_ec>8kWAARnvenkfsX/bAlZqMp2T2uEscn/fqXck3CWu9F8=</i_birthdate_ec> <i_contactstatus>10352</i_contactstatus> <i_createdby>005m0000000kRwFAAU</i_createdby> <i_createdate>2015-01-23T13:01:50.000Z</i_createdate> <i_firstname>Reva</i_firstname> <i_gender>10382</i_gender> <i_billingcountry>10001</i_billingcountry> <i_homecity>Kennewick</i_homecity> <i_homecountry>10001</i_homecountry> <i_homestate>17054</i_homestate> <i_homestreet1>2 East Col Drive</i_homestreet1> <i_homezipcode>99336</i_homezipcode> <i_homephone>(509) 582-7097</i_homephone> <i_homephonestatus>10352</i_homephonestatus> <i_lastname>Abbott</i_lastname> <i_lastmodifiedby>005m0000001nEoNAAU</i_lastmodifiedby> <i_lastmodifieddate>2016-02-15T12:26:07.000Z</i_lastmodifieddate> <i_mailingcountry>10001</i_mailingcountry> <i_mailingstate>17054</i_mailingstate> <i_medicalconditionsa_l> <attribute1 xsi:nil="true"/> </i_medicalconditionsa_l> <i_medicalconditionsm_z> <attribute1 xsi:nil="true"/> </i_medicalconditionsm_z> <i_medicalconditionsa_l_ec>sCiXScifHIfdw7zProMsx+Rc5NL2kLrBi/qjFMSaTwWMD7ohdETEdM9xvTkLeoXk</i_medicalconditionsa_l_ec> <i_medicalconditionsm_z_ec>azMrRXRD5lBjA9KG+vZC5O/Tv25Qi4JKlgMK5sqFr14=</i_medicalconditionsm_z_ec> <i_phonetype>12508</i_phonetype> <i_permissiontoaccessssp>12309</i_permissiontoaccessssp> <i_preferredname>Reva</i_preferredname> <i_sfdcid>001A000000EDQVsAAD</i_sfdcid> <i_shippingcountry>10004</i_shippingcountry> <i_shippingstate>17065</i_shippingstate> <i_ssplogincreated>12309</i_ssplogincreated> <i_language>10101</i_language> <i_legacy_id_c>S6835533</i_legacy_id_c> <i_legacy_id_2_c>C16583673</i_legacy_id_2_c> <i_name>Reva Abbott</i_name> <i_personemail>reva.abbott@acme.com</i_personemail> <i_programchannel>12104</i_programchannel> <i_ttyind>12309</i_ttyind> <io_err_cd>-20000</io_err_cd> <io_err_msg>In SFDC_TO_STG_LOAD.STG_ACCOUNT_LOAD-Merge to S_ACCOUNT - SFDCID : 001A000000EDQVsAAD with error -ORA-20000: Recordtype id is not PERS</io_err_msg></p:SfstageSfdc_LdU46stg_Acct_Ld>';
        msgBody.replace('>','&gt;');
        msgBody='<![CDATA['+msgBody+']]>'; 
        Err.Message_Body__c = msgBody;
         try{
        insert Err;
        }
       Catch(DmlException e){
        System.debug('An error occurs'+ e.getMessage());
           }
        return Err;
    }
       // End-Sujit Nirkhe-Added utility method for error logging of class B2C_ErrorLogUtility (US207408)
       
       
       //start-Aarti Jagtap-Added utility method for B2C_PTP Product Test (US210700)
       /**
        * @Description : This method creates Product Records.
        * @param       : Image URL imgURL
        * @param       : Number of Records to create : Integer recordNum
        * @return      : List<Product2> listProducts.
        **/                             
    public static List<Product2> createProductRecords(Integer recordNum, String imgUrl, String localeId, Boolean isInsert) {
        List<Product2> listProducts = new List<Product2>();
        for(Integer i=1; i<= recordNum; i++){
            Product2 prodObj = new Product2();
            prodObj.Name = 'Test Product'+i;
            prodObj.ProductCode = 'Test Code'+i;
            prodObj.Product_Country__c  = 'US' ;
            prodObj.Image__c = imgUrl;
            prodObj.LocaleId__c = localeId;
            listProducts.add(prodObj);
        }
        if(isInsert == true)
        {
        try{
            system.debug('listProducts'+listProducts);
            insert listProducts;
            }
       Catch(DmlException e){
        System.debug('An error occurs'+ e.getMessage());
           }
         }
       return listProducts;
    }
    
     /**
        * @Description : This method creates Product Test Records.
        * @param       : List<Product2> listProducts.
        * @return      : List<Product_Test__c> listProductTest
        **/                             
    public static List<Product_Test__c> createProductTestRecords(List<Product2> listProducts, Boolean isInsert) {
        List<Product_Test__c> listProductTest = new List<Product_Test__c>();
          
         RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'Known_Products' limit 1];
        for(Integer i=0; i<listProducts.size(); i++){
            Product_Test__c proTestObj = new Product_Test__c();
            proTestObj.Name = 'Product Test'+i;
            proTestObj.RecordTypeId = PtestRec.Id;
            proTestObj.Product__c = listProducts[i].Id;
            proTestObj.Locale__c = listProducts[i].LocaleId__c;
            proTestObj.Test_Description__c = 'Test Description'+i;
            proTestObj.Test_Start_Date__c = system.today();
            proTestObj.Test_End_Date__c= system.today();
            proTestObj.Status__c='Draft';
            proTestObj.Product_Country__c = 'US';
            //proTestObj.Product_Review_links_for_retailers__c = 'amazon.com';
            proTestObj.Product_Review_link_for_online_shop__c = 'amazon.com';
            proTestObj.Publication_Start_Date__c = system.today();
            proTestObj.Publication_End_Date__c = system.today();
            
            listProductTest.add(proTestObj);
        }
         if(isInsert == true)
            {
        try{
            insert listProductTest;
            }
        Catch(DmlException e){     
        System.debug('An error occurs :-'+ e.getMessage());        
           }
         }
        return listProductTest;
    }
    
        public static List<Product_Test__c> createProductTestRecords1(List<Product2> listProducts, Boolean isInsert) {
        List<Product_Test__c> listProductTest = new List<Product_Test__c>();
             List<Product_Test__c> upProductTestList = new List<Product_Test__c>(); 
         RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'Known_Products' limit 1];
        for(Integer i=0; i<listProducts.size(); i++){
            Product_Test__c proTestObj = new Product_Test__c();
            proTestObj.Name = 'Product Test'+i;
            proTestObj.RecordTypeId = PtestRec.Id;
            proTestObj.Product__c = listProducts[i].Id;
            proTestObj.Locale__c = listProducts[i].LocaleId__c;
            proTestObj.Test_Description__c = 'Test Description'+i;
            proTestObj.Test_Start_Date__c = system.today();
            proTestObj.Test_End_Date__c= system.today();
            proTestObj.Status__c='Draft';
            proTestObj.Campaign_ID__c='123455';
            proTestObj.Campaign_ID_1__c='123456';
            proTestObj.Campaign_ID_2__c='123457';
            proTestObj.Campaign_ID_3__c='123458';
            proTestObj.Campaign_ID_4__c='123459';
            proTestObj.Product_Country__c = 'US';
            //proTestObj.Product_Review_links_for_retailers__c = 'amazon.com';
            proTestObj.Product_Review_link_for_online_shop__c = 'amazon.com';
            proTestObj.Publication_Start_Date__c = system.today();
            proTestObj.Publication_End_Date__c = system.today();
            
            listProductTest.add(proTestObj);
        }
         if(isInsert == true)
            {
        try{
            insert listProductTest;
            }
        Catch(DmlException e){     
        System.debug('An error occurs :-'+ e.getMessage());        
           }
         }
            
               If(!listProductTest.isEmpty())
        { 
          for(Product_Test__c upProd: listProductTest)
          {
          upProd.Status__c='Enlistment Open';
          upProductTestList.add(upProd);
          
          }
           try{
           update upProductTestList;
            }
       Catch(Exception e){ System.debug('An error occurs'+ e.getMessage()); }
        }
        return upProductTestList;
    }
    
    /**
        * @Description : This method creates Locale Records.
        * @return      : List<Product_Test__c> listProductTest
        **/ 
    public static Locale__c createLocale(Boolean isInsert) {
        Locale__c localeObj = new Locale__c();
        localeObj.Name = 'en_US';
        localeObj.Loacle_ID__c = 'en_US';
        localeObj.PTP_Public_Group_Name__c = 'United States Public Group';
        localeObj.Country_Code__c='US';
        localeObj.PTP_Enabled__c = true;
        if(isInsert == true)
         {
        try{
            insert localeObj; 
            }
        Catch(DmlException e){
        System.debug('An error occurs :-'+ e.getMessage());
         }
         }  
         return localeObj;
    }
    
     /**
        * @Description : This method creates User record.
        * @param       : Profile 
        * @return      : User records.
        **/
    public static User createUserRecord(Id profileId) {
        User userObj = new User();
        userObj.LastName = 'User';
        userObj.Username = 'test.user1.philips@philips.com' + System.currentTimeMillis();
        userObj.Email = 'test.user@philips.com';
        userObj.Alias = 'tu1';
        userObj.CommunityNickname= 'tu11234561';         
        userObj.TimeZoneSidKey = 'America/Los_Angeles';
        userObj.LocaleSidKey='en_US';
        userObj.EmailEncodingKey= 'ISO-8859-1'; 
        userObj.ProfileId = profileId;
        userObj.LanguageLocaleKey = 'en_US';
        userObj.Locale__c = 'en_US';      
        try{ insert userObj; }
       Catch(Exception e){ System.debug('An error occurs :-'+ e.getMessage());} 
        return userObj ;   
    }
     //end-Aarti Jagtap-Added utility method for B2C_PTP Product Test (US210700)
    
       /**
        * @Description : This method creates User record.
        * @param       : Profile 
        * @return      : User records.
        **/
    public static User createUserRecord2(Id profileId) {
        User userObj = new User();
        userObj.LastName = 'User12345';
        userObj.Username = 'test.use123451.philips@philips.com';
        userObj.Email = 'test.use123@philips.com';
        userObj.Alias = 'tu1';
        userObj.CommunityNickname= 'tu112f34561';         
        userObj.TimeZoneSidKey = 'America/Los_Angeles';
        userObj.LocaleSidKey='en_US';
        userObj.EmailEncodingKey= 'ISO-8859-1'; 
        userObj.ProfileId = profileId;
        userObj.LanguageLocaleKey = 'en_US';
        userObj.Locale__c = 'en_US'; 
        try{  insert userObj;     }
        Catch(Exception e){ System.debug('An error occurs'+ e.getMessage());} 
        return userObj ;   
    }
    //Start Wasim Shaikh (US210651)
    /*
        * @Description : This method creates Product Test Record.
        * 
        * @return      : List<Product2> prodList
        **/ 
    public static List<Product2> createProductRecord() {
              List<Product2> prodList=new  List<Product2>();
        Locale__c locale=B2C_UtilityClass.createLocale();
        for(integer i=0;i<20;i++){   
        Product2 prodObj = new Product2();
            prodObj.Name = 'Test Product'+i;
            prodObj.ProductCode = 'Test Code'+i;
            prodObj.Product_Country__c  = 'US' ;
            prodObj.Image__c ='http://3.imimg.com/data3/LY/BC/MY-2059415/philips-1100-watts-dry-iron-box-gc138-500x500.jpg';
            prodObj.LocaleId__c = locale.Id;
         prodList.add( prodObj);
        } 
           try{
            insert prodList;
        }
        Catch(DmlException e){system.debug('Exception Occurs :-' + e);}
            
        return prodList;
    }
      /**
        * @Description : This method creates Product Test Record.
        *  @param       :List<Product2>  prodList
        * @return      : List<Product_Test__c> proTestObj
        **/                             
    public static List<Product_Test__c> createProductTestRecords(List<Product2>  prodList) {
         RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'Known_Products' limit 1];

        List<Product_Test__c> prodTestList=new  List<Product_Test__c>();
         for(integer i=0;i<20;i++){ 
        Product_Test__c proTestObj = new Product_Test__c();
            proTestObj.Name = 'Product Test'+i;
            proTestObj.RecordTypeId = PtestRec.Id;
            proTestObj.Product__c = prodList[i].Id;
            proTestObj.Locale__c = prodList[i].LocaleId__c;
            proTestObj.Test_Description__c = 'Test Description'+i;
            proTestObj.Test_Start_Date__c = system.today();
            proTestObj.Test_End_Date__c= system.today();
            proTestObj.Product_Country__c = 'US';
            proTestObj.Status__c = 'Draft';
            //proTestObj.Product_Review_links_for_retailers__c = 'amazon.com';
            proTestObj.Product_Review_link_for_online_shop__c = 'amazon.com';
            proTestObj.Publication_Start_Date__c = system.today();
            proTestObj.Publication_End_Date__c = system.today()+2;
            prodTestList.add(proTestObj);
                 
         }
          
        try{
             insert prodTestList;
        }
        Catch(DmlException e){system.debug('Exception Occurs :-' + e);}
        return prodTestList;
    }
    /**
        * @Description : This method creates Locale Records.
        * @return      : Locale__c localeObj
        **/ 
    public static Locale__c createLocale() {
        Locale__c localeObj = new Locale__c();
        localeObj.Name = 'en_US';
        localeObj.Loacle_ID__c = 'en_US';
        localeObj.PTP_Public_Group_Name__c = 'United States Public Group';
        try{ insert localeObj;  }
        Catch(DmlException e){ System.debug('An error occurs :-'+ e.getMessage());}                            
        return localeObj;
    } 
     
    
    /**
        * @Description : This method creates Questionnaire Records.
        * @return      : List<Questionnaire__c>  qList
        **/ 

    public static List<Questionnaire__c> createQuestion(List<Product_Test__c> ProdtestList) {
   List<Questionnaire__c> qList=new List<Questionnaire__c>();
    for(integer i=0;i<20;i++){ 
    Questionnaire__c q=new Questionnaire__c();
    q.Question__c='How is the Product'+i;
    q.Answering_Options__c='good'+i;
    q.Type_of_Question__c='Multiple Choice';
    q.Product_Test_ID__c=ProdtestList[0].id;
  
        qList.add(q);
    }
   try{
             insert qList;
        }
        Catch(DmlException e){system.debug('Exception Occurs :-' + e);}
    return qList;
                   
}

    public static List<Attachment> createAttachmentRecord(List<Product_Test__c> ProdtestList) {
              List<Attachment> attachList=new List<Attachment>();
        for(integer i=1;i<4;i++){ 
             Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Product Image';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId=ProdtestList[0].id;
        attach.ContentType='image/html';
        attachList.add(attach );
       
        } 
        try{
           insert attachList;
        }
        Catch(DmlException e){system.debug('Exception Occurs :-' + e);}
        
        return attachList;
        
    }
    
     public static List<Attachment> createAttachmentWithSinglePtestRecord(Product_Test__c Prodtestobj) {
              List<Attachment> attachList=new List<Attachment>();
        for(integer i=1;i<4;i++){ 
             Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Product Image';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = Prodtestobj.Id;
        attach.ContentType='image/html';
        attachList.add(attach );
       
        } 
       // insert attachList;
        
        return attachList;
        
    }
    
     public static List<Attachment> createAttachmentTNCRecord(List<Product_Test__c> ProdtestList) {
              List<Attachment> attachList=new List<Attachment>();
        for(integer i=1;i<4;i++){ 
             Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Terms and Conditions';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId=ProdtestList[0].id;
        attach.ContentType='image/html';
        attachList.add(attach );
       
        } 
        try{  insert attachList; }
        Catch(Exception e){ System.debug('An error occurs :-'+ e.getMessage());}                            
        return attachList;
        
    }
    
      public static List<Attachment> createAttachmentTNCRecordWithoutParent() {
              List<Attachment> attachList=new List<Attachment>();
        for(integer i=1;i<4;i++){ 
             Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Terms and Conditions';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
       // attach.parentId = '';
        attach.ContentType='image/html';
        attachList.add(attach );
       
        } 
      //  insert attachList;
        
        return attachList;
        
    }
    
    
    public static List<Attachment> createAttachmentManualRecord(List<Product_Test__c> ProdtestList) {
              List<Attachment> attachList=new List<Attachment>();
        for(integer i=1;i<4;i++){ 
             Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Manual';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId=ProdtestList[0].id;
        attach.ContentType='image/html';
        attachList.add(attach );
       
        } 
         try{
           insert attachList;
        }
        Catch(DmlException e){system.debug('Exception Occurs :-' + e);}
        
        return attachList;
        
    }
    
    public static List<Attachment> createAttachmentManualWithSinglePtestRecord(Product_Test__c Prodtestobj) {
              List<Attachment> attachList=new List<Attachment>();
        for(integer i=1;i<4;i++){ 
             Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Manual';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = Prodtestobj.id;
        attach.ContentType='image/html';
        attachList.add(attach );
       
        } 
       // insert attachList;
        
        return attachList;
        
    }
     //End Wasim Shaikh (US210651)
     
    //Wasim Shaikh US2106661
     public static List<Account> getPerAccountRecordList() {
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 20; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = 'was' ;
            acc.LastName = 'shaikh';
            acc.Phone = '903443454'+i;
            acc.FLE_Key__c = 'test';
            acc.PersonOtherPhone ='903443454'+i;
            acc.PersonEmail='was'+i+'.shaik'+i+'@wipro1.com';
            acc.Locale__c='en_us';
            acc.PTP_Blacklisted__c = False;
            acc.UUID__c = 'Test-123';
            acc.ShippingCity = 'Newyork';
            acc.ShippingStreet = 'Hinjewadi';
            acc.B2C_PTP_State_Province__c = 'London';
            acc.ShippingPostalCode = '495671';
            acc.ShippingCountryCode = 'In';
            acc.ShippingCountry = 'India';
            acc.Other_Phone_Ext__pc = 'abc';
            acc.House_Number__c = '1234';
            acc.Phone_Type__pc = 'Other Work';
            acc.Permission_Granted__c = 'Opt In';
             
           
            
           // acc.PersonBirthdate = date.newinstance(2013, 1, 1);
            lstAcc1.add(acc);
             
        }
      
          try{
          insert lstAcc1;
        }
        Catch(DmlException e){system.debug('Exception Occurs :-' + e);}
        
         return lstAcc1 ;
    }
   
    public static User createUserRecord1(List<Account> getPerAccountRecordList) {
        User userObj = new User();
         Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        userObj.LastName = 'User';
        userObj.Username = 'test.user1.philips@philips.com' + System.currentTimeMillis();
        userObj.Email = 'test.user@philips.com';
        userObj.Alias = 'tu1';
        userObj.CommunityNickname= 'tu11234561';         
        userObj.TimeZoneSidKey = 'America/Los_Angeles';
        userObj.LocaleSidKey='en_US';
        userObj.EmailEncodingKey= 'ISO-8859-1';
        userObj.LanguageLocaleKey = 'en_US';
        userObj.Locale__c = 'en_US'; 
        userObj.ProfileId = [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        userObj.ContactId = getPerAccountRecordList[0].PersonContactId;
        userObj.FederationIdentifier = getPerAccountRecordList[0].UUID__c;
        userObj.Phone = '1234567';
        userObj.Street = 'Parkstreet';
           try{
            insert userObj;
            }
       Catch(DmlException e){
        System.debug('An error occurs :-'+ e.getMessage());
           }
        system.debug('-----mydebug------'+userObj.ContactId);
        return userObj ; 
        
    }
    //Nidhi
    public static List<Account> getPerAccountRecordList44() {
        
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 20; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = 'was' ;
            acc.LastName = 'shaikh';
            acc.Phone = '903443454'+i;
            acc.PersonOtherPhone ='903443454'+i;
            acc.PersonEmail='was'+i+'.shaik'+i+'@wipro1.com';
            acc.Locale__c='en_us';
            acc.PTP_Blacklisted__c = False;
            acc.UUID__c = 'Test-123';
            acc.ShippingCity = 'Newyork';
            acc.ShippingStreet = 'Hinjewadi';
            acc.B2C_PTP_State_Province__c = 'London';
            acc.ShippingPostalCode = '495671';
            acc.ShippingCountryCode = 'In';
            acc.ShippingCountry = 'India';
            acc.Other_Phone_Ext__pc = 'abc';
            acc.House_Number__c = '1234';
            acc.Phone_Type__pc = 'Other Work';
           
           // acc.PersonBirthdate = date.newinstance(2013, 1, 1);
            lstAcc1.add(acc);
             
        }
        try{   insert lstAcc1; }
        Catch(DmlException e){ System.debug('An error occurs :-'+ e.getMessage());}                                   
        return lstAcc1 ;
    }
   
    //nidhi
    public static List<Product_Test__c> createProductTestRecordsforPTR(List<Product2>  prodList) {
       // Product2 p=B2C_UtilityClass.createProductRecord();
      
        List<Product_Test__c> prodTestList=new  List<Product_Test__c>();
         for(integer i=0;i<10;i++){ 
        Product_Test__c proTestObj = new Product_Test__c();
            proTestObj.Name = 'Product Test'+i;
            proTestObj.Product__c = prodList[0].Id;
            proTestObj.Test_Description__c = 'Test Description'+i;
            proTestObj.Test_Start_Date__c = system.today();
            proTestObj.Test_End_Date__c= system.today();  
            proTestObj.Status__c='Draft';
            proTestObj.Retailer_Review_Link_2__c='google.com';
             proTestObj.Retailer_Review_Link_3__c='bazarvoice.com';
 proTestObj.Retailer_Review_Link_4__c='amazon.com';
 proTestObj.Retailer_Review_Link_5__c='bazarvoice.com';
 proTestObj.Retailer_Review_Link_7__c='amazon.com';
 proTestObj.Retailer_Review_Link_8__c='bazarvoice.com';
 proTestObj.Retailer_Review_Link_9__c='bazarvoice.com';
 proTestObj.Retailer_Review_Link_10__c='bazarvoice.com';
            
            proTestObj.Locale__c = prodList[0].LocaleId__c; 
           proTestObj.Product_Review_links_for_retailers__c = 'amazon.com';
            proTestObj.Product_Review_link_for_online_shop__c = 'amazon.com';
            proTestObj.Publication_Start_Date__c = system.today();
            proTestObj.Publication_End_Date__c = system.today()+2;
            proTestObj.Enlistment_Question_1__c='Question'+i;
            proTestObj.Enlistment_Question_2__c='Question'+i;
            proTestObj.Enlistment_Question_3__c='Question'+i;
            proTestObj.Enlistment_Question_4__c='Question'+i;
            proTestObj.Enlistment_Question_5__c='Question'+i;             
             prodTestList.add(proTestObj);
                 
         }
        try{  insert prodTestList; }
        Catch(DmlException e){ System.debug('An error occurs :-'+ e.getMessage());}                                   
        return prodTestList;
    } 
    
    public static List<B2C_PTP_Community_URL__c> createCommunityURLRecord() {
    List<B2C_PTP_Community_URL__c> createCommunityURLRecordList=new list<B2C_PTP_Community_URL__c>();
     for(integer i=1;i<2;i++){ 
         B2C_PTP_Community_URL__c commurl = new B2C_PTP_Community_URL__c();
         commurl.B2C_PTP_Community_URL_Address__c = Label.communityURL;
         commurl.Attachment_URL__c = 'servlet/servlet.FileDownload?file=';
         createCommunityURLRecordList.add(commurl);

    } 
       try{
         insert createCommunityURLRecordList;
       }
       Catch(DmlException e){system.debug('Exception Occurs :-' + e);} 
        return createCommunityURLRecordList;
}
     
    public static List<Product_Test_Registration__c> createProductTestRegRecords(List<Account>lstAcc1,List<Product_Test__c> prodTestList) { 
        
         List<Product_Test_Registration__c> prodTestRegList=new  List<Product_Test_Registration__c>();
         for(integer i=0;i<10;i++){
             Product_Test_Registration__c pt=new Product_Test_Registration__c();
             pt.Person_Account__c=lstAcc1[0].Id;
             pt.Product_Test__c=prodTestList[0].Id;
             pt.Enlistment_Answer_1__c='Ans'+i;
             pt.Review_1__c='Review 1';
             pt.Review_3__c='Review 3';
             pt.Review_4__c='Review 4';
             pt.Enlistment_Answer_2__c='Ans'+i;
             pt.Enlistment_Answer_3__c='Ans'+i;
             pt.Enlistment_Answer_4__c='Ans'+i;
             pt.Enlistment_Answer_5__c='Ans'+i;
             pt.Status__c='Draft';
             pt.Blacklisted__c=false; 
             pt.Locale__c = 'en_US'; //Added by hemant
             pt.Locale1__c=prodTestList[0].Locale__c;//added by Mukul
             prodTestRegList.add(pt);
         }
           try{
            insert prodTestRegList;
           }
           Catch(DmlException e){system.debug('Exception Occurs :-' + e);}      
           return prodTestRegList;
    }
    
    //Nidhi Dewangan
    
   public static List<Product_Test_Registration__c> createProductTestRegRecords44(List<Account>lstAcc1, List<Product_Test__c> prodTestList) { 
        
         List<Product_Test_Registration__c> prodTestRegList=new  List<Product_Test_Registration__c>();
         for(integer i=0;i<10;i++){
             Product_Test_Registration__c pt=new Product_Test_Registration__c();
             pt.Person_Account__c=lstAcc1[0].Id;
             pt.Product_Test__c=prodTestList[0].Id;
             pt.Status__c='Draft';
            
             pt.Blacklisted__c=True;
             
             prodTestRegList.add(pt);
         }
        try{  insert prodTestRegList; }
        Catch(DmlException e){ System.debug('An error occurs :-'+ e.getMessage());}                                   
        return prodTestRegList;
    }
    
     public static List<Account> getPerAccountRecordList1() {
        List<Account> lstAcc1 = new List<Account>();
        for (integer i = 0; i < 5; i++)
        {
            Account acc = new account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = 'Test' ;
            acc.LastName = 'Account';
            acc.Phone = '903443454'+i;
            acc.PersonOtherPhone ='903443454'+i;
            acc.Email_Address__c='wasim'+1+'.shaikh'+i+'@wipro.com';
            acc.Phone_Type__pc = 'Other Work';
            acc.Allergies__pc = 'Acetaminophen';
            acc.Medical_Conditions_A_L__pc = 'Amputee';
            acc.Medical_Conditions_M_Z__pc = 'Neuropathy';
            acc.PersonBirthdate = date.newinstance(2013, 1, 1);
            acc.PersonEmail ='wasim'+1+'.shaikh'+i+'@wipro.com';//Added by mukul
            lstAcc1.add(acc);
             
        }
          try{   insert lstAcc1; }
        Catch(DmlException e){ System.debug('An error occurs :-'+ e.getMessage());}                                   
         return lstAcc1 ;
    }
    
    //Start Riddhi (US212855)
    /*
        * @Description : This method creates ServiceContract Test Record.
        * 
        * @return      : List<ServiceContract> servConList
        **/ 
    
     public static ServiceContract getServiceContractInfo(Account programAccount){
       Id scId= Schema.SObjectType.ServiceContract.getRecordTypeInfosByName().get('Medical Alert Service').getRecordTypeId();
       ServiceContract sc = new ServiceContract();
       sc.Name = 'test contract';
       sc.RecordtypeID=scId;
       sc.AccountID = programAccount.Id;
       sc.Program__c = programAccount.Id;
       sc.Service_Status__c = 'New';
       sc.Home_Phone_1__c = '1234567890';
       sc.Retype_Home_Phone_1__c = '1234567890';
       return sc;    
      
     }// END
     
     //Start Priya (US211612)
    /*
        * @Description : 
        * 
        * @return      : 
        **/    
    
    public static Account getSubsriberAccountInfoDetails(id personAccountID)  {
        Account subsriberAccount= new account();
        subsriberAccount.RecordtypeID=personAccountID;
        subsriberAccount.LastName='Test Program Account';
        subsriberAccount.Is_Active_Home_Address__c=TRUE;
        
        return subsriberAccount; 
    }
    public static Account getSubsriberAccountInfoDetails1(id personAccountID)  {
        Account subsriberAccount= new account();
        subsriberAccount.RecordtypeID=personAccountID;
        subsriberAccount.LastName='Test Program Account';
        subsriberAccount.Is_Active_Shipping_Address__c=TRUE;
        return subsriberAccount; 
    }
    public static Account getSubsriberAccountInfoDetails2(id personAccountID)  {
        Account subsriberAccount= new account();
        subsriberAccount.RecordtypeID=personAccountID;
        subsriberAccount.LastName='Test Program Account';
        subsriberAccount.Is_Active_Alternate_Address__c=TRUE;
        return subsriberAccount; 
    }
    
    public static Account getAccountRecordforPTR() {
       
        Account acc = new account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = 'was' ;
            acc.LastName = 'shaikh';
            acc.Phone = '9034434541';
            acc.PersonOtherPhone ='9034434541';
            acc.PersonEmail='was1.shaik@wipro1.com';
            acc.Locale__c='en_us';
            acc.PTP_Blacklisted__c = False;
            acc.UUID__c = 'Test-123';
            acc.ShippingCity = 'Newyork';
            acc.ShippingStreet = 'Hinjewadi';
            acc.B2C_PTP_State_Province__c = 'London';
            acc.ShippingPostalCode = '495671';
            acc.ShippingCountryCode = 'In';
            acc.ShippingCountry = 'India';
            acc.Other_Phone_Ext__pc = 'abc';
            acc.House_Number__c = '1234';
            acc.Phone_Type__pc = 'Other Work';
        return acc ;
    }
    
     public static Product_Test__c getProductTestRecordforPTR(List<Product2> listProducts) {
        Product_Test__c proTestObj = new Product_Test__c();
        proTestObj.Name = 'Product Test1';
        proTestObj.Test_Description__c = 'Test Description 1';
        proTestObj.RecordTypeId = Schema.SObjectType.Product_Test__c.getRecordTypeInfosByName().get('Known Products').getRecordTypeId();
        proTestObj.Test_Start_Date__c = system.today();
        proTestObj.Test_End_Date__c= system.today();  
        proTestObj.Status__c='Draft';
        proTestObj.Product__c = listProducts[0].Id;
        proTestObj.Locale__c = listProducts[0].LocaleId__c;
        proTestObj.Campaign_ID__c='32343';
        proTestObj.Product_Review_links_for_retailers__c='www.philips.com';
        proTestObj.Product_Review_link_for_online_shop__c = 'amazon.com';
        return proTestObj ;
    }
    
     public static List<Product_Test_Registration__c> getProductTestRegistrationRecordforAcc(Account acc, Product_Test__c proTestObj) { 
        
         List<Product_Test_Registration__c> prodTestRegList=new  List<Product_Test_Registration__c>();
         for(integer i=0;i<10;i++){
             Product_Test_Registration__c pt=new Product_Test_Registration__c();
             pt.Person_Account__c=acc.Id;
             pt.Product_Test__c=proTestObj.Id;
             pt.Status__c='Draft';
             pt.Blacklisted__c = false;
             pt.Locale__c='en_US';
             prodTestRegList.add(pt);
         }
        return prodTestRegList;
    }
    
// GetBusinessAccount()     
       public static List <Account> getServiceContractProgram(){
       
       RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Business Account' limit 1];
       List<Account> accList = new List<Account>();
       Account acc = new Account();
        for(Integer i=1; i<=10; i++){
            acc.RecordTypeId = accRec.Id;
            acc.FirstName = 'Test' ;
            acc.LastName = 'Account' ;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454'+i;
            acc.PersonMobilePhone = '123456789'+i;
            acc.PersonOtherPhone = '234567890'+i;
            acc.Gender__c = 'Female';
            accList.add(acc);
         }
       return accList;
     }// END
  
  public static UserRole getUserRole() {
        UserRole roleObj = new UserRole();
        roleObj.Name = 'My Role';
        roleObj.DeveloperName = 'MyCustomRole';
        return roleObj ;
    } 
    
     public static User getUserRecordSystemAdmin(UserRole roleObj) {
        User testUserRecord = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
         LastName = 'TestUser',
         Email = 'testUser@test.com',
         Username = 'testUser@test.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'aUser',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US',
         UserRoleId = roleObj.Id);
        return testUserRecord;   
    }
    
    public static User getCommunityUserRecord() {
        User testUserRecord = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Login Profile'].Id,
        LastName = 'Test',
         Email = 'testCommUser@test.com',
         Username = 'testCommUser@test.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'alias',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US');
        return testUserRecord;   
    }
    
    
     public static Product_Test__c getProductTestRecordforSubmitEnlistment() {        
       Product_Test__c ptestObj = new Product_Test__c();
            ptestObj.Name='ptestname';
            ptestObj.Test_Description__c='ptestdescription'; 
            ptestObj.Status__c='Draft';  
            ptestObj.Test_Start_Date__c=system.today();
            ptestObj.Test_End_Date__c= system.today();  
            ptestObj.Product_TermsConditions_URL__c='Draft';  
            ptestObj.Answering_Options1__c='one';
            ptestObj.Answering_Options2__c='two\nthree\nfour';
            ptestObj.Answering_Options3__c='three';
            ptestObj.Answering_Options4__c='four';
            ptestObj.Answering_Options5__c='two\nthree\nfour';
            ptestObj.Enlistment_Question_1__c='one';
            ptestObj.Enlistment_Question_2__c='two';
            ptestObj.Enlistment_Question_3__c='three';
            ptestObj.Enlistment_Question_4__c='four';
            ptestObj.Enlistment_Question_5__c='five';
            ptestObj.Type_of_Question1__c='Multiple Response';
            ptestObj.Type_of_Question2__c='Multiple Response';
            ptestObj.Type_of_Question3__c='Multiple Response';
            ptestObj.Type_of_Question4__c='Multiple Response';
            ptestObj.Type_of_Question5__c='Multiple Response';
            ptestObj.Eligible_Answers_1__c='one';
            ptestObj.Eligible_Answers_2__c='two\nthree\nfour';
            ptestObj.Eligible_Answers_3__c='three';
            ptestObj.Eligible_Answers_4__c='four';
            ptestObj.Eligible_Answers_5__c='two\nthree\nfour';
        return ptestObj;
    }
    
    public static Product_Test__c getProductTestRecordforSubmitEnlistment2() {        
       Product_Test__c ptestObj = new Product_Test__c();
            ptestObj.Name='ptestname';
            ptestObj.Test_Description__c='ptestdescription'; 
            ptestObj.Status__c='Draft';  
            ptestObj.Test_Start_Date__c=system.today();
            ptestObj.Test_End_Date__c= system.today();  
            ptestObj.Product_TermsConditions_URL__c='Draft';  
            ptestObj.Answering_Options1__c='one\nthree';
            ptestObj.Answering_Options2__c='two\nthree\nfour';
            ptestObj.Answering_Options3__c='three\nfour';
            ptestObj.Answering_Options4__c='four\nthree';
            ptestObj.Answering_Options5__c='two\nthree\nfour';
            ptestObj.Answering_Options6__c='one\nthree';
            ptestObj.Answering_Options7__c='two\nthree\nfour';
            ptestObj.Answering_Options8__c='three\nfour';
            ptestObj.Answering_Options9__c='four\nthree';
            ptestObj.Answering_Options10__c='two\nthree\nfour';
            ptestObj.Enlistment_Question_1__c='one';
            ptestObj.Enlistment_Question_2__c='two';
            ptestObj.Enlistment_Question_3__c='three';
            ptestObj.Enlistment_Question_4__c='four';
            ptestObj.Enlistment_Question_5__c='five';
            ptestObj.Enlistment_Question_6__c='one';
            ptestObj.Enlistment_Question_7__c='two';
            ptestObj.Enlistment_Question_8__c='three';
            ptestObj.Enlistment_Question_9__c='four';
            ptestObj.Enlistment_Question_10__c='five';
            ptestObj.Type_of_Question1__c='Multiple Response';
            ptestObj.Type_of_Question2__c='Multiple Response';
            ptestObj.Type_of_Question3__c='Multiple Response';
            ptestObj.Type_of_Question4__c='Multiple Response';
            ptestObj.Type_of_Question5__c='Multiple Response';
            ptestObj.Type_of_Question6__c='Multiple Response';
            ptestObj.Type_of_Question7__c='Multiple Response';
            ptestObj.Type_of_Question8__c='Multiple Response';
            ptestObj.Type_of_Question9__c='Multiple Response';
            ptestObj.Type_of_Question10__c='Multiple Response';
            ptestObj.Eligible_Answers_1__c='one\nthree';
            ptestObj.Eligible_Answers_2__c='two';
            ptestObj.Eligible_Answers_3__c='three\nfour';
            ptestObj.Eligible_Answers_4__c='four\nthree';
            ptestObj.Eligible_Answers_5__c='five';  
            ptestObj.Eligible_Answers_6__c='one\nthree';
            ptestObj.Eligible_Answers_7__c='two';
            ptestObj.Eligible_Answers_8__c='three\nfour';
            ptestObj.Eligible_Answers_9__c='four\nthree';
            ptestObj.Eligible_Answers_10__c='five';
        
        return ptestObj;
    }
    
    public static Product_Test__c getProductTestRecordforSubmitEnlistment3() {        
       Product_Test__c ptestObj = new Product_Test__c();
            ptestObj.Name='ptestname';
            ptestObj.Test_Description__c='ptestdescription'; 
            ptestObj.Status__c='Draft';  
            ptestObj.Test_Start_Date__c=system.today();
            ptestObj.Test_End_Date__c= system.today();  
            ptestObj.Product_TermsConditions_URL__c='Draft';  
            ptestObj.Answering_Options1__c='one\nthree';
            ptestObj.Answering_Options2__c='two\nthree\nfour';
            ptestObj.Answering_Options3__c='three\nfour';
            ptestObj.Answering_Options4__c='four\nthree';
            ptestObj.Answering_Options5__c='two\nthree\nfour';
            ptestObj.Answering_Options6__c='one\nthree';
            ptestObj.Answering_Options7__c='two\nthree\nfour';
            ptestObj.Answering_Options8__c='three\nfour';
            ptestObj.Answering_Options9__c='four\nthree';
            ptestObj.Answering_Options10__c='two\nthree\nfour';
            ptestObj.Enlistment_Question_1__c='one';
            ptestObj.Enlistment_Question_2__c='two';
            ptestObj.Enlistment_Question_3__c='three';
            ptestObj.Enlistment_Question_4__c='four';
            ptestObj.Enlistment_Question_5__c='five';
            ptestObj.Enlistment_Question_6__c='one';
            ptestObj.Enlistment_Question_7__c='two';
            ptestObj.Enlistment_Question_8__c='three';
            ptestObj.Enlistment_Question_9__c='four';
            ptestObj.Enlistment_Question_10__c='five';
            ptestObj.Type_of_Question1__c='Multiple Response';
            ptestObj.Type_of_Question2__c='Multiple Response';
            ptestObj.Type_of_Question3__c='Multiple Response';
            ptestObj.Type_of_Question4__c='Multiple Response';
            ptestObj.Type_of_Question5__c='Multiple Response';
            ptestObj.Type_of_Question6__c='Multiple Response';
            ptestObj.Type_of_Question7__c='Multiple Response';
            ptestObj.Type_of_Question8__c='Multiple Response';
            ptestObj.Type_of_Question9__c='Multiple Response';
            ptestObj.Type_of_Question10__c='Multiple Response';
            ptestObj.Eligible_Answers_1__c='one\nthree';
            ptestObj.Eligible_Answers_2__c='two';
            ptestObj.Eligible_Answers_3__c='three\nfour';
            ptestObj.Eligible_Answers_4__c='four\nthree';
            ptestObj.Eligible_Answers_5__c='five';  
            ptestObj.Eligible_Answers_6__c='one\nthree';
            ptestObj.Eligible_Answers_7__c='two';
            ptestObj.Eligible_Answers_8__c='three\nfour';
            ptestObj.Eligible_Answers_9__c='four\nthree';
            ptestObj.Eligible_Answers_10__c='five';
        return ptestObj;
    }
    
    public static Product_Test__c getProductTestRecordforSubmitEnlistmentMultipleChoice() {        
       Product_Test__c ptestObj = new Product_Test__c();
            ptestObj.Name='ptestname';
            ptestObj.Test_Description__c='ptestdescription'; 
            ptestObj.Status__c='Draft';  
            ptestObj.Test_Start_Date__c=system.today();
            ptestObj.Test_End_Date__c= system.today();  
            ptestObj.Product_TermsConditions_URL__c='Draft';  
            ptestObj.Answering_Options1__c='Ans1';
            ptestObj.Answering_Options2__c='Ans2\two\nthree\nfour';
            ptestObj.Answering_Options3__c='Ans3\three';
            ptestObj.Answering_Options4__c='Ans4';
            ptestObj.Answering_Options5__c='Ans5\two\nthree\nfour';
            ptestObj.Answering_Options6__c='Ans1';
            ptestObj.Answering_Options7__c='Ans2\two\nthree\nfour';
            ptestObj.Answering_Options8__c='Ans3\three';
            ptestObj.Answering_Options9__c='Ans4';
            ptestObj.Answering_Options10__c='Ans5\two\nthree\nfour';
            ptestObj.Enlistment_Question_1__c='one';
            ptestObj.Enlistment_Question_2__c='two';
            ptestObj.Enlistment_Question_3__c='three';
            ptestObj.Enlistment_Question_4__c='four';
            ptestObj.Enlistment_Question_5__c='five';
            ptestObj.Enlistment_Question_6__c='one';
            ptestObj.Enlistment_Question_7__c='two';
            ptestObj.Enlistment_Question_8__c='three';
            ptestObj.Enlistment_Question_9__c='four';
            ptestObj.Enlistment_Question_10__c='five';
            ptestObj.Type_of_Question1__c='Multiple Choice';
            ptestObj.Type_of_Question2__c='Multiple Choice';
            ptestObj.Type_of_Question3__c='Multiple Choice';
            ptestObj.Type_of_Question4__c='Multiple Choice';
            ptestObj.Type_of_Question5__c='Multiple Choice';
            ptestObj.Type_of_Question6__c='Multiple Choice';
            ptestObj.Type_of_Question7__c='Multiple Choice';
            ptestObj.Type_of_Question8__c='Multiple Choice';
            ptestObj.Type_of_Question9__c='Multiple Choice';
            ptestObj.Type_of_Question10__c='Multiple Choice';
            ptestObj.Eligible_Answers_1__c='Ans1';
            ptestObj.Eligible_Answers_2__c='Ans2';
            ptestObj.Eligible_Answers_3__c='Ans3';
            ptestObj.Eligible_Answers_4__c='Ans4';
            ptestObj.Eligible_Answers_5__c='Ans5';
            ptestObj.Eligible_Answers_6__c='Ans1';
            ptestObj.Eligible_Answers_7__c='Ans2';
            ptestObj.Eligible_Answers_8__c='Ans3';
            ptestObj.Eligible_Answers_9__c='Ans4';
            ptestObj.Eligible_Answers_10__c='Ans5';
        return ptestObj;
    }
    
     public static Product_Test__c getProductTestRecordforSubmitEnlistmentMultipleChoice2() {        
       Product_Test__c ptestObj = new Product_Test__c();
            ptestObj.Name='ptestname';
            ptestObj.Test_Description__c='ptestdescription'; 
            ptestObj.Status__c='Draft';  
            ptestObj.Test_Start_Date__c=system.today();
            ptestObj.Test_End_Date__c= system.today();  
            ptestObj.Product_TermsConditions_URL__c='Draft';  
            ptestObj.Answering_Options1__c='Ans1';
            ptestObj.Answering_Options2__c='Ans2\two\nthree\nfour';
            ptestObj.Answering_Options3__c='Ans3\three';
            ptestObj.Answering_Options4__c='Ans4';
            ptestObj.Answering_Options5__c='Ans5\two\nthree\nfour';
            ptestObj.Answering_Options6__c='Ans1';
            ptestObj.Answering_Options7__c='Ans2\two\nthree\nfour';
            ptestObj.Answering_Options8__c='Ans3\three';
            ptestObj.Answering_Options9__c='Ans4';
            ptestObj.Answering_Options10__c='Ans5\two\nthree\nfour';
            ptestObj.Enlistment_Question_1__c='one';
            ptestObj.Enlistment_Question_2__c='two';
            ptestObj.Enlistment_Question_3__c='three';
            ptestObj.Enlistment_Question_4__c='four';
            ptestObj.Enlistment_Question_5__c='five';
            ptestObj.Enlistment_Question_6__c='one';
            ptestObj.Enlistment_Question_7__c='two';
            ptestObj.Enlistment_Question_8__c='three';
            ptestObj.Enlistment_Question_9__c='four';
            ptestObj.Enlistment_Question_10__c='five';
            ptestObj.Type_of_Question1__c='Multiple Choice';
            ptestObj.Type_of_Question2__c='Multiple Choice';
            ptestObj.Type_of_Question3__c='Multiple Choice';
            ptestObj.Type_of_Question4__c='Multiple Choice';
            ptestObj.Type_of_Question5__c='Multiple Choice';
            ptestObj.Type_of_Question6__c='Multiple Choice';
            ptestObj.Type_of_Question7__c='Multiple Choice';
            ptestObj.Type_of_Question8__c='Multiple Choice';
            ptestObj.Type_of_Question9__c='Multiple Choice';
            ptestObj.Type_of_Question10__c='Multiple Choice';
            ptestObj.Eligible_Answers_1__c='Ans1';
            ptestObj.Eligible_Answers_2__c='Ans2';
            ptestObj.Eligible_Answers_3__c='Ans3';
            ptestObj.Eligible_Answers_4__c='Ans4';
            ptestObj.Eligible_Answers_5__c='Ans5';
            ptestObj.Eligible_Answers_6__c='Ans1';
            ptestObj.Eligible_Answers_7__c='Ans2';
            ptestObj.Eligible_Answers_8__c='Ans3';
            ptestObj.Eligible_Answers_9__c='Ans4';
            ptestObj.Eligible_Answers_10__c='Ans5';
        return ptestObj;
    }
    
    public static Product_Test__c getProductTestRecordforSubmitEnlistmentMultipleChoice3() {        
       Product_Test__c ptestObj = new Product_Test__c();
            ptestObj.Name='ptestname';
            ptestObj.Test_Description__c='ptestdescription'; 
            ptestObj.Status__c='Draft';  
            ptestObj.Test_Start_Date__c=system.today();
            ptestObj.Test_End_Date__c= system.today();  
            ptestObj.Product_TermsConditions_URL__c='Draft';  
           ptestObj.Answering_Options1__c='Ans1';
            ptestObj.Answering_Options2__c='Ans2\two\nthree\nfour';
            ptestObj.Answering_Options3__c='Ans3\three';
            ptestObj.Answering_Options4__c='Ans4';
            ptestObj.Answering_Options5__c='Ans5\two\nthree\nfour';
            ptestObj.Answering_Options6__c='Ans1';
            ptestObj.Answering_Options7__c='Ans2\two\nthree\nfour';
            ptestObj.Answering_Options8__c='Ans3\three';
            ptestObj.Answering_Options9__c='Ans4';
            ptestObj.Answering_Options10__c='Ans5\two\nthree\nfour';
            ptestObj.Enlistment_Question_1__c='one';
            ptestObj.Enlistment_Question_2__c='two';
            ptestObj.Enlistment_Question_3__c='three';
            ptestObj.Enlistment_Question_4__c='four';
            ptestObj.Enlistment_Question_5__c='five';
            ptestObj.Enlistment_Question_6__c='one';
            ptestObj.Enlistment_Question_7__c='two';
            ptestObj.Enlistment_Question_8__c='three';
            ptestObj.Enlistment_Question_9__c='four';
            ptestObj.Enlistment_Question_10__c='five';
            ptestObj.Type_of_Question1__c='Multiple Choice';
            ptestObj.Type_of_Question2__c='Multiple Choice';
            ptestObj.Type_of_Question3__c='Multiple Choice';
            ptestObj.Type_of_Question4__c='Multiple Choice';
            ptestObj.Type_of_Question5__c='Multiple Choice';
            ptestObj.Type_of_Question6__c='Multiple Choice';
            ptestObj.Type_of_Question7__c='Multiple Choice';
            ptestObj.Type_of_Question8__c='Multiple Choice';
            ptestObj.Type_of_Question9__c='Multiple Choice';
            ptestObj.Type_of_Question10__c='Multiple Choice';                       
            ptestObj.Eligible_Answers_1__c=System.Label.B2C_PTP_PleaseSelectOption;
            ptestObj.Eligible_Answers_2__c=System.Label.B2C_PTP_PleaseSelectOption;
            ptestObj.Eligible_Answers_3__c=System.Label.B2C_PTP_PleaseSelectOption;
            ptestObj.Eligible_Answers_4__c=System.Label.B2C_PTP_PleaseSelectOption;
            ptestObj.Eligible_Answers_5__c=System.Label.B2C_PTP_PleaseSelectOption;
            ptestObj.Eligible_Answers_6__c=System.Label.B2C_PTP_PleaseSelectOption;
            ptestObj.Eligible_Answers_7__c=System.Label.B2C_PTP_PleaseSelectOption;
            ptestObj.Eligible_Answers_8__c=System.Label.B2C_PTP_PleaseSelectOption;
            ptestObj.Eligible_Answers_9__c=System.Label.B2C_PTP_PleaseSelectOption;
            ptestObj.Eligible_Answers_10__c=System.Label.B2C_PTP_PleaseSelectOption;
        return ptestObj;
    }
    
     public static Product_Test__c getProductTestRecordforSubmitEnlistmentOpenEnded() {
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);        
       Product_Test__c ptestObj = new Product_Test__c();
            ptestObj.Name='ptestname';
            ptestObj.Test_Description__c='ptestdescription'; 
            ptestObj.Status__c='Draft';  
            ptestObj.Test_Start_Date__c=system.today();
            ptestObj.Test_End_Date__c= system.today();  
            ptestObj.Product_TermsConditions_URL__c='Draft';  
            ptestObj.Answering_Options1__c='one\nthree';
            ptestObj.Answering_Options2__c='two\nthree\nfour';
            ptestObj.Answering_Options3__c='three\nfour';
            ptestObj.Answering_Options4__c='four\nthree';
            ptestObj.Answering_Options5__c='two\nthree\nfour';
            ptestObj.Answering_Options6__c='one\nthree';
            ptestObj.Answering_Options7__c='two\nthree\nfour';
            ptestObj.Answering_Options8__c='three\nfour';
            ptestObj.Answering_Options9__c='four\nthree';
            ptestObj.Answering_Options10__c='two\nthree\nfour';
            ptestObj.Enlistment_Question_1__c='one';
            ptestObj.Enlistment_Question_2__c='two';
            ptestObj.Enlistment_Question_3__c='three';
            ptestObj.Enlistment_Question_4__c='four';
            ptestObj.Enlistment_Question_5__c='five';
            ptestObj.Enlistment_Question_6__c='one';
            ptestObj.Enlistment_Question_7__c='two';
            ptestObj.Enlistment_Question_8__c='three';
            ptestObj.Enlistment_Question_9__c='four';
            ptestObj.Enlistment_Question_10__c='five';
            ptestObj.Type_of_Question1__c='Multiple Response';
            ptestObj.Type_of_Question2__c='Multiple Response';
            ptestObj.Type_of_Question3__c='Multiple Response';
            ptestObj.Type_of_Question4__c='Multiple Response';
            ptestObj.Type_of_Question5__c='Multiple Response';
            ptestObj.Type_of_Question6__c='Open-Ended';
            ptestObj.Type_of_Question7__c='Open-Ended';
            ptestObj.Type_of_Question8__c='Open-Ended';
            ptestObj.Type_of_Question9__c='Open-Ended';
            ptestObj.Type_of_Question10__c='Open-Ended';
            ptestObj.Eligible_Answers_1__c='one\nthree';
            ptestObj.Eligible_Answers_2__c='two';
            ptestObj.Eligible_Answers_3__c='three\nfour';
            ptestObj.Eligible_Answers_4__c='four\nthree';
            ptestObj.Eligible_Answers_5__c='five';  
            ptestObj.Eligible_Answers_6__c='one\nthree';
            ptestObj.Eligible_Answers_7__c='two';
            ptestObj.Eligible_Answers_8__c='three\nfour';
            ptestObj.Eligible_Answers_9__c='four\nthree';
            ptestObj.Eligible_Answers_10__c='five';
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
        return ptestObj;
    }
    
    public static Product_Test__c getProductTestRecordforReviewLinks() {        
       Product_Test__c ptestObj = new Product_Test__c();
            ptestObj.Name='ptestname';
            ptestObj.Test_Description__c='ptestdescription'; 
            ptestObj.Status__c='Draft';  
            ptestObj.Test_Start_Date__c=system.today();
            ptestObj.Test_End_Date__c= system.today();  
            ptestObj.Product_TermsConditions_URL__c='Draft';  
            ptestObj.Answering_Options1__c='one';
            ptestObj.Answering_Options2__c='two\nthree\nfour';
            ptestObj.Answering_Options3__c='three';
            ptestObj.Answering_Options4__c='four';
            ptestObj.Answering_Options5__c='two\nthree\nfour';
            ptestObj.Answering_Options6__c='six';
            ptestObj.Answering_Options7__c='seven';
            ptestObj.Answering_Options8__c='eight';
            ptestObj.Answering_Options9__c='nine';
            ptestObj.Answering_Options10__c='ten';
            ptestObj.Enlistment_Question_1__c='one';
            ptestObj.Enlistment_Question_2__c='two';
            ptestObj.Enlistment_Question_3__c='three';
            ptestObj.Enlistment_Question_4__c='four';
            ptestObj.Enlistment_Question_5__c='five';
            ptestObj.Enlistment_Question_6__c='six';
            ptestObj.Enlistment_Question_7__c='seven';
            ptestObj.Enlistment_Question_8__c='eight';
            ptestObj.Enlistment_Question_9__c='nine';
            ptestObj.Enlistment_Question_10__c='ten';
            ptestObj.Type_of_Question1__c='Multiple Choice';
            ptestObj.Type_of_Question2__c='Multiple Choice';
            ptestObj.Type_of_Question3__c='Multiple Choice';
            ptestObj.Type_of_Question4__c='Multiple Choice';
            ptestObj.Type_of_Question5__c='Multiple Choice';
            ptestObj.Type_of_Question6__c='Multiple Choice';
            ptestObj.Type_of_Question7__c='Multiple Choice';
            ptestObj.Type_of_Question8__c='Multiple Choice';
            ptestObj.Type_of_Question9__c='Multiple Choice';
            ptestObj.Type_of_Question10__c='Multiple Choice';
            ptestObj.Eligible_Answers_1__c='one';
            ptestObj.Eligible_Answers_2__c='two\nthree\nfour';
            ptestObj.Eligible_Answers_3__c='three';
            ptestObj.Eligible_Answers_4__c='four';
            ptestObj.Eligible_Answers_5__c='two\nthree\nfour';
            ptestObj.Eligible_Answers_6__c='six';
            ptestObj.Eligible_Answers_7__c='seven';
            ptestObj.Eligible_Answers_8__c='eight';
            ptestObj.Eligible_Answers_9__c='nine';
            ptestObj.Eligible_Answers_10__c='ten';
            ptestObj.Platform_Name_1__c='one';
            ptestObj.Platform_Name_2__c='two';
            ptestObj.Platform_Name_3__c='three';
            ptestObj.Platform_Name_4__c='four';
            ptestObj.Platform_Name_5__c='five';
            ptestObj.Platform_Name_6__c='six';
            ptestObj.Platform_Name_7__c='seven';
            ptestObj.Platform_Name_8__c='eight';
            ptestObj.Platform_Name_9__c='nine';
            ptestObj.Platform_Name_10__c='ten';        
            ptestObj.Product_Review_links_for_retailers__c='Multiple Choice';
            ptestObj.Retailer_Review_Link_2__c='Multiple Choice';
            ptestObj.Retailer_Review_Link_3__c='Multiple Choice';
            ptestObj.Retailer_Review_Link_4__c='Multiple Choice';
            ptestObj.Retailer_Review_Link_5__c='Multiple Choice';
            ptestObj.Retailer_Review_Link_6__c='Multiple Choice';
            ptestObj.Retailer_Review_Link_7__c='Multiple Choice';
            ptestObj.Retailer_Review_Link_8__c='Multiple Choice';
            ptestObj.Retailer_Review_Link_9__c='Multiple Choice'; 
            ptestObj.Retailer_Review_Link_10__c='Multiple Choice';
        return ptestObj;
    }
    
     /**
        * @Description : This method creates Product Test Record.
        *  @param       :List<Product2>  prodList
        * @return      : List<Product_Test__c> proTestObj
        **/                             
    public static List<Product_Test__c> ProductTestRecordsforLatestProductTest(List<Product2> listProducts) {
        List<Product_Test__c> prodTestList=new  List<Product_Test__c>();
         for(integer i=0;i<20;i++){ 
        Product_Test__c proTestObj = new Product_Test__c();
            proTestObj.Name = 'Product Test'+i;
            proTestObj.Test_Description__c = 'Test Description'+i;
            proTestObj.Test_Start_Date__c = system.today();
            proTestObj.Test_End_Date__c= system.today();
            proTestObj.Product_Country__c = 'US';
            proTestObj.Status__c = 'Draft';
            proTestObj.Product_Imge_URL__c = 'amazon.com';
            proTestObj.Product_Review_link_for_online_shop__c = 'amazon.com';
            proTestObj.Publication_Start_Date__c = system.today();
            proTestObj.Publication_End_Date__c = system.today()+2;
            proTestObj.Product__c = listProducts[0].Id;
            proTestObj.Locale__c = listProducts[0].LocaleId__c;
            prodTestList.add(proTestObj);
                 
         }try{
            insert prodTestList;
            }catch(DmlException e)
            {
            system.debug('Exception Occurred :-' +e.getMessage());
            }
        return prodTestList;
    }
    
    
     public static List<B2C_JanRainSetting__c> janrainSettingforIntegration() {
        List<B2C_JanRainSetting__c> janrainSettingList=new  List<B2C_JanRainSetting__c>();
         for(integer i=0;i<20;i++){ 
        B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
        janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName + i;
        janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
        janrainSettingObj.B2C_PTP_Registration_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
        janrainSettingObj.B2C_PTP_Registration_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
        janrainSettingObj.B2C_PTP_Registration_RedirectUri__c = B2C_UtilityClass.test_JanRainSettingRedirectUri;
        janrainSettingObj.B2C_PTP_Registration_IntUser__c = B2C_UtilityClass.test_JanRainSettingRegistrationIntUser;
        janrainSettingObj.B2C_PTP_DirectAccessClientSecret__c = B2C_UtilityClass.test_JanRainSettingDirectAccessClientSecret;
        janrainSettingObj.B2C_PTP_DirectAccessClientId__c = B2C_UtilityClass.test_JanRainSettingDirectAccessClientId;
        janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c =B2C_UtilityClass.test_JanRainSettingProfileFlowVersion;    
        janrainSettingObj.B2C_PTP_PatchEndpoint__c =   B2C_UtilityClass.test_JanRainSettingPatchEndpoint;  
        janrainSettingObj.B2C_PTP_PatchIntegrationUserName__c = B2C_UtilityClass.test_JanRainSettingPatchIntegrationUserName;
        janrainSettingObj.B2C_PTP_PatchIntegrationUserPwd__c = B2C_UtilityClass.test_JanRainSettingPatchIntegrationUserP;
        janrainSettingObj.B2C_PTP_RegistrationUpdateEntity__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingList.add(janrainSettingObj);
                 
         }
           try{
                insert janrainSettingList;
           }
           Catch(DmlException e){system.debug('Exception Occurs :-' + e);}         
            return janrainSettingList;
    }
    
     public static B2C_JanRainSetting__c janrainSettingforIntegrationObj() {
         
        B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
        janrainSettingObj.Name = 'JanRainSettingforAccDetails';
        janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
        janrainSettingObj.B2C_PTP_Registration_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
        janrainSettingObj.B2C_PTP_Registration_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
        janrainSettingObj.B2C_PTP_Registration_RedirectUri__c = B2C_UtilityClass.test_JanRainSettingRedirectUri;
        janrainSettingObj.B2C_PTP_Registration_IntUser__c = B2C_UtilityClass.test_JanRainSettingRegistrationIntUser;
        janrainSettingObj.B2C_PTP_DirectAccessClientSecret__c = B2C_UtilityClass.test_JanRainSettingDirectAccessClientSecret;
        janrainSettingObj.B2C_PTP_DirectAccessClientId__c = B2C_UtilityClass.test_JanRainSettingDirectAccessClientId;
        janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c =B2C_UtilityClass.test_JanRainSettingProfileFlowVersion;    
        janrainSettingObj.B2C_PTP_PatchEndpoint__c =   B2C_UtilityClass.test_JanRainSettingPatchEndpoint;  
        janrainSettingObj.B2C_PTP_PatchIntegrationUserName__c = B2C_UtilityClass.test_JanRainSettingPatchIntegrationUserName;
        janrainSettingObj.B2C_PTP_PatchIntegrationUserPwd__c = B2C_UtilityClass.test_JanRainSettingPatchIntegrationUserP;
        janrainSettingObj.B2C_PTP_RegistrationUpdateEntity__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
         try{
              insert janrainSettingObj;
           }
           Catch(DmlException e){system.debug('Exception Occurs :-' + e);}       
             return janrainSettingObj;  
        
       
    }
    
     public static Product_Test_Registration__c getProductTestRegistrationRecordforCommunityUser(Product_Test__c ptestObj) { 
        Product_Test_Registration__c ptestRegObj= new Product_Test_Registration__c();
           ptestRegObj.Enlistment_Answer_1__c=''; 
           ptestRegObj.Enlistment_Answer_2__c='';
           ptestRegObj.Enlistment_Answer_3__c='';
           ptestRegObj.Enlistment_Answer_4__c='';
           ptestRegObj.Enlistment_Answer_5__c='';
           ptestRegObj.Enlistment_Answer_6__c=''; 
           ptestRegObj.Enlistment_Answer_7__c='';
           ptestRegObj.Enlistment_Answer_8__c='';
           ptestRegObj.Enlistment_Answer_9__c='';
           ptestRegObj.Enlistment_Answer_10__c='';
           ptestRegObj.Product_Test__c=ptestObj.id;
           ptestRegObj.Review_1__c='Myreview@philips.com'; 
           ptestRegObj.Review_2__c='Myreview@philips.com';
           ptestRegObj.Review_3__c='Myreview@philips.com';
           ptestRegObj.Review_5__c='Myreview@philips.com';
           ptestRegObj.Review_4__c='Myreview@philips.com';
           ptestRegObj.Review_5__c='Myreview@philips.com'; 
           ptestRegObj.Review_6__c='Myreview@philips.com';
           ptestRegObj.Review_7__c='Myreview@philips.com';
           ptestRegObj.Review_8__c='Myreview@philips.com';
           ptestRegObj.Review_9__c='Myreview@philips.com';
           ptestRegObj.Review_10__c='Myreview@philips.com';
           ptestRegObj.Registration_Date__c = System.now();
        return ptestRegObj;
    }
    public static Product_Test_Registration__c getProductTestRegistrationRecordNoReview(Product_Test__c ptestObj) { 
        Product_Test_Registration__c ptestRegObj= new Product_Test_Registration__c();
           ptestRegObj.Enlistment_Answer_1__c=''; 
           ptestRegObj.Enlistment_Answer_2__c='';
           ptestRegObj.Enlistment_Answer_3__c='';
           ptestRegObj.Enlistment_Answer_4__c='';
           ptestRegObj.Enlistment_Answer_5__c='';
           ptestRegObj.Product_Test__c=ptestObj.id;              
        return ptestRegObj;
    }
    
    public static final String test_salutationVal = 'Mr.';
    public static final String test_pField = 'Passowrd@12345';
    public static final String test_cnfpField = 'Passowrd@12345';
    public static final String test_selectedProductTypes = 'Coffee';
    public static final String test_strLocale = 'en_US';
     public static final String test_strLocale1 = 'en-US';
    public static final String test_strLanguage = 'en';
    public static final String test_permGranted = 'Opt-In';
    public static final String test_FirstName = 'testFirstName';
    public static final String test_LastName =  'testLastName';
    public static final String test_PersonEmail= 'test@test.in';
    
    public static final String test_JanRainSettingName = 'JanRainSetting';
    public static final String test_JanRainSettingClientId = 'abc';
    public static final String test_JanRainSettingEndPoint = 'https://philips.eval.janraincapture.com/oauth/register_native_traditional';
    public static final String test_JanRainSettingFlowVersion = '20160902185826838428';
    public static final String  test_JanRainSettingConfirmPFlowVersion  = '20177902185826838428';
    public static final String test_JanRainSettingRedirectUri = Label.test_JanRainSettingRedirectUri;
    public static final String test_JanRainSettingAuthEndpoint = 'https://philips.eval.janraincapture.com/oauth/register_native_traditional';
    public static final String test_JanRainSettingRegistrationIntUser = 'abcd';
    public static final String test_JanRainSettingDirectAccessClientSecret = 'abcdefgh';
    public static final String test_JanRainSettingDirectAccessClientId = 'DirectAccessID';
    public static final String test_JanRainSettingProfileFlowVersion = 'ABC123';
    public static final String test_JanRainSettingPatchIntegrationUserName = 'intergation.agent@philips.com.b2csit';
    public static final String test_JanRainSettingPatchIntegrationUserP = 'integration!123O2VrrRykbTz2Jh5Tt46HMnx4Z';
    public static final String test_JanRainSettingPatchEndpoint = Label.test_JanRainSettingPatchEndpoint;
    public static final String test_JanRainSettingAccessTokenEndPoint = 'https://philips.eval.janraincapture.com/oauth/register_native_traditional';   
        
        
    public static final String test_PersonAccountRT ='Person Account';
    public static final String test_BillingCountryCode = 'US';
    public static final String test_TypeOfQ1 ='Current Product Test';
    public static final String test_TypeOfQ2 ='Platform Specific';
    public static final String test_TypeOfQ3 ='Others';
    
    public static final String test_CaseObjectName = 'Case';
    public static final String test_CaseTypePicklist = 'Type';
    public static final String test_SelectedSubject = 'Test_Subject';
    public static final String test_SelectedComment = 'Test_Comment';
    public static final String test_SelectedSalutation = 'Mr';   
    
    public static final String test_EmailAddress = 'username@philips.com'; 
     public static final String test_EmailAddress1 = 'username%40philips.com'; 
    public static final String test_strCode = '1234';
     public static final String test_UUID= '123545';
     
      /**
    * @Description : This method creates Account(parent) record.
    * @param       : Account(apex)
    * @return      : Account records.
    **/
    public static List<Account> getAccountRecordList() {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        List<Account> lstAcc1 = new List<Account>();
                for (integer i = 0; i < 5; i++)
                    {
                        Account acc = new account();
                        acc.RecordTypeId = accRec.Id;
                        acc.FirstName = 'Test' ;
                        acc.LastName = 'Account';
                        acc.Phone = '903443454'+i;
                        acc.PersonOtherPhone ='903443454'+i;
                        acc.Phone_Type__pc = 'Other Work';
                        acc.Allergies__pc = 'Acetaminophen';
                        acc.Medical_Conditions_A_L__pc = 'Amputee';
                        acc.Medical_Conditions_M_Z__pc = 'Neuropathy';
                        acc.PersonBirthdate = date.newinstance(2013, 1, 1);
                        lstAcc1.add(acc);

                    }
                return lstAcc1 ;
    }
    public static Group createPublicGroup() {
       Group gp = new Group(Name = 'United States Public Group');
       try{
            insert gp;   
       }
       Catch(DmlException e){system.debug('Exception occurs :-' + e);} 
       return gp;    
    }
    public static void addUserToGroup(Group gp1, User usrObj) {
      Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
      User userObj = B2C_UtilityClass.createUserRecord2(profileId);
        System.runAs(userObj){
       GroupMember gpm = new GroupMember();
        gpm.GroupId = gp1.Id;
        gpm.UserOrGroupId = usrObj.Id;
        try{
            insert gpm;   
       }
      Catch(DmlException e){system.debug('Exception occurs :-' + e);}  
      }
    }
    
   //Added test setup method for ptroverview controller @Rahul Sharma
    public static List<Product_Test__c> createProductTestRecordsTest(List<Product2> prdList) {
        List<Product_Test__c> ptList=new  List<Product_Test__c>();
            for(integer i=0;i<10;i++){ 
                Product_Test__c proTestObj = new Product_Test__c();
                proTestObj.Name = 'Product Test'+i;
                proTestObj.Product__c = prdList[0].Id;
                proTestObj.Product2__c = prdList[1].Id;
                proTestObj.Product3__c = prdList[2].Id;
                proTestObj.Product4__c = prdList[3].Id;
                proTestObj.Product5__c = prdList[4].Id;
                proTestObj.Test_Description__c = 'Test Description'+i;
                proTestObj.Test_Start_Date__c = system.today();
                proTestObj.Test_End_Date__c= system.today();  
                proTestObj.Status__c='Draft'; 
                proTestObj.Send_Vouchers_to_Rejected_Users__c = true;
                proTestObj.Hybris_Enabled__c = true;
                
                proTestObj.Hybris_Discount__c = 1;
                proTestObj.Locale__c = prdList[0].LocaleId__c; //added by mukul
                // proTestObj.Locale__r.Hybris_Enabled__c = true;
                
                
                // proTestObj.Product_Review_links_for_retailers__c = 'amazon.com';
                proTestObj.Product_Review_link_for_online_shop__c = 'amazon.com';
                
                proTestObj.Product_Review_links_for_retailers__c = 'amazon.com';
                proTestObj.Product_Review_links_for_retailers_2__c = 'amazon.com';
                proTestObj.Product_Review_links_for_retailers_3__c = 'amazon.com';
                proTestObj.Product_Review_links_for_retailers_4__c = 'amazon.com';
                proTestObj.Product_Imge_URL__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';  
                proTestObj.Product_Image_URL_1__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';  
                proTestObj.Product_Image_URL_2__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';  
                proTestObj.Product_Image_URL_3__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';  
                proTestObj.Product_Image_URL_4__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';  
                proTestObj.Publication_Start_Date__c = system.today();
                proTestObj.Publication_End_Date__c = system.today()+2;
                proTestObj.Enlistment_Question_1__c='Question'+i;
                proTestObj.Enlistment_Question_2__c='Question'+i;
                proTestObj.Enlistment_Question_3__c='Question'+i;
                proTestObj.Enlistment_Question_4__c='Question'+i;
                proTestObj.Enlistment_Question_5__c='Question'+i;    
                proTestObj.Unknwon_PDLM_Product_CTN_1__c = 'ProductCTN';
                proTestObj.Unknwon_PDLM_Product_CTN_2__c = 'ProductCTN';
                proTestObj.Unknwon_PDLM_Product_CTN_3__c = 'ProductCTN';
                proTestObj.Unknwon_PDLM_Product_CTN_4__c = 'ProductCTN';
                proTestObj.Product2__c = prdList[1].Id;
                proTestObj.Product3__c = prdList[2].Id;
                proTestObj.Product4__c = prdList[3].Id;
                proTestObj.Product5__c = prdList[4].Id;
                ptList.add(proTestObj);
                
            }
        try{
            insert ptList;
            }
       Catch(Exception e){ System.debug('An error occurs'+ e.getMessage()); }
        return ptList;
    }
    
    public static void createVoucherRecordsTest(List<Product_Test__c> ptList) {
    
        list<PTP_Voucher__c> vList = new list<PTP_Voucher__c>();
            for(Product_Test__c pt : ptList){
                 PTP_Voucher__c ptpVoucher = new PTP_Voucher__c ();
            ptpVoucher.Product_Test__c= pt.id;
            ptpVoucher.PTP_Voucher_Code__c='testVoucher';
            ptpVoucher.Voucher_For__c = 'Rejected';
                vList.add(ptpVoucher);
            } 
            if(vList.size() > 0){
              insert vList;  
            }
    }
    
    public static Product_Test_Registration__c createPTRRecordsTest(String acc, String pt, Locale__c localeObj, String stat) { 
        
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
            ptReg.Person_Account__c=acc;
            ptReg.Product_Test__c=pt;
            ptReg.Locale__c='en_US';
            ptReg.Status__c=stat;
            ptReg.Locale1__c=localeObj.Id;
            Insert ptReg; 
            
            return ptReg;
    }
    
    public static void createVoucherRecordsTest1() {
            PTP_Voucher__c voucher = new PTP_Voucher__c();
            voucher.Voucher_Used__c = true;
            voucher.Voucher_For__c = 'Approved';
            insert voucher;
    }
    
    public static void offerlinkSetting() {
        B2C_PTP_OfferLinkRegistration__c setting = new B2C_PTP_OfferLinkRegistration__c();
        setting.Name = 'B2C_PTP_OfferLinkSetting';
        setting.B2C_PTP_OfferBearer_Client_id__c = 'mobile_android';
        setting.B2C_PTP_OfferBearer_Client_secret__c = 'secret';
        setting.B2C_PTP_CountryExtension__c = '_Pub';
        setting.B2C_PTP_OfferClient_id__c = 'ptz7d2rvc3a3drzba9am2859acb8euq7';
        setting.B2C_PTP_OfferClient_secret__c = '7av7v25kym4f7jg9r6wumshrmu7pvk7q';
        setting.B2C_PTP_OfferEndPointAccess__c = 'https://philips.eval.janraincapture.com/oauth/token?redirect_uri=';
        setting.B2C_PTP_OfferEndPointAuth__c = 'https://philips.eval.janraincapture.com/access/getAuthorizationCode?redirect_uri=';
        setting.B2C_PTP_Offerhostport__c = 'acc.pil.occ.shop.philips.com';
        setting.B2C_PTP_Offersite__c = 'US_Pub';
        setting.B2C_PTP_Offerwebroot__c = 'authorizationserver';
        setting.B2C_PTP_Stockwebroot__c = 'pilcommercewebservices';
        setting.B2C_PTP_UUID__c = '4efcd096-eab4-4d99-b881-11e946b1960f ';
        
        insert setting;
    }
    
    public static void localeTest(String locId) {
        Locale__c locHyb =  new Locale__c ();
        locHyb.id =  locId;
        locHyb.Hybris_Enabled__c =true;
        update locHyb;
    }
    
    public static List<Product_Test__c> createProductTestRecordsTest1(List<Product2> listProducts) {
        List<Product_Test__c> listProductTest = new List<Product_Test__c>();
            
            RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' limit 1];
            for(Integer i=0; i<listProducts.size(); i++){
                Product_Test__c proTestObj = new Product_Test__c();
                proTestObj.Name = 'Product Test'+i;
                proTestObj.RecordTypeId = PtestRec.Id;
                proTestObj.Product__c = listProducts[i].Id;
                proTestObj.Locale__c = listProducts[i].LocaleId__c;
                proTestObj.Test_Description__c = 'Test Description'+i;
                proTestObj.Test_Start_Date__c = system.today();
                proTestObj.Test_End_Date__c= system.today();
                proTestObj.Status__c='Draft';
                proTestObj.Product_Country__c = 'US';
                proTestObj.Unknwon_PDLM_Product_CTN__c = '1';
                proTestObj.Unknwon_PDLM_Product_CTN_1__c = '1';
              //  proTestObj.Unknwon_PDLM_Product_CTN_2__c = '3';
               // proTestObj.Unknwon_PDLM_Product_CTN_3__c = '4';
                proTestObj.Unknwon_PDLM_Product_CTN_4__c = '2';
                proTestObj.Product_Imge_URL__c ='http://3.imimg.com/data3/LY/BC/MY-2059415/philips-1100-watts-dry-iron-box-gc138-500x500.jpg';
                proTestObj.Product_Image_URL_1__c ='http://3.imimg.com/data3/LY/BC/MY-2059415/philips-1100-watts-dry-iron-box-gc138-500x500.jpg';
                proTestObj.Product_Image_URL_2__c ='http://3.imimg.com/data3/LY/BC/MY-2059415/philips-1100-watts-dry-iron-box-gc138-500x500.jpg';
                proTestObj.Product_Image_URL_3__c ='http://3.imimg.com/data3/LY/BC/MY-2059415/philips-1100-watts-dry-iron-box-gc138-500x500.jpg';
                proTestObj.Product_Image_URL_4__c ='http://3.imimg.com/data3/LY/BC/MY-2059415/philips-1100-watts-dry-iron-box-gc138-500x500.jpg';
                 
                listProductTest.add(proTestObj);
                
            }
        try{
            insert listProductTest;
            }
       Catch(Exception e){ System.debug('An error occurs'+ e.getMessage()); }
        return listProductTest;
    }
    
    public static List<Product_Test_Registration__c> createProductTestRegRecordsReview(List<Account>lstAcc1,List<Product_Test__c> prodTestList) { 
        
         List<Product_Test_Registration__c> prodTestRegList=new  List<Product_Test_Registration__c>();
         for(integer i=0;i<10;i++){
             Product_Test_Registration__c pt=new Product_Test_Registration__c();
             pt.Person_Account__c=lstAcc1[0].Id;
             pt.Product_Test__c=prodTestList[0].Id;
             pt.Enlistment_Answer_1__c='Ans'+i;
             pt.Review_1__c='Review 1';
             pt.Review_3__c='Review 3';
             pt.Review_4__c='Review 4';
             pt.Enlistment_Answer_2__c='Ans'+i;
             pt.Enlistment_Answer_3__c='Ans'+i;
             pt.Enlistment_Answer_4__c='Ans'+i;
             pt.Enlistment_Answer_5__c='Ans'+i;
             pt.Status__c='Review';
             pt.Blacklisted__c=false; 
             pt.Locale__c = 'en_US'; //Added by hemant
             pt.Locale1__c=prodTestList[0].Locale__c;//added by Mukul
             prodTestRegList.add(pt);
         }
           try{
            insert prodTestRegList;
           }
           Catch(DmlException e){system.debug('Exception Occurs :-' + e);}      
           return prodTestRegList;
    }

    public static List<Product_Test_Registration__c> createProductTestRegRecordsReview1(List<Account>lstAcc1,List<Product_Test__c> prodTestList) { 
        
         List<Product_Test_Registration__c> prodTestRegList=new  List<Product_Test_Registration__c>();
         for(integer i=0;i<10;i++){
             system.debug('lstaccountptr is--->'+prodTestList[0].Id);
             Product_Test_Registration__c pt=new Product_Test_Registration__c();
             pt.Person_Account__c=lstAcc1[0].Id;
             pt.Product_Test__c=prodTestList[0].Id;
             pt.Enlistment_Answer_1__c='Ans'+i;
             pt.Review_2__c='Review 1';
             pt.Review_5__c='Review 3';
             pt.Review_6__c='Review 6';
             pt.Review_7__c='Review 7';
             pt.Review_8__c='Review 8';
             pt.Review_9__c='Review 9';
             pt.Review_10__c='Review 10';
             pt.Enlistment_Answer_2__c='Ans'+i;
             pt.Enlistment_Answer_3__c='Ans'+i;
             pt.Enlistment_Answer_4__c='Ans'+i;
             pt.Enlistment_Answer_5__c='Ans'+i;
             pt.Status__c='Review';
             pt.Blacklisted__c=false; 
             pt.Locale__c = 'en_US'; //Added by hemant
             pt.Locale1__c=prodTestList[0].Locale__c;//added by Mukul
             prodTestRegList.add(pt);
         }
           try{
            insert prodTestRegList;
           }
           Catch(DmlException e){system.debug('Exception Occurs :-' + e);}      
           return prodTestRegList;
    }
     public static List<Product_Test_Registration__c> createProductTestRegRecordsReview2(List<Account>lstAcc1,List<Product_Test__c> prodTestList) { 
        
         List<Product_Test_Registration__c> prodTestRegList=new  List<Product_Test_Registration__c>();
         for(integer i=0;i<3;i++){
             Product_Test_Registration__c pt=new Product_Test_Registration__c();
             pt.Person_Account__c=lstAcc1[i].Id;
             pt.Product_Test__c=prodTestList[i].Id;
             pt.Enlistment_Answer_1__c='Ans'+i;
             pt.Philips_Review_Submitted__c=false;
             pt.Enlistment_Answer_2__c='Ans'+i;
             pt.Enlistment_Answer_3__c='Ans'+i;
             pt.Enlistment_Answer_4__c='Ans'+i;
             pt.Enlistment_Answer_5__c='Ans'+i;
             pt.Status__c='Review';
             pt.Blacklisted__c=false; 
             pt.Locale__c = 'en_US'; //Added by hemant
             pt.Locale1__c=prodTestList[0].Locale__c;//added by Mukul
             prodTestRegList.add(pt);
         }
          for(integer i=3;i<6;i++){
             Product_Test_Registration__c pt=new Product_Test_Registration__c();
             pt.Person_Account__c=lstAcc1[i].Id;
             pt.Product_Test__c=prodTestList[i].Id;
             pt.Enlistment_Answer_1__c='Ans'+i;
             pt.Philips_Review_Submitted__c=false;
             pt.Enlistment_Answer_2__c='Ans'+i;
             pt.Enlistment_Answer_3__c='Ans'+i;
             pt.Enlistment_Answer_4__c='Ans'+i;
             pt.Enlistment_Answer_5__c='Ans'+i;
             pt.Status__c='Closed';
             pt.Blacklisted__c=false; 
             pt.Locale__c = 'en_US'; //Added by hemant
             pt.Locale1__c=prodTestList[0].Locale__c;//added by Mukul
             prodTestRegList.add(pt);
         }
          for(integer i=6;i<10;i++){
             Product_Test_Registration__c pt=new Product_Test_Registration__c();
             pt.Person_Account__c=lstAcc1[i].Id;
             pt.Product_Test__c=prodTestList[i].Id;
             pt.Enlistment_Answer_1__c='Ans'+i;
             pt.Philips_Review_Submitted__c=false;
             pt.Enlistment_Answer_2__c='Ans'+i;
             pt.Enlistment_Answer_3__c='Ans'+i;
             pt.Enlistment_Answer_4__c='Ans'+i;
             pt.Enlistment_Answer_5__c='Ans'+i;
             pt.Status__c='Return Product';
             pt.Blacklisted__c=false; 
             pt.Locale__c = 'en_US'; //Added by hemant
             pt.Locale1__c=prodTestList[0].Locale__c;//added by Mukul
             prodTestRegList.add(pt);
         }
           try{
            insert prodTestRegList;
           }
           Catch(DmlException e){system.debug('Exception Occurs :-' + e);}      
           return prodTestRegList;
    }
    
       public static List<MetadataService.Translations> getTranslationMeta()
    {
                MetadataService.CustomLabelTranslation[] ctList = new List<MetadataService.CustomLabelTranslation>();
                MetadataService.CustomLabelTranslation ct = new  MetadataService.CustomLabelTranslation();
                ct.label='pK 3RD DANISH';
                ct.name='B2C_PTP_3rdParty';
              
                MetadataService.CustomLabelTranslation ct1 = new  MetadataService.CustomLabelTranslation();
                ct1.label='pK 3RD DANISH2';
                ct1.name='B2C_PTP_404_Page_Not_Found';
                  
                MetadataService.CustomLabelTranslation ct2 = new  MetadataService.CustomLabelTranslation();
                ct2.label='';
                ct2.name='TestLabel1';
                                 
                ctList.add(ct);
                ctList.add(ct1);
                ctList.add(ct2);

                
                MetadataService.Translations[] tList= new List<MetadataService.Translations>();
                MetadataService.Translations t= new  MetadataService.Translations();
                t.customLabels =ctList;
                tList.add(t);
                

                MetadataService.ReadTranslationsResult rest= new MetadataService.ReadTranslationsResult(); 
                rest.records= tList;
                
                return tList;
    }

     public static String getupdateLabels()
     {
         
          B2B2C_TranslationController.CustomLabelWrap cw = new B2B2C_TranslationController.CustomLabelWrap();
             
         cw.size=3;
         cw.totalSize=3;
         cw.done=true;
         cw.nextRecordsUrl=null;   
         cw.queryLocator=null; 
         cw.entityTypeName='ExternalString'; 

         
         cw.records=null;
         
         return JSON.serialize(cw);
     }

    public static List<B2B2C_TranslationController.records> getrecords()
    {
               List<B2B2C_TranslationController.records> rList = new  List<B2B2C_TranslationController.records>();
        list<String> recordList = new list<String>(System.Label.B2C_record_Ids.split(';'));
        
        B2B2C_TranslationController.records r = new  B2B2C_TranslationController.records();
        r.Category='PTP Non-Technical'; 
        r.Id=recordList[0];
        r.MasterLabel='B2C_PTP_3rdParty';
        r.Name='B2C_PTP_3rdParty';
        r.Value='3rd party fulfillment parties. We have to share your personal data with the fulfillment parties to ensure that the product is delivered to the right address for testing.';
        
         B2B2C_TranslationController.records r1 = new  B2B2C_TranslationController.records();
        r1.Category='PTP Non-Technical'; 
        r1.Id=recordList[1];
        r1.MasterLabel='B2C_PTP_404_Page_Not_Found';
        r1.Name='B2C_PTP_404_Page_Not_Found';
        r1.Value='404 - Page not found';
        
         B2B2C_TranslationController.records r2 = new  B2B2C_TranslationController.records();
        r2.Category='PTP Non-Technical'; 
        r2.Id=recordList[2];
        r2.MasterLabel='TestLabel1';
        r2.Name='TestLabel1';
        r2.Value='Ok Lets Check1';
        
        rList.add(r);
        rList.add(r1);
        rList.add(r2);
        
return rList;       
    }
}