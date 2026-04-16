/*****
This test class covers the code for trigger EmailToCaseMarketplace
*/
@isTest(seeAllData=false)
public class EmailToCaseMarketplaceHandlerTest {
    static testMethod void meth1(){
        CountrySettings__c cs = new CountrySettings__c();
        cs.Name='amazon.de';
        cs.Country__c = 'Germany';
        cs.MarketPlace__c = 'Amazon';
        cs.Origin__c = '3MP Email';
        cs.QueueId__c = 'AMAZON 3P Marketplace DE';
        cs.ToAddress__c = 'amazontosalesforcede@philips.com';
        insert cs;
        
        Case ca = new Case();
        ca.Home_Country__c = cs.Country__c;
        ca.Marketplace__c = cs.MarketPlace__c;
        ca.Origin = cs.Origin__c;
        ca.OwnerId = [select Name,Id from Group where Type = 'Queue' AND NAME='AMAZON 3P Marketplace DE'].Id;
        insert ca;
        
        EmailMessage[] newEmail = new EmailMessage[0];
        newEmail.add(new EmailMessage(FromAddress = 'test123@marketplace.amazon.de', Incoming = True, ToAddress= 'amazontosalesforcede@philips.com', Subject = 'Test Email', TextBody = 'Hello!!', ParentId = ca.Id)); 
		insert newEmail;
        
        Id recordId = ca.Id;
        
        Case c1 = new Case();
        c1 = [select id, Origin from Case where id=:recordId];
        
        system.assertEquals('3MP Email', c1.Origin);
    }
}