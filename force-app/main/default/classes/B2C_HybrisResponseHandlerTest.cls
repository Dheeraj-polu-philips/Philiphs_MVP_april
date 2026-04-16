/**
@Classname :       B2C_HybrisResponseHandlerTest
@Description :     This class is written to cover code for B2C_HybrisOrderOverviewResponseHandler.
@Author:           Anjali Shukla
@Last Modified:    14/09/2017
**/
@IsTest
public class B2C_HybrisResponseHandlerTest {
	
	// This test method should give 100% coverage
	static testMethod void testParse() {
		String json = '{'+
		'    \"orders\": ['+
		'        {'+
		'            \"code\": \"14000204686\",'+
		'            \"guid\": \"5768a35f-6a42-40e5-8cbb-ed784a3d1827\",'+
		'            \"placed\": \"2017-04-22T11:07:50+0000\",'+
		'            \"status\": \"CREATED\",'+
		'            \"statusDisplay\": \"created\",'+
		'            \"total\": {'+
		'                \"currencyIso\": \"USD\",'+
		'                \"formattedValue\": \"$141.43\",'+
		'                \"priceType\": \"BUY\",'+
		'                \"value\": 141.43'+
		'            }'+
		'        },'+
		'        {'+
		'            \"code\": \"14000204687\",'+
		'            \"guid\": \"b1b743e6-0e98-4b62-9791-8694e5d2cb89\",'+
		'            \"placed\": \"2017-04-22T11:07:50+0000\",'+
		'            \"statusDisplay\": \"processing\",'+
		'            \"total\": {'+
		'                \"currencyIso\": \"USD\",'+
		'                \"formattedValue\": \"$123.00\",'+
		'                \"priceType\": \"BUY\",'+
		'                \"value\": 123'+
		'            }'+
		'        },'+
		'        {'+
		'            \"code\": \"14000204690\",'+
		'            \"guid\": \"9b268c50-7f30-4fad-987c-9507583d4cb4\",'+
		'            \"placed\": \"2017-04-22T11:14:41+0000\",'+
		'            \"status\": \"PAYMENT_AMOUNT_RESERVED\",'+
		'            \"statusDisplay\": \"processing\",'+
		'            \"total\": {'+
		'                \"currencyIso\": \"USD\",'+
		'                \"formattedValue\": \"$218.01\",'+
		'                \"priceType\": \"BUY\",'+
		'                \"value\": 218.01'+
		'            }'+
		'        },'+
		'        {'+
		'            \"code\": \"14000206999\",'+
		'            \"guid\": \"7ef95b4a-c486-4e57-8383-4e1091acd8a7\",'+
		'            \"placed\": \"2017-05-05T11:12:07+0000\",'+
		'            \"status\": \"CREATED\",'+
		'            \"statusDisplay\": \"created\",'+
		'            \"total\": {'+
		'                \"currencyIso\": \"USD\",'+
		'                \"formattedValue\": \"$202.07\",'+
		'                \"priceType\": \"BUY\",'+
		'                \"value\": 202.07'+
		'            }'+
		'        },'+
		'        {'+
		'            \"code\": \"14000207000\",'+
		'            \"guid\": \"1a4aaae2-760f-4639-9fcc-6180b8d8e833\",'+
		'            \"placed\": \"2017-05-05T11:12:07+0000\",'+
		'            \"statusDisplay\": \"processing\",'+
		'            \"total\": {'+
		'                \"currencyIso\": \"USD\",'+
		'                \"formattedValue\": \"$189.99\",'+
		'                \"priceType\": \"BUY\",'+
		'                \"value\": 189.99'+
		'            }'+
		'        }'+
		'    ],'+
		'    \"pagination\": {'+
		'        \"currentPage\": 0,'+
		'        \"pageSize\": 5,'+
		'        \"sort\": \"byOrderNumber\",'+
		'        \"totalPages\": 6,'+
		'        \"totalResults\": 29'+
		'    },'+
		'    \"sorts\": ['+
		'        {'+
		'            \"code\": \"byDate\",'+
		'            \"selected\": false'+
		'        },'+
		'        {'+
		'            \"code\": \"byOrderNumber\",'+
		'            \"selected\": true'+
		'        }'+
		'    ]'+
		'}';
		B2C_HybrisOrderOverviewResponseHandler.B2C_HybrisOrderOverviewResponse r = B2C_HybrisOrderOverviewResponseHandler.parse(json);
		System.assert(r != null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderOverviewResponseHandler.Sorts objSorts = new B2C_HybrisOrderOverviewResponseHandler.Sorts(System.JSON.createParser(json));
		System.assert(objSorts != null);
		System.assert(objSorts.code == null);
		System.assert(objSorts.selected == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderOverviewResponseHandler.Orders objOrders = new B2C_HybrisOrderOverviewResponseHandler.Orders(System.JSON.createParser(json));
		System.assert(objOrders != null);
		System.assert(objOrders.code == null);
		System.assert(objOrders.guid == null);
		System.assert(objOrders.placed == null);
		System.assert(objOrders.status == null);
		System.assert(objOrders.statusDisplay == null);
		System.assert(objOrders.total == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderOverviewResponseHandler.Pagination objPagination = new B2C_HybrisOrderOverviewResponseHandler.Pagination(System.JSON.createParser(json));
		System.assert(objPagination != null);
		System.assert(objPagination.currentPage == null);
		System.assert(objPagination.pageSize == null);
		System.assert(objPagination.sort_Z == null);
		System.assert(objPagination.totalPages == null);
		System.assert(objPagination.totalResults == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderOverviewResponseHandler.B2C_HybrisOrderOverviewResponse objJSON2Apex = new B2C_HybrisOrderOverviewResponseHandler.B2C_HybrisOrderOverviewResponse(System.JSON.createParser(json));
		System.assert(objJSON2Apex != null);
		System.assert(objJSON2Apex.orders == null);
		System.assert(objJSON2Apex.pagination == null);
		System.assert(objJSON2Apex.sorts == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderOverviewResponseHandler.Total objTotal = new B2C_HybrisOrderOverviewResponseHandler.Total(System.JSON.createParser(json));
		System.assert(objTotal != null);
		System.assert(objTotal.currencyIso == null);
		System.assert(objTotal.formattedValue == null);
		System.assert(objTotal.priceType == null);
		System.assert(objTotal.value == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderOverviewResponseHandler.Total_Z objTotal_Z = new B2C_HybrisOrderOverviewResponseHandler.Total_Z(System.JSON.createParser(json));
		System.assert(objTotal_Z != null);
		System.assert(objTotal_Z.currencyIso == null);
		System.assert(objTotal_Z.formattedValue == null);
		System.assert(objTotal_Z.priceType == null);
		System.assert(objTotal_Z.value == null);
	}
}