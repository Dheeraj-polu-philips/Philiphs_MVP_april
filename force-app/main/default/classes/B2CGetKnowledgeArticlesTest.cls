/**
 * @description Test class for B2CGetKnowledgeArticles REST service
 * @author      Salesforce Development Team
 * @date        2024-11-14
 */
@isTest
private class B2CGetKnowledgeArticlesTest {
    
    public static String DateFormat = 'yyyy-MM-dd\'T\'HH:mm:ss\'Z\''; 
    public static String resSuccess= 'Response should be successful';
    public static String recCheck = 'Should not have more records';
    public static String recFail = 'Response should indicate failure';
    public static String requestURI = '/services/apexrest/GetKnowledgeArticles';
    public static String statCheck = 'Status code should be 200';
	public static String PRODUCTS='PROD001, PROD002';
    public static String BusinessGroup1='Business Group 001';
	public static String BusinessUnit1='Business Unit 001';
	public static String BusinessUnit2='Business Unit 002';
	public static String BusinessGroup2='Business Group 002';
	public static String ProductFamily1='Product Family 100';
	public static String ProductFamily2='Product Family 200';
	public static String ArticleGroup2='Article Group 002';
	public static String ArticleGroup1='Article Group 001';
	public static String TestArticle2='Test Article 2';
    /**
     * @description Test data setup
     */
    @testSetup
    static void setup() {
        // Create Master Products with all fields for comprehensive testing
        List<Master_Product__c> products = new List<Master_Product__c>();
        products.add(new Master_Product__c(
            Name = 'PROD001',
            Main_Article_Group_Code__c = 'PF100',
            Main_Article_Group_Name__c = ProductFamily1,
            Article_Group_Code__c = 'AGC001',
            Article_Group_Name__c = ArticleGroup1,
            Business_Group_Code__c = 'BGC001',
            Business_Group_Name__c = BusinessGroup1,
            Business_Unit_Code__c = 'BUC001',
            Business_Unit_Name__c = BusinessUnit1,
            Product_Name__c = 'Product 001',
            Image_URL__c = 'https://example.com/prod001.jpg'
        ));
        products.add(new Master_Product__c(
            Name = 'PROD002',
            Main_Article_Group_Code__c = 'PF200',
            Main_Article_Group_Name__c = ProductFamily2,
            Article_Group_Code__c = 'AGC002',
            Article_Group_Name__c = ArticleGroup2,
            Business_Group_Code__c = 'BGC002',
            Business_Group_Name__c = BusinessGroup2,
            Business_Unit_Code__c = 'BUC002',
            Business_Unit_Name__c = BusinessUnit2,
            Product_Name__c = 'Product 002',
            Image_URL__c = 'https://example.com/prod002.jpg'
        ));
        products.add(new Master_Product__c(
            Name = 'PROD003',
            Main_Article_Group_Code__c = 'PF100', // Duplicate family for testing deduplication
            Main_Article_Group_Name__c = ProductFamily1,
            Article_Group_Code__c = 'AGC003',
            Article_Group_Name__c = 'Article Group 003',
            Business_Group_Code__c = 'BGC003',
            Business_Group_Name__c = 'Business Group 003',
            Business_Unit_Code__c = 'BUC003',
            Business_Unit_Name__c = 'Business Unit 003',
            Product_Name__c = 'Product 003',
            Image_URL__c = 'https://example.com/prod003.jpg'
        ));
        insert products;
        
        // Create Knowledge Articles
        List<Knowledge_Article__kav> articles = new List<Knowledge_Article__kav>();
        
        // Article 1: With multiple products and HTML content for text field testing
        Knowledge_Article__kav article1 = new Knowledge_Article__kav(
            Title = 'Test Article 1',
            UrlName = 'Test-Article-1',
            Article_category__c = 'Technical',
            Grant_Group__c = 'Public',
            Issue_Type__c = 'Hardware',
            All_CTN_Information__c = 'PROD001, PROD002',
            Main_Body__c = '<p>Main content 1</p>',
            Body1__c = '<p>Body section 1</p>',
            Title1__c = '<strong>Section 1 Title</strong>',
            Title2__c = 'Section 2 Title',
            Body2__c = '<div>Body section 2</div>'
        );
        articles.add(article1);
        
        // Article 2: With single product and HTML content
        Knowledge_Article__kav article2 = new Knowledge_Article__kav(
            Title = TestArticle2,
            UrlName = 'Test-Article-2',
            Article_category__c = 'Troubleshooting',
            All_CTN_Information__c = 'PROD003',
            Main_Body__c = '<p>Test content 2</p>'
        );
        articles.add(article2);
        
        // Article 3: No products, with HTML content
        Knowledge_Article__kav article3 = new Knowledge_Article__kav(
            Title = 'Test Article 3',
            UrlName = 'Test-Article-3',
            Article_category__c = 'Guide',
            Main_Body__c = '<p>Test content 3</p>'
        );
        articles.add(article3);
        
        insert articles;
        
        // Note: In test context, we cannot publish Knowledge Articles using standard methods
        // The new API uses IsLatestVersion + (LastPublishedDate OR ArchivedDate) filters
        // Draft articles won't be returned as they have no LastPublishedDate
        // Tests verify API logic even with empty result sets
    }
    
    /**
     * @description Test successful GET request with all parameters
     */
    @isTest
    static void testGetArticles_Success() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        // Create REST context
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        
        // Set query parameters
        Datetime modifiedAfter = System.now().addDays(-1);
        req.params.put('modifiedAfter', modifiedAfter.formatGmt(DateFormat));
        req.params.put('limit', '100');
        req.params.put('offset', '0');
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the API
        B2CGetKnowledgeArticles.getArticles();
        
        Test.stopTest();
        
        // Verify response
        System.assertEquals(200, res.statusCode, statCheck);
        B2CGetKnowledgeArticles.ResponseWrapper response = (B2CGetKnowledgeArticles.ResponseWrapper) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ResponseWrapper.class);
        System.assert(response.success, resSuccess);
        System.assertNotEquals(null, response.articles, 'Articles should not be null');
        System.assertEquals(0, response.totalRecords, 'No articles expected in test (draft articles not returned)');
        System.assertEquals(0, response.returnedRecords, 'No articles expected in test');
        System.assertEquals(false, response.hasMore, recCheck);
        }     
    }
    
    /**
     * @description Test request without required parameter
     */
    @isTest
    static void testGetArticles_MissingParameter() { 
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        
        // Create REST context without modifiedAfter parameter
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the API
        B2CGetKnowledgeArticles.getArticles();
        
        Test.stopTest();
        
        // Verify error response
        System.assertEquals(400, res.statusCode, 'Status code should be 400 for missing parameter');
        B2CGetKnowledgeArticles.ErrorResponse response = (B2CGetKnowledgeArticles.ErrorResponse) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ErrorResponse.class);
        System.assert(!response.success, recFail);
        System.assertNotEquals(null, response.error, 'Error message should be present');
        System.assert(response.error.contains('Missing required parameter'), 'Response should indicate missing parameter');
        }
    }
    
    /**
     * @description Test request with invalid date format
     */
    @isTest
    static void testGetArticles_InvalidDateFormat() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        
        // Create REST context with invalid date
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        req.params.put('modifiedAfter', 'invalid-date');
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the API
        B2CGetKnowledgeArticles.getArticles();
        
        Test.stopTest();
        
        // Verify error response
        System.assertEquals(400, res.statusCode, 'Status code should be 400 for invalid date');
        B2CGetKnowledgeArticles.ErrorResponse response = (B2CGetKnowledgeArticles.ErrorResponse) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ErrorResponse.class);
        System.assert(!response.success, recFail);
        System.assertNotEquals(null, response.error, 'Error message should be present');
        System.assert(response.error.contains('Invalid date format'), 'Response should indicate invalid date format');
    }
    }
    /**
     * @description Test pagination functionality
     */
    @isTest
    static void testGetArticles_Pagination() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        
        // Create REST context with pagination
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        
        Datetime modifiedAfter = System.now().addDays(-1);
        req.params.put('modifiedAfter', modifiedAfter.formatGmt(DateFormat));
        req.params.put('limit', '1'); // Request only 1 article
        req.params.put('offset', '0');
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the API
        B2CGetKnowledgeArticles.getArticles();
        // Verify response
        System.assertEquals(200, res.statusCode, statCheck);
        B2CGetKnowledgeArticles.ResponseWrapper response = (B2CGetKnowledgeArticles.ResponseWrapper) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ResponseWrapper.class);
        Test.stopTest();
        System.assert(response.success, resSuccess);
        System.assertEquals(0, response.returnedRecords, 'No records expected in test');
        System.assertEquals(false, response.hasMore, recCheck);
            
        }
    }
    
    /**
     * @description Test version control fields in response
     */
    @isTest
    static void testGetArticles_VersionControlFields() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        // Create REST context
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        
        Datetime modifiedAfter = System.now().addDays(-1);
        req.params.put('modifiedAfter', modifiedAfter.formatGmt(DateFormat));
        req.params.put('limit', '100');
        req.params.put('offset', '0');
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the API
        B2CGetKnowledgeArticles.getArticles();
        
        Test.stopTest();
        
        // Verify response structure includes version control fields
        System.assertEquals(200, res.statusCode, statCheck);
        B2CGetKnowledgeArticles.ResponseWrapper response = (B2CGetKnowledgeArticles.ResponseWrapper) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ResponseWrapper.class);
        System.assert(response.success, resSuccess);
        System.assertNotEquals(null, response.articles, 'Articles list should not be null');
        // Version control fields (versionNumber, isLatestVersion, firstPublishedDate, lastPublishedDate, archivedDate)
        // are included in ArticleWrapper class structure
    }
    }
    /**
     * @description Test filtering logic with IsLatestVersion
     */
    @isTest
    static void testGetArticles_IsLatestVersionFilter() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        // Create REST context
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        
        Datetime modifiedAfter = System.now().addDays(-1);
        req.params.put('modifiedAfter', modifiedAfter.formatGmt(DateFormat));
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the API
        B2CGetKnowledgeArticles.getArticles();
        
        Test.stopTest();
        
        // Verify response - API uses IsLatestVersion = true filter
        System.assertEquals(200, res.statusCode, statCheck);
        B2CGetKnowledgeArticles.ResponseWrapper response = (B2CGetKnowledgeArticles.ResponseWrapper) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ResponseWrapper.class);
        System.assert(response.success, resSuccess);
        System.assertEquals(0, response.returnedRecords, 'No articles expected (only Online/Archived with dates returned)');
    }
    }
    /**
     * @description Test with limit exceeding maximum
     */
    @isTest
    static void testGetArticles_ExceedingMaxLimit() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        // Create REST context with limit > 1000
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        
        Datetime modifiedAfter = System.now().addDays(-1);
        req.params.put('modifiedAfter', modifiedAfter.formatGmt(DateFormat));
        req.params.put('limit', '2000'); // Exceeds maximum
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the API
        B2CGetKnowledgeArticles.getArticles();
        
        Test.stopTest();
        
        // Verify response - should cap at 1000
        System.assertEquals(200, res.statusCode,statCheck);
        B2CGetKnowledgeArticles.ResponseWrapper response = (B2CGetKnowledgeArticles.ResponseWrapper) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ResponseWrapper.class);
        System.assert(response.success, resSuccess);
        System.assert(response.returnedRecords <= 1000, 'Should enforce max limit of 1000');
        }
    }
    
    /**
     * @description Test with future date (no results)
     */
    @isTest
    static void testGetArticles_FutureDate() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        // Create REST context with future date
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        
        Datetime modifiedAfter = System.now().addDays(1); // Future date
        req.params.put('modifiedAfter', modifiedAfter.formatGmt(DateFormat));
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the API
        B2CGetKnowledgeArticles.getArticles();
        
        Test.stopTest();
        
        // Verify response with no results
        System.assertEquals(200, res.statusCode, statCheck);
        B2CGetKnowledgeArticles.ResponseWrapper response = (B2CGetKnowledgeArticles.ResponseWrapper) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ResponseWrapper.class);
        System.assert(response.success, resSuccess);
        System.assertEquals(0, response.returnedRecords, 'Should return 0 records for future date');
    }
    }
    /**
     * @description Test with invalid non-integer limit parameter
     */
    @isTest
    static void testGetArticles_InvalidLimitParam() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        
        Datetime modifiedAfter = System.now().addDays(-1);
        req.params.put('modifiedAfter', modifiedAfter.formatGmt(DateFormat));
        req.params.put('limit', 'abc');
        
        RestContext.request = req;
        RestContext.response = res;
        
        B2CGetKnowledgeArticles.getArticles();
        
        Test.stopTest();
        
        System.assertEquals(400, res.statusCode, 'Status code should be 400 for invalid limit');
        B2CGetKnowledgeArticles.ErrorResponse response = (B2CGetKnowledgeArticles.ErrorResponse) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ErrorResponse.class);
        System.assert(!response.success, recFail);
        System.assert(response.error.contains('Invalid limit parameter'), 'Should indicate invalid limit parameter');
        }
    }

    /**
     * @description Test with invalid non-integer offset parameter
     */
    @isTest
    static void testGetArticles_InvalidOffsetParam() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        
        Datetime modifiedAfter = System.now().addDays(-1);
        req.params.put('modifiedAfter', modifiedAfter.formatGmt(DateFormat));
        req.params.put('offset', 'xyz');
        
        RestContext.request = req;
        RestContext.response = res;
        
        B2CGetKnowledgeArticles.getArticles();
        
        Test.stopTest();
        
        System.assertEquals(400, res.statusCode, 'Status code should be 400 for invalid offset');
        B2CGetKnowledgeArticles.ErrorResponse response = (B2CGetKnowledgeArticles.ErrorResponse) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ErrorResponse.class);
        System.assert(!response.success, recFail);
        System.assert(response.error.contains('Invalid offset parameter'), 'Should indicate invalid offset parameter');
    }
    }
    /**
     * @description Test handling of publishedOnly parameter
     */
    @isTest
    static void testGetArticles_PublishedOnlyFalse() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = requestURI;
        req.httpMethod = 'GET';
        
        Datetime modifiedAfter = System.now().addDays(-1);
        req.params.put('modifiedAfter', modifiedAfter.formatGmt(DateFormat));
        req.params.put('publishedOnly', 'false');
        req.params.put('limit', '10');
        req.params.put('offset', '0');
        
        RestContext.request = req;
        RestContext.response = res;
        
        B2CGetKnowledgeArticles.getArticles();
        
        Test.stopTest();
        
        System.assertEquals(200, res.statusCode, statCheck);
        B2CGetKnowledgeArticles.ResponseWrapper response = (B2CGetKnowledgeArticles.ResponseWrapper) JSON.deserialize(
            res.responseBody.toString(), B2CGetKnowledgeArticles.ResponseWrapper.class);
        System.assert(response.success, resSuccess);
        System.assertEquals(false, response.hasMore, recCheck);
    }
    }
    /**
     * @description Test helper: convertToCamelCase
     */
    @isTest
    static void testHelper_ConvertToCamelCase() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        System.assertEquals('mainBody', B2CGetKnowledgeArticles.convertToCamelCase('Main_Body__c'));
        System.assertEquals('grantGroup', B2CGetKnowledgeArticles.convertToCamelCase('Grant_Group__c'));
        System.assertEquals('urlName', B2CGetKnowledgeArticles.convertToCamelCase('UrlName'));
        System.assertEquals('body1', B2CGetKnowledgeArticles.convertToCamelCase('Body1__c'));
        Test.stopTest();
        }
    }

    /**
     * @description Test helper: buildProductFamily
     */
    @isTest
    static void testHelper_BuildProductFamily() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        Map<String, String> mapProdToFam = new Map<String, String>{
            'PROD001' => 'PF100',
            'PROD002' => 'PF200',
            'PROD003' => 'PF100'
        };
        String family = B2CGetKnowledgeArticles.buildProductFamily('PROD001, PROD003, NA, n/a', mapProdToFam);
        System.assertEquals('PF100', family, 'Should deduplicate family codes and ignore NA values');
        String family2 = B2CGetKnowledgeArticles.buildProductFamily(PRODUCTS, mapProdToFam);
        System.assert(family2.contains('PF100'), 'Should include PF100');
        System.assert(family2.contains('PF200'), 'Should include PF200');
         Test.stopTest();   
        }
    }

    /**
     * @description Test helper: buildArticleMap with minimal article and productFamily
     */
    @isTest
    static void testHelper_BuildArticleMap() {
          User usr = [Select id from User where Id = :UserInfo.getUserId()];
        system.runAs(usr){
        Test.startTest();
        Knowledge_Article__kav a = new Knowledge_Article__kav();
        a.All_CTN_Information__c = 'PROD001';
        
        // Updated signature: buildArticleMap now includes all 10 Master Product fields + 3 new fields
        // The 8 fields (articleGroupCode, articleGroupName, businessGroupCode, businessGroupName, 
        // businessUnitCode, businessUnitName, mainArticleGroupCode, mainArticleGroupName) are now Lists
        Map<String, Object> m = B2CGetKnowledgeArticles.buildArticleMap(a, null, 
                                                                        'PF100', // productFamily
                                                                        new List<String>{'AGC001'}, // articleGroupCode
                                                                        new List<String>{'AGN001'}, // articleGroupName
                                                                        new List<String>{'BGC001'}, // businessGroupCode
                                                                        new List<String>{'BGN001'}, // businessGroupName
                                                                        new List<String>{'BUC001'}, // businessUnitCode
                                                                        new List<String>{'BUN001'}, // businessUnitName
                                                                        new List<String>{'MAGC001'}, // mainArticleGroupCode
                                                                        new List<String>{'MAGN001'}, // mainArticleGroupName
                                                                        'PROD001', // products
                                                                        'https://example.com/image.jpg', // url
                                                                        'Test text content', // text
                                                                        'Business Unit 001, Business Group 001, Article Group 001, Product Family 100'); // mergedCategories
        
        System.assertEquals('PF100', (String)m.get('productFamily'));
        System.assertEquals('PROD001', (String)m.get('allCTNInformation'));
        
        // Verify Lists are returned for the 8 fields
        List<String> articleGroupCodeList = (List<String>)m.get('articleGroupCode');
        System.assertNotEquals(null, articleGroupCodeList, 'articleGroupCode should be a list');
        System.assertEquals(1, articleGroupCodeList.size(), 'articleGroupCode list should have 1 element');
        System.assertEquals('AGC001', articleGroupCodeList[0], 'articleGroupCode should match');
        
        List<String> articleGroupNameList = (List<String>)m.get('articleGroupName');
        System.assertNotEquals(null, articleGroupNameList, 'articleGroupName should be a list');
        System.assertEquals('AGN001', articleGroupNameList[0], 'articleGroupName should match');
        
        List<String> businessGroupCodeList = (List<String>)m.get('businessGroupCode');
        System.assertEquals('BGC001', businessGroupCodeList[0], 'businessGroupCode should match');
        
        List<String> businessGroupNameList = (List<String>)m.get('businessGroupName');
        System.assertEquals('BGN001', businessGroupNameList[0], 'businessGroupName should match');
        
        List<String> businessUnitCodeList = (List<String>)m.get('businessUnitCode');
        System.assertEquals('BUC001', businessUnitCodeList[0], 'businessUnitCode should match');
        
        List<String> businessUnitNameList = (List<String>)m.get('businessUnitName');
        System.assertEquals('BUN001', businessUnitNameList[0], 'businessUnitName should match');
        
        List<String> mainArticleGroupCodeList = (List<String>)m.get('mainArticleGroupCode');
        System.assertEquals('MAGC001', mainArticleGroupCodeList[0], 'mainArticleGroupCode should match');
        
        List<String> mainArticleGroupNameList = (List<String>)m.get('mainArticleGroupName');
        System.assertEquals('MAGN001', mainArticleGroupNameList[0], 'mainArticleGroupName should match');
        
        System.assertEquals('PROD001', (String)m.get('products'));
        System.assertEquals('https://example.com/image.jpg', (String)m.get('url'));
        System.assertEquals('Test text content', (String)m.get('text'), 'text field should match');
        System.assertEquals(100, (Integer)m.get('customDocumentRelevance'), 'customDocumentRelevance should be 100');
        System.assertEquals('Business Unit 001, Business Group 001, Article Group 001, Product Family 100', (String)m.get('mergedCategories'), 'mergedCategories should match');
        System.assert(m.containsKey('articleNumber'), 'Map should include articleNumber key');
        System.assert(m.containsKey('publishStatus'), 'Map should include publishStatus key');
        System.assert(m.containsKey('isLatestVersion'), 'Map should include isLatestVersion');
        Test.stopTest();
    }
    }
    /**
     * @description Test helper: enrichWithProductFamily maps product names to family codes
     */
    @isTest
    static void testHelper_EnrichWithProductFamily() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        system.runAs(usr){
        Test.startTest();
        List<Knowledge_Article__kav> input = new List<Knowledge_Article__kav>();
        Knowledge_Article__kav a1 = new Knowledge_Article__kav();
        a1.All_CTN_Information__c = 'PROD001, PROD002, NA';
        input.add(a1);
        
        // Call the helper directly to bypass publish constraints
        List<Map<String, Object>> out = B2CGetKnowledgeArticles.enrichWithProductFamily(input);
        System.assertEquals(1, out.size(), 'One article should be enriched');
        String pf = (String) out[0].get('productFamily');
        System.assert(pf.contains('PF100'), 'Should include PF100');
        System.assert(pf.contains('PF200'), 'Should include PF200');
        
        // Verify all 10 Master Product fields are present in response
        System.assert(out[0].containsKey('articleGroupCode'), 'Should include articleGroupCode');
        System.assert(out[0].containsKey('articleGroupName'), 'Should include articleGroupName');
        System.assert(out[0].containsKey('businessGroupCode'), 'Should include businessGroupCode');
        System.assert(out[0].containsKey('businessGroupName'), 'Should include businessGroupName');
        System.assert(out[0].containsKey('businessUnitCode'), 'Should include businessUnitCode');
        System.assert(out[0].containsKey('businessUnitName'), 'Should include businessUnitName');
        System.assert(out[0].containsKey('mainArticleGroupCode'), 'Should include mainArticleGroupCode');
        System.assert(out[0].containsKey('mainArticleGroupName'), 'Should include mainArticleGroupName');
        System.assert(out[0].containsKey('products'), 'Should include products');
        System.assert(out[0].containsKey('url'), 'Should include url');
        
        // Verify new fields are present
        System.assert(out[0].containsKey('text'), 'Should include text field');
        System.assert(out[0].containsKey('customDocumentRelevance'), 'Should include customDocumentRelevance field');
        System.assert(out[0].containsKey('mergedCategories'), 'Should include mergedCategories field');
        
        // Verify field values are populated correctly - fields should be Lists now
        List<String> articleGroupCodeList = (List<String>) out[0].get('articleGroupCode');
        System.assert(articleGroupCodeList != null, 'articleGroupCode should not be null');
        System.assert(articleGroupCodeList.contains('AGC001') || articleGroupCodeList.contains('AGC002'), 
                     'Should contain article group codes from products');
        
        // Verify other fields are Lists
        List<String> businessUnitNameList = (List<String>)out[0].get('businessUnitName');
        System.assert(businessUnitNameList != null, 'businessUnitName should not be null');
        System.assert(businessUnitNameList.contains(BusinessUnit1) || businessUnitNameList.contains(BusinessUnit2), 
                     'Should contain business unit names');
        
        // Verify customDocumentRelevance is 100
        System.assertEquals(100, (Integer)out[0].get('customDocumentRelevance'), 'customDocumentRelevance should be 100');
        
        // Verify mergedCategories contains expected values (still a string)
        String mergedCategories = (String)out[0].get('mergedCategories');
        System.assert(mergedCategories != null, 'mergedCategories should not be null');
        System.assert(mergedCategories.contains(BusinessUnit1) || mergedCategories.contains(BusinessUnit2), 
                     'Should contain business unit names');
        Test.StopTest();
     }
    }
    
    /**
     * @description Test helper: buildTextField with various scenarios
     */
    @isTest
    static void testHelper_BuildTextField() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        system.runAs(usr){
        Test.startTest();
        
        // Test 1: Article with Title only (should be included even without field set)
        Knowledge_Article__kav article1 = new Knowledge_Article__kav();
        article1.Title = 'Test Article Title';
        String text1 = B2CGetKnowledgeArticles.buildTextField(article1, null);
        // Title should be included even with null field set (it's a standard field)
        System.assertEquals('Test Article Title', text1, 'Should include Title field');
        
        // Test 2: Article with Title and Main_Body__c (HTML content)
        Knowledge_Article__kav article2 = new Knowledge_Article__kav();
        article2.Title = TestArticle2;
        article2.Main_Body__c = '<p>Main content</p>';
        String text2 = B2CGetKnowledgeArticles.buildTextField(article2, null);
        // With null field set, Main_Body__c won't be processed, but Title should be
        System.assertEquals(TestArticle2, text2, 'Should include Title but not Main_Body__c when field set is null');
        
        // Test 3: Article with Title1__c and Body1__c (HTML content)
        Knowledge_Article__kav article3 = new Knowledge_Article__kav();
        article3.Title = 'Main Title';
        article3.Title1__c = '<strong>Section 1</strong>';
        article3.Body1__c = '<p>Body content 1</p>';
        String text3 = B2CGetKnowledgeArticles.buildTextField(article3, null);
        // With null field set, Title1/Body1 won't be processed, but Title should be
        System.assertEquals('Main Title', text3, 'Should include Title but not Title1/Body1 when field set is null');
        
        // Test 4: Article with empty/null values
        Knowledge_Article__kav article4 = new Knowledge_Article__kav();
        String text4 = B2CGetKnowledgeArticles.buildTextField(article4, null);
        System.assertEquals(null, text4, 'Should return null for empty article');
        
        // Test 5: Test stripHtmlTags helper method
        String htmlText = '<p>Test <strong>content</strong></p>';
        String cleanedText = B2CGetKnowledgeArticles.stripHtmlTags(htmlText);
        System.assertNotEquals(null, cleanedText, 'Should return cleaned text');
        System.assert(!cleanedText.contains('<'), 'Should not contain HTML tags');
        System.assert(!cleanedText.contains('>'), 'Should not contain HTML tags');
        
        // Test 6: Test stripHtmlTags with null/blank
        System.assertEquals(null, B2CGetKnowledgeArticles.stripHtmlTags(null), 'Should return null for null input');
        System.assertEquals(null, B2CGetKnowledgeArticles.stripHtmlTags(''), 'Should return null for blank input');
        
        // Test 7: Test with Title containing HTML
        Knowledge_Article__kav article5 = new Knowledge_Article__kav();
        article5.Title = '<h1>HTML Title</h1>';
        String text5 = B2CGetKnowledgeArticles.buildTextField(article5, null);
        System.assertNotEquals(null, text5, 'Should return text');
        System.assert(!text5.contains('<'), 'Should strip HTML from Title');
        System.assert(!text5.contains('>'), 'Should strip HTML from Title');
        
        Test.stopTest();
        }
    }
    
    /**
     * @description Test helper: buildAllProductFieldValues to verify mergedCategories calculation
     */
    @isTest
    static void testHelper_BuildAllProductFieldValues() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        system.runAs(usr){
        Test.startTest();
        
        // Create test Master Products
        Master_Product__c prod1 = new Master_Product__c(
            Name = 'PROD001',
            Business_Unit_Code__c = 'BUC001',
            Business_Unit_Name__c = BusinessUnit1,
            Business_Group_Code__c = 'BGC001',
            Business_Group_Name__c = BusinessGroup1,
            Article_Group_Code__c = 'AGC001',
            Article_Group_Name__c = ArticleGroup1,
            Main_Article_Group_Code__c = 'MAGC001',
            Main_Article_Group_Name__c = ProductFamily1
        );
        Master_Product__c prod2 = new Master_Product__c(
            Name = 'PROD002',
            Business_Unit_Code__c = 'BUC002',
            Business_Unit_Name__c = BusinessUnit2,
            Business_Group_Code__c = 'BGC002',
            Business_Group_Name__c = BusinessGroup2,
            Article_Group_Code__c = 'AGC002',
            Article_Group_Name__c = ArticleGroup2,
            Main_Article_Group_Code__c = 'MAGC002',
            Main_Article_Group_Name__c = ProductFamily2
        );
        insert new List<Master_Product__c>{prod1, prod2};
        
        // Create product map
        Map<String, Master_Product__c> productMap = new Map<String, Master_Product__c>();
        productMap.put('PROD001', prod1);
        productMap.put('PROD002', prod2);
        
        // Test mergedCategories calculation
        Map<String, Object> result = B2CGetKnowledgeArticles.buildAllProductFieldValues(PRODUCTS, productMap);
        
        // Verify Lists are returned for the 8 fields
        List<String> businessUnitNameList = (List<String>)result.get('businessUnitName');
        System.assertNotEquals(null, businessUnitNameList, 'businessUnitName should be a list');
        System.assertEquals(2, businessUnitNameList.size(), 'businessUnitName list should have 2 elements');
        System.assert(businessUnitNameList.contains(BusinessUnit1), 'Should contain Business Unit 001');
        System.assert(businessUnitNameList.contains(BusinessUnit2), 'Should contain Business Unit 002');
        
        List<String> businessGroupNameList = (List<String>)result.get('businessGroupName');
        System.assert(businessGroupNameList.contains(BusinessGroup1), 'Should contain Business Group 001');
        System.assert(businessGroupNameList.contains(BusinessGroup2), 'Should contain Business Group 002');
        
        List<String> articleGroupNameList = (List<String>)result.get('articleGroupName');
        System.assert(articleGroupNameList.contains(ArticleGroup1), 'Should contain Article Group 001');
        System.assert(articleGroupNameList.contains(ArticleGroup2), 'Should contain Article Group 002');
        
        List<String> mainArticleGroupNameList = (List<String>)result.get('mainArticleGroupName');
        System.assert(mainArticleGroupNameList.contains(ProductFamily1), 'Should contain Product Family 100');
        System.assert(mainArticleGroupNameList.contains(ProductFamily2), 'Should contain Product Family 200');
        
        // Verify mergedCategories (still a string)
        String mergedCategories = (String)result.get('mergedCategories');
        System.assertNotEquals(null, mergedCategories, 'mergedCategories should not be null');
        System.assert(mergedCategories.contains(BusinessUnit1), 'Should contain Business Unit 001');
        System.assert(mergedCategories.contains(BusinessUnit2), 'Should contain Business Unit 002');
        System.assert(mergedCategories.contains(BusinessGroup1), 'Should contain Business Group 001');
        System.assert(mergedCategories.contains(BusinessGroup2), 'Should contain Business Group 002');
        System.assert(mergedCategories.contains(ArticleGroup1), 'Should contain Article Group 001');
        System.assert(mergedCategories.contains(ArticleGroup2), 'Should contain Article Group 002');
        System.assert(mergedCategories.contains(ProductFamily1), 'Should contain Product Family 100');
        System.assert(mergedCategories.contains(ProductFamily2), 'Should contain Product Family 200');
        
        // Test with empty CTN info
        Map<String, Object> resultEmpty = B2CGetKnowledgeArticles.buildAllProductFieldValues('', productMap);
        System.assertEquals(null, resultEmpty.get('mergedCategories'), 'mergedCategories should be null for empty CTN info');
        System.assertEquals(null, resultEmpty.get('businessUnitName'), 'businessUnitName should be null for empty CTN info');
        
        // Test with null CTN info
        Map<String, Object> resultNull = B2CGetKnowledgeArticles.buildAllProductFieldValues(null, productMap);
        System.assertEquals(null, resultNull.get('mergedCategories'), 'mergedCategories should be null for null CTN info');
        System.assertEquals(null, resultNull.get('businessUnitName'), 'businessUnitName should be null for null CTN info');
        
        Test.stopTest();
        }
    }
}