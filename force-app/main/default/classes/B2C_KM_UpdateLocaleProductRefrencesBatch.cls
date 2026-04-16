/**
@Classname :       B2C_KM_UpdateLocaleProductRefrencesBatch 
@Description :     This class is written to update selflookups on the product2 object after they are inserted or updated by informatica
@Author:           Anurag Singh NS
@Last Modified:    02/26/2016
**/
global class B2C_KM_UpdateLocaleProductRefrencesBatch implements Database.Batchable<sobject>, Database.Stateful{
  
  global String [] email = new String[] {'test@test.com'};//Add here your email address here
  global List <string>productIdfieldList;
  global boolean isfirstbatchRun;
  global map<string,string>lookupandIdMap=new map<string,string>();
  global B2C_KM_UpdateLocaleProductRefrencesBatch () {
        lookupandIdMap=new map<string,string>();
        isfirstbatchRun=false;
        productIdfieldList=new List <string>();
          
   }

  //Start Method queries required products
  global Database.Querylocator start (Database.BatchableContext BC) {
    return Database.getQueryLocator('Select id,IsUpdatedInformatica__c,Name,ProductReference1_ID__c,ProductReference2_ID__c,ProductReference3_ID__c,ProductReference4_ID__c,ProductReference5_ID__c,ProductReference6_ID__c,ProductReference7_ID__c,ProductReference8_ID__c,ProductReference9_ID__c,ProductReference10_ID__c,ProductReference1__c,ProductReference2__c,ProductReference3__c,ProductReference4__c,ProductReference5__c,ProductReference6__c,ProductReference7__c,ProductReference8__c,ProductReference9__c,ProductReference10__c From product2 where ProductIdPFS__c!=null and IsUpdatedInformatica__c=true and Product_Type__c!='+'\''+'SubCategory'+'\''+' and Product_Type__c!='+'\''+'Category'+'\''+' and Product_Type__c!='+'\''+'Group'+'\''+'order by Name' );
  }

  //Execute method pulls out lookup and corresponding id fields dynamically and updates the selfLookup's
  global void execute (Database.BatchableContext BC, List<product2> informaticaProductList) {
      set<string> productIdPfsSet = new set<string>();
      List<Product2> refrencedProductsList;
      Map<string,id> refrencedProductsMap = new Map<String,id>();
      if(!isfirstbatchRun) {
      Map<String, Schema.SObjectField> schemaFieldproduct2Map = Schema.SObjectType.product2.fields.getMap();
              for(String prodRefrencefieldName : schemaFieldproduct2Map.keySet()) {
                  If(prodRefrencefieldName.contains('productreference') && prodRefrencefieldName.contains('id') ) {
                      productIdfieldList.add(prodRefrencefieldName); 
                      lookupandIdMap.put(prodRefrencefieldName,'productreference'+prodRefrencefieldName.substringBetween('productreference','_id__c')+'__c');   
                  }
              } 
              isfirstbatchRun=true;
        }
      if(informaticaProductList!=null && !informaticaProductList.isEmpty()) {
          for(product2 localeLoopvar:informaticaProductList) {
              if(productIdfieldList!=null && !productIdfieldList.IsEmpty()) {
                  for(string fieldNameLoopvar:productIdfieldList) {
                      if(localeLoopvar.get(fieldNameLoopvar)!=null && localeLoopvar.get(fieldNameLoopvar)!='') {
                          productIdPfsSet.add(string.valueof(localeLoopvar.get(fieldNameLoopvar)));
                      }
                  }
              }
          }
      }
     if(productIdPfsSet!=null && !productIdPfsSet.isEmpty()) {
         refrencedProductsList=[Select id,ProductIdPFS__c,IsUpdatedInformatica__c,Name,ProductReference1_ID__c,ProductReference2_ID__c,ProductReference3_ID__c,ProductReference4_ID__c,ProductReference5_ID__c,ProductReference6_ID__c,ProductReference7_ID__c,ProductReference8_ID__c,ProductReference9_ID__c,ProductReference10_ID__c,ProductReference1__c,ProductReference2__c,ProductReference3__c,ProductReference4__c,ProductReference5__c,ProductReference6__c,ProductReference7__c,ProductReference8__c,ProductReference9__c,ProductReference10__c from product2 where ProductIdPFS__c!=null and  ProductIdPFS__c=:productIdPfsSet];       
     } 
     if(refrencedProductsList!=null && !refrencedProductsList.IsEmpty()) {
         for(product2 refrencedProdLoopVar:refrencedProductsList) {
             refrencedProductsMap.put(refrencedProdLoopVar.ProductIdPFS__c,refrencedProdLoopVar.Id); 
         }   
     }
     if(informaticaProductList!=null && !informaticaProductList.isEmpty()) {
         for(product2 localeLoopvar:informaticaProductList) {
             for(string fieldLoopvar:productIdfieldList) {
                 if(localeLoopvar.get(fieldLoopvar)!=null && lookupandIdMap.get(fieldLoopvar)!=null && refrencedProductsMap.get(string.valueof(localeLoopvar.get(fieldLoopvar)))!=null) {
                     localeLoopvar.put(lookupandIdMap.get(fieldLoopvar),refrencedProductsMap.get(string.valueof(localeLoopvar.get(fieldLoopvar))));
                     localeLoopvar.put(fieldLoopvar,null);
                     if(isfirstbatchRun) {
                        system.debug( 'asdapoiuty'+localeLoopvar);
                     }
                 }  
             }
             localeLoopvar.IsUpdatedInformatica__c=false;
         }
     }
     List<Database.SaveResult> productlookupUpdatelist=database.update(informaticaProductList,false); 
  }
  //Finish Method send's an  email once batch is complete 
  global void finish(Database.BatchableContext BC){
        AsyncApexJob AsyncApexJob  = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email FROM AsyncApexJob WHERE Id =:BC.getJobId()];
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] {AsyncApexJob.CreatedBy.Email};
        mail.setToAddresses(toAddresses);
        mail.setSubject('B2C KM Locale Product linkage Batch (Pikachu Update) ' + AsyncApexJob  .Status);
        mail.setPlainTextBody('The batch Apex job processed ' + AsyncApexJob.TotalJobItems +' batches with '+ AsyncApexJob.NumberOfErrors + ' failures. In case of any failures please investigate further');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
  }
  }