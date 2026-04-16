/**
@Classname :       B2C_PTP_CMSUserDailyEmailBatchTest
@Description :     This test class is written to cover B2C_PTP_CMSUserDailyEmailBatch. 
@Author:           Diksha Batra
@Last Modified:    10/12/2016
**/

@isTest(SeeAllData=false)
public class B2C_PTP_CMSUserDailyEmailBatchTest {
    @isTest static void CMSUserDailyEmailTest1Group(){
        List<User> UserList = new List<User>();
        
        List<Account> acclist= B2C_UtilityClass.getPerAccountRecordList1();
        System.assertNotEquals(null,acclist);
        System.assertEquals('Test',acclist[0].FirstName);
        System.assertEquals('Account',acclist[0].LastName);
        System.assertEquals('9034434540',acclist[0].Phone);
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        System.assertNotEquals(null,localeObj );
        System.assertEquals('en_US',localeObj.Name);
        System.assertEquals('en_US',localeObj.Loacle_ID__c ); 
        System.assertEquals('United States Public Group',localeObj.PTP_Public_Group_Name__c); 
        System.assertEquals('US',localeObj.Country_Code__c);
        System.assertEquals(true,localeObj.PTP_Enabled__c ); 
        
        List<Product2> prod= B2C_UtilityClass.createProductRecord();
        System.assertNotEquals(null,prod);
        System.assertNotEquals(null,prod[0].Id);
        System.assertEquals('US',prod[0].Product_Country__c);
        System.assertEquals('Test Code0',prod[0].ProductCode);
        System.assertEquals('http://3.imimg.com/data3/LY/BC/MY-2059415/philips-1100-watts-dry-iron-box-gc138-500x500.jpg',prod[0].Image__c);
        
        List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
        System.assertNotEquals(null,prodTest);
        System.assertEquals( system.today(),prodTest[0].Test_Start_Date__c ); 
        System.assertEquals('amazon.com',prodTest[0].Product_Review_link_for_online_shop__c );
        System.assertEquals('US',prodTest[0].Product_Country__c );
        System.debug('MAccount '+acclist);
        System.debug('MPtest '+prodTest);
       List<Product_Test_Registration__c> prodTestReg=  B2C_UtilityClass.createProductTestRegRecords(acclist,prodTest);
        System.assertNotEquals(null,prodTestReg); 
        System.assertEquals('Review 1',prodTestReg[0].Review_1__c); 
        System.assertEquals('Review 3',prodTestReg[0].Review_3__c);
        System.assertEquals('Review 4',prodTestReg[0].Review_4__c);
        System.assertEquals(null,prodTestReg[0].Review_2__c);
        System.assertEquals(null,prodTestReg[0].Review_5__c);
          
        List<Profile> listProfile = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User usr = New User();
        usr.LastName = 'User';
        usr.Username = 'test.user1.philips@philips.com';
        usr.Email = 'test.user@philips.com';
        usr.Alias = 'tu1'; 
        usr.CommunityNickname= 'tu11234561';
        usr.TimeZoneSidKey = 'America/Los_Angeles';
        usr.LocaleSidKey='en_US';
        usr.EmailEncodingKey= 'ISO-8859-1';
        usr.ProfileId = profileId;
        usr.LanguageLocaleKey = 'en_US';
        usr.UserPermissionsKnowledgeUser = true;
        UserList.add(usr);        
        Insert UserList; 
         
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        insert testGroup;
        System.assertNotEquals(null,testGroup); 
        System.assertEquals('UnitedStatesPublicGroup',testGroup.DeveloperName);
        
        User thisUser = [select Id from User where Id = :UserInfo.getUserId() ];
        System.runAs ( thisUser ) {
        GroupMember gm= new GroupMember(); 
          gm.GroupId=testGroup.id;
          gm.UserOrGroupId = UserList[0].id;
          insert gm;
          }
          
      test.startTest();
        B2C_PTP_CMSUserDailyEmailBatch  cmsBatch= new B2C_PTP_CMSUserDailyEmailBatch();
        Database.BatchableContext BC;
        cmsBatch.execute(BC,UserList);
        Id batchprocessid = Database.executeBatch(cmsBatch, 200); 
        SchedulableContext SC;
        cmsBatch.execute(SC);
        cmsBatch.finish(BC);             
      test.stopTest();
    }
    
         @isTest static void CMSUserDailyEmailTestMultipleGroup(){
    
        List<User> UserList = new List<User>();
        
        List<Account> acclist= B2C_UtilityClass.getPerAccountRecordList1();
        System.assertNotEquals(null,acclist);
        System.assertEquals('9034434540',acclist[0].Phone);
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        System.assertNotEquals(null,localeObj );
        System.assertEquals('en_US',localeObj.Name);
        System.assertEquals('en_US',localeObj.Loacle_ID__c ); 
        System.assertEquals('United States Public Group',localeObj.PTP_Public_Group_Name__c); 
        System.assertEquals('US',localeObj.Country_Code__c);
        System.assertEquals(true,localeObj.PTP_Enabled__c ); 
        
        List<Product2> prod= B2C_UtilityClass.createProductRecord();
        System.assertNotEquals(null,prod);
        System.assertNotEquals(null,prod[0].Id);
        System.assertEquals('US',prod[0].Product_Country__c);
        System.assertEquals('Test Code0',prod[0].ProductCode);
        System.assertEquals('http://3.imimg.com/data3/LY/BC/MY-2059415/philips-1100-watts-dry-iron-box-gc138-500x500.jpg',prod[0].Image__c);
        
        List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
        System.assertNotEquals(null,prodTest);
        System.assertEquals( system.today(),prodTest[0].Test_Start_Date__c ); 
        System.assertEquals('amazon.com',prodTest[0].Product_Review_link_for_online_shop__c );
        System.assertEquals('US',prodTest[0].Product_Country__c );
        
        List<Product_Test_Registration__c> prodTestReg=  B2C_UtilityClass.createProductTestRegRecords(acclist,prodTest);          
        List<Profile> listProfile = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User usr = New User();
        usr.LastName = 'User';
        usr.Username = 'test.user1.philips@philips.com';
        usr.Email = 'test.user@philips.com';
        usr.Alias = 'tu1'; 
        usr.CommunityNickname= 'tu11234561';
        usr.TimeZoneSidKey = 'America/Los_Angeles';
        usr.LocaleSidKey='en_US';
        usr.EmailEncodingKey= 'ISO-8859-1';
        usr.ProfileId = profileId;
        usr.LanguageLocaleKey = 'en_US';
        usr.UserPermissionsKnowledgeUser = true;
        UserList.add(usr);        
        Insert UserList; 
         
        Group testGroup1 = new Group();
        testGroup1.Name = 'United States Public Group';
        testGroup1.DeveloperName = 'UnitedStatesPublicGroup1';
        insert testGroup1;
        System.assertNotEquals(null,testGroup1); 
        System.assertEquals('UnitedStatesPublicGroup1',testGroup1.DeveloperName);
        
        Group testGroup2 = new Group();
        testGroup2.Name = 'PTP_United Kingdom Public Group';
        testGroup2.DeveloperName = 'United_Kingdom_Public_Group1';
        insert testGroup2;
        System.assertNotEquals(null,testGroup2); 
        System.assertEquals('United_Kingdom_Public_Group1',testGroup2.DeveloperName);
        
        Group testGroup3 = new Group();
        testGroup3.Name = 'PTP_France Public Group';
        testGroup3.DeveloperName = 'France_Public_Group1';
        insert testGroup3;
        System.assertNotEquals(null,testGroup3); 
        System.assertEquals('France_Public_Group1',testGroup3.DeveloperName);
        
        User thisUser = [select Id from User where Id = :UserInfo.getUserId() ];
        System.runAs ( thisUser ) {
        GroupMember gm1= new GroupMember(); 
          gm1.GroupId=testGroup1.id;
          gm1.UserOrGroupId = UserList[0].id;
          insert gm1;
          
        GroupMember gm2= new GroupMember(); 
          gm2.GroupId=testGroup2.id;
          gm2.UserOrGroupId = UserList[0].id;
          insert gm2;
          
        GroupMember gm3= new GroupMember(); 
          gm3.GroupId=testGroup3.id;
          gm3.UserOrGroupId = UserList[0].id;
          insert gm3;
          }
          
      test.startTest();
        B2C_PTP_CMSUserDailyEmailBatch  cmsBatch= new B2C_PTP_CMSUserDailyEmailBatch();
        Database.BatchableContext BC;
        cmsBatch.execute(BC,UserList);
        Id batchprocessid = Database.executeBatch(cmsBatch, 200); 
        SchedulableContext SC;
        cmsBatch.execute(SC);
        cmsBatch.finish(BC);             
      test.stopTest();
         }
}