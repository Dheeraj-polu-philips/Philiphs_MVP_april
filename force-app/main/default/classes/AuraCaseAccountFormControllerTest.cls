/**
 * Created by Shanvi Kayal on 15.09.2024 (US3540479)
 */

@isTest
private class AuraCaseAccountFormControllerTest {

    @IsTest
    static void testSaveAccount() {
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];

        System.runAs(usr) {
            Case c = new Case(Subject = 'Test Case');
            insert c;

            Test.startTest();

            Account newAcc = new Account(Name = 'Inserted via Controller');
            String insertPayload = JSON.serialize(newAcc);
            AuraCaseAccountFormController.saveAccount(c.Id, insertPayload);

            Account a = new Account(Name = 'test');
            insert a;
            String payload = JSON.serialize(a);
            AuraCaseAccountFormController.saveAccount(c.Id, payload);

            a.Name = 'test2';
            payload = JSON.serialize(a);
            AuraCaseAccountFormController.saveAccount(c.Id, payload);

            Test.stopTest();
        }
    }
}