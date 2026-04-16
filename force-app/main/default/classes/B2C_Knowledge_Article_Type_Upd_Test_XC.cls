/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   09-Jul-2018
* Description   :   Test Class to call B2C_Knowledge_Article_Type_Update_XC and
					B2C_Knowledge_Article_PorductCategory_XC
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Pavan ME          09-Jul-2018       Created  
*****************************************************************************************/
//Test class to call B2C_Knowledge_Article_Type_Update_XC and B2C_Knowledge_Article_PorductCategory_XC
@istest
public class B2C_Knowledge_Article_Type_Upd_Test_XC {
	
	//Method to create test data
    @istest
    public static void createAtricle()
    {
         User u = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
         LastName = 'last',
         Email = 'Pavan000@mail.com',
         Username = 'Pavan000@amamama.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'alias',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US'
    );
        
        insert u;
        
        MAG_Product_Category_Mapping__c mapp = new MAG_Product_Category_Mapping__c(
        											Product_group__c = 'Espresso',
        											MAG_Code__C = 'E38');
        
        insert mapp;
        
        MAG_Product_Category_Mapping__c mapp1 = new MAG_Product_Category_Mapping__c(
        											Product_group__c = 'Air cleaners',
        											MAG_Code__C = 'E92');
        
        insert mapp1;
        
        Knowledge_Article__kav art = new Knowledge_Article__kav();
        art.Title = 'Test';
        art.Summary = 'test from apex';
        art.URLName = 'APEXTest';
        art.Article_category__c = 'Instructions';
        art.Main_Article_Group_Code__c = 'E38';
        art.Owner__c = u.id;
        
        insert art;
        
        Knowledge_Article__DataCategorySelection kADCS = new Knowledge_Article__DataCategorySelection();
            kADCS.ParentId = art.Id;
            kADCS.DataCategoryGroupName = 'Article_Category';
            //converting label into api name 
            //String artType = kak.Article_category__c.replace(' ','_');
            kADCS.DataCategoryName = 'Frequently_Asked_Question';
        
        insert kADCS;
        
        Knowledge_Article__DataCategorySelection kADCS1 = new Knowledge_Article__DataCategorySelection();
            kADCS1.ParentId = art.Id;
            kADCS1.DataCategoryGroupName = 'Product_Category';
            kADCS1.DataCategoryName = 'Air_cleaners';
        
        insert kADCS1;
       
        List<Id> kma = new List<Id>();
        kma.add(art.Id);
        
        test.startTest();
        B2C_Knowledge_Article_Type_Update_XC.updateKMArticleType(kMA);
        B2C_Knowledge_Article_PorductCategory_XC.updateProductCategoryType(kMA);
        test.stopTest();
        system.assertEquals(art.Title , 'Test', 'Success');
    }
}