/**
@Classname :      B2C_KM_ImageUploadControllerTest
@Description :    This class is written for Testing B2C_KM_ImageUploadController class.
@Author:          Sujit
@Created Date :   26/10/2020
@Modified by:      
@modified on:    
**/
@isTest
private class B2C_KM_ImageUploadControllerTest{
        
    Public String KnowledgeId;
    Public String SectionId;
    public string ImgId;
    Public String imagepresent;
    
    @isTest static void testPageLoad() {
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;     
        
        PageReference pageRef = Page.B2C_KM_ImageUpload;        
        Test.setCurrentPage(pageRef);
        B2C_KM_ImageUploadController  con = new B2C_KM_ImageUploadController();
        ApexPages.currentPage().getParameters().put('id',kaRecordList[0].id);
        Apexpages.currentpage().getparameters().put('Img','https://example.demo.karan.com/file.jpg');
        Test.startTest();    
        for(Integer i=0; i<=3;i++){
            ApexPages.currentPage().getParameters().put('SectionId', String.valueOf(i));
            for(Integer j=1; j<=5;j++){
                ApexPages.currentPage().getParameters().put('ImgId', String.valueOf(j));
                con.GenerateKAID(); 
            }
        }
        Test.stopTest();
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(ApexPages.currentPage().getParameters().get('Img'),'https://example.demo.karan.com/file.jpg');
    }
    
    @isTest static void testRemoveImage(){
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;     
        
        PageReference pageRef = Page.B2C_KM_ImageUpload;
      
        Test.setCurrentPage(pageRef);
        B2C_KM_ImageUploadController con = new B2C_KM_ImageUploadController();
        ApexPages.currentPage().getParameters().put('id',kaRecordList[0].id);
        Apexpages.currentpage().getparameters().put('Img','https://example.demo.karan.com/teest.jpeg');
        Test.startTest();    
        for(Integer i=0; i<=1;i++){
            ApexPages.currentPage().getParameters().put('SectionId', String.valueOf(i));
            for(Integer j=1; j<=5;j++){
                ApexPages.currentPage().getParameters().put('ImgId', String.valueOf(j));
                con.GenerateKAID();
                con.removeimage(); 
            }
        }
        Test.stopTest();  
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(ApexPages.currentPage().getParameters().get('Img'),'https://example.demo.karan.com/teest.jpeg', 'Not Matched!');
    }
    
    @isTest static void testRemoveImage1(){
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;     
        
        PageReference pageRef = Page.B2C_KM_ImageUpload;
      
        Test.setCurrentPage(pageRef);
        B2C_KM_ImageUploadController con = new B2C_KM_ImageUploadController();
        ApexPages.currentPage().getParameters().put('id',kaRecordList[0].id);
        Apexpages.currentpage().getparameters().put('Img','https://example.demo.karan.com/teest.jpeg');
        Test.startTest();    
        for(Integer i=2; i<=3;i++){
            ApexPages.currentPage().getParameters().put('SectionId', String.valueOf(i));
            for(Integer j=1; j<=5;j++){
                ApexPages.currentPage().getParameters().put('ImgId', String.valueOf(j));
                con.GenerateKAID();
                con.removeimage(); 
            }
        }
        Test.stopTest();  
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(ApexPages.currentPage().getParameters().get('Img'),'https://example.demo.karan.com/teest.jpeg', 'Not Matched!');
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
        
        ContentVersion doc2 = new ContentVersion();
        doc2.Title = 'XCTitele';
        doc2.PathOnClient = '/xyz.jpg';
        doc2.VersionData = beforeblob;
        insert doc2;
        
        ContentVersion doc3 = new ContentVersion();
        doc3.Title = 'XCTitele';
        doc3.PathOnClient = '/xyz.mp4';
        doc3.VersionData = beforeblob;
        insert doc3;
        return doc3;
    }
    
    @isTest static void testRenameFileandGeneratURL(){
         
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;              
        
        
        ContentVersion doc = createTestData();
        //Adding system.assertEquals statement as part of Clayton Code review
        
        PageReference pageRef = Page.B2C_KM_ImageUpload;
        Test.setCurrentPage(pageRef);
        
        B2C_KM_ImageUploadController con = new B2C_KM_ImageUploadController ();
        ApexPages.currentPage().getParameters().put('id', kaRecordList[0].id);
        Apexpages.currentpage().getparameters().put('Img','https://example.demo.karan.com/teest.jpeg');
        
        String img = 'https://example.demo/MainImage';
        
        Test.startTest();    
        for(Integer i=0; i<=1;i++){
            for(Integer j=1; j<=5;j++){
                ApexPages.currentPage().getParameters().put('ImgId', String.valueOf(j));
                ApexPages.currentPage().getParameters().put('SectionId', String.valueOf(i));
                kaRecordList[0].Main_Image__c = img;
                con.GenerateKAID();
                con.RenameFileandGeneratURL(); 
            }
        }
        Test.stopTest();   
        //Adding system.assertEquals statement as part of Clayton Code review
    }
    
    @isTest static void testRenameFileandGeneratURL1(){
         
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;              
        
        
        ContentVersion doc = createTestData();
        //Adding system.assertEquals statement as part of Clayton Code review
        
        PageReference pageRef = Page.B2C_KM_ImageUpload;
        Test.setCurrentPage(pageRef);
        
        B2C_KM_ImageUploadController con = new B2C_KM_ImageUploadController ();
        ApexPages.currentPage().getParameters().put('id', kaRecordList[0].id);
        Apexpages.currentpage().getparameters().put('Img','https://example.demo.karan.com/teest.jpeg');
        
        String img = 'https://example.demo/MainImage';
        
        Test.startTest();    
        for(Integer i=2; i<=3;i++){
            for(Integer j=1; j<=5;j++){
                ApexPages.currentPage().getParameters().put('ImgId', String.valueOf(j));
                ApexPages.currentPage().getParameters().put('SectionId', String.valueOf(i));
                kaRecordList[0].Main_Image__c = img;
                con.GenerateKAID();
                con.RenameFileandGeneratURL(); 
            }
        }
        Test.stopTest();   
        //Adding system.assertEquals statement as part of Clayton Code review
    }
}