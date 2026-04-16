/****************************************************************************************
* Create By     :   Rohit Anand
* Create Date   :   11-August- 2020
*			US	:   825013
* Description   :   Test class for ContentDocumentLinkTrigger.

* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Rohit				27-August-2020       Created
    * Shanvi            27-11-2025           US4045088  ATHR issues and code coverage increase
*****************************************************************************************/ 
@isTest
public class ContentDocumentLinkTriggerTest {
    @isTest static void test_getProductTestFile121(){
        
        list<Contentversion> contentVer = new list<Contentversion> ();
        for(integer i = 0; i<2 ; i++){
            Contentversion  cv = new Contentversion(Title = 'ABC', PathOnClient = 'ABC.mp4', VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'));
            contentVer.add(cv);
        }
        insert contentVer;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);        
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        list<user> userList = [select id from user where profileId=: profileId and isactive = true limit 1];
        User userObj;
        if(userList.size() == 0){
            userObj = B2C_UtilityClass.createUserRecord(profileId);        
        }
        else{
            userObj = userList[0];
        }
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecordsTest1(listProducts);
            list<ContentDocumentLink> clList = new list<ContentDocumentLink>();
            list<ContentDocumentLink> clList1 = new list<ContentDocumentLink>();

            Lead ld= new Lead();
            ld.Lastname= 'Rohit Test lead 001';
            insert ld;
            
            lead ld1= new Lead();
            ld1.id= ld.id;
            ld1.SRC_Agent_Last_Modified__c=system.now();
            ld1.SRC_Activity_Type__c= 'Notes is Updated';
            update ld1;  
            
            // Bulk query ContentVersion to avoid SOQL-in-loop ATHR violation
            Set<Id> contentVersionIds = new Set<Id>();
            for(ContentVersion cv : contentVer){
                contentVersionIds.add(cv.Id);
            }
            Map<Id, ContentVersion> contentVersionMap = new Map<Id, ContentVersion>(
                [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :contentVersionIds]
            );
            
            for(ContentVersion cv : contentVer){               
                
                ContentDocumentLink cl = new ContentDocumentLink();
                cl.ContentDocumentId = contentVersionMap.get(cv.Id).ContentDocumentId;
                cl.LinkedEntityId=ld.id;
                cl.Sharetype='V';
                cl.Visibility='AllUsers';
                clList.add(cl);
               
            }
            insert clList;
            
            
            ContentDocumentLink cl1 = new ContentDocumentLink();
            cl1.id= clList[0].id;
            clList1.add(cl1);
            update clList1;
            
            
            FeedItem feed = new FeedItem (
                ParentId = listProductTest[0].id,
                Body = 'Hello',
                RelatedRecordId = contentVer[0].id
            );
            insert feed;
            test.startTest();
            String prodTest = String.valueOf(listProductTest[0].id);
            B2C_PTP_ProductTestController.getProductTestFile(prodTest,'2');
            prodTest = String.valueOf(listProductTest[3].id);
            B2C_PTP_ProductTestController.getProductTestFile(prodTest,'2');             
            prodTest = String.valueOf(listProductTest[1].id);            
            B2C_PTP_ProductTestController.getProductTestFile(prodTest,'1');
            test.stopTest();
        }
      
        
    }
    @isTest
static void test_LinkedIdAdd_CaseBranch() {

    // 1. Create a dummy file (ContentVersion)
    ContentVersion cv = new ContentVersion(
        Title = 'CaseFile',
        PathOnClient = 'CaseFile.pdf',
        VersionData = Blob.valueOf('abc')
    );
    insert cv;

    Id docId = [
        SELECT ContentDocumentId
        FROM ContentVersion
        WHERE Id = :cv.Id
    ].ContentDocumentId;

    // 2. Create Case (prefix 500)
    Case c = new Case(Subject = 'Case for trigger');
    insert c;

    // 3. Get a valid running user
    User usr = [
        SELECT Id
        FROM User
        WHERE Id = :UserInfo.getUserId()
        LIMIT 1
    ];

    // 4. Run as a valid user → triggers will fire under correct permissions
    System.runAs(usr) {
        Test.startTest();

        // 5. Insert CDL linked to Case → hits linkedId.add() branch
        insert new ContentDocumentLink(
            ContentDocumentId = docId,
            LinkedEntityId = c.Id,      // This is the key part that hits the branch
            ShareType = 'V',
            Visibility = 'AllUsers'
        );

        Test.stopTest();
    }
}



}