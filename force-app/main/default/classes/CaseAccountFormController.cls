public with sharing class CaseAccountFormController {

    @AuraEnabled
    public static String updateCaseWithAccountId(Id accountId, Id caseId) {
        Case retrievedCase = [SELECT Id, AccountId, ContactId FROM Case WHERE Id =: caseId];
        Account acc = [SELECT Id, PersonContactId FROM Account WHERE Id =: accountId];
        retrievedCase.AccountId = accountId;
        retrievedCase.ContactId = acc.PersonContactId;
        update retrievedCase;

        return retrievedCase.ContactId;
    }
}