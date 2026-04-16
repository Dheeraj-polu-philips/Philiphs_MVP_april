/** * File Name: B2C_disablePrivateMessagesTest
* Description : Test class for Disable Private Chatter Messages Trigger
* Copyright : Wipro Ltd. 
* * @author : Anjali Shukla
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
       03/22/2017  Anjali Shukla        Added new test methods
* */
@isTest(SeeAllData=true)
public class B2C_DisablePrivateMessagesTest {
 @isTest static void B2C_DisablePrivateMessagesTest()
 {
 Profile profile = [Select Id FROM Profile WHERE Name = 'System Administrator'];

    User sender = new User(Alias = 'unittest', Email='test@unittesting.com',
            EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US',
            LocaleSidKey='en_US', ProfileId = profile.Id,
            Title = 'Tester', FirstName = 'Test', LastName = 'Sender',
            TimeZoneSidKey='America/Los_Angeles', UserName='test@unittestingsender.com.philipsxcprod');
        insert sender;   

        User recipient = new User(Alias = 'unittest', Email='test@unittesting.com',
            EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US',
            LocaleSidKey='en_US', ProfileId = profile.Id,
            Title = 'Tester', FirstName = 'Test', LastName = 'Recipient',
            TimeZoneSidKey='America/Los_Angeles', UserName='test@unittestingrecipient.com.philipsxcprod');
        insert recipient;
       
     try{
        System.runAs(sender) {
            ConnectApi.ChatterMessage message = ConnectApi.ChatterMessages.sendMessage('test', recipient.Id);  
        }
     }
     catch(Exception e)
{
System.Assert(e.getMessage().contains('Private Messaging is disabled'));
}

}

}