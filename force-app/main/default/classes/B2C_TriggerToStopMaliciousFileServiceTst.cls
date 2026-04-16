/**
@Classname:     B2C_TriggerToStopMaliciousFileServiceTst
@Description:   This test class is written to test the Apex Class B2C_TriggerToStopMaliciousFilesService
@Author:        Jairaj Jadhav
@Last Modified: 06th May 2015
**/

@isTest(SeeAllData=false)
public class B2C_TriggerToStopMaliciousFileServiceTst
{
    /**
    @Description: Here in this test method the method stopMaliciousFileUpload is tested.
    @Return: null 
    **/
    
    static testMethod void test_stopMaliciousFileUpload()
    {
        User runAsUser = B2C_TestDataUtility.getUser();
        System.runAs(runAsUser)
        {
            Account acc = B2C_TestDataUtility.getPersonAccount();
            insert acc;
            List<B2C_MalaciousFileExtensionValues__c> lstExtValues = new List<B2C_MalaciousFileExtensionValues__c>();
            B2C_MalaciousFileExtensionValues__c extValues1 = new B2C_MalaciousFileExtensionValues__c();
            extValues1.Name ='pdf';
            lstExtValues.add(extValues1);
            
            B2C_MalaciousFileExtensionValues__c extValues2 = new B2C_MalaciousFileExtensionValues__c();
            extValues2.Name ='html';
            lstExtValues.add(extValues2);
            
            B2C_MalaciousFileExtensionValues__c extValues3 = new B2C_MalaciousFileExtensionValues__c();
            extValues3.Name ='docx';
            lstExtValues.add(extValues3);
            
            B2C_MalaciousFileExtensionValues__c extValues4 = new B2C_MalaciousFileExtensionValues__c();
            extValues4.Name ='xls';
            lstExtValues.add(extValues4);
            
            insert lstExtValues;
            
            List<Attachment> attachmentsList = B2C_TestDataUtility.getAttachmentRecord(acc.id);
            attachmentsList[0].name ='xyz.pdf.pdf';
            attachmentsList[0].contentType = 'pdf';
            attachmentsList[1].name ='abc.html';
            attachmentsList[1].contentType = 'html';
            attachmentsList[2].name ='def';
            attachmentsList[2].contentType = 'docx';
            attachmentsList[3].name ='ijk.exe';
            attachmentsList[3].contentType = 'xls';
            //attachmentsList[4].name ='lmn!.doc';
            //attachmentsList[4].contentType = 'doc';
            attachmentsList[4].name ='invoice12%$..4_4_$.3.3__5.doc';
            attachmentsList[4].contentType = 'doc';
            try{insert attachmentsList;}catch(Exception e ){}
            System.assertNotEquals(attachmentsList,null);
            //B2C_TriggerToStopMaliciousFilesService serviceClass;// = new B2C_TriggerToStopMaliciousFilesService();
            B2C_TriggerToStopMaliciousFilesService.stopMaliciousFileUpload(attachmentsList);
        }
    }
    
    static testMethod void test_stopMaliciousChatterFileUpload1()
    {
        insertCustomSetting();
        ContentVersion testContentInsert =new ContentVersion(); 
        testContentInsert.Title ='Test'; 
        testContentInsert.PathOnClient = 'Test.html';
        testContentInsert.VersionData = BLOB.valueOf('Test');
        insert testContentInsert; 
        System.debug(testContentInsert.Id);
        FeedItem f = new FeedItem();
        f.Body = 'legal test';
        f.parentid = UserInfo.getUserId();
        f.RelatedRecordId = testContentInsert.Id;
        try{insert f;}catch(Exception e){}
    }
    static testMethod void test_stopMaliciousChatterFileUpload2()
    {
        insertCustomSetting();
        ContentVersion testContentInsert =new ContentVersion(); 
        testContentInsert.Title ='Test'; 
        testContentInsert.PathOnClient = 'Test';
        testContentInsert.VersionData = BLOB.valueOf('Test');
        insert testContentInsert; 
        System.debug(testContentInsert.Id);
        FeedItem f = new FeedItem();
        f.Body = 'legal test';
        f.parentid = UserInfo.getUserId();
        f.RelatedRecordId = testContentInsert.Id;
        try{insert f;}catch(Exception e){}
    }
    static testMethod void test_stopMaliciousChatterFileUpload3()
    {
        insertCustomSetting();
        ContentVersion testContentInsert =new ContentVersion(); 
        testContentInsert.Title ='Test'; 
        testContentInsert.PathOnClient = 'Test.pdf.txt.xls';
        testContentInsert.VersionData = BLOB.valueOf('Test');
        insert testContentInsert; 
        System.debug(testContentInsert.Id);
        FeedItem f = new FeedItem();
        f.Body = 'legal test';
        f.parentid = UserInfo.getUserId();
        f.RelatedRecordId = testContentInsert.Id;
        try{insert f;}catch(Exception e){}
    }
    static testMethod void test_stopMaliciousChatterFileUpload4()
    {
        insertCustomSetting();
        ContentVersion testContentInsert =new ContentVersion(); 
        testContentInsert.Title ='Test'; 
        testContentInsert.PathOnClient = 'Test.xls';
        testContentInsert.VersionData = BLOB.valueOf('Test');
        insert testContentInsert; 
        System.debug(testContentInsert.Id);
        FeedItem f = new FeedItem();
        f.Body = 'legal test';
        f.parentid = UserInfo.getUserId();
        f.RelatedRecordId = testContentInsert.Id;
        try{insert f;}catch(Exception e){}
    }
    static testMethod void test_stopMaliciousChatterFileUpload5()
    {
        insertCustomSetting();
        ContentVersion testContentInsert =new ContentVersion(); 
        testContentInsert.Title ='Test'; 
        testContentInsert.PathOnClient = 'Test.exe';
        testContentInsert.VersionData = BLOB.valueOf('Test');
        insert testContentInsert; 
        System.debug(testContentInsert.Id);
        FeedItem f = new FeedItem();
        f.Body = 'legal test';
        f.parentid = UserInfo.getUserId();
        f.RelatedRecordId = testContentInsert.Id;
        try{insert f;}catch(Exception e){}
    }
     static testMethod void test_stopMaliciousChatterFileUpload6()
    {
        insertCustomSetting();
        ContentVersion testContentInsert =new ContentVersion(); 
        testContentInsert.Title ='invoice12%$..4_4_$.3.3__5'; 
        testContentInsert.PathOnClient = 'invoice12%$..4_4_$.3.3__5.doc';
        testContentInsert.VersionData = BLOB.valueOf('invoice12%$..4_4_$.3.3__5');
        insert testContentInsert; 
        System.debug(testContentInsert.Id);
        FeedItem f = new FeedItem();
        f.Body = 'legal test';
        f.parentid = UserInfo.getUserId();
        f.RelatedRecordId = testContentInsert.Id;
        try{insert f;}catch(Exception e){}
    }
    private static void insertCustomSetting()
    {
        List<B2C_MalaciousFileExtensionValues__c> lstExtValues = new List<B2C_MalaciousFileExtensionValues__c>();
        B2C_MalaciousFileExtensionValues__c extValues1 = new B2C_MalaciousFileExtensionValues__c();
        extValues1.Name ='pdf';
        lstExtValues.add(extValues1);
        
        B2C_MalaciousFileExtensionValues__c extValues2 = new B2C_MalaciousFileExtensionValues__c();
        extValues2.Name ='html';
        extValues2.Allowed_for_Integration_Agent__c=true;
        lstExtValues.add(extValues2);
        
        B2C_MalaciousFileExtensionValues__c extValues3 = new B2C_MalaciousFileExtensionValues__c();
        extValues3.Name ='docx';
        lstExtValues.add(extValues3);
        
        B2C_MalaciousFileExtensionValues__c extValues4 = new B2C_MalaciousFileExtensionValues__c();
        extValues4.Name ='xls';
        lstExtValues.add(extValues4);
        
        insert lstExtValues;
    
    }
    

}