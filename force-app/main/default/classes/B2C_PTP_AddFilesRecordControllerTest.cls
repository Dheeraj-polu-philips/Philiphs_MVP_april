/*
 * Created by: Nitesh Mishra
 * Code coverage: 93%
 * This class will cover the code coverage of B2C_PTP_AddFilesRecordController class
 *  
 */
@isTest(seeAllData=false)
public class B2C_PTP_AddFilesRecordControllerTest {
    
    @isTest static Void testMethod1(){
       // list<string> type = new list<string>{'ABC.mp4','text'};
            list<Contentversion> contentVer = new list<Contentversion> ();
        for(integer i = 0; i<2 ; i++){
            Contentversion  cv = new Contentversion(Title = 'ABC', PathOnClient = 'text', VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'));
            contentVer.add(cv);
            
        }
        insert contentVer;
        list<ContentVersion> cvList = [select id,ContentDocumentId from ContentVersion]; 
        
        PageReference pageRef = Page.B2C_PTP_AddFilesRecord;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);        
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
            
            Test.setCurrentPage(pageRef);
            
            pageRef.getParameters().put('id',listProductTest[0].id);
            map<Id,Id> mapContentVerIdAndContantDocId = new map<Id,Id>();
            for(ContentVersion cv1 : cvList){
                mapContentVerIdAndContantDocId.put(cv1.Id,cv1.ContentDocumentId);
            }
            list<ContentDocumentLink> clList = new list<ContentDocumentLink>();
            for(ContentVersion cv : cvList){
                ContentDocumentLink cl = new ContentDocumentLink();
                cl.ContentDocumentId= mapContentVerIdAndContantDocId.get(cv.Id);
                cl.LinkedEntityId=listProductTest[0].id;
                cl.Sharetype='V';
                cl.Visibility='AllUsers';
                clList.add(cl);  
            }
            
            insert clList;
            FeedItem feed = new FeedItem (
                ParentId = listProductTest[0].id,
                Body = 'Hello',
                RelatedRecordId = cvList[0].id
            );
            insert feed;
            test.startTest();
            B2C_PTP_AddFilesRecordController controller = new B2C_PTP_AddFilesRecordController();
            //system.debug('ni..'+[select id,ContentDocumentId from ContentVersion]);
            controller.delFileRecord = clList[0].ContentDocumentId;
            //controller.checkNewFileInsert();
            controller.removeFileRecord();
            integer count = [select id from ContentDocument where id =:clList[0].ContentDocumentId ].size();
            system.assertEquals(0, count);
            controller.removeFileRecord();
            test.stopTest();
            
            
        }
    }
    
}