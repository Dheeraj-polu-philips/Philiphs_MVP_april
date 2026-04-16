/**
@Classname :       B2C_PTP_TriggerToFetchAttacmentUrlIDTest
@Description :     This class is the Test class for the B2C_PTP_TriggerToFetchAttacmentUrlID 
@author:           Prasun Dixit
@Last Modified:    14th Sept 2016
**/

@isTest(seeAllData=false)

public class B2C_PTP_TriggerToFetchAttacmentUrlIDTest{

    @isTest static Void test_ProductTestProductImage(){
    test.starttest();
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[1].Product_Imge_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update prodTest;
          System.assertNotEquals(null,prod[0].Id);
          List<Attachment> attachList=  B2C_UtilityClass.createAttachmentRecord(prodTest);
          test.stoptest();
    }
    
    //Below 9 method written to cover FetchReviewAttacmentUrlID method of attachment trigger for US306755 @Rahul Sharma
         @isTest static Void test_ProductTestRegReview2Image(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[0].Platform_Name_2__c = 'Review Image 2';
          update prodTest[0];
          List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
          List<Product_Test_Registration__c> ptrList= B2C_UtilityClass.createProductTestRegRecords(acList,prodTest);
          ptrList[0].Review_2_Image_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update ptrList[0];
          System.assertNotEquals(null,prod[0].Id);
         Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Review Image 2';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = ptrList[0].Id;
        attach.ContentType='image/html';
        insert attach;
       }
       @isTest static Void test_ProductTestRegReview3Image(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[0].Platform_Name_3__c = 'Review Image 3';
          update prodTest[0];
          List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
          List<Product_Test_Registration__c> ptrList= B2C_UtilityClass.createProductTestRegRecords(acList,prodTest);
          ptrList[0].Review_3_Image_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update ptrList[0];
          System.assertNotEquals(null,prod[0].Id);
         Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Review Image 3';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = ptrList[0].Id;
        attach.ContentType='image/html';
        insert attach;
       }
        @isTest static Void test_ProductTestRegReview4Image(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[0].Platform_Name_4__c = 'Review Image 4';
          update prodTest[0];
          List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
          List<Product_Test_Registration__c> ptrList= B2C_UtilityClass.createProductTestRegRecords(acList,prodTest);
          ptrList[0].Review_4_Image_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update ptrList[0];
          System.assertNotEquals(null,prod[0].Id);
         Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Review Image 4';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = ptrList[0].Id;
        attach.ContentType='image/html';
        insert attach;
       }  
        @isTest static Void test_ProductTestRegReview5Image(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[0].Platform_Name_5__c = 'Review Image 5';
          update prodTest[0];
          List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
          List<Product_Test_Registration__c> ptrList= B2C_UtilityClass.createProductTestRegRecords(acList,prodTest);
          ptrList[0].Review_5_Image_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update ptrList[0];
          System.assertNotEquals(null,prod[0].Id);
         Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Review Image 5';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = ptrList[0].Id;
        attach.ContentType='image/html';
        insert attach;
       }
       @isTest static Void test_ProductTestRegReview6Image(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[0].Platform_Name_6__c = 'Review Image 6';
          update prodTest[0];
          List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
          List<Product_Test_Registration__c> ptrList= B2C_UtilityClass.createProductTestRegRecords(acList,prodTest);
          ptrList[0].Review_6_Image_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update ptrList[0];
          System.assertNotEquals(null,prod[0].Id);
         Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Review Image 6';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = ptrList[0].Id;
        attach.ContentType='image/html';
        insert attach;
       }
       @isTest static Void test_ProductTestRegReview7Image(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[0].Platform_Name_7__c = 'Review Image 7';
          update prodTest[0];
          List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
          List<Product_Test_Registration__c> ptrList= B2C_UtilityClass.createProductTestRegRecords(acList,prodTest);
          ptrList[0].Review_7_Image_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update ptrList[0];
          System.assertNotEquals(null,prod[0].Id);
         Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Review Image 7';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = ptrList[0].Id;
        attach.ContentType='image/html';
        insert attach;
       }
       @isTest static Void test_ProductTestRegReview8Image(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[0].Platform_Name_8__c = 'Review Image 8';
          update prodTest[0];
          List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
          List<Product_Test_Registration__c> ptrList= B2C_UtilityClass.createProductTestRegRecords(acList,prodTest);
          ptrList[0].Review_8_Image_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update ptrList[0];
          System.assertNotEquals(null,prod[0].Id);
         Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Review Image 8';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = ptrList[0].Id;
        attach.ContentType='image/html';
        insert attach;
       }
       @isTest static Void test_ProductTestRegReview9Image(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[0].Platform_Name_9__c = 'Review Image 9';
          update prodTest[0];
          List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
          List<Product_Test_Registration__c> ptrList= B2C_UtilityClass.createProductTestRegRecords(acList,prodTest);
          ptrList[0].Review_9_Image_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update ptrList[0];
          System.assertNotEquals(null,prod[0].Id);
         Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Review Image 9';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = ptrList[0].Id;
        attach.ContentType='image/html';
        insert attach;
       }
       
       @isTest static Void test_ProductTestRegReview10Image(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[0].Platform_Name_10__c = 'Review Image 10';
          update prodTest[0];
          List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
          List<Product_Test_Registration__c> ptrList= B2C_UtilityClass.createProductTestRegRecords(acList,prodTest);
          ptrList[0].Review_10_Image_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update ptrList[0];
          System.assertNotEquals(null,prod[0].Id);
         Attachment attach = new Attachment();
        attach.Name='Unit Test Attachment';
        attach.Description ='Review Image 10';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId = ptrList[0].Id;
        attach.ContentType='image/html';
        insert attach;
       }
        @isTest static Void test_ProductTestTNC(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
           List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[1].Product_Imge_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
          update prodTest;
          System.assertNotEquals(null,prod[0].Id);
          List<Attachment> attachList=  B2C_UtilityClass.createAttachmentTNCRecord(prodTest);
    }
    
            @isTest static Void test_ProductTestManualOnChange(){
    
          List<Product2> prod= B2C_UtilityClass.createProductRecord();
          System.assertNotEquals(null,prod);
          B2C_PTP_checkRecursiveExecution.isFirstExecution = false;
          RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'Unknown_Products' limit 1];
          List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          prodTest[1].RecordTypeId = PtestRec.Id;
          update prodTest;
          System.assertNotEquals(null,prod[0].Id);
    }

}