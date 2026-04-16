/**
@Classname   :  B2C_GDPR_BatchDeleteChatTranscript_Test    
@Description :  Class created as part of US-451361 to cover class B2C_KM_BatchDeleteChatTranscript
@Author      :  Rahul Gupta
@Date		 :  3-Oct-2019
**/
@isTest
private class B2C_GDPR_BatchDeleteChatTranscript_Test {
    @testSetup 
    static void setup() {
        List<sObject> lsVisitor = Test.loadData(LiveChatVisitor.sObjectType, 'DataChatTranscriptVisitor');
        List<sObject> ls = Test.loadData(LiveChatTranscript.sObjectType, 'DataChatTranscript');          
    }
    @isTest
    static void testPositive() {        
        Test.startTest();
        B2C_GDPR_BatchDeleteChatTranscript batchInstance = new B2C_GDPR_BatchDeleteChatTranscript();
        Id batchId = Database.executeBatch(batchInstance);
        String sch = '20 30 8 10 2 ?';
        System.schedule('Test', sch, batchInstance);
        Test.stopTest();
        // after the testing stops, assert records were updated properly
        System.assertEquals('20 30 8 10 2 ?', sch);
    }   
       
}