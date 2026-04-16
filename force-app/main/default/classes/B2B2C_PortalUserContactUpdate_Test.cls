/**
* @ClassName : B2B2C_PortalUserContactUpdate_Test
* @Description :  Test class for B2B2C_PortalUserContactUpdate
* @Author : Preeti Khond  
* @CreateDate: 08/09/2017    
* @Last Modified : 
* #############Change Log#############
*  Modified by     Version     Change Date
*  
**/
@isTest(seeAllData=false)
public class B2B2C_PortalUserContactUpdate_Test {
    Public Static User accountOwnerUser;
    Public Static User portalUser ;
    Public Static Account testBusAccount;
    /*****method to create TestSetup data ****/
    //@testSetup
    static void setupTestData(){
        //create Administrator User  
        accountOwnerUser = B2B2C_TestDataUtility.createAdminUser();
        accountOwnerUser.Username = accountOwnerUser.Username + 12;
        insert accountOwnerUser;
        System.runAs ( accountOwnerUser ) {
            //create contacts and portal users
            List<Contact> contactsToInsert = new List<Contact>();
            List<User> portalUsersToInsert = new List<User>();
            testBusAccount = B2B2C_TestDataUtility.getBusinessAccount();
            insert testBusAccount;
            for(Integer i=0;i<5;i++){
                Contact con = B2B2C_TestDataUtility.getContact();
                con.AccountId = testBusAccount.Id;
                con.Lastname = 'testContact'+i;
                con.Enrollment_Tab_Access__c = 'Assets;Contact;Contract;Subscriber';
                contactsToInsert.add(con);
            } 
            insert contactsToInsert;
            //create Portal user
            for(Integer i=0;i<5;i++){           
                portalUser = B2B2C_TestDataUtility.createPortalUser();   
                portalUser.ContactId = contactsToInsert[i].Id;
                portalUser.Username = 'testUser'+i+'@test.com';
                portalUser.CommunityNickname = 'testUser'+i;
                portalUsersToInsert.add(portalUser);
            }   
            insert portalUsersToInsert; 
        } 
       
    }    
    /*****This test method is to cover the scenario when Salesforce Internal user updates User record****/
    static testMethod void updateProfileAdminTest(){   
        setupTestData();
        System.runAs ( accountOwnerUser ){
        List<User> communityUsersToUpdate =new List<User>();
        List<Contact> conList = [Select Id from Contact where AccountId =:testBusAccount.Id];
        System.Debug('*****conList::'+conList);
        List<User> communityUser = [Select Id,Name,ContactId from User where ContactId IN :conList];
        System.Debug('*****communityUser::'+communityUser);
            try{ 
                Test.startTest();
                for(User u : communityUser){
                    u.Phone ='1234567';
                    u.Fax = '444555';
                    communityUsersToUpdate.add(u);
                }
                update communityUsersToUpdate;
                Test.stopTest();  
                
                List<Contact> contactRecList = [Select Id,Phone,Fax from Contact where AccountId =:testBusAccount.Id];
                //Contact contactRec = [Select Id,Phone,Fax from Contact where Id =:communityUser[0].ContactId];
                System.Debug('*****contactRecList ::'+contactRecList );
                for(Contact con:contactRecList){
                    System.assertEquals(con.Phone, '1234567');
                    System.assertEquals(con.Fax, '444555');
                }
            }
             catch(System.DmlException ex) {System.Debug('*****Exception updateProfileAdminTest ::'+ex);}
         }
    }  
    
    /****this test method cover the scenario when Portal user updates his profile from community***/
    static testMethod void updateProfilePortalTest(){    
        setupTestData();
        User portalUser1 = [Select Id,Name,ContactId from User where CommunityNickname = 'testUser1'];
        System.runAs ( portalUser1 ){          
            try{ 
                Test.startTest();
                portalUser1.Phone ='1111111';
                portalUser1.Email = 'test1User@test.com';
                update portalUser1;
                Test.stopTest(); 
                
                Contact contact1 = [Select Id,Phone,Email from Contact where Id =:portalUser1.ContactId];
                System.Debug('*****contact1 phone::'+contact1);
                System.assertEquals(contact1.Phone, '1111111');
                System.assertEquals(contact1.Email, 'test1user@test.com');
            }catch(System.DmlException ex){
                System.Debug('*****Exception updateProfilePortalTest ::'+ex); }
         }
    }
}