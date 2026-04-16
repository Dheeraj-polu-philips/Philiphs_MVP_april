@isTest(seeAllData=false)
public class B2C_PTP_CampaignUserSelcetionCtrlTest{
    
    static TestMethod Void testMethod1(){
        PageReference pageRef = Page.B2C_PTP_CampaignUserSelection;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        Id queueId = [Select Id From Group where name Like '%United States%' and type = 'Queue'][0].Id;
        localeObj.Queue_ID__c=queueId;
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        System.assertNotEquals(null,listProducts[0].Id);
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('id',listProductTest[0].id);
        // ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);
        
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        Product_Test_Campaign_User__c newCU = new Product_Test_Campaign_User__c();
            newCU.PTP_Registered_User__c = acList[0].Id;
            newCU.Product_Test__c = listProductTest[0].id;
            newCU.Status__c = 'Pending Confirmation';
            newCU.Send_Email__c = true;
            insert newCU;
          
        B2C_PTP_CampaignUserSelcetionController controller = new B2C_PTP_CampaignUserSelcetionController(); 
        controller.leftOptions = new List<SelectOption>();
        controller.rightOptions = new List<SelectOption>();
        controller.selectedPTPUsers = new List<SelectOption>();
        controller.selectedPTPUsers.add(new SelectOption(acList[0].Id, 'Test'));
        controller.leftOptionsHidden = 'A&a&b&b&C&c';
        controller.rightOptionsHidden = ''; 
        
        controller.searchText='test.user@philips.com';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.currentlyParticipating=false;
        controller.partcipatedBefore=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='test';
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=false;
        controller.regStartDate = null;
        controller.regEndDate =null;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='test';
        controller.partcipatedBefore=false;
        controller.currentlyParticipating=true;
        controller.regStartDate = null;
        controller.regEndDate =null;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='test';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=true;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
      }
      
       static TestMethod Void testMethod2(){
        PageReference pageRef = Page.B2C_PTP_CampaignUserSelection;
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        Id queueId = [Select Id From Group where name Like '%United States%' and type = 'Queue'][0].Id;
        localeObj.Queue_ID__c=queueId;
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
       System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        System.assertNotEquals(null,listProducts[0].Id);
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('id',listProductTest[0].id);
        // ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]); 
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        Product_Test_Campaign_User__c newCU = new Product_Test_Campaign_User__c();
            newCU.PTP_Registered_User__c = acList[0].Id;
            newCU.Product_Test__c = listProductTest[0].id;
            newCU.Status__c = 'Pending Confirmation';
            newCU.Send_Email__c = true;
            insert newCU; 
        B2C_PTP_CampaignUserSelcetionController controller = new B2C_PTP_CampaignUserSelcetionController(); 
           
       controller.searchText='test.user@philips.com';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.currentlyParticipating=true;
        controller.partcipatedBefore=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='test';
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=true;
        controller.regStartDate = null;
        controller.regEndDate =null;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='test';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='test';
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        }
        static TestMethod Void testMethod9(){
        PageReference pageRef = Page.B2C_PTP_CampaignUserSelection;
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        Id queueId = [Select Id From Group where name Like '%United States%' and type = 'Queue'][0].Id;
        localeObj.Queue_ID__c=queueId;
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
       System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        System.assertNotEquals(null,listProducts[0].Id);
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('id',listProductTest[0].id);
        // ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]); 
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        Product_Test_Campaign_User__c newCU = new Product_Test_Campaign_User__c();
            newCU.PTP_Registered_User__c = acList[0].Id;
            newCU.Product_Test__c = listProductTest[0].id;
            newCU.Status__c = 'Pending Confirmation';
            newCU.Send_Email__c = true;
            insert newCU; 
        B2C_PTP_CampaignUserSelcetionController controller = new B2C_PTP_CampaignUserSelcetionController(); 
           
       controller.searchText='test.user@philips.com';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today()-4;
        controller.currentlyParticipating=true;
        controller.partcipatedBefore=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='test';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today()-4;
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        
        controller.searchText='test.user@philips.com';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today()-4;
        controller.currentlyParticipating=false;
        controller.partcipatedBefore=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
       
        controller.searchText='test';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today()-4;
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=true;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        
        controller.searchText='';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today()-4;
        controller.currentlyParticipating=true;
        controller.partcipatedBefore=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today()-4;
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        
        controller.searchText='';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today()-4;
        controller.currentlyParticipating=false;
        controller.partcipatedBefore=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
       
        controller.searchText='';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today()-4;
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=true;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        }
        
        static TestMethod Void testMethod8(){
        PageReference pageRef = Page.B2C_PTP_CampaignUserSelection;
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        Id queueId = [Select Id From Group where name Like '%United States%' and type = 'Queue'][0].Id;
        localeObj.Queue_ID__c=queueId;
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
       System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        System.assertNotEquals(null,listProducts[0].Id);
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('id',listProductTest[0].id);
        // ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]); 
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        Product_Test_Campaign_User__c newCU = new Product_Test_Campaign_User__c();
            newCU.PTP_Registered_User__c = acList[0].Id;
            newCU.Product_Test__c = listProductTest[0].id;
            newCU.Status__c = 'Pending Confirmation';
            newCU.Send_Email__c = true;
            insert newCU; 
        B2C_PTP_CampaignUserSelcetionController controller = new B2C_PTP_CampaignUserSelcetionController(); 
           
       controller.searchText='';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.currentlyParticipating=true;
        controller.partcipatedBefore=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='';
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=true;
        controller.regStartDate = null;
        controller.regEndDate =null;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='';
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        }
      
        static TestMethod Void testMethod7(){
        PageReference pageRef = Page.B2C_PTP_CampaignUserSelection;
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        Id queueId = [Select Id From Group where name Like '%United States%' and type = 'Queue'][0].Id;
        localeObj.Queue_ID__c=queueId;
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
       System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        System.assertNotEquals(null,listProducts[0].Id);
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('id',listProductTest[0].id);
        // ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]); 
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        Product_Test_Campaign_User__c newCU = new Product_Test_Campaign_User__c();
            newCU.PTP_Registered_User__c = acList[0].Id;
            newCU.Product_Test__c = listProductTest[0].id;
            newCU.Status__c = 'Pending Confirmation';
            newCU.Send_Email__c = true;
            insert newCU; 
        B2C_PTP_CampaignUserSelcetionController controller = new B2C_PTP_CampaignUserSelcetionController(); 
           
        controller.searchText='';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.currentlyParticipating=false;
        controller.partcipatedBefore=false;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='';
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=false;
        controller.regStartDate = null;
        controller.regEndDate =null;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='';
        controller.partcipatedBefore=false;
        controller.currentlyParticipating=true;
        controller.regStartDate = null;
        controller.regEndDate =null;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        controller.searchText='';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=true;
        controller.saveUserSelection();
        controller.reduceUserResult();
        controller.removeFilter();
        controller.clearSearchResults();
        
        }
      
      static TestMethod Void testMethod3(){
        PageReference pageRef = Page.B2C_PTP_CampaignUserSelection;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        Id queueId = [Select Id From Group where name Like '%United States%' and type = 'Queue'][0].Id;
        localeObj.Queue_ID__c=queueId;
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        System.assertNotEquals(null,listProducts[0].Id);
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('id',listProductTest[0].id);
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        Product_Test_Campaign_User__c newCU = new Product_Test_Campaign_User__c();
            newCU.PTP_Registered_User__c = acList[0].Id;
            newCU.Product_Test__c = listProductTest[0].id;
            newCU.Status__c = 'Pending Confirmation';
            newCU.Send_Email__c = true;
            insert newCU;
          
        B2C_PTP_CampaignUserSelcetionController controller = new B2C_PTP_CampaignUserSelcetionController(); 
        
        controller.searchText='test.user@philips.com';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=true;
        controller.clearSearchResults();
     
         controller.searchText='test.user@philips.com';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=false;
        controller.clearSearchResults();  
        
        controller.searchText='test.user@philips.com';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.partcipatedBefore=false;
        controller.currentlyParticipating=true;
        controller.clearSearchResults();
        
        controller.searchText='test.user@philips.com';
        controller.regStartDate = null;
        controller.regEndDate =null;
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=true;
        controller.clearSearchResults(); 
        
        controller.searchText='test.user@philips.com';
        controller.regStartDate = null;
        controller.regEndDate =null;
        controller.partcipatedBefore=true;
        controller.currentlyParticipating=false;
        controller.clearSearchResults(); 
        
        controller.searchText='test.user@philips.com';
        controller.regStartDate = null;
        controller.regEndDate =null;
        controller.partcipatedBefore=false;
        controller.currentlyParticipating=true;
        controller.clearSearchResults(); 
        
        controller.searchText='test.user@philips.com';
        controller.regStartDate = system.today()-2;
        controller.regEndDate =system.today();
        controller.partcipatedBefore=false;
        controller.currentlyParticipating=false;
        controller.clearSearchResults();  
        
        controller.searchText='test.user@philips.com';
        controller.regStartDate = null;
        controller.regEndDate =null;
        controller.partcipatedBefore=false;
        controller.currentlyParticipating=false;
        controller.clearSearchResults();    
      }
   
  }