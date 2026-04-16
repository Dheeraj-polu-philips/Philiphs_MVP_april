@isTest(seeAllData=false)
public class B2C_PTP_FAQTriggerHandler_Test{

    @isTest static void test_InsertFAQ() {
        Test.startTest();
        Locale__c locObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='CMS Country Admin'][0].Id;
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        Group gp = B2C_UtilityClass.createPublicGroup();
        B2C_UtilityClass.addUserToGroup(gp,userObj);
        System.runAs(userObj){
        FAQ__c faqObj =  new FAQ__c();
        faqObj.Name='faq 1';
        faqObj.FAQ_Welcome_Title__c='welcome faq';
        faqObj.Locale__c= locObj.id;
        insert faqObj; 
        
        update faqObj;      
              
        delete faqObj;
        }
        Test.stopTest();
        
    }
}