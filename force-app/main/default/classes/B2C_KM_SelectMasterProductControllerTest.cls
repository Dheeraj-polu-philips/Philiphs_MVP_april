@isTest(seeAlldata=false)
public class B2C_KM_SelectMasterProductControllerTest{
    
 @testSetup
static void setupTestData() {

    B2C_KM_UpdateOwnerControllerBatch.kmc = true;
    B2C_KM_MassOperationController.bypassTriggerValidation = true;
    B2C_CheckRecursive.StopTrigger = false;

    
        Test.loadData(Master_Product__c.sObjectType, 'MasterProductData');

    Knowledge_Article__kav testArticle = new Knowledge_Article__kav();
    testArticle.Title = 'Test Article';
    testArticle.Owner__c = UserInfo.getUserId();
    testArticle.Article_category__c = 'ola';
    testArticle.UrlName = 'Testing-Article';
    testArticle.All_CTN_Information__c = 'HD4462/28, HD4463/00';
    insert testArticle;

    B2C_KM_Request_Intake__c RI = new B2C_KM_Request_Intake__c();
    RI.Title_of_Content__c = 'test RI';
    RI.Assigned_Products__c = 'HD4462/28, HD4463/00';
    insert RI;

    // (Optional but good practice) Reset flags
    B2C_KM_UpdateOwnerControllerBatch.kmc = false;
    B2C_KM_MassOperationController.bypassTriggerValidation = false;
    B2C_CheckRecursive.StopTrigger = true;
}

    public static testMethod void testPageLoad() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);
        Test.startTest();
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.stopTest(); 
    }
    
    public static testMethod void SearchBlank() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c='HD4462/28';
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=null;
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.datename=null;
        controller.CTN='';
        controller.UpdateProdCounterMigratedArticles();
        controller.searchMasterProducts();
        List<Apexpages.Message> errorMessages = ApexPages.getMessages();
        checkBlankValidation(errorMessages );
        Test.stopTest(); 
        
    }
    
    public static testMethod void Searchapostrophe() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c='HD4462/28';
        testArticle.Assigned_Products_Count__c=0;
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id); 
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='\'';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.searchMasterProducts();
        List<Apexpages.Message> errorMessages = ApexPages.getMessages();
        checkApstropheValidation(errorMessages); 
        Test.stopTest(); 
    }
    
    public static testMethod void SearchCTN() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c='HD4462/28';
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id); 
        System.currentPageReference().getParameters().put('intake', 'false');       
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='RI2510/12';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        //controller.datename=Date.newInstance(2007, 1, 1);
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.searchMasterProducts();
        controller.magCode='\'';
        controller.searchMasterProducts();
        List<Apexpages.Message> apostropheerrorMessages = ApexPages.getMessages();
        checkApstropheValidation(apostropheerrorMessages);
        controller.CTN='';
        controller.magCode='';
        controller.datename=null;
        controller.CTN='';
        controller.searchMasterProducts();   
        List<Apexpages.Message> BlankerrorMessages = ApexPages.getMessages();
        checkBlankValidation(BlankerrorMessages);
        Test.stopTest();
    } 
    
    public static testMethod void searchNoResult() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);   
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='test';
        controller.agCode='343';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        
        List<Master_Product__c> masterProductList = [select Id, OwnerId, IsDeleted, Name, CurrencyIsoCode, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                                    LastViewedDate, LastReferencedDate, Article_Group_Code__c, Article_Group_Name__c, Assigned_Article_Count__c, B2C_12NC__c, 
                                                    Business_Group_Code__c, Business_Group_Name__c, Business_Unit_Code__c, Business_Unit_Name__c, CRDate__c, ExtendedWarranty__c, GrantGroup__c,
                                                    Image_URL__c, Image__c, Image_thumbnail__c, IsMedicalDevice__c, LastModifiedPFS__c, Leaflet__c, Main_Article_Group_Code__c, 
                                                    Main_Article_Group_Name__c, Manual__c, MarketingStatus__c, PackedAccessories__c, ProductDescriptorCode__c, ProductDescriptor__c, ProductIdPFS__c,
                                                    ProductId__c, Product_Division_Code__c, Product_Division_Name__c, Product_Name__c, QuickStartGuide__c, Select_Articles__c, SerialNumberFormat__c,
                                                    SerialNumberMandatory__c, SerialNumberlocation__c, Type__c, BP_EAN_Number__c, WC_Claimable__c, WC_Product_Group__c, WC_Product_Hierarchy__c, 
                                                    WC_International_Article_Number_EAN_UPC__c, WC_Material_Number__c, WC_Model_Number__c, Reporting_Organization__c, WC_Prod_Hier_Lookup__c, 
                                                    WC_Latest_SAP_Product_Reference__c from Master_Product__c ];
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.searchMasterProducts();
        List<Apexpages.Message> errorMessages = ApexPages.getMessages();
        checkNoSearchResultValidation(errorMessages);
        controller.CTN='';
        controller.magName='';
        controller.magCode='E34';
        controller.agCode='';
        controller.ProdName='';
        //controller.datename=Date.newInstance(2007, 1, 1);
        controller.searchMasterProducts();
        List<Apexpages.Message> LargeResulterrorMessages = ApexPages.getMessages();
        //checkLargeSearchResultValidation(LargeResulterrorMessages );
        Test.stopTest(); 
    }
    
    public static testMethod void searchMAGName() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);  
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='Indian';
        controller.agCode='India JMG';
        controller.magCode='E13';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.searchMasterProducts();
        controller.CTN='HD4463/00';
        controller.magName='Indian';
        controller.agCode='3206';
        controller.magCode='E13';
        controller.searchMasterProducts();
        controller.CTN='';
        controller.magName='';
        controller.agCode='3206';
        controller.magCode='';
        controller.searchMasterProducts();
        controller.CTN='';
        controller.magName='';
        controller.agCode='';
        controller.magCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        controller.datename=null;
        controller.CTN='';
        controller.searchMasterProducts();
        List<Apexpages.Message> errorMessages = ApexPages.getMessages();
        
        checkBlankValidation(errorMessages);
        Test.stopTest(); 
    }
    
    public static testMethod void searchProdName() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);  
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='Indian';
        controller.agCode='India JMG';
        controller.magCode='E13';
        controller.ProdName='Test Prod';
        controller.datename=Date.newInstance(2007, 1, 1);
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.searchMasterProducts();
        controller.CTN='HD4463/00';
        controller.magName='Indian';
        controller.agCode='3206';
        controller.magCode='E13';
        controller.searchMasterProducts();
        controller.CTN='';
        controller.magName='';
        controller.agCode='3206';
        controller.magCode='';
        controller.searchMasterProducts();
        controller.CTN='';
        controller.magName='';
        controller.agCode='';
        controller.magCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        controller.datename=null;
        controller.CTN='';
        controller.searchMasterProducts();
        List<Apexpages.Message> errorMessages = ApexPages.getMessages();
        
        checkBlankValidation(errorMessages);
        Test.stopTest(); 
    }
    
    public static testMethod void SelelctAll() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c='HD4462/28';
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);
        System.currentPageReference().getParameters().put('intake', 'false');
        System.currentPageReference().getParameters().put('checktoggle', 'true');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='E34';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.searchMasterProducts();
        System.currentPageReference().getParameters().put('checktoggle', 'false');
        controller.searchMasterProducts();
        Test.stopTest(); 
    }
    
    Public static void checkBlankValidation(List<Apexpages.Message> errorMessages ) {
        boolean IserrorMessage = false;
        for(Apexpages.Message msgloopvar:errorMessages)    {
            if (msgloopvar.getSummary().contains(Label.B2C_KM_blankValidation) &&  msgloopvar.getSeverity() == ApexPages.Severity.Warning) IserrorMessage = true;
        }
        system.assert(IserrorMessage,'Blank Validation Failed check Severity or Summary of the Message');
    }
    
    Public static void checkApstropheValidation(List<Apexpages.Message> errorMessages ) {
        boolean IserrorMessage = false;
        for(Apexpages.Message msgloopvar:errorMessages)    {
            if (msgloopvar.getSummary().contains(Label.B2C_KM_apostropheWarning) &&  msgloopvar.getSeverity() == ApexPages.Severity.Warning ) IserrorMessage = true;
        }
        system.assert(IserrorMessage,'Apostrophe Validation Failed check Severity or Summary of the Message');
    }
    Public static void checkNoSearchResultValidation(List<Apexpages.Message> errorMessages ) {
        boolean IserrorMessage = false;
        for(Apexpages.Message msgloopvar:errorMessages)    {
            if (msgloopvar.getSummary().contains(Label.B2C_KM_noSearchResult) &&  msgloopvar.getSeverity() == ApexPages.Severity.INFO) IserrorMessage = true;
        }
        system.assert(IserrorMessage,'No Search Result  Validation Failed check Severity or Summary of the Message');
    }
    Public static void checkLargeSearchResultValidation(List<Apexpages.Message> errorMessages ) {
        boolean IslargeSearchErrorMessage = false;
        for(Apexpages.Message msgloopvar:errorMessages)    {
            if (msgloopvar.getSummary().contains(Label.B2C_KM_largeSearchResultWarning) &&  msgloopvar.getSeverity() == ApexPages.Severity.Warning) IslargeSearchErrorMessage = true;
        }
        system.assert(IslargeSearchErrorMessage ,'Large Search Result  Validation Failed check Severity or Summary of the Message');
    }
    
    
    public static testMethod void removeall() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c='HD4462/28';
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);   
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.removeAllCtns();
        System.currentPageReference().getParameters().put('checktoggle', 'true');
        controller.searchMasterProducts();
        controller.Close();
        controller.setValueNA();
        controller.removeSelectedCtns();
        controller.toggleMode();
        Test.stopTest(); 
    }
    
    
    public static testMethod void removeallerror() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c= null;
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id); 
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.removeAllCtns();
        Test.stopTest(); 
        System.assert(controller.ChosenArticle.id!=null,'There are no CTNs already assigned to this Article to be removed');
        
    }
    
    
    
    public static testMethod void addselected() {
        
        List<Master_Product__c> masterProductList = [select Id, OwnerId, IsDeleted, Name, CurrencyIsoCode, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                                    LastViewedDate, LastReferencedDate, Article_Group_Code__c, Article_Group_Name__c, Assigned_Article_Count__c, B2C_12NC__c, 
                                                    Business_Group_Code__c, Business_Group_Name__c, Business_Unit_Code__c, Business_Unit_Name__c, CRDate__c, ExtendedWarranty__c, GrantGroup__c,
                                                    Image_URL__c, Image__c, Image_thumbnail__c, IsMedicalDevice__c, LastModifiedPFS__c, Leaflet__c, Main_Article_Group_Code__c, 
                                                    Main_Article_Group_Name__c, Manual__c, MarketingStatus__c, PackedAccessories__c, ProductDescriptorCode__c, ProductDescriptor__c, ProductIdPFS__c,
                                                    ProductId__c, Product_Division_Code__c, Product_Division_Name__c, Product_Name__c, QuickStartGuide__c, Select_Articles__c, SerialNumberFormat__c,
                                                    SerialNumberMandatory__c, SerialNumberlocation__c, Type__c, BP_EAN_Number__c, WC_Claimable__c, WC_Product_Group__c, WC_Product_Hierarchy__c, 
                                                    WC_International_Article_Number_EAN_UPC__c, WC_Material_Number__c, WC_Model_Number__c, Reporting_Organization__c, WC_Prod_Hier_Lookup__c, 
                                                    WC_Latest_SAP_Product_Reference__c from Master_Product__c ];
        list<B2C_KM_MasterProductWrapper> wrapper= new list<B2C_KM_MasterProductWrapper>();
        for(Integer i =0; i<12 ;i++){
            Master_Product__c mp = masterProductList.get(i);
            mp.Business_Unit_Code__c = '123';
            B2C_KM_MasterProductWrapper wrap= new B2C_KM_MasterProductWrapper(mp);
            wrap.isSelected = true;
            wrapper.add(wrap);
        }
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title,Business_Unit_Code__c,Business_Group_Code__c from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c='';
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);   
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        controller.UpdateProdCounterMigratedArticles();
        controller.masterProductWrapperList=wrapper;
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.addSelectedProducts();
        Test.stopTest(); 
    }
    
    
    
    public static testMethod void updateProdCounter() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c='HD4462/28';
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);  
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        Test.stopTest(); 
    }
    public static testMethod void showAvailable() {
        
        List<Master_Product__c> masterProductList = [select Id, OwnerId, IsDeleted, Name, CurrencyIsoCode, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                                    LastViewedDate, LastReferencedDate, Article_Group_Code__c, Article_Group_Name__c, Assigned_Article_Count__c, B2C_12NC__c, 
                                                    Business_Group_Code__c, Business_Group_Name__c, Business_Unit_Code__c, Business_Unit_Name__c, CRDate__c, ExtendedWarranty__c, GrantGroup__c,
                                                    Image_URL__c, Image__c, Image_thumbnail__c, IsMedicalDevice__c, LastModifiedPFS__c, Leaflet__c, Main_Article_Group_Code__c, 
                                                    Main_Article_Group_Name__c, Manual__c, MarketingStatus__c, PackedAccessories__c, ProductDescriptorCode__c, ProductDescriptor__c, ProductIdPFS__c,
                                                    ProductId__c, Product_Division_Code__c, Product_Division_Name__c, Product_Name__c, QuickStartGuide__c, Select_Articles__c, SerialNumberFormat__c,
                                                    SerialNumberMandatory__c, SerialNumberlocation__c, Type__c, BP_EAN_Number__c, WC_Claimable__c, WC_Product_Group__c, WC_Product_Hierarchy__c, 
                                                    WC_International_Article_Number_EAN_UPC__c, WC_Material_Number__c, WC_Model_Number__c, Reporting_Organization__c, WC_Prod_Hier_Lookup__c, 
                                                    WC_Latest_SAP_Product_Reference__c from Master_Product__c ];
        list<B2C_KM_MasterProductWrapper> wrapper= new list<B2C_KM_MasterProductWrapper>();
        for(Integer i =0; i<12 ;i++){
            Master_Product__c mp = masterProductList.get(i);
            mp.Business_Unit_Code__c = '123';
            B2C_KM_MasterProductWrapper wrap= new B2C_KM_MasterProductWrapper(mp);
            wrap.isSelected = true;
            wrapper.add(wrap);
        }
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title,Business_Unit_Code__c,Business_Group_Code__c from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c='';
        testArticle.Controlled_Content_Ref_No__c ='123';
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);   
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        controller.masterProductWrapperList=wrapper;
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.addSelectedProducts();
        controller.manageMasterProducts();
        controller.CTN = 'HD';
        controller.searchAssignedMasterProducts();
        if(!controller.manageProductWrapperList.isEmpty()){
            controller.manageProductWrapperList[0].isSelected = true;
            controller.removeSelectedCtns();
        }
        Test.stopTest(); 
    }
    
    
    public static testMethod void showAvailableMAG() {
        
        List<Master_Product__c> masterProductList = [select Id, OwnerId, IsDeleted, Name, CurrencyIsoCode, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                                    LastViewedDate, LastReferencedDate, Article_Group_Code__c, Article_Group_Name__c, Assigned_Article_Count__c, B2C_12NC__c, 
                                                    Business_Group_Code__c, Business_Group_Name__c, Business_Unit_Code__c, Business_Unit_Name__c, CRDate__c, ExtendedWarranty__c, GrantGroup__c,
                                                    Image_URL__c, Image__c, Image_thumbnail__c, IsMedicalDevice__c, LastModifiedPFS__c, Leaflet__c, Main_Article_Group_Code__c, 
                                                    Main_Article_Group_Name__c, Manual__c, MarketingStatus__c, PackedAccessories__c, ProductDescriptorCode__c, ProductDescriptor__c, ProductIdPFS__c,
                                                    ProductId__c, Product_Division_Code__c, Product_Division_Name__c, Product_Name__c, QuickStartGuide__c, Select_Articles__c, SerialNumberFormat__c,
                                                    SerialNumberMandatory__c, SerialNumberlocation__c, Type__c, BP_EAN_Number__c, WC_Claimable__c, WC_Product_Group__c, WC_Product_Hierarchy__c, 
                                                    WC_International_Article_Number_EAN_UPC__c, WC_Material_Number__c, WC_Model_Number__c, Reporting_Organization__c, WC_Prod_Hier_Lookup__c, 
                                                    WC_Latest_SAP_Product_Reference__c from Master_Product__c ];
        list<B2C_KM_MasterProductWrapper> wrapper= new list<B2C_KM_MasterProductWrapper>();
        for(Integer i =0; i<12 ;i++){
            Master_Product__c mp = masterProductList.get(i);
            mp.Business_Unit_Code__c = '123';
            B2C_KM_MasterProductWrapper wrap= new B2C_KM_MasterProductWrapper(mp);
            wrap.isSelected = true;
            wrapper.add(wrap);
        }
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion  testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title,Business_Unit_Code__c,Business_Group_Code__c from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c='';
        testArticle.Controlled_Content_Ref_No__c ='123';
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);    
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        controller.masterProductWrapperList=wrapper;
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.addSelectedProducts();
        controller.manageMasterProducts();
        controller.agCode = '3206';
        controller.magCode= 'E13';
        controller.magName='Indian';
        controller.ProdName='Steam';
        controller.searchAssignedMasterProducts();
        if(!controller.manageProductWrapperList.isEmpty()){
            controller.manageProductWrapperList[0].isSelected = true;
            controller.removeSelectedCtns();
        }
        Test.stopTest(); 
    }
    
    // Cover Intake Form
    public static testMethod void SearchBlankIntake() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        B2C_KM_Request_Intake__c RI = [SELECT Id, Name, Assigned_Products__c FROM B2C_KM_Request_Intake__c LIMIT 1];
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, RI.id);
        System.currentPageReference().getParameters().put('intake', 'true');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=null;
        System.assert(controller.chosenIntake.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.datename=null;
        controller.CTN='';
        controller.UpdateProdCounterMigratedArticles();
        controller.searchMasterProducts();
        List<Apexpages.Message> errorMessages = ApexPages.getMessages();
        checkBlankValidation(errorMessages );
        Test.stopTest(); 
        
    }
    
    public static testMethod void SearchCTNRI() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        B2C_KM_Request_Intake__c RI = [SELECT Id, Name, Assigned_Products__c FROM B2C_KM_Request_Intake__c LIMIT 1];
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, RI.id);
        System.currentPageReference().getParameters().put('intake', 'true');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=null;
        System.assert(controller.chosenIntake.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.searchMasterProducts();
        controller.magCode='\'';
        controller.searchMasterProducts();
        List<Apexpages.Message> apostropheerrorMessages = ApexPages.getMessages();
        checkApstropheValidation(apostropheerrorMessages);
        controller.CTN='';
        controller.magCode='';
        controller.datename=null;
        controller.CTN='';
        controller.searchMasterProducts();   
        List<Apexpages.Message> BlankerrorMessages = ApexPages.getMessages();
        checkBlankValidation(BlankerrorMessages);
        Test.stopTest();
    }
    
    public static testMethod void removeallRI() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        B2C_KM_Request_Intake__c RI = [SELECT Id, Name, Assigned_Products__c FROM B2C_KM_Request_Intake__c LIMIT 1];
        RI.Assigned_Products__c='HD4462/28';
        RI.Assigned_Products_Count__c=0;
        Update RI;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, RI.id);
        System.currentPageReference().getParameters().put('intake', 'true');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();
        List<Master_Product__c> masterProductList = [select Id, OwnerId, IsDeleted, Name, CurrencyIsoCode, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                                    LastViewedDate, LastReferencedDate, Article_Group_Code__c, Article_Group_Name__c, Assigned_Article_Count__c, B2C_12NC__c, 
                                                    Business_Group_Code__c, Business_Group_Name__c, Business_Unit_Code__c, Business_Unit_Name__c, CRDate__c, ExtendedWarranty__c, GrantGroup__c,
                                                    Image_URL__c, Image__c, Image_thumbnail__c, IsMedicalDevice__c, LastModifiedPFS__c, Leaflet__c, Main_Article_Group_Code__c, 
                                                    Main_Article_Group_Name__c, Manual__c, MarketingStatus__c, PackedAccessories__c, ProductDescriptorCode__c, ProductDescriptor__c, ProductIdPFS__c,
                                                    ProductId__c, Product_Division_Code__c, Product_Division_Name__c, Product_Name__c, QuickStartGuide__c, Select_Articles__c, SerialNumberFormat__c,
                                                    SerialNumberMandatory__c, SerialNumberlocation__c, Type__c, BP_EAN_Number__c, WC_Claimable__c, WC_Product_Group__c, WC_Product_Hierarchy__c, 
                                                    WC_International_Article_Number_EAN_UPC__c, WC_Material_Number__c, WC_Model_Number__c, Reporting_Organization__c, WC_Prod_Hier_Lookup__c, 
                                                    WC_Latest_SAP_Product_Reference__c from Master_Product__c ];
        
        // upsert masterProductList;
        System.debug('>>masterProductList >> ' + masterProductList.Size());
        list<B2C_KM_MasterProductWrapper> wrapper= new list<B2C_KM_MasterProductWrapper>();
        for(Integer i =0; i<201 ;i++){
            Master_Product__c mp = masterProductList.get(i);
            mp.Business_Unit_Code__c = '123';
            B2C_KM_MasterProductWrapper wrap= new B2C_KM_MasterProductWrapper(mp);
            wrap.isSelected = true;
            wrapper.add(wrap);
        }
        System.debug('wrapper size >> ' + wrapper.Size());
        
        
        // B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();   
        // controller.B2C_KM_MasterProductWrapper wrapperNew = new controller.B2C_KM_MasterProductWrapper();
        // wrapperNew = wrapper;
        controller.manageProductWrapperList = new List<B2C_KM_MasterProductWrapper>{};
        controller.CTN='HD4462/28, HD4463/00';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        // controller.datename=Date.newInstance(2007, 1, 1);
        controller.masterProductWrapperList = wrapper;
        System.assert(controller.ChosenIntake.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.removeAllCtns();
        System.currentPageReference().getParameters().put('checktoggle', 'true');
        controller.searchMasterProducts();
        controller.Close();
        controller.setValueNA();
        controller.removeSelectedCtns();
        controller.toggleMode();
        Test.stopTest(); 
    }
    
    public static testMethod void CtnNA() {
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        B2C_KM_Request_Intake__c RI = [SELECT Id, Name, Assigned_Products__c FROM B2C_KM_Request_Intake__c LIMIT 1];
        RI.Assigned_Products__c='N/A';
        RI.Assigned_Products_Count__c=1;
        Update RI;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, RI.id);
        System.currentPageReference().getParameters().put('intake', 'true');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        System.assert(controller.ChosenIntake.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.UpdateProdCounterMigratedArticles();
        controller.removeAllCtns();
        System.currentPageReference().getParameters().put('checktoggle', 'true');
        controller.searchMasterProducts();
        controller.Close();
        controller.setValueNA();
        controller.removeSelectedCtns();
        controller.toggleMode();
        Test.stopTest(); 
    }
    
    public static testMethod void addselectedRI() {
        
        List<Master_Product__c> masterProductList = [select Id, OwnerId, IsDeleted, Name, CurrencyIsoCode, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                                    LastViewedDate, LastReferencedDate, Article_Group_Code__c, Article_Group_Name__c, Assigned_Article_Count__c, B2C_12NC__c, 
                                                    Business_Group_Code__c, Business_Group_Name__c, Business_Unit_Code__c, Business_Unit_Name__c, CRDate__c, ExtendedWarranty__c, GrantGroup__c,
                                                    Image_URL__c, Image__c, Image_thumbnail__c, IsMedicalDevice__c, LastModifiedPFS__c, Leaflet__c, Main_Article_Group_Code__c, 
                                                    Main_Article_Group_Name__c, Manual__c, MarketingStatus__c, PackedAccessories__c, ProductDescriptorCode__c, ProductDescriptor__c, ProductIdPFS__c,
                                                    ProductId__c, Product_Division_Code__c, Product_Division_Name__c, Product_Name__c, QuickStartGuide__c, Select_Articles__c, SerialNumberFormat__c,
                                                    SerialNumberMandatory__c, SerialNumberlocation__c, Type__c, BP_EAN_Number__c, WC_Claimable__c, WC_Product_Group__c, WC_Product_Hierarchy__c, 
                                                    WC_International_Article_Number_EAN_UPC__c, WC_Material_Number__c, WC_Model_Number__c, Reporting_Organization__c, WC_Prod_Hier_Lookup__c, 
                                                    WC_Latest_SAP_Product_Reference__c from Master_Product__c ];
        list<B2C_KM_MasterProductWrapper> wrapper= new list<B2C_KM_MasterProductWrapper>();
        for(Integer i =0; i<12 ;i++){
            Master_Product__c mp = masterProductList.get(i);
            mp.Business_Unit_Code__c = '123';
            B2C_KM_MasterProductWrapper wrap= new B2C_KM_MasterProductWrapper(mp);
            wrap.isSelected = true;
            wrapper.add(wrap);
        }
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        B2C_KM_Request_Intake__c RI = [SELECT Id, Name, Assigned_Products__c FROM B2C_KM_Request_Intake__c LIMIT 1];
        RI.Assigned_Products__c='';
        RI.Assigned_Products_Count__c=2;
        RI.B2C_KM_Controlled_Content_Ref_No__c ='1234';
        Update RI;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, RI.id);
        System.currentPageReference().getParameters().put('intake', 'true');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='HD4463/00';
        controller.magName='12';
        controller.magCode='123';
        controller.agCode='1234';
        controller.ProdName='12345';
        controller.datename=Date.newInstance(2007, 1, 1);
        controller.UpdateProdCounterMigratedArticles();
        controller.masterProductWrapperList=wrapper;
        System.assert(controller.ChosenIntake.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.addSelectedProducts();
        Test.stopTest(); 
    }
    
    public static testMethod void addselectedRI1() {
        List<Master_Product__c> masterProductList = [select Id, OwnerId, IsDeleted, Name, CurrencyIsoCode, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                                    LastViewedDate, LastReferencedDate, Article_Group_Code__c, Article_Group_Name__c, Assigned_Article_Count__c, B2C_12NC__c, 
                                                    Business_Group_Code__c, Business_Group_Name__c, Business_Unit_Code__c, Business_Unit_Name__c, CRDate__c, ExtendedWarranty__c, GrantGroup__c,
                                                    Image_URL__c, Image__c, Image_thumbnail__c, IsMedicalDevice__c, LastModifiedPFS__c, Leaflet__c, Main_Article_Group_Code__c, 
                                                    Main_Article_Group_Name__c, Manual__c, MarketingStatus__c, PackedAccessories__c, ProductDescriptorCode__c, ProductDescriptor__c, ProductIdPFS__c,
                                                    ProductId__c, Product_Division_Code__c, Product_Division_Name__c, Product_Name__c, QuickStartGuide__c, Select_Articles__c, SerialNumberFormat__c,
                                                    SerialNumberMandatory__c, SerialNumberlocation__c, Type__c, BP_EAN_Number__c, WC_Claimable__c, WC_Product_Group__c, WC_Product_Hierarchy__c, 
                                                    WC_International_Article_Number_EAN_UPC__c, WC_Material_Number__c, WC_Model_Number__c, Reporting_Organization__c, WC_Prod_Hier_Lookup__c, 
                                                    WC_Latest_SAP_Product_Reference__c from Master_Product__c ];
       
        list<B2C_KM_MasterProductWrapper> wrapper= new list<B2C_KM_MasterProductWrapper>();
        for(Integer i =0; i<12 ;i++){
            Master_Product__c mp = masterProductList.get(i);
            mp.Business_Unit_Code__c = '123';
            B2C_KM_MasterProductWrapper wrap= new B2C_KM_MasterProductWrapper(mp);
            wrap.isSelected = true;
            wrapper.add(wrap);
        }
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        B2C_KM_Request_Intake__c RI = [SELECT Id, Name, Assigned_Products__c FROM B2C_KM_Request_Intake__c LIMIT 1];
        RI.Assigned_Products__c='';
        RI.Assigned_Products_Count__c=0;
        Update RI;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, RI.id);
        System.currentPageReference().getParameters().put('intake', 'true');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.CTN='';
        controller.magName='';
        controller.magCode='';
        controller.agCode='';
        controller.ProdName='';
        controller.datename=Date.newInstance(2007, 1, 1);
        controller.UpdateProdCounterMigratedArticles();
        controller.masterProductWrapperList=wrapper;
        System.assert(controller.ChosenIntake.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.addSelectedProducts();
        Test.stopTest(); 
    }
    
    public static testMethod void removeSelectedCtns() {
        List<Master_Product__c> masterProductList = [select Id, OwnerId, IsDeleted, Name, CurrencyIsoCode, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                                    LastViewedDate, LastReferencedDate, Article_Group_Code__c, Article_Group_Name__c, Assigned_Article_Count__c, B2C_12NC__c, 
                                                    Business_Group_Code__c, Business_Group_Name__c, Business_Unit_Code__c, Business_Unit_Name__c, CRDate__c, ExtendedWarranty__c, GrantGroup__c,
                                                    Image_URL__c, Image__c, Image_thumbnail__c, IsMedicalDevice__c, LastModifiedPFS__c, Leaflet__c, Main_Article_Group_Code__c, 
                                                    Main_Article_Group_Name__c, Manual__c, MarketingStatus__c, PackedAccessories__c, ProductDescriptorCode__c, ProductDescriptor__c, ProductIdPFS__c,
                                                    ProductId__c, Product_Division_Code__c, Product_Division_Name__c, Product_Name__c, QuickStartGuide__c, Select_Articles__c, SerialNumberFormat__c,
                                                    SerialNumberMandatory__c, SerialNumberlocation__c, Type__c, BP_EAN_Number__c, WC_Claimable__c, WC_Product_Group__c, WC_Product_Hierarchy__c, 
                                                    WC_International_Article_Number_EAN_UPC__c, WC_Material_Number__c, WC_Model_Number__c, Reporting_Organization__c, WC_Prod_Hier_Lookup__c, 
                                                    WC_Latest_SAP_Product_Reference__c from Master_Product__c ];
        
        list<B2C_KM_MasterProductWrapper> wrapper= new list<B2C_KM_MasterProductWrapper>();
        System.debug(wrapper);
        for(Integer i =0; i<12 ;i++){
            Master_Product__c mp = masterProductList.get(i);
            mp.Business_Unit_Code__c = '123';
            B2C_KM_MasterProductWrapper wrap= new B2C_KM_MasterProductWrapper(mp);
            wrap.isSelected = true;
            wrapper.add(wrap);
        }
        
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        Knowledgearticleversion testKnowledeArticleVersionArticle=[select id,title,knowledgearticleID,Publishstatus  from knowledgearticleversion where PublishStatus='Draft' and Language='en_US' ];
        Knowledge_Article__kav testArticle=[select id,title,Business_Unit_Code__c,Business_Group_Code__c from Knowledge_Article__kav where publishStatus='Draft' and Language='en_US'];
        testArticle.All_CTN_Information__c='HD4462/28, HD4463/00';
        testArticle.Controlled_Content_Ref_No__c ='123';
        Update testArticle;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, testKnowledeArticleVersionArticle.id);   
        System.currentPageReference().getParameters().put('intake', 'false');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.manageProductWrapperList=wrapper;
        System.assert(controller.ChosenArticle.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        // controller.CTN = 'HD4462/28';
        controller.manageMasterProducts();
        if(!controller.manageProductWrapperList.isEmpty()){
            controller.manageProductWrapperList[0].isSelected = true;
            controller.removeSelectedCtns();
        }
        Test.stopTest(); 
    }
    
    public static testMethod void removeSelectedCtnsRI() {
        List<Master_Product__c> masterProductList = [select Id, OwnerId, IsDeleted, Name, CurrencyIsoCode, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                                    LastViewedDate, LastReferencedDate, Article_Group_Code__c, Article_Group_Name__c, Assigned_Article_Count__c, B2C_12NC__c, 
                                                    Business_Group_Code__c, Business_Group_Name__c, Business_Unit_Code__c, Business_Unit_Name__c, CRDate__c, ExtendedWarranty__c, GrantGroup__c,
                                                    Image_URL__c, Image__c, Image_thumbnail__c, IsMedicalDevice__c, LastModifiedPFS__c, Leaflet__c, Main_Article_Group_Code__c, 
                                                    Main_Article_Group_Name__c, Manual__c, MarketingStatus__c, PackedAccessories__c, ProductDescriptorCode__c, ProductDescriptor__c, ProductIdPFS__c,
                                                    ProductId__c, Product_Division_Code__c, Product_Division_Name__c, Product_Name__c, QuickStartGuide__c, Select_Articles__c, SerialNumberFormat__c,
                                                    SerialNumberMandatory__c, SerialNumberlocation__c, Type__c, BP_EAN_Number__c, WC_Claimable__c, WC_Product_Group__c, WC_Product_Hierarchy__c, 
                                                    WC_International_Article_Number_EAN_UPC__c, WC_Material_Number__c, WC_Model_Number__c, Reporting_Organization__c, WC_Prod_Hier_Lookup__c, 
                                                    WC_Latest_SAP_Product_Reference__c from Master_Product__c ];
        
        list<B2C_KM_MasterProductWrapper> wrapper= new list<B2C_KM_MasterProductWrapper>();
        System.debug(wrapper);
        for(Integer i =0; i<12 ;i++){
            Master_Product__c mp = masterProductList.get(i);
            mp.Business_Unit_Code__c = '123';
            B2C_KM_MasterProductWrapper wrap= new B2C_KM_MasterProductWrapper(mp);
            wrap.isSelected = true;
            wrapper.add(wrap);
        }
        
        PageReference pageRef = Page.B2C_KM_Search_Products;
        Test.setCurrentPage(pageRef);
        B2C_KM_Request_Intake__c RI = [SELECT Id, Name, Assigned_Products__c FROM B2C_KM_Request_Intake__c LIMIT 1];
        RI.Assigned_Products__c='HD4462/28, HD4463/00';
        Update RI;
        System.currentPageReference().getParameters().put(Label.B2C_KM_ProdSearch_Id, RI.id);
        System.currentPageReference().getParameters().put('intake', 'true');
        B2C_KM_SelectMasterProductController controller = new B2C_KM_SelectMasterProductController();        
        controller.manageProductWrapperList=wrapper;
        System.assert(controller.ChosenIntake.id!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        Test.startTest();
        controller.manageMasterProducts();
        if(!controller.manageProductWrapperList.isEmpty()){
            controller.manageProductWrapperList[0].isSelected = true;
            controller.removeSelectedCtns();
        }
        Test.stopTest(); 
    }
    
    
}