/**
@Classname :       B2C_KM_AEMArticlePublicationBatchTest
@Description :     This class is Test class for B2C_KM_AEMArticlePublicationBatch.
@Author:           Sujit Nirkhe
@Modified : 22/01/2020 - Created
@Modified : 18/03/2021 - Modified - Piyush Sharma US1237492
**/
@istest
public class B2C_KM_AEMArticlePublicationBatchTest{
    @istest
    public static void createTestData(){
        AEM_Article_Publication_Check__c obj = new AEM_Article_Publication_Check__c();
        obj.Locale__c = 'en_US';
        obj.Article_Number__c = '000123';
        // US1237492
        obj.Status__c = 'New';
        insert obj;
    }
    @istest
    public static void testMethod1() {
        createTestData();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_AEMAPIMock ());
        B2C_KM_AEMArticlePublicationBatch sh1 = new B2C_KM_AEMArticlePublicationBatch();
        String sch = '0 0 23 * * ?'; 
        system.schedule('Test AEM API Batch', sch, sh1);
        Test.stopTest();
    }
}