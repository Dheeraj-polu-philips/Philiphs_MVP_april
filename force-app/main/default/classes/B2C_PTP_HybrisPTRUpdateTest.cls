/*
* Description : Hybris(B2C_PTP_HybrisPTRUpdate)
* Modified By : Nitesh Mishra
*/
@isTest(seeAllData=false)
public class B2C_PTP_HybrisPTRUpdateTest {
    
    @testSetup static void setup() {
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
            Product_Test_Registration__c PTR = B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(listProductTest[0]);
            PTr.Locale1__c = localeObj.ID;
            PTR.Person_Account__c= acList[0].ID;
            insert PTR;
        }
    }
    
    @isTest static Void testMethod1(){
        
        Product_Test_Registration__c PTR = [select id from Product_Test_Registration__c];
        system.debug('PTR'+ PTR);
        string rsp =  B2C_PTP_HybrisPTRUpdate.getPTRStatusUpdate(PTR.id, 'Sent Offerlink', 'hybris.test', null);
        System.assertEquals('success',rsp); 
    }
    @isTest static Void testMethod2(){
        
        Product_Test_Registration__c PTR = [select id from Product_Test_Registration__c];
        system.debug('PTR'+ PTR);
        string rsp = B2C_PTP_HybrisPTRUpdate.getPTRStatusUpdate(PTR.id, null, null, '123456');
        System.assertEquals('success',rsp);
    }
    @isTest static Void testMethod3(){
        
        Product_Test_Registration__c PTR = [select id,Person_Account__c from Product_Test_Registration__c];
        system.debug('PTR'+ PTR);
        PTR.Person_Account__c = null;
        update PTR;
        string rsp =  B2C_PTP_HybrisPTRUpdate.getPTRStatusUpdate(null, 'Sent Offerlink', 'hybris.test', null);
        System.assertNotEquals('success',rsp);
    }
    
}