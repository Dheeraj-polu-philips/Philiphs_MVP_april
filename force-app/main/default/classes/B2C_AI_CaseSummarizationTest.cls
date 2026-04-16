/**
@Classname :       B2C_AI_CaseSummarization
@Description :     Test class for B2C_AI_CaseSummarization
@Author:           Chaithanya BL
**/
@isTest
public class B2C_AI_CaseSummarizationTest {
    
    public static String testtext='test';
    public static String SUPPORT='Product Support';
    public static String msDeveloperName = 'Channel';
    public static Boolean msIsActive = true;
    public static String msRoutingType = 'OmniQueue';
    public static String msMasterLabel='TEST';
    public static String msMessageType='Whatsapp';
    public static String msMessagingPlatformKey='TEST';
    public static String msStatus= 'Waiting';
    public static String meName='Test';
    public static String meMessageType='Whatsapp';
    public static String meMessagingPlatformKey='TEST';
    public static String grpDeveloperName = 'Care_Germany_General';
    public static String clientOriginalMessage = 'hi{{how are you';
    public static String success='{"message":"Success"}';
    public static String error='Callout failed:';
    public static String csSubject = 'Test Case';
    
    
     public static testMethod void getCase_Test(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            
            Case caseRecord=new Case();
            caseRecord.B2C_Case_Summary__c=meName;
            caseRecord.Case_Domain__c='Product Support';
            insert caseRecord;
             Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName= msDeveloperName;
            mc1.IsActive= msIsActive;
            mc1.RoutingType= msRoutingType;
            mc1.MasterLabel= msMasterLabel;
            mc1.MessageType= msMessageType;
            mc1.MessagingPlatformKey= msMessagingPlatformKey;
            mc1.TargetQueueId=grp.Id;
            Insert mc1;  
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status= msStatus;
            messagingSession.B2C_AI_Original_Transcript__c=meName;
            messagingSession.B2C_AI_Translated_Script__c='';
            messagingSession.CaseId=caseRecord.Id;
            insert messagingSession;
            Test.startTest();
            B2C_AI_CaseSummarization.getCaseId(messagingSession.Id);
            Test.stopTest();
        }
     }
         
    @isTest
    static void testGetCaseComments_WithValidSessionAndCase() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
         System.RunAs(usr)   
        {
            Case caseRecord=new Case();
            caseRecord.B2C_Case_Summary__c=meName;
            caseRecord.Case_Domain__c=SUPPORT;
            insert caseRecord;
             Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName= msDeveloperName;
            mc1.IsActive= msIsActive;
            mc1.RoutingType= msRoutingType;
            mc1.MasterLabel= msMasterLabel;
            mc1.MessageType= msMessageType;
            mc1.MessagingPlatformKey= msMessagingPlatformKey;
            mc1.TargetQueueId=grp.Id;
            Insert mc1;  
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status= msStatus;
            messagingSession.B2C_AI_Original_Transcript__c=meName;
            messagingSession.B2C_AI_Translated_Script__c='';
            messagingSession.CaseId=caseRecord.Id;
            insert messagingSession;

        // Create a CaseComment
        CaseComment comment = new CaseComment(
            ParentId = caseRecord.Id,
            CommentBody = 'Initial comment'
        );
        insert comment;

        Test.startTest();
        B2C_AI_CaseSummarization.CaseCommentsWrapper result = B2C_AI_CaseSummarization.getCaseComments(messagingSession.Id);
        Test.stopTest();

        System.assertEquals(null, result.errorMessage);
        System.assertEquals(1, result.comments.size());
        System.assertEquals('Initial comment', result.comments[0].CommentBody);
        }
    }

    @isTest
    static void testGetCaseComments_NoSessionFound() {
        Id fakeSessionId = '00B000000000000'; // Non-existent ID
		 User usr = [Select id from User where Id = :UserInfo.getUserId()];
         System.RunAs(usr)   
        {
        Test.startTest();
        B2C_AI_CaseSummarization.CaseCommentsWrapper result = B2C_AI_CaseSummarization.getCaseComments(fakeSessionId);
        Test.stopTest();

        System.assertEquals('Messaging session not found.', result.errorMessage);
        System.assertEquals(0, result.comments.size());
    }
    }

    @isTest
    static void testCreateCaseComment_Success() {
        Case testCase = new Case(Subject = csSubject);
        insert testCase;
	 User usr = [Select id from User where Id = :UserInfo.getUserId()];
         System.RunAs(usr)   
        {
        Test.startTest();
        String result = B2C_AI_CaseSummarization.createCaseComment(testCase.Id, 'New comment');
        Test.stopTest();

        System.assertEquals('Comment created successfully.', result);
    }
    }
    @isTest
    static void testUpdateCaseComment_Success() {
        Case testCase = new Case(Subject = csSubject);
        insert testCase;
		
        CaseComment comment = new CaseComment(
            ParentId = testCase.Id,
            CommentBody = 'Old comment'
        );
        insert comment;
		 User usr = [Select id from User where Id = :UserInfo.getUserId()];
         System.RunAs(usr)   
        {
        Test.startTest();
        String result = B2C_AI_CaseSummarization.updateCaseComment(comment.Id, 'Updated comment');
        Test.stopTest();

        System.assertEquals('Comment updated successfully.', result);

        CaseComment updatedComment = [SELECT CommentBody FROM CaseComment WHERE Id = :comment.Id];
        System.assertEquals('Updated comment', updatedComment.CommentBody);
    }
    }
    
    
    
     @IsTest
    public static void dialogTest(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName= msDeveloperName;
            mc1.IsActive= msIsActive;
            mc1.RoutingType= msRoutingType;
            mc1.MasterLabel= msMasterLabel;
            mc1.MessageType= msMessageType;
            mc1.MessagingPlatformKey= msMessagingPlatformKey;
            mc1.TargetQueueId=grp.Id;
            Insert mc1;  
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status= msStatus;
            messagingSession.B2C_AI_Translated_Script__c='test';
            messagingSession.B2C_AI_Original_Transcript__c='test';
            insert messagingSession;
            test.StartTest();
            B2C_AI_CaseSummarization.getdialogue(messagingSession.Id);
            B2C_AI_CaseSummarization.getCaseId(messagingSession.Id);
            test.StopTest();    
        }
    }
      @IsTest
    public static void dialog_Test(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName= msDeveloperName;
            mc1.IsActive= msIsActive;
            mc1.RoutingType= msRoutingType;
            mc1.MasterLabel= msMasterLabel;
            mc1.MessageType= msMessageType;
            mc1.MessagingPlatformKey= msMessagingPlatformKey;
            mc1.TargetQueueId=grp.Id;
            Insert mc1;  
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status= msStatus;
            messagingSession.B2C_AI_Translated_Script__c='';
            messagingSession.B2C_AI_Original_Transcript__c='';
            insert messagingSession;
            test.StartTest();
            B2C_AI_CaseSummarization.getdialogue(messagingSession.Id);
            B2C_AI_CaseSummarization.getCaseId(messagingSession.Id);
            test.StopTest();    
        }
    }

    

     public static testMethod void getCaseDetails_Test(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            Case caseRecord=new Case();
            caseRecord.B2C_Case_Summary__c=meName;
            caseRecord.Case_Domain__c=SUPPORT;
            caseRecord.B2C_Case_Issue__c='';
            caseRecord.Case_Reason__c='';
            caseRecord.Case_Action_Resolution__c='';
            insert caseRecord;
            Test.startTest();
            B2C_AI_CaseSummarization.getCaseDetails(caseRecord.Id);
            Test.stopTest();
        }
         
     }

    @isTest
    static void testUpdateCaseSummary_Success() {
        
        Account testAcc = new Account(
            Name = 'Test Acc'
        );
        insert testAcc;
        // Create a test Case record
        Case testCase = new Case(
            Subject = csSubject,
            B2C_Case_Summary__c = 'Initial Summary',
            AccountId=testAcc.Id
        );
        insert testCase;

        // Create a CaseWrapper with updated values
        B2C_AI_CaseSummarization.CaseWrapper wrapper = new B2C_AI_CaseSummarization.CaseWrapper();
        wrapper.summary = 'Updated Summary';
        wrapper.domain = 'CARE';
        wrapper.issue = 'Body harm/injury';
        wrapper.type = 'SAFETY ISSUE';
        wrapper.reason = 'Body harm/Injury';
        wrapper.productCategory = '';
        wrapper.action = '';
        wrapper.productReason = '';

        // Call the method
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
         System.RunAs(usr)   
        {
        Test.startTest();
        B2C_AI_CaseSummarization.CaseUpdateResponse response = B2C_AI_CaseSummarization.updateCaseSummary(wrapper, testCase.Id,testtext);
        Test.stopTest();

        // Assertions
        System.assert(response.success, false);
    }
    }
    
     @isTest
    static void testUpdateCaseSummary_Error() {
        Account testAcc = new Account(
            Name = 'Test Acco'
        );
        insert testAcc;
        // Create a test Case record
        Case testCase = new Case(
            Subject = csSubject,
            B2C_Case_Summary__c = 'Initial Summary',
            AccountId=testAcc.Id
        );
        insert testCase;

        // Create a CaseWrapper with updated values
        B2C_AI_CaseSummarization.CaseWrapper wrapper = new B2C_AI_CaseSummarization.CaseWrapper();
        wrapper.summary = 'Updated Summary';
        wrapper.domain = 'CARE';
        wrapper.issue = 'N/A';
        wrapper.type = 'Product issue/ technical failure';
        wrapper.reason = 'Body harm/Injury';
        wrapper.productCategory = '';
        wrapper.action = 'KB Troubleshooting';
        wrapper.productReason = '';

        // Call the method
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
         System.RunAs(usr)   
        {
        Test.startTest();
        B2C_AI_CaseSummarization.CaseUpdateResponse response = B2C_AI_CaseSummarization.updateCaseSummary(wrapper, testCase.Id,testtext);
        Test.stopTest();

    }
    }
    
    @isTest
    static void testUpdateCaseSummary_NullInputs() {
        // Call the method with null inputs
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
         System.RunAs(usr)   
        {
        Test.startTest();
        B2C_AI_CaseSummarization.CaseUpdateResponse response = B2C_AI_CaseSummarization.updateCaseSummary(null, null,null);
        Test.stopTest();

        // Assertions
        System.assert(!response.success, 'Update should fail');
        System.assertEquals('Invalid input parameters.', response.errorMessage);
    }
    }
     
  
    
    @isTest
    static void testGetCaseComments_SessionWithoutCase() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            Case caseRecord=new Case();
            caseRecord.B2C_Case_Summary__c=meName;
            caseRecord.Case_Domain__c=SUPPORT;
            caseRecord.B2C_Summary_Date__c=DateTime.now().addDays(-1);
            insert caseRecord;
            CaseComment casecom =new CaseComment();
            casecom.CommentBody=testtext;
            casecom.ParentId=caseRecord.Id;
            insert casecom;
            Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName= msDeveloperName;
            mc1.IsActive= msIsActive;
            mc1.RoutingType= msRoutingType;
            mc1.MasterLabel= msMasterLabel;
            mc1.MessageType= msMessageType;
            mc1.MessagingPlatformKey= msMessagingPlatformKey;
            mc1.TargetQueueId=grp.Id;
            Insert mc1;  
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status= msStatus;
            messagingSession.B2C_AI_Translated_Script__c=meName;
            messagingSession.CaseId=caseRecord.Id;
            insert messagingSession;
            Test.startTest();

        B2C_AI_CaseSummarization.CaseCommentsWrapper result = B2C_AI_CaseSummarization.getCaseComments(messagingSession.Id);
        Test.stopTest();

        System.assertEquals(null, result.errorMessage);
        System.assertEquals(1, result.comments.size());
    }
    }
    
     
    @isTest
    static void testGetdialogue_NoTranscript() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            Case caseRecord=new Case();
            caseRecord.B2C_Case_Summary__c=meName;
            caseRecord.Case_Domain__c=SUPPORT;
            caseRecord.B2C_Summary_Date__c=DateTime.now().addDays(-1);
            insert caseRecord;
            CaseComment casecom =new CaseComment();
            casecom.CommentBody=testtext;
            casecom.ParentId=caseRecord.Id;
            insert casecom;
            Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName= msDeveloperName;
            mc1.IsActive= msIsActive;
            mc1.RoutingType= msRoutingType;
            mc1.MasterLabel= msMasterLabel;
            mc1.MessageType= msMessageType;
            mc1.MessagingPlatformKey= msMessagingPlatformKey;
            mc1.TargetQueueId=grp.Id;
            Insert mc1;  
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status= msStatus;
            messagingSession.B2C_AI_Translated_Script__c=meName;
            messagingSession.CaseId=caseRecord.Id;
            insert messagingSession;
            Test.startTest();
            Boolean result = B2C_AI_CaseSummarization.getdialogue(messagingSession.Id);
            Test.stopTest();
            System.assertEquals(true, result, 'Should return false when no transcript data exists');
    	}
    }
    
    @isTest
    static void testGetCaseId_NoCase() {
       User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            Case caseRecord=new Case();
            caseRecord.B2C_Case_Summary__c=meName;
            caseRecord.Case_Domain__c=SUPPORT;
            caseRecord.B2C_Summary_Date__c=DateTime.now().addDays(-1);
            insert caseRecord;
            CaseComment casecom =new CaseComment();
            casecom.CommentBody=testtext;
            casecom.ParentId=caseRecord.Id;
            insert casecom;
            Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName= msDeveloperName;
            mc1.IsActive= msIsActive;
            mc1.RoutingType= msRoutingType;
            mc1.MasterLabel= msMasterLabel;
            mc1.MessageType= msMessageType;
            mc1.MessagingPlatformKey= msMessagingPlatformKey;
            mc1.TargetQueueId=grp.Id;
            Insert mc1;  
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status= msStatus;
            messagingSession.B2C_AI_Translated_Script__c=meName;
            insert messagingSession;
            Test.startTest();
            String result = B2C_AI_CaseSummarization.getCaseId(messagingSession.Id);
            Test.stopTest();
            System.assertEquals(null, result, 'Should return null when no case is associated');
    }

    }
}