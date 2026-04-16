/*****
@Description :   This test class covers the code for class B2C_TW_GFEHandler.
@Author:         Saheli Pal
@Last Modified:  21/06/2021
*/
@isTest(seeAllData=false)
public class B2C_TW_GFEHandlerTest {
    static testMethod void meth1(){
        String userId = UserInfo.getUserId();
        
        Case ca = new Case();
        ca.Origin ='chat';
        ca.Additional_Information_MDR__c = true;
        insert ca;
        
        Task tsk = new Task();
        tsk.Subject = 'Good Faith Attempt Week 1';
        tsk.Status ='Completed';
        tsk.Type_of_Request__c = 'Product Return';
        tsk.Method_of_Contact__c = 'Letter';
        tsk.Product_Return_Expected__c ='Unable to contact consumer';
        tsk.OwnerId = userId;
        tsk.WhatId = ca.Id;
        insert tsk;
        
        try{
            Task tsk1 = new Task();
            tsk1.Subject = 'Good Faith Attempt Week 1';
            tsk1.Status ='Completed';
            tsk1.Type_of_Request__c = 'Product Return';
            tsk1.Method_of_Contact__c = 'Letter';
            tsk1.Product_Return_Expected__c ='Unable to contact consumer';
            tsk1.OwnerId = userId;
            tsk1.WhatId = ca.Id;
            insert tsk1;
        }
        catch(exception ex){
            Boolean expectedExceptionThrown =  ex.getMessage().contains('Script-thrown exception') ? true : false;
			System.assertEquals(expectedExceptionThrown, false);
        }
    }
        
        
}