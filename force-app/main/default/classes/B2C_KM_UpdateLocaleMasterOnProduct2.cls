/**
@Classname :       B2C_KM_UpdateLocaleMasterOnProduct2
@Description :     This class is written to update locale and Master Product from informatica
@Last Modified:    04/06/2014
**/
public with sharing class B2C_KM_UpdateLocaleMasterOnProduct2{
    
    /**
    @Description: Updates locale and Master Product Lookup's on Product2
    @Param :      List of Products being inserted or updated(Trigger.new).
    @Return:      Void.
    **/
    public static void B2C_UpdateLocaleMasterProduct(List<Product2> newTriggerList,Map<id,product2>OldTriggermap,Boolean IsUpdate) {
    Map<string,Product2> informaticaProduct2Map= new Map<string,Product2>();
    set<string> localeIdSet = new set<string>();
    set<string> masterProductIdSet = new set<string>();
    List<Locale__c> localeList = new List<Locale__c>();
    List<Master_Product__c> masterProductList = new List<Master_Product__c>();
    Map<string,id> localeMap = new  Map<string,id>();
    Map<string,Master_Product__c> masterProductMap = new Map<string,Master_Product__c>();  
        for(product2 prodLoopVar:newTriggerList) {
            if(prodLoopVar.ProductIdPFS__c!=null && prodLoopVar.IsUpdatedInformatica__c) {
                informaticaProduct2Map.put(prodLoopVar.ProductIdPFS__c,prodLoopVar);
                if(prodLoopVar.Locale__c!=null) {
                    localeIdSet.add(prodLoopVar.Locale__c); 
                }
                if(prodLoopVar.Master_Product_ID__c!=null) {
                    masterProductIdSet.add(prodLoopVar.Master_Product_ID__c); 
                }                       
            }
        }      
        if(localeIdSet!=null && !localeIdSet.IsEmpty()) {
            localeList=B2C_LocaleMasterQuery(Label.B2C_KM_LocaleQuery,localeIdSet,false);
        }
        if(masterProductIdSet!=null && !masterProductIdSet.IsEmpty()) {
            masterProductList=B2C_LocaleMasterQuery(Label.B2C_KM_MasterProductQuery,masterProductIdSet,false);
        }
        if(localeList!=null && !localeList.IsEmpty()) { 
            for(Locale__c localeLoopVar:localeList) {
                localeMap.put(localeLoopVar.Loacle_ID__c,localeLoopVar.id);
            } 
        }
        if(masterProductList!=null && !masterProductList.IsEmpty()) { 
            for(Master_Product__c masterProductLoopVar:masterProductList) {
                masterProductMap.put(masterProductLoopVar.ProductIdPFS__c,masterProductLoopVar);
            } 
        }
        for(product2 prodLoopVar:informaticaProduct2Map.Values()) {
            if((prodLoopVar.Locale__c!=null && localeMap.get(prodLoopVar.Locale__c)!=null) || (prodLoopVar.Locale__c!=null && localeMap.get(prodLoopVar.Locale__c)!=null && IsUpdate && OldTriggermap.get(prodLoopVar.id).Locale__c!=prodLoopVar.Locale__c)) {
                prodLoopVar.LocaleId__c=localeMap.get(prodLoopVar.Locale__c);
            }
            if((prodLoopVar.Master_Product_ID__c!=null && masterProductMap.get(prodLoopVar.Master_Product_ID__c)!=null)  || (prodLoopVar.Master_Product_ID__c!=null && masterProductMap.get(prodLoopVar.Master_Product_ID__c)!=null && IsUpdate && OldTriggermap.get(prodLoopVar.id).Master_Product_ID__c!=prodLoopVar.Master_Product_ID__c)) {
                prodLoopVar.ProductId__c=masterProductMap.get(prodLoopVar.Master_Product_ID__c).id;
                B2C_mapLocaleProduct(prodLoopVar,masterProductMap);
            }
        }
        
    }
    /**
    @Description: Query on Locale and Master
    @Param :      Query(string),dynamicIterableSet<string>
    @Return:      List of sobjects.
    **/
    public static List<sObject> B2C_LocaleMasterQuery(String query,Set<string> uniqueIdentifierSet,boolean isZZProduct) {
        List<sObject> sobjList = Database.query(query+'uniqueIdentifierSet');
        return sobjList; 
    }
    
    /**
    @Description: Map Product fields
    @Param :      product2, map of pfsID and masterProduct
    @Return:     Void.
    **/
    public static void B2C_mapLocaleProduct(product2 localeProduct, Map<string,Master_Product__c> masterProductMap) {

        if(masterProductMap.get(localeProduct.Master_Product_ID__c).Product_Division_Code__c!=null) {
            localeProduct.Product_Division_Code__c=masterProductMap.get(localeProduct.Master_Product_ID__c).Product_Division_Code__c;
        }
        if(masterProductMap.get(localeProduct.Master_Product_ID__c).Product_Division_Name__c!=null) {
            localeProduct.Product_Division__c=masterProductMap.get(localeProduct.Master_Product_ID__c).Product_Division_Name__c;
        }
        if(masterProductMap.get(localeProduct.Master_Product_ID__c).Business_Group_Code__c!=null) {
            localeProduct.Business_Group_Code__c=masterProductMap.get(localeProduct.Master_Product_ID__c).Business_Group_Code__c;
        }
        if(masterProductMap.get(localeProduct.Master_Product_ID__c).Business_Group_Name__c!=null) {
            localeProduct.Business_Group__c=masterProductMap.get(localeProduct.Master_Product_ID__c).Business_Group_Name__c;
        }
        if(masterProductMap.get(localeProduct.Master_Product_ID__c).Business_Unit_Code__c!=null) {
            localeProduct.Business_Unit_Code__c=masterProductMap.get(localeProduct.Master_Product_ID__c).Business_Unit_Code__c;
        }
        if(masterProductMap.get(localeProduct.Master_Product_ID__c).Business_Unit_Name__c!=null) {
            localeProduct.Business_Unit__c=masterProductMap.get(localeProduct.Master_Product_ID__c).Business_Unit_Name__c;
        }
        if(masterProductMap.get(localeProduct.Master_Product_ID__c).Main_Article_Group_Code__c!=null) {
            localeProduct.Main_Article_Group_Code__c=masterProductMap.get(localeProduct.Master_Product_ID__c).Main_Article_Group_Code__c;
        }
        if(masterProductMap.get(localeProduct.Master_Product_ID__c).Main_Article_Group_Name__c!=null) {
            localeProduct.Main_Article_Group__c=masterProductMap.get(localeProduct.Master_Product_ID__c).Main_Article_Group_Name__c;
        }
        if(masterProductMap.get(localeProduct.Master_Product_ID__c).Article_Group_Code__c!=null) {
            localeProduct.Article_Group_Code__c=masterProductMap.get(localeProduct.Master_Product_ID__c).Article_Group_Code__c;
        }
        if(masterProductMap.get(localeProduct.Master_Product_ID__c).Article_Group_Name__c!=null) {
            localeProduct.Article_Group__c=masterProductMap.get(localeProduct.Master_Product_ID__c).Article_Group_Name__c;
        }
    } 
}