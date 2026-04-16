@isTest
public class AssetController_Test{
   @isTest
   static void testAsset()
   {
       Account acc= new Account();
       acc.LastName='TestAcc1';
       insert acc;
       Account acc1=[Select id,LastName from Account where Id=:acc.id];
        system.assertEquals(acc1.LastName,'TestAcc1','Account name matched');
       Product2 pr = new Product2();
       pr.ProductCode ='TEstCode1';
       pr.Name='productT2';
       
       insert pr;
       
       Asset ast = new Asset();
       ast.AccountId=acc.Id;
       ast.Product2=pr;
       ast.Name='TestAsset';
       insert ast;
       
       test.startTest();
       AssetController.fetchAssetTT('TestAsset','test','Asset');
       test.stopTest();
   }
   @isTest
   static void testProduct()
   {
       Product2 pr = new Product2();
       pr.ProductCode ='TEstCode1';
       pr.Name='TEstCode1';
       
       insert pr;
       Product2 pr1=[Select id,Name from Product2 where Id=:pr.id];
        system.assertEquals(pr1.Name ,'TEstCode1','Product name matched');
       test.startTest();
       AssetController.fetchAssetTT('TEstCode1','test','Product');
       test.stopTest();
   }
   @isTest
   static void testAccount()
   {
        Account acc= new Account();
        acc.FirstName='Test';
       acc.LastName='TestAcc1';
       insert acc;
       Account acc2=[Select id,LastName from Account where Id=:acc.id];
        system.assertEquals(acc2.LastName,'TestAcc1','Account name matched');
       test.startTest();
       AssetController.fetchAssetTT('Test','test','Account');
       test.stopTest();
   }
   
   
}