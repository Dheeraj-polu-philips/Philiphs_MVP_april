@istest 
public class B2C_DataArchivalBatchTest {    
    @isTest(SeeAllData=true)
    static void testbatchClass(){        
        
        Exception[] errors = new Exception[0];
        
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id,
                          TimeZoneSidKey='America/Los_Angeles',     UserName='1test1234@testtest.com');
        insert u;
        
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Data_Archival_PermissionSet'];
        
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = u.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        // Run your code with inserted user.
        System.runAs(u)
        {
            List<Case> csList = new List<Case>();            
            for(integer i = 0 ; i < 5 ;i++ ){
                csList.add(new Case( Status = 'New' , Origin ='Web'));
            }
            if(!csList.isEmpty()){insert csList;}  
            
            ContentVersion content=new ContentVersion();             
            content.Title='Header_Picture1';             
            content.PathOnClient='/' + content.Title + '.jpg';             
            Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body');             
            content.VersionData=bodyBlob;            
            content.origin = 'H';            
            insert content;
            
            ContentDocumentLink contentlink=new ContentDocumentLink();            
            contentlink.LinkedEntityId=csList[0].id;            
            contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;            
            contentlink.ShareType = 'I';            
            contentlink.Visibility = 'AllUsers';             
            insert contentlink;
            
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new B2C_DataArchivalBatchMock());
            try{
                string st='status=\'New\'';
                B2C_DataArchivalBatch bs = new B2C_DataArchivalBatch('Case',st);
                database.executeBatch(bs,10);
            }
            catch(Exception e){
                errors.add(e);
            }            
            Test.stopTest();            
        }
        
    }
    
}