@isTest(SeeAllData=false)
public class D2B_CaseCategorization_Test {
	static testMethod void testUpdateD2BCase()
    {
        //Creating and inserting new case with details
        Case cs = new Case();
        cs.Subject = 'Deflected Chat';
        cs.Origin = 'Phone';
        cs.Status = 'New';
        insert cs;
		
		Product2 pd= new Product2();
        pd.Name = 'LIGHTING_GR';
        insert pd;
		
		Product2 Prod2 = new Product2();
        Prod2.name = 'LIGHTING_GR';
        Prod2.Article_Group__c = 'ZZ Other products General';
        Prod2.Business_Group__c = 'Lamps';
        Prod2.Business_Unit__c = 'Lamp Electronics';
        Prod2.ProductCode = 'Prod2';
        Prod2.Model_Number__c = 'Prod2';
        Prod2.IsActive = true;
        Prod2.Group_Code__c = 'z123zz';
        Prod2.Main_Article_Group__c = 'General Lighting Undivided';
        Prod2.Product_Country__c = 'DE';
        Prod2.Product_Division__c = 'Lighting';
        Prod2.Product_Name__c = 'lllllll';
        Prod2.For_Contract_Activation__c = true;
		
        List<D2B_CaseCategorization.chatBotInput> lcbi = new List<D2B_CaseCategorization.chatBotInput>();
        D2B_CaseCategorization.chatBotInput cbi  = new D2B_CaseCategorization.chatBotInput();
        cbi.bliveCaseId = cs.id;
        cbi.bD2BCaseCategory = 'An existing order';
        cbi.bD2BCaseSubCategory = 'Track my order';
		cbi.bDomain = 'B2B Online Shop';
        cbi.bType = 'GENERIC INFO';
        cbi.bCaseReason = 'Call for other party';
        cbi.bMainArticleGroup = 'General Lighting Undivided';
        cbi.bArticleGroup = 'ZZ Other products General';
        cbi.bProductCountry = 'DE';
        cbi.bProductName = 'Prod2';
        cbi.bProductDivision = 'Lighting';
		cbi.bBusinessGroup = 'Lamps';
		cbi.bBusinessUnit = 'Lamp Electronics';
        lcbi.add(cbi);
        Test.startTest();
        D2B_CaseCategorization.updateD2BCase(lcbi);
        Test.stopTest();       
    }
}