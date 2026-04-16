@isTest(seeAllData=false)
public class B2C_PTP_PTROverviewControllerTest{
    
   @isTest static Void testMethod1(){
        
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        localeObj.Hybris_Enabled__c = true;
        update localeObj;
        List<Profile> listProfile = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);       
        System.debug('localeObj'+localeObj);
        System.runAs(userObj){
            // Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            //  Locale__c localeObj = new Locale__c();
            //localeObj.Name = 'en_US';
            //localeObj.Loacle_ID__c = 'en_US';
            //localeObj.PTP_Public_Group_Name__c = 'United States Public Group';
            //  localeObj.Hybris_Enabled__c = true;
            //        insert localeObj;
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            List<Product2> prdList=B2C_UtilityClass.createProductRecord();
            
            // List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
            List<Product_Test__c> ptList= B2C_UtilityClass.createProductTestRecordsTest(prdList);
           
            B2C_UtilityClass.createVoucherRecordsTest(ptList);
           Product_Test_Registration__c ptreg= B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[0].Id,localeObj,'Draft');
           Product_Test_Registration__c ptreg1= B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[2].Id,localeObj,'Review');
            Product_Test_Registration__c ptreg2 = B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[3].Id,localeObj,'Product Sent');
            Product_Test_Registration__c ptreg3 = B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[4].Id,localeObj,'Closed');
            
            Test.setCurrentPage(pageRef);
            test.startTest();
         /*   pageRef.getParameters().put('Id',ptList[0].id);
            ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
            B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc);
            controller.tabNumm = '2';
            B2C_PTP_PTROverviewController.EnlistmentWrapper pwrapper = new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg);
            ptreg.Status__c='Approved';
            Update ptreg;
            B2C_PTP_PTROverviewController.EnlistmentWrapper pwrapper1 = new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg);
            ptreg.Status__c='Product Sent';
            Update ptreg;
            B2C_PTP_PTROverviewController.EnlistmentWrapper pwrapper2 = new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg);
            ptreg.Status__c='Draft';             
            controller.Status='Blacklisted';
            controller.Status1='Product Sent';
            controller.Status2='Blacklist';
            controller.Status3 = 'Draft';
            controller.tntlinkenabler=True;
            controller.Product = 'test';
            controller.callValidationStatus = 'test';
            controller.callValidationStock = 'test';
            controller.callValidationStockLimit = 'test';
            controller.hybrisCount2 = '1'; 
            controller.hybrisCount3 = '1'; 
            controller.hybrisCount4 = '1'; 
            controller.hybrisCount5 = '1'; 
            controller.hybrisCount = '1'; 
            controller.hybrisProduct1 = 'test';
            controller.hybrisProduct2 = 'test';
            controller.hybrisProduct3 = 'test';
            controller.hybrisProduct4 = 'test';
            controller.hybrisProduct5 = 'test';
            controller.getProducts();
            controller.updatePTRStatus();
            controller.bulkRejectPTR();
            controller.OpenReport();
            controller.UpdateTrackingNumber();
            controller.Blacklist();
            controller.getItems();
            controller.getItems1();
            controller.getItems2();
            controller.next();
            controller.first();
            controller.last();
            controller.previous();
            Boolean temp = controller.hasNext; 
            Boolean temp1 = controller.hasNextDraft; 
            Boolean temp2 = controller.hasNextApproved; 
            Boolean temp3 = controller.hasNextReview; 
            Boolean temp4 = controller.hasNextClosed;
            Boolean temp5 = controller.hasPreviousDraft;
            Boolean temp6 = controller.hasPrevious;
            Boolean temp7 = controller.hasPreviousApproved;
            Boolean temp8 = controller.hasPreviousReview;
            Boolean temp9 = controller.hasPreviousClosed;
            Integer temp10 = controller.haspageNumberDraft;
            Integer temp11 = controller.haspageNumberApproved;
            Integer temp12 = controller.haspageNumberReview;
            Integer temp13 = controller.haspageNumberClosed;
            Integer temp14 = controller.pageNumber;*/
            Update ptreg;
            test.stopTest();
            
        }}
    
    @isTest static Void testMethod2(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        localeObj.Hybris_Enabled__c = true;
        update localeObj;
        
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg;           
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('status', 'Approved');
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status='Approved';
        controller.status1='Product Sent';
        controller.Status2='Blacklist';
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstApprovedEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstApprovedEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.updatePTRStatus();
        controller.status1 ='Review';
        controller.UpdateTrackingNumber();
        controller.Blacklist();
        controller.findHasDraftPTR();
        controller.UpdateBlacklist();
        
        
        test.stopTest();
        Update ptreg;
    }
    @isTest static Void testMethod22(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        localeObj.Hybris_Enabled__c = true;
        update localeObj;
        
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg;           
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('status', 'Approved');
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status='Approved';
        controller.status1='Sent Offerlink';
        controller.Status2='Blacklist';
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstApprovedEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstApprovedEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.updatePTRStatus();
        //controller.reviewUpdate= false;
        controller.status1 ='Sent Offerlink';
           controller.isHybris=true;
        controller.UpdateTrackingNumber();
        controller.Blacklist();
        controller.findHasDraftPTR();
        controller.UpdateBlacklist();
        
        
        test.stopTest();
        Update ptreg;
        
    }
    
 /*   @isTest static void testMethod13(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        localeObj.Hybris_Enabled__c = true;
        update localeObj;
        List<Profile> listProfile = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);       
        System.debug('localeObj'+localeObj);
        System.runAs(userObj){
            // Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            //  Locale__c localeObj = new Locale__c();
            //localeObj.Name = 'en_US';
            //localeObj.Loacle_ID__c = 'en_US';
            //localeObj.PTP_Public_Group_Name__c = 'United States Public Group';
            //  localeObj.Hybris_Enabled__c = true;
            //        insert localeObj;
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            List<Product2> prdList=B2C_UtilityClass.createProductRecord();
            //Below assertion added to check if product list is null or not. @Rahul Sharma
            System.assert(prdList != null);
            // List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
            List<Product_Test__c> ptList=new  List<Product_Test__c>();
            for(integer i=0;i<10;i++){ 
                Product_Test__c proTestObj = new Product_Test__c();
                proTestObj.Name = 'Product Test'+i;
                proTestObj.Product__c = prdList[0].Id;
                proTestObj.Product2__c = prdList[1].Id;
                proTestObj.Product3__c = prdList[2].Id;
                proTestObj.Product4__c = prdList[3].Id;
                proTestObj.Product5__c = prdList[4].Id;
                proTestObj.Test_Description__c = 'Test Description'+i;
                proTestObj.Test_Start_Date__c = system.today();
                proTestObj.Test_End_Date__c= system.today();  
                proTestObj.Status__c='Draft';    
                proTestObj.Hybris_Enabled__c = true;
                
                proTestObj.Hybris_Discount__c = 1;
                proTestObj.Locale__c = prdList[0].LocaleId__c; //added by mukul
                // proTestObj.Locale__r.Hybris_Enabled__c = true;
                
                
                // proTestObj.Product_Review_links_for_retailers__c = 'amazon.com';
                proTestObj.Product_Review_link_for_online_shop__c = 'amazon.com';
                
                proTestObj.Product_Review_links_for_retailers__c = 'amazon.com';
                proTestObj.Product_Review_links_for_retailers_2__c = 'amazon.com';
                proTestObj.Product_Review_links_for_retailers_3__c = 'amazon.com';
                proTestObj.Product_Review_links_for_retailers_4__c = 'amazon.com';
                proTestObj.Product_Imge_URL__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';  
                proTestObj.Product_Image_URL_1__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';  
                proTestObj.Product_Image_URL_2__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';  
                proTestObj.Product_Image_URL_3__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';  
                proTestObj.Product_Image_URL_4__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';  
                proTestObj.Publication_Start_Date__c = system.today();
                proTestObj.Publication_End_Date__c = system.today()+2;
                proTestObj.Enlistment_Question_1__c='Question'+i;
                proTestObj.Enlistment_Question_2__c='Question'+i;
                proTestObj.Enlistment_Question_3__c='Question'+i;
                proTestObj.Enlistment_Question_4__c='Question'+i;
                proTestObj.Enlistment_Question_5__c='Question'+i;    
                
                proTestObj.Product2__c = prdList[1].Id;
                proTestObj.Product3__c = prdList[2].Id;
                proTestObj.Product4__c = prdList[3].Id;
                proTestObj.Product5__c = prdList[4].Id;
                
                ptList.add(proTestObj);
                
            }
            
            insert ptList;
            ptList[0].Unknwon_PDLM_Product_CTN_1__c = 'ProductCTN';
            ptList[0].Unknwon_PDLM_Product_CTN_2__c = 'ProductCTN';
            ptList[0].Unknwon_PDLM_Product_CTN_3__c = 'ProductCTN';
            ptList[0].Unknwon_PDLM_Product_CTN_4__c = 'ProductCTN';
            update ptList;
            
            System.debug('ptList_Test'+ptList[0].Unknwon_PDLM_Product_CTN_1__c);
            Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
            ptReg.Person_Account__c=acList[0].Id;
            ptReg.Product_Test__c=ptList[0].Id;
            ptReg.Locale__c='en_US';
            ptReg.Status__c='Draft';
            ptReg.Locale1__c=localeObj.Id;
            Insert ptReg; 
            
            
            Product_Test_Registration__c pt2=new Product_Test_Registration__c();
            pt2.Person_Account__c=acList[0].Id;
            pt2.Product_Test__c=ptList[2].Id;
            pt2.Locale__c='en_US';
            pt2.Status__c='Review';
            pt2.Locale1__c=localeObj.Id;
            Insert pt2;
            Product_Test_Registration__c pt3=new Product_Test_Registration__c();
            pt3.Person_Account__c=acList[0].Id;
            pt3.Product_Test__c=ptList[3].Id;
            pt3.Status__c='Product Sent';
            pt3.Locale1__c=localeObj.Id;
            pt3.Locale__c='en_US';
            Insert pt3;
            Product_Test_Registration__c pt4=new Product_Test_Registration__c();
            pt4.Person_Account__c=acList[0].Id;
            pt4.Product_Test__c=ptList[4].Id;
            pt4.Status__c='Closed';
            pt4.Locale1__c=localeObj.Id;
            pt4.Locale__c='en_US';
            Insert pt4;
            Test.setCurrentPage(pageRef);
            test.startTest();
            pageRef.getParameters().put('Id',ptList[0].id);
            ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
            B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc);
            controller.tabNumm = '2';
            controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
            controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
            B2C_PTP_PTROverviewController.EnlistmentWrapper pwrapper = new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg);
            ptreg.Status__c='Approved';
            Update ptreg;
            controller.Status='Blacklisted';
            controller.Status1='Product Sent';
            controller.Status2='Blacklist';
            
            controller.tntlinkenabler=True;
            controller.Product = 'test';
            controller.callValidationStatus = 'test';
            controller.callValidationStock = 'test';
            controller.callValidationStockLimit = 'test';
            controller.hybrisCount2 = '1'; 
            controller.hybrisCount3 = '1'; 
            controller.hybrisCount4 = '1'; 
            controller.hybrisCount5 = '1'; 
            controller.hybrisCount = '1'; 
            controller.hybrisProduct1 = 'test';
            controller.hybrisProduct2 = 'test';
            controller.hybrisProduct3 = 'test';
            controller.hybrisProduct4 = 'test';
            controller.hybrisProduct5 = 'test';
            controller.getProducts();
            controller.updatePTRStatus();
            controller.bulkRejectPTR();
            controller.OpenReport();
            controller.UpdateTrackingNumber();
            controller.Blacklist();
            controller.getItems();
            controller.getItems1();
            controller.getItems2();
            controller.next();
            controller.first();
            controller.last();
            controller.previous();
            Boolean temp = controller.hasNext; 
            Boolean temp1 = controller.hasNextDraft; 
            Boolean temp2 = controller.hasNextApproved; 
            Boolean temp3 = controller.hasNextReview; 
            Boolean temp4 = controller.hasNextClosed;
            Boolean temp5 = controller.hasPreviousDraft;
            Boolean temp6 = controller.hasPrevious;
            Boolean temp7 = controller.hasPreviousApproved;
            Boolean temp8 = controller.hasPreviousReview;
            Boolean temp9 = controller.hasPreviousClosed;
            Integer temp10 = controller.haspageNumberDraft;
            Integer temp11 = controller.haspageNumberApproved;
            Integer temp12 = controller.haspageNumberReview;
            Integer temp13 = controller.haspageNumberClosed;
            Integer temp14 = controller.pageNumber;
            Update ptreg;
            test.stopTest();
            
        }
    }*/
    @isTest static Void testMethod3(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);        
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Locale__c='en_US';
        ptReg.Status__c='Draft';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg;           
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status='Blacklisted';
        controller.Status2='Send Review reminder mail';
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.updatePTRStatus();
        controller.Blacklist();
        Update ptreg;
        
        test.stopTest();
        
    }
     @isTest static Void testMethod33(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);        
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
         ptList[0].Send_discount_code__c = 'To All Rejected';
         update ptList;
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Locale__c='en_US';
        ptReg.Status__c='Draft';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg;           
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status='Blacklisted';
        controller.Status2='Send Review reminder mail';
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.updatePTRStatus();
        controller.Blacklist();
        Update ptReg;
        
        test.stopTest();
        
    }
    @isTest static Void testMethod4(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg;           
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status='Rejected';
        controller.Status2='Closed - Incomplete';
        controller.Status3 = 'Send Voucher';
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstClosedEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstClosedEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.updatePTRStatus();
        controller.UpdateCompleteTab();
        controller.Blacklist();
        
        
        test.stopTest();
        Update ptreg;
    }
    
     @isTest static Void testMethod44(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
         ptList[0].Send_discount_code__c = 'To All Rejected';
         update ptList;
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id; 
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg;           
        PTP_Voucher__c vouch = new PTP_Voucher__c();
        vouch.Product_Test__c=ptList[0].Id;
         vouch.PTP_Voucher_For__c='Rejected';
         vouch.PTP_Voucher_Code__c='1234';
         vouch.PTP_Voucher_Discount__c='2';
         vouch.Voucher_For__c='Rejected';
         Insert vouch;
         
         
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status='Rejected';
        controller.Status2='Closed - Incomplete';
        controller.Status3 = 'Send Voucher';
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstClosedEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstClosedEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.updatePTRStatus();
        controller.UpdateCompleteTab();
        controller.Blacklist();
        
        
        test.stopTest();
        Update ptReg;
    }
    
    @isTest static Void testMethod5(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Number_of_Reminders_sent__c = 1;
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg; 
        
        
        
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status2='Send Review reminder mail';
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.updatePTRStatus();
        controller.Blacklist();
        
        
        test.stopTest();
        Update ptreg;
    }
    
    /*@isTest static Void testMethod6(){
        
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);        
        List<Profile> listProfile = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);       
        
        System.runAs(userObj){
            // Locale__c  localeObj = B2C_UtilityClass.createLocale(true);        
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            List<Product2> prdList=B2C_UtilityClass.createProductRecord();
            List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
            
            Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
            ptReg.Person_Account__c=acList[0].Id;
            ptReg.Product_Test__c=ptList[0].Id;
            ptReg.Locale__c='en_US';
            ptReg.Status__c='Draft';
            ptReg.Locale1__c=localeObj.Id;
            Insert ptReg; 
            
            Product_Test_Registration__c pt1=new Product_Test_Registration__c();
            pt1.Person_Account__c=acList[0].Id;
            pt1.Product_Test__c=ptList[2].Id;
            pt1.Locale__c='en_US';
            pt1.Status__c='Review';
            pt1.Locale1__c=localeObj.Id;
            Insert pt1;
            Product_Test_Registration__c pt2=new Product_Test_Registration__c();
            pt2.Person_Account__c=acList[0].Id;
            pt2.Product_Test__c=ptList[3].Id;
            pt2.Locale__c='en_US';
            pt2.Status__c='Closed';
            pt2.Locale1__c=localeObj.Id;
            Insert pt2;
            Product_Test_Registration__c pt3=new Product_Test_Registration__c();
            pt3.Person_Account__c=acList[0].Id;
            pt3.Product_Test__c=ptList[4].Id;
            pt3.Status__c='Product Sent';
            pt3.Locale1__c=localeObj.Id;
            pt3.Locale__c='en_US';
            Insert pt3;
            B2C_UtilityClass.createVoucherRecordsTest1();
            
            Test.setCurrentPage(pageRef);
            test.startTest();
            pageRef.getParameters().put('Id',ptList[0].id);
            // System.currentPageReference().getParameters().put('id', ptList[0].Id);
            ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
            B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc);
            controller.tabNumm = '2';
            B2C_PTP_PTROverviewController.EnlistmentWrapper pwrapper = new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg);
            ptreg.Status__c='Approved';
            Update ptreg;
            B2C_PTP_PTROverviewController.EnlistmentWrapper pwrapper1 = new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg);
            ptreg.Status__c='Product Sent';
            Update ptreg;
            B2C_PTP_PTROverviewController.EnlistmentWrapper pwrapper2 = new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg);
            ptreg.Status__c='Approved'; 
            update ptreg;
            B2C_PTP_PTROverviewController.EnlistmentWrapper pwrapper3 = new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg);
            ptreg.Status__c='Sent Offerlink'; 
            update ptreg;
            controller.Product = '046677100490';
            controller.Status='Blacklisted';
            controller.Status1='Product Sent';
            
            controller.Status2='Blacklist';
            controller.Status3='Review';
            controller.isHybris = true;
            controller.tntlinkenabler=True;
            controller.OpenReport();
            controller.UpdateTrackingNumber();
            controller.Blacklist();
            controller.getItems();
            controller.getItems1();
            controller.getItems2();
            controller.updatePTRStatus();
            controller.next();
            controller.first();
            controller.last();
            controller.previous();
            Boolean temp = controller.hasNext; 
            Boolean temp1 = controller.hasNextDraft; 
            Boolean temp2 = controller.hasNextApproved; 
            Boolean temp3 = controller.hasNextReview; 
            Boolean temp4 = controller.hasNextClosed;
            Boolean temp5 = controller.hasPreviousDraft;
            Boolean temp6 = controller.hasPrevious;
            Boolean temp7 = controller.hasPreviousApproved;
            Boolean temp8 = controller.hasPreviousReview;
            Boolean temp9 = controller.hasPreviousClosed;
            Integer temp10 = controller.haspageNumberDraft;
            Integer temp11 = controller.haspageNumberApproved;
            Integer temp12 = controller.haspageNumberReview;
            Integer temp13 = controller.haspageNumberClosed;
            Integer temp14 = controller.pageNumber;
            Update ptreg;
            test.stopTest();
            
        }}*/
    @isTest static Void testMethod7(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=new  List<Product_Test__c>();
        for(integer i=0;i<10;i++){ 
            Product_Test__c proTestObj = new Product_Test__c();
            proTestObj.Name = 'Product Test'+i;
            proTestObj.Product__c = prdList[0].Id;
            proTestObj.Test_Description__c = 'Test Description'+i;
            proTestObj.Test_Start_Date__c = system.today();
            proTestObj.Test_End_Date__c= system.today();  
            proTestObj.Status__c='Draft';            
            proTestObj.Locale__c = prdList[0].LocaleId__c; //added by mukul
            
            // proTestObj.Product_Review_links_for_retailers__c = 'amazon.com';
            proTestObj.Product_Review_link_for_online_shop__c = 'amazon.com';
            proTestObj.Publication_Start_Date__c = system.today();
            proTestObj.Publication_End_Date__c = system.today()+2;
            proTestObj.Enlistment_Question_1__c='Question'+i;
            proTestObj.Enlistment_Question_2__c='Question'+i;
            proTestObj.Enlistment_Question_3__c='Question'+i;
            proTestObj.Enlistment_Question_4__c='Question'+i;
            proTestObj.Enlistment_Question_5__c='Question'+i;
            proTestObj.Unknwon_PDLM_Product_CTN__c = '123';
            proTestObj.Unknwon_PDLM_Product_CTN_1__c = '123';
            proTestObj.Unknwon_PDLM_Product_CTN_2__c = '123';
            proTestObj.Unknwon_PDLM_Product_CTN_3__c = '123';
            proTestObj.Unknwon_PDLM_Product_CTN_4__c = '123';
            proTestObj.Product2__c = prdList[1].Id;
            proTestObj.Product3__c = prdList[2].Id;
            proTestObj.Product4__c = prdList[3].Id;
            proTestObj.Product5__c = prdList[4].Id;         
            ptList.add(proTestObj);
            
        }
        insert ptList;
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        
        Insert ptReg;
        
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.sortDirection = 'ASC';
        controller.sortExp = 'name';
        controller.selectedStatus='Draft';
        controller.recordTypeName='Unknown Products';
        controller.searchText='test';
        controller.multiProductCount =1;
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        ptreg.Status__c='Review';
        Update ptreg;
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.getProducts();
        controller.viewData();
        controller.viewData1();
        controller.viewData2();
        controller.viewData3();
        controller.getItems2();
        controller.clearDraft();
        controller.clearApproved();
        controller.clearReview();
        controller.clearCompleted();
        controller.getSortDirection();
        controller.searchDraft();
        controller.searchApproved();
        controller.searchReview();
        controller.searchCompleted();
        
        
        
        test.stopTest();
        Update ptreg;
        
    }
    @isTest static Void testMethod8(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg;     
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.sortDirection = 'ASC';
        controller.sortExp = 'name';
        controller.selectedStatus='Draft';
        controller.searchText='test';
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(false,ptReg));
        
        controller.viewData();
        controller.viewData1();
        controller.viewData2();
        controller.viewData3();
        controller.clearDraft();
        controller.clearApproved();
        controller.clearReview();
        controller.clearCompleted();
        controller.getSortDirection();
        controller.searchDraft();
        controller.searchApproved();
        controller.searchReview();
        controller.searchCompleted();
        
        
        
        test.stopTest();
        Update ptreg;
    }
    @isTest static Void testMethod9(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg;        
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.sortDirection = 'ASC';
        controller.sortExp = 'name';
        controller.selectedStatus='Draft';
        controller.searchText='test';
        controller.searchText1='test1';
        controller.searchText2='test2';
        controller.searchText3='test3';
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(false,ptReg));
        
        
        controller.searchDraft();
        
        controller.searchApproved();
        controller.searchReview();
        controller.searchCompleted();
        Update ptreg;
        controller.searchDraft();
        
        test.stopTest();
    }
    
    @isTest static Void testMethod10(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg; 
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('status', 'Approved');
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status2='Fill Questionnaire 3';
        controller.recordTypeName='Unknown Products';
        controller.getItems2();
        controller.Blacklist();
        Update ptreg;
        test.stopTest();
        
    }  
    
    @isTest static Void testMethod11(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg; 
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('status', 'Approved');
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status2='Fill Questionnaire 3';
        controller.recordTypeName='Unknown Products';
        controller.getItems2();
        controller.Blacklist();
        Update ptreg;
        delete ptreg;
        test.stopTest();
        
    }  
    @isTest static Void testMethod12(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        ptList[0].PDLM_Return_Product__c=true;
        ptList[0].Do_you_want_to_send_vouchers__c=true;
        update ptList[0];   
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg; 
        list<Questionnaire__c> qlist = new list<Questionnaire__c>();
        
        for(integer i= 1 ; i <4 ;i++){
            Questionnaire__c qes = new Questionnaire__c ();
            qes.Product_Test_ID__c=ptList[0].Id;
            qes.Question__c='test'+i;
            qes.Questionnaire_Batch__c='Questionnaire '+i;
            qes.Type_of_Question__c='Open-Ended';
            qlist.add(qes);
        }
        insert qlist;
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('status', 'Approved');
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status2='Fill Questionnaire 3';
        controller.recordTypeName='Unknown Products';
        controller.getItems2();
        controller.getItems3();
        controller.Status2='Fill Questionnaire 3';
        controller.Blacklist();
        Update ptreg;
        
        test.stopTest();
        
    }  
    @isTest static Void testMethodQuest1(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
         System.assert(prdList != null);
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Number_of_Reminders_sent__c = 1;
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg; 
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.Status2 = 'Fill Questionnaire 1';
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.updatePTRStatus();
        controller.Blacklist();
        controller.Status2 = 'Fill Questionnaire 2';
        controller.Blacklist();
        controller.Status2 = 'Fill Questionnaire 3';
        controller.Blacklist();
        Update ptreg;
        
        test.stopTest();
        
    }
    @isTest static Void testMethodQuest2(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
         System.assert(prdList != null);
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Number_of_Reminders_sent__c = 1;
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg; 
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        System.currentPageReference().getParameters().put('status', 'Approved');
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.selectedStatus    = 'Approved';
        controller.first();
        controller.last();
        controller.previous();
        controller.next();
        controller.selectedStatus    = 'Review';
        System.currentPageReference().getParameters().put('status', 'Review');
        controller.first();
        controller.last();
        controller.previous();
        controller.next();
        controller.selectedStatus    = 'Closed';
        System.currentPageReference().getParameters().put('status', 'Closed');
        controller.first();
        controller.last();
        controller.previous();
        controller.next();
        integer num = controller.pageNumber;
        boolean hasPrevious = controller.hasPrevious;
        boolean hasNext = controller.hasNext;
        
        test.stopTest();
        
    }
    @isTest static Void testMethodQuest3(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
         System.assert(prdList != null);
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        //List<Product_Test__c> prodTestList=new  List<Product_Test__c>();
        ptList[0].Send_discount_code__c= 'To All Rejected';
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Approved';
        ptReg.Locale__c='en_US';
        
        ptReg.Locale1__c=localeObj.Id;
        Insert ptReg; 
        List<Account> acList2= B2C_UtilityClass.getPerAccountRecordList();
        Product_Test_Registration__c ptreg1= B2C_UtilityClass.createPTRRecordsTest(acList2[0].Id,ptList[0].Id,localeObj,'Approved');
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        System.currentPageReference().getParameters().put('status', 'Approved');
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg1));
        controller.Status ='Approved';
        controller.Product ='--None--';
        controller.updatePTRStatus();
        controller.Status ='Approved';
        controller.Product ='Approved';
        controller.isHybris =true;
        controller.hybrisCount ='0';
        controller.isMultiProduct = false;
        controller.updatePTRStatus();
        controller.Status ='Approved';
        controller.Product ='Approved';
        controller.isHybris =true;
        controller.hybrisCount ='1';
        controller.isMultiProduct = false;
        controller.updatePTRStatus();
        controller.Status ='Approved';
        controller.Product ='Approved';
        controller.isHybris =true;
        controller.hybrisCount ='1';
        controller.isMultiProduct = false;
        controller.updatePTRStatus();

        
        test.stopTest();
        
    }
    @isTest static Void testMethodQuest4(){
        B2C_UtilityClass.offerlinkSetting();
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResponseGeneratorHybris());
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        localeObj.Hybris_Enabled__c =true;
        update localeObj;
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
         System.assert(prdList != null);
        List<Product_Test__c> ptList=new  List<Product_Test__c>();
        for(integer i=0;i<10;i++){ 
            Product_Test__c proTestObj = new Product_Test__c();
            proTestObj.Name = 'Product Test'+i;
            proTestObj.Product__c = prdList[0].Id;
            proTestObj.Test_Description__c = 'Test Description'+i;
            proTestObj.Test_Start_Date__c = system.today();
            proTestObj.Test_End_Date__c= system.today();  
            proTestObj.Status__c='Draft';            
            proTestObj.Locale__c = prdList[0].LocaleId__c; //added by mukul
            
            // proTestObj.Product_Review_links_for_retailers__c = 'amazon.com';
            proTestObj.Product_Review_link_for_online_shop__c = 'amazon.com';
            proTestObj.Publication_Start_Date__c = system.today();
            proTestObj.Publication_End_Date__c = system.today()+2;
            proTestObj.Enlistment_Question_1__c='Question'+i;
            proTestObj.Enlistment_Question_2__c='Question'+i;
            proTestObj.Enlistment_Question_3__c='Question'+i;
            proTestObj.Enlistment_Question_4__c='Question'+i;
            proTestObj.Enlistment_Question_5__c='Question'+i;
            proTestObj.Unknwon_PDLM_Product_CTN__c = '123';
            proTestObj.Unknwon_PDLM_Product_CTN_1__c = '123';
            proTestObj.Unknwon_PDLM_Product_CTN_2__c = '123';
            proTestObj.Unknwon_PDLM_Product_CTN_3__c = '123';
            proTestObj.Unknwon_PDLM_Product_CTN_4__c = '123';
            proTestObj.Product2__c = prdList[1].Id;
            proTestObj.Product3__c = prdList[2].Id;
            proTestObj.Product4__c = prdList[3].Id;
            proTestObj.Product5__c = prdList[4].Id;         
            proTestObj.Hybris_Enabled__c =true;         
            ptList.add(proTestObj);
            
        }
        insert ptList;
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Draft';
        ptReg.Locale__c='en_US';
        ptReg.Locale1__c=localeObj.Id;
        
        Insert ptReg;
        B2C_UtilityClass.localeTest(prdList[0].LocaleId__c);
        
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.sortDirection = 'ASC';
        controller.sortExp = 'name';
        controller.selectedStatus='Draft';
        controller.recordTypeName='Unknown Products';
        controller.searchText='test';
        controller.multiProductCount =1;
        controller.LstDraftEnlistments = new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstDraftEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        ptreg.Status__c='Review';
        Update ptreg;
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.getProducts();
        
        
        Update ptreg;
        
        test.stopTest();
        
    }
    
     @isTest static Void testMethod14(){
        
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        localeObj.Hybris_Enabled__c = true;
        update localeObj;
        List<Profile> listProfile = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);       
        System.debug('localeObj'+localeObj);
        System.runAs(userObj){
            // Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            //  Locale__c localeObj = new Locale__c();
            //localeObj.Name = 'en_US';
            //localeObj.Loacle_ID__c = 'en_US';
            //localeObj.PTP_Public_Group_Name__c = 'United States Public Group';
            //  localeObj.Hybris_Enabled__c = true;
            //        insert localeObj;
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            List<Product2> prdList=B2C_UtilityClass.createProductRecord();
            
            // List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
            List<Product_Test__c> ptList= B2C_UtilityClass.createProductTestRecordsTest(prdList);
           
            B2C_UtilityClass.createVoucherRecordsTest(ptList);
           Product_Test_Registration__c ptreg= B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[0].Id,localeObj,'Draft');
           Product_Test_Registration__c ptreg1= B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[2].Id,localeObj,'Review');
            Product_Test_Registration__c ptreg2 = B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[3].Id,localeObj,'Product Sent');
            Product_Test_Registration__c ptreg3 = B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[4].Id,localeObj,'Closed');
            
            Test.setCurrentPage(pageRef);
            test.startTest();
            pageRef.getParameters().put('Id',ptList[0].id);
            ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
            B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc);
           
            ptreg.Status__c='Draft';             
            controller.Status='Blacklisted';
            controller.Status1='Product Sent';
            controller.Status2='Blacklist';
            controller.Status3 = 'Draft';
            controller.tntlinkenabler=True;
            controller.Product = 'test';
            controller.callValidationStatus = 'test';
            controller.callValidationStock = 'test';
            controller.callValidationStockLimit = 'test';
            controller.hybrisCount2 = '1'; 
            controller.hybrisCount3 = '1'; 
            controller.hybrisCount4 = '1'; 
            controller.hybrisCount5 = '1'; 
            controller.hybrisCount = '1'; 
            controller.hybrisProduct1 = 'test';
            controller.hybrisProduct2 = 'test';
            controller.hybrisProduct3 = 'test';
            controller.hybrisProduct4 = 'test';
            controller.hybrisProduct5 = 'test';
            controller.getProducts();
            controller.updatePTRStatus();
            controller.bulkRejectPTR();
            controller.OpenReport();
            controller.UpdateTrackingNumber();
            controller.Blacklist();
            controller.getItems();
            controller.getItems1();
            controller.getItems2();
            controller.next();
            controller.first();
            controller.last();
            controller.previous();
            Boolean temp = controller.hasNext; 
            Boolean temp1 = controller.hasNextDraft; 
            Boolean temp2 = controller.hasNextApproved; 
            Boolean temp3 = controller.hasNextReview; 
            Boolean temp4 = controller.hasNextClosed;
            Boolean temp5 = controller.hasPreviousDraft;
            Boolean temp6 = controller.hasPrevious;
            Boolean temp7 = controller.hasPreviousApproved;
            Boolean temp8 = controller.hasPreviousReview;
            Boolean temp9 = controller.hasPreviousClosed;
            Integer temp10 = controller.haspageNumberDraft;
            Integer temp11 = controller.haspageNumberApproved;
            Integer temp12 = controller.haspageNumberReview;
            Integer temp13 = controller.haspageNumberClosed;
            Integer temp14 = controller.pageNumber;
           // Update ptreg;
            test.stopTest();
            
        }}
    
     @isTest static Void testMethod14New(){
        
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        localeObj.Hybris_Enabled__c = true;
        update localeObj;
        List<Profile> listProfile = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);       
        System.debug('localeObj'+localeObj);
        System.runAs(userObj){
            // Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            //  Locale__c localeObj = new Locale__c();
            //localeObj.Name = 'en_US';
            //localeObj.Loacle_ID__c = 'en_US';
            //localeObj.PTP_Public_Group_Name__c = 'United States Public Group';
            //  localeObj.Hybris_Enabled__c = true;
            //        insert localeObj;
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            List<Product2> prdList=B2C_UtilityClass.createProductRecord();
            
            // List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
            List<Product_Test__c> ptList= B2C_UtilityClass.createProductTestRecordsTest(prdList);
            PTP_Voucher__c vouch = new PTP_Voucher__c();
            vouch.Product_Test__c=ptList[0].Id;
            vouch.PTP_Voucher_For__c='Rejected';
            vouch.PTP_Voucher_Code__c='1234';
            vouch.PTP_Voucher_Discount__c='2';
            vouch.Voucher_For__c='Rejected';
            vouch.Voucher_Used_In_PTR__c = false;
            Insert vouch;
            
            ptList[0].Send_discount_code__c='To All Rejected';
            update ptList;
            B2C_UtilityClass.createVoucherRecordsTest(ptList);
            Product_Test_Registration__c ptreg= B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[0].Id,localeObj,'Draft');
           Product_Test_Registration__c ptreg1= B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[2].Id,localeObj,'Review');
            Product_Test_Registration__c ptreg2 = B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[3].Id,localeObj,'Product Sent');
            Product_Test_Registration__c ptreg3 = B2C_UtilityClass.createPTRRecordsTest(acList[0].Id,ptList[4].Id,localeObj,'Closed');
            
            Test.setCurrentPage(pageRef);
            //B2C_PTP_UpdatePTRRejectBatchClass.isVoucherRejectEnbld = true; 
            
            test.startTest();
            pageRef.getParameters().put('Id',ptList[0].id);
            ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
            B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc);
           
            ptreg.Status__c='Draft';             
            controller.Status='Blacklisted';
            controller.Status1='Product Sent';
            controller.Status2='Blacklist';
            controller.Status3 = 'Draft';
            controller.tntlinkenabler=True;
            controller.Product = 'test';
            controller.callValidationStatus = 'test';
            controller.callValidationStock = 'test';
            controller.callValidationStockLimit = 'test';
            controller.hybrisCount2 = '1'; 
            controller.hybrisCount3 = '1'; 
            controller.hybrisCount4 = '1'; 
            controller.hybrisCount5 = '1'; 
            controller.hybrisCount = '1'; 
            controller.hybrisProduct1 = 'test';
            controller.hybrisProduct2 = 'test';
            controller.hybrisProduct3 = 'test';
            controller.hybrisProduct4 = 'test';
            controller.hybrisProduct5 = 'test';
            controller.getProducts();
            controller.updatePTRStatus();
            controller.bulkRejectPTR();
            controller.OpenReport();
            controller.UpdateTrackingNumber();
            controller.Blacklist();
            controller.getItems();
            controller.getItems1();
            controller.getItems2();
            controller.next();
            controller.first();
            controller.last();
            controller.previous();
            Boolean temp = controller.hasNext; 
            Boolean temp1 = controller.hasNextDraft; 
            Boolean temp2 = controller.hasNextApproved; 
            Boolean temp3 = controller.hasNextReview; 
            Boolean temp4 = controller.hasNextClosed;
            Boolean temp5 = controller.hasPreviousDraft;
            Boolean temp6 = controller.hasPrevious;
            Boolean temp7 = controller.hasPreviousApproved;
            Boolean temp8 = controller.hasPreviousReview;
            Boolean temp9 = controller.hasPreviousClosed;
            Integer temp10 = controller.haspageNumberDraft;
            Integer temp11 = controller.haspageNumberApproved;
            Integer temp12 = controller.haspageNumberReview;
            Integer temp13 = controller.haspageNumberClosed;
            Integer temp14 = controller.pageNumber;
           // Update ptreg;
            test.stopTest();
            
        }}
    
    @isTest static Void testMethod15(){
        PageReference pageRef = Page.B2C_PTP_PTROverview;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        
        Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
        ptReg.Person_Account__c=acList[0].Id;
        ptReg.Product_Test__c=ptList[0].Id;
        ptReg.Status__c='Rejected';
        ptReg.Locale__c='en_US';
        ptReg.Number_of_Reminders_sent__c = 1;
        ptReg.Locale1__c=localeObj.Id;
        ptList[0].Send_discount_code__c = 'For Product Purchase';
        Insert ptReg; 
        
        
        
        
        
        Test.setCurrentPage(pageRef);
        test.startTest();
        System.currentPageReference().getParameters().put('id', ptList[0].Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ptList[0]);  
        B2C_PTP_PTROverviewController controller = new B2C_PTP_PTROverviewController(sc); 
        controller.isVoucherRejectEnabled = true;
        controller.Status2='Send Review reminder mail';
        controller.LstReviewEnlistments= new list<B2C_PTP_PTROverviewController.EnlistmentWrapper>();
        controller.LstReviewEnlistments.add(new B2C_PTP_PTROverviewController.EnlistmentWrapper(True,ptReg));
        controller.updatePTRStatus();
        controller.Blacklist();
        controller.isReturnProduct = '1';
        //controller.Reviewsetcon();
        
        Update ptreg;
        controller.setSortDirection('asc');
        
        test.stopTest();
        
    }
 
  
}