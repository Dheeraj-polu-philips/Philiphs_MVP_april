/**
@Classname :       B2C_KM_UpdateLocaleMasterOnProduct2Test
@Description :     This class is written to test B2C_KM_UpdateLocaleMasterOnProduct2 class
@Last Modified:    04/06/2014
**/
@isTest(seeAlldata=false)
private class B2C_KM_UpdateLocaleMasterOnProduct2Test { 
    @testsetup
    	Public static void setupTestData() {
        List<Master_Product__c> masterProductList=Test.loadData(Master_Product__c.sObjectType,'MasterProductData');
        List<locale__c> localeList=Test.loadData(locale__c.sObjectType,'LocaleData');  
        List<Product2> Product2List=Test.loadData(Product2.sObjectType,'LocaleProductData');  

    }
       @istest static void B2C_KM_InsertLocaleMasterOnProductTest() {
        List<product2> product2List=[select id,LocaleId__c,ProductId__c from product2 where LocaleId__c=null and ProductId__c=null];
        List<product2> product2UpdatedList=[select id,LocaleId__c,ProductId__c,Master_Product_ID__c,Locale__c,Product_Division_Code__c,Product_Division__c,Business_Group_Code__c,Business_Group__c,Business_Unit_Code__c,Business_Unit__c,Main_Article_Group_Code__c,Main_Article_Group__c,Article_Group_Code__c,Article_Group__c  from product2 where Locale__c!=null and Master_Product_ID__c!=null];
        List<product2> product2NLList=[select id,LocaleId__c,ProductId__c,Master_Product_ID__c,Locale__c from product2 where LocaleId__r.Loacle_ID__c='nl_NL'];   
        
        Test.startTest();
        system.assert(product2List.size()==4,'Please check the locale load file');
        system.assert(product2UpdatedList.size()==995,'Please check the locale load file');
        system.assert(product2NLList.size()==487,'Please check the locale load file');
        for(product2 prodloopvar:product2UpdatedList) { 
               system.assert(prodloopvar.Product_Division_Code__c!=null,'Please check the load file or the code');
               system.assert(prodloopvar.Product_Division__c!=Null,'Please check the load file or the code');
               system.assert(prodloopvar.Business_Group_Code__c!=null,'Please check the load file or the code');
               system.assert(prodloopvar.Business_Group__c!=Null,'Please check the load file or the code');
               system.assert(prodloopvar.Business_Unit_Code__c!=null,'Please check the load file or the code');
               system.assert(prodloopvar.Business_Unit__c!=Null,'Please check the load file or the code');
               system.assert(prodloopvar.Main_Article_Group_Code__c!=null,'Please check the load file or the code');
               system.assert(prodloopvar.Main_Article_Group__c!=Null,'Please check the load file or the code');
               system.assert(prodloopvar.Article_Group_Code__c!=null,'Please check the load file or the code');
               system.assert(prodloopvar.Article_Group__c!=Null,'Please check the load file or the code');
           }
        Test.stopTest();
       }
       @istest static void B2C_KM_UpdateLocaleMasterOnProductTest() {
        List<product2> product2List=[select id,LocaleId__c,LocaleId__r.id,ProductId__r.id,ProductId__c from product2 where LocaleId__c=null and ProductId__c=null];
        List<Locale__c> localeList=[select id,Loacle_ID__c from locale__c where Loacle_ID__c='fr_BE'];
        List<Master_product__c> masterProductList=[select id,ProductIdPFS__c from Master_product__c where ProductIdPFS__c!=null limit 1];
        set<id> prodIDset = new set<id>();
           for(product2 prodloopvar:product2List) {
               prodloopvar.Master_Product_ID__c=masterProductList[0].ProductIdPFS__c;
               prodloopvar.Locale__c=localeList[0].Loacle_ID__c ;
               prodIDset.add(prodloopvar.Id);
           }   
        Test.startTest();
        system.assert(product2List.size()==4,'Please check the locale load file');
        Update product2List;
            List<product2> product2UpdatedList=[select id,LocaleId__c,LocaleId__r.id,ProductId__r.id,ProductId__c,Product_Division_Code__c,Product_Division__c,Business_Group_Code__c,Business_Group__c,Business_Unit_Code__c,Business_Unit__c,Main_Article_Group_Code__c,Main_Article_Group__c,Article_Group_Code__c,Article_Group__c  from product2 where id=:prodIDset];
           for(product2 prodloopvar:product2UpdatedList) { 
               system.assert(prodloopvar.LocaleId__c==localeList[0].id,'Please check the locale load file');
               system.assert(prodloopvar.ProductId__c==masterProductList[0].id,'Please check the locale load file');
               system.assert(prodloopvar.Product_Division_Code__c!=null,'Please check the load file or the code');
               system.assert(prodloopvar.Product_Division__c!=Null,'Please check the load file or the code');
               system.assert(prodloopvar.Business_Group_Code__c!=null,'Please check the load file or the code');
               system.assert(prodloopvar.Business_Group__c!=Null,'Please check the load file or the code');
               system.assert(prodloopvar.Business_Unit_Code__c!=null,'Please check the load file or the code');
               system.assert(prodloopvar.Business_Unit__c!=Null,'Please check the load file or the code');
               system.assert(prodloopvar.Main_Article_Group_Code__c!=null,'Please check the load file or the code');
               system.assert(prodloopvar.Main_Article_Group__c!=Null,'Please check the load file or the code');
               system.assert(prodloopvar.Article_Group_Code__c!=null,'Please check the load file or the code');
               system.assert(prodloopvar.Article_Group__c!=Null,'Please check the load file or the code');
           }
        Test.stopTest();
       }


}