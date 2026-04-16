/*===================================================================================
* Class :           WC_ProofOfPurchaseCalloutTest
* Author :          Navdeep Pundeer
* Version :         1.0
* Description :     Test class To get the Janrain response from ITAAP
* Created Date :    05 May 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  			               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
@IsTest
private class WC_ProofOfPurchaseCalloutTest {
    @IsTest
    static void testGetProductList() {
        WC_CalloutConfigurations__c apiDetails360Degree2 = new WC_CalloutConfigurations__c();
        apiDetails360Degree2.name = '360DegreeSearchData';
        apiDetails360Degree2.Header_Content__c = 'application/json';
        apiDetails360Degree2.End_Point_URL__c = 'https://dev.apps.api.it.philips.com/digitalit/wcms-consumer-proof-of-purchase';
        insert apiDetails360Degree2;
        
        Test.setMock(HttpCalloutMock.class, new wc_ProofOfPurchaseCalloutResMock());
        
        Test.startTest();
 		string fakeEmail = 'test123@philips.com';
        string fakeToken = 'fake_token';
        Map<String,List<Object>> products = WC_ProofOfPurchaseCallout.getRecordValue(fakeEmail, fakeToken);
        Test.stopTest();
    }
 
    @IsTest
    static void testGetAccessToken() {
        WC_CalloutConfigurations__c apiDetails360Degree = new WC_CalloutConfigurations__c();
        apiDetails360Degree.name = '360DegreeSearchToken';
        apiDetails360Degree.Base_URL__c = 'https://login.microsoftonline.com';
        apiDetails360Degree.End_Point_URL__c = '/1a407a2d-7675-4d17-8692-b3ac285306e4/oauth2/v2.0/token';
        apiDetails360Degree.Client_Id__c = 'c4406e1c-8bdd-4347-a65a-bfea7e847224';
        apiDetails360Degree.Client_Secret__c = 'IQv8Q~MHWKReWduls2J4sbfjijfoq9NNCDGoddlA';
        apiDetails360Degree.Scope__c = 'api://itaap-digitalit-wcms-non-prod/.default';
        apiDetails360Degree.Grant_Type__c = 'client_credentials';
        insert apiDetails360Degree;
        
        Test.setMock(HttpCalloutMock.class, new wc_ProofOfPurchaseCalloutResMock());
        Test.startTest();
        String token = WC_ProofOfPurchaseCallout.getAccessToken('test123@philips.com');
        Test.stopTest();
  
    }
    
    @IsTest
    Static void getFieldLabelTest() {
        Test.startTest();
        WC_ProofOfPurchaseCallout.getFieldLabel();
        Test.stopTest();
        
    }
}