/**
@Triggername :   B2C_TestDataUtility
@Description :   This class is being used to create test data for test classes
@Author:         Vishal Kashyap
@Last Modified:  05/30/2014
**/

public with sharing class B2C_TestDataUtility {
    
    /**
    @Description: Creates a cases.
    @Param :      Void.
    @Return:      Case.
    **/
    public static Case getCaseRecord() {
        Case caseRecord = new Case(Origin='Phone', status='open',Priority='Medium',Email_Address__c = 'mayank.jain2007@gmail.com',First_Name__c='Mayank',Last_Name__c='Jain');
        return caseRecord ;
    }
    
    /**
    @Description: Creates a cases for janrain data.
    @Param :      Void.
    @Return:      Case.
    **/
    public static Case getCasejanRain() {
        Case caseRecord = new Case(IsJanRain__c = false,Origin='Phone', status='open',Priority='Medium',Email_Address__c = 'TestNull@mail.com',First_Name__c='jack',Last_Name__c='jill',Home_Zip_Postal_Code__c='123456',Home_State_Province__c='Punjab',Home_City__c='Eindhoven',Home_Street_Number__c='12356',Home_Country__c='Netherlands',Language__c='Dutch',Home_Phone__c='1234569870', Middle_Name__c='N');      
        return caseRecord ;
    }
    
    /**
    @Description: Creates a cases for janrain data.
    @Param :      Void.
    @Return:      Case.
    **/
    public static Case getCasejanRain1() {
        Case caseRecord = new Case(IsJanRain__c = false,Origin='Phone',Salutation__c = 'Mr.', status='open',Priority='Medium',Email_Address__c = 'TestNull@mail.com',First_Name__c='sdf',Last_Name__c='jill',Home_Zip_Postal_Code__c='123456',Home_State_Province__c='Punjab',Home_City__c='Eindhoven',Home_Street_Number__c='12356',Home_Country__c='Netherlands',Language__c='Dutch',Home_Phone__c='1234569870', Middle_Name__c='N',Other_Phone__c='123456789',Home_House_Number__c='12345',Opt_In__c=true);      
        return caseRecord ;
    }
    
    /**
    @Description: Creates a product for janrain data.
    @Param :      Void.
    @Return:      product.
    **/
    public static Product2 getProductjanRain(){
        Product2 productRecord = new Product2(Name='58PFL9956H/12',ProductCode='58PFL9956H/12');
        return productRecord ;
    }
    
    /**
    @Description: Creates a list of open cases.
    @Param :      Void.
    @Return:      List of Cases.
    **/
    public static List<Case> getCaseData() {
        List<Case> listOfCase = new List<Case>();
        id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        Integer loopCounter;

        
        for(loopCounter = 0; loopCounter<10; loopCounter++) {
            listOfCase.add(new case(RecordTypeId = caseRecordtypeId, Origin='Phone', Status='Open', Priority='Medium', Email_Address__c = 'mayank.jain2007@gmail.com',Subscriber_Phone__c='23456',HM_Subscriber_First_Name__c='Pooja', HM_Subscriber_Last_Name__c='Rajaput'));
        }
        return listOfCase;
    }
    
    
    
     /**
    @Description: Creates a list of open cases.
    @Param :      Void.
    @Return:      List of Cases.
    @Author:      Shirin
    **/
    public static List<Case> getCaseDataCommLog(Account acc) {
        List<Case> listOfCase = new List<Case>();
        id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Services').getRecordTypeId();
        Integer loopCounter;


        
        for(loopCounter = 0; loopCounter<10; loopCounter++) {
            listOfCase.add(new case(RecordTypeId = caseRecordtypeId, Origin='Internal Department', Status='New', Priority='None',Case_Type__c='Product',Case_Reason__c='Interested in product/service - Key Box',  Case_Domain__c='Medical Alert Service',Accountid=acc.id));
        }
        return listOfCase;
    }
    
         /**
    @Description: Creates a list of open cases.
    @Param :      Void.
    @Return:      List of Cases.
    @Author:      Kunal Mannan
    **/
    public static List<Case> getOpenCaseDataforWO(Account acc) {
        List<Case> listOfCase = new List<Case>();
        id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Services').getRecordTypeId();
        Integer loopCounter;


        
        for(loopCounter = 0; loopCounter<10; loopCounter++) {
            listOfCase.add(new case(RecordTypeId = caseRecordtypeId, Origin='Internal Department', Status='New', Priority='None',Case_Type__c='Feedback/Complaint',Case_Reason__c='Feedback',  Case_Domain__c='Medical Alert Service',Accountid=acc.id));
        }
        return listOfCase;
    }
         /**
    @Description: Creates a list of Work Orders.
    @Param :      Void.
    @Return:      List of Work Orders.
    @Author:      Kunal Mannan
    **/
    /*public static List<SVMXC__Service_Order__c> getOpenWorkOrderData(Case cs,Account acc) {
        List<SVMXC__Service_Order__c> WorkOrderList = new List<SVMXC__Service_Order__c>();
        
        Integer loopCounter;

        for(loopCounter = 0; loopCounter<10; loopCounter++) {
            WorkOrderList.add(new SVMXC__Service_Order__c(SVMXC__Case__c =cs.Id, SVMXC__Order_Status__c='Open',  SVMXC__Company__c =acc.id));
        }
        return WorkOrderList;
    }*/
     /**
    @Description: Creates a list of open cases.
    @Param :      Void.
    @Return:      List of Cases.
    @Author:      Shirin
    **/
    public static List<CaseComment> getCaseCommentDataCommLog(Case cas) {
        List<CaseComment> casCommentList= new List<CaseComment>();
        
        Integer loopCounter;


        
        for(loopCounter = 0; loopCounter<10; loopCounter++) {
            casCommentList.add(new CaseComment(CommentBody= 'Duplicate CommLog',  ParentId=cas.id));
            
    }
     return casCommentList;
     }
    /**
    @Description: Creates a list of open cases.
    @Param :      Void.
    @Return:      Case.
    **/
    public static List<Case> getCaseDataNoMatch() {
        List<Case> listOfCase = new List<Case>();
        Case caseRecord;
        id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
      
        Integer loopCounter;
        for(loopCounter = 0; loopCounter<10; loopCounter++) {
        caseRecord = new Case(Origin='Web', Status='Open', Priority='Medium', Email_Address__c = 'mayank.jain@gmail.com', IsConsumerLifeStyle__c = true);
        caseRecord.recordtypeid = caseRecordtypeId;
        listOfCase.add(caseRecord);
        }
        return listOfCase;
    }
    
        /**
    @Description: Creates a list of open cases.
    @Param :      Void.
    @Return:      Case.
    **/
    public static List<Case> getCaseDataMatch() {
        List<Case> listOfCase = new List<Case>();
        Case caseRecord;
        Id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
  
        Integer loopCounter;
        for(loopCounter = 0; loopCounter<1; loopCounter++) {
        caseRecord = new Case(Origin='Web',Order_Number__c ='123',Model_Number__c='12',Serial_Number__c='1234',Home_Street_Number__c='12',Home_Zip_Postal_Code__c='12',Home_City__c='Pune',Home_State_Province__c='Punab',Home_Country__c='India',Home_Phone__c='1234567890',Other_Phone__c='1234567890',Home_House_Number__c='123',Opt_In__c=true, Status='Open', Priority='Medium', Last_name__c = 'as',Email_Address__c = 'mayank.jain2007@gmail.com', IsConsumerLifeStyle__c = true);
        caseRecord.RecordTypeId = caseRecordtypeId;
        listOfCase.add(caseRecord);
        }
        return listOfCase;
    }
    
     /**
    @Description: Creates a user.
    @Param :      Void.
    @Return:      user.
    **/ 
    public Static User getUserDataForSymptomCode() {
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
           User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
           EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
           LocaleSidKey='en_US',ProfileId = p.Id,
           TimeZoneSidKey='America/Los_Angeles', Username = System.now().millisecond() + 'test2@testorg.com'); //UserName='usertest1@testorg.com12345'
         return u;
    }
    
   
     /**
    @Description: Creates a list of cases. with symptom data
    @Param :      Void.
    @Return:      List of cases.
    **/ 
     public Static List<Case> getCaseDataForSymptomCode() {
      
        Product2 productDetails = new Product2();
        productDetails.Name = 'TestingSkinCare';
        productDetails.Product_Type__c = 'TestType';
        productDetails.Category__c = 'TestCategory';
        productDetails.SubCategory__c = 'TestSubCategory';
        productDetails.Group__c = 'TestGroup';
        productDetails.ProductCode = 'TestCode';
        productDetails.SubCategory_Code__c = 'TestCategory';
        insert productDetails;
         
          Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account personAccount = new Account();
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.FirstName = 'James';
        personAccount.LastName = 'Harrison';
        personAccount.PersonEmail = 'mayank.jain2007@gmail.com';
        personAccount.Phone='1234567890';
        personAccount.AccountNumber='98765';
        personAccount.PersonOtherPostalCode='567';
        personAccount.BillingCountry = 'India';
        personAccount.BillingPostalCode='876';
        personAccount.ShippingPostalCode='345';
        personAccount.PersonOtherCity='Pune';
        personAccount.BillingCity='Mumbai';
        personAccount.ShippingCity ='Nagpur';
        personAccount.PersonOtherStreet='Bandra'; 
        personAccount.BillingStreet = 'Worli';
        personAccount.ShippingStreet='Dadar';
        personAccount.UUID__c='1b9f67c1-9b06-4d55-8e07-3b44937f4d7b';
        personAccount.PersonOtherCountry = 'India';
        personAccount.PersonOtherState = 'Karnataka';
        personAccount.PersonMobilePhone = '1234567890';
        insert personAccount;
         
     list<case> caseList = new list<case>();
        recordType prodRT = [SELECT Id FROM RecordType WHERE sObjectType='Case' AND Name='Products'];
          for(integer i = 0; i < 5; i++)
        {
            case cs = new case();
            cs.RecordTypeId = prodRT.id;
            cs.Subject = 'new case'+i;
            cs.Origin = 'web';
            cs.Status = 'New';
            cs.Case_Domain__c = 'CARE';
            cs.Case_Reason__c = 'Product Issue';
            cs.Case_Type__c = 'Product related';
            cs.AccountId = personAccount.id;
            cs.Product__c = productDetails.id;
            cs.Symptom_code_required__c = true;
            cs.No_Info_Account__c =true;
            cs.Symptom_Code_1__c = 'Nonfunctioning';
            cs.Symptom_Code_2__c ='Testing';
            cs.Symptom_Code_3__c ='Overheating';
            cs.Symptom_Key__c = 'Testing Purpose';
            cs.Additional_Information__c = 'Additional Information';
            cs.Follow_Up_Questions__c ='Questions';
            caseList.add(cs);
            
        }
         return caseList;
     }
    
    
      /**
    @Description: Creates a list of cases.
    @Param :      Void.
    @Return:      List of cases.
    **/ 
     public Static List<Case> getCaseDataForSymptomCode1() {
      
        Product2 productDetails = new Product2();
        productDetails.Name = 'TestingSkinCare';
        productDetails.Product_Type__c = 'TestType';
        productDetails.Category__c = 'TestCategory';
        productDetails.SubCategory__c = 'TestSubCategory';
        productDetails.Group__c = 'TestGroup';
        productDetails.ProductCode = 'TestCode';
        productDetails.SubCategory_Code__c = 'TestCategory';
        insert productDetails;
         
          Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account personAccount = new Account();
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.FirstName = 'James';
        personAccount.LastName = 'Harrison';
        personAccount.PersonEmail = 'mayank.jain2007@gmail.com';
        personAccount.Phone='1234567890';
        personAccount.AccountNumber='98765';
        personAccount.PersonOtherPostalCode='567';
        personAccount.BillingCountry = 'India';
        personAccount.BillingPostalCode='876';
        personAccount.ShippingPostalCode='345';
        personAccount.PersonOtherCity='Pune';
        personAccount.BillingCity='Mumbai';
        personAccount.ShippingCity ='Nagpur';
        personAccount.PersonOtherStreet='Bandra'; 
        personAccount.BillingStreet = 'Worli';
        personAccount.ShippingStreet='Dadar';
        personAccount.UUID__c='1b9f67c1-9b06-4d55-8e07-3b44937f4d7b';
        personAccount.PersonOtherCountry = 'India';
        personAccount.PersonOtherState = 'Karnataka';
        personAccount.PersonMobilePhone = '1234567890';
        insert personAccount;
         
     list<case> caseList = new list<case>();
        recordType prodRT = [SELECT Id FROM RecordType WHERE sObjectType='Case' AND Name='Products'];
          for(integer i = 0; i < 5; i++)
        {
            case cs = new case();
            cs.RecordTypeId = prodRT.id;
            cs.Subject = 'new case'+i;
            cs.Origin = 'web';
            cs.Status = 'New';
            cs.Case_Domain__c = 'CARE';
            cs.Case_Reason__c = 'Product Issue';
            cs.Case_Type__c = 'Product related';
            cs.AccountId = personAccount.id;
            cs.Product__c = productDetails.id;
            cs.Symptom_code_required__c = True;
            cs.No_Info_Account__c =true;
            caseList.add(cs);
            
        }
         return caseList;
     }
    
    
    
     /**
    @Description: Creates a Symptom Codes with deafult values.
    @Param :      Void.
    @Return:      Q_R_Symptom_Coding__c.
    **/
    public Static Q_R_Symptom_Coding__c getSymptomCode1Data() {
    Q_R_Symptom_Coding__c symptomCode = new Q_R_Symptom_Coding__c();
        symptomCode.Name = 'Testing Purpose';
        symptomCode.Language__c = 'en_US';
        symptomCode.Next_Action__c = 'Quality Escalation';
        symptomCode.Requires_Product_Return__c = true;
        symptomCode.Product_Category_Name__c = 'TestCategory';
        symptomCode.Code_1__c = 'Nonfunctioning';
        symptomCode.Code_2__c = 'Testing';
        symptomCode.Code_3__c = 'Overheating';
        symptomCode.Follow_up_Instructions__c = 'test';
        symptomCode.Additional_Information__c = 'Additional Information';
        symptomCode.Follow_up_Instructions__c = 'Questions';
       return symptomCode;
    }
    
       /**
    @Description: Creates a Symptom Codes with null values.
    @Param :      Void.
    @Return:      Q_R_Symptom_Coding__c.
    **/
    public Static Q_R_Symptom_Coding__c getSymptomCode2Data() {

    Q_R_Symptom_Coding__c symptomCode = new Q_R_Symptom_Coding__c();
        symptomCode.Name = 'TestSymptom';
        symptomCode.Language__c = 'en_US';
        symptomCode.Code_1__c = '';
        symptomCode.Code_2__c = 'Test2';
        symptomCode.Code_3__c = '';
        symptomCode.Next_Action__c = 'Quality Escalation';
        symptomCode.Rationale__c = 'set of reasons or a logical basis for a course of action or belief';
        symptomCode.Additional_Information__c = 'Additional Information';
        symptomCode.Product_Category_Name__c = 'TestCategory';
        return symptomCode;
    }
    
    /**
    @Description: Creates a list of accounts.
    @Param :      Void.
    @Return:      List of Accounts.
    **/
    public static List<Account> getPersonAccountData() {
        List<Account> listOfAccount = new List<Account>();
        Integer loopCounter;
        for(loopCounter = 0; loopCounter<100; loopCounter++) {
            listOfAccount.add(new Account(ShippingStreet='Dadar',BillingStreet = 'Worli',PersonOtherStreet='Bandra',ShippingCity ='Nagpur',BillingCity='Mumbai',PersonOtherCity='Pune',ShippingPostalCode='345',BillingPostalCode='876',PersonOtherPostalCode='567',AccountNumber='98765',Phone='123456'+loopCounter,FirstName = 'James',LastName = 'Harrison' ,PersonEmail = 'mayank.jain2007'+loopCounter+'@gmail.com'));
        }
        return listOfAccount ;
    }
    
     /**
    @Description: Creates a list of accounts.
    @Param :      Void.
    @Return:      List of Accounts.
    @author: Yogesh Randive
    **/
    public static Account getPersonAccount1() {
        Account listOfAccount = new Account(ShippingStreet='Dadar',Home_Complex_Facility_Name__pc = 'Stan Warehouse', 
        ShippingCountry='India',ShippingState='Maharashtra',BillingStreet = 'Worli',PersonOtherStreet='Bandra',
        ShippingCity ='Nagpur',BillingCity='Mumbai',PersonOtherCity='Pune',ShippingPostalCode='345',
        BillingPostalCode='876',PersonOtherPostalCode='567',AccountNumber='98765',Phone='123456',FirstName = 'James',
        LastName = 'Harrison' ,PersonEmail = 'mayank.jain2007@gmail.com',PersonMobilePhone='9049104384', 
        PersonOtherCountryCode = 'IN',PersonOtherStateCode = 'MH');
       // Integer loopCounter;
       // for(loopCounter = 0; loopCounter<100; loopCounter++) {
       //     listOfAccount.add(new Account(ShippingStreet='Dadar',ShippingCountry='India',ShippingState='Maharashtra',BillingStreet = 'Worli',PersonOtherStreet='Bandra',ShippingCity ='Nagpur',BillingCity='Mumbai',PersonOtherCity='Pune',ShippingPostalCode='345',BillingPostalCode='876',PersonOtherPostalCode='567',AccountNumber='98765',Phone='123456'+loopCounter,FirstName = 'James',LastName = 'Harrison' ,PersonEmail = 'mayank.jain2007'+loopCounter+'@gmail.com'));
       // }
        return listOfAccount ;
    }
    
     /**
    @Description: Creates a list of accounts.
    @Param :      Void.
    @Return:      List of Accounts.
    @author: Yogesh Randive
    **/
    public static Account getPersonAccount2() {
        Account listOfAccount = new Account(ShippingStreet='Andheri',Home_Complex_Facility_Name__pc = 'Samuel Warehouse', 
        ShippingCountry='India',ShippingState='Maharashtra',BillingStreet = 'Worli',PersonOtherStreet='Bandra',
        ShippingCity ='Nagpur',BillingCity='Mumbai',PersonOtherCity='Mumbai',ShippingPostalCode='345',
        BillingPostalCode='876',PersonOtherPostalCode='411030',AccountNumber='98765',Phone='123456',FirstName = 'Yogesh',
        LastName = 'Randive' ,PersonEmail = 'Yogi123@gmail.com',PersonMobilePhone='9049104384', 
        PersonOtherCountryCode = 'IN',PersonOtherStateCode = 'MH');
        
       // Integer loopCounter;
       // for(loopCounter = 0; loopCounter<100; loopCounter++) {
       //     listOfAccount.add(new Account(ShippingStreet='Dadar',ShippingCountry='India',ShippingState='Maharashtra',BillingStreet = 'Worli',PersonOtherStreet='Bandra',ShippingCity ='Nagpur',BillingCity='Mumbai',PersonOtherCity='Pune',ShippingPostalCode='345',BillingPostalCode='876',PersonOtherPostalCode='567',AccountNumber='98765',Phone='123456'+loopCounter,FirstName = 'James',LastName = 'Harrison' ,PersonEmail = 'mayank.jain2007'+loopCounter+'@gmail.com'));
       // }
        return listOfAccount ;
    }
    
    
    /**
    @Description: Creates a list of Social Post.
    @Param :      Void.
    @Return:      List of Social Post.
    **/
    public static List<SocialPost> getSocialPost(Id caseId) {
        List<SocialPost> listOfSocialPost = new List<SocialPost>();
        Integer loopCounter;
        for(loopCounter = 0; loopCounter<10; loopCounter++) {
            listOfSocialPost.add(new SocialPost(PostUrl='http://twitter.com/nggargneha/statuses/496286779666747392',MediaType='Twitter',
            MediaProvider='TWITTER',SpamRating='NotSpam',
            ExternalPostId='496286779666747392',TopicProfileName='XcellentCare Test Twitter Account',SourceTags='',
            R6TopicId='683704',Name='Post from Abhik Lall',Handle='Abhik Lall',Sentiment='Neutral',
            R6SourceId='4341587253',PostTags='',Headline='TWEET FROM: nggargneha',TopicType='Managed',Content='@XForce13 tweet Reply',
            Recipient='2697749778',Provider='Twitter',MessageType='Direct',ParentId=caseId));
        }
        return listOfSocialPost  ;
    }
    
    /**
    @Description: Creates a User.
    @Param :      Void.
    @Return:      User.
    @Author:      Shirin
    
    **/
    public static User getUser() {
      
        Profile profileRec = [Select id, Name from Profile where Name='Integration Agent'];
        User testUserRecord = new User(LastName = 'User',Username = System.now().millisecond() +'test.user1.philips@philips.com', Email = 'test.user@philips.com',
                            Alias = 'tu1', CommunityNickname= 'tu11234561', TimeZoneSidKey = 'America/Los_Angeles', 
                            LocaleSidKey='en_US',EmailEncodingKey= 'ISO-8859-1', ProfileId = profileRec.id, LanguageLocaleKey = 'en_US');
        return testUserRecord ;
    }
    
    
    
     
    
    /**
    @Description: Creates a Social Post.
    @Param :      Void.
    @Return:      Social Post.
    **/
    public static SocialPost getPostSocial() {
        SocialPost post = new SocialPost(PostUrl='http://twitter.com/nggargneha/statuses/496286779666747392',MediaType='Twitter',
                R6PostId='278733491647',MediaProvider='TWITTER',SpamRating='NotSpam',
                ExternalPostId='496286779666747392',TopicProfileName='XcellentCare Test Twitter Account',SourceTags='',
                R6TopicId='683704',Name='Post from Abhik Lall',Handle='Abhik Lall',Sentiment='Neutral',
                R6SourceId='4341587253',PostTags='',Headline='TWEET FROM: nggargneha',TopicType='Managed',Content='@XForce13 tweet Reply',
                Recipient='2697749778',Provider='Twitter',MessageType='Reply');
                //post.id='0STg0000000EEbN';
       return post ;
    }
    
    /**
    @Description: Creates a Social Post.
    @Param :      Void.
    @Return:      Social Post.
    **/
    public static SocialPost getSocialPost() {
                SocialPost post = new SocialPost(PostUrl='http://twitter.com/nggargneha/statuses/496286779666747392',MediaType='Twitter',
                R6PostId='278733491647',MediaProvider='TWITTER',SpamRating='NotSpam',
                ExternalPostId='496286779666747392',TopicProfileName='XcellentCare Test Twitter Account',SourceTags='',
                R6TopicId='683704',Name='Post from Abhik Lall',Handle='Abhik Lall',Sentiment='Neutral',
                R6SourceId='4341587253',PostTags='',Headline='TWEET FROM: nggargneha',TopicType='Managed',Content='@XForce13 tweet Reply',
                Recipient='2697749778',Provider='Twitter',MessageType='Direct');
                return post ;
    }
    
    /**
    @Description: Creates a Social Post.
    @Param :      Void.
    @Return:      Social Post.
    **/
    public static SocialPost getSocialTwitterPost() {
        SocialPost post = new SocialPost(PostUrl='http://twitter.com/nggargneha/statuses/496286779666747392',MediaType='Twitter',
            R6PostId='278733491647',MediaProvider='TWITTER',SpamRating='NotSpam',
            ExternalPostId='496286779666747392',TopicProfileName='XcellentCare Test Twitter Account',SourceTags='',
            R6TopicId='683704',Name='Post from Abhik Lall',Handle='Abhik Lall',Sentiment='Neutral',
            R6SourceId='4341587253',PostTags='',Headline='TWEET FROM: nggargneha',TopicType='Managed',Content='@XForce13 tweet Reply',
            Recipient='2697749778',Provider='Twitter',MessageType='Reply');
    
        return post ;
    }
    /**
    @Description: Creates a Social Post.
    @Param :      Void.
    @Return:      Social Post.
    **/
    public static SocialPost getSocialFacebookPost() {
        SocialPost post = new SocialPost(PostUrl='http://facebook.com/nggargneha/statuses/496286779666747392',MediaType='Facebook',
                R6PostId='278733491647',MediaProvider='FACEBOOK',SpamRating='NotSpam',
                ExternalPostId='496286779666747392',TopicProfileName='XcellentCare Test Twitter Account',SourceTags='',
                R6TopicId='683704',Name='Post from Abhik Lall',Handle='Abhik Lall',Sentiment='Neutral',
                R6SourceId='4341587253',PostTags='',TopicType='Managed',Content='@XForce13 tweet Reply',
                Recipient='2697749778',Provider='facebook',MessageType='Direct');
         return post ;
     }
    
    /**
    @Description: Creates a Social Persona.
    @Param :      Void.
    @Return:      Social Persona.
    **/
    public static SocialPersona getSocialPersonaFacebook(List<Account> accRecord) {
        SocialPersona persona = new SocialPersona(Name='Test Data',ParentId=accRecord[0].id,MediaType='Facebook',R6SourceId='4341587253',MediaProvider='TWITTER',ProfileType='Person',
                ExternalId='2706258564',ProfileUrl='http://facebook.com/nggargneha', TopicType='Managed', ExternalPictureURL='http://abs.twimg.com/sticky/default_profile_images/default_profile_2_normal.png', RealName='Test Data', Provider='Facebook');
       return persona ;
    }
    
    /**
    @Description: Creates a Social Persona.
    @Param :      Void.
    @Return:      Social Persona.
    **/
    public static SocialPersona getSocialPersona(List<Account> accRecord) {
        SocialPersona persona = new SocialPersona(Name='Test Data',ParentId=accRecord[0].id,MediaType='Twitter',R6SourceId='4341587253',MediaProvider='TWITTER',ProfileType='Person',
                ExternalId='2706258564',ProfileUrl='http://twitter.com/nggargneha', TopicType='Managed', ExternalPictureURL='http://abs.twimg.com/sticky/default_profile_images/default_profile_2_normal.png', RealName='Test Data', Provider='Twitter');
       return persona ;
    }
    /**
    @Description: Creates a case.
    @Param :      Void.
    @Return:      Case.
    **/
    public static Case getCaseDataForSocial() {
        Case caseRecord = new Case(Status='Closed',Origin='Social',Case_Domain__c='Care',Case_Type__c='Referral');        
        caseRecord.No_Info_Account__c = true;
        caseRecord.Case_Reason__c='Feedback';
        return caseRecord ;
    }
    
    /**
    @Description: Creates a case.
    @Param :      Void.
    @Return:      Case.
    **/
    public static Case getCaseDataSocial() {
        Case caseRecord = new Case(Status='New',Origin='Social',Case_Domain__c='Care',Case_Type__c='Referral');
        return caseRecord ;
    }
        
    /**
    @Description: Creates a closed case.
    @Param :      Void.
    @Return:      Case.
    **/
    public static Case getClosedCaseData() {
        Case closedCase = new Case(Origin='Phone', Status='Close', Priority='Medium');
        return closedCase;
    }
    
    /**
    @Description: Creates a Inbound Email Activity.
    @Param :      Void.
    @Return:      Case.
    **/
    public static List<Task> getEmailTaskData(ID caseID) {
        List<Task> emailTasksList = new List<Task>();
        emailTasksList.add(new Task(Type = 'Email Inbound', Status = 'Completed', WhatID=caseID));
        emailTasksList.add(new Task(Type = 'Email Outbound', Status = 'Completed', WhatID=caseID));
        return emailTasksList;
    }
    
    /**
    @Description: Creates a person Account.
    @Param :      Void.
    @Return:      Account.
    **/
    public static Account getPersonAccount() {
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account personAccount = new Account();
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.FirstName = 'James';
        personAccount.LastName = 'Harrison';
        personAccount.PersonEmail = 'mayank.jain2007@gmail.com';
        personAccount.Phone='123456';
        personAccount.AccountNumber='98765';
        personAccount.PersonOtherPostalCode='567';
        personAccount.BillingPostalCode='876';
        personAccount.ShippingPostalCode='345';
        personAccount.PersonOtherCity='Pune';
        personAccount.BillingCity='Mumbai';
        personAccount.ShippingCity ='Nagpur';
        personAccount.PersonOtherStreet='Bandra'; 
        personAccount.BillingStreet = 'Worli';
        personAccount.ShippingStreet='Dadar';
        personAccount.UUID__c='1b9f67c1-9b06-4d55-8e07-3b44937f4d7b';
        personAccount.PersonOtherCountry = 'India';
        personAccount.PersonOtherState = 'Karnataka';
        return personAccount;
       
    }
    
    /**
    @Description: Creates a product ount.
    @Param :      Void.
    @Return:      Product.
    **/
    public static Product2 getProduct() {
        Product2 productDetails = new Product2();
        productDetails.Name = 'SkinCare';
        
        return productDetails ;
    }
    
    /**
    @Description: Creates a list of open cases.
    @Param :      Void.
    @Return:      List of Cases.
    **/
    public static List<Case> getCaseData(ID personAccountID, String personEmail) {
        List<Case> listOfCase = new List<Case>();
        Integer loopCounter;
        for(loopCounter = 0; loopCounter<2; loopCounter++) {
            listOfCase.add(new case(AccountID = personAccountID ,SuppliedEmail=personEmail,SuppliedName = personEmail, Origin='Phone' , Status='Open' , Priority='Medium'));
        }
        return listOfCase;
    }
    
    /**
    @Description: Creates a list of asset.
    @Param :      Void.
    @Return:      List of Asset.
    **/
    public static Asset getAssetData(ID personAccountID, ID productID) {
        Asset assetDetails = new Asset();
        assetDetails.AccountID = personAccountID;
        assetDetails.Product2Id = productID;
        assetDetails.Name = 'SkinCare' ;
        return assetDetails ;
        }
         
    
    /**
    @Description: Creates a list of case.
    @Param :      Void.
    @Return:      List of case.
    **/
    public static List<Case> getCaseDataForProduct(Asset asset) {
        List<Case> listOfCase = new List<Case>();
        Integer loopCounter;
        for(loopCounter = 0; loopCounter<100; loopCounter++) {
            listOfCase.add(new Case(AssetId = asset.ID, accountID = asset.AccountID ,Origin='Phone', Status='Open', Priority='Medium'));
        }
        return listOfCase;
    }
    
     
    /**
    @Description: Creates a list of Products.
    @Param :      Void.
    @Return:      List of Products.
    **/
    public static List<Product2> getProductList() {
        List<Product2> productList = new List<Product2>();
        product2 newProduct;
        for(integer i=0;i<=200;i++) {
        newProduct = new product2();
        newProduct.Name='Prod'+i;
        newProduct.ProductCode='Test'+i;
        newProduct.Product_Country__c='ES';
        if(i>50) {
        newProduct.prod_alert_message__c='test'+i;
        }
        productList.add(newProduct);
    }
        return productList;
    }
    
     /**
    @Description: Creates a list of assets.
    @Param :      Account and list of products
    @Return:      List of assets.
    **/
    public static List<Asset> getAssetList(Account personAccount,List<Product2> productList) {
        List<Asset> assetList = new List<asset>();
        asset newAsset;
        for(integer i=0;i<=200;i++) {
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
    @Description: Creates a list of assets.
    @Param :      Account and list of products
    @Return:      List of assets.
    **/
    public static List<Case> getCaseList(List<Asset> assetList,List<Product2> productList) {
        Id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        List<Case> caseList = new List<case>();
        case newcase;
        for(integer i =0;i<=50;i++) {
        newcase= new case();
        newcase.RecordTypeId = caseRecordtypeId;
        newcase.origin='email';
        newcase.status='new';
        newcase.Product__c=productList[i].Id;
        newcase.assetid=assetList[i].Id;
        newcase.isHomeMonitoring__c=True;
        newcase.Transaction_Type__c='Request Replacement';
        newcase.Subscriber_Phone__c='23456';
        newcase.HM_Subscriber_First_Name__c='Pooja';
        newcase.HM_Subscriber_Last_Name__c='Rajaput';
        caselist.add(newcase);
        }
    
        return caseList;
    }
    
    /**
    @Description: Creates a list of assets.
    @Param :      Account and list of products
    @Return:      List of assets.
    **/
    public static List<Case> getCaseList1(List<Asset> assetList,List<Product2> productList) {
        Id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Services').getRecordTypeId();
        List<Case> caseList = new List<case>();
        case newcase;
        for(integer i =0;i<=20;i++) {
        newcase= new case();
        newcase.RecordTypeId = caseRecordtypeId;
        newcase.origin='email';
        newcase.status='New';
        newcase.Product__c=productList[i].Id;
        newcase.assetid=assetList[i].Id;
        newcase.isHomeMonitoring__c=True;
        newcase.Transaction_Type__c='Request Replacement';
        newcase.Current_Asset_1__c = getAssetData(assetList[i].AccountId,productList[i].Id).Id;
        newcase.Current_Asset_2__c = getAssetData(assetList[i].AccountId,productList[i].Id).Id;
        newcase.Current_Asset_3__c = getAssetData(assetList[i].AccountId,productList[i].Id).Id;
        newcase.Subscriber_Phone__c='23456';
        newcase.HM_Subscriber_First_Name__c='Pooja';
        newcase.HM_Subscriber_Last_Name__c='Rajaput';
        newcase.External_Work_Order_Number__c='';
        caselist.add(newcase);
        }
    
        return caseList;
    }
    
    /**
    @Description: Creates a list of assets.
    @Param :      Account and list of products
    @Return:      List of assets.
    **/
    public static List<Case> getCaseList2(List<Asset> assetList,List<Product2> productList) {
        Id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        List<Case> caseList = new List<case>();
        case newcase;
        for(integer i =0;i<=20;i++) {
        newcase= new case();
        newcase.RecordTypeId = caseRecordtypeId;
        newcase.origin='email';
        newcase.status='new';
        newcase.Product__c=productList[i].Id;
        newcase.assetid=assetList[i].Id;
        newcase.isHomeMonitoring__c=True;
        newcase.Transaction_Type__c='Request Replacement';
        newcase.Current_Asset_1__c = getAssetData(assetList[i].AccountId,productList[i].Id).Id;
        newcase.Current_Asset_2__c = getAssetData(assetList[i].AccountId,productList[i].Id).Id;
        newcase.Current_Asset_3__c = getAssetData(assetList[i].AccountId,productList[i].Id).Id;
        newcase.Subscriber_Phone__c='23456';
        newcase.HM_Subscriber_First_Name__c='Pooja';
        newcase.HM_Subscriber_Last_Name__c='Rajaput';
        caselist.add(newcase);
        }
    
        return caseList;
    }
    
    /**
    @Description: Creates a Case for US291123.
    @Return:      Case.
    **/
    public static Case getCaseForTask() {
        Id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
         case newcase = new Case();
        newcase.RecordTypeId = caseRecordtypeId;
        newcase.origin='email';
        newcase.status='New';
        return newcase;
    }
    
    /**
    @Description: Creates a Task for US291123.
    @Param :      Case
    @Return:       Task.
    **/
    public static Task getTaskForMacro (Case caseForTask) {
        Task newTask = new Task();
       
        newTask = new Task();
        newTask.OwnerId=UserInfo.getUserId();
        newTask.Type='Alert Message';
        newTask.WhatId=caseForTask.Id;
        newTask.Status='In Progress';
        newTask.Macro_Name__c = 'TestMacro123';
    
        return newTask;
    }
   //--- Adding this method to gernerate test data for check automated acivity for chat transcript .
   public static List<Task> getTaskFoAutoActivity(Case caseForTask) {
   List<Task> returnTskList = new List<Task>();
        for(integer i=0;i<50;i++)
        {
            Task newTask = new Task();
           
            newTask = new Task();
            newTask.OwnerId=UserInfo.getUserId();
            newTask.Type='Email Outbound';
            newTask.WhatId=caseForTask.Id;
            newTask.Status='Completed';
            newTask.Priority='Low';
            newTask.Description='Description here Attachment: ChatTranscript_111111' +i;
            newTask.Subject='Email: This is Test Subject' +i;
            returnTskList.add(newTask); 
       }
        return returnTskList;
    }
    
   
    
    /**
    @Description: Creates data for custom setting.
    @Param :      Account and list of products
    @Return:      List of assets.
    **/
    public static list< B2C_WebToCaseSetting__c> getB2C_WebToCaseSetting(){
        
    B2C_WebToCaseSetting__c webToCaseRecord;
        webToCaseRecord = new B2C_WebToCaseSetting__c(Name= 'CL2');
        webToCaseRecord.Account_Fields__c ='PersonEmail';
        webToCaseRecord.Branch__c = Label.B2C_CL_Label;
        webToCaseRecord.Case_Fields__c = 'Email_Address__c';
        webToCaseRecord.QueriableFields__c ='Id,PersonOtherStreet,PersonOtherPostalCode,PersonOtherCity,PersonOtherState,PersonOtherCountry,PersonOtherPhone,PersonHomePhone,PersonEmail,FirstName,LastName,Language__c,PersonContactId,House_Number__c,RecordTypeId' ;
        try{ 
        insert webToCaseRecord;
        }
   Catch(DmlException e){
        System.debug('An error occurs :- '+ e.getMessage());
           }
    
    list<B2C_WebToCaseSetting__c> webList = new   list<B2C_WebToCaseSetting__c>();
    webList.add(webToCaseRecord);
    return  webList;

    }
    /**
    @Description: Creates data for custom setting.
    @Param :      Account and list of products
    @Return:      List of assets.
    **/
    public static list< B2C_WebToCaseSetting__c> getB2C_WebToCaseCustomSetting(){
        
    B2C_WebToCaseSetting__c webToCaseRecord = new B2C_WebToCaseSetting__c() ;
        webToCaseRecord = new B2C_WebToCaseSetting__c(Name= 'CL2');
        webToCaseRecord.Account_Fields__c ='PersonEmail';
        webToCaseRecord.Branch__c = Label.B2C_CL_Label;
        webToCaseRecord.Case_Fields__c = 'Email_Address__c';
        webToCaseRecord.QueriableFields__c ='Id,PersonOtherStreet,PersonOtherPostalCode,PersonOtherCity,PersonOtherState,PersonOtherCountry,PersonOtherPhone,PersonHomePhone,PersonEmail,FirstName,LastName,Language__c,PersonContactId,House_Number__c,RecordTypeId' ;
       
    
    list<B2C_WebToCaseSetting__c> webList = new   list<B2C_WebToCaseSetting__c>();
    webList.add(webToCaseRecord);
    return  webList;

    }
    
    /**
    @Description: Creates a list of Tasks.
    @Param :      List of Cases
    @Return:      List of Tasks.
    **/
    public static List<Task> getTaskData (List<Case> caseToInsertList) {
        List<Task> taskList = new List<Task>();
        Task newTask;
        for(integer i =0;i<caseToInsertList.size();i++) {
        newTask = new Task();
        newTask.OwnerId=UserInfo.getUserId();
        newTask.Type='Alert Message';
        newTask.WhatId=caseToInsertList[i].Id;
        newTask.Status='In Progress';
        taskList.add(newTask);
        }
    
        return taskList;
    }
    
    
    
     /**
    @Description: Creates a list of Tasks.
    @Param :      List of Cases
    @Return:      List of Tasks.
    **/
    public static List<Task> getWhiteMailTaskData(List<Case> caseToInsertList) {
        List<Task> taskList = new List<Task>();
        Task newTask;
        for(integer i =0;i<caseToInsertList.size();i++) {
        newTask = new Task();
        newTask.OwnerId=UserInfo.getUserId();
        newTask.Type=Label.B2C_White_Mail_Task_Type;
        newTask.WhatId=caseToInsertList[i].Id;
        newTask.Status='In Progress';
        taskList.add(newTask);
        }
    
        return taskList;
    }
    
    /**
    @Description: Creating Test Data forSend SMS 
    @Param :      Null
    @Return:      Process.Plugin Request
    **/
    public static Process.PluginRequest getSendSMSControllerData() {
        Map<String,Object> inputParams = new Map<String,Object>();
        
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='Testq',LastName = 'testq',Language__c = 'German',PersonOtherCountry = 'Germany',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'German';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        system.debug('@@personAccount.PersonEmail'+personAccount.PersonEmail);
        personAccountList.add(personAccount);
        insert personAccountList;
        
        
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        
        Id caseRecordtypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case c = new Case();
        c.RecordTypeId = caseRecordtypeId;
        c.status='New';
        c.origin = 'chat';
        c.ContactId = con.Id;
        c.Email_Address__c = 'test@test.com';
        c.Case_Domain__c  = 'Care';
        c.AccountId=personAccount.Id;
        insert c;
        
        string feedaccPhoneNumber = '919665883819';
        inputParams.put('AccountPhoneNumber', feedaccPhoneNumber);
        string feedMessage = 'Covering Test Class';
        inputParams.put('Message', feedMessage);
        inputParams.put('CaseId', c.Id);
        Process.PluginRequest testRequest;
        testRequest = new Process.PluginRequest(inputParams);    
        return testRequest;
    }
    
    /**
    @Description: Send SMS 
    @Param :      List of Cases
    @Return:      List of Tasks.
    **/
    public static List<B2C_Send_SMS__c> getSMSCustomSetting() {
        List<B2C_Send_SMS__c> testData = new List<B2C_Send_SMS__c>();
        testData.add(new B2C_Send_SMS__c(Name='AccountID',  Parameter_Sequence__c = 1, Parameter__c = 'Test'));
        testData.add(new B2C_Send_SMS__c(Name='AccountID1',  Parameter_Sequence__c = 2, Parameter__c = 'Test1'));
        return testData;
    }
    /**
    @Description: insert account
    @Param :     
    @Return:      void.
    **/
    public static Void insertAccountMatch () {
        try{
        account newAccount=new account();
        newAccount.firstname='s';
        newAccount.lastname='as';
        newAccount.personemail='mayank.jain2007@gmail.com';
        insert newAccount;
         }
        Catch(DmlException e){
        System.debug('An error occurs :- '+ e.getMessage());
           }
        }
        
             /**
     
    @Description: Creates a list of cases.
    @Param :      List of Cases
    @Return:      List of cases.
    **/
    public static List<case> getLanguageCaseData(account Account) {
        List<case> caseList= new List<case>();
       integer  loopCounter;
       for(loopCounter = 0; loopCounter<30; loopCounter++) {
            if(loopCounter >15) {
            caseList.add(new case( accountId=Account.Id,Origin='Phone', Status='Open', Priority='Medium',language__c='Spanish'));
            }
            else{
             caseList.add(new case( accountId=Account.Id,Origin='Phone', Status='Open', Priority='Medium'));
            }
        }
        return caseList;
    }
    
    /**
    @Description: Creates data for custom setting.
    @Param :      Account and list of products
    @Return:      List of assets.
    **/
    public static list< B2C_WebToCaseSetting__c> getB2C_DLWebToCaseSetting(){
    list< B2C_WebToCaseSetting__c> WebSettingList = new List<B2C_WebToCaseSetting__c>();    
    B2C_WebToCaseSetting__c webToCaseRecord;
       for(integer i=0;i<3;i++) {
        webToCaseRecord = new B2C_WebToCaseSetting__c(Name= 'DL'+i);
        webToCaseRecord.Branch__c = Label.B2C_Direct_Life;
        webToCaseRecord.QueriableFields__c ='Id,PersonOtherStreet,PersonOtherPostalCode,PersonOtherCity,PersonOtherState,PersonOtherCountry,PersonOtherPhone,PersonHomePhone,PersonEmail,FirstName,LastName,Language__c,PersonContactId,House_Number__c,RecordTypeId' ;
        if(i==0) {
        webToCaseRecord.Account_Fields__c ='PersonEmail';
        webToCaseRecord.Case_Fields__c = 'SuppliedEmail';
        }else if(i==1) {
        webToCaseRecord.Account_Fields__c ='FirstName';
        webToCaseRecord.Case_Fields__c = 'First_Name__c';       
        }else{
        webToCaseRecord.Account_Fields__c ='LastName';
        webToCaseRecord.Case_Fields__c = 'Last_Name__c'; 
        }
        WebSettingList.add(webToCaseRecord);
        }
        try{
       insert WebSettingList;
        }
        Catch(DmlException e){
        System.debug('An error occurs :- '+ e.getMessage());
           }
    return  WebSettingList;

    }
    
         /**
    @Description: Creates a list of open cases.
    @Param :      Void.
    @Return:      Case.
    **/
    public static List<Case> getCaseDLDataMatch() {
        List<Case> listOfCase = new List<Case>();
        Case caseRecord;
        Id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Managed Services').getRecordTypeId();
  
        Integer loopCounter;
        for(loopCounter = 0; loopCounter<1; loopCounter++) {
        caseRecord = new Case(Origin='Web',Other_Phone__c='1234567890',Case_Domain__c='AL/DL', SuppliedEmail = 'anurag.s56@wipro.com', First_Name__c='Anurag',Last_Name__c='Singh',IsHomeMonitoring__c = true);
        caseRecord.RecordTypeId = caseRecordtypeId;
        listOfCase.add(caseRecord);
        }
        return listOfCase;
    }
    
     /**
    @Description: insert account
    @Param :     
    @Return:      void.
    **/
    public static Void insertAccount_DL_Match () {
         try{
        account newAccount=new account();
        newAccount.firstname='Anurag';
        newAccount.lastname='SIngh';
        newAccount.personemail='anurag.s56@wipro.com';
        insert newAccount;
        }catch(DmlException e)
        {
            system.debug('Exception in insertAccount_DL_MAtch :- ' +e.getMessage());
        }
        }
        
        
         /**
    @Description: insert/update account
    @Param :     
    @Return:      void.
    **/
    public static Account upadteSMSAccount_Lan_Con_Match () {
        account newAccount=new account();
        newAccount.firstname='Shirin';
        newAccount.lastname='Chhabriya';
        newAccount.personemail='test@wipro.com';
        newAccount.PersonMobilePhone='+918446017977';
        newAccount.Language__c='English';
        newAccount.PersonOtherCountryCode='IN';
        return newAccount;
     }
     
     public static Contact upadteSMSContact(){   
        Contact newCon = new Contact();
        newCon.LastName='Shirin';
        return newCon;
      } 
       public static List<Case> insertSMSCase(Account newAccount, Contact newCon){ 
        List<Case> newCaseList = new List<Case>();
        Case newCase= new Case();
        newCase.AccountID=newAccount.id;
        newCase.Work_Order_Status__c='113 – New jobsheet';
        newCase.Status='New';
        newCase.ContactID=newCon.id;
        newCaseList.add(newCase);
        
        return newCaseList;
        }
         public static List<Case> updateSMSCase(Account newAccount, Case newCase){
        List<Case> oldCaseList = new List<Case>();
        Case updateCase=new case();
        updateCase.id=newCase.id;
        updateCase.status='In Progress';
        oldCaseList.add(updateCase);
        
        return oldCaseList;
       } 
       public static Task insertSMSTask(Case updateCase,Contact newCon){
        Task newTask = new Task();
        newTask.subject='SMS Outbound';
        newTask.Type='SMS Outbound';
        newTask.Description='messaging';
        newTask.Priority='Low';
        newTask.Status='Completed';
        newTask.WhatId=updateCase.id;
        newTask.WhoId=newCon.id;
        return newTask;
        
        }
         public static B2C_SMSConfigTable__c insertSMSCustomsetting(){
        B2C_SMSConfigTable__c cusObj = new B2C_SMSConfigTable__c();
        cusObj.Change_Field__c='Work_Order_Status__c';
        cusObj.Change_Value__c='113 – New jobsheet';
        cusObj.Country__c='IN';
        cusObj.Language__c='English';
        cusObj.Priority__c=1;
        cusObj.Template__c='B2C_Order_is_created';
        cusObj.Name='SMS001';
        
        return cusObj ;
        
        
        
        
        }
     /**
    @Description: Creates a list of open cases.
    @Param :      Void.
    @Return:      List of Cases.
    **/
    public static List<Case> getCaseDataDirectLife() {
        List<Case> listOfCase = new List<Case>();
        Integer loopCounter;
        for(loopCounter = 0; loopCounter<10; loopCounter++) {
        if(loopCounter==9){
            
            listOfCase.add(new case(Origin='Web', Status='Open', Priority='Medium',IshomeMonitoring__c=True,Case_Domain__c='AL/DL', SuppliedEmail = 'anurag.s56@wipro.com',First_Name__c='Anurag',Last_Name__c='Singh',Home_Phone__c='9986666069'));
            }else{
            listOfCase.add(new case(Origin='Web', Status='Open', Priority='Medium',IshomeMonitoring__c=True,Case_Domain__c='AL/DL', SuppliedEmail = 'tests56@wipro.com',First_Name__c='test',Last_Name__c='test',Home_Phone__c='9986666069'));

            }
        }
        
        
        return listOfCase;
    }
    
    public static list<case> getROCase(product2 prod, Account acc, Account workshop,asset roAsset)
    {
        id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        list<case> roCaseLst = new list<case>();
        for(integer i = 0; i < 5; i++)
        {
            Case roCase = new Case();
            roCase.recordTypeID = caseRecordtypeId;
            roCase.accountid = acc.id;
            roCase.Work_Order_Type__c = 'Repair';
            roCase.Workshop__c = workshop.id;
            roCase.Ship_To_Consumer__c = true;
            roCase.Exchange_By_Model__c = prod.id;
            roCase.Replacement_Order_Status__c = '000 - Order Created';
            roCase.Replacement_Order_Number__c = 'RO6000120013';
            roCase.assetid = roAsset.id;
            roCase.Work_Order_Warranty__c = 'In Warranty';
            roCase.Service_Scenario__c = 'Home Pickup';
            roCase.Error_Description__c = 'lekt achteraan het reservoir';
            roCaseLst.add(roCase);
        }
        try{
        insert roCaseLst;
        }       
        Catch(DmlException e){      
        System.debug('An error occurs :- '+ e.getMessage());        
           }
        return roCaseLst;
    }
    
    public static Account getDealerAcc()
    {
        id accBAccRTID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId();
        Account dAcc = new Account();
        dAcc.recordTypeID = accBAccRTID;
        dAcc.name = 'Test Dealer';
        dAcc.Other_Email__c = 'jairaj.jadhav@philips.com';
        dAcc.BillingCountry = 'Netherlands';
        dAcc.BillingCountryCode = 'NL';
        dAcc.BillingPostalCode = '110111';
        dAcc.ShippingStreet = 'RO Shipping Street';
        dAcc.BillingStreet = 'RO Billing Street';
        //dAcc.PersonOtherStreet"; 
        dAcc.ShippingPostalCode = '456234';
        //dAcc.BillingPostalCode";
        //dAcc.PersonOtherPostalCode"; 
        dAcc.ShippingCity = 'Brussels';
        dAcc.BillingCity = 'Eindhoven';
        //dAcc.PersonOtherCity";
        dAcc.Phone = '9558447733';
        dAcc.Shipping_Township_Borough_Municipality__c = '12/24 Centrum';
        dAcc.ShippingCountry = 'Brazil';
        //dAcc.PersonHomePhone"; 
        //dAcc.Other_Email__c";
        //dAcc.PersonEmail";
        try{
        insert dAcc;
        }       
       Catch(DmlException e){      
        System.debug('An error occurs :- '+ e.getMessage());        
           }
        return dAcc;
    }

    public static Contact getContact(Account dAcc){
    
    Contact con = new Contact();
    con.lastname = 'testContact';
    con.accountId = dAcc.Id;
    try{
    insert con;
    }       
    Catch(DmlException e){      
    System.debug('An error occurs :- '+ e.getMessage());        
       }
    return con;
    }
    
    public static Account getPersonAcc()
    {
        id accPAccRTID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account pAcc = new Account();
        pAcc.recordTypeID = accPAccRTID;
        pAcc.FirstName = 'Alok';
        pAcc.lastname = 'Person';
        pAcc.PersonEmail = 'jairaj.jadhav@philips.com';
        pAcc.BillingCountry = 'Belgium';
        pAcc.BillingCountryCode = 'BE';
        pAcc.BillingPostalCode = '110222';
        pAcc.PersonMobilePhone = '9867854620';
        pAcc.ShippingStreet = 'RO Shipping Street';
        pAcc.BillingStreet = 'RO Billing Street';
        pAcc.PersonOtherStreet = 'RO Person Street';
        pAcc.ShippingPostalCode = '456234';
        pAcc.PersonOtherPostalCode = '552213';
        pAcc.ShippingCity = 'Eindhoven';
        pAcc.BillingCity = 'Brussels';
        pAcc.PersonOtherCity = 'Gwalior';
        pAcc.Phone = '9558447733';
        pAcc.PersonHomePhone = '7492220272';
        pAcc.Shipping_Township_Borough_Municipality__c = '12/24 Centrum';
        pAcc.ShippingCountry = 'Brazil';
        pAcc.Tax_Number__c = '4356';
        pAcc.PersonOtherCountry = 'India';
        try{
        insert pAcc;
        }       
        Catch(DmlException e){      
        System.debug('An error occurs :- '+ e.getMessage());        
           }
        return pAcc;
    }
    
    public static Account getWorkShop()
    {
        Account workShop = new Account();
        workShop.name = 'E-CARE REPAIR SERVICE';
        workShop.type = 'Workshop';
        workShop.Legacy_Id__c = '563489';
        try{
        insert workShop;
        }       
        Catch(DmlException e){      
        System.debug('An error occurs :- '+ e.getMessage());        
           }
        return workShop;
    }
    
    public static product2 getWOProd()
    {
        Product2 wOProd = new Product2();
        wOProd.name = '456654';
        wOProd.Product_Country__c = 'NL';
        try{
        insert wOProd;
        }       
        Catch(DmlException e){      
        System.debug('An error occurs :- '+ e.getMessage());        
           }
        return wOProd;
    }
    
    public static asset getWOAsset(Account dAcc, product2 wOProd)
    {
        asset wOAsset = new asset();
        wOAsset.name = wOProd.name+' ['+dateTime.now().format()+']';
        wOAsset.AccountId = dAcc.Id;
        wOAsset.Product2Id = wOProd.id;
        wOAsset.SerialNumber = '456654';
        wOAsset.PurchaseDate = date.today();
        wOAsset.Contract_Number__c = '13578';
        wOAsset.Extended_Warranty__c = true;
        try{
        insert wOAsset;
        }       
        Catch(DmlException e){      
        System.debug('An error occurs :- '+ e.getMessage());        
           }
        return wOAsset;
    }
    
    
    public static B2C_WorkOrderClass.WorkOrderWrapperObject getWOInfo(B2C_WorkOrderClass.WorkOrderWrapperObject woInfo, Account workShop, product2 prod, Account Acc, Asset asstWO, case woCase)
    {
        woInfo.mainDataBatchDocumenttype= 'ORD';
        woInfo.mainDataIncidentNumberCall = woCase.CaseNumber;
        woInfo.mainDataManufacturerCountryID = 'NL';
        woInfo.mainDataIncidentNumberWorkshop = 'ExtWO123456';
        woInfo.mainDataCustomerIDCall = workShop.Name;
        woInfo.productDataSecondSerialNumber = asstWO.id;
        woInfo.productDataBrand = 'Lenovo';
        woInfo.productDataProductTypeNumber = prod.Name;
        woInfo.productDataSerialNumber = asstWO.SerialNumber;
        woInfo.productDataPurchaseDate = '3/5/2015';
        woInfo.productDataExtendedGuaranteeNumber = '120978';
        woInfo.productDataExtendedGuaranteeNumberProof = string.valueOf(asstWO.Extended_Warranty__c);
        woInfo.repairDataOriginCreationDate = '4/4/2015 5:01 PM';
        woInfo.repairDataTypeOfOrder = 'In Warranty';
        woInfo.repairDataHandlingType = 'Home Pickup';
        woInfo.repairDataRepairPreferredAppointmentDate = '4/5/2015';
        woInfo.repairDataRepairPreferredAppointmentInfo = '11:10';
        woInfo.repairDataErrorDescription = 'WOErrorDesc1';
        woInfo.repairDataErrorConditionCode = 'WOConCode1';
        woInfo.repairDataErrorSymptomCode = 'WOSymCode1';
        woInfo.repairDataErrorRepairCode = 'WORepCode1';
        woInfo.repairDataConsumerDataConsent = 'Opt In';
        woInfo.returnLogDataTransportDataForwarderData = 'WOForData1';
        woInfo.returnLogDataTransportDataUniqueOrderID = 'WOTrackNum1';
        woInfo.statusDataDescription = 'C35 – Notification';
        woInfo.statusDataState = 'WOStatusCode1';
        woInfo.statusDataCommentExternal = 'WOExtComm1';
        woInfo.statusDataCommentInternal = 'WOIntComm1';
        woInfo.statusDataConsumerStateDescription = 'WOConsStatus1';
        woInfo.workshopAddressDataName = workShop.Name;
        woInfo.workshopAddressDataStreet = 'WSBillStreet';
        woInfo.workshopAddressDataZipcode = 'WSBillZip';
        woInfo.workshopAddressDataCity = 'Eindhoven';
        woInfo.workshopAddressDataContactPhone = '975312468';
        woInfo.workshopAddressDataContactEMail = 'jairaj.jadhav@wipro.com';
        woInfo.workshopAddressDataIdentificationNumber = workShop.Claimer_Id__c;
        woInfo.ownerAddressDataCustomerGroup = 'D';
        woInfo.ownerAddressDataLanguage = 'ENU';
        woInfo.ownerAddressDataSalutation = 'Mrs.';
        if(Acc.FirstName != null && Acc.LastName != null)
        {
            woInfo.ownerAddressDataName = Acc.LastName;
            woInfo.ownerAddressDataFirstName = Acc.FirstName;
        }
        
        woInfo.ownerAddressDataStreet = 'ACCHomeStreet';
        woInfo.ownerAddressDataZipcode = Acc.BillingPostalCode;
        woInfo.ownerAddressDataCity = 'Amsterdam';
        woInfo.ownerAddressDataCountry = Acc.BillingCountryCode;
        //woInfo.ownerAddressDataState = 'North Brabant';
        woInfo.ownerAddressDataContactPerson = Acc.Name;
        woInfo.ownerAddressDataContactPhone = '86421357';
        if(Acc.Other_Email__c != null)
        {
            woInfo.ownerAddressDataContactEMail = Acc.Other_Email__c;
        }
        else if(Acc.PersonEmail != null)
        {
            woInfo.ownerAddressDataContactEMail = Acc.PersonEmail;
        }
        woInfo.ownerAddressDataContactFax = '4680135';
        woInfo.attachmentDataURL = 'http://simplicity.servilux.be/OrderStatus.aspx?OrderNo=SORD15019923';
        
        return woInfo;
    }
    
    /**
    @Description: Creates a list of Attachment records.
    @Param :      Void.
    @Return:      List of Attachment records.
    @Author:      Jairaj Jadhav
    @Last Modified: 06th May 2015
    **/
    public static  List<Attachment> getAttachmentRecord(Id accid)
    {
         list<Attachment> attList = new list<Attachment>();
         for(integer i = 0; i < 5; i++)
         {
             Attachment att = New Attachment();
             att.name = 'test' + i;
             att.body = blob.valueof('test' + i);
             att.parentId = accid;
             attList.add(att);
         }
         return attList;
    }
    
    /**
    @Description: Creates a person Account.
    @Param :      Void.
    @Return:      Account.
    **/
    public static Account getBusinessAccount() {
       Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId();
       Account businessAccount = new Account();
       businessAccount.Name = 'Meeta';
       businessAccount.billingcountrycode = 'VE';
       /*businessAccount
       businessAccount
       businessAccount
       businessAccount*/
       return businessAccount ;
   }
   /**
    @Description: Creates a workShop request..
    @Param :      Void.
    @Author:      Meeta Pramanik
         
    **/
    public static B2C_WorkOrderClass.WorkOrderWrapperObject workOrderInfo(B2C_WorkOrderClass.WorkOrderWrapperObject workOrderInfo) {
            workOrderInfo.mainDataBatchDocumenttype= 'ORD';
            workOrderInfo.mainDataIncidentNumberWorkshop = 'SORD15080749';
            workOrderInfo.productDataSerialNumber='testNewAsset1';
            workOrderInfo.mainDataManufacturerCountryID = 'BR';
            workOrderInfo.ownerAddressDataCity = 'Sao Paulo';
            workOrderInfo.ownerAddressDataContactEMail = 'BUREAUSAVis@Cactus.lu';
            workOrderInfo.ownerAddressDataContactPhone = '+31622134838';
            workOrderInfo.ownerAddressDataContactPhone2 = '+31622134838';
            workOrderInfo.ownerAddressDataCountry = 'BR';
            workOrderInfo.ownerAddressDataCustomerGroup = 'E';
            workOrderInfo.ownerAddressDataIdentificationNumber = '2193283';
            workOrderInfo.ownerAddressDataLanguage = 'FRA';
            workOrderInfo.ownerAddressDataName = 'CACTUS SA BELLE ETOILE (SAV)';
            workOrderInfo.ownerAddressDataState = 'MG';
            workOrderInfo.ownerAddressDataStreet = 'ROUTEsna D ARLON';
            workOrderInfo.productDataBrand = 'PHILIPS';
            workOrderInfo.productDataExtendedGuaranteeNumberProof = 'false';
            workOrderInfo.productDataProductTypeNumber = 'GC7620/30';
            workOrderInfo.productDataPurchaseDate = '01/01/2015';
            workOrderInfo.productDataSecondSerialNumber = '*';
            workOrderInfo.repairDataErrorConditionCode = '1';
            workOrderInfo.repairDataErrorDescription = 'Power problem or not operating';
            workOrderInfo.repairDataErrorSymptomCode= '110';
            workOrderInfo.repairDataHandlingCustomerGroup = 'D';
            workOrderInfo.repairDataHandlingType = 'PUR';
            workOrderInfo.repairDataTypeOfOrder = 'WAR';
            workOrderInfo.statusDataDescription = '114 – Job under process';
            workOrderInfo.statusDataState = '114';
            workOrderInfo.workshopAddressDataContactEMail = 'info@servilux.be';
            workOrderInfo.workshopAddressDataIdentificationNumber = '2053300';
            workOrderInfo.workshopAddressDataName = 'Servinter bvba';
            workOrderInfo.workshopAddressDataStreet = 'Zeilstraat 12';
            workOrderInfo.workshopAddressDataCity = 'HASSELT';
            workOrderInfo.workshopAddressDataZipcode = '3500';
            
            return workOrderInfo;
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
       newCase.Case_Action_Resolution__c='Pending Field Technicain assignment';
       newCase.Service_Contract__c=servicecontractID;
       newCase.recordtypeid=newCasertid;
       return newCase;
   }
   
   
   
    public static List<Case> getCaseDataforOpenActivity(ID personAccountID, String personEmail,Asset newAsset) {
        id caseRecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        List<Case> listOfCase = new List<Case>();
        Integer loopCounter;
        for(loopCounter = 0; loopCounter<2; loopCounter++) {
            listOfCase.add(new case(AccountID = personAccountID ,SuppliedEmail=personEmail,SuppliedName = personEmail, Origin='Phone' , Status='Open' , Priority='Medium',Work_Order_Status_Consumer__c ='Order closed', Work_Order_No__c = '123',AssetId = newAsset.id));
        }
        return listOfCase;
    }
   
}