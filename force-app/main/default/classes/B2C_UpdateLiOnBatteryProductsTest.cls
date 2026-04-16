/*===================================================================================
* Class :          	B2C_UpdateLiOnBatteryProductsTest 
* Author :           Neha Wakchaware 
* Version :         1.0
* Description :     Created as per requirement mentioned in US2250117
* Created Date :    30th Sept 2022  
* Iteration :       1
* Date Modified             Modified By                    Description of the update

==================================================================================*/
@isTest
public class B2C_UpdateLiOnBatteryProductsTest {
    @testSetup 
    static void createProduct() { 
        Product2 p1 = new Product2();
        p1.Name ='SW7700/67';
        insert p1;
        
        Product2 p2 = new Product2();
        p2.Name ='S7561/12';
        insert p2;
        
        Product2 p3 = new Product2();
        p3.Name ='S7561/12';
        insert p3;
        
        Li_On_Product__c L1 = new Li_On_Product__c();
        L1.Name = 'SW7700/67';
        insert L1;
        
        Li_On_Product__c L2 = new Li_On_Product__c();
        L2.Name = 'S7561/12';
        insert L2;
    }
    
            public static testMethod void updateProducts() {
            List<Product2> fetchProducts = [Select Id,name From Product2];
            Test.startTest();
            B2C_UpdateLiOnBatteryProducts c = new B2C_UpdateLiOnBatteryProducts();
            Database.executeBatch(c);
            Test.stopTest(); 
            List<Product2> productUpdatedList = [SELECT Id,name,Li_ion_battery__c FROM Product2 where Li_ion_battery__c = True ];
            System.assertEquals(productUpdatedList.size(),3); 
        }
}