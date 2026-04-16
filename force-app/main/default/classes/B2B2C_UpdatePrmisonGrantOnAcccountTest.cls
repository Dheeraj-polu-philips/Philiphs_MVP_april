@isTest
private class B2B2C_UpdatePrmisonGrantOnAcccountTest {
    
    Public Static User accountOwnerUser; //System Administrator user
    
    /*****method to create TestSetup data ****/
    @testSetup 
    static void setupTestData(){
        //create Administrator User  
        accountOwnerUser = B2B2C_TestDataUtility.createAdminUser();
        accountOwnerUser.UserName= 'testAdminAssetStausUpdate@xcp.com';
        insert accountOwnerUser;
       
        System.runAs ( accountOwnerUser ) {
            // Insert Person Account   
            Account testPersonAccount = B2B2C_TestDataUtility.getPersonAccount();
            testPersonAccount.Lastname = 'testPermUpdate';
            insert testPersonAccount;
            system.debug('testPersonAccount....'+testPersonAccount);
            
            Case ctest = new Case(RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId(),
                                  //AssetId = assetList[i].Id,
                                  AccountId = testPersonAccount.Id,
                                  Origin = 'Phone',
                                  Case_Domain__c = 'CARE',
                                  Case_Type__c = 'Promo/MyPhilips',
                                  Case_Reason__c = 'Registration',
                                  Status = 'In Progress');
            insert ctest;
            
            LiveChatVisitor visitor = new LiveChatVisitor();
     		insert visitor;
            LiveChatTranscript lct = new LiveChatTranscript(FirstName__c = 'Test Name', 
                                                            LiveChatVisitorId = visitor.id, 
                                                            CaseId = ctest.Id, 
                                                            perm_Grant__c = true);
        	insert lct;
        }   
    }
    
    static testMethod void testPermGranted() {
        
        Test.startTest();
        List<LiveChatTranscript> chatTranscriptList = [SELECT Id FROM LiveChatTranscript];
        List<Id> livechatId = new List<Id>();
        for(LiveChatTranscript ct : chatTranscriptList) {
            livechatId.add(ct.Id);
        }
        
        B2B2C_UpdatePrmisonGrantOnAcccount.sendPdfProcessBuilder(livechatId);
        
        Test.stopTest();
        
        List<Account> accList = [SELECT Id, Permission_Granted__c FROM Account];
        Assert.areEqual('Opt In', accList[0].Permission_Granted__c, 'Permission not granted');
    }

}