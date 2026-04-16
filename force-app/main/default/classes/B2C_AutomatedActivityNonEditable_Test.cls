/*===================================================================================
* Class :          	B2C_AutomatedActivityNonEditable_Test 
* Author :          Anshuman Pratap Singh
* Version :         1.0
* Description :     US3060004 - XCARE Simplification : Case Activity - Activity Type to be Non-Edited
* Created Date :    24-April-2024
* Iteration :       1
* class:           B2C_AutomatedActivityNonEditable
* Date Modified             Modified By             Description of the update

==================================================================================*/
@isTest(seeAllData=false)
public class B2C_AutomatedActivityNonEditable_Test {
    
    @testSetup static void setup(){
        Case cs = new Case();
        cs.Status = 'In Progress';
        cs.Origin = 'Phone';
        insert cs;
        
        Task tsk = new Task();
        tsk.Status='Completed';
        tsk.Type='Email Inbound';
        tsk.Automated_Activity__c=true;
        tsk.WhatId = cs.Id;
        insert tsk;
        
    }
    @isTest static void checkActivity(){
        
        // Create a unique UserName
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        // This code runs as the system user
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id,
                          TimeZoneSidKey='America/Los_Angeles',
                          UserName=uniqueUserName);
        insert u;
        
        System.runAs(u){
            
            Task tskRecord=[Select Id,Type from Task where Type='Email Inbound'];
            tskRecord.Type='Other';
            
            Test.startTest();
            
            try{
                update tskRecord;
                
            }
            catch(DMlException e){
                String errorMessage='Automated activity is non-editable';
                System.assertEquals(errorMessage,e.getDMlMessage(0),'Unexpected error message');
            }
            Test.stopTest();
        }
    }
    
    
    
    
}