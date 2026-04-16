/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   09-Jul-2018
* Description   :   Class to delete and create Article type, Data category
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Pavan ME          09-Jul-2018       Created  
*****************************************************************************************/

public class B2C_Knowledge_Article_Type_Update_XC {
    //Invicable method, which is being cvalled from Process builder, as soon as article record updates/creates
    @InvocableMethod(label='B2C_Knowledge_Article_Type_Update_XC' description='Method to update Data Category Article type with custom column Article Type')
    public static void updateKMArticleType(List<Id> kMA)
    {
        //caling future method to insert/delete date category records
        updateAtricleType(kMA);
    }
    //future class to insert/delete data category records
    @future
    public static void updateAtricleType(List<Id> kMA)
    {
        //system.debug('kMA***'+kMA);
        List<Knowledge_Article__DataCategorySelection> kADCSLst = new List<Knowledge_Article__DataCategorySelection>();
        //List<String> delRecs = new List<String>();
        //List<Knowledge_Article__kav> kArticle = [SELECT ID,Article_category__c FROM Knowledge_Article__kav 
                                       //WHERE Id IN: kMA];
       
         //logic to prepare create data category list                       
        for(Knowledge_Article__kav kak: [SELECT ID,Article_category__c FROM Knowledge_Article__kav 
                                       WHERE Id IN: kMA])
        {
            if(kak.Article_category__c != null)
            {
                Knowledge_Article__DataCategorySelection kADCS = new Knowledge_Article__DataCategorySelection();
                kADCS.ParentId = kak.Id;
                kADCS.DataCategoryGroupName = 'Article_Category';
                //converting label into api name 
                String artType = kak.Article_category__c.replace(' ','_');
                artType = artType.replace('&','');
                artType = artType.replace('__','_');
                kADCS.DataCategoryName = artType;
                
                kADCSLst.add(kADCS);
            }
        }
        List<Knowledge_Article__DataCategorySelection> delRecords = new List<Knowledge_Article__DataCategorySelection>();
        //logic to prepare delete records
        for(Knowledge_Article__DataCategorySelection dks: [SELECT id,DataCategoryGroupName FROM Knowledge_Article__DataCategorySelection 
                                                           WHERE ParentId in: kMA])
        {
            //checking for the data category group. 
            if(dks.DataCategoryGroupName == 'Article_Category')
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
            }
        }
        catch(exception e)
        {
            system.debug('error'+e);
        }
    }
}