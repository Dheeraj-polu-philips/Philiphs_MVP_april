/*
  @Author  : Hrishikesh Upadhye
* @Date : 19/06/2024
* @Project: Oral Health care
* @Description  : Test class for BP_ContactSubscriptionUpdateBatch. 
@Test Class : BP_ContactSubscriptionUpdateBatchTest
 * */
@isTest
public class BP_ContactSubscriptionUpdateBatchTest {

    public static String CRON_EXP = '0 0 0 ? * MON *';
    @testSetup static void setup() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcUser=BP_TestSetup.createUser('OHC', 'Integration User', pf.Id);
        insert ohcUser;
        
        System.runAs(ohcUser)
        {
            List<Account> accList=BP_TestSetup.bulkOhcAcc();
            insert accList;
            List<Contact> conList = new List<Contact>();
            conList.add(new Contact(LastName='Test Contact1',AccountId=accList[1].Id,Email='test@gmail.com',BP_Language__c='eng',BP_SubscriptionRequested__c=true));
            conList.add(new Contact(LastName='Test Contact2',AccountId=accList[1].Id,Email='test1@gmail.com',BP_Language__c='eng',BP_SubscriptionRequested__c=true));
            conList.add(new Contact(LastName='Test Contact3',AccountId=accList[1].Id,Email='test2@gmail.com',BP_Language__c='eng',BP_SubscriptionRequested__c=true));
        	insert conList;
            conList[0].BP_SubscriptionRequestedDate__c = date.today().addDays(-16);
            update conList[0];
        }
    }
    
    @isTest
    static void testMethod1()
    {
        Test.startTest();
		Database.executeBatch(new BP_ContactSubscriptionUpdateBatch(), 10);
        String jobId = System.schedule('ScheduledContactSubscriptionTest',
            CRON_EXP,
            new BP_ContactSubscriptionUpdateBatch());
        system.debug('JobId:--'+jobId);
        List<Contact> conList1 = [SELECT Id,BP_SubscriptionRequested__c,BP_IsSubscriptionLocked__c,BP_SubscriptionRequestedDate__c from Contact 
        							where BP_SubscriptionRequested__c=true and BP_IsSubscriptionLocked__c = true 
									and BP_SubscriptionRequestedDate__c < LAST_N_DAYS:15];
        System.assertEquals(1, conList1.size(), 'Contact exist before job has run');
        Test.stopTest();
        
    }
    
}