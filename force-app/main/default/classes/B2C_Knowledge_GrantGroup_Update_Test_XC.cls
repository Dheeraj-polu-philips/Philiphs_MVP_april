/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   25-April-2019
* Description   :   Test Class to call B2C_Knowledge_GrantGroup_Update_XC 
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Sai Harish          25-April-2019       Created  
*****************************************************************************************/
//Test class to call B2C_Knowledge_GrantGroup_Update_XC
@istest
public class B2C_Knowledge_GrantGroup_Update_Test_XC {
	
	//Method to create test data
    @istest
    public static void createAtricle()
    {
         User u = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
         LastName = 'last',
         Email = 'Harish@mail.com',
         Username = 'Harish@dev.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'alias',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US'
    );
        
        insert u;
        
        User BL = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'BL Content Specialist'].Id,
         LastName = 'last',
         Email = 'Harish@mail.com',
         Username = 'Harish@dev.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'alias',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US'
    );		
		insert BL;
        
        Knowledge_Article__kav art = new Knowledge_Article__kav();
        art.Title = 'Test';
        art.Summary = 'test from apex';
        art.Article_category__c = 'Call Center Tip';
        art.Grant_Group__c = 'Philips';
        art.Issue_Type__c = 'Apps';
        art.URLName = 'APEXTest';
        art.Owner__c = u.id;
        
        insert art;
        system.debug('art' +art);
        
        Knowledge_Article__kav articleBL = new Knowledge_Article__kav();
        articleBL.Title = 'Test';
        articleBL.Summary = 'test from apex';
        articleBL.Article_category__c = 'Call Center Tip';
        articleBL.Grant_Group__c = 'TPVision';
        articleBL.Issue_Type__c = 'Apps';
        articleBL.URLName = 'APEXTestForBL';
        articleBL.Owner__c = BL.id;
        
        insert articleBL;
        
        Knowledge_Article__DataCategorySelection kADCS = new Knowledge_Article__DataCategorySelection();
            kADCS.ParentId = art.Id;
            kADCS.DataCategoryGroupName = 'Grant_Group';
            kADCS.DataCategoryName = 'Philips_PH';
        
        insert kADCS;
        
        Knowledge_Article__DataCategorySelection kADCS1 = new Knowledge_Article__DataCategorySelection();
            kADCS1.ParentId = articleBL.Id;
            kADCS1.DataCategoryGroupName = 'Grant_Group';
            kADCS1.DataCategoryName = 'TPVision';               
        			insert kADCS1;
               
        Knowledge_Article__kav articleACG = new Knowledge_Article__kav();
        articleACG.Title = 'Test';
        articleACG.Summary = 'test from apex';
        articleACG.Article_category__c = 'Call Center Tip';
        articleACG.Grant_Group__c = 'Philips_ACG';
        articleACG.Issue_Type__c = 'Apps';
        articleACG.URLName = 'APEXTestForACG';
        articleACG.Owner__c = u.id;
        
        insert articleACG;
        
        Knowledge_Article__DataCategorySelection kADCSacg = new Knowledge_Article__DataCategorySelection();
            kADCSacg.ParentId = articleACG.Id;
            kADCSacg.DataCategoryGroupName = 'Grant_Group';
            kADCSacg.DataCategoryName = 'Philips_ACG';
        
        insert kADCSacg;
        
        
        List<Id> kma = new List<Id>();
        kma.add(articleACG.Id);
        
        test.startTest();
        B2C_Knowledge_GrantGroup_Update_XC.updateGrantGroup(kMA);
        test.stopTest();
        system.assertEquals(articleACG.Grant_Group__c , 'Philips_ACG', 'Success');
    }
}