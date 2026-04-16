/**
@Classname :       B2C_KM_UpdateWebCatProductInfoBatch 
@Description :     This class is written to update selflookups on the product2 object after they are inserted or updated by informatica
@Author:           Anurag Singh NS
@Last Modified:    05/18/2016
**/
global class B2C_KM_UpdateWebCatProductInfoBatch implements Database.Batchable<sobject>, Database.Stateful{
  
  global String [] email = new String[] {'test@test.com'};//Add here your email address here
 
  global map<string,product2> webcatProductMap;

  global B2C_KM_UpdateWebCatProductInfoBatch () {
    webcatProductMap=new map<string,product2>();
  }

  //Start Method queries required products
  global Database.Querylocator start (Database.BatchableContext BC) {
    return Database.getQueryLocator('Select id,IsUpdatedInformatica__c,Group_Code__c,SubCategory_Code__c,Category_Code__c,Product_Type__c From product2 where (Product_Type__c='+'\''+'Subcategory'+'\''+' OR Product_Type__c='+'\''+'Category'+'\''+' OR Product_Type__c='+'\''+'Group'+'\''+') AND ProductId__c=null And ProductIdPFS__c!=null and IsUpdatedInformatica__c=true ORDER BY SubCategory_Code__c DESC NULLS LAST' );
  }

  //Execute method pulls out lookup and corresponding id fields dynamically and updates the selfLookup's
    global void execute (Database.BatchableContext BC, List<product2> informaticaWebCatProductList) {
        Set<string> categorySet = new set<string>();
        Set<string> subCategorySet = new set<string>();
        Set<string> prodGroupSet = new set<string>();
        List<product2> product2UpdateList = new List<Product2>();
        List<product2> localeProductList = new List<product2>();        
        map<string,List<Product2>> WebCatproduct2Map = new map<string,List<Product2>>();
        if(informaticaWebCatProductList!=null && !informaticaWebCatProductList.IsEmpty()) {
            for(product2 prodLoopVar:informaticaWebCatProductList) {
                if(prodLoopVar.Product_Type__c!=null && prodLoopVar.Product_Type__c=='Subcategory' && prodLoopVar.SubCategory_Code__c!=null) {
                    subCategorySet.add(prodLoopVar.SubCategory_Code__c);
                        if(WebCatproduct2Map.get(prodLoopVar.SubCategory_Code__c)!=null) {
                            List<product2> existingList = WebCatproduct2Map.get(prodLoopVar.SubCategory_Code__c);
                            existingList.add(prodLoopVar);
                            WebCatproduct2Map.put(prodLoopVar.SubCategory_Code__c,existingList);
                        } else {
                            WebCatproduct2Map.put(prodLoopVar.SubCategory_Code__c,new List<product2>{prodLoopVar});             
                        }
                } else if(prodLoopVar.Product_Type__c!=null && prodLoopVar.Product_Type__c=='Category' && prodLoopVar.Category_Code__c!=null) {
                        categorySet.add(prodLoopVar.Category_Code__c);
                        if(WebCatproduct2Map.get(prodLoopVar.Category_Code__c)!=null) {
                            List<product2> existingList = WebCatproduct2Map.get(prodLoopVar.Category_Code__c);
                            existingList.add(prodLoopVar);
                            WebCatproduct2Map.put(prodLoopVar.Category_Code__c,existingList);
                        } else {
                            WebCatproduct2Map.put(prodLoopVar.Category_Code__c,new List<product2>{prodLoopVar});                
                        }
                        
                    
                } else if (prodLoopVar.Product_Type__c!=null && prodLoopVar.Product_Type__c=='Group' && prodLoopVar.Group_Code__c!=null) {
                    prodGroupSet.add(prodLoopVar.Group_Code__c);
                        if(WebCatproduct2Map.get(prodLoopVar.Group_Code__c)!=null) {
                            List<product2> existingList = WebCatproduct2Map.get(prodLoopVar.Group_Code__c);
                            existingList.add(prodLoopVar);
                            WebCatproduct2Map.put(prodLoopVar.Group_Code__c,existingList);
                        } else {
                            WebCatproduct2Map.put(prodLoopVar.Group_Code__c,new List<product2>{prodLoopVar});               
                        }                                           
                }
            }
           if(!subCategorySet.isEmpty()) {
                localeProductList=[select id,Product_Division_Code__c,Product_Division__c,Business_Group_Code__c,Business_Group__c,Business_Unit_Code__c,Business_Unit__c,Main_Article_Group_Code__c,Main_Article_Group__c,Article_Group_Code__c,Article_Group__c,Group_Code__c,SubCategory_Code__c,Category_Code__c from product2 where SubCategory_Code__c=:subCategorySet  and ProductIdPFS__c!=null and StartOfSales__c<Today and EndofSales__c>Today and Master_Product_ID__c!=null and Article_Group_Code__c!=null limit 10000];
               if(!localeProductList.IsEmpty()) {
                    for(product2 prodLoopVar:localeProductList) {
                            if(!subCategorySet.isEmpty() && prodLoopVar.SubCategory_Code__c!=null && subCategorySet.contains(prodLoopVar.SubCategory_Code__c) && webcatProductMap.get(prodLoopVar.SubCategory_Code__c)==null) {
                                webcatProductMap.put(prodLoopVar.SubCategory_Code__c,prodLoopVar);
                            } else if(!categorySet.isEmpty() && prodLoopVar.Category_Code__c !=null && categorySet.contains(prodLoopVar.Category_Code__c) && webcatProductMap.get(prodLoopVar.Category_Code__c)==null) {
                                webcatProductMap.put(prodLoopVar.Category_Code__c,prodLoopVar);
                                categorySet.remove(prodLoopVar.Category_Code__c);
                            } else if(!prodGroupSet.isEmpty() && prodLoopVar.Group_Code__c!=null && prodGroupSet.contains(prodLoopVar.Group_Code__c) && webcatProductMap.get(prodLoopVar.Group_Code__c)==null) {
                                webcatProductMap.put(prodLoopVar.Group_Code__c,prodLoopVar);
                                prodGroupSet.remove(prodLoopVar.Group_Code__c);
                            }
                    }
                }
            }
            if(!categorySet.isEmpty()) {
                    localeProductList.clear();
                    localeProductList=[select id,Product_Division_Code__c,Product_Division__c,Business_Group_Code__c,Business_Group__c,Business_Unit_Code__c,Business_Unit__c,Main_Article_Group_Code__c,Main_Article_Group__c,Article_Group_Code__c,Article_Group__c,Group_Code__c,SubCategory_Code__c,Category_Code__c from product2 where Category_Code__c=:categorySet and ProductIdPFS__c!=null and StartOfSales__c<Today and EndofSales__c>Today and Master_Product_ID__c!=null and Article_Group_Code__c!=null limit 10000];
                    if(!localeProductList.IsEmpty()) {
                    for(product2 prodLoopVar:localeProductList) {
                    if(!categorySet.isEmpty() && prodLoopVar.Category_Code__c !=null && categorySet.contains(prodLoopVar.Category_Code__c) && webcatProductMap.get(prodLoopVar.Category_Code__c)==null) {
                        webcatProductMap.put(prodLoopVar.Category_Code__c,prodLoopVar);
                        categorySet.remove(prodLoopVar.Category_Code__c);
                        } else if(!prodGroupSet.isEmpty() && prodLoopVar.Group_Code__c!=null && prodGroupSet.contains(prodLoopVar.Group_Code__c) && webcatProductMap.get(prodLoopVar.Group_Code__c)==null) {
                        webcatProductMap.put(prodLoopVar.Group_Code__c,prodLoopVar);
                        prodGroupSet.remove(prodLoopVar.Group_Code__c);
                        }
                    }
                    }
            }
            if(!prodGroupSet.isEmpty()) {
                localeProductList.clear();
                localeProductList=[select id,Product_Division_Code__c,Product_Division__c,Business_Group_Code__c,Business_Group__c,Business_Unit_Code__c,Business_Unit__c,Main_Article_Group_Code__c,Main_Article_Group__c,Article_Group_Code__c,Article_Group__c,Group_Code__c,SubCategory_Code__c,Category_Code__c from product2 where Group_Code__c=:prodGroupSet and ProductIdPFS__c!=null and StartOfSales__c<Today and EndofSales__c>Today and Master_Product_ID__c!=null and Article_Group_Code__c!=null limit 10000];
                if(!localeProductList.IsEmpty()) {
                for(product2 prodLoopVar:localeProductList) {
                     if(!prodGroupSet.isEmpty() && prodLoopVar.Group_Code__c!=null && prodGroupSet.contains(prodLoopVar.Group_Code__c) && webcatProductMap.get(prodLoopVar.Group_Code__c)==null) {
                            prodGroupSet.remove(prodLoopVar.Group_Code__c);
                            webcatProductMap.put(prodLoopVar.Group_Code__c,prodLoopVar);
                        }
                }
                }
            }
            if(!categorySet.isEmpty() ) {
                    localeProductList.clear();
                    localeProductList=[select id,Product_Division_Code__c,Product_Division__c,Business_Group_Code__c,Business_Group__c,Business_Unit_Code__c,Business_Unit__c,Main_Article_Group_Code__c,Main_Article_Group__c,Article_Group_Code__c,Article_Group__c,Group_Code__c,SubCategory_Code__c,Category_Code__c from product2 where Category_Code__c=:categorySet and ProductIdPFS__c!=null and Product_Type__c='Subcategory' and Article_Group_Code__c!=null limit 5000];
                    if(!localeProductList.IsEmpty()) {
                    for(product2 prodLoopVar:localeProductList) {
                    if(!categorySet.isEmpty() && prodLoopVar.Category_Code__c !=null && categorySet.contains(prodLoopVar.Category_Code__c) && webcatProductMap.get(prodLoopVar.Category_Code__c)==null) {
                        webcatProductMap.put(prodLoopVar.Category_Code__c,prodLoopVar);
                        categorySet.remove(prodLoopVar.Category_Code__c);
                        } else if(!prodGroupSet.isEmpty() && prodLoopVar.Group_Code__c!=null && prodGroupSet.contains(prodLoopVar.Group_Code__c) && webcatProductMap.get(prodLoopVar.Group_Code__c)==null) {
                        webcatProductMap.put(prodLoopVar.Group_Code__c,prodLoopVar);
                        prodGroupSet.remove(prodLoopVar.Group_Code__c);
                        }
                    }
                    }
            }
            if(!prodGroupSet.isEmpty()) {
                localeProductList.clear();
                localeProductList=[select id,Product_Division_Code__c,Product_Division__c,Business_Group_Code__c,Business_Group__c,Business_Unit_Code__c,Business_Unit__c,Main_Article_Group_Code__c,Main_Article_Group__c,Article_Group_Code__c,Article_Group__c,Group_Code__c,SubCategory_Code__c,Category_Code__c from product2 where Group_Code__c=:prodGroupSet and ProductIdPFS__c!=null and ProductIdPFS__c!=null and Product_Type__c='Category' and Article_Group_Code__c!=null limit 5000];
                if(!localeProductList.IsEmpty()) {
                for(product2 prodLoopVar:localeProductList) {
                     if(!prodGroupSet.isEmpty() && prodLoopVar.Group_Code__c!=null && prodGroupSet.contains(prodLoopVar.Group_Code__c) && webcatProductMap.get(prodLoopVar.Group_Code__c)==null) {
                            prodGroupSet.remove(prodLoopVar.Group_Code__c);
                            webcatProductMap.put(prodLoopVar.Group_Code__c,prodLoopVar);
                        }
                }
                }
            }
            
           if(WebCatproduct2Map!=null && !WebCatproduct2Map.isEmpty() && webcatProductMap!=null && !webcatProductMap.isEmpty()) {
               for(string stringLoopvar:WebCatproduct2Map.keyset()) {
                   if(webcatProductMap.get(stringLoopvar)!=null && WebCatproduct2Map.get(stringLoopvar)!=null) {
                       for(product2 webCatProdLoopvar:WebCatproduct2Map.get(stringLoopvar)) {
                        if(webcatProductMap.get(stringLoopvar).Business_Group__c!=null) {
                            webCatProdLoopvar.Business_Group__c=webcatProductMap.get(stringLoopvar).Business_Group__c;
                        }
                        if(webcatProductMap.get(stringLoopvar).Business_Group_Code__c!=null) {
                            webCatProdLoopvar.Business_Group_Code__c=webcatProductMap.get(stringLoopvar).Business_Group_Code__c;
                        }
                        if(webcatProductMap.get(stringLoopvar).Product_Division_Code__c!=null) {
                            webCatProdLoopvar.Product_Division_Code__c=webcatProductMap.get(stringLoopvar).Product_Division_Code__c;
                        }
                        if(webcatProductMap.get(stringLoopvar).Product_Division__c!=null) {
                            webCatProdLoopvar.Product_Division__c=webcatProductMap.get(stringLoopvar).Product_Division__c;
                        } 
                        if(webcatProductMap.get(stringLoopvar).Business_Unit_Code__c!=null) {
                            webCatProdLoopvar.Business_Unit_Code__c=webcatProductMap.get(stringLoopvar).Business_Unit_Code__c;
                        }
                        if(webcatProductMap.get(stringLoopvar).Business_Unit__c!=null) {
                            webCatProdLoopvar.Business_Unit__c=webcatProductMap.get(stringLoopvar).Business_Unit__c;
                        }
                        if(webcatProductMap.get(stringLoopvar).Main_Article_Group_Code__c!=null) {
                            webCatProdLoopvar.Main_Article_Group_Code__c=webcatProductMap.get(stringLoopvar).Main_Article_Group_Code__c;
                        }
                        if(webcatProductMap.get(stringLoopvar).Main_Article_Group__c!=null) {
                            webCatProdLoopvar.Main_Article_Group__c=webcatProductMap.get(stringLoopvar).Main_Article_Group__c;
                        }
                        if(webcatProductMap.get(stringLoopvar).Article_Group__c!=null) {
                            webCatProdLoopvar.Article_Group__c=webcatProductMap.get(stringLoopvar).Article_Group__c;
                        }
                        if(webcatProductMap.get(stringLoopvar).Article_Group_Code__c!=null) {
                            webCatProdLoopvar.Article_Group_Code__c=webcatProductMap.get(stringLoopvar).Article_Group_Code__c;
                        } 
                        webCatProdLoopvar.IsUpdatedInformatica__c=false;
                        product2UpdateList.add(webCatProdLoopvar); 
                        }
                       }
                   }
                   if(product2UpdateList!=null && !product2UpdateList.isEmpty()) {
                       database.update(product2UpdateList,false);
                   }
               }
        }
    }
  
    //Finish Method send's an  email once batch is complete 
  global void finish(Database.BatchableContext BC){
    AsyncApexJob AsyncApexJob  = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email FROM AsyncApexJob WHERE Id =:BC.getJobId()];
    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
    String[] toAddresses = new String[] {AsyncApexJob.CreatedBy.Email};
    mail.setToAddresses(toAddresses);
    mail.setSubject('B2C KM WebCat Product Batch (Pikachu interface) ' + AsyncApexJob  .Status);
    mail.setPlainTextBody('The batch Apex job processed ' + AsyncApexJob.TotalJobItems +' batches with '+ AsyncApexJob.NumberOfErrors + ' failures. In case of any failures please investigate further');
    Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
  }
}