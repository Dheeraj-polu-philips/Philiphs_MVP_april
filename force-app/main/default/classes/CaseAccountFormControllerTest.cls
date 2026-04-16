@IsTest
public with sharing class CaseAccountFormControllerTest {
    @IsTest
    private static void updateCaseWithAccountIdTest() {
        Case c = new Case(
                Status = 'Open'
        );
        insert c;

        Account a = new Account(
                LastName = 'Test',
                FirstName = 'Test'
        );
        insert a;

        CaseAccountFormController.updateCaseWithAccountId(a.Id, c.Id);
    }
}