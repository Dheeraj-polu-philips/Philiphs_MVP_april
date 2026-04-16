@isTest(SeeAllData=false)
public class B2C_LiveChatBotController_Test {
    
    static testMethod void testChatbotController() {
        Product2 pd= new Product2();
        pd.Name = 'LIGHTING_GR';
        insert pd;
        LiveChatVisitor lcv = new LiveChatVisitor ();
        insert lcv;
        LiveChatButton lcb = [SELECT ID FROM LiveChatButton LIMIT 1];
        LiveChatDeployment lcd = [SELECT ID FROM LiveChatDeployment LIMIT 1];
        Account ac = new Account();
        ac.NAme = 'test account';
        insert ac;
        Case cs = new Case(); 
        cs.Subject = 'Deflected Chat';
        cs.accountId = ac.ID;
        insert cs;
        LiveChatTranscript lct = new LiveChatTranscript();
        lct.LiveChatButtonID = lcb.Id;
        lct.CaseId = cs.Id;
        lct.LiveChatDeploymentID = lcd.Id;
        lct.LiveChatVisitorId = lcv.Id;
        insert lct;
        //insert products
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
        
        insert Prod2;
        cs.Product__c=Prod2.id;
        update cs;
        
        List<B2C_LiveChatBotController.ChatBotInput> cbiList = new  List<B2C_LiveChatBotController.ChatBotInput>();
        B2C_LiveChatBotController.ChatBotInput cbi = new  B2C_LiveChatBotController.ChatBotInput();
        cbi.bliveCaseId = cs.Id;
        cbi.bSubject = 'Deflected Chat';
        cbi.bDomain = 'CARE';
        cbi.bType = 'REFERAL';
        //cbi.bProduct = pd.Id;
        cbi.bCaseReason = 'Others';
        cbi.bCaseResolution = 'blank';
        cbi.bStatus = 'Closed';
        cbi.bDeflected = 'True';
        cbi.bProductDivision = 'Lighting';
        cbi.bBusinessGroup = 'Lamps';
        cbi.bBusinessUnit = 'Lamp Electronics';
        cbi.bMainArticleGroup = 'General Lighting Undivided';
        cbi.bArticleGroup = 'ZZ Other products General';
        cbi.bProductCountry = 'DE';
        cbi.bProductName = 'Prod2';
        
        
        cbiList.add(cbi);
        System.debug('CBI_LIST' + cbilist[0]);
        Test.startTest();
        B2C_LiveChatBotController.updateCase(cbiList);
        Test.stopTest();
        
    }
    
    
    static testMethod void testChatbotController2() {
        LiveChatVisitor lcv = new LiveChatVisitor ();
        insert lcv;
        LiveChatButton lcb = [SELECT ID FROM LiveChatButton LIMIT 1];
        LiveChatDeployment lcd = [SELECT ID FROM LiveChatDeployment LIMIT 1];
        //Account ac = new Account();
        //ac.NAme = 'test account';
        //insert ac;
        Case cs = new Case(); 
        cs.Subject = 'Deflected Chat';
        //cs.accountId = ac.ID;
        insert cs;
        LiveChatTranscript lct = new LiveChatTranscript();
        lct.LiveChatButtonID = lcb.Id;
        lct.CaseId = cs.Id;
        lct.LiveChatDeploymentID = lcd.Id;
        lct.LiveChatVisitorId = lcv.Id;
        insert lct;
        //insert products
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
        
        insert Prod2;
        cs.Product__c=Prod2.id;
        update cs;
        
        List<B2C_LiveChatBotController.ChatBotInput> cbiList = new  List<B2C_LiveChatBotController.ChatBotInput>();
        B2C_LiveChatBotController.ChatBotInput cbi = new  B2C_LiveChatBotController.ChatBotInput();
        cbi.bliveCaseId = cs.Id;
        cbi.bSubject = 'Deflected Chat';
        cbi.bDomain = 'CARE';
        cbi.bType = 'REFERAL';
        cbi.bCaseReason = 'Others';
        cbi.bCaseResolution = 'blank';
        cbi.bStatus = 'Closed';
        cbi.bDeflected = 'True';
        cbi.bProductDivision = 'Lighting';
        cbi.bBusinessGroup = 'Lamps';
        cbi.bBusinessUnit = 'Lamp Electronics';
        cbi.bMainArticleGroup = 'General Lighting Undivided';
        cbi.bArticleGroup = 'ZZ Other products General';
        cbi.bProductCountry = 'DE';
        cbi.bProductName = 'Prod2';
        
        
        cbiList.add(cbi);
        System.debug('CBI_LIST' + cbilist[0]);
        Test.startTest();
        B2C_LiveChatBotController.updateCase(cbiList);
        Test.stopTest();
        
    }
    
    //Added by Srijan Saurya to cover B2C_LiveChatBotController_GetName which is used to show Name in Bot 
    static testMethod void testChatbotControllerForGetName() {
        Account acc = new Account();
        acc.FirstName = 'Test'+System.now();
        acc.LastName =  'Test'+System.now();
        insert acc;
        
        Case cs = new Case(); 
        cs.Subject = 'Deflected Chat';
        cs.AccountId = acc.Id;
        cs.Origin = 'Phone';
        cs.Status = 'New';
        insert cs;
        
            
        List<B2C_LiveChatBotController_GetName.ChatBotInput> cbiLName = new  List<B2C_LiveChatBotController_GetName.ChatBotInput>();
        B2C_LiveChatBotController_GetName.ChatBotInput cbi = new  B2C_LiveChatBotController_GetName.ChatBotInput();
        cbi.bliveCaseId = cs.Id;
        cbiLName.add(cbi);
        Test.startTest();
        B2C_LiveChatBotController_GetName.GetFirstName(cbiLName); 
        Test.stopTest();
    }
}