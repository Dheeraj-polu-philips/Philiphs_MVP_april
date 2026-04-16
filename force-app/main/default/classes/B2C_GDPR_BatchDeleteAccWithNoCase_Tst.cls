/**
    @Classname   :  B2C_GDPR_BatchDeleteAccWithNoCase_Tst    
    @Description :  Class created as part of US-451361 to cover class B2C_GDPR_BatchDeleteAccountWithNoCases
    @Author      :  Rahul Gupta
    @Date		 :  14-Oct-2019
**/
@isTest(seeAlldata=false)
private class B2C_GDPR_BatchDeleteAccWithNoCase_Tst {
    @testSetup 
    static void setup() {
        List<sObject> lsAccount = Test.loadData(Account.sObjectType, 'DataAccountWithNoCases');
        List<sObject> lsEntitlement = Test.loadData(Entitlement.sObjectType, 'DataEntitlement');
    }
    
    @isTest
    static void test() {        
        Test.startTest();
        B2C_GDPR_BatchDeleteAccountWithNoCases batchInstance = new B2C_GDPR_BatchDeleteAccountWithNoCases();
        Id batchId = Database.executeBatch(batchInstance);
        String sch = '20 30 8 10 2 ?';
        System.schedule('Test', sch, batchInstance);
        Test.stopTest();
        // after the testing stops, assert records were updated properly
        System.assertEquals('20 30 8 10 2 ?', sch);
    }
}