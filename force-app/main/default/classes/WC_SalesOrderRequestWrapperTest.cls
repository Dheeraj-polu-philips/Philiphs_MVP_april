/*===================================================================================
* Class :           WC_SalesOrderRequestWrapperTest
* Author :          LTIMindtree
* Version :         1.0
* Description :     Tes class for Wrapper class for WC_SalesOrderRequestWrapper
* Created Date :    2 May 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________

==================================================================================*/
/*
*  description  Test class for Wrapper class of Sales order items.
*/
@isTest
public class WC_SalesOrderRequestWrapperTest{
	
	/*
 	* @description Method to test wrapper class
 	*/
	@isTest
	static void testWcSalesOrderRequestWrapper() {
		user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
 		System.runAs(testuser){
			Test.startTest();
			WC_SalesOrderRequestWrapper.Item item = new WC_SalesOrderRequestWrapper.Item();
			item.Name = 'Test Item';
			item.Premise = 'Test Premise';
			item.Street = '123 Test St';
			item.region = 'Test Region';
			item.district = 'Test District';
			item.country = 'Test Country';
			item.zip_code = '12345';
			item.city = 'Test City';
			item.telephone = '1234567890';
			item.email = 'test@example.com';
			item.Language = 'en';
			item.ShipTo = 'Test ShipTo';
			item.SoldTo = 'Test SoldTo';
			
			WC_SalesOrderRequestWrapper.OrderHeaderPartners partners = new WC_SalesOrderRequestWrapper.OrderHeaderPartners();
			partners.Item = new List<WC_SalesOrderRequestWrapper.Item>{ item };
				
			WC_SalesOrderRequestWrapper.OrderHeader orderHeader = new WC_SalesOrderRequestWrapper.OrderHeader();
			orderHeader.DocumentType = 'SO';
			orderHeader.SalesOrganisation = 'SalesOrg1';
			orderHeader.DistribuitionChannel = 'DistChannel1';
			orderHeader.Division = 'Division1';
			orderHeader.RequestDate = '2023-10-19';
			orderHeader.PurchaseNumber = 'PN12345';
			orderHeader.PurchaseDate = '2023-10-18';
			orderHeader.PurchaseMethod = 'Online';
			orderHeader.AssigmentNumber = '123';
			orderHeader.OrderReason = 'Order Reason';
			orderHeader.ConsumerPurchaseDate = '2023-10-18';
			orderHeader.OrderHeaderPartners = partners;
			
			WC_SalesOrderRequestWrapper.APIHeader apiHeader = new WC_SalesOrderRequestWrapper.APIHeader();
			apiHeader.Provider = 'Provider1';
			apiHeader.Consumer = 'Consumer1';
			apiHeader.CorrelationId = 'Corr123';
			apiHeader.RecordName = 'Record1';
			apiHeader.RecordId = 'RecId123';
			apiHeader.ConsumerTimestamp = '2023-10-18T12:00:00Z';
			apiHeader.TestMode = 'False';
			apiHeader.info1 = 'Info1';
			apiHeader.info2 = 'Info2';
			apiHeader.info3 = 'Info3';
			
			WC_SalesOrderRequestWrapper.OrderLine orderLine = new WC_SalesOrderRequestWrapper.OrderLine();
			WC_SalesOrderRequestWrapper.Item_Y itemY = new WC_SalesOrderRequestWrapper.Item_Y();
			itemY.OrderLineNumber = 'OL123';
			itemY.Material = 'Material1';
			itemY.BasicMaterial = 'BasicMaterial1';
			itemY.Plant = 'Plant1';
			itemY.Quantity = '10';
			itemY.SalesUnit = 'Units';
			itemY.PurchaseNumber_C = 'PurchaseNumC';
			itemY.PurchaseNumber_S = 'PurchaseNumS';
			itemY.EanNumber = 'Ean123456';
			itemY.SpecialAccountAssigment = 'SpecialAccount1';
			itemY.PriceConditionType = 'PriceType1';
			itemY.PriceConditionValue = '100.00';
			itemY.PriceConditionUnit = 'USD';
			itemY.Currencyvalue = 'USD';
			itemY.InternalOrder = 'InternalOrder1';
			itemY.OrderItemsTextIn = new WC_SalesOrderRequestWrapper.OrderItemsTextIn();
			
			orderLine.Item = new List<WC_SalesOrderRequestWrapper.Item_Y>{ itemY };
				
			// Create the main wrapper instance
			WC_SalesOrderRequestWrapper wrapper = new WC_SalesOrderRequestWrapper();
			wrapper.APIHeader = apiHeader;
			wrapper.OrderHeader = orderHeader;
			wrapper.OrderLine = orderLine;
			wrapper.MessageSubject = 'Test Message';
			wrapper.TransactionId = 'Trans123';
			Test.stopTest();
			// Perform assertions to validate the test
			System.assertNotEquals(null, wrapper, 'Wrapper should not be null');
			System.assertEquals('Test Message', wrapper.MessageSubject, 'MessageSubject should match');
			System.assertEquals('OL123', wrapper.OrderLine.Item[0].OrderLineNumber, 'OrderLineNumber should match');
		}
	}
}