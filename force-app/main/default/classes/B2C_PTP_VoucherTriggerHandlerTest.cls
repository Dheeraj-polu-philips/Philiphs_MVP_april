@isTest(seeAllData=false)
public class B2C_PTP_VoucherTriggerHandlerTest
{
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
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.assertNotEquals(null,listProducts[0].Id);
 
            Product_Test_Registration__c ptReg=new Product_Test_Registration__c();
           ptReg.Person_Account__c=acList[0].Id;
           ptReg.Product_Test__c=listProductTest[0].Id;
           ptReg.Status__c='Draft';
           ptReg.Locale__c='en_US';
           ptReg.Locale1__c=localeObj.Id;
           Insert ptReg;
            
           ptReg.Status__c = 'Closed';
           
           update ptReg;
           
           PTP_Voucher__c vou =new PTP_Voucher__c();
           vou.PTP_Voucher_Code__c = 'skdhdk';
           vou.Product_Test__c=listProductTest[0].Id;
           vou.Voucher_For__c = 'Approved';
           Insert vou;
           
           
        }
        
    }
}