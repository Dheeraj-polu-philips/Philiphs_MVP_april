/*===================================================================================
* Class :          	B2C_ActivityInteractionDetails 
* Author :          Srijan Saurya 
* Version :         1.0
* Description :     US1409956 - Conversion and insert/update of fields coming form Genesys in interation details on Task
* Created Date :    26-June-2021
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@istest 
public class B2C_ActivityInteractionDetails_Test {
    @testSetup static void setupMethod(){
        Case cs = new Case();
        cs.Status = 'In Progress';
        cs.Origin = 'Phone';
        insert cs;
        
        Task tsk = new Task();
        tsk.status = 'In Progress';
        tsk.Type = 'Call';
        tsk.CTI_Start_Time__c = 'Mon Jun 28 2021 16:46:13 GMT+0530 (India Standard Time)';
        tsk.WhatId = cs.Id;
        insert tsk;
        
        Task tsk1 = new Task();
        tsk1.status = 'In Progress';
        tsk1.Type = 'Call';
        tsk1.CTI_Start_Time__c = 'Mon Jul 28 2021 16:48:13 GMT+0530 (India Standard Time)';
        tsk1.WhatId = cs.Id;
        insert tsk1;
        
        Task tsk2 = new Task();
        tsk2.status = 'In Progress';
        tsk2.Type = 'Call';
        tsk2.CTI_Start_Time__c = 'Mon Aug 28 2021 16:48:13 GMT+0530 (India Standard Time)';
        tsk2.WhatId = cs.Id;
        insert tsk2;
        
        Task tsk3 = new Task();
        tsk3.status = 'In Progress';
        tsk3.Type = 'Call';
        tsk3.CTI_Start_Time__c = 'Mon Sep 28 2021 16:48:13 GMT+0530 (India Standard Time)';
        tsk3.WhatId = cs.Id;
        insert tsk3;
        
        Task tsk4 = new Task();
        tsk4.status = 'In Progress';
        tsk4.Type = 'Call';
        tsk4.CTI_Start_Time__c = 'Mon Apr 28 2021 16:48:13 GMT-0700 (Pacific Daylight Time)';
        tsk4.WhatId = cs.Id;
        insert tsk4;
        
        Task tsk5 = new Task();
        tsk5.status = 'In Progress';
        tsk5.Type = 'Call';
        tsk5.CTI_Start_Time__c = 'Mon Dec 28 2021 16:48:13 GMT-0700 (Pacific Daylight Time)';
        tsk5.WhatId = cs.Id;
        insert tsk5;
        
    }
    
    @istest static void insertInterationDetailTestMethod(){
        Test.startTest();
        Task tsk = [SELECT ID, status, Type, CTI_Start_Time__c,Start_Time__c, CTI_Disconnect_Time__c FROM Task Where Type = 'Call' Limit 1];
        
        List<Task> tskList = new List<Task>();
        tskList.add(tsk);
        
        
        B2C_ActivityInteractionDetails.insertInterationDetail(tskList);
        System.assertNotEquals(null, tsk.Start_Time__c);
        Test.stopTest();
        
    }
    @istest static void updateInterationDetailTestMethod(){
        Test.startTest();
        Task tsk = [SELECT ID, status, Type, CTI_Start_Time__c, Disconnect_time__c, CTI_Disconnect_Time__c FROM Task Where Type = 'Call' Limit 1];
        tsk.CTI_Disconnect_Time__c = 'Tue Jun 16 2021 09:52:03 GMT+0530 (India Standard Time)';
        List<Task> tskList = new List<Task>();
        tskList.add(tsk);
        
        update tskList;
        
        Task tsk1 = new Task();
        tsk1.id = tsk.Id;
        tsk1.CTI_Disconnect_Time__c = 'Tue Dec 16 2021 09:52:03 GMT-0700 (Pacific Daylight Time)';
        List<Task> tskList1 = new List<Task>();
        tskList1.add(tsk1);
        
        update tskList1;
        
        Task tskup = [SELECT ID, status, Type, CTI_Start_Time__c, Disconnect_time__c, CTI_Disconnect_Time__c FROM Task Where Type = 'Call' Limit 1];
       
        
       
        B2C_ActivityInteractionDetails.updateInterationDetail(tskList);
        System.assertNotEquals(null, tskup.Disconnect_time__c);
        Test.stopTest();
        
    }
}