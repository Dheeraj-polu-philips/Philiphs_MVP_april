/**
@Class Name:       B2C_AI_AttachmentController_Test 
@Description :     This class used for test coverage of B2C_AI_AttachmentController.
@Author:           Shrivatsa
@Last Modified:    02/Oct/2025   
**/

@IsTest
private class B2C_AI_AttachmentController_Test {

    // Creates and links a ContentVersion to the parent record
    private static ContentVersion makeVersion(Id parentId, String title, String ext) {
        ContentVersion cv = new ContentVersion(
            Title = title,
            PathOnClient = title + '.' + ext,
            VersionData = Blob.valueOf('data ' + title),
            FirstPublishLocationId = parentId
        );
        insert cv;
        return cv;
    }

    @IsTest
    static void testInitialFetchPositive() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Account a = new Account(Name = 'Parent A');
        insert a;

        makeVersion(a.Id, 'FileOne', 'jpg');
        makeVersion(a.Id, 'FileTwo', 'pdf');

        Test.startTest();
        List<B2C_AI_AttachmentController.ImageDTO> results =
            B2C_AI_AttachmentController.getRecentImages(a.Id, null);
        Test.stopTest();

        System.assertEquals(2, results.size(), 'Expect two files');
        System.assertNotEquals(null, results[0].contentVersionId);
    }
    }
    @IsTest
    static void testLastFetchedPositive() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Account a = new Account(Name = 'Parent B');
        insert a;

        ContentVersion first = makeVersion(a.Id, 'BaseFile', 'png');

        // Baseline CreatedDate
        Datetime baseline = [
            SELECT ContentDocument.LatestPublishedVersion.CreatedDate
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :a.Id
              AND ContentDocument.LatestPublishedVersionId = :first.Id
            LIMIT 1
        ].ContentDocument.LatestPublishedVersion.CreatedDate;

        // Newer file
        makeVersion(a.Id, 'FileTwo', 'txt');

        Test.startTest();
        List<B2C_AI_AttachmentController.ImageDTO> newer =
            B2C_AI_AttachmentController.getRecentImages(a.Id, baseline);
        Test.stopTest();
       }
    }
}