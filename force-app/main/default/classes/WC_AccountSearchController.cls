public without sharing class WC_AccountSearchController {
    public String accountNumber { get; set; }

    public WC_AccountSearchController() {
        // Retrieve the 'accNum' parameter from the URL
        accountNumber = ApexPages.currentPage().getParameters().get('sapID');  
    }

    public PageReference findAccount() {
        try {
            // If accountNumber is provided in the URL
            if (!String.isEmpty(accountNumber)) {
                // Query Account using the account number
                Account acc = [SELECT Id FROM Account WHERE WC_SAP_Identification__c = :accountNumber and recordtype.developerName = 'Business_Account' LIMIT 1];
                // Redirect to Account detail page if found
                if (acc != null) {
                    PageReference accountPage = new PageReference('/' + acc.Id);
                    accountPage.setRedirect(true);
                    return accountPage;
                } else {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Account not found'));
                }
            } else {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'No Account Number provided in the URL'));
            }
        } catch (Exception e) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Account not found'));
        }
        return null;
    }
}