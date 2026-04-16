@isTest(seeAllData=false)

    public class B2B2C_UserSharingControllerTest{

        @TestSetup
        static void initData(){ 
            //to create users, need to create a sys admin
            Test.startTest();
            User adminUser = B2B2C_TestDataUtility.createAdminUser();
            adminUser.Username = 'testAdmin@context.com';
            insert adminUser;
            System.runAs(adminUser){
                //create business account hierarchy - 3 levels
                List<Account> lstaccount = new List<Account>();
                List<Account> lstaccountUpdateParent = new List<Account>();
                List<Account> lstPersonAccount = new List<Account>();
                List<ServiceContract > lstServiceContract = new List<ServiceContract >();
                List<Case> lstCase = new List<Case>();
                List<Contact> lstcontact = new List<Contact>();
                Account grandparent = B2B2C_TestDataUtility.getBusinessAccount();
                grandparent.name= 'TestFirstName1'; 
                grandparent.Program_Code__c='p1';
                lstaccount.add(grandparent) ;
                
                Account parent1 = B2B2C_TestDataUtility.getBusinessAccount();
                parent1.name= 'TestFirstName2'; 
                parent1.Program_Code__c='p2';
                lstaccount.add(parent1) ;
                
                Account parent2 = B2B2C_TestDataUtility.getBusinessAccount();
                parent2.name= 'TestFirstName3'; 
                parent2.Program_Code__c='p3';
                lstaccount.add(parent2) ;
                
                Account child = B2B2C_TestDataUtility.getBusinessAccount();
                child.name= 'TestFirstName4'; 
                child.Program_Code__c='p4';
                lstaccount.add(child) ;
               
                Insert lstaccount;
                
                for(Integer j=0;j<lstaccount.size()-1;j++){
                    lstaccount[j+1].ParentId = lstaccount[j].Id;
                    lstaccountUpdateParent.add(lstaccount[j+1]);
                }
                update lstaccountUpdateParent;
                //insert Person Accounts (Subscribers)
                Integer i= 0;
                for(Account acc: lstaccount){
                    i++;
                    Account personAcc = B2B2C_TestDataUtility.getPersonAccount();
                    personAcc.Legacy_Id_2__c = 'test'+i;
                    lstPersonAccount.add(personAcc);
                }
                insert lstPersonAccount;
                
                //insert service contracts
                Integer j= 0;
                for(Account acc: lstPersonAccount){
                    ServiceContract sc = new ServiceContract(Name = 'TestSC',Program__c= lstaccount[j].id,AccountId = acc.Id,Service_Status__c='New',Auxillary_Status__c ='Pending Unit Assignment');
                    lstServiceContract.add(sc);     
                    j++;
                }
                insert lstServiceContract;
                
                //insert cases
                for(ServiceContract sc: lstServiceContract){
                    Case testCase = new Case(RecordTypeId=Schema.SObjectType.case.getRecordTypeInfosByName().get('B2B Partners').getRecordTypeId() , Program__c = sc.Program__c,Case_Reason__c='Auto pay',AccountId = sc.AccountId,Origin ='Program',Status = 'New',Service_Contract__c=sc.id);
                    lstCase.add(testCase);
                }
                //Test.StartTest();
                Insert lstCase;
                //Test.StopTest();
                
                //create 1-1 portal users for Parent 1 and Parent 2
                Contact contactParent1 = B2B2C_TestDataUtility.getContact();
                contactParent1.FirstName = 'TestContact1';
                contactParent1.LastName = 'Parent1';
                contactParent1.AccountId = lstaccount[1].Id;
                lstcontact.add(contactParent1);
                
                Contact contactParent2 = B2B2C_TestDataUtility.getContact();
                contactParent2.FirstName = 'TestContact1';
                contactParent2.LastName = 'Parent2';
                contactParent2.AccountId = lstaccount[2].Id;
                lstcontact.add(contactParent2);
                
                Contact contactGrantParent1 = B2B2C_TestDataUtility.getContact();
                contactGrantParent1.FirstName = 'TestContact1';
                contactGrantParent1.LastName = 'GrantParent1';
                contactGrantParent1.AccountId = lstaccount[0].Id;
                lstcontact.add(contactGrantParent1);
                
                insert lstcontact;
                
                User portalUser = B2B2C_TestDataUtility.createPortalUser();   
                portalUser.ContactId = lstcontact[1].Id;
                insert portalUser;      
            }
            Test.StopTest();
        }

        //New user is getting added at a new hierarchy and do not have any sibilng user to copy share records
        static testMethod void test_NewUserWithoutSibling() {
            Test.startTest();
            //adding 1 Contacts(users) for top account
            User adminUser = [Select Id from User where LastName = 'CheckTest'];
            System.runAs(adminUser){
                Contact con = [Select Id from Contact where LastName = 'GrantParent1'];
                System.Debug('****con'+con);
                User portalUser = B2B2C_TestDataUtility.createPortalUser();   
                portalUser.ContactId = con.Id;
                portalUser.Username = 'testUserFirst1@test.com.xcp';
                portalUser.CommunityNickname = 'testUserFirst1';
                //Test.StartTest();
                insert portalUser; 
                //Test.StopTest();
                
                List<sObject> accountShareList=  [SELECT AccountId,Id
                                   FROM AccountShare
                                   WHERE UserOrGroupId = : portalUser.Id];
               // System.Debug('****recordShareList for first User for top account::'+accountShareList);
                List<sObject> servContractShareList=  [SELECT ParentId,Id
                                   FROM ServiceContractShare
                                   WHERE UserOrGroupId = : portalUser.Id];
                System.Debug('****recordShareList for first User for serContract::'+servContractShareList);
                List<sObject> caseShareList=  [SELECT CaseId,Id
                                   FROM Caseshare
                                   WHERE UserOrGroupId = : portalUser.Id];
                System.Debug('****recordShareList for first User for Case::'+caseShareList);
                System.assertNotEquals(accountShareList,null);
                System.assertEquals(servContractShareList.size(),0);
                System.assertEquals(caseShareList.size(),0);
           }
           Test.stopTest();
        }
        static testMethod void test_NewUserWithSibling() {
            //new user is getting added for the existing hierarchy level, and have a exising sibling record to copy the share records
            //adding 2 Contacts(users) test for sibling for top account
            Test.startTest();
            User adminUser = [Select Id from User where LastName = 'CheckTest'];
            System.runAs(adminUser){
                Contact con = [Select Id from Contact where LastName = 'GrantParent1'];
                System.Debug('****con'+con);
                User portalUser = B2B2C_TestDataUtility.createPortalUser();   
                portalUser.ContactId = con.Id;
                portalUser.Username = 'testUserFirst1@test.com.xcp';
                portalUser.CommunityNickname = 'testUserFirst1';
                insert portalUser; 
               
                Account acc = [Select Id from Account where Name = 'TestFirstName1'];
                //insert accountShare
                Accountshare shareObj = new Accountshare();
                shareObj.AccountId= acc.Id;
                shareObj.UserOrGroupId= portalUser.Id;
                shareObj.AccountAccessLevel = B2B2C_Utility.strEditAccessLevel;
                shareObj.OpportunityAccessLevel = 'None';                      
                shareObj.RowCause = Schema.Accountshare.RowCause.Manual;
                insert shareObj;
                //insert Service Contract Share
                ServiceContract serviceCon = [Select Id from ServiceContract where Program__c = :acc.Id];
                ServiceContractshare serviceConShareObj = new ServiceContractshare();
                serviceConShareObj.UserOrGroupId= portalUser.Id;
                serviceConShareObj.ParentId=serviceCon.Id;
                serviceConShareObj.AccessLevel = B2B2C_Utility.strEditAccessLevel ;
                serviceConShareObj.RowCause = Schema.ServiceContractshare.RowCause.Manual;
                insert serviceConShareObj;
                // insert Case share
                Case c = [Select Id from Case where Program__c = :acc.Id];
                Caseshare shareCaseObj = new Caseshare();
                shareCaseObj.CaseId= c.Id;
                shareCaseObj.CaseAccessLevel=B2B2C_Utility.strEditAccessLevel;
                shareCaseObj.RowCause = Schema.Accountshare.RowCause.Manual;
                shareCaseObj.UserOrGroupId=portalUser.Id;
                insert shareCaseObj;
                
                //insert sibling for top account
                Contact contactGrand2 = B2B2C_TestDataUtility.getContact();
                contactGrand2.FirstName = 'TestContact2';
                contactGrand2.LastName = 'Grand2';
                contactGrand2.AccountId = acc.Id;
                insert contactGrand2;
                User portalUser1 = B2B2C_TestDataUtility.createPortalUser();   
                portalUser1.ContactId = contactGrand2.Id;
                portalUser1.Username = 'testUser2Grand@test.com.xcp';
                portalUser1.CommunityNickname = 'testUserGrand2';
                //Test.StartTest();
                insert portalUser1;
                //Test.StopTest();
                List<sObject> recordShareList=  [SELECT AccountAccessLevel,AccountId,Id
                                   FROM AccountShare
                                   WHERE UserOrGroupId =:portalUser.Id];
                System.Debug('****recordShareList for first User for top account::'+recordShareList);
                List<sObject> recordShareListSibling=  [SELECT AccountAccessLevel,AccountId,Id
                                   FROM AccountShare
                                   WHERE UserOrGroupId =:portalUser1.Id];
                System.Debug('****recordShareListSibling for Sibling User for top account::'+recordShareListSibling);
                List<sObject> servContractShareList=  [SELECT ParentId,Id
                                   FROM ServiceContractShare
                                   WHERE UserOrGroupId = : portalUser.Id];
                List<sObject> servContractShareListSibling=  [SELECT ParentId,Id
                                   FROM ServiceContractShare
                                   WHERE UserOrGroupId = : portalUser1.Id];
                List<sObject> caseShareList=  [SELECT CaseId,Id
                                   FROM Caseshare
                                   WHERE UserOrGroupId = : portalUser.Id];
                List<sObject> caseShareListSibling=  [SELECT CaseId,Id
                                   FROM Caseshare
                                   WHERE UserOrGroupId = : portalUser1.Id];
                System.assertEquals(recordShareList.size(),recordShareListSibling.size());
                System.assertEquals(servContractShareList.size(),servContractShareListSibling.size());
                System.assertEquals(caseShareList.size(),caseShareListSibling.size());
            }
            Test.stopTest();
        }  
        
        //Program hierarchy sharing scenarios
            // new program account created in hierarchy
       //parent account lookup is changed from null to some account, then appropriate accounts shoud be shared
        static testMethod void test_NewAccountInHirarchy() {
            Test.startTest();
            User adminUser = [Select Id from User where LastName = 'CheckTest'];
            System.runAs(adminUser){
                Contact con = [Select Id from Contact where LastName = 'GrantParent1'];
                System.Debug('****con'+con);
                User portalUser = B2B2C_TestDataUtility.createPortalUser();   
                portalUser.ContactId = con.Id;
                portalUser.Username = 'testUserFirst1@test.com.xcp';
                portalUser.CommunityNickname = 'testUserFirst1';
                insert portalUser;
                
                Account oldGrandAcc = [Select Id,ParentId from Account where Name = 'TestFirstName1'];
                Account newGrnadAcc = B2B2C_TestDataUtility.getBusinessAccount();
                newGrnadAcc.name= 'TestParent0'; 
                newGrnadAcc.Program_Code__c='p00';
                insert newGrnadAcc; 
                
                Contact contactAccBottom = B2B2C_TestDataUtility.getContact();
                contactAccBottom.FirstName = 'TestContact1';
                contactAccBottom.LastName = 'GrandParent0Contact1';
                contactAccBottom.AccountId = newGrnadAcc.Id;
                insert contactAccBottom;
                
                User portalUser1 = B2B2C_TestDataUtility.createPortalUser();   
                portalUser1.ContactId = contactAccBottom.Id;
                portalUser1.Username = 'testUser1Parent3@test.com.xcp';
                portalUser1.CommunityNickname = 'testUser1GrandParent0';
                insert portalUser1;
                
                oldGrandAcc.ParentId = newGrnadAcc.Id;
                //Test.StartTest();
                update oldGrandAcc;
                //Test.StopTest();
                
                List<sObject> recordShareList=  [SELECT AccountId,Id
                                   FROM AccountShare
                                   WHERE UserOrGroupId =:portalUser.Id];
                List<sObject> recordShareListForParentUser=  [SELECT AccountId,Id
                                   FROM AccountShare
                                   WHERE UserOrGroupId =:portalUser1.Id];
                List<sObject> servContractShareList=  [SELECT ParentId,Id
                                   FROM ServiceContractShare
                                   WHERE UserOrGroupId = : portalUser.Id];
                List<sObject> servContractShareListForParentUser=  [SELECT ParentId,Id
                                   FROM ServiceContractShare
                                   WHERE UserOrGroupId = : portalUser1.Id];
                List<sObject> caseShareList=  [SELECT CaseId,Id
                                   FROM Caseshare
                                   WHERE UserOrGroupId = : portalUser.Id];
                List<sObject> caseShareListForParentUser=  [SELECT CaseId,Id
                                   FROM Caseshare
                                   WHERE UserOrGroupId = : portalUser1.Id];
                System.assertNotEquals(recordShareList,recordShareListForParentUser);
                System.assertEquals(servContractShareList.size(),servContractShareListForParentUser.size());
                System.assertEquals(caseShareList.size(),caseShareListForParentUser.size());
            }
            Test.stopTest();
        }
    }