/**
@Classname :        B2C_Product2DAOTest
@Description :     This class is written to perform query/DML Contact Object.
@Author:           Neha Garg
@Last Modified:    09/04/2014
**/
@isTest(SeeAllData=false)
public class  B2C_Product2DAOTest{
     static TestMethod void getproductLstTest(){
          list<Product2> productLst = new list<Product2>(); 
          Map<String,String>productMap=new Map<String,String>();
          Product2 getProduct = B2C_TestDataUtility.getProductjanRain();
          test.startTest();
          getProduct.Model_Number__c ='TestModelNumber';
          getProduct.Product_Country__c = 'Netherlands';
          insert getProduct;
          set<string> modelNumberSet = new set<string>();
          modelNumberSet.add(getProduct.name);
          productLst = B2C_Product2DAO.getproductLst(getProduct.Model_Number__c);
          System.assertEquals(productLst[0].id,getProduct.id);
          productLst = B2C_Product2DAO.getproductLst('*****');
          productLst =B2C_Product2DAO.getproductmodelNoLst(getProduct.id);
          System.assertEquals(productLst[0].id,getProduct.id);
            /*Aarti J : As per the clayton code review comments, commenting below hardcoded id, as these lines are not needed in the test class.
            No additional functionality is covered in below lines which will add/change the code coverage*/
          //productLst =B2C_Product2DAO.getproductmodelNoLst('07Mm0000000wYsw');
          productLst=B2C_Product2DAO.getproductsJanrainModelNumber(modelNumberSet);
          System.assertEquals(productLst[0].id,getProduct.id);
          productMap=B2C_Product2DAO.getproductsJanrainModelNumberMap(modelNumberSet);
          System.assert(productMap.containskey(getProduct.name));
          product2 prod = B2C_Product2DAO.getWOProd(getProduct.name, getProduct.Product_Country__c,getProduct.Language__c);
          product2 prod1 = B2C_Product2DAO.getWOProd('Phone', 'IN','AEN');
          product2 prod2 = B2C_Product2DAO.getWOProdwithoutCountry(getProduct.name);
          product2 prod3 = B2C_Product2DAO.getWOProdwithoutCountry('Phone');
          test.stopTest();
     }
}