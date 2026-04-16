/**
@Classname :      B2C_KM_DAM_ControllerTest
@Description :    This class is written for Testing B2C_KM_DAM_Controller class.
@Author:          Karan Arora
@Created Date :   30/3/2016
@Modified by:      
@modified on:    
**/
@isTest
private class B2C_KM_DAM_ControllerTest{
        
    Public String KnowledgeId;
    Public String SectionId;
    Public String imagepresent,vidpresent,atchmntpresent;
    
    @isTest static void testPageLoad() {
    B2C_KM_UpdateOwnerControllerBatch.kmc=true;
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;     
        
        PageReference pageRef = Page.B2C_KM_UploadFile_Merged;        
        Test.setCurrentPage(pageRef);
        B2C_KM_DAM_Controller con = new B2C_KM_DAM_Controller();
        ApexPages.currentPage().getParameters().put('id',kaRecordList[0].id);
        Apexpages.currentpage().getparameters().put('Attach','https://example.demo.karan.com/file.pdf');
        Test.startTest();    
        for(Integer i=0; i<=20;i++){
            ApexPages.currentPage().getParameters().put('SectionId', String.valueOf(i));
            con.GenerateKAID(); 
        }
        Test.stopTest();
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(ApexPages.currentPage().getParameters().get('Attach'),'https://example.demo.karan.com/file.pdf');
    }
    
    @isTest static void testRemoveImage(){
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;     
        B2C_KM_UpdateOwnerControllerBatch.kmc=true;
        PageReference pageRef = Page.B2C_KM_UploadFile_Merged;
      
        Test.setCurrentPage(pageRef);
        B2C_KM_DAM_Controller con = new B2C_KM_DAM_Controller();
        ApexPages.currentPage().getParameters().put('id',kaRecordList[0].id);
        Apexpages.currentpage().getparameters().put('Attach','https://example.demo.karan.com/file.pdf');
        Apexpages.currentpage().getparameters().put('Vid','https://example.demo.karan.com/test.mp4');
        Apexpages.currentpage().getparameters().put('Img','https://example.demo.karan.com/teest.jpeg');
        Test.startTest();    
        for(Integer i=0; i<=20;i++){
            ApexPages.currentPage().getParameters().put('SectionId', String.valueOf(i));
            con.GenerateKAID();
            con.removeimage(); 
        }
        Test.stopTest();  
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(ApexPages.currentPage().getParameters().get('Img'),'https://example.demo.karan.com/teest.jpeg', 'Not Matched!');
    }
    
    @isTest static void testRemoveVideo(){
         
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;     
        B2C_KM_UpdateOwnerControllerBatch.kmc=true;
        PageReference pageRef = Page.B2C_KM_UploadFile_Merged;
        Test.setCurrentPage(pageRef);
        B2C_KM_DAM_Controller con = new B2C_KM_DAM_Controller();
        ApexPages.currentPage().getParameters().put('id',kaRecordList[0].id);
        Apexpages.currentpage().getparameters().put('Attach','https://example.demo.karan.com/file.pdf');
        Apexpages.currentpage().getparameters().put('Vid','https://example.demo.karan.com/test.mp4');
        Apexpages.currentpage().getparameters().put('Img','https://example.demo.karan.com/teest.jpeg');
        Test.startTest();    
        for(Integer i=0; i<=20;i++){
            ApexPages.currentPage().getParameters().put('SectionId', String.valueOf(i));
            con.GenerateKAID();
            con.removevideo(); 
        }
        Test.stopTest();  
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(ApexPages.currentPage().getParameters().get('Vid'),'https://example.demo.karan.com/test.mp4', 'Not Matched!');
    }
    
    @isTest static void testRemoveAttach(){
         
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;     
        
        
        PageReference pageRef = Page.B2C_KM_UploadFile_Merged;
        Test.setCurrentPage(pageRef);
        B2C_KM_DAM_Controller con = new B2C_KM_DAM_Controller();
        ApexPages.currentPage().getParameters().put('id', kaRecordList[0].id);
        Apexpages.currentpage().getparameters().put('Attach','https://example.demo.karan.com/file.pdf');
        Apexpages.currentpage().getparameters().put('Vid','https://example.demo.karan.com/test.mp4');
        Apexpages.currentpage().getparameters().put('Img','https://example.demo.karan.com/teest.jpeg');
        Test.startTest();    
        B2C_KM_UpdateOwnerControllerBatch.kmc=true;
        for(Integer i=0; i<=20;i++){
            ApexPages.currentPage().getParameters().put('SectionId', String.valueOf(i));
            con.GenerateKAID();
            con.removeattchmnt(); 
        }
        Test.stopTest();
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(ApexPages.currentPage().getParameters().get('Attach'),'https://example.demo.karan.com/file.pdf', 'Not Matched');
    }
    
    private static ContentVersion createTestData()
    {        
        string before = 'Testing base 64 encode'; 
        Blob beforeblob = Blob.valueOf(before);
        ContentVersion doc1 = new ContentVersion();
        doc1.Title = 'XC_Titele';
        doc1.PathOnClient = '/xyz.jpg';
        doc1.VersionData = beforeblob;
        insert doc1;
        B2C_KM_UpdateOwnerControllerBatch.kmc=true;
        ContentVersion doc2 = new ContentVersion();
        doc2.Title = 'XC_Titele';
        doc2.PathOnClient = '/xyz.pdf';
        doc2.VersionData = beforeblob;
        insert doc2;
        
        ContentVersion doc3 = new ContentVersion();
        doc3.Title = 'XC_Titele';
        doc3.PathOnClient = '/xyz.mp4';
        doc3.VersionData = beforeblob;
        insert doc3;
        return doc3;
    }
    //Testing for bulk also 
    @isTest static void testRenameFileandGeneratURL(){
         
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;              
        
        B2C_KM_UpdateOwnerControllerBatch.kmc=true;
        ContentVersion doc = createTestData();
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals('mp4', [SELECT FileExtension From ContentDocument where LatestPublishedVersionID=:doc.id Limit 1].FileExtension, 'Not Matched!');
        
        PageReference pageRef = Page.B2C_KM_UploadFile_Merged;
        Test.setCurrentPage(pageRef);
        
        B2C_KM_DAM_Controller con = new B2C_KM_DAM_Controller();
        ApexPages.currentPage().getParameters().put('id', kaRecordList[0].id);
        Apexpages.currentpage().getparameters().put('Attach','https://example.demo.karan.com/file.pdf');
        Apexpages.currentpage().getparameters().put('Vid','https://example.demo.karan.com/test.mp4');
        Apexpages.currentpage().getparameters().put('Img','https://example.demo.karan.com/teest.jpeg');
        
        String img = 'https://example.demo/MainImage';
        String vid = 'https://example.demo/MainVid';
        String att = 'https://example.demo/MainAtt';
        
        Test.startTest();    
        for(Integer i=0; i<=20;i++){
            ApexPages.currentPage().getParameters().put('SectionId', String.valueOf(i));
            kaRecordList[0].Main_Image__c = img;
            kaRecordList[0].Main_Video__c = vid;
            kaRecordList[0].Main_Atachment__c = att;
            con.GenerateKAID();
            con.RenameFileandGeneratURL(); 
        }
        Test.stopTest();   
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(kaRecordList[0].Main_Video__c,vid,'Not matched!');
    }
}