@isTest
private class WC_PurchaseOrderUtilityClassTest {
    @isTest
    static void testPurchaseOrderMethod() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        List<Account> accList = new List<Account>();
        accList = WC_TestDataFactory.createAccountForVendorRT(True, 1);
        
        List<WC_CalloutConfigurations__c> lstCC=new List<WC_CalloutConfigurations__c>();
        
        WC_CalloutConfigurations__c objCC = new WC_CalloutConfigurations__c();
        objCC.Base_URL__c='callout:Purchase_Order_Token';
        objCC.Client_Id__c='TestClientId';
        objCC.Client_Secret__c='TestClientSecret';
        objCC.End_Point_URL__c='/oauth2/v2.0/token';
        objCC.Grant_Type__c='client_credentials';
        objCC.Header_Content__c='application/x-www-form-urlencoded';
        objCC.Name='PurchaseOrderToken';
        objCC.Scope__c='api://itaap-digitalit-material-price-stock-non-prod/.default';
        lstCC.add(objCC);
        insert lstcc;
   
        List<WC_Purchase_Order__c> poList = new List<WC_Purchase_Order__c>();
        WC_Purchase_Order__c po = new WC_Purchase_Order__c(
            WC_AccountID__c = accList[0].Id,
            WC_Company_Code__c = 'C001',
            WC_Document_Type__c = 'DT',
            CurrencyIsoCode = 'USD',
            WC_Purchase_Group__c = 'PG1'
        );
        poList.add(po);
        insert poList;
        
        WC_Purchase_Order_Line_Item__c lineItem = new WC_Purchase_Order_Line_Item__c(
            WC_Purchase_Order__c = poList[0].Id,      
            WC_OrderItemNumber__c = '00010',
            WC_Material_Identification__c = 'ECC-08001',
            WC_Purchase_Plant__c = 'PL01',
            WC_Quantity__c = 10,
            WC_Account_Assignment_Category__c = 'A',
            WC_Distribution__c = 'Dist',
            WC_Goods_Receipt__c = '1',
            WC_Measure__c = 'EA',
            WC_Invoice_Receipt__c = '2'
        );
        insert lineItem;

        WC_Purchase_OrderItem_Account__c accAssign = new WC_Purchase_OrderItem_Account__c(
            WC_Purchase_Order_Line_Item__c = lineItem.Id,
            WC_Amount__c = 100,
            WC_General_Ledger_Account__c = 'GL123',
            WC_Business_Area__c = 'BA01',
            WC_Goods_Receipt_Country__c = 'IN',
            WC_Main_Article_Group__c = 'M01',
            WC_Functional_Area__c = 'FA01'
        );
        insert accAssign;

        Test.setMock(HttpCalloutMock.class, new WC_MSPCalloutClassResMock());

        Test.startTest();
        if(poList.size()>0){
               WC_PurchaseOrderUtilityClass.purchaseorderMethod(poList[0].Id);
          }
        Test.stopTest();

        System.assert(true, 'Callout executed without exception');
        }
    }
    @isTest
    static void test_httpCalloutMethod() {
        // Register the mock
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.setMock(HttpCalloutMock.class, new WC_MSPCalloutClassResMock());

        // Define mock inputs
        String requestBody = '{"sample":"payload"}';
        String requestMethod = 'POST';
        String endPointURL = 'https://test.salesforce.com/services/apexrest/mockendpoint';
        String headerContent = 'application/json,urn:someSoapAction';
        String correlation_Id = 'test-correlation-id';
        String accessToken = 'test-access-token';
        string poid='1223455';
        // Execute callout inside test context
        Test.startTest();
        HttpResponse res = WC_PurchaseOrderUtilityClass.httpCalloutMethod(
            requestBody,
            requestMethod,
            endPointURL,
            headerContent,
            correlation_Id,
            accessToken,
            poid
        );
        Test.stopTest();

        // Assert to verify behavior if needed
        System.assertEquals(200, res.getStatusCode());
        System.assert(res.getBody().contains('Zoma Dental'));
        }
    }
 }