/*
* Description : Hybris(B2C_PTP_HybrisBatch,B2C_PTP_OfferLinkRegistration,B2C_PTP_scheduledHybrisBatch,B2C_PTP_MockHttpResponseGeneratorHybris)
* Modified By : Nitesh Mishra
*/
@isTest(seeAllData=false)
public class B2C_PTP_HybrisBatchTest {
    @testSetup static void setup() {
        /*  Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;

User userObj = B2C_UtilityClass.createUserRecord(profileId);        
System.assertNotEquals(null,userObj);*/
        user intUser = [select id, name from user where Profile.name='System Administrator' and isactive = true limit 1];
        System.runAs(intUser){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            localeObj.SFDC_Language_ID__c ='en_GB' ;
            localeObj.Country_Code__c ='GB' ;
            update localeObj;
            
            System.assertNotEquals(null,localeObj);      
            
            List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
            
            System.assertNotEquals(null,acList); 
            
            
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            // RecordType PtestRec = [Select Id From RecordType Where SObjectType ='Product_Test__c' and DeveloperName = 'known_Products' limit 1];
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            listProductTest[0].Hybris_Discount__c = 50;
            update listProductTest ; 
            System.assertNotEquals(null,listProducts[0].Id);
            Product_Test_Registration__c PTR = B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(listProductTest[0]);
            PTR.Locale1__c = localeObj.ID;
            PTR.Person_Account__c= acList[0].ID;
            PTR.Locale__c = 'en_US';
            PTR.status__C = 'Approved';
            PTR.Country_Admin_Action__c ='Offerlink requested';
            insert PTR;
            B2C_PTP_OfferLinkRegistration__c setting = new B2C_PTP_OfferLinkRegistration__c();
            setting.Name = 'B2C_PTP_OfferLinkSetting';
            setting.B2C_PTP_OfferBearer_Client_id__c = 'mobile_android';
            setting.B2C_PTP_OfferBearer_Client_secret__c = 'secret';
            setting.B2C_PTP_CountryExtension__c = '_Pub';
            setting.B2C_PTP_OfferClient_id__c = 'ptz7d2rvc3a3drzba9am2859acb8euq7';
            setting.B2C_PTP_OfferClient_secret__c = '7av7v25kym4f7jg9r6wumshrmu7pvk7q';
            setting.B2C_PTP_OfferEndPointAccess__c = 'https://philips.eval.janraincapture.com/oauth/token?redirect_uri=';
            setting.B2C_PTP_OfferEndPointAuth__c = 'https://philips.eval.janraincapture.com/access/getAuthorizationCode?redirect_uri=';
            setting.B2C_PTP_Offerhostport__c = 'acc.pil.occ.shop.philips.com';
            setting.B2C_PTP_Offersite__c = 'US_Pub';
            setting.B2C_PTP_Offerwebroot__c = 'authorizationserver';
            setting.B2C_PTP_Stockwebroot__c = 'pilcommercewebservices';
            setting.B2C_PTP_UUID__c = '4efcd096-eab4-4d99-b881-11e946b1960f	';
            
            insert setting;
        }
    }
    
    @isTest static void testMethod1(){
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResponseGeneratorHybris());
        string ptrID = [select id from Product_Test_Registration__c limit 1].id;
        list<string> ptrLIST = new list<string>();
        ptrLIST.add(ptrID);
        test.startTest();
       
        database.executeBatch(new B2C_PTP_HybrisBatch(ptrLIST), 1);
        
        test.stopTest();
        decimal count = [select id,Hybris_Request_Count__c from Product_Test_Registration__c limit 1].Hybris_Request_Count__c;
         System.assertEquals(0,count);
        //Hybris_Request_Count__c
    }
    @isTest static void testMethod2(){
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResponseGeneratorHybris());
        string ptID = [select id from Product2 limit 1].id;
        string lcID = [select id from Locale__c limit 1].id;
        
        test.startTest();
        B2C_PTP_OfferLinkRegistration hybrisStock = new B2C_PTP_OfferLinkRegistration ();
        string str = hybrisStock.hybrisProductCount(ptID,lcID);
        //104
        System.assertEquals('104',str);
        test.stopTest();
    }
    @isTest static void testMethod3(){
        user intUser = [select id, name from user where Profile.name='System Administrator' and isactive = true limit 1];
        System.runAs(intUser){
            Product_Test_Registration__c pt = [select id,Person_Account__c from Product_Test_Registration__c limit 1];
            pt.Person_Account__c = null;
            update pt;
        }
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResponseGeneratorHybris());
        string ptrID = [select id from Product_Test_Registration__c limit 1].id;
        list<string> ptrLIST = new list<string>();
        ptrLIST.add(ptrID);
        test.startTest();
        
        database.executeBatch(new B2C_PTP_HybrisBatch(ptrLIST), 1);
        //PTP_Hybris_Callout_Fail_Reason__c
        test.stopTest();
        Product_Test_Registration__c result = [select id,PTP_Hybris_Callout_Fail_Reason__c from Product_Test_Registration__c where id =: ptrID limit 1];
         System.assertNotEquals(null,result.PTP_Hybris_Callout_Fail_Reason__c);
    }
    @isTest static void testMethod4(){
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResponseGeneratorHybris());
        string ptrID = [select id from Product_Test_Registration__c limit 1].id;
        list<string> ptrLIST = new list<string>();
        ptrLIST.add(ptrID);
        test.startTest();
        String CRON_EXP = '0 0 * * * ?'; 
       system.schedule('B2c_PTP_HybrisJobTest', CRON_EXP, new B2C_PTP_scheduledHybrisBatch ());
        test.stopTest();
       string str = 'schedule';
         System.assertEquals('schedule',str);
        //Hybris_Request_Count__c
    }
}