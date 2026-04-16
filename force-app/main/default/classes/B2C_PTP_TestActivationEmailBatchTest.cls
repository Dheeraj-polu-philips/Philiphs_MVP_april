@isTest 
public class B2C_PTP_TestActivationEmailBatchTest{
    @isTest static void testMethod1() 
    {
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true); 
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            //Product records are inserted succesfully
            System.assertNotEquals(null,listProducts);       
            List<Product_Test__c> listProductTest=B2C_UtilityClass.createProductTestRecordsforPTR(listProducts);
            //Product test records are inserted succesfully
            System.assertNotEquals(null,listProductTest);
            Test.startTest();
            B2C_PTP_ProductTestActivationEmailBatch B = new B2C_PTP_ProductTestActivationEmailBatch ();    
            system.debug('listProductTest '+listProductTest[0]);
            B2C_PTP_ProductTestCreationExtension.ProductTestWrapper productTestWrapperObj = new B2C_PTP_ProductTestCreationExtension.ProductTestWrapper(listProductTest[0], new List<Attachment>());
            system.debug('productTestWrapperObj in TC '+productTestWrapperObj);
            Locale__c  locale = B2C_UtilityClass.createLocale(true); 
            
           // B2C_PTP_ProductTestActivationEmailBatch instancevar = new B2C_PTP_ProductTestActivationEmailBatch(productTestWrapperObj);            
           B2C_PTP_ProductTestActivationEmailBatch instancevar = new B2C_PTP_ProductTestActivationEmailBatch(listProductTest[0]);  
            Test.stopTest(); 
             Database.QueryLocator test = instancevar.start(null);
           // Database.executeBatch(B, 200);
            //  Database.executeBatch(instancevar,200); 
            instancevar.execute(null, acList);  
            instancevar.finish(null);
            
        }       
        
    }
    
}