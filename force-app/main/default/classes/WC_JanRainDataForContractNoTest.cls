/*===================================================================================
* Class        : WC_JanRainDataForContractNoTest
* Author       : Thanusha Malave
* Version      : 1.0
* Description  : Test Class for WC_JanRainDataForContractNo.
* Created Date : 17-Apr-2025
* Iteration    : 1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@isTest
public class WC_JanRainDataForContractNoTest {

    @TestSetup
    static void setupTestData() {
        // Create test data for B2C_JanRainSetting__c
        B2C_JanRainSetting__c janrainSetting = new B2C_JanRainSetting__c(
            Name = 'JanRainSettingWithContractNo',
            B2C_URL__c = 'https://test-janrain-url.com/token',
            B2C_ID__c = 'testClientId',
            B2C_Secret__c = 'testClientSecret',
            B2C_JanrainURLProductData__c = 'https://test-janrain-url.com/productData?queryAttribute=contractNo',
            WC_Api_Key__c='IBoHmNLHgM1fCIeoeYV3C3fDynmnfHv9Mali0pI2', // Added for the Story 3865746
            WC_Scope__c='productRegistrationServiceOnBehalf/productRegistration:readAll' // Added for the Story 3865746
        );
        insert janrainSetting;
    }

    @isTest
    static void testMakeHttpCalloutSuccess() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        // Mock HTTP response for token generation
        HttpResponse tokenResponse = new HttpResponse();
        tokenResponse.setStatusCode(200);
        tokenResponse.setBody('{"access_token": "testAccessToken"}');

        // Mock HTTP response for product data retrieval
        HttpResponse productDataResponse = new HttpResponse();
        productDataResponse.setStatusCode(200);
        productDataResponse.setBody('{"productRegistrations": [{"data": {"attributes": {"userUuid": "testUserUuid", "productId": "testProductId", "purchased": "2025-01-01", '+
                                    '"contractNumber": "testContractNo", "registrationDate": "2025-01-15", "extendedWarrantyMonths": 12, "lastSolicitDate": "2025-02-01", "warrantyIsExpired":'+
                                    ' false, "extendedWarrantyExpires": "2026-01-01"}}}]}');
        System.runAs(testuser){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(tokenResponse, productDataResponse));

        WC_JanrainProductDataWrapper result = WC_JanRainDataForContractNo.makeHttpCallout('testContractNo', 'testProductId');

        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals('testUserUuid', result.userUuid, 'User UUID should match');
        System.assertEquals('testProductId', result.productId, 'Product ID should match');
        System.assertEquals('testContractNo', result.contractNumber, 'Contract number should match');
        System.assertEquals(false, result.warrantyIsExpired, 'Warranty should not be expired');
        }
    }

    @isTest
    static void testMakeHttpCalloutError() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        // Mock HTTP response for token generation with error
        HttpResponse tokenErrorResponse = new HttpResponse();
        tokenErrorResponse.setStatusCode(400);
        tokenErrorResponse.setBody('{"error": "invalid_client"}');
        System.runAs(testuser){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(tokenErrorResponse, null));

        WC_JanrainProductDataWrapper result = WC_JanRainDataForContractNo.makeHttpCallout('testContractNo', 'testProductId');

        Test.stopTest();

        // Assertions
        System.assertEquals(null, result, 'Result should be null for error response');
        }
    }

    @isTest
    static void testHttpCalloutMethod() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        // Mock HTTP response for token generation
        HttpResponse tokenResponse = new HttpResponse();
        tokenResponse.setStatusCode(200);
        tokenResponse.setBody('{"access_token": "testAccessToken"}');
        System.runAs(testuser){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(tokenResponse, null));

        String token = WC_JanRainDataForContractNo.httpCalloutMethod('grant_type=client_credentials', 'POST', 'https://test-janrain-url.com/token', '', '');

        Test.stopTest();

        // Assertions
        System.assertEquals('testAccessToken', token, 'Token should match the mocked response');
        }
    }

    // Mock HTTP response generator
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse tokenResponse;
        private HttpResponse productDataResponse;

        public MockHttpResponseGenerator(HttpResponse tokenResponse, HttpResponse productDataResponse) {
            this.tokenResponse = tokenResponse;
            this.productDataResponse = productDataResponse;
        }

        public HttpResponse respond(HttpRequest req) {
            if (req.getEndpoint().contains('token')) {
                return tokenResponse;
            } else if (req.getEndpoint().contains('productData')) {
                return productDataResponse;
            }
            return null;
        }
    }
    
}