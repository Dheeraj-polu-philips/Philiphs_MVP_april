@isTest
public class B2C_PTP_AkamaiRegistrationTestClass {
    
    public static String id = 'testId';
    public static String firstName = 'Thomas Jones-Drew';    
    public static String lastName = 'Thomas';
    public static String email = 'test@test.com';
    public static String loc = 'en-US';
    public static String sub ='1-2345';
   
       @testSetup
   static void methodSetup() {
    
 Locale__c localeObj = new Locale__c();
        localeObj.Name = 'en_US';
        localeObj.Loacle_ID__c = 'en_US';
        localeObj.PTP_Public_Group_Name__c = 'United States Public Group';
        localeObj.Country_Code__c='US';
        localeObj.PTP_Enabled__c = true;
        localeObj.Translated_Country__c='United States';
        localeObj.Language_Name__c='English';
        localeObj.Translated_Language__c ='English';
        localeObj.Region__c='North America';
       localeObj.SFDC_Language_Id__c='en_US';
       
        Locale__c localeObj1 = new Locale__c();
        localeObj1.Name = 'en_SA';
        localeObj1.Loacle_ID__c = 'en_SA';
        localeObj1.PTP_Public_Group_Name__c = 'United States Public Group';
        localeObj1.Country_Code__c='SA';
        localeObj1.PTP_Enabled__c = true;
        localeObj1.Translated_Country__c='United States';
        localeObj1.Language_Name__c='English';
        localeObj1.Translated_Language__c ='English';
        localeObj1.Region__c='North America';
        localeObj1.SFDC_Language_Id__c='en_SA';
       
       Locale__c localeObj2 = new Locale__c();
        localeObj2.Name = 'es_CL';
        localeObj2.Loacle_ID__c = 'es_CL';
        localeObj2.PTP_Public_Group_Name__c = 'United States Public Group';
        localeObj2.Country_Code__c='CL';
        localeObj2.PTP_Enabled__c = true;
        localeObj2.Translated_Country__c='United States';
        localeObj2.Language_Name__c='English';
        localeObj2.Translated_Language__c ='English';
        localeObj2.Region__c='North America';
        localeObj2.SFDC_Language_Id__c='es_CL';
       
        Locale__c localeObj3 = new Locale__c();
        localeObj3.Name = 'ar_RW';
        localeObj3.Loacle_ID__c = 'ar_RW';
        localeObj3.PTP_Public_Group_Name__c = 'United States Public Group';
        localeObj3.Country_Code__c='RW';
        localeObj3.PTP_Enabled__c = true;
        localeObj3.Translated_Country__c='United States';
        localeObj3.Language_Name__c='English';
        localeObj3.Translated_Language__c ='English';
        localeObj3.Region__c='North America';
        localeObj3.SFDC_Language_Id__c='ar_SA';
       
        Locale__c localeObj4 = new Locale__c();
        localeObj4.Name = 'en_AE';
        localeObj4.Loacle_ID__c = 'en_AE';
        localeObj4.PTP_Public_Group_Name__c = 'United States Public Group';
        localeObj4.Country_Code__c='AE';
        localeObj4.PTP_Enabled__c = true;
        localeObj4.Translated_Country__c='United States';
        localeObj4.Language_Name__c='English';
        localeObj4.Translated_Language__c ='English';
        localeObj4.Region__c='North America';
        localeObj4.SFDC_Language_Id__c='cy';
       
        Locale__c localeObj5 = new Locale__c();
        localeObj5.Name = 'id_ID';
        localeObj5.Loacle_ID__c = 'id_ID';
        localeObj5.PTP_Public_Group_Name__c = 'United States Public Group';
        localeObj5.Country_Code__c='ID';
        localeObj5.PTP_Enabled__c = true;
        localeObj5.Translated_Country__c='United States';
        localeObj5.Language_Name__c='English';
        localeObj5.Translated_Language__c ='English';
        localeObj5.Region__c='North America';
        localeObj5.SFDC_Language_Id__c='in';
       
        Locale__c localeObj6 = new Locale__c();
        localeObj6.Name = 'en_EG';
        localeObj6.Loacle_ID__c = 'en_EG';
        localeObj6.PTP_Public_Group_Name__c = 'United States Public Group';
        localeObj6.Country_Code__c='EG';
        localeObj6.PTP_Enabled__c = true;
        localeObj6.Translated_Country__c='United States';
        localeObj6.Language_Name__c='English';
        localeObj6.Translated_Language__c ='English';
        localeObj6.Region__c='North America';
        localeObj6.SFDC_Language_Id__c='xh'; 
       
        Locale__c localeObj7 = new Locale__c();
        localeObj7.Name = 'en_KE';
        localeObj7.Loacle_ID__c = 'en_KE';
        localeObj7.PTP_Public_Group_Name__c = 'United States Public Group';
        localeObj7.Country_Code__c='KE';
        localeObj7.PTP_Enabled__c = true;
        localeObj7.Translated_Country__c='United States';
        localeObj7.Language_Name__c='English';
        localeObj7.Translated_Language__c ='English';
        localeObj7.Region__c='North America';
        localeObj7.SFDC_Language_Id__c='en_US';
       
        List<Locale__c> lLoca = new List<Locale__c>();
       lLoca.add(localeObj);
       lLoca.add(localeObj1);
       lLoca.add(localeObj2);
       lLoca.add(localeObj3);
       lLoca.add(localeObj4);
       lLoca.add(localeObj5);
       lLoca.add(localeObj6);
       lLoca.add(localeObj7);
        try{
            insert lLoca; 
            }
        Catch(DmlException e){
        System.debug('An error occurs :-'+ e.getMessage());
         }   
    }
 
    
    /**
     * Simple scenario to create a Community user
     **/ 
    testmethod public static void testCreateUserus() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
             data.attributeMap.put('sub','1234526');
        Account acc = new Account();
        
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

       // Insert account as current user

        System.runAs (thisUser) {
          acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234526';
            acc.personemail=email;
            acc.Locale__c='en_US';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
            
            ID cId=[select id from Contact where AccountId =:acc.Id].Id;
            System.debug('#######ID'+cID);
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
            System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    /**
     * Simple direct test of the UpdateUser method.  Create the user first 
     * and then attempt to update some properties.
     **/ 
    testMethod public static void testUpdateUserus() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
        Auth.UserData data = createUser();
       data.attributeMap.put('sub','1234523-121');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234523-121';
            acc.Locale__c='en_US';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            validate(theUpdatedUser,data);
        }        
    }
    
    /**
     * Helper method to Validate the the User we've created
     * 
     * @param theUser - the User that we created
     * @param data - the original AuthData supplied by Instagram
     **/ 
    private static void validate(User theUser, Auth.UserData data) {
        System.Assert(theUser!=null,'User must not be null');
        System.AssertEquals(theUser.email,data.email,'Email address must be the same');
        System.AssertEquals(theUser.FirstName,data.FirstName,'First name must match');
        System.AssertEquals(theUser.LastName,data.LastName,'Last name must match');
        
    }

    
    /**
     * Helper method to instantiate the handler UserData
     **/ 
    private static Auth.UserData createUser() {
        Map<String, String> attributeMap = new Map<String,String>();
        attributeMap.put('email', email);        
        attributeMap.put('loc', loc);
        attributeMap.put('sub',sub);
     attributeMap.put('consent email marketing opted in','true');
        String locale = 'en_US';
        return new Auth.UserData( id,
            firstName,
            lastName,
            null, // fullname
            email, //email
            null, // link
            null, // userName
            locale,
            'UDI_Login_en_US', // provider
            '', // siteLoginUrl
            attributeMap);       
    }
    private static Auth.UserData createUser1() {
        Map<String, String> attributeMap = new Map<String,String>();
        attributeMap.put('email', email);        
        attributeMap.put('loc', loc);
        attributeMap.put('sub',sub);
     attributeMap.put('consent email marketing opted in','true');
        String locale = 'en_US';
        return new Auth.UserData( id,
            null,
            null,
            null, // fullname
            email, //email
            null, // link
            null, // userName
            locale,
            'UDI_Login_en_US', // provider
            '', // siteLoginUrl
            attributeMap);       
    }
    
    
    testmethod public static void testCreateUseren_KE() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
        data.provider='UDI_Login_en_KE';
             data.attributeMap.put('sub','1234522');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

       // Insert account as current user

        System.runAs (thisUser) {
          acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234522';
            acc.personemail=email;
            acc.Locale__c='en_KE';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
            
            ID cId=[select id from Contact where AccountId =:acc.Id].Id;
            System.debug('#######ID'+cID);
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
            System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
        testMethod public static void testUpdateUseren_KE() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
        Auth.UserData data = createUser();
     data.provider='UDI_Login_en_KE';
         data.attributeMap.put('sub','1234521-125');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234521-125';
            acc.Locale__c='en_KE';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            validate(theUpdatedUser,data);
        }   
  }
    
    testmethod public static void testCreateUseren_EG() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_en_EG';
         data.attributeMap.put('sub','1234520');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

       // Insert account as current user

        System.runAs (thisUser) {
          acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234520';
            acc.personemail=email;
            acc.Locale__c='en_EG';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
            
            ID cId=[select id from Contact where AccountId =:acc.Id].Id;
            System.debug('#######ID'+cID);
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
            System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    /**
     * Simple direct test of the UpdateUser method.  Create the user first 
     * and then attempt to update some properties.
     **/ 
    testMethod public static void testUpdateUseren_EG() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
        Auth.UserData data = createUser();
     data.provider='UDI_Login_en_EG';
         data.attributeMap.put('sub','1234519-126');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234519-126';
            acc.Locale__c='en_EG';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            validate(theUpdatedUser,data);
        }   
  }  
    
    testmethod public static void testCreateUserid_ID() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_id_ID';
         data.attributeMap.put('sub','1234518');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

       // Insert account as current user

        System.runAs (thisUser) {
          acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234518';
            acc.personemail=email;
            acc.Locale__c='id_ID';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
            
            ID cId=[select id from Contact where AccountId =:acc.Id].Id;
            System.debug('#######ID'+cID);
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
            System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }

    testMethod public static void testUpdateUserid_ID() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
        Auth.UserData data = createUser();
     data.provider='UDI_Login_id_ID';
         data.attributeMap.put('sub','1234517-122');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234517-122';
            acc.Locale__c='id_ID';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            validate(theUpdatedUser,data);
        }   
  }  
    
    testmethod public static void testCreateUseren_AE() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_en_AE';
         data.attributeMap.put('sub','1234516');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

       // Insert account as current user

        System.runAs (thisUser) {
          acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234516';
            acc.personemail=email;
            acc.Locale__c='en_AE';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
            
            ID cId=[select id from Contact where AccountId =:acc.Id].Id;
            System.debug('#######ID'+cID);
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
            System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }

    testMethod public static void testUpdateUseren_AE() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
        Auth.UserData data = createUser();
     data.provider='UDI_Login_en_AE';
         data.attributeMap.put('sub','1234515-127');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234515-127';
            acc.Locale__c='en_AE';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            validate(theUpdatedUser,data);
        }   
  }
      testmethod public static void testCreateUserar_RW() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
             data.attributeMap.put('sub','1234514');
    data.provider='UDI_Login_ar_RW';
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

       // Insert account as current user

        System.runAs (thisUser) {
          acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234514';
            acc.personemail=email;
            acc.Locale__c='ar_RW';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
            
            ID cId=[select id from Contact where AccountId =:acc.Id].Id;
            System.debug('#######ID'+cID);
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
            System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }

    testMethod public static void testUpdateUserar_RW() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
        Auth.UserData data = createUser();
             data.attributeMap.put('sub','1234513-128');
     data.provider='UDI_Login_ar_RW';
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234513-128';
            acc.Locale__c='ar_RW';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            validate(theUpdatedUser,data);
        }   
  }  
    
        testmethod public static void testCreateUseres_CL() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_es_CL';
         data.attributeMap.put('sub','1234512');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

       // Insert account as current user

        System.runAs (thisUser) {
          acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234512';
            acc.personemail=email;
            acc.Locale__c='es_CL';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
            
            ID cId=[select id from Contact where AccountId =:acc.Id].Id;
            System.debug('#######ID'+cID);
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
            System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }

    testMethod public static void testUpdateUseres_CL() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
        Auth.UserData data = createUser();
     data.provider='UDI_Login_es_CL';
     data.attributeMap.put('sub','1234511-123');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234511-123';
            acc.Locale__c='es_CL';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            validate(theUpdatedUser,data);
        }   
  }
    
        testmethod public static void testCreateUseren_SA() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_en_SA';
         data.attributeMap.put('sub','1234528-124');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

       // Insert account as current user

        System.runAs (thisUser) {
          acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234528-124';
            acc.personemail=email;
            acc.Locale__c='en_SA';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
            
            ID cId=[select id from Contact where AccountId =:acc.Id].Id;
            System.debug('#######ID'+cID);
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
            System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }

    testMethod public static void testUpdateUseren_SA() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
        Auth.UserData data = createUser();
     data.provider='UDI_Login_en_SA';
         data.attributeMap.put('sub','1234527');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234527';
            acc.Locale__c='en_SA';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            validate(theUpdatedUser,data);
        }   
  }
    
   /*   testMethod public static void testUpdateUserempty() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
        Auth.UserData data = createUser();
    data.provider='UDI_Login_en_SA';
        data.FirstName='';
        data.LastName='';
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c=sub;
            acc.Locale__c='en_SA';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            validate(theUpdatedUser,data);
        }   
  } 
    
            testmethod public static void testCreateUserempty() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_en_SA';
        data.FirstName='';
        data.LastName='';
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

       // Insert account as current user

        System.runAs (thisUser) {
          acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c=sub;
            acc.personemail=email;
            acc.Locale__c='en_SA';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
            
            ID cId=[select id from Contact where AccountId =:acc.Id].Id;
            System.debug('#######ID'+cID);
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
            System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }*/
    
     testmethod public static void testCreateUserwithUser() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_en_SA';
         data.attributeMap.put('sub','123458');
        Account acc = new Account();
        User u;
    User cu= new User();
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
         acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='123458';
            acc.personemail=email;
            acc.Locale__c='en_SA';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);

       // Insert account as current user

        System.runAs (thisUser) {
          
            
            ID cId=[select id from contact limit 1].Id;
      
      ID ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Login Profile'].Id;
            
            cu.communityNickname = '12345.'+System.now();
      String alias = firstName + lastName + email;
      cu.alias = alias.substring(0, 2)+String.valueof(Crypto.getRandomInteger()).substring(0, 4);
            cu.FirstName = firstName ;
            cu.username = 'wasshaikh@com1.community';
            cu.LastName = lastName ;
      cu.email=email;
      cu.languagelocalekey='cy';      
            cu.localesidkey='cy_GB'; 
            cu.Locale__c = 'en_SA';   
      cu.emailEncodingKey = 'UTF-8';
            cu.timeZoneSidKey = 'America/Los_Angeles';
            cu.profileId = ProfileId;
            cu.contactId = cId;
            cu.FederationIdentifier='123458';
            cu.IsActive = true;
           
            insert(cu);
          
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
           // System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    testmethod public static void testCreateUserwithUserus() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_en_US';
         data.attributeMap.put('sub','123457');
        Account acc = new Account();
        User u;
    User cu= new User();
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
         acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='123457';
            acc.personemail=email;
            acc.Locale__c='en_US';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);

       // Insert account as current user

        System.runAs (thisUser) {
          
            
            ID cId=[select id from contact limit 1].Id;
      
      ID ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Login Profile'].Id;
            
            cu.communityNickname = '12345.'+System.now();
      String alias = firstName + lastName + email;
      cu.alias = alias.substring(0, 2)+String.valueof(Crypto.getRandomInteger()).substring(0, 4);
            cu.FirstName = firstName ;
            cu.username = 'wasshaikh@com1.community';
            cu.LastName = lastName ;
      cu.email=email;
      cu.languagelocalekey='en_US';      
            cu.localesidkey='en_US'; 
            cu.Locale__c = 'en_US';   
      cu.emailEncodingKey = 'UTF-8';
            cu.timeZoneSidKey = 'America/Los_Angeles';
            cu.profileId = ProfileId;
            cu.contactId = cId;
            cu.FederationIdentifier='123457';
            cu.IsActive = true;
           
            insert(cu);
          
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
           // System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    testmethod public static void testCreateUserwithUseres_CL() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_es_CL';
         data.attributeMap.put('sub','123456');
        Account acc = new Account();
        User u;
    User cu= new User();
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
         acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='123456';
            acc.personemail=email;
            acc.Locale__c='es_CL';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);

       // Insert account as current user

        System.runAs (thisUser) {
          
            
            ID cId=[select id from contact limit 1].Id;
      
      ID ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Login Profile'].Id;
            
            cu.communityNickname = '12345.'+System.now();
      String alias = firstName + lastName + email;
      cu.alias = alias.substring(0, 2)+String.valueof(Crypto.getRandomInteger()).substring(0, 4);
            cu.FirstName = firstName ;
            cu.username = 'wasshaikh@com1.community';
            cu.LastName = lastName ;
      cu.email=email;
      cu.languagelocalekey='es_CL';      
            cu.localesidkey='es_CL'; 
            cu.Locale__c = 'es_CL';   
      cu.emailEncodingKey = 'UTF-8';
            cu.timeZoneSidKey = 'America/Los_Angeles';
            cu.profileId = ProfileId;
            cu.contactId = cId;
            cu.FederationIdentifier='123456';
            cu.IsActive = true;
           
            insert(cu);
          
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
           // System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    testmethod public static void testCreateUserwithUserar_RW() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_ar_RW';
         data.attributeMap.put('sub','123455');
        Account acc = new Account();
        User u;
    User cu= new User();
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
         acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='123455';
            acc.personemail=email;
            acc.Locale__c='ar_RW';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);

       // Insert account as current user

        System.runAs (thisUser) {
          
            
            ID cId=[select id from contact limit 1].Id;
      
      ID ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Login Profile'].Id;
            
            cu.communityNickname = '12345.'+System.now();
      String alias = firstName + lastName + email;
      cu.alias = alias.substring(0, 2)+String.valueof(Crypto.getRandomInteger()).substring(0, 4);
            cu.FirstName = firstName ;
            cu.username = 'wasshaikh@com1.community';
            cu.LastName = lastName ;
      cu.email=email;
      cu.languagelocalekey='ar_SA';      
            cu.localesidkey='ar_SA'; 
            cu.Locale__c = 'ar_RW';   
      cu.emailEncodingKey = 'UTF-8';
            cu.timeZoneSidKey = 'America/Los_Angeles';
            cu.profileId = ProfileId;
            cu.contactId = cId;
            cu.FederationIdentifier='123455';
            cu.IsActive = true;
           
            insert(cu);
          
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
           // System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    testmethod public static void testCreateUserwithUseren_AE() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_en_AE';
         data.attributeMap.put('sub','123454');
        Account acc = new Account();
        User u;
    User cu= new User();
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
         acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='123454';
            acc.personemail=email;
            acc.Locale__c='en_AE';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);

       // Insert account as current user

        System.runAs (thisUser) {
          
            
            ID cId=[select id from contact limit 1].Id;
      
      ID ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Login Profile'].Id;
            
            cu.communityNickname = '12345.'+System.now();
      String alias = firstName + lastName + email;
      cu.alias = alias.substring(0, 2)+String.valueof(Crypto.getRandomInteger()).substring(0, 4);
            cu.FirstName = firstName ;
            cu.username = 'wasshaikh@com1.community';
            cu.LastName = lastName ;
      cu.email=email;
      cu.languagelocalekey='cy';      
            cu.localesidkey='cy_GB'; 
            cu.Locale__c = 'en_AE';   
      cu.emailEncodingKey = 'UTF-8';
            cu.timeZoneSidKey = 'America/Los_Angeles';
            cu.profileId = ProfileId;
            cu.contactId = cId;
            cu.FederationIdentifier='123454';
            cu.IsActive = true;
           
            insert(cu);
          
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
           // System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    testmethod public static void testCreateUserwithUserid_ID() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
             data.attributeMap.put('sub','123453');
    data.provider='UDI_Login_id_ID';
        Account acc = new Account();
        User u;
    User cu= new User();
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
         acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='123453';
            acc.personemail=email;
            acc.Locale__c='id_ID';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);

       // Insert account as current user

        System.runAs (thisUser) {
          
            
            ID cId=[select id from contact limit 1].Id;
      
      ID ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Login Profile'].Id;
            
            cu.communityNickname = '12345.'+System.now();
      String alias = firstName + lastName + email;
      cu.alias = alias.substring(0, 2)+String.valueof(Crypto.getRandomInteger()).substring(0, 4);
            cu.FirstName = firstName ;
            cu.username = 'wasshaikh@com1.community';
            cu.LastName = lastName ;
      cu.email=email;
      cu.languagelocalekey='in';      
            cu.localesidkey='in_ID'; 
            cu.Locale__c = 'id_ID';   
      cu.emailEncodingKey = 'UTF-8';
            cu.timeZoneSidKey = 'America/Los_Angeles';
            cu.profileId = ProfileId;
            cu.contactId = cId;
            cu.FederationIdentifier='123453';
            cu.IsActive = true;
           
            insert(cu);
          
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
           // System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    testmethod public static void testCreateUserwithUseren_EG() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_en_EG';
         data.attributeMap.put('sub','123452');
        Account acc = new Account();
        User u;
    User cu= new User();
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
         acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='123452';
            acc.personemail=email;
            acc.Locale__c='en_EG';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);

       // Insert account as current user

        System.runAs (thisUser) {
          
            
            ID cId=[select id from contact limit 1].Id;
      
      ID ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Login Profile'].Id;
            
            cu.communityNickname = '12345.'+System.now();
      String alias = firstName + lastName + email;
      cu.alias = alias.substring(0, 2)+String.valueof(Crypto.getRandomInteger()).substring(0, 4);
            cu.FirstName = firstName ;
            cu.username = 'wasshaikh@com1.community';
            cu.LastName = lastName ;
      cu.email=email;
      cu.languagelocalekey='en_US';      
            cu.localesidkey='xh_ZA'; 
            cu.Locale__c = 'en_EG';   
      cu.emailEncodingKey = 'UTF-8';
            cu.timeZoneSidKey = 'America/Los_Angeles';
            cu.profileId = ProfileId;
            cu.contactId = cId;
            cu.FederationIdentifier='123452';
            cu.IsActive = true;
           
            insert(cu);
          
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
           // System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    testmethod public static void testCreateUserwithUseren_KE() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data = createUser();
    data.provider='UDI_Login_en_KE';
         data.attributeMap.put('sub','123451');
        Account acc = new Account();
        User u;
    User cu= new User();
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
         acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='123451';
            acc.personemail=email;
            acc.Locale__c='en_KE';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);

       // Insert account as current user

        System.runAs (thisUser) {
          
            
            ID cId=[select id from contact limit 1].Id;
      
      ID ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Login Profile'].Id;
            
            cu.communityNickname = '12345.'+System.now();
      String alias = firstName + lastName + email;
      cu.alias = alias.substring(0, 2)+String.valueof(Crypto.getRandomInteger()).substring(0, 4);
            cu.FirstName = firstName ;
            cu.username = 'wasshaikh@com1.community';
            cu.LastName = lastName ;
      cu.email=email;
      cu.languagelocalekey='en_US';      
            cu.localesidkey='en_KE'; 
            cu.Locale__c = 'en_KE';   
      cu.emailEncodingKey = 'UTF-8';
            cu.timeZoneSidKey = 'America/Los_Angeles';
            cu.profileId = ProfileId;
            cu.contactId = cId;
            cu.FederationIdentifier='123451';
            cu.IsActive = true;
           
            insert(cu);
          
            
            User theUser = handler.createUser(null, data);
            
            validate(theUser,data);
        
            // Additional validations for Community User
           // System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    testMethod public static void testUpdateUserTestSa() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
       // handler.B2C_PTP_LoginDataWrapper wrap = new handler.B2C_PTP_LoginDataWrapper();
       // InvokeUnAuthenticatedFlow flw = new InvokeUnAuthenticatedFlow();
        Auth.UserData data = createUser();
       data.attributeMap.put('sub','1234523-121');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = firstName ;
            acc.LastName = lastName ;
            acc.UUID__c='1234523-121';
            acc.Locale__c='en_SA';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            validate(theUpdatedUser,data);
        }        
    }
    
    testmethod public static void testCreateUserwithUserarElse() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();

        Auth.UserData data =createUser1();
    data.provider='UDI_Login_ar_RW';
         data.attributeMap.put('sub','123455');
        Account acc = new Account();
        User u;
    User cu= new User();
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
         acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = null;
            acc.LastName = 'lstname';
            acc.UUID__c='123455';
            acc.personemail=email;
            acc.Locale__c='ar_RW';
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);

       // Insert account as current user

        System.runAs (thisUser) {
          
            
            ID cId=[select id from contact limit 1].Id;
      
      ID ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Login Profile'].Id;
            
            cu.communityNickname = '12345.'+System.now();
      String alias = firstName + lastName + email;
      cu.alias = alias.substring(0, 2)+String.valueof(Crypto.getRandomInteger()).substring(0, 4);
            cu.FirstName = null;
            cu.username = 'wasshaikh@com1.community';
            cu.LastName = lastName ;
      cu.email=email;
      cu.languagelocalekey='ar_SA';      
            cu.localesidkey='ar_SA'; 
            cu.Locale__c = 'ar_RW';   
      cu.emailEncodingKey = 'UTF-8';
            cu.timeZoneSidKey = 'America/Los_Angeles';
            cu.profileId = ProfileId;
            cu.contactId = cId;
            cu.FederationIdentifier='123455';
            cu.IsActive = true;
           
            insert(cu);
          
            
            User theUser = handler.createUser(null, data);
            
            //validate(theUser,data);
        
            // Additional validations for Community User
           // System.Assert(theUser.ContactId!=null,'Contact must be set for user');
        }


    }
    
    testMethod public static void testUpdateUserus03() {
        B2C_PTP_AkamaiRegistrationHandler handler = new B2C_PTP_AkamaiRegistrationHandler();
        Auth.UserData data = createUser1();
       data.attributeMap.put('sub','1234523-121');
        Account acc = new Account();
        User u;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            acc.FirstName = null ;
            acc.LastName = lastName ;
            acc.UUID__c='1234523-121';
            acc.Locale__c='en_US';
            acc.personemail=email;
            acc.Phone = '9034434543';
            acc.PersonHomePhone = '903443454';
            acc.Retype_Home_Phone__pc = '903443454';
            acc.PersonMobilePhone = '123456789';
            acc.Retype_Mobile_Phone__pc = '123456789';
            acc.PersonOtherPhone = '234567890';
            acc.Phone_Type__pc = 'Other Work';
            acc.Gender__c = 'Female';
            insert(acc);
             
            
            User theUser = handler.createUser(null, data);
            insert theUser;            
            
//            validate(theUser,data);
            //data.firstName='Tom';
            handler.updateUser(theUser.id, null, data);
            
            User theUpdatedUser = [SELECT Id,firstName,Email,LastName 
                                   from User 
                                   Where Id = :theUser.id];
            
            //validate(theUpdatedUser,data);
        }        
    }
}