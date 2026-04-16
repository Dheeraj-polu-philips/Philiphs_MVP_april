/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   10-Jul-2018
* Description   :   Class to delete and create Product Category type, Data category
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Vishal Kumar          10-Jul-2018  Created  
*   * Sanchita Kundu        10-23-2019   putting a null check on line50 for magcode map
*****************************************************************************************/
public class B2C_Knowledge_Article_PorductCategory_XC{
    //invocable method calling from Process builder, when Product category MAG code is being updated
    @InvocableMethod(label='Update Product Category Type' description='Method to update Data Category Product type with custom column Article Type')
    public static void updateProductCategoryType(List<Id> kMA)
    {
        //calling future class to create/delete the data category records
        updateProductType(kMA);
    }
    //future method to create/delete product category data category records
    @future
    public static void updateProductType(List<Id> kMA)
    {
        //system.debug('kMA***'+kMA);
        List<Knowledge_Article__DataCategorySelection> kADCSLst = new List<Knowledge_Article__DataCategorySelection>();
        //List<String> delRecs = new List<String>();
        List<String> magCodeLst = new List<String>();
        for(Knowledge_Article__kav kak: [SELECT Main_Article_Group_Code__c FROM Knowledge_Article__kav 
                                       WHERE Id IN: kMA])
        {
            magCodeLst.add(kak.Main_Article_Group_Code__c);
        }
        
        map<String,String> magCodeMap = new map<String,String>();
        for(MAG_Product_Category_Mapping__c pcm: [select Product_Group__c,MAG_Code__c from 
                                                  MAG_Product_Category_Mapping__c  where 
                                                  MAG_Code__c in: magCodeLst])
        {
            magCodeMap.put(pcm.MAG_Code__c, pcm.Product_Group__c);
        }
           
        //logic to prepare create data category list                                     
        for(Knowledge_Article__kav kak: [SELECT ID,Article_category__c,Main_Article_Group_Code__c 
                                         FROM Knowledge_Article__kav WHERE Id IN: kMA])
        {
            if(kak.Main_Article_Group_Code__c!=null)
            {
                Knowledge_Article__DataCategorySelection kADCS = new Knowledge_Article__DataCategorySelection();
                kADCS.ParentId = kak.Id;
                kADCS.DataCategoryGroupName = 'Product_Category';
                String artType = '';
                //null check before assigning datacategoryname
                if(magCodeMap.size()>0){
                    artType = magCodeMap.get(kak.Main_Article_Group_Code__c).replace(' ','_');
                }
                kADCS.DataCategoryName = artType;
                system.debug('**kak**'+kak.Article_category__c);
              
                kADCSLst.add(kADCS);
                //delRecs.add(kak.Id);
            }
        }
        //system.debug('kADCSLst'+kADCSLst);
        List<Knowledge_Article__DataCategorySelection> delRecords = new List<Knowledge_Article__DataCategorySelection>();
        //logic to prepare delete records
        for(Knowledge_Article__DataCategorySelection dks: [SELECT id,DataCategoryGroupName FROM Knowledge_Article__DataCategorySelection 
                                                           WHERE ParentId in: kMA])
        {
            if(dks.DataCategoryGroupName == 'Product_Category')
            {
                delRecords.add(dks);
            }
        }
        //system.debug('dks**'+delRecords);
        //logic to insert/delete records based on size
        try
        {
            if(delRecords.size()>0)
            {
                database.DeleteResult[] rrr = database.delete(delRecords);
            }        
            
          if(kADCSLst.size()>0)
            {
                
                 database.SaveResult[] res = database.insert(kADCSLst);
                system.debug('res**'+kADCSLst);
                
            }
        }
        catch(exception e)
        {
            system.debug('error'+e);
        }
    }
}