@isTest//(seeAllData=false)
public class B2C_PTP_ProductTestCreationExtensionTest{
    
    @isTest static Void testMethod1(){
        
        PageReference pageRef = Page.B2C_PTP_ProductTestCreation;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Hybris_Enabled__c = true;
        update localeObj;      
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        List<Group> lstGroup = new List<Group>();
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        lstGroup.add(testGroup);
        Group testGroup2 = new Group();
         testGroup2.Name = 'PTP US DA Group';
        testGroup2.DeveloperName = 'PTP_US_DA_Group1';
        lstGroup.add(testGroup2);
        Group testGroup3 = new Group();
         testGroup3.Name = 'PTP US PH Group';
        testGroup3.DeveloperName = 'PTP_US_PH_Group2';
        lstGroup.add(testGroup3);
        insert lstGroup;
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
                 listProductTest[0].Hybris_Enabled__c = true;
                 listProductTest[0].Product2__c = listProducts[1].id;
                 listProductTest[0].Product3__c = listProducts[2].id;
                 listProductTest[0].Product4__c = listProducts[3].id;
                 listProductTest[0].Product5__c = listProducts[4].id;
           		 listProductTest[0].Product_will_be_tested_in_days__c = 34;
                 update listProductTest[0];
            Test.setCurrentPage(pageRef);
            
            pageRef.getParameters().put('id',listProductTest[0].id);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc); 
            controller.strProductTestType = 'Known Products';
            controller.calculateDuration();
            controller.saveProductTest();
            controller.onchangeProductType();
            controller.cloneProductTest();
        }
        
    }
    
    
    @isTest static Void testMethod2(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[0].Test_Start_Date__c =  system.today()+2;
            listProductTest[0].Test_End_Date__c=  system.today();
            listProductTest[0].Enlistment_Question_1__c = 'Question 1';
            listProductTest[0].Enlistment_Question_2__c = 'Question 2';
            listProductTest[0].Enlistment_Question_3__c = 'Question 3';
            listProductTest[0].Enlistment_Question_4__c = 'Question 4';
            listProductTest[0].Enlistment_Question_5__c = 'Question 5';
            listProductTest[0].Product_will_be_tested_in_days__c = 34;

             listProductTest[0].Type_of_Question1__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_1__c = 'Quest 1';
        listProductTest[0].Answering_Options1__c = 'abc';
        listProductTest[0].Eligible_Answers_1__c = 'def';
        
        listProductTest[0].Type_of_Question2__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_2__c = 'Quest 2';
        listProductTest[0].Answering_Options2__c = 'abc';
        listProductTest[0].Eligible_Answers_2__c = 'def';
        
        listProductTest[0].Type_of_Question3__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_3__c = 'Quest 3';
        listProductTest[0].Answering_Options3__c = 'abc';
        listProductTest[0].Eligible_Answers_3__c = 'def';
        
        listProductTest[0].Type_of_Question4__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_4__c = 'Quest 4';
        listProductTest[0].Answering_Options4__c = 'abc';
        listProductTest[0].Eligible_Answers_4__c = 'def';
        
        listProductTest[0].Type_of_Question5__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_5__c = 'Quest 5';
        listProductTest[0].Answering_Options5__c = 'abc';
        listProductTest[0].Eligible_Answers_5__c = 'def';
        
        listProductTest[0].Type_of_Question6__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_6__c = 'Quest 6';
        listProductTest[0].Answering_Options6__c = 'abc';
        listProductTest[0].Eligible_Answers_6__c = 'def';
        
        listProductTest[0].Type_of_Question7__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_7__c = 'Quest 7';
        listProductTest[0].Answering_Options7__c = 'abc';
        listProductTest[0].Eligible_Answers_7__c = 'def';
        
        listProductTest[0].Type_of_Question8__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_8__c = 'Quest 8';
        listProductTest[0].Answering_Options8__c = 'abc';
        listProductTest[0].Eligible_Answers_8__c = 'def';
     /*   
        listProductTest[0].Type_of_Question9__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_9__c = 'Quest 9';
        listProductTest[0].Answering_Options9__c = 'abc';
        listProductTest[0].Eligible_Answers_9__c = 'def';
        
        listProductTest[0].Type_of_Question10__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_10__c = 'Quest 10';
        listProductTest[0].Answering_Options10__c = 'abc';
        listProductTest[0].Eligible_Answers_10__c = 'def'; */
        
        //end here
        //
           listProductTest[0].Platform_Name_1__c = 'Platform Name';
        listProductTest[0].Product_Review_links_for_retailers__c = 'Review Link';
        listProductTest[0].Platform_Name_2__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_2__c = 'Review Link';
        listProductTest[0].Platform_Name_3__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_3__c = 'Review Link';
        listProductTest[0].Platform_Name_4__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_4__c = 'Review Link';
        listProductTest[0].Platform_Name_5__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_5__c = 'Review Link';
        listProductTest[0].Platform_Name_6__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_6__c = 'Review Link';
        listProductTest[0].Platform_Name_7__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_7__c = 'Review Link';
        listProductTest[0].Platform_Name_8__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_8__c = 'Review Link';
        listProductTest[0].Platform_Name_9__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_9__c = 'Review Link';
        listProductTest[0].Platform_Name_10__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_10__c = 'Review Link';
       
    //    listProductTest[0].Tester_Profile_Specification__c = '';
            set<Integer> removedIndex = new set<Integer>();
            removedIndex.add(4);
            set<Integer> setAddedQuestion = new set<Integer>();
            setAddedQuestion.add(5);
             B2C_PTP_checkRecursiveExecution.isFirstExecution = false;
            update listProductTest;
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            
            controller.strProductTestType = '--None--'; 
            controller.useGITab= true;
            controller.onchangeProductType();
            controller.calculateDuration();
            controller.saveProductTest();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            System.assert(controller.listEnlistmentQuestions!=null);
            controller.delRowIndex= 4;
            controller.removeEnlistmentQuestion();
            System.assert(controller.listEnlistmentQuestions!=null);
            controller.addReviewPlatform();
            System.assert(controller.listReviewPlatform!=null);
            controller.delRowIndex1= 2;
            controller.removeReviewPlatform();
            System.assert(controller.listReviewPlatform!=null);
            
            
            
         //   stProductTest[0].Tester_Profile_Specification__c = '';
            set<Integer> removedIndex1 = new set<Integer>();
            removedIndex1.add(8);
            set<Integer> setAddedQuestion1 = new set<Integer>();
            setAddedQuestion1.add(9);
             B2C_PTP_checkRecursiveExecution.isFirstExecution = false;
            update listProductTest;
            
            ApexPages.StandardController sc1 = new ApexPages.StandardController(listProductTest[0]);  
            B2C_PTP_ProductTestCreationExtension controller1 = new B2C_PTP_ProductTestCreationExtension(sc1);
            
            controller1.strProductTestType = '--None--'; 
            controller1.useGITab= true;
            controller1.onchangeProductType();
            controller1.calculateDuration();
            controller1.saveProductTest();
            controller1.addEnlistmentQuestion();
            controller1.addEnlistmentQuestion();
            System.assert(controller.listEnlistmentQuestions!=null);
            controller1.delRowIndex= 0;
            controller1.removeEnlistmentQuestion();
            System.assert(controller.listEnlistmentQuestions!=null);
            controller.addReviewPlatform();
            System.assert(controller.listReviewPlatform!=null);
            controller.delRowIndex1= 2000;
            controller.removeReviewPlatform();
            System.assert(controller.listReviewPlatform!=null);
        }
        
    }
    
    @isTest static Void testMethod3(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Country_Code__c='US';
        localeObj.SFDC_Language_ID__c = 'de_CH';
        update localeObj;     
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);
        List<Group> lstGroup = new List<Group>();
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        lstGroup.add(testGroup);
        Group testGroup2 = new Group();
         testGroup2.Name = 'PTP US DA Group';
        testGroup2.DeveloperName = 'PTP_US_DA_Group1';
        lstGroup.add(testGroup2);
        Group testGroup3 = new Group();
         testGroup3.Name = 'PTP US PH Group';
        testGroup3.DeveloperName = 'PTP_US_PH_Group2';
        lstGroup.add(testGroup3);
        insert lstGroup;
        
        System.runAs(userObj){
            
            GroupMember gm = new  GroupMember(groupId = testGroup.id,UserOrGroupId=userObj.Id);
            insert gm;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[0].Test_Description__c = null ;
            listProductTest[0].Status__c = '' ;
            listProductTest[0].Enlistment_Question_5__c = 'Question 5';
            listProductTest[0].Platform_Name_1__c = 'Platform Name';
            listProductTest[0].Product_Review_links_for_retailers__c = 'Review Link';
            listProductTest[0].Unknwon_PDLM_Product_CTN_1__c = 'ProductCTN';
            listProductTest[0].Unknwon_PDLM_Product_CTN_2__c = 'ProductCTN';
            listProductTest[0].Unknwon_PDLM_Product_CTN_3__c = 'ProductCTN';
            listProductTest[0].Unknwon_PDLM_Product_CTN_4__c = 'ProductCTN';
            update listProductTest;
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.getProducts();
            controller.useGITab= true;
            controller.addEnlistmentQuestion();
            controller.removeEnlistmentQuestion();
            controller.returnToPage();
            controller.PreviewLink();
            controller.saveProductTest();
        }
        
    }
    
    @isTest static Void testMethod4(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Test_Description__c = null ;
            listProductTest[1].Product_Category__c= null ;
            listProductTest[1].Campaign_ID__c= null ;
            listProductTest[1].Number_of_Products__c= null ;
            listProductTest[1].Enlistment_Question_4__c = 'Question 4';
            listProductTest[1].Product_Imge_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
            update listProductTest;
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            List<Attachment> attachList2=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList2);
            List<Attachment> attachList3=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
            System.assertNotEquals(null,attachList3);

            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products'; 
            controller.useGITab= true;
            controller.unknownProductName= '';
            controller.onchangeProductType();
            controller.removeEnlistmentQuestion();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.removeReviewPlatform();
            B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList2);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
        }
        
    }
    
    @isTest static Void testMethod5(){
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale();        
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[1].Platform_Name_4__c = 'Platform Name';
        listProductTest[1].Retailer_Review_Link_4__c = 'Review Link';
        update listProductTest;
        List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
        List<Attachment> attachList2=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
        List<Attachment> attachList3=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
        
        ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc); 
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[2],attachList1);
        listProductTest[2].Product2__c = listProducts[0].Id;
        listProductTest[2].Product3__c = listProducts[1].Id;
        listProductTest[2].Product4__c = listProducts[3].Id;
        listProductTest[2].Product5__c = listProducts[4].Id;
        update listProductTest;        
        pwrapper.productTestObj=listProductTest[2];
        controller.strProductTestType = 'Known Products';
        controller.getProducts();
        controller.onchangeProductType();
        controller.checkStatusForClosed();
        controller.calculateDuration();
        controller.useGITab = true;
        controller.isErrorOccured = true;
        controller.addEnlistmentQuestion();
        controller.removeEnlistmentQuestion();
        controller.addReviewPlatform();
        controller.addReviewPlatform();
        controller.addReviewPlatform();
        controller.addReviewPlatform();
        controller.saveProductTest();
        controller.removeReviewPlatform();
        controller.AnsweringOptionVisible();
        controller.returnToPage();
        controller.PreviewLink();
        controller.getQuestionOptions(); 
        
    } 
    
    @isTest static Void testMethod6(){
        Boolean useReviewTab = true;
        Boolean useEnlistmentTab = false;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Country_Code__c='US';
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        
        List<Product_Test__c> listProductTest1 = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest1[0].Platform_Name_1__c = 'Platform Name';
        listProductTest1[0].Product_Review_links_for_retailers__c = 'Review Link';
        listProductTest1[0].Platform_Name_2__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_2__c = 'Review Link';
        listProductTest1[0].Platform_Name_3__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_3__c = 'Review Link';
        listProductTest1[0].Platform_Name_4__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_4__c = 'Review Link';
        listProductTest1[0].Platform_Name_5__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_5__c = 'Review Link';
        listProductTest1[0].Platform_Name_6__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_6__c = 'Review Link';
        listProductTest1[0].Platform_Name_7__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_7__c = 'Review Link';
        listProductTest1[0].Platform_Name_8__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_8__c = 'Review Link';
        listProductTest1[0].Platform_Name_9__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_9__c = 'Review Link';
        listProductTest1[0].Platform_Name_10__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_10__c = 'Review Link';
        listProductTest1[0].Type_of_Question1__c = 'Multiple Choice';
        listProductTest1[0].Enlistment_Question_1__c = 'Multiple Choice';
        listProductTest1[0].Answering_Options1__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question2__c = 'Multiple Choice';
        listProductTest1[0].Enlistment_Question_2__c = 'Multiple Choice';
        listProductTest1[0].Answering_Options2__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question3__c = 'Multiple Response';
        listProductTest1[0].Enlistment_Question_3__c = 'Multiple Response';
        listProductTest1[0].Answering_Options3__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question4__c = 'Multiple Response';
        listProductTest1[0].Enlistment_Question_4__c = 'Multiple Response';
        listProductTest1[0].Answering_Options4__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question5__c = 'Open-Ended';
        listProductTest1[0].Enlistment_Question_5__c = 'Open-Ended';
        listProductTest1[0].Answering_Options5__c = ''; 
        listProductTest1[0].Type_of_Question6__c = 'Multiple Choice';
        listProductTest1[0].Enlistment_Question_6__c = 'Multiple Choice';
        listProductTest1[0].Answering_Options6__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question7__c = 'Multiple Choice';
        listProductTest1[0].Enlistment_Question_7__c = 'Multiple Choice';
        listProductTest1[0].Answering_Options7__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question8__c = 'Multiple Response';
        listProductTest1[0].Enlistment_Question_8__c = 'Multiple Response';
        listProductTest1[0].Answering_Options8__c = 'Multiple Choice';
      //  listProductTest1[0].Type_of_Question9__c = 'Multiple Response';
      //  listProductTest1[0].Enlistment_Question_9__c = 'Multiple Response';
      //  listProductTest1[0].Answering_Options9__c = 'Multiple Choice';
     //   listProductTest1[0].Type_of_Question10__c = 'Open-Ended';
       // listProductTest1[0].Enlistment_Question_10__c = 'Open-Ended';
     //   listProductTest1[0].Answering_Options10__c = ''; 
        listProductTest1[0].Eligible_Answers_1__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_2__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_3__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_4__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_5__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_6__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_7__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_8__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_9__c= 'Multiple Choice';
    //    listProductTest1[0].Eligible_Answers_10__c= 'Multiple Choice';
    //    listProductTest1[0].Tester_Profile_Specification__c = '';
        listProductTest1[0].Test_Process__c = '';
        listProductTest1[0].Instruction__c = null;
      
        update listProductTest1;
         B2C_PTP_checkRecursiveExecution.isFirstExecution = false;
            List<Attachment> attachList=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest1);
         Blob bodyBlob=Blob.valueOf('termsAndCondition');
        attachList[0].body = bodyBlob ;
        update attachList;
         
     //  List<ReviewPlatformWrapper> listReviewPlatform = new List<ReviewPlatformWrapper>();
        ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest1[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.addReviewPlatform();
        controller.addReviewPlatform();
        controller.addReviewPlatform();
        controller.addReviewPlatform();
        controller.useEnlistmentTab= false;
        controller.isErrorOccured = true;
        controller.AnsweringOptionVisible();
        controller.productTestWrapperObj.productTestObj.Status__c = 'Closed - Published';
        controller.productTestWrapperObj.productTestObj.id = listProductTest1[0].Id;
        controller.productTestWrapperObj.termsAndCondition = attachList[0];
        controller.productTestWrapperObj.termsAndCondition.body = bodyBlob;
        
        controller.saveProductTest();
    
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest1[1],attachList);
        pwrapper.productTestObj=listProductTest1[1];
        pwrapper.productTestObj.No_Philips_Review__c = true;
        listProductTest1[0].Platform_Name_2__c = '';
        listProductTest1[0].Retailer_Review_Link_2__c = '';
        Boolean clear4 = true;
        set<Integer> removedIndex = new set<Integer>();
        removedIndex.add(4);
        set<Integer> setAddedQuestion = new set<Integer>();
        setAddedQuestion.add(5);
        System.debug('removedIndex'+removedIndex);
        System.debug('setAddedQuestion'+setAddedQuestion);
        listProductTest1[0].Enlistment_Question_4__c = '';
        listProductTest1[0].Type_of_Question4__c = '';
        listProductTest1[0].Answering_Options4__c ='';
        listProductTest1[0].Eligible_Answers_4__c = '';
        listProductTest1[0].Product_will_be_tested_in_days__c = 34;
        update listProductTest1;
        controller.saveProductTest();
       
         set<Integer> removedIndex1 = new set<Integer>();
            removedIndex1.add(7);
            set<Integer> setAddedQuestion1 = new set<Integer>();
            setAddedQuestion1.add(8);
             B2C_PTP_checkRecursiveExecution.isFirstExecution = false;
            update listProductTest1;
            
            ApexPages.StandardController sc1 = new ApexPages.StandardController(listProductTest1[0]);  
            B2C_PTP_ProductTestCreationExtension controller1 = new B2C_PTP_ProductTestCreationExtension(sc1);
            
            controller1.strProductTestType = '--None--'; 
            controller1.useGITab= true;
            controller1.onchangeProductType();
            controller1.calculateDuration();
            controller1.saveProductTest();
            controller1.addEnlistmentQuestion();
            controller1.addEnlistmentQuestion();
            System.assert(controller.listEnlistmentQuestions!=null);
            controller1.delRowIndex= 0;
            controller1.removeEnlistmentQuestion();
            System.assert(controller.listEnlistmentQuestions!=null);
            controller.addReviewPlatform();
            System.assert(controller.listReviewPlatform!=null);
            controller.delRowIndex1= -100;
            controller.removeReviewPlatform();
            System.assert(controller.listReviewPlatform!=null);
        
      /*  PageReference pageRef = Page.B2C_PTP_ProductTestCreation;
        Product_Test__c ptestobj = new Product_Test__c() ;
        ApexPages.StandardController sc1 = new ApexPages.StandardController(ptestobj);  
        B2C_PTP_ProductTestCreationExtension controller1 = new B2C_PTP_ProductTestCreationExtension(sc1); 
        controller1.returnToPage();    */
       
        
        
        
        
    } 
    
    @isTest static void testMethod777(){
        
        PageReference pageRef = Page.B2C_PTP_ProductTestCreation;
        Product_Test__c ptestobj = new Product_Test__c() ;
        ApexPages.StandardController sc1 = new ApexPages.StandardController(ptestobj);  
        B2C_PTP_ProductTestCreationExtension controller1 = new B2C_PTP_ProductTestCreationExtension(sc1); 
        controller1.returnToPage();
        
        
    }
    
    @isTest static Void testMethod7(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Country_Code__c='US';
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.useProductTab= true;
        controller.strProductTestType = 'Known Products';
        List<Locale__c> listlocale = controller.getLocaleRecord();
        controller.saveProductTest();
    } 
    
    @isTest static Void testMethod8(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Country_Code__c='US';
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Test_Description__c = null ;
        listProductTest[0].Campaign_ID__c = '';
        listProductTest[0].Product_Description__c = '';
        listProductTest[0].Product_Detail_Page__c = '';
        update listProductTest;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.saveProductTest();
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products'; 
        controller.saveProductTest();
        
    } 
    
    
    @isTest static Void testMethod9(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Country_Code__c='US';
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
         listProductTest[0].Platform_Name_1__c = 'Platform Name';
        listProductTest[0].Product_Review_links_for_retailers__c = 'Review Link';
        listProductTest[0].Platform_Name_2__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_2__c = 'Review Link';
        listProductTest[0].Platform_Name_3__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_3__c = 'Review Link';
        listProductTest[0].Platform_Name_4__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_4__c = 'Review Link';
        listProductTest[0].Platform_Name_5__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_5__c = 'Review Link';
        listProductTest[0].Platform_Name_6__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_6__c = 'Review Link';
        listProductTest[0].Platform_Name_7__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_7__c = 'Review Link';
        listProductTest[0].Platform_Name_8__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_8__c = 'Review Link';
        listProductTest[0].Platform_Name_9__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_9__c = 'Review Link';
        listProductTest[0].Platform_Name_10__c = 'Platform Name';
        listProductTest[0].Retailer_Review_Link_10__c = 'Review Link';
        listProductTest[0].Type_of_Question1__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_1__c = 'Multiple Choice';
        listProductTest[0].Answering_Options1__c = 'Multiple Choice';
        listProductTest[0].Type_of_Question2__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_2__c = 'Multiple Choice';
        listProductTest[0].Answering_Options2__c = 'Multiple Choice';
        listProductTest[0].Type_of_Question3__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_3__c = 'Multiple Response';
        listProductTest[0].Answering_Options3__c = 'Multiple Choice';
        listProductTest[0].Type_of_Question4__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_4__c = 'Multiple Response';
        listProductTest[0].Answering_Options4__c = 'Multiple Choice';
        listProductTest[0].Type_of_Question5__c = 'Open-Ended';
        listProductTest[0].Enlistment_Question_5__c = 'Open-Ended';
        listProductTest[0].Answering_Options5__c = ''; 
        listProductTest[0].Type_of_Question6__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_6__c = 'Multiple Choice';
        listProductTest[0].Answering_Options6__c = 'Multiple Choice';
        listProductTest[0].Type_of_Question7__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_7__c = 'Multiple Choice';
        listProductTest[0].Answering_Options7__c = 'Multiple Choice';
        listProductTest[0].Type_of_Question8__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_8__c = 'Multiple Response';
        listProductTest[0].Answering_Options8__c = 'Multiple Choice';
        listProductTest[0].Type_of_Question9__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_9__c = 'Multiple Response';
        listProductTest[0].Answering_Options9__c = 'Multiple Choice';
        listProductTest[0].Type_of_Question10__c = 'Open-Ended';
        listProductTest[0].Enlistment_Question_10__c = 'Open-Ended';
        listProductTest[0].Answering_Options10__c = ''; 
        listProductTest[0].Eligible_Answers_1__c= 'Multiple Choice';
        listProductTest[0].Eligible_Answers_2__c= 'Multiple Choice';
        listProductTest[0].Eligible_Answers_3__c= 'Multiple Choice';
        listProductTest[0].Eligible_Answers_4__c= 'Multiple Choice';
        listProductTest[0].Eligible_Answers_5__c= 'Multiple Choice';
        listProductTest[0].Eligible_Answers_6__c= 'Multiple Choice';
        listProductTest[0].Eligible_Answers_7__c= 'Multiple Choice';
        listProductTest[0].Eligible_Answers_8__c= 'Multiple Choice';
        listProductTest[0].Eligible_Answers_9__c= 'Multiple Choice';
        listProductTest[0].Eligible_Answers_10__c= 'Multiple Choice';
        listProductTest[0].Tester_Profile_Specification__c = '';
        listProductTest[0].Test_Process__c = '';
        listProductTest[0].Instruction__c = null;
        update listProductTest;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.addReviewPlatform();
        controller.useEnlistmentTab= true;
        controller.isErrorOccured = true;
        controller.AnsweringOptionVisible();
        controller.saveProductTest();
       
        List<Product_Test__c> listProductTest1 = B2C_UtilityClass.createProductTestRecords(listProducts, true);
         listProductTest1[0].Platform_Name_1__c = 'Platform Name';
        listProductTest1[0].Product_Review_links_for_retailers__c = 'Review Link';
        listProductTest1[0].Platform_Name_2__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_2__c = 'Review Link';
        listProductTest1[0].Platform_Name_3__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_3__c = 'Review Link';
        listProductTest1[0].Platform_Name_4__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_4__c = 'Review Link';
        listProductTest1[0].Platform_Name_5__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_5__c = 'Review Link';
        listProductTest1[0].Platform_Name_6__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_6__c = 'Review Link';
        listProductTest1[0].Platform_Name_7__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_7__c = 'Review Link';
        listProductTest1[0].Platform_Name_8__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_8__c = 'Review Link';
        listProductTest1[0].Platform_Name_9__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_9__c = 'Review Link';
        listProductTest1[0].Platform_Name_10__c = 'Platform Name';
        listProductTest1[0].Retailer_Review_Link_10__c = 'Review Link';
        listProductTest1[0].Type_of_Question1__c = 'Multiple Choice';
        listProductTest1[0].Enlistment_Question_1__c = 'Multiple Choice';
        listProductTest1[0].Answering_Options1__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question2__c = 'Multiple Choice';
        listProductTest1[0].Enlistment_Question_2__c = 'Multiple Choice';
        listProductTest1[0].Answering_Options2__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question3__c = 'Multiple Response';
        listProductTest1[0].Enlistment_Question_3__c = 'Multiple Response';
        listProductTest1[0].Answering_Options3__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question4__c = 'Multiple Response';
        listProductTest1[0].Enlistment_Question_4__c = 'Multiple Response';
        listProductTest1[0].Answering_Options4__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question5__c = 'Open-Ended';
        listProductTest1[0].Enlistment_Question_5__c = 'Open-Ended';
        listProductTest1[0].Answering_Options5__c = ''; 
        listProductTest1[0].Type_of_Question6__c = 'Multiple Choice';
        listProductTest1[0].Enlistment_Question_6__c = 'Multiple Choice';
        listProductTest1[0].Answering_Options6__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question7__c = 'Multiple Choice';
        listProductTest1[0].Enlistment_Question_7__c = 'Multiple Choice';
        listProductTest1[0].Answering_Options7__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question8__c = 'Multiple Response';
        listProductTest1[0].Enlistment_Question_8__c = 'Multiple Response';
        listProductTest1[0].Answering_Options8__c = 'Multiple Choice';
        //listProductTest1[0].Type_of_Question9__c = 'Multiple Response';
      //  listProductTest1[0].Enlistment_Question_9__c = 'Multiple Response';
        //listProductTest1[0].Answering_Options9__c = 'Multiple Choice';
        listProductTest1[0].Type_of_Question10__c = 'Open-Ended';
        listProductTest1[0].Enlistment_Question_10__c = 'Open-Ended';
        listProductTest1[0].Answering_Options10__c = ''; 
        listProductTest1[0].Eligible_Answers_1__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_2__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_3__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_4__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_5__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_6__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_7__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_8__c= 'Multiple Choice';
    //    listProductTest1[0].Eligible_Answers_9__c= 'Multiple Choice';
        listProductTest1[0].Eligible_Answers_10__c= 'Multiple Choice';
        listProductTest1[0].Tester_Profile_Specification__c = '';
        listProductTest1[0].Test_Process__c = '';
        listProductTest1[0].Instruction__c = null;
        update listProductTest1;
        
        ApexPages.StandardController sc1 = new ApexPages.StandardController(listProductTest1[0]);  
        B2C_PTP_ProductTestCreationExtension controller1 = new B2C_PTP_ProductTestCreationExtension(sc1);
        controller1.addReviewPlatform();
        controller1.useEnlistmentTab= true;
        controller1.isErrorOccured = true;
        controller1.AnsweringOptionVisible();
        controller1.saveProductTest();
        
        
    }   
    @isTest static Void testMethod10(){
            
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Country_Code__c='US';
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Test_Description__c = 'asdfgh' ;
        listProductTest[0].Campaign_ID__c = '123';
        listProductTest[0].Product_Description__c = 'andbvghb';
        listProductTest[0].Product_Detail_Page__c = 'nghjgjhgfh';
        update listProductTest;
        
        ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.saveProductTest();
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products'; 
        controller.saveProductTest();
        
    } 
    
     @isTest static Void testMethod11(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Country_Code__c='US';
        update localeObj;  
        Id profileId =  [SELECT Id FROM Profile WHERE Name='CMS Super User'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);   

            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             System.runAs(userObj){                                                                    
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[0].Enlistment_Question_5__c = 'Question 5';
            listProductTest[0].Platform_Name_1__c = 'Platform Name';
            listProductTest[0].Product_Review_links_for_retailers__c = 'Review Link';
            listProductTest[0].Locale__c = localeObj.id;
            update listProductTest;
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products'; 
            controller.useGITab= true;
            controller.addEnlistmentQuestion();
            controller.removeEnlistmentQuestion();
            controller.returnToPage();
            controller.PreviewLink();
            controller.saveProductTest();
        }
        
    }
    
    @isTest static Void testMethod12(){
            
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Country_Code__c='US';
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='CMS Super User'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId); 
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        System.runAs(userObj){  
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Test_Description__c = 'asdfgh' ;
        listProductTest[0].Campaign_ID__c = '123';
        listProductTest[0].Product_Description__c = 'andbvghb';
        listProductTest[0].Product_Detail_Page__c = 'nghjgjhgfh';
        
        //Added below code to enlistmenet question when type is not open ended US300932 @ Rahul Sharma
        listProductTest[0].Type_of_Question1__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_1__c = 'Quest 1';
        listProductTest[0].Answering_Options1__c = 'abc';
        listProductTest[0].Eligible_Answers_1__c = 'def';
        
        listProductTest[0].Type_of_Question2__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_2__c = 'Quest 2';
        listProductTest[0].Answering_Options2__c = 'abc';
        listProductTest[0].Eligible_Answers_2__c = 'def';
        
        listProductTest[0].Type_of_Question3__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_3__c = 'Quest 3';
        listProductTest[0].Answering_Options3__c = 'abc';
        listProductTest[0].Eligible_Answers_3__c = 'def';
        
        listProductTest[0].Type_of_Question4__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_4__c = 'Quest 4';
        listProductTest[0].Answering_Options4__c = 'abc';
        listProductTest[0].Eligible_Answers_4__c = 'def';
        
        listProductTest[0].Type_of_Question5__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_5__c = 'Quest 5';
        listProductTest[0].Answering_Options5__c = 'abc';
        listProductTest[0].Eligible_Answers_5__c = 'def';
        
        listProductTest[0].Type_of_Question6__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_6__c = 'Quest 6';
        listProductTest[0].Answering_Options6__c = 'abc';
        listProductTest[0].Eligible_Answers_6__c = 'def';
        
        listProductTest[0].Type_of_Question7__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_7__c = 'Quest 7';
        listProductTest[0].Answering_Options7__c = 'abc';
        listProductTest[0].Eligible_Answers_7__c = 'def';
        
        listProductTest[0].Type_of_Question8__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_8__c = 'Quest 8';
        listProductTest[0].Answering_Options8__c = 'abc';
        listProductTest[0].Eligible_Answers_8__c = 'def';
        
        listProductTest[0].Type_of_Question9__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_9__c = 'Quest 9';
        listProductTest[0].Answering_Options9__c = 'abc';
        listProductTest[0].Eligible_Answers_9__c = 'def';
        
        listProductTest[0].Type_of_Question10__c = 'Multiple Response';
        listProductTest[0].Enlistment_Question_10__c = 'Quest 10';
        listProductTest[0].Answering_Options10__c = 'abc';
        listProductTest[0].Eligible_Answers_10__c = 'def';
        
        //end here
        
        update listProductTest;
        B2C_PTP_checkRecursiveExecution.isFirstExecution = false;
        List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
        System.assertNotEquals(null,attachList1);
        List<Attachment> attachList2=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
        System.assertNotEquals(null,attachList2);
        List<Attachment> attachList3=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
        System.assertNotEquals(null,attachList3);
        ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.saveProductTest();
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
        List<Locale__c> listlocale = controller.getLocaleRecord();
        controller.saveProductTest();
        
        }
    } 
    
      @isTest static Void testMethod13(){
            
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Country_Code__c='US';
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='CMS Super User'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId); 
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        System.runAs(userObj){  
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Test_Description__c = 'asdfgh' ;
        listProductTest[0].Campaign_ID__c = '123';
        listProductTest[0].Product_Description__c = 'andbvghb';
        listProductTest[0].Product_Detail_Page__c = 'nghjgjhgfh';
        listProductTest[0].Type_of_Question1__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_1__c = 'Quest 1';
        listProductTest[0].Answering_Options1__c = 'abc';
        listProductTest[0].Eligible_Answers_1__c = 'abc';
        listProductTest[0].Product_will_be_tested_in_days__c = 34;
        
        //Added below code to enlistmenet question when type is not open ended US300932 @ Rahul Sharma
        listProductTest[0].Type_of_Question2__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_2__c = 'Quest 2';
        listProductTest[0].Answering_Options2__c = 'abc';
        listProductTest[0].Eligible_Answers_2__c = 'abc';
        
        listProductTest[0].Type_of_Question3__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_3__c = 'Quest 3';
        listProductTest[0].Answering_Options3__c = 'abc';
        listProductTest[0].Eligible_Answers_3__c = 'abc';
        
        listProductTest[0].Type_of_Question4__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_4__c = 'Quest 4';
        listProductTest[0].Answering_Options4__c = 'abc';
        listProductTest[0].Eligible_Answers_4__c = 'abc';
        
        listProductTest[0].Type_of_Question5__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_5__c = 'Quest 5';
        listProductTest[0].Answering_Options5__c = 'abc';
        listProductTest[0].Eligible_Answers_5__c = 'abc';
        
        listProductTest[0].Type_of_Question6__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_6__c = 'Quest 6';
        listProductTest[0].Answering_Options6__c = 'abc';
        listProductTest[0].Eligible_Answers_6__c = 'abc';
        
        listProductTest[0].Type_of_Question7__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_7__c = 'Quest 7';
        listProductTest[0].Answering_Options7__c = 'abc';
        listProductTest[0].Eligible_Answers_7__c = 'abc';
        
        listProductTest[0].Type_of_Question8__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_8__c = 'Quest 8';
        listProductTest[0].Answering_Options8__c = 'abc';
        listProductTest[0].Eligible_Answers_8__c = 'abc';
        
        listProductTest[0].Type_of_Question9__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_9__c = 'Quest 9';
        listProductTest[0].Answering_Options9__c = 'abc';
        listProductTest[0].Eligible_Answers_9__c = 'abc';
        
        listProductTest[0].Type_of_Question10__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_10__c = 'Quest 10';
        listProductTest[0].Answering_Options10__c = 'abc';
        listProductTest[0].Eligible_Answers_10__c = 'abc';
        
        //end here
        update listProductTest;
        B2C_PTP_checkRecursiveExecution.isFirstExecution = false;
        ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.saveProductTest();
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
        List<Locale__c> listlocale = controller.getLocaleRecord();
        controller.saveProductTest();
        
        }
    } 
    
     @isTest static Void testMethodSummary(){
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale();        
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(6,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[1].Status__c = 'Closed - Published';
        listProductTest[1].Maximum_Number_of_Eligible_Enlistments__c = 8;
        listProductTest[1].Test_Summary__c = '';
        update listProductTest;
        List<Attachment> attachList=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
         Blob bodyBlob=Blob.valueOf('termsAndCondition');
        attachList[0].body = bodyBlob ;
        update attachList;
        ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc); 
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList);
        pwrapper.productTestObj=listProductTest[1];
        controller.useGITab = true;
        controller.strProductTestType = 'Unknown Products';
        pwrapper.termsAndCondition.body = bodyBlob;
        system.debug('--- Tnc Body' + pwrapper.termsAndCondition.body ) ;
        controller.calculateDuration();
      // controller.isErrorOccured = true;
        controller.saveProductTest();
    } 
    @isTest static Void saveProductTestMethod(){
        
        PageReference pageRef = Page.B2C_PTP_ProductTestCreation;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);        
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
 
            Test.setCurrentPage(pageRef);
            
            pageRef.getParameters().put('id',listProductTest[0].id);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.useEnlistmentTab=true; 
            controller.strProductTestType = 'Campaign Product';
            //controller.productTestWrapperObj=null;
            controller.calculateDuration();
            controller.saveProductTest();
            controller.useEnlistmentTab=false; 
            controller.strProductTestType = 'Unknown Products';
            controller.saveProductTest();
            controller.onchangeProductType();
            controller.cloneProductTest();
        }
        
    }
    
    @isTest static Void testMethod15(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Test_Description__c = null ;
            listProductTest[1].Product_Category__c= null ;
            listProductTest[1].Campaign_ID__c= null ;
            listProductTest[1].Number_of_Products__c= null ;
            listProductTest[1].Enlistment_Question_4__c = 'Question 4';
            listProductTest[1].Product_Imge_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
            update listProductTest;
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            attachList1[1].Description = 'Product Image 3';
            update attachList1[1];
            attachList1[2].Description = 'Product Image 4';
            update attachList1[2];
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products'; 
            controller.useGITab= true;
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.delRowIndex2= 2;
            controller.removeProduct();
            B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList1);
            controller.saveProductTest();
        }
        
    }
    
    @isTest static Void testMethod16(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Test_Description__c = null ;
            listProductTest[1].Product_Category__c= null ;
            listProductTest[1].Campaign_ID__c= null ;
            listProductTest[1].Number_of_Products__c= null ;
            listProductTest[1].Enlistment_Question_4__c = 'Question 4';
            /*listProductTest[1].Product_Name_1__c= 'Product 1';
            listProductTest[1].Product_Name_1__c= 'Product 2';
            listProductTest[1].Product_Name_1__c= 'Product 3';
            listProductTest[1].Product_Name_1__c= 'Product 4';*/
            listProductTest[1].Product_Imge_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
            update listProductTest;
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            attachList1[1].Description = 'Product Image 1';
            update attachList1[1];
            attachList1[2].Description = 'Product Image 2';
            update attachList1[2];
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            
            controller.strProductTestType = 'Unknown Products'; 
            controller.useGITab= true;
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.delRowIndex2= 1;
            controller.removeProduct();
            B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList1);
            controller.saveProductTest();
        }
        
    }
    
    @isTest 
    static Void testMethod17(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Test_Description__c = null ;
            listProductTest[1].Product_Category__c= null ;
            listProductTest[1].Campaign_ID__c= null ;
            listProductTest[1].Number_of_Products__c= null ;
            listProductTest[1].Enlistment_Question_4__c = 'Question 4';
            listProductTest[1].Product_Imge_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
            update listProductTest;
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            attachList1[1].Description = 'Manual 1';
            update attachList1[1];
            attachList1[2].Description = 'Manual 2';
            update attachList1[2];
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products'; 
            controller.useGITab= true;
            controller.unknownProductName= 'abc';
            
            B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList1);
            controller.saveProductTest();
        }
        }
         @isTest 
         static Void testMethod18(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Test_Description__c = null ;
            listProductTest[1].Product_Category__c= null ;
            listProductTest[1].Campaign_ID__c= null ;
            listProductTest[1].Number_of_Products__c= null ;
            listProductTest[1].Enlistment_Question_4__c = 'Question 4';
            listProductTest[1].Product_Imge_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
            update listProductTest;
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            attachList1[1].Description = 'Manual 3';
            update attachList1[1];
            attachList1[2].Description = 'Manual 4';
            update attachList1[2];
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products'; 
            controller.useGITab= true;
            controller.unknownProductName= 'abc';
            B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList1);
            controller.saveProductTest();
        }
    }
    
     @isTest 
         static Void testMethod19(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Test_Description__c = null ;
            listProductTest[1].Product_Category__c= null ;
            listProductTest[1].Campaign_ID__c= null ;
            listProductTest[1].Number_of_Products__c= null ;
            listProductTest[1].Enlistment_Question_4__c = 'Question 4';
            listProductTest[1].Product_Imge_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
            update listProductTest;
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
             
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Campaign Product'; 
            controller.useGITab= true;
            controller.unknownProductName= 'abc';
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.onchangeHybris();
            B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
        }
    }
    
     @isTest 
         static Void testMethod20(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Hybris_Enabled__c= true;
            listProductTest[1].Product_Review_links_for_retailers__c= 'www.google.com';
            listProductTest[1].No_Philips_Review__c = true;
            update listProductTest[1];
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Known Product'; 
            controller.useReviewTab= true;
            controller.unknownProductName= 'abc';
            controller.useReviewTab =true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.onchangeHybris();
            controller.saveProductTest();
        }
    }
 
  @isTest static Void testMethod21(){
        
        PageReference pageRef = Page.B2C_PTP_ProductTestCreation;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Hybris_Enabled__c = true;
        update localeObj;      
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
                 listProductTest[0].Hybris_Enabled__c = true;
                 listProductTest[0].Do_you_want_to_send_vouchers__c = true;
                 listProductTest[0].No_Philips_Review__c = false;
                 listProductTest[0].Hybris_Enabled__c= true;
                 listProductTest[0].Hybris_Discount__c = 101;
                 update listProductTest[0];
            Test.setCurrentPage(pageRef);
            
            //pageRef.getParameters().put('id',listProductTest[0].id);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc); 
            controller.strProductTestType = 'Known Products';
            controller.useGITab =true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.calculateDuration();
            controller.saveProductTest();
            controller.onchangeProductType();
            controller.cloneProductTest();
        }
        
    }
    @isTest static Void testMethod22(){
        
        PageReference pageRef = Page.B2C_PTP_ProductTestCreation;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Hybris_Enabled__c = true;
        update localeObj;      
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
            Test.setCurrentPage(pageRef);
            
            pageRef.getParameters().put('id',listProductTest[0].id);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc); 
            controller.strProductTestType = 'UnKnown Products';
            controller.useGITab =true;
            controller.unknownProductCTN ='';
            controller.saveProductTest();
        }
        
    }
    
    @isTest 
         static Void testMethod23(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        localeObj.Country_Code__c = 'BE';
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Hybris_Enabled__c= true;
            listProductTest[1].No_Philips_Review__c = true;
            update listProductTest[1];
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Campaign Product'; 
            controller.useReviewTab= true;
            controller.unknownProductName= 'abc';
            controller.saveProductTest();
        }
    }
        
    @isTest static Void testMethod24(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            
           update listProductTest[1];
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products'; 
            controller.unknownProductName= 'abc';
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.saveProductTest();
            
            controller.addProduct();
            controller.addProduct();
            controller.delRowIndex2= 1;
            controller.removeProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
             // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.saveProductTest();
            
            
        }
        
    }
     @isTest static Void testMethod25(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
           update listProductTest[1];
                       
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products'; 
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.delRowIndex2= 1;
            controller.removeProduct();
            controller.delRowIndex2= 2;
            controller.removeProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            System.assert(controller.listMultiPrdt!=null);
            controller.saveProductTest();
            
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.delRowIndex2= 1;
            controller.removeProduct();
            controller.delRowIndex2= 2;
            controller.removeProduct();
            controller.delRowIndex2= 3;
            controller.removeProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            System.assert(controller.listMultiPrdt!=null);
            controller.saveProductTest();
            
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.delRowIndex2= 1;
            controller.removeProduct();
            controller.delRowIndex2= 2;
            controller.removeProduct();
            controller.delRowIndex2= 4;
            controller.removeProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            System.assert(controller.listMultiPrdt!=null);
            controller.saveProductTest();
            
            
        }
        
    }
    
    
    @isTest static Void testMethod30(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[0].Unknwon_PDLM_Product_CTN_2__c = 'ctn2';
            listProductTest[0].Unknwon_PDLM_Product_CTN_3__c = 'ctn3';
            listProductTest[0].Unknwon_PDLM_Product_CTN_4__c = 'ctn4';
            listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
        listProductTest[0].Product_will_be_tested_in_days__c = 34;
           update listProductTest[0];
          List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
        controller.unknownProductCTN = 'ctn1';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
             system.debug('controller.listMultiPrdt'+controller.listMultiPrdt.size());
            System.assert(controller.listMultiPrdt!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
        
    }
    
     @isTest static Void testMethod31(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[0].Unknwon_PDLM_Product_CTN_2__c = 'ctn2';
            listProductTest[0].Unknwon_PDLM_Product_CTN_3__c = 'ctn3';
            listProductTest[0].Unknwon_PDLM_Product_CTN_4__c = 'ctn4';
            listProductTest[0].Product_Name_1__c= 'prd1';
            listProductTest[0].Product_Name_2__c= 'prd2';
            listProductTest[0].Product_Name_3__c= 'prd3';
            listProductTest[0].Product_Name_4__c= 'prd4';
            listProductTest[0].Product_Description_1__c= '';
            listProductTest[0].Product_Description_2__c= '';
            listProductTest[0].Product_Description_3__c= '';
            listProductTest[0].Product_Description_4__c= '';
            listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
         listProductTest[0].Product_will_be_tested_in_days__c = 34;
           update listProductTest[0];
          List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
        controller.unknownProductCTN = 'ctn1';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
             system.debug('controller.listMultiPrdt'+controller.listMultiPrdt.size());
            System.assert(controller.listMultiPrdt!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
        
    }
    
     @isTest static Void testMethod32(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[0].Unknwon_PDLM_Product_CTN_2__c = 'ctn2';
            listProductTest[0].Unknwon_PDLM_Product_CTN_3__c = 'ctn3';
            listProductTest[0].Unknwon_PDLM_Product_CTN_4__c = 'ctn4';
            listProductTest[0].Product_Description_1__c= 'des1';
            listProductTest[0].Product_Description_2__c= 'des2';
            listProductTest[0].Product_Description_3__c= 'des3';
            listProductTest[0].Product_Description_4__c= 'des4';
            listProductTest[0].Product_Name_1__c= '';
            listProductTest[0].Product_Name_2__c= '';
            listProductTest[0].Product_Name_3__c= '';
            listProductTest[0].Product_Name_4__c= '';
            listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
         listProductTest[0].Product_will_be_tested_in_days__c = 34;
           update listProductTest[0];
          List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
        controller.unknownProductCTN = 'ctn1';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
             system.debug('controller.listMultiPrdt'+controller.listMultiPrdt.size());
            System.assert(controller.listMultiPrdt!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
        
    }
    
     @isTest static Void testMethod33(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
                                                                            
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        
        listProductTest[0].Product_Name_1__c= 'prd1';
            listProductTest[0].Product_Name_2__c= 'prd2';
            listProductTest[0].Product_Name_3__c= 'prd3';
            listProductTest[0].Product_Name_4__c= 'prd4';
            listProductTest[0].Product_Description_1__c= 'des1';
            listProductTest[0].Product_Description_2__c= 'des2';
            listProductTest[0].Product_Description_3__c= 'des3';
            listProductTest[0].Product_Description_4__c= 'des4';
            listProductTest[0].Unknwon_PDLM_Product_CTN_1__c = '';
            listProductTest[0].Unknwon_PDLM_Product_CTN_2__c = '';
            listProductTest[0].Unknwon_PDLM_Product_CTN_3__c = '';
            listProductTest[0].Unknwon_PDLM_Product_CTN_4__c = '';
          
            
             listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
         listProductTest[0].Product_will_be_tested_in_days__c = 34;
           update listProductTest[0];
          List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            System.assert(controller.listMultiPrdt!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
        
    }
    
     @isTest static Void testMethod34(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[0].Product_Description_1__c= 'des1';
            listProductTest[0].Product_Description_2__c= 'des2';
            listProductTest[0].Product_Description_3__c= 'des3';
            listProductTest[0].Product_Description_4__c= 'des4';
            listProductTest[0].Product2__c = listProducts[1].id;
                 listProductTest[0].Product3__c = listProducts[2].id;
                 listProductTest[0].Product4__c = listProducts[3].id;
                 listProductTest[0].Product5__c = listProducts[4].id;
        
            listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
         listProductTest[0].Product_will_be_tested_in_days__c = 34;
           update listProductTest[0];
          List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Known Products';
        controller.unknownProductCTN = 'ctn1';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
             system.debug('controller.listMultiPrdt'+controller.listMultiPrdt.size());
            System.assert(controller.listMultiPrdt!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
        
    }
    
     @isTest static Void testMethod35(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Product_Name_1__c= 'prd1';
            listProductTest[0].Product_Name_2__c= 'prd2';
            listProductTest[0].Product_Name_3__c= 'prd3';
            listProductTest[0].Product_Name_4__c= 'prd4';
            listProductTest[0].Product_Description_1__c= '';
            listProductTest[0].Product_Description_2__c= '';
            listProductTest[0].Product_Description_3__c= '';
            listProductTest[0].Product_Description_4__c= '';
            listProductTest[0].Product2__c = listProducts[1].id;
                 listProductTest[0].Product3__c = listProducts[2].id;
                 listProductTest[0].Product4__c = listProducts[3].id;
                 listProductTest[0].Product5__c = listProducts[4].id;
            
             listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
           update listProductTest[0];
          List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Known Products';
        controller.unknownProductCTN = 'ctn1';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            System.assert(controller.listMultiPrdt!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
        
    }
    
    @isTest static Void testMethod36(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
           update listProductTest[0];
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            system.debug('controller.listReviewPlatform'+controller.listReviewPlatform);
             system.debug('controller.listReviewPlatform'+controller.listReviewPlatform.size());
            System.assert(controller.listReviewPlatform!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
    }
    @isTest static Void testMethod37(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
            listProductTest[0].No_Philips_Review__c= true;
            listProductTest[0].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[0].Unknwon_PDLM_Product_CTN_2__c = 'ctn2';
            listProductTest[0].Unknwon_PDLM_Product_CTN_3__c = 'ctn3';
            listProductTest[0].Unknwon_PDLM_Product_CTN_4__c = 'ctn4';
           update listProductTest[0];
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
           controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.delRowIndex1= 1;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 2;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 3;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 4;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 5;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 6;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 7;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 8;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 9;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 10;
            controller.removeReviewPlatform();
            controller.saveProductTest();
            system.debug('controller.listReviewPlatform'+controller.listReviewPlatform);
             system.debug('controller.listReviewPlatform'+controller.listReviewPlatform.size());
            System.assert(controller.listReviewPlatform!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
    }
    
    @isTest static Void testMethod38(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
           update listProductTest[0];
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
           controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.delRowIndex= 4;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 5;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 6;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 7;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 8;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 9;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 10;
            controller.removeEnlistmentQuestion();
            controller.saveProductTest();
            system.debug('controller.listReviewPlatform'+controller.listReviewPlatform);
             system.debug('controller.listReviewPlatform'+controller.listReviewPlatform.size());
            System.assert(controller.listReviewPlatform!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
    }
    
     @isTest static Void testMethod39(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
           update listProductTest[0];
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
           controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.delRowIndex1= 1;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 2;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 3;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 4;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 5;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 6;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 7;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 8;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 9;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 10;
            controller.removeReviewPlatform();
            controller.saveProductTest();
            system.debug('controller.listReviewPlatform'+controller.listReviewPlatform);
             system.debug('controller.listReviewPlatform'+controller.listReviewPlatform.size());
            System.assert(controller.listReviewPlatform!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
    }
    
     @isTest static Void testMethod40(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        localeObj.Process__c = 'pr';
        localeObj.Instructions__c = 'pr';   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
            listProductTest[0].Maximum_Number_of_Eligible_Enlistments__c = 8;
           update listProductTest[0];
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.unknownProductCTN = 'ctn';
        controller.useGITab= true;
        controller.strProductTestType = 'Unknown Products';
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
    }
    
    @isTest static Void testMethodSummary1(){
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale();        
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(6,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[1].Product_Description__c = 'des';
        listProductTest[1].Product_Category__c = 'cat';
        listProductTest[1].Maximum_Number_of_Eligible_Enlistments__c = 8;
        listProductTest[1].Test_Summary__c = '';
        update listProductTest;
        List<Attachment> attachList=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
         attachList[0].Description = 'Manual';
             Blob bodyBlob2=Blob.valueOf('Manual');
             attachList[0].body = bodyBlob2;
            update attachList[0];
            attachList[1].Description = 'Manual 1';
             Blob bodyBlob=Blob.valueOf('Manual 1');
             attachList[1].body = bodyBlob ;
            update attachList[1];
            attachList[2].Description = 'Manual 2';
            Blob bodyBlob1=Blob.valueOf('Manual 2');
             attachList[2].body = bodyBlob1;
            update attachList[2];ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        
        controller.productTestWrapperObj.manualAttachment1 = attachList[1];
            controller.productTestWrapperObj.manualAttachment1.body = bodyBlob;
            controller.productTestWrapperObj.manualAttachment2 = attachList[2];
            controller.productTestWrapperObj.manualAttachment2.body = bodyBlob1;
            controller.productTestWrapperObj.manualAttachment = attachList[0];
            controller.productTestWrapperObj.manualAttachment.body = bodyBlob2;
            controller.saveProductTest();
             
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList);
        pwrapper.productTestObj=listProductTest[1];
        controller.strProductTestType = 'Unknown Products';
        pwrapper.manualAttachment1.body = bodyBlob;
        pwrapper.manualAttachment2.body = bodyBlob1;
        pwrapper.manualAttachment.body = bodyBlob2;
            
        system.debug('--- Tnc Body' + pwrapper.manualAttachment.body ) ;
        system.debug('--- Tnc Body' + pwrapper.manualAttachment) ;
        controller.calculateDuration();
        controller.saveProductTest();
    } 
    
    @isTest static Void testMethodSummary2(){
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale();        
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(6,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[1].Product_Description__c = 'des';
        listProductTest[1].Product_Category__c = 'cat';
        listProductTest[1].Maximum_Number_of_Eligible_Enlistments__c = 8;
        listProductTest[1].Test_Summary__c = '';
        update listProductTest;
        List<Attachment> attachList=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
            attachList[1].Description = 'Manual 3';
             Blob bodyBlob=Blob.valueOf('Manual 3');
             attachList[1].body = bodyBlob ;
            update attachList[1];
            attachList[2].Description = 'Manual 4';
            Blob bodyBlob1=Blob.valueOf('Manual 4');
             attachList[2].body = bodyBlob1;
            update attachList[2];ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        
        controller.productTestWrapperObj.manualAttachment3 = attachList[1];
            controller.productTestWrapperObj.manualAttachment3.body = bodyBlob;
            controller.productTestWrapperObj.manualAttachment4 = attachList[2];
            controller.productTestWrapperObj.manualAttachment4.body = bodyBlob1;
            controller.saveProductTest();
             
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList);
        pwrapper.productTestObj=listProductTest[1];
        controller.strProductTestType = 'Unknown Products';
        pwrapper.manualAttachment3.body = bodyBlob;
        pwrapper.manualAttachment4.body = bodyBlob1;
            
        system.debug('--- Tnc Body' + pwrapper.manualAttachment.body ) ;
        system.debug('--- Tnc Body' + pwrapper.manualAttachment) ;
        controller.calculateDuration();
        controller.saveProductTest();
    } 
    
    @isTest static Void testMethodSummary3(){
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale();        
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(6,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[1].Product_Description__c = 'des';
        listProductTest[1].Product_Category__c = 'cat';
        listProductTest[1].Maximum_Number_of_Eligible_Enlistments__c = 8;
        listProductTest[1].Test_Summary__c = '';
        update listProductTest;
        List<Attachment> attachList=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
         attachList[0].Description = 'Product Image';
             Blob bodyBlob2=Blob.valueOf('Product Image');
             attachList[0].body = bodyBlob2;
            update attachList[0];
            attachList[1].Description = 'Product Image 1';
             Blob bodyBlob=Blob.valueOf('Product Image 1');
             attachList[1].body = bodyBlob ;
            update attachList[1];
            attachList[2].Description = 'Product Image 2';
            Blob bodyBlob1=Blob.valueOf('Product Image 2');
             attachList[2].body = bodyBlob1;
            update attachList[2];ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        
        controller.productTestWrapperObj.productImage1= attachList[1];
            controller.productTestWrapperObj.productImage1.body = bodyBlob;
            controller.productTestWrapperObj.productImage2= attachList[2];
            controller.productTestWrapperObj.productImage2.body = bodyBlob1;
            controller.productTestWrapperObj.productImage= attachList[0];
            controller.productTestWrapperObj.productImage.body = bodyBlob2;
            controller.saveProductTest();
             
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList);
        pwrapper.productTestObj=listProductTest[1];
        controller.strProductTestType = 'Unknown Products';
        pwrapper.productImage1.body = bodyBlob;
        pwrapper.productImage2.body = bodyBlob1;
        pwrapper.productImage.body = bodyBlob2;
            
        system.debug('--- Tnc Body' + pwrapper.productImage.body ) ;
        system.debug('--- Tnc Body' + pwrapper.productImage) ;
        controller.calculateDuration();
        controller.saveProductTest();
    } 
    
    @isTest static Void testMethodSummary4(){
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale();        
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(6,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        //Product records should be inserted successfully
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[1].Product_Description__c = 'des';
        listProductTest[1].Product_Category__c = 'cat';
        listProductTest[1].Maximum_Number_of_Eligible_Enlistments__c = 8;
        listProductTest[1].Test_Summary__c = '';
        listProductTest[1].Product_will_be_tested_in_days__c = 34;
        update listProductTest;
        List<Attachment> attachList=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
        // Product Test records should be inserted successfully
          System.assertNotEquals(null,attachList);
            attachList[1].Description = 'Product Image 3';
             Blob bodyBlob=Blob.valueOf('Product Image 3');
             attachList[1].body = bodyBlob ;
            update attachList[1];
            attachList[2].Description = 'Product Image 4';
            Blob bodyBlob1=Blob.valueOf('Product Image 4');
             attachList[2].body = bodyBlob1;
            update attachList[2];ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        
            controller.productTestWrapperObj.productImage3= attachList[1];
            controller.productTestWrapperObj.productImage3.body = bodyBlob;
            controller.productTestWrapperObj.productImage4= attachList[2];
            controller.productTestWrapperObj.productImage4.body = bodyBlob1;
            controller.saveProductTest();
             
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList);
        pwrapper.productTestObj=listProductTest[1];
        controller.strProductTestType = 'Unknown Products';
        pwrapper.productImage3.body = bodyBlob;
        pwrapper.productImage4.body = bodyBlob1;
            
        system.debug('--- Tnc Body' + pwrapper.productImage3.body ) ;
        system.debug('--- Tnc Body' + pwrapper.productImage3) ;
        controller.calculateDuration();
        controller.saveProductTest();
    } 
    @isTest static Void testMethodValidationPrd1(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();   
            
        }
        
    }
    @isTest static Void testMethodValidationPrd1Review(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
            
        }
        
    }
    @isTest static Void testMethodValidationPrd2(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();   
            
        }
        
    }
    @isTest static Void testMethodValidationPrd2Review(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
            
        }
        
    }
    @isTest static Void testMethodValidationPrd3(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
            
        }
        
    }
    @isTest static Void testMethodValidationPrd3Review(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    @isTest static Void testMethodValidationPrd4(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
            
        }
        
    }
    @isTest static Void testMethodValidationPrd4Review(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_3__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    @isTest static Void testMethodValidationPrd5(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
            
        }
        
    }
    @isTest static Void testMethodValidationPrd5Review(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        localeObj.PTP_Public_DA_Group_Name__c = 'PTP US DA Group';
        
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        List<Group> lstGroup = new List<Group>();
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        lstGroup.add(testGroup);
        Group testGroup2 = new Group();
         testGroup2.Name = 'PTP US DA Group';
        testGroup2.DeveloperName = 'PTP_US_DA_Group1';
        lstGroup.add(testGroup2);
        Group testGroup3 = new Group();
         testGroup3.Name = 'PTP US PH Group';
        testGroup3.DeveloperName = 'PTP_US_PH_Group2';
        lstGroup.add(testGroup3);
        insert lstGroup;
        System.runAs(userObj){
		
		 GroupMember gm = new  GroupMember(groupId = lstGroup[1].id,UserOrGroupId=userObj.Id);
            insert gm;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_4__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    
     @isTest static Void testMethodValidationPrd6Review(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        localeObj.PTP_Public_PH_Group_Name__c = 'PTP US PH Group';
        
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        List<Group> lstGroup = new List<Group>();
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        lstGroup.add(testGroup);
        Group testGroup2 = new Group();
         testGroup2.Name = 'PTP US DA Group';
        testGroup2.DeveloperName = 'PTP_US_DA_Group1';
        lstGroup.add(testGroup2);
        Group testGroup3 = new Group();
         testGroup3.Name = 'PTP US PH Group';
        testGroup3.DeveloperName = 'PTP_US_PH_Group2';
        lstGroup.add(testGroup3);
        insert lstGroup;
        System.runAs(userObj){
		
		 GroupMember gm = new  GroupMember(groupId = lstGroup[2].id,UserOrGroupId=userObj.Id);
            insert gm;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_4__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    
     @isTest static Void testMethodValidationPrd6ReviewNew(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        localeObj.PTP_Public_PH_Group_Name__c = 'PTP US PH Group';
        
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        List<Group> lstGroup = new List<Group>();
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        lstGroup.add(testGroup);
        Group testGroup2 = new Group();
         testGroup2.Name = 'PTP US DA Group';
        testGroup2.DeveloperName = 'PTP_US_DA_Group1';
        lstGroup.add(testGroup2);
        Group testGroup3 = new Group();
         testGroup3.Name = 'PTP US PH Group';
        testGroup3.DeveloperName = 'PTP_US_PH_Group2';
        lstGroup.add(testGroup3);
        insert lstGroup;
        System.runAs(userObj){
		
		 GroupMember gm = new  GroupMember(groupId = lstGroup[2].id,UserOrGroupId=userObj.Id);
            insert gm;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_4__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            B2C_PTP_ProductTestCreationExtension.EnlistmentQuestionWrapper Enlistwrapper = 
                new B2C_PTP_ProductTestCreationExtension.EnlistmentQuestionWrapper(False,5,'Multiple Choice','Choose one',
                                                                                   'What is the reason?','Which one?');
            
            controller.addEnlistmentQuestion();
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    
     @isTest static Void testMethodValidationPrd7Review(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        localeObj.PTP_Public_DA_Group_Name__c = 'PTP US PH Group';
         localeObj.PTP_Public_PH_Group_Name__c = 'PTP US PH Group';
        
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        List<Group> lstGroup = new List<Group>();
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        lstGroup.add(testGroup);
        Group testGroup2 = new Group();
         testGroup2.Name = 'PTP US DA Group';
        testGroup2.DeveloperName = 'PTP_US_DA_Group1';
        lstGroup.add(testGroup2);
        Group testGroup3 = new Group();
         testGroup3.Name = 'PTP US PH Group';
        testGroup3.DeveloperName = 'PTP_US_PH_Group2';
        lstGroup.add(testGroup3);
        insert lstGroup;
        System.runAs(userObj){
		
		 GroupMember gm = new  GroupMember(groupId = lstGroup[2].id,UserOrGroupId=userObj.Id);
            insert gm;
            GroupMember gm2 = new  GroupMember(groupId = lstGroup[1].id,UserOrGroupId=userObj.Id);
            insert gm2;
            GroupMember gm3 = new  GroupMember(groupId = lstGroup[0].id,UserOrGroupId=userObj.Id);
            insert gm3;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_4__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    
      @isTest static Void testMethod13forEnlistmentOpen(){
            
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        localeObj.Country_Code__c='US';
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='CMS Super User'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId); 
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        System.runAs(userObj){  
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Test_Description__c = 'asdfgh' ;
        listProductTest[0].Campaign_ID__c = '123';
        listProductTest[0].Product_Description__c = 'andbvghb';
        listProductTest[0].Product_Detail_Page__c = 'nghjgjhgfh';
        listProductTest[0].Type_of_Question1__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_1__c = 'Quest 1';
        listProductTest[0].Answering_Options1__c = 'abc';
        listProductTest[0].Eligible_Answers_1__c = 'abc';
        listProductTest[0].Product_will_be_tested_in_days__c = 34;
        listProductTest[0].Status__c = 'Enlistment Open';
        
        //Added below code to enlistmenet question when type is not open ended US300932 @ Rahul Sharma
        listProductTest[0].Type_of_Question2__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_2__c = 'Quest 2';
        listProductTest[0].Answering_Options2__c = 'abc';
        listProductTest[0].Eligible_Answers_2__c = 'abc';
        
        listProductTest[0].Type_of_Question3__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_3__c = 'Quest 3';
        listProductTest[0].Answering_Options3__c = 'abc';
        listProductTest[0].Eligible_Answers_3__c = 'abc';
        
        listProductTest[0].Type_of_Question4__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_4__c = 'Quest 4';
        listProductTest[0].Answering_Options4__c = 'abc';
        listProductTest[0].Eligible_Answers_4__c = 'abc';
        
        listProductTest[0].Type_of_Question5__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_5__c = 'Quest 5';
        listProductTest[0].Answering_Options5__c = 'abc';
        listProductTest[0].Eligible_Answers_5__c = 'abc';
        
        listProductTest[0].Type_of_Question6__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_6__c = 'Quest 6';
        listProductTest[0].Answering_Options6__c = 'abc';
        listProductTest[0].Eligible_Answers_6__c = 'abc';
        
        listProductTest[0].Type_of_Question7__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_7__c = 'Quest 7';
        listProductTest[0].Answering_Options7__c = 'abc';
        listProductTest[0].Eligible_Answers_7__c = 'abc';
        
        listProductTest[0].Type_of_Question8__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_8__c = 'Quest 8';
        listProductTest[0].Answering_Options8__c = 'abc';
        listProductTest[0].Eligible_Answers_8__c = 'abc';
        
        listProductTest[0].Type_of_Question9__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_9__c = 'Quest 9';
        listProductTest[0].Answering_Options9__c = 'abc';
        listProductTest[0].Eligible_Answers_9__c = 'abc';
        
        listProductTest[0].Type_of_Question10__c = 'Multiple Choice';
        listProductTest[0].Enlistment_Question_10__c = 'Quest 10';
        listProductTest[0].Answering_Options10__c = 'abc';
        listProductTest[0].Eligible_Answers_10__c = 'abc';
        
        //end here
        update listProductTest;
        B2C_PTP_checkRecursiveExecution.isFirstExecution = false;
        ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.saveProductTest();
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
        List<Locale__c> listlocale = controller.getLocaleRecord();
        controller.saveProductTest();
        
        }
    } 
    
     @isTest static Void testMethodValidationPrd1ForEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Status__c = 'Enlistment Open';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();   
            
        }
        
    }
    @isTest static Void testMethodValidationPrd1ReviewforEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Status__c = 'Enlistment Open';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
            
        }
        
    }
    @isTest static Void testMethodValidationPrd2forEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
             listProductTest[1].Status__c = 'Enlistment Open';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();   
            
        }
        
    }
    @isTest static Void testMethodValidationPrd2ReviewForEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
             listProductTest[1].Status__c = 'Enlistment Open';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
            
        }
        
    }
    @isTest static Void testMethodValidationPrd3ForEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
             listProductTest[1].Status__c = 'Enlistment Open';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
            
        }
        
    }
    @isTest static Void testMethodValidationPrd3ReviewforEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
             listProductTest[1].Status__c = 'Enlistment Open';
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    @isTest static Void testMethodValidationPrd4ForEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
             listProductTest[1].Status__c = 'Enlistment Open';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
            
        }
        
    }
    @isTest static Void testMethodValidationPrd4ReviewForEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
             listProductTest[1].Status__c = 'Enlistment Open';
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_3__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_3__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    @isTest static Void testMethodValidationPrd5ForEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
             listProductTest[1].Status__c = 'Enlistment Open';
            update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
            
        }
        
    }
    @isTest static Void testMethodValidationPrd5ReviewForEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        localeObj.PTP_Public_DA_Group_Name__c = 'PTP US DA Group';
        
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        List<Group> lstGroup = new List<Group>();
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        lstGroup.add(testGroup);
        Group testGroup2 = new Group();
         testGroup2.Name = 'PTP US DA Group';
        testGroup2.DeveloperName = 'PTP_US_DA_Group1';
        lstGroup.add(testGroup2);
        Group testGroup3 = new Group();
         testGroup3.Name = 'PTP US PH Group';
        testGroup3.DeveloperName = 'PTP_US_PH_Group2';
        lstGroup.add(testGroup3);
        insert lstGroup;
        System.runAs(userObj){
		
		 GroupMember gm = new  GroupMember(groupId = lstGroup[1].id,UserOrGroupId=userObj.Id);
            insert gm;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
             listProductTest[1].Status__c = 'Enlistment Open';
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_4__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    
     @isTest static Void testMethodValidationPrd6ReviewForEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        localeObj.PTP_Public_PH_Group_Name__c = 'PTP US PH Group';
        
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        List<Group> lstGroup = new List<Group>();
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        lstGroup.add(testGroup);
        Group testGroup2 = new Group();
         testGroup2.Name = 'PTP US DA Group';
        testGroup2.DeveloperName = 'PTP_US_DA_Group1';
        lstGroup.add(testGroup2);
        Group testGroup3 = new Group();
         testGroup3.Name = 'PTP US PH Group';
        testGroup3.DeveloperName = 'PTP_US_PH_Group2';
        lstGroup.add(testGroup3);
        insert lstGroup;
        System.runAs(userObj){
		
		 GroupMember gm = new  GroupMember(groupId = lstGroup[2].id,UserOrGroupId=userObj.Id);
            insert gm;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
             listProductTest[1].Status__c = 'Enlistment Open';
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_4__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    
     @isTest static Void testMethodValidationPrd6ReviewNewforEnlistOpen(){
        //Boolean useReviewTab= true
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        localeObj.PTP_Public_PH_Group_Name__c = 'PTP US PH Group';
        
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        List<Group> lstGroup = new List<Group>();
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        lstGroup.add(testGroup);
        Group testGroup2 = new Group();
         testGroup2.Name = 'PTP US DA Group';
        testGroup2.DeveloperName = 'PTP_US_DA_Group1';
        lstGroup.add(testGroup2);
        Group testGroup3 = new Group();
         testGroup3.Name = 'PTP US PH Group';
        testGroup3.DeveloperName = 'PTP_US_PH_Group2';
        lstGroup.add(testGroup3);
        insert lstGroup;
        System.runAs(userObj){
		
		 GroupMember gm = new  GroupMember(groupId = lstGroup[2].id,UserOrGroupId=userObj.Id);
            insert gm;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
             listProductTest[1].Status__c = 'Enlistment Open';
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_4__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            B2C_PTP_ProductTestCreationExtension.EnlistmentQuestionWrapper Enlistwrapper = 
                new B2C_PTP_ProductTestCreationExtension.EnlistmentQuestionWrapper(False,5,'Multiple Choice','Choose one',
                                                                                   'What is the reason?','Which one?');
            
            controller.addEnlistmentQuestion();
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    
     @isTest static Void testMethodValidationPrd7ReviewForEnlistOpen(){
        //Boolean useReviewTab= true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        localeObj.PTP_Public_DA_Group_Name__c = 'PTP US PH Group';
         localeObj.PTP_Public_PH_Group_Name__c = 'PTP US PH Group';
        
        update localeObj;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        List<Group> lstGroup = new List<Group>();
        Group testGroup = new Group();
        testGroup.Name = 'United States Public Group';
        testGroup.DeveloperName = 'UnitedStatesPublicGroup';
        lstGroup.add(testGroup);
        Group testGroup2 = new Group();
         testGroup2.Name = 'PTP US DA Group';
        testGroup2.DeveloperName = 'PTP_US_DA_Group1';
        lstGroup.add(testGroup2);
        Group testGroup3 = new Group();
         testGroup3.Name = 'PTP US PH Group';
        testGroup3.DeveloperName = 'PTP_US_PH_Group2';
        lstGroup.add(testGroup3);
        insert lstGroup;
        System.runAs(userObj){
		
		 GroupMember gm = new  GroupMember(groupId = lstGroup[2].id,UserOrGroupId=userObj.Id);
            insert gm;
            GroupMember gm2 = new  GroupMember(groupId = lstGroup[1].id,UserOrGroupId=userObj.Id);
            insert gm2;
            GroupMember gm3 = new  GroupMember(groupId = lstGroup[0].id,UserOrGroupId=userObj.Id);
            insert gm3;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
             listProductTest[1].Status__c = 'Enlistment Open';
            listProductTest[1].Instruction__c = 'test';
            listProductTest[1].No_Philips_Review__c= true;
            listProductTest[1].Platform_Name_2__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_2__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_2_1__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_2_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_3__c = 'Platform Name 3';
            listProductTest[1].Retailer_Review_Link_3__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_1__c = 'Review Link3';
            listProductTest[1].Retailer_Review_Link_3_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_3_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_4__c = 'Platform Name';
            listProductTest[1].Retailer_Review_Link_4__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_1__c= 'Review Link';
            listProductTest[1].Retailer_Review_Link_4_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_4_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_5__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_5__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_5_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_5_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_6__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_6__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_6_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_6_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_7__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_7__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_7_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_7_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_8__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_8__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_8_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_8_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_9__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_9__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_9_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_9_4__c = 'Review link 2';
                listProductTest[1].Platform_Name_10__c ='Platform Name';
            listProductTest[1].Retailer_Review_Link_10__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_1__c = 'Review Link';
            listProductTest[1].Retailer_Review_Link_10_2__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_3__c = 'Review link 2';
            listProductTest[1].Retailer_Review_Link_10_4__c = 'Review link 2';
                update listProductTest[1];
            
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products';
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.useReviewTab = true;
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.saveProductTest();
        }
        
    }
    
    @isTest static Void testMethodSummary1ForEnlistOpen(){
        
        Locale__c  localeObj = B2C_UtilityClass.createLocale();        
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(6,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[1].Product_Description__c = 'des';
        listProductTest[1].Product_Category__c = 'cat';
        listProductTest[1].Maximum_Number_of_Eligible_Enlistments__c = 8;
        listProductTest[1].Test_Summary__c = '';
        listProductTest[1].Status__c = 'Enlistment Open';
        update listProductTest;
        List<Attachment> attachList=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
         attachList[0].Description = 'Manual';
             Blob bodyBlob2=Blob.valueOf('Manual');
             attachList[0].body = bodyBlob2;
            update attachList[0];
            attachList[1].Description = 'Manual 1';
             Blob bodyBlob=Blob.valueOf('Manual 1');
             attachList[1].body = bodyBlob ;
            update attachList[1];
            attachList[2].Description = 'Manual 2';
            Blob bodyBlob1=Blob.valueOf('Manual 2');
             attachList[2].body = bodyBlob1;
            update attachList[2];ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        
        controller.productTestWrapperObj.manualAttachment1 = attachList[1];
            controller.productTestWrapperObj.manualAttachment1.body = bodyBlob;
            controller.productTestWrapperObj.manualAttachment2 = attachList[2];
            controller.productTestWrapperObj.manualAttachment2.body = bodyBlob1;
            controller.productTestWrapperObj.manualAttachment = attachList[0];
            controller.productTestWrapperObj.manualAttachment.body = bodyBlob2;
            controller.saveProductTest();
             
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[1],attachList);
        pwrapper.productTestObj=listProductTest[1];
        controller.strProductTestType = 'Unknown Products';
        pwrapper.manualAttachment1.body = bodyBlob;
        pwrapper.manualAttachment2.body = bodyBlob1;
        pwrapper.manualAttachment.body = bodyBlob2;
            
        system.debug('--- Tnc Body' + pwrapper.manualAttachment.body ) ;
        system.debug('--- Tnc Body' + pwrapper.manualAttachment) ;
        controller.calculateDuration();
        controller.saveProductTest();
    } 
    @isTest static Void testMethod37ForEnlistOpen(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
            listProductTest[0].No_Philips_Review__c= true;
            listProductTest[0].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[0].Unknwon_PDLM_Product_CTN_2__c = 'ctn2';
            listProductTest[0].Unknwon_PDLM_Product_CTN_3__c = 'ctn3';
            listProductTest[0].Unknwon_PDLM_Product_CTN_4__c = 'ctn4';
        	listProductTest[0].Status__c = 'Enlistment Open';
           update listProductTest[0];
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
        B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
        controller.unknownProductName= 'abc';
        controller.useProductTab= true;
        controller.strProductTestType = 'Unknown Products';
           controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.addReviewPlatform();
            controller.delRowIndex1= 1;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 2;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 3;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 4;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 5;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 6;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 7;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 8;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 9;
            controller.removeReviewPlatform();
            controller.delRowIndex1= 10;
            controller.removeReviewPlatform();
            controller.saveProductTest();
            system.debug('controller.listReviewPlatform'+controller.listReviewPlatform);
             system.debug('controller.listReviewPlatform'+controller.listReviewPlatform.size());
            System.assert(controller.listReviewPlatform!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
    }
        @isTest static Void testMethod38ForEnlistOpen(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                            localeObj.Id,                                                          
                                                                            true);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[0].Product_Description__c = 'des';
            listProductTest[0].Product_Category__c = 'cat';
            listProductTest[0].Number_of_Products__c = 8;
            listProductTest[0].Status__c = 'Enlistment Open';
           update listProductTest[0];
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentTNCRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            apexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.unknownProductName= 'abc';
            controller.useProductTab= true;
            controller.strProductTestType = 'Unknown Products';
           controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.addEnlistmentQuestion();
            controller.delRowIndex= 4;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 5;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 6;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 7;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 8;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 9;
            controller.removeEnlistmentQuestion();
            controller.delRowIndex= 10;
            controller.removeEnlistmentQuestion();
            controller.saveProductTest();
            system.debug('controller.listReviewPlatform'+controller.listReviewPlatform);
             system.debug('controller.listReviewPlatform'+controller.listReviewPlatform.size());
            System.assert(controller.listReviewPlatform!=null);
            
        B2C_PTP_ProductTestCreationExtension.ProductTestWrapper pwrapper = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0],attachList1);
            pwrapper.termsAndCondition.body = null ;
            controller.saveProductTest();
            
    }
    @isTest static Void testMethod24ForEnlistOpen(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Product_will_be_tested_in_days__c = 34;
            listProductTest[1].Status__c = 'Enlistment Open';
            
           update listProductTest[1];
            
            List<Attachment> attachList1=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
            System.assertNotEquals(null,attachList1);
            
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products'; 
            controller.unknownProductName= 'abc';
            controller.addProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.saveProductTest();
            
            controller.addProduct();
            controller.addProduct();
            controller.delRowIndex2= 1;
            controller.removeProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
             // Multiple products should not be null
            System.assert(controller.listMultiPrdt!=null);
            controller.saveProductTest();
            
            
        }
        
    }
     @isTest static Void testMethod25ForEnlistOpen(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
             List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[1].Unknwon_PDLM_Product_CTN_1__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_2__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_3__c = 'ctn1';
            listProductTest[1].Unknwon_PDLM_Product_CTN_4__c = 'ctn1';
            listProductTest[1].Status__c = 'Enlistment Open';
           	update listProductTest[1];
                       
            ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[1]);  
            B2C_PTP_ProductTestCreationExtension controller = new B2C_PTP_ProductTestCreationExtension(sc);
            controller.strProductTestType = 'Unknown Products'; 
            controller.unknownProductName= 'abc';
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.delRowIndex2= 1;
            controller.removeProduct();
            controller.delRowIndex2= 2;
            controller.removeProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            System.assert(controller.listMultiPrdt!=null);
            controller.saveProductTest();
            
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.delRowIndex2= 1;
            controller.removeProduct();
            controller.delRowIndex2= 2;
            controller.removeProduct();
            controller.delRowIndex2= 3;
            controller.removeProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            System.assert(controller.listMultiPrdt!=null);
            controller.saveProductTest();
            
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.addProduct();
            controller.delRowIndex2= 1;
            controller.removeProduct();
            controller.delRowIndex2= 2;
            controller.removeProduct();
            controller.delRowIndex2= 4;
            controller.removeProduct();
            system.debug('controller.listMultiPrdt'+controller.listMultiPrdt);
            System.assert(controller.listMultiPrdt!=null);
            controller.saveProductTest();
            
            
        }
        
    }
}