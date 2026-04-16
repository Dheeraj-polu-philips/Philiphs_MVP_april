/**
@Classname :       B2C_AssignToMeExtensionTest
@Description :     This test class is written to cover B2C_AssignToMe.
@Author:           Neha Garg
@Last Modified:    06/27/2014
**/


@isTest
public class B2C_AssignToMeExtensionTest {
    
    @isTest
    static void testCaseOwner() {
        String uniqueUsername = 'testUser' + UserInfo.getUserId() + Math.random() + '@example.com';
        
        // Create a test user with necessary permissions
        User testUser = new User(
            Alias = 'testuser',
            Email = 'testuser@example.com',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            Username = uniqueUsername,
            LastName = 'Test',
            UserRoleId = null,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;

        // Create a test case record
        System.runAs(testUser){
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New',
            Priority = 'High',
            Origin = 'Phone'
        );
        insert testCase;

        // Assign the test user as the owner of the case
        testCase.OwnerId = testUser.Id;
        update testCase;
        
        // Create a task related to the case
        Task testTask = new Task(
            WhatId = testCase.Id,
            OwnerId = testUser.Id,
            Status = 'Open',
            Subject = 'Follow up'
        );
        insert testTask;

        // Create a Visualforce page standard controller for Case
        ApexPages.StandardController controller = new ApexPages.StandardController(testCase);
        
        // Instantiate the extension class
        B2C_AssignToMeExtension extension = new B2C_AssignToMeExtension(controller);
        
        // Simulate calling the caseOwner method to change ownership
        Test.startTest();
        PageReference resultPage = extension.caseOwner();
        Test.stopTest();
        
        // Assert that the page reference is pointing to the case detail page
        System.assertEquals('/' + testCase.Id, resultPage.getUrl());
        
        // Verify that the case owner was updated to the current user
        Case updatedCase = [SELECT OwnerId FROM Case WHERE Id = :testCase.Id];
        System.assertEquals(testUser.Id, updatedCase.OwnerId);
        
        // Verify that the task owner has also been updated
        Task updatedTask = [SELECT OwnerId FROM Task WHERE Id = :testTask.Id];
        System.assertEquals(testUser.Id, updatedTask.OwnerId);
    }
}
     @isTest
    static void testNoEditAccess() {
        String uniqueUsername = 'testUser' + UserInfo.getUserId() + Math.random() + '@example.com';
        
        // Create a test user with necessary permissions
        User testUser = new User(
            Alias = 'testuser',
            Email = 'testuser@example.com',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Read Only' LIMIT 1].Id,
            Username = uniqueUsername,
            LastName = 'Test',
            UserRoleId = null,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;

        // Create a test case record
        System.runAs(testUser){
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New',
            Priority = 'High',
            Origin = 'Phone'
        );
        insert testCase;

        // Create a Visualforce page standard controller for Case
        ApexPages.StandardController controller = new ApexPages.StandardController(testCase);
        
        // Instantiate the extension class
        B2C_AssignToMeExtension extension = new B2C_AssignToMeExtension(controller);
        
        // Simulate calling the caseOwner method to change ownership
        Test.startTest();
        PageReference resultPage = extension.caseOwner();
        Test.stopTest();
        
        // Assert that the page reference is null due to no edit access
        System.assertEquals(null, resultPage);
        
        // Verify that the appropriate message was added
        Boolean messageFound = false;
        for (ApexPages.Message msg : ApexPages.getMessages()) {
            if (msg.getSummary().contains('You are not authorized to take the ownership for this case')) {
                messageFound = true;
                break;
            }
        }
        System.assert(messageFound);
    }
}


}