@isTest
private class Test_Batch_DFGAssignnPermissions {
	
	@isTest static void test_method_one() {


        Test.startTest();

        String aQuery = 'select Id, Name, Country FROM User WHERE IsActive = TRUE and profile.UserLicense.Name = \'salesforce\'';
        Batch_DFGAssignPermissions batch = new Batch_DFGAssignPermissions();
        batch.query = aQuery;
        batch.command = 'add';
        Id batchJobId = Database.executeBatch(batch, 2);
 
        system.assertequals(batch.command,'add');
        
        batch.params = new Map<String,String>();
        batch.params.put('UserField__c', 'Country');
        batch.params.put('SimpleAccess__c','DFGPermissionsOther');
        batch.params.put('TokenizationAccess__c','DFGPermissionsRus');
        batchJobId = Database.executeBatch(batch, 2);

	DFGPermissions__c permissionsSettings = new DFGPermissions__c(name='Param',UserField__c = 'Country', TokenizationAccess__c='DFGPermissionsRus', SimpleAccess__c='DFGPermissionsOther');
	insert permissionsSettings;

	TokenizationSettings__c tokenSettings = new TokenizationSettings__c(name='Param',SignLocalization__c='ru');
	insert tokenSettings;



        batchJobId = Database.executeBatch(batch, 2);
        batch.command = 'del';
        batchJobId = Database.executeBatch(batch, 2);

        Test.stopTest();

	} 
}