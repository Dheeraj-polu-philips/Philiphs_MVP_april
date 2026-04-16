/**
@Classname		:	B2C_KM_Content_Writer_ChecklistTest
@Description	:	This class is written to cover B2C_KM_Content_Writer_Checklist class code.
@Author			:	Piyush Sharma - May 6, 2021
**/
@isTest
public class B2C_KM_Content_Writer_ChecklistTest {
    @testSetup static void setupTestData() {
        List<B2C_KM_Content_Writer_Checklist__c> cwCheckLists = new List<B2C_KM_Content_Writer_Checklist__c>();
        B2C_KM_Content_Writer_Checklist__c checkListWeb = new B2C_KM_Content_Writer_Checklist__c();
        checkListWeb.Check_List__c = 'Test';
        checkListWeb.Article_Type__c = 'Website';
        checkListWeb.Serial_No__c = 1;
        cwCheckLists.add(checkListWeb);
        
        B2C_KM_Content_Writer_Checklist__c checkListInternal = new B2C_KM_Content_Writer_Checklist__c();
        checkListInternal.Check_List__c = 'Test';
        checkListInternal.Article_Type__c = 'Internal';
        checkListInternal.Serial_No__c = 1;
        cwCheckLists.add(checkListInternal);
        
        insert cwCheckLists;  
    }
    
    public static testMethod void testWebsiteCheckList() {
        B2C_KM_Content_Writer_Checklist__c websiteCheckList = [SELECT
                                                               Id,
                                                               Article_Type__c,
                                                               Check_List__c,
                                                               Serial_No__c
                                                               FROM B2C_KM_Content_Writer_Checklist__c
                                                               WHERE Article_Type__c = :'Website'
                                                               LIMIT 1];
        Test.startTest();
        List<B2C_KM_Content_Writer_Checklist__c> articleCheckList = B2C_KM_Content_Writer_Checklist.WebsiteArticleCheckList();
        System.assertEquals('Test', articleCheckList[0].Check_List__c);
        Test.stopTest();  
    }
    
    public static testMethod void testInternalCheckList() {
        B2C_KM_Content_Writer_Checklist__c websiteCheckList = [SELECT
                                                               Id,
                                                               Article_Type__c,
                                                               Check_List__c,
                                                               Serial_No__c
                                                               FROM B2C_KM_Content_Writer_Checklist__c
                                                               WHERE Article_Type__c = :'Internal'
                                                               LIMIT 1];
        Test.startTest();
        List<B2C_KM_Content_Writer_Checklist__c> articleCheckList = B2C_KM_Content_Writer_Checklist.InternalArticleCheckList();
        System.assertEquals('Test', articleCheckList[0].Check_List__c);
        Test.stopTest(); 
    }
}