/**
@Classname :       B2C_Product2DAO
@Description :     This class is written to perform query/DML operation on Product2 Object.
@Author:           Anurag Singh
@Last Modified:    02/25/2015
**/

public with sharing class B2C_Product2DAO {
    
    /**
    @Description: Queries the  Product based on the Model Number
    Param: String(modelNumber)
    @Return: List of Products
    **/
    public static list<Product2> getproductLst(String modelNumber) {
       list<Product2> productLst = new list<Product2>();
        try {
            productLst = [SELECT Id,Name,
            Model_Number__c FROM Product2 WHERE Model_Number__c =: modelNumber];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return productLst ;
    }
    
    /**
    @Description: Queries the  Product based on the Id present on Asset
    Param: Id(product Id)
    @Return: List of Products
    **/
    public static list<Product2> getproductmodelnoLst(Id productId) {
       list<Product2> productmodelnoLst = new list<Product2>();
        try {
            productmodelnoLst = [SELECT Id, Name, 
            Model_Number__c, ProductCode  FROM Product2 WHERE Id =: productId];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return productmodelnoLst ;
    }
     /**
    @Description: Queries the  Product based on the Model Number
    Param: String(modelNumber)
    @Return: List of Products
    **/
    public static list<Product2> getproductsJanrainModelNumber(Set<String> modelNumberSet){
       list<Product2> productLst = new list<Product2>();
        try {
            productLst = [SELECT Id,Name, ProductCode 
            FROM Product2 WHERE Name IN:modelNumberSet];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return productLst ;
    }
    
    /**
    @ Description : Queries the Product to get Product with product Country
      Date: 25-2-2015
      Modified By : Chiranjeeb Dhar (Product Redesign Changes)
      
    **/
    public static map<String ,String> getproductsJanrainModelNumberMap(Set<String> modelNumberSet){
       list<Product2> productLst = new list<Product2>();
       map<String,String>productMap=new map<String,String>();
        try {
            productLst = [SELECT Id,Name, ProductCode,Product_Country__c,Locale__c 
            FROM Product2 WHERE Name IN:modelNumberSet];
            for (Product2 Prod:productLst){
                String prodMapKey=Prod.Name+Prod.Product_Country__c;
                String prodlocalekey = Prod.Name+Prod.Locale__c;
                productMap.put(prodMapKey,prod.id);
                productMap.put(Prod.Name,prod.id);
                productMap.put(prodlocalekey,prod.id);
            }
           
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return productMap ;
    }
    
     /***
    @Description  : This method returns a product for the WorkOrder from ASC.
    @Author       : Jairaj Jadhav
    @Last Modified: 04th March 2015
	@ Date Modified             Modified By             Description of the update
	29-Oct-2020				Abhinaba Poddar			Updated SOQL in this method as per US986739	
    ***/
    public static product2 getWOProd(string productname, string productCountry,String Language)
    {  //US2888150
        try
        {
            List<Product2> ListofProduct;
            List<Product2> LstLocaleProd = new List<Product2>();
            if(productname != null && productname != '' && productCountry != null && productCountry != '')
            {
                Product2 prodalias;
                List<Locale__c> LstLocale = [Select Id,Loacle_Id__c from Locale__c 
                                             where Country_Code__c=: productCountry 
                                             and CCR_Language_Code__c =: Language limit 1];
                if(LstLocale.size()==1)
                {	
                    LstLocaleProd = [Select id, name, ProductCode, CreatedDate, Locale__c,Business_Group_Code__c from product2 
                                     where name=: productname and isActive = true];
                }            
             
                if(!LstLocaleProd.IsEmpty()) {
                    for(product2 prod: LstLocaleProd ) {
                        if(LstLocale[0] != null && prod.Locale__c == LstLocale[0].Loacle_Id__c){
                            prodalias = prod;
                            Break;
                        } else {
                            prodalias = prod;
                            Break;
                        }
                    }
                }
                else
                { 
                    ListofProduct = [select id, name, ProductCode, Product_Country__c,CreatedDate, Business_Group_Code__c from product2 
                    				 where name =: productname and isActive = true ];
                    if(!ListofProduct.IsEmpty()){
                        for(product2 prod: ListofProduct) {
                            if(prod.Product_Country__c == productCountry){
                                prodalias = prod;
                                Break;
                            }else {
                                prodalias = prod;
                                Break;
                            }
                        }
                    }
                }
                return prodalias;
            }
        }
        catch(QueryException ex)
        {
            system.debug('Query Failed ' + ex);
        }
        return null;
    }
    
    /***
    @Description  : This method returns a product for the WorkOrder from ASC.
    @Author       : Sagar patnoorkar
    @Last Modified:27th May 2016
    ***/
    public static product2 getWOProdwithoutCountry(string productname)
    {
        try
        {
            if(productname != null && productname != '')
            {
                Product2 prod = [select id, name, ProductCode, CreatedDate from product2 where name =: productname limit 1];
                return prod;
            }
        }
        catch(QueryException ex)
        {
            system.debug('Query Failed ' + ex);
        }
        return null;
    }
    
    
}