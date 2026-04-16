/**
@Classname :       B2C_ProductNameOnCase
@Description :     This class is written to update the product name on case as per the Asset name .
@Author:           Neha Garg
@Last Modified:    06/03/2014
**/
public with sharing class B2C_ProductNameOnCase{
    
    /**
@Description: Creates the asset map to get the map the product id from asset on case product
@Param :      List of Cases being updated(Trigger.new).
@Return:      Void.
**/
    
    public static void productNameOnCaseFromAsset(List<Case> newTrigger){
        try {
            Set<Id> assetSet = new Set<Id>();
            Set<Id> prodSet = new Set<Id>();
            List<Asset> assetList = new List<Asset>();
            Map<Id,Id> assetMap = new Map<Id,Id>();
            map<String,String> magCodeMap = new map<String,String>();
            List<Product2> productList =  new List<Product2>();
            map<Id,String> mapCaseIdToMAGCode = new map<Id,String>();
            
            for (case newCase : newTrigger) {
                assetSet.add(newCase.assetId);
                prodSet.add(newCase.Product__c);
            }
            //Saheli Pal - trigger optimization (added the code inside '!assetSet.isEmpty()' if block)
            if (!assetSet.isEmpty()) {
                assetList = B2C_AssestDAO.getassetLst(assetSet);
                for (Asset assetObj: assetList ) {
                    if (assetObj.Product2Id != Null) {
                        assetMap.put(assetObj.id,assetObj.Product2Id);
                    }
                }
                /* Missing SR : Snehal Raut : 04-12-19 : Added query limit to 50k*/															   
                productList = [Select Id, Main_Article_Group_Code__c from Product2 where Id IN : assetMap.Values() OR ID IN : prodSet limit 50000];
                for (Product2 productObj : productList) {
                    mapCaseIdToMAGCode.put(productObj.Id, productObj.Main_Article_Group_Code__c);
                }
                
                /* Missing SR : Snehal Raut : 04-12-19 : Added 50k query limit t below query*/																		  
                for (MAG_Product_Category_Mapping__c pcm : [select Product_Group__c,MAG_Code__c from MAG_Product_Category_Mapping__c  where MAG_Code__c in: mapCaseIdToMAGCode.Values() limit 50000]) {
                    magCodeMap.put(pcm.MAG_Code__c, pcm.Product_Group__c);
                }
                
                for (case newCase:newTrigger) {
                    if (newCase.assetId != Null) {
                        newCase.Product__c = assetMap.get(newCase.assetId);
                    }
                    if (mapCaseIdToMAGCode != null && magCodeMap != null && magCodeMap.values()!=null && !magCodeMap.values().isEmpty()) {
                        newCase.Product_Group_Code__c = magCodeMap.get(mapCaseIdToMAGCode.get(newCase.Product__c));
                    } else {
                        newCase.Product_Group_Code__c = null;
                    }
                }
            }
        }
        catch(Exception e) {
            system.debug('Exception e: '+e);
        }
    }   
}