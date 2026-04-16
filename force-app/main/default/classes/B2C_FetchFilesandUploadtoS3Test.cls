@istest 
public class B2C_FetchFilesandUploadtoS3Test {
    
    @isTest static void getdocIdstest(){
         List<Case> csList = new List<Case>();            
            for(integer i = 0 ; i < 5 ;i++ ){
                csList.add(new Case( Status = 'New' , Origin ='Web'));
            }
            if(!csList.isEmpty()){insert csList;} 
        
        S3_AWS_configuration__c awsS3 = new S3_AWS_configuration__c();
        awsS3.Access_key_ID__c = 'EN';
        awsS3.Secret_access_key__c = 'testkey';
        awsS3.Region__c = 'testkey';
        awsS3.Bucket_Name__c = 'testkey';
        awsS3.Name='Data Archival S3 setting';
        insert awsS3;
                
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
            String textValue ='select id from Case';
            List<String> errorlist = new List<String>{'069KH000000gMyqYAE is failed to upload by thisCannot read properties of undefined Title','0693L000003KXaDQAW is failed to upload by thisCannot read properties of undefined Title','069KH000000g5P8YAI is failed to upload by thisCannot read properties of undefined Title','069KH000000g5TAYAY is failed to upload by thisCannot read properties of undefined Title'}; 
                B2C_FetchFilesandUploadtoS3.getdocIds(textValue);        
       			B2C_FetchFilesandUploadtoS3.getAWSkeys();
        Test.stopTest();
    }
}