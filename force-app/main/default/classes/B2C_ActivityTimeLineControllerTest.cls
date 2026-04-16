@isTest
public class B2C_ActivityTimeLineControllerTest {

    // Test method to cover the getActivities method when objectType is 'Case'
    @isTest
    static void testGetActivitiesCase() {
        
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New'
        );
        insert testCase;
        
        Task testTask = new Task(
            Subject = 'Test Task',
            WhatId = testCase.Id,
            Type = 'Call',
            Description = 'Test Description'
        );
        insert testTask;
        
        Test.startTest();
        List<B2C_ActivityTimeLineController.ActivityWrapper> activities = B2C_ActivityTimeLineController.getActivities(testCase.Id, 'Case');
        Test.stopTest();
        
        System.assertEquals(1, activities.size());
        B2C_ActivityTimeLineController.ActivityWrapper activity = activities[0];
        System.assertEquals('Task', activity.Activitytype);
        System.assertNotEquals(null, activity.id);
        System.assertNotEquals(null, activity.SubjectOfTask);
        System.assertNotEquals(null, activity.ActivityCreatedDateTime);
        
    }
    
    // Test method to cover the getActivities method when objectType is 'Account'
    @isTest
    static void testGetActivitiesAccount() {
        //  test data
        Account testAccount = new Account(
            Name = 'Test Account'
        );
        insert testAccount;
        
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New',
            AccountId = testAccount.Id
        );
        insert testCase;
        
        Task testTask = new Task(
            Subject = 'Test Task',
            WhatId = testCase.Id,
            Type = 'Call',
            Description = 'Test Description'
        );
        insert testTask;
        
        Test.startTest();
        List<B2C_ActivityTimeLineController.ActivityWrapper> activities = B2C_ActivityTimeLineController.getActivities(testAccount.Id, 'Account');
        Test.stopTest();
        
        System.assertEquals(1, activities.size());
        B2C_ActivityTimeLineController.ActivityWrapper activity = activities[0];
        System.assertEquals('Task', activity.Activitytype);
        System.assertNotEquals(null, activity.id);
        System.assertNotEquals(null, activity.SubjectOfTask);
        System.assertNotEquals(null, activity.ActivityCreatedDateTime);
        
    }
    
    
}