/**
@Classname :       B2B2C_UpdateUserLicenseBatchTest
@Description :     US254782:This class is written to cover B2B2C_UpdateUserLicenseBatch class.
@Author:           Riddhi
@Last Modified:    12-Jul-2017
Depricated on 31-1-2018 : US275393
**/
@isTest(seeAllData=True)
Public Class B2B2C_UpdateUserLicenseBatchTest{

 static testMethod void usertestMethod()
 { 
   test.startTest();
   Profile p =[select id from profile where Name = 'HC Partner Admin'];
   B2B2C_CommunityUserLicenseUpdate__c cs = new B2B2C_CommunityUserLicenseUpdate__c();
     cs.Name='HC Partner';
     cs.ProfileId_to_update__c = p.id; 
     cs.Days__c = 30.0;
     cs.Count__c = 4.0;
     insert cs;
         
    user u = B2B2C_TestDataUtility.getUser();
    List<User> urList = new List<User>();
    urList.add(u);
    B2B2C_UpdateUserLicenseBatch obj= new B2B2C_UpdateUserLicenseBatch();  
    Database.executeBatch(obj);
    obj.execute(null, urList);
    test.stopTest();
    
 }

}