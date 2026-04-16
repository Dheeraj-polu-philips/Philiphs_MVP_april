@isTest
public class B2B2C_TranslationControllerTest
    {
     @TestSetup static void test()
        {
        B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
        janrainSettingObj.Name = 'JanRainSetting';
        janrainSettingObj.B2C_PTP_PatchIntegrationUserName__c = 'integration.agent@philips.com.b2cdev' ;                
        janrainSettingObj.B2C_PTP_PatchIntegrationUserPwd__c= 'integration!1239NjbM6KKbbSuF4PFk1QvYDZnO';
        insert janrainSettingObj ;
            
        }  
        
    @isTest
    static void test1() {
        Test.startTest();
        
        //Assign Role To Parent Group
        
        Id grpId =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Admin'].Id;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='CMS Super User'].Id;
        User userObj = B2C_UtilityClass.createUserRecord(profileId);
        
        
        GroupMember grpMem2 = new GroupMember();
        grpMem2.UserOrGroupId =  userObj.Id;
        grpMem2.GroupId =  grpId;
        Insert grpMem2; 
        Test.stopTest(); 
        
       
        System.runAs(userObj){
           
                    List<B2C_PTP_CustomLabel__c> lstLabel = new List<B2C_PTP_CustomLabel__c>();       
        B2C_PTP_CustomLabel__c l= new B2C_PTP_CustomLabel__c(
            Name='B2C_PTP_3rdParty',shortDescription__c='B2C_PTP_3rdParty',value__c='3rd party fulfillment parties. We have to share your personal data with the fulfillment parties to ensure that the product is delivered to the right address for testing.',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-1',Filter__c='Hellow',WhereUsed__c='Hello');
        lstLabel.add(l);
        
        B2C_PTP_CustomLabel__c l1= new B2C_PTP_CustomLabel__c(
            Name='B2C_PTP_404_Page_Not_Found',shortDescription__c='B2C_PTP_404_Page_Not_Found',value__c='404 - Page not found',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-2',Filter__c='',WhereUsed__c='Hello');  
        lstLabel.add(l1);
        
        B2C_PTP_CustomLabel__c l2= new B2C_PTP_CustomLabel__c(    
            Name='TestLabel1',shortDescription__c='TestLabel1',value__c='Ok Lets Check1',categories__c='PTP Technical',Label_ID__c='TEST-LBL-3',Filter__c='Hellow',WhereUsed__c='');
        lstLabel.add(l2);   
        
        insert lstLabel;
         B2B2C_TranslationController b2 = new B2B2C_TranslationController();
         B2B2C_TranslationController.getTranslations1('da');
        }
    }
        
            @isTest
        static void testmethod2(){
        Test.startTest();
        Id profileId =  [SELECT Id FROM Profile WHERE Name='CMS Super User'].Id;
        Id groupId =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Admin'].Id;
        Id groupId1 =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Super_User'].Id;
        User userObj = B2C_UtilityClass.createUserRecord(profileId);
        
        GroupMember member = new GroupMember();
        member.UserOrGroupId =  userObj.Id;
        member.GroupId =  groupId;
        Insert member; 
                
        GroupMember member1 = new GroupMember();
        member1.UserOrGroupId =  userObj.Id;
        member1.GroupId = groupId1;
        Insert member1; 
        Test.stopTest();
        
        System.runAs(userObj){
           
        List<B2C_PTP_CustomLabel__c> custLabel = new List<B2C_PTP_CustomLabel__c>();       
            B2C_PTP_CustomLabel__c cu= new B2C_PTP_CustomLabel__c(
                Name='B2C_PTP_Become_a_Philips_tester',shortDescription__c='B2C PTP Become a Philips tester!',value__c='Become a Philips tester!',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-2',Filter__c='Testing this label',WhereUsed__c='Somewhere in the system');
                 custLabel.add(cu);
        
            B2C_PTP_CustomLabel__c cu1= new B2C_PTP_CustomLabel__c(
                Name='B2C_PTP_AddressUpdated',shortDescription__c='B2C_PTP_AddressUpdated',value__c='Address Updated successfully',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-4',Filter__c='Testing this label',WhereUsed__c='Somewhere in the system');  
                custLabel.add(cu1);
        
            B2C_PTP_CustomLabel__c cu2= new B2C_PTP_CustomLabel__c(    
                Name='B2C_PTP_BV_hashkey',shortDescription__c='B2C_PTP_BV_hashkey',value__c='LmEQKwidGBcOgSdc5I9d4m7j7',categories__c='PTP Technical',Label_ID__c='TEST-LBL-5',Filter__c='Testing this label',WhereUsed__c='This is not used anywhere');
                custLabel.add(cu2);   
        
            insert custLabel;
                //Test.setMock(WebServiceMock.class, new MasterTranslationCallOutMock());  
                B2B2C_TranslationController.getTranslations1('en');

            }
        }
        
              @isTest
        static void testmethod1(){
        Test.startTest();
        Id profileId =  [SELECT Id FROM Profile WHERE Name='CMS Super User'].Id;
        Id groupId =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Admin'].Id;
        Id groupId1 =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Super_User'].Id;
        User userObj = B2C_UtilityClass.createUserRecord(profileId);
        
        GroupMember member = new GroupMember();
        member.UserOrGroupId =  userObj.Id;
        member.GroupId =  groupId;
        Insert member; 
                
        GroupMember member1 = new GroupMember();
        member1.UserOrGroupId =  userObj.Id;
        member1.GroupId = groupId1;
        Insert member1; 
            
              
        Test.stopTest();
        
        System.runAs(userObj){ 
              
                    List<B2C_PTP_CustomLabel__c> lstLabel = new List<B2C_PTP_CustomLabel__c>();       
        
        
        B2C_PTP_CustomLabel__c l1= new B2C_PTP_CustomLabel__c(
            Name='B2C_PTP_404_Page_Not_Found',shortDescription__c='B2C_PTP_404_Page_Not_Found',value__c='404 - Page not found',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-2',Filter__c='',WhereUsed__c='Hello');  
        lstLabel.add(l1);
        
        B2C_PTP_CustomLabel__c l2= new B2C_PTP_CustomLabel__c(    
            Name='TestLabel1',shortDescription__c='TestLabel1',value__c='Ok Lets Check134',categories__c='PTP Technical',Label_ID__c='TEST-LBL-3',Filter__c='Hellow',WhereUsed__c='');
        lstLabel.add(l2);   
        
        insert lstLabel;
                B2B2C_TranslationController.getUpdateLabels();
                B2B2C_TranslationController.setpermission(true);
                B2B2C_TranslationController.getpermission();
                B2B2C_TranslationController.setAdminSync(true);
                B2B2C_TranslationController.getAdminSync();

            }
        }
        
        @isTest
    static void test2() {
        Test.startTest();
        
        //Assign Role To Parent Group
        
        Id grpId =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Admin'].Id;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'].Id;
        User userObj = B2C_UtilityClass.createUserRecord(profileId);
        
        
        GroupMember grpMem2 = new GroupMember();
        grpMem2.UserOrGroupId =  userObj.Id;
        grpMem2.GroupId =  grpId;
        Insert grpMem2; 
        Test.stopTest(); 
        
       
        System.runAs(userObj){
           
                    List<B2C_PTP_CustomLabel__c> lstLabel = new List<B2C_PTP_CustomLabel__c>();       
        B2C_PTP_CustomLabel__c l= new B2C_PTP_CustomLabel__c(
            Name='B2C_PTP_3rdParty',shortDescription__c='B2C_PTP_3rdParty',value__c='3rd party fulfillment parties. We have to share your personal data with the fulfillment parties to ensure that the product is delivered to the right address for testing.',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-1',Filter__c='Hellow',WhereUsed__c='Hello');
        lstLabel.add(l);
        
        B2C_PTP_CustomLabel__c l1= new B2C_PTP_CustomLabel__c(
            Name='B2C_PTP_404_Page_Not_Found',shortDescription__c='B2C_PTP_404_Page_Not_Found',value__c='404 - Page not found',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-2',Filter__c='',WhereUsed__c='Hello');  
        lstLabel.add(l1);
        
        B2C_PTP_CustomLabel__c l2= new B2C_PTP_CustomLabel__c(    
            Name='TestLabel1',shortDescription__c='TestLabel1',value__c='Ok Lets Check1',categories__c='PTP Technical',Label_ID__c='TEST-LBL-3',Filter__c='Hellow',WhereUsed__c='');
        lstLabel.add(l2);   
        
        insert lstLabel;
         B2B2C_TranslationController b2 = new B2B2C_TranslationController();
         B2B2C_TranslationController.getTranslations1('da');
        }
    }
        
            @isTest
        static void testmethod3(){
        Test.startTest();
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'].Id;
        Id groupId =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Admin'].Id;
        Id groupId1 =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Super_User'].Id;
        User userObj = B2C_UtilityClass.createUserRecord(profileId);
        
        GroupMember member = new GroupMember();
        member.UserOrGroupId =  userObj.Id;
        member.GroupId =  groupId;
        Insert member; 
                
        GroupMember member1 = new GroupMember();
        member1.UserOrGroupId =  userObj.Id;
        member1.GroupId = groupId1;
        Insert member1; 
        Test.stopTest();
        
        System.runAs(userObj){
           
        List<B2C_PTP_CustomLabel__c> custLabel = new List<B2C_PTP_CustomLabel__c>();       
            B2C_PTP_CustomLabel__c cu= new B2C_PTP_CustomLabel__c(
                Name='B2C_PTP_Become_a_Philips_tester',shortDescription__c='B2C PTP Become a Philips tester!',value__c='Become a Philips tester!',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-2',Filter__c='Testing this label',WhereUsed__c='Somewhere in the system');
                 custLabel.add(cu);
        
            B2C_PTP_CustomLabel__c cu1= new B2C_PTP_CustomLabel__c(
                Name='B2C_PTP_AddressUpdated',shortDescription__c='B2C_PTP_AddressUpdated',value__c='Address Updated successfully',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-4',Filter__c='Testing this label',WhereUsed__c='Somewhere in the system');  
                custLabel.add(cu1);
        
            B2C_PTP_CustomLabel__c cu2= new B2C_PTP_CustomLabel__c(    
                Name='B2C_PTP_BV_hashkey',shortDescription__c='B2C_PTP_BV_hashkey',value__c='LmEQKwidGBcOgSdc5I9d4m7j7',categories__c='PTP Technical',Label_ID__c='TEST-LBL-5',Filter__c='Testing this label',WhereUsed__c='This is not used anywhere');
                custLabel.add(cu2);   
        
            insert custLabel;
                //Test.setMock(WebServiceMock.class, new MasterTranslationCallOutMock());  
                B2B2C_TranslationController.getTranslations1('en');

            }
        }
        
              @isTest
        static void testmethod4(){
        Test.startTest();
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'].Id;
        Id groupId =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Admin'].Id;
        Id groupId1 =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Super_User'].Id;
        User userObj = B2C_UtilityClass.createUserRecord(profileId);
        
        GroupMember member = new GroupMember();
        member.UserOrGroupId =  userObj.Id;
        member.GroupId =  groupId;
        Insert member; 
                
        GroupMember member1 = new GroupMember();
        member1.UserOrGroupId =  userObj.Id;
        member1.GroupId = groupId1;
        Insert member1; 
            
              
        Test.stopTest();
        
        System.runAs(userObj){ 
              
                    List<B2C_PTP_CustomLabel__c> lstLabel = new List<B2C_PTP_CustomLabel__c>();       
        
        
        B2C_PTP_CustomLabel__c l1= new B2C_PTP_CustomLabel__c(
            Name='B2C_PTP_404_Page_Not_Found',shortDescription__c='B2C_PTP_404_Page_Not_Found',value__c='404 - Page not found',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-2',Filter__c='',WhereUsed__c='Hello');  
        lstLabel.add(l1);
        
        B2C_PTP_CustomLabel__c l2= new B2C_PTP_CustomLabel__c(    
            Name='TestLabel1',shortDescription__c='TestLabel1',value__c='Ok Lets Check134',categories__c='PTP Technical',Label_ID__c='TEST-LBL-3',Filter__c='Hellow',WhereUsed__c='');
        lstLabel.add(l2);   
        
        insert lstLabel;
                B2B2C_TranslationController.getUpdateLabels();
                B2B2C_TranslationController.setpermission(true);
                B2B2C_TranslationController.getpermission();
                B2B2C_TranslationController.setAdminSync(true);
                B2B2C_TranslationController.getAdminSync();

            }
        }
    }