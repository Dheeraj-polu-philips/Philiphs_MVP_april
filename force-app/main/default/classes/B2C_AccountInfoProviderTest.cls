@isTest
private class B2C_AccountInfoProviderTest {
    
 static testmethod void testAccountLegacyInfo(){
    Account acc = new Account();
    acc.Legacy_Id_2__c = '123456';
    acc.Legacy_Id__c = '987654';
    acc.FirstName = 'SOAP';
    acc.LastName = 'Test';
    insert acc;
    Test.startTest();
    Account respAcc = B2C_AccountInfoProvider.getAccountIdIfo(acc.Id) ;
    System.assertEquals(respAcc.Legacy_Id__c, acc.Legacy_Id__c);
    System.assertEquals(respAcc.Legacy_Id_2__c, acc.Legacy_Id_2__c);
    System.assertEquals(respAcc.Id, acc.Id);   
     
    }
static testmethod void testAccountLegacyPrtialInfo(){
    Account acc = new Account();
    acc.FirstName = 'SOAP';
    acc.LastName = 'Test';
    insert acc;
    Test.startTest();
    Account respAcc = B2C_AccountInfoProvider.getAccountIdIfo(acc.Id) ;
    System.assertEquals(respAcc.Legacy_Id__c,'');
    System.assertEquals(respAcc.Id, acc.Id);   
     
    }
static testmethod void testAccountLegacyNoInfo(){
    Account acc = new Account();
    acc.FirstName = 'SOAP';
    acc.LastName = 'Test';
    insert acc;
    Test.startTest();
    String idStr = acc.Id;
    Account respAcc = B2C_AccountInfoProvider.getAccountIdIfo(idStr.substring(0,idStr.length()-3)+'qwe') ;
    System.assertEquals(respAcc.Legacy_Id__c, '');
    System.assertEquals(respAcc.Id,idStr.substring(0,idStr.length()-3)+'qwe');   
     
    }
}