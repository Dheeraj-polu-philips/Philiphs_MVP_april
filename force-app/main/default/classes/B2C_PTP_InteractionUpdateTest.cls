/*
* Description : Multiple Product test (BV Reviews and SFC)
* User Story  : US371943
* Modified By : Rahul Sharma
*/
@isTest(seeAllData=false)
public class B2C_PTP_InteractionUpdateTest
{
    //Updated method to have campaign id US371943 @ Rahul Sharma
    @isTest
    static Void testMethod1(){
        
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        System.assertNotEquals(null,userObj);
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            System.assertNotEquals(null,localeObj);      
        
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            System.assertNotEquals(null,acList);      
            
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'Unknown_Products' limit 1];
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
 
            listProductTest[0].Status__c = 'Enlistment Closed';
            //listProductTest[0].product__r.Name ='Test Code1';
            listProductTest[0].RecordTypeId = PtestRec.Id;
            listProductTest[0].Unknwon_PDLM_Product_CTN_1__c= 'testCTN';
            update listProductTest[0];  
            
            Product_Test__c pt = [Select Campaign_ID_1__c from Product_Test__c  where id =: listProductTest[0].id];
            
            BV2__Author__c auth = new BV2__Author__c();
             auth.Name = 'dhdjs'; 
             auth.BV2__Email_Address__c = 'was1.shaik1@wipro1.com';
            insert auth;
            
            BV2__Product__c prod = new BV2__Product__c();
             prod.BV2__BVResp_Product_ID__c = 'Test Code1'; 
            insert prod;
             
            BV2__Interaction__c bv = new BV2__Interaction__c();
            bv.Name = 'jsjsd';
            bv.BV2__Author__c = auth.Id;
            bv.BV2__Language_Code__c = 'en';   
            bv.BV2__Country_Code__c = 'US';
            bv.BV2__Product__c = prod.id;
            bv.BV2__CampaignId__c = pt.Campaign_ID_1__c ;
            insert bv;
            
           bv.BV2__Rating__c = 4;
           
           update bv;
        }
        
    }
    //Changes end here US371943 @ Rahul Sharma
    //Added methods to have campaign id for multi products US371943 @ Rahul Sharma
    @isTest
    static Void testMethod2(){
        
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        System.assertNotEquals(null,userObj);
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            System.assertNotEquals(null,localeObj);      
        
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            System.assertNotEquals(null,acList);      
            
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
 
            listProductTest[0].Status__c = 'Enlistment Closed';
            //listProductTest[0].product__r.Name ='Test Code1';
            update listProductTest[0];  
            
            Product_Test__c pt = [Select Campaign_ID__c from Product_Test__c  where id =: listProductTest[0].id];
            
            BV2__Author__c auth = new BV2__Author__c();
             auth.Name = 'dhdjs'; 
             auth.BV2__Email_Address__c = 'was1.shaik1@wipro1.com';
            insert auth;
            
            BV2__Product__c prod = new BV2__Product__c();
             prod.BV2__BVResp_Product_ID__c = 'Test Code1'; 
            insert prod;
             
            BV2__Interaction__c bv = new BV2__Interaction__c();
            bv.Name = 'jsjsd';
            bv.BV2__Author__c = auth.Id;
            bv.BV2__Language_Code__c = 'en';   
            bv.BV2__Country_Code__c = 'US';
            bv.BV2__Product__c = prod.id;
            bv.BV2__CampaignId__c = pt.Campaign_ID__c ;
            insert bv;
            
           bv.BV2__Rating__c = 4;
           
           update bv;
        }
                
    }
    
    @isTest
    static Void testMethod3(){
        
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        System.assertNotEquals(null,userObj);
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            System.assertNotEquals(null,localeObj);      
        
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            System.assertNotEquals(null,acList);      
            
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'Unknown_Products' limit 1];
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
 
            listProductTest[0].Status__c = 'Enlistment Closed';
            //listProductTest[0].product__r.Name ='Test Code1';
            listProductTest[0].RecordTypeId = PtestRec.Id;
            listProductTest[0].Unknwon_PDLM_Product_CTN_2__c= 'testCTN';
            update listProductTest[0];  
            
            Product_Test__c pt = [Select Campaign_ID_2__c from Product_Test__c  where id =: listProductTest[0].id];
            
            BV2__Author__c auth = new BV2__Author__c();
             auth.Name = 'dhdjs'; 
             auth.BV2__Email_Address__c = 'was1.shaik1@wipro1.com';
            insert auth;
            
            BV2__Product__c prod = new BV2__Product__c();
             prod.BV2__BVResp_Product_ID__c = 'Test Code1'; 
            insert prod;
             
            BV2__Interaction__c bv = new BV2__Interaction__c();
            bv.Name = 'jsjsd';
            bv.BV2__Author__c = auth.Id;
            bv.BV2__Language_Code__c = 'en';   
            bv.BV2__Country_Code__c = 'US';
            bv.BV2__Product__c = prod.id;
            bv.BV2__CampaignId__c = pt.Campaign_ID_2__c ;
            insert bv;
            
           bv.BV2__Rating__c = 4;
           
           update bv;
        }
        
    }
    
    
    @isTest
    static Void testMethod4(){
        
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        System.assertNotEquals(null,userObj);
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            System.assertNotEquals(null,localeObj);      
        
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            System.assertNotEquals(null,acList);      
            
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'Unknown_Products' limit 1];
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
 
            listProductTest[0].Status__c = 'Enlistment Closed';
            //listProductTest[0].product__r.Name ='Test Code1';
            listProductTest[0].RecordTypeId = PtestRec.Id;
            listProductTest[0].Unknwon_PDLM_Product_CTN_4__c= 'testCTN';
            update listProductTest[0];  
            
            Product_Test__c pt = [Select Campaign_ID_4__c from Product_Test__c  where id =: listProductTest[0].id];
            
            BV2__Author__c auth = new BV2__Author__c();
             auth.Name = 'dhdjs'; 
             auth.BV2__Email_Address__c = 'was1.shaik1@wipro1.com';
            insert auth;
            
            BV2__Product__c prod = new BV2__Product__c();
             prod.BV2__BVResp_Product_ID__c = 'Test Code1'; 
            insert prod;
             
            BV2__Interaction__c bv = new BV2__Interaction__c();
            bv.Name = 'jsjsd';
            bv.BV2__Author__c = auth.Id;
            bv.BV2__Language_Code__c = 'en';   
            bv.BV2__Country_Code__c = 'US';
            bv.BV2__Product__c = prod.id;
            bv.BV2__CampaignId__c = pt.Campaign_ID_4__c ;
            insert bv;
            
           bv.BV2__Rating__c = 4;
           
           update bv;
        }
        
    }
    
    
    @isTest
    static Void testMethod5(){
        
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        System.assertNotEquals(null,userObj);
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            System.assertNotEquals(null,localeObj);      
        
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            System.assertNotEquals(null,acList);      
            
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'Unknown_Products' limit 1];
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
 
            listProductTest[0].Status__c = 'Enlistment Closed';
            //listProductTest[0].product__r.Name ='Test Code1';
            listProductTest[0].RecordTypeId = PtestRec.Id;
            listProductTest[0].Unknwon_PDLM_Product_CTN_3__c= 'testCTN';
            update listProductTest[0];  
            
            Product_Test__c pt = [Select Campaign_ID_3__c from Product_Test__c  where id =: listProductTest[0].id];
            
            BV2__Author__c auth = new BV2__Author__c();
             auth.Name = 'dhdjs'; 
             auth.BV2__Email_Address__c = 'was1.shaik1@wipro1.com';
            insert auth;
            
            BV2__Product__c prod = new BV2__Product__c();
             prod.BV2__BVResp_Product_ID__c = 'Test Code1'; 
            insert prod;
             
            BV2__Interaction__c bv = new BV2__Interaction__c();
            bv.Name = 'jsjsd';
            bv.BV2__Author__c = auth.Id;
            bv.BV2__Language_Code__c = 'en';   
            bv.BV2__Country_Code__c = 'US';
            bv.BV2__Product__c = prod.id;
            bv.BV2__CampaignId__c = pt.Campaign_ID_3__c ;
            insert bv;
            
           bv.BV2__Rating__c = 4;
           
           update bv;
        }
        
    }
    //Changes end here US371943 @ Rahul Sharma
     //US625379 - Rakshita
    @isTest
    static void testmethod7(){
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id; 
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        System.assertNotEquals(null,userObj);
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            System.assertNotEquals(null,localeObj);      
            
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            System.assertNotEquals(null,acList);      
            
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(11,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'Unknown_Products' limit 1];
            Test.startTest();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
            
            listProductTest[0].Status__c = 'Enlistment Closed';
            //listProductTest[0].product__r.Name ='Test Code1';
            listProductTest[0].RecordTypeId = PtestRec.Id;
            listProductTest[0].Unknwon_PDLM_Product_CTN_1__c= 'testCTN';
            update listProductTest[0]; 
            Test.stopTest();
            List<Questionnaire__c> qprod=B2C_UtilityClass.createQuestion(listProductTest);
            Product_Test_Registration__c pt1=new Product_Test_Registration__c();
            pt1.Person_Account__c=acList[0].Id;
            pt1.Product_Test__c= listProductTest[0].Id;
            pt1.Enlistment_Answer_1__c='Ans';
            pt1.Philips_Review_Submitted__c=false;
            pt1.Enlistment_Answer_2__c='Ans';
            pt1.Enlistment_Answer_3__c='Ans';
            pt1.Enlistment_Answer_4__c='Ans';
            pt1.Enlistment_Answer_5__c='Ans';
            pt1.Status__c='Review';
            pt1.Blacklisted__c=false; 
            pt1.Locale__c = 'en_US'; 
            pt1.Locale1__c=listProductTest[0].Locale__c;
            insert pt1;
            Product_Test__c pt = [Select Campaign_ID__c from Product_Test__c  where id =: listProductTest[0].id];
            
            PTP_Voucher__c voucher = new PTP_Voucher__c();
            voucher.Voucher_For__c='Approved';
            voucher.PTP_Voucher_Code__c='V101';
            voucher.Product_Test__c = listProductTest[0].Id;
            voucher.PTP_Voucher_Discount__c = '10';
            insert voucher;
            
            BV2__Author__c auth = new BV2__Author__c();
            auth.Name = 'dhdjs'; 
            auth.BV2__Email_Address__c = 'was0.shaik0@wipro1.com';
            insert auth;
            
            BV2__Product__c prod = new BV2__Product__c();
            prod.BV2__BVResp_Product_ID__c = 'Test Code1'; 
            insert prod;
            
            BV2__Interaction__c bv = new BV2__Interaction__c();
            bv.Name = 'jsjsd';
            bv.BV2__Author__c = auth.Id;
            bv.BV2__Language_Code__c = 'en';   
            bv.BV2__Country_Code__c = 'US';
            bv.BV2__Product__c = prod.id;
            bv.BV2__CampaignId__c = pt.Campaign_ID__c ;
            insert bv;
            
            bv.BV2__Rating__c = 4;
            
            update bv;
        }  
    }
    @isTest
   static void testmethod8(){
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id; 
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        System.assertNotEquals(null,userObj);
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            System.assertNotEquals(null,localeObj);      
            
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            System.assertNotEquals(null,acList);      
            
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(11,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'Unknown_Products' limit 1];
            Test.startTest();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
             
            System.assertNotEquals(null,listProducts[0].Id);
            
            listProductTest[0].Status__c = 'Enlistment Open';
            //listProductTest[0].product__r.Name ='Test Code1';
            listProductTest[0].RecordTypeId = PtestRec.Id;
            listProductTest[0].Unknwon_PDLM_Product_CTN_1__c= 'testCTN';
            update listProductTest[0]; 
           Test.stopTest();
            List<Product_Test_Registration__c> lstPtr = new List<Product_Test_Registration__c>();
            Product_Test_Registration__c ptr1=new Product_Test_Registration__c();
            ptr1.Person_Account__c=acList[0].Id;
            ptr1.Product_Test__c= listProductTest[0].Id;
            ptr1.Philips_Review_Submitted__c=false;
            ptr1.Status__c='Review';
            ptr1.Blacklisted__c=false; 
            ptr1.Locale__c = 'en_US'; 
            ptr1.Locale1__c=listProductTest[0].Locale__c;
            lstPtr.add(ptr1);
            
            Product_Test_Registration__c ptr2=new Product_Test_Registration__c();
            ptr2.Person_Account__c=acList[0].Id;
            ptr2.Product_Test__c= listProductTest[0].Id;
            ptr2.Philips_Review_Submitted__c=false;
            ptr2.Status__c='Review';
            ptr2.Blacklisted__c=false; 
            ptr2.Locale__c = 'en_US'; 
            ptr2.Locale1__c=listProductTest[0].Locale__c;
            lstPtr.add(ptr2);
            
            insert lstPtr;
            
            Product_Test__c pt = [Select Campaign_ID__c from Product_Test__c  where id =: listProductTest[0].id];
            
            
            
            PTP_Voucher__c voucher = new PTP_Voucher__c();
            voucher.Voucher_For__c='Approved';
            voucher.PTP_Voucher_Code__c='V101';
            voucher.Product_Test__c = listProductTest[0].Id;
            voucher.PTP_Voucher_Discount__c = '10';
            insert voucher;
            
            BV2__Author__c auth = new BV2__Author__c();
            auth.Name = 'dhdjs'; 
            auth.BV2__Email_Address__c = 'was0.shaik0@wipro1.com';
            insert auth;
            
            BV2__Product__c prod = new BV2__Product__c();
            prod.BV2__BVResp_Product_ID__c = 'Test Code1'; 
            insert prod;
            
            BV2__Interaction__c bv = new BV2__Interaction__c();
            bv.Name = 'jsjsd';
            bv.BV2__Author__c = auth.Id;
            bv.BV2__Language_Code__c = 'en';   
            bv.BV2__Country_Code__c = 'US';
            bv.BV2__Product__c = prod.id;
            bv.BV2__CampaignId__c = pt.Campaign_ID__c ;
			bv.Product_Test_Registration__c =lstPtr[0].Id;
            insert bv;
            
            bv.BV2__Rating__c = 4;
			update bv;

        }  
    }
 }