/***************************************************************************************************************************
Name: BP_ProductTriggerHandler
Copyright © Philips
============================================================================================================================
Purpose: This class will work for OHC related Product(s). 
============================================================================================================================
Test Class:  BP_ProductTriggerHandler_Test
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0         Naresh chenikkayala     12-Dec-2023      This class will work for OHC related Product(s). as part US:2920074 included 
logic to to update product hierarchy 2 and 3 fields based on the product 
hierarchy4 field.

***************************************************************************************************************************/ 
public without sharing class BP_ProductTriggerHandler {    
    
    
    
    //this method will update product hierarchy 2 and 3 fields based on the product hierarchy4 field.
    public static void updateProductHierarchy(List<Product2> newProdList, Map<id,product2> oldProdMap){
        Id prodRecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByDeveloperName().get('BP_Product_Hierarchy').getRecordTypeId();
        set<string> prodHierarchy4Set = new set<String>();
        //store product hierarchy4 fields in to set
        for(Product2 prod :newProdList){
            if ((prod.id != null && prod.BP_ProductHierarchy__c !=null &&
                prod.BP_ProductHierarchy__c != oldProdMap.get(prod.id).BP_ProductHierarchy__c 
                && prod.get('RecordTypeId') == prodRecordTypeId) || (prod.BP_ProductHierarchy__c !=null && prod.get('RecordTypeId') == prodRecordTypeId)) {
                prodHierarchy4Set.add(prod.BP_ProductHierarchy__c);
            }
        }
        
        if(prodHierarchy4Set.size()>0){        
            //query meta data based on the product hierarchy4 field set.
            BP_Product_Hierarchy_Setup__mdt []  prodHierarchies = [SELECT Id,DeveloperName, BP_Prod_h2__c, BP_Prod_h2_desc__c, 
                                                                   BP_Prod_h3__c, BP_Prod_h3_desc__c, BP_ProductHierarchy__c, BP_ProdHierarchyDescription__c 
                                                                   from BP_Product_Hierarchy_Setup__mdt 
                                                                   where BP_ProductHierarchy__c in :prodHierarchy4Set ] ;            
            
            Map<String,BP_Product_Hierarchy_Setup__mdt> prodHierMappings = new map<String, BP_Product_Hierarchy_Setup__mdt>();
            for(BP_Product_Hierarchy_Setup__mdt prodmdt :prodHierarchies){
                prodHierMappings.put(prodmdt.BP_ProductHierarchy__c, prodmdt);                            
            }
            
            //assigned respective values of product hierarchy2 and product hierarchy3 fields.
            for(Product2 pro :newProdList){
                if ((pro.id != null && pro.BP_ProductHierarchy__c !=null &&
                    pro.BP_ProductHierarchy__c != oldProdMap.get(pro.id).BP_ProductHierarchy__c 
                    && pro.get('RecordTypeId') == prodRecordTypeId) || (pro.BP_ProductHierarchy__c !=null && pro.get('RecordTypeId') == prodRecordTypeId))
                {
                    BP_Product_Hierarchy_Setup__mdt tempmdt = new  BP_Product_Hierarchy_Setup__mdt();
                    tempmdt = prodHierMappings.get(pro.BP_ProductHierarchy__c );
                    system.debug('tempmdt--->'+tempmdt);
                    if(tempmdt!= null){
                        pro.BP_Prod_h2__c = tempmdt.BP_Prod_h2__c;
                        pro.BP_Prod_h2_desc__c = tempmdt.BP_Prod_h2_desc__c;
                        pro.BP_Prod_h3__c = tempmdt.BP_Prod_h3__c;
                        pro.BP_Prod_h3_desc__c = tempmdt.BP_Prod_h3_desc__c;
                        pro.BP_ProdHierarchyDescription__c = tempmdt.BP_ProdHierarchyDescription__c;
                    }
                } 
              
            }    
        }
    }  
   
    
}