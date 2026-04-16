/**
@Classname :       B2C_LocaleProductManagement
@Description :     This class generates the Unique Sorted Product Id Combination.
@Author:           Subhro
@Created Date:     23rd June 2016
**/

Public with sharing Class B2C_LocaleProductManagement{
    
    // Method to sort qunique combination of products for Config Table records.
    //US186592
    public static void generateUniqueProductID(List<Product2> LstProduct2){
       
       // Logic to iterate over Config Table records that are beign created / modified.
       for(Product2 productalias : LstProduct2){ 
           if(productalias.Business_Unit__c==Label.B2C_Home_Monitoring_BU)
           {  
               List<Id> LstProductId = new List<Id>();
               // Logic to add Product 1 field values to list of products.
               if(productalias.ProductReference1__c != Null){
                    LstProductId.add(productalias.ProductReference1__c);
               }
               // Logic to add Product 2 field values to list of products.
               if(productalias.ProductReference2__c != Null){           
                    LstProductId.add(productalias.ProductReference2__c);
               }     
               // Logic to add Product 3 field values to list of products.   
               if(productalias.ProductReference3__c!= Null){        
                    LstProductId.add(productalias.ProductReference3__c);
               } 
               // Sorting of List of products.
               LstProductId.sort();
               String Sequence='';
               
               // Extracting the list of Products and uniquely adding them to a String. 
               for(Id id: LstProductId ){     
                  Sequence = Sequence+''+id;
               }
               // Populating the Unique Product Id field used for calculating Service Plan.    
               productalias.Unique_Product_Id__c= Sequence;
           }
       }      
   }  
}