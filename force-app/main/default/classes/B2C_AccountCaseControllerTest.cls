@IsTest
private class B2C_AccountCaseControllerTest {

    @IsTest
    static void testWithNoTasks() {
       
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;

        // Act  
        Test.startTest();
        List<B2C_AccountCaseController.taskWrapperList> result = 
            B2C_AccountCaseController.getAccountCaseDetails(testAccount.Id);
        Test.stopTest();

        // Assert
        System.assertEquals(0, result.size(), 'Result should be empty');
    }

    @IsTest
    static void testWithSingleTask() {
        
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;
        
        Case testCase = new Case(AccountId=testAccount.Id);
        insert testCase;

        Task testTask = new Task(WhatId=testCase.Id, Subject='Call');
        insert testTask;

        // Act
        Test.startTest();
        List<B2C_AccountCaseController.taskWrapperList> result = 
            B2C_AccountCaseController.getAccountCaseDetails(testAccount.Id);
        Test.stopTest();

        // Assert
        System.assertEquals(1, result.size(), 'Result should have 1 task');
        System.assertEquals(testTask.Subject, result[0].subject, 'Task subject should match');
        System.assertEquals(testTask.Id, result[0].taskId, 'Task Id should match');
        System.assertEquals(testCase.Id, result[0].caseId, 'Case Id should match');
    }

    @IsTest
    static void testWithMultipleTasks() {
        
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;

        Case testCase1 = new Case(AccountId=testAccount.Id);
        insert testCase1;

        Case testCase2 = new Case(AccountId=testAccount.Id);  
        insert testCase2;

        Task task1 = new Task(WhatId=testCase1.Id, Subject='Call 1');
        insert task1;

        Task task2 = new Task(WhatId=testCase2.Id, Subject='Call 1');
        insert task2; 

        // Act
        Test.startTest();
        List<B2C_AccountCaseController.taskWrapperList> result =
            B2C_AccountCaseController.getAccountCaseDetails(testAccount.Id);
        Test.stopTest();

        // Assert
        System.assertEquals(2, result.size(), 'Result should have 2 tasks');
        
       
    }

    @IsTest
    static void testWithNullActivityDate() {
        
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;

        Case testCase = new Case(AccountId=testAccount.Id);
        insert testCase;

        Task testTask = new Task(WhatId=testCase.Id, Subject='Call', ActivityDate=null);
        insert testTask;

        // Act
        Test.startTest();
        List<B2C_AccountCaseController.taskWrapperList> result =
            B2C_AccountCaseController.getAccountCaseDetails(testAccount.Id);
        Test.stopTest();

        // Assert
        System.assertEquals(1, result.size(), 'Result should have 1 task');
        System.assertEquals(null, result[0].activityDate, 'Activity Date should be null');
    }
}