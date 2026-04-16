@isTest(seeAllData=false)
public class B2C_PTP_AccountUtilityTest {

    @isTest static void test_blacklistPTR_On_AccountBlacklist() {
        
        Account acc= B2C_UtilityClass.getAccountRecordforPTR();
        insert acc;
        acc.PTP_Blacklisted__c = true;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);     
        localeObj.PTP_Standard_Template__c = true;
        update localeObj;
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
        System.debug('List Product'+listProducts);
        Product_Test__c proTestObj =  B2C_UtilityClass.getProductTestRecordforPTR(listProducts);
            System.debug('List Product'+proTestObj);
        
        insert proTestObj;
        List<Product_Test_Registration__c> prodTestRegList1 = new List<Product_Test_Registration__c>();    
        List<Product_Test_Registration__c> prodTestRegList = B2C_UtilityClass.getProductTestRegistrationRecordforAcc(acc,proTestObj);
        for(Product_Test_Registration__c ptr : prodTestRegList)
        {
            ptr.Locale1__c = localeObj.Id;
            prodTestRegList1.add(ptr);
        }
        insert prodTestRegList1;
        update acc;
          
    }
}