/**
@Classname :       B2C_HybrisResponseHandlerTest
@Description :     This class is written to cover code for B2C_HybrisOrderDetailsRes.
@Author:           Anjali Shukla
@Last Modified:    14/09/2017
**/
@IsTest
public class B2C_HybrisOrderDetailsRes_Test {
	
	// This test method should give 100% coverage
	static testMethod void testParse() {
		String json = '{'+
		'    \"type\": \"orderWsDTO\",'+
		'    \"appliedOrderPromotions\": ['+
		'        {'+
		'            \"description\": \"You spent over Â£5.00 to qualify for free shipping\",'+
		'            \"promotion\": {'+
		'                \"code\": \"free shipping 01\",'+
		'                \"enabled\": true'+
		'            }'+
		'        },'+
		'        {'+
		'            \"description\": \"You spent over Â£5.00 to qualify for free shipping\",'+
		'            \"promotion\": {'+
		'                \"code\": \"free shipping 01\",'+
		'                \"enabled\": true'+
		'            }'+
		'        }'+
		'    ],'+
		'    \"appliedProductPromotions\": ['+
		'        {'+
		'            \"consumedEntries\": ['+
		'                {'+
		'                    \"adjustedUnitPrice\": 200,'+
		'                    \"orderEntryNumber\": 0,'+
		'                    \"quantity\": 1'+
		'                }'+
		'            ],'+
		'            \"description\": \"Fixed price of Â£200.00 - You have saved Â£120.00\",'+
		'            \"promotion\": {'+
		'                \"code\": \"RVE - XC item promotuion\",'+
		'                \"enabled\": true'+
		'            }'+
		'        }'+
		'    ],'+
		'    \"calculated\": true,'+
		'    \"code\": \"14000004926\",'+
		'    \"deliveryAddress\": {'+
		'        \"country\": {'+
		'            \"isocode\": \"GB\"'+
		'        },'+
		'        \"firstName\": \"Test\",'+
		'        \"houseNumber\": \"Stree\",'+
		'        \"id\": \"8804679286807\",'+
		'        \"lastName\": \"Tester\",'+
		'        \"line1\": \"Stree,Street 123\",'+
		'        \"phone1\": \"+441122334455\",'+
		'        \"postalCode\": \"1234\",'+
		'        \"town\": \"Eindhoven\"'+
		'    },'+
		'    \"deliveryCost\": {'+
		'        \"currencyIso\": \"GBP\",'+
		'        \"formattedValue\": \"Â£7.99\",'+
		'        \"priceType\": \"BUY\",'+
		'        \"value\": 7.99'+
		'    },'+
		'    \"deliveryItemsQuantity\": 4,'+
		'    \"deliveryMode\": {'+
		'        \"code\": \"standard-gross\",'+
		'        \"deliveryCost\": {'+
		'            \"currencyIso\": \"GBP\",'+
		'            \"formattedValue\": \"Â£7.99\",'+
		'            \"priceType\": \"BUY\",'+
		'            \"value\": 7.99'+
		'        },'+
		'        \"description\": \"3-5 business days\",'+
		'        \"name\": \"Standard Delivery Mode\"'+
		'    },'+
		'    \"deliveryOrderGroups\": ['+
		'        {'+
		'            \"entries\": ['+
		'                {'+
		'                    \"entryNumber\": 0,'+
		'                    \"product\": {'+
		'                        \"availableForPickup\": false,'+
		'                        \"code\": \"CRP102/01\",'+
		'                        \"purchasable\": true,'+
		'                        \"stock\": {},'+
		'                        \"url\": \"/c/CRP102-01/p/CRP102_01\"'+
		'                    },'+
		'                    \"quantity\": 3,'+
		'                    \"totalPrice\": {'+
		'                        \"currencyIso\": \"GBP\",'+
		'                        \"value\": 225'+
		'                    }'+
		'                },'+
		'                {'+
		'                    \"entryNumber\": 1,'+
		'                    \"product\": {'+
		'                        \"availableForPickup\": false,'+
		'                        \"code\": \"S7530/50\",'+
		'                        \"name\": \"S7530/50\",'+
		'                        \"purchasable\": true,'+
		'                        \"stock\": {},'+
		'                        \"url\": \"/c/S7530-50/p/S7530_50\"'+
		'                    },'+
		'                    \"quantity\": 1,'+
		'                    \"totalPrice\": {'+
		'                        \"currencyIso\": \"GBP\",'+
		'                        \"value\": 320'+
		'                    }'+
		'                }'+
		'            ],'+
		'            \"totalPriceWithTax\": {'+
		'                \"currencyIso\": \"GBP\",'+
		'                \"formattedValue\": \"Â£635.83\",'+
		'                \"priceType\": \"BUY\",'+
		'                \"value\": 635.83'+
		'            }'+
		'        }'+
		'    ],'+
		'    \"entries\": ['+
		'        {'+
		'            \"entryNumber\": 0,'+
		'            \"product\": {'+
		'                \"availableForPickup\": false,'+
		'                \"code\": \"CRP102/01\",'+
		'                \"purchasable\": true,'+
		'                \"stock\": {},'+
		'                \"url\": \"/c/CRP102-01/p/CRP102_01\"'+
		'            },'+
		'            \"quantity\": 3,'+
		'            \"totalPrice\": {'+
		'                \"currencyIso\": \"GBP\",'+
		'                \"value\": 225'+
		'            }'+
		'        },'+
		'        {'+
		'            \"entryNumber\": 1,'+
		'            \"product\": {'+
		'                \"availableForPickup\": false,'+
		'                \"code\": \"S7530/50\",'+
		'                \"name\": \"S7530/50\",'+
		'                \"purchasable\": true,'+
		'                \"stock\": {},'+
		'                \"url\": \"/c/S7530-50/p/S7530_50\"'+
		'            },'+
		'            \"quantity\": 1,'+
		'            \"totalPrice\": {'+
		'                \"currencyIso\": \"GBP\",'+
		'                \"value\": 320'+
		'            }'+
		'        }'+
		'    ],'+
		'    \"guid\": \"b29a33cc-26c7-4efe-8637-a99c87c835f3\",'+
		'    \"net\": false,'+
		'    \"orderDiscounts\": {'+
		'        \"currencyIso\": \"GBP\",'+
		'        \"formattedValue\": \"Â£7.99\",'+
		'        \"priceType\": \"BUY\",'+
		'        \"value\": 7.99'+
		'    },'+
		'    \"paymentInfo\": {'+
		'        \"billingAddress\": {'+
		'            \"country\": {'+
		'                \"isocode\": \"GB\"'+
		'            },'+
		'            \"firstName\": \"Test\",'+
		'            \"houseNumber\": \"Stree\",'+
		'            \"id\": \"8804679352343\",'+
		'            \"lastName\": \"Tester\",'+
		'            \"line1\": \"Stree,Street 123\",'+
		'            \"phone1\": \"+441122334455\",'+
		'            \"postalCode\": \"1234\",'+
		'            \"town\": \"Eindhoven\"'+
		'        },'+
		'        \"defaultPayment\": false,'+
		'        \"saved\": false'+
		'    },'+
		'    \"pickupItemsQuantity\": 0,'+
		'    \"productDiscounts\": {'+
		'        \"currencyIso\": \"GBP\",'+
		'        \"formattedValue\": \"Â£0.00\",'+
		'        \"priceType\": \"BUY\",'+
		'        \"value\": 0'+
		'    },'+
		'    \"site\": \"UK_Pub\",'+
		'    \"store\": \"UK_Pub\",'+
		'    \"subTotal\": {'+
		'        \"currencyIso\": \"GBP\",'+
		'        \"formattedValue\": \"Â£545.00\",'+
		'        \"priceType\": \"BUY\",'+
		'        \"value\": 545'+
		'    },'+
		'    \"totalDiscounts\": {'+
		'        \"currencyIso\": \"GBP\",'+
		'        \"formattedValue\": \"Â£7.99\",'+
		'        \"priceType\": \"BUY\",'+
		'        \"value\": 7.99'+
		'    },'+
		'    \"totalItems\": 2,'+
		'    \"totalPrice\": {'+
		'        \"currencyIso\": \"GBP\",'+
		'        \"formattedValue\": \"Â£545.00\",'+
		'        \"priceType\": \"BUY\",'+
		'        \"value\": 545'+
		'    },'+
		'    \"totalPriceWithTax\": {'+
		'        \"currencyIso\": \"GBP\",'+
		'        \"formattedValue\": \"Â£545.00\",'+
		'        \"priceType\": \"BUY\",'+
		'        \"value\": 545'+
		'    },'+
		'    \"totalTax\": {'+
		'        \"currencyIso\": \"GBP\",'+
		'        \"formattedValue\": \"Â£90.83\",'+
		'        \"priceType\": \"BUY\",'+
		'        \"value\": 90.83'+
		'    },'+
		'    \"user\": {'+
		'        \"name\": \"Guest\",'+
		'        \"uid\": \"d4876932-2cd3-46da-a264-81fd3cbf6b9a|roel.verheijen@philips.com\"'+
		'    },'+
		'    \"consignments\": ['+
		'        {'+
		'            \"code\": \"14000004926\",'+
		'            \"entries\": ['+
		'                {'+
		'                    \"orderEntry\": {'+
		'                        \"entryNumber\": 0,'+
		'                        \"product\": {'+
		'                            \"availableForPickup\": false,'+
		'                            \"code\": \"CRP102/01\",'+
		'                            \"purchasable\": true,'+
		'                            \"stock\": {},'+
		'                            \"url\": \"/c/CRP102-01/p/CRP102_01\"'+
		'                        },'+
		'                        \"quantity\": 3,'+
		'                        \"totalPrice\": {'+
		'                            \"currencyIso\": \"GBP\",'+
		'                            \"value\": 225'+
		'                        }'+
		'                    },'+
		'                    \"quantity\": 3,'+
		'                    \"shippedQuantity\": 2'+
		'                }'+
		'            ],'+
		'            \"shippingAddress\": {'+
		'                \"country\": {'+
		'                    \"isocode\": \"GB\"'+
		'                },'+
		'                \"firstName\": \"Test\",'+
		'                \"houseNumber\": \"Stree\",'+
		'                \"id\": \"8804679286807\",'+
		'                \"lastName\": \"Tester\",'+
		'                \"line1\": \"Stree,Street 123\",'+
		'                \"phone1\": \"+441122334455\",'+
		'                \"postalCode\": \"1234\",'+
		'                \"town\": \"Eindhoven\"'+
		'            },'+
		'            \"status\": \"SHIPPED\",'+
		'            \"statusDate\": \"2015-08-17T00:00:00+0000\",'+
		'            \"trackingID\": \"4455663322\"'+
		'        }'+
		'    ],'+
		'    \"created\": \"2017-09-08T08:46:09+0000\",'+
		'    \"guestCustomer\": true,'+
		'    \"status\": \"CREATED\",'+
		'    \"statusDisplay\": \"created\",'+
		'    \"unconsignedEntries\": ['+
		'        {'+
		'            \"entryNumber\": 1,'+
		'            \"product\": {'+
		'                \"availableForPickup\": false,'+
		'                \"code\": \"S7530/50\",'+
		'                \"name\": \"S7530/50\",'+
		'                \"purchasable\": true,'+
		'                \"stock\": {},'+
		'                \"url\": \"/c/S7530-50/p/S7530_50\"'+
		'            },'+
		'            \"quantity\": 1,'+
		'            \"totalPrice\": {'+
		'                \"currencyIso\": \"GBP\",'+
		'                \"value\": 320'+
		'            }'+
		'        }'+
		'    ]'+
		'}';
		B2C_HybrisOrderDetailsRes.B2C_HybrisOrderDetails r = B2C_HybrisOrderDetailsRes.parse(json);
		System.assert(r != null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.PaymentInfo objPaymentInfo = new B2C_HybrisOrderDetailsRes.PaymentInfo(System.JSON.createParser(json));
		System.assert(objPaymentInfo != null);
		System.assert(objPaymentInfo.billingAddress == null);
		System.assert(objPaymentInfo.defaultPayment == null);
		System.assert(objPaymentInfo.saved == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.Consignments objConsignments = new B2C_HybrisOrderDetailsRes.Consignments(System.JSON.createParser(json));
		System.assert(objConsignments != null);
		System.assert(objConsignments.code == null);
		System.assert(objConsignments.entries == null);
		System.assert(objConsignments.shippingAddress == null);
		System.assert(objConsignments.status == null);
		System.assert(objConsignments.statusDate == null);
		System.assert(objConsignments.trackingID == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.B2C_HybrisOrderDetails objB2C_HybrisOrderDetailsRes = new B2C_HybrisOrderDetailsRes.B2C_HybrisOrderDetails(System.JSON.createParser(json));
		System.assert(objB2C_HybrisOrderDetailsRes != null);
		System.assert(objB2C_HybrisOrderDetailsRes.type_Z == null);
		System.assert(objB2C_HybrisOrderDetailsRes.appliedOrderPromotions == null);
		System.assert(objB2C_HybrisOrderDetailsRes.appliedProductPromotions == null);
		System.assert(objB2C_HybrisOrderDetailsRes.calculated == null);
		System.assert(objB2C_HybrisOrderDetailsRes.code == null);
		System.assert(objB2C_HybrisOrderDetailsRes.deliveryAddress == null);
		System.assert(objB2C_HybrisOrderDetailsRes.deliveryCost == null);
		System.assert(objB2C_HybrisOrderDetailsRes.deliveryItemsQuantity == null);
		System.assert(objB2C_HybrisOrderDetailsRes.deliveryMode == null);
		System.assert(objB2C_HybrisOrderDetailsRes.deliveryOrderGroups == null);
		System.assert(objB2C_HybrisOrderDetailsRes.entries == null);
		System.assert(objB2C_HybrisOrderDetailsRes.guid == null);
		System.assert(objB2C_HybrisOrderDetailsRes.net == null);
		System.assert(objB2C_HybrisOrderDetailsRes.orderDiscounts == null);
		System.assert(objB2C_HybrisOrderDetailsRes.paymentInfo == null);
		System.assert(objB2C_HybrisOrderDetailsRes.pickupItemsQuantity == null);
		System.assert(objB2C_HybrisOrderDetailsRes.productDiscounts == null);
		System.assert(objB2C_HybrisOrderDetailsRes.site == null);
		System.assert(objB2C_HybrisOrderDetailsRes.store == null);
		System.assert(objB2C_HybrisOrderDetailsRes.subTotal == null);
		System.assert(objB2C_HybrisOrderDetailsRes.totalDiscounts == null);
		System.assert(objB2C_HybrisOrderDetailsRes.totalItems == null);
		System.assert(objB2C_HybrisOrderDetailsRes.totalPrice == null);
		System.assert(objB2C_HybrisOrderDetailsRes.totalPriceWithTax == null);
		System.assert(objB2C_HybrisOrderDetailsRes.totalTax == null);
		System.assert(objB2C_HybrisOrderDetailsRes.user == null);
		System.assert(objB2C_HybrisOrderDetailsRes.consignments == null);
		System.assert(objB2C_HybrisOrderDetailsRes.created == null);
		System.assert(objB2C_HybrisOrderDetailsRes.guestCustomer == null);
		System.assert(objB2C_HybrisOrderDetailsRes.status == null);
		System.assert(objB2C_HybrisOrderDetailsRes.statusDisplay == null);
		System.assert(objB2C_HybrisOrderDetailsRes.unconsignedEntries == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.User objUser = new B2C_HybrisOrderDetailsRes.User(System.JSON.createParser(json));
		System.assert(objUser != null);
		System.assert(objUser.name == null);
		System.assert(objUser.uid == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.ConsumedEntries objConsumedEntries = new B2C_HybrisOrderDetailsRes.ConsumedEntries(System.JSON.createParser(json));
		System.assert(objConsumedEntries != null);
		System.assert(objConsumedEntries.adjustedUnitPrice == null);
		System.assert(objConsumedEntries.orderEntryNumber == null);
		System.assert(objConsumedEntries.quantity == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.ProductDiscounts objProductDiscounts = new B2C_HybrisOrderDetailsRes.ProductDiscounts(System.JSON.createParser(json));
		System.assert(objProductDiscounts != null);
		System.assert(objProductDiscounts.currencyIso == null);
		System.assert(objProductDiscounts.formattedValue == null);
		System.assert(objProductDiscounts.priceType == null);
		System.assert(objProductDiscounts.value == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.DeliveryAddress objDeliveryAddress = new B2C_HybrisOrderDetailsRes.DeliveryAddress(System.JSON.createParser(json));
		System.assert(objDeliveryAddress != null);
		System.assert(objDeliveryAddress.country == null);
		System.assert(objDeliveryAddress.firstName == null);
		System.assert(objDeliveryAddress.houseNumber == null);
		System.assert(objDeliveryAddress.id == null);
		System.assert(objDeliveryAddress.lastName == null);
		System.assert(objDeliveryAddress.line1 == null);
		System.assert(objDeliveryAddress.phone1 == null);
		System.assert(objDeliveryAddress.postalCode == null);
		System.assert(objDeliveryAddress.town == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.DeliveryCost objDeliveryCost = new B2C_HybrisOrderDetailsRes.DeliveryCost(System.JSON.createParser(json));
		System.assert(objDeliveryCost != null);
		System.assert(objDeliveryCost.currencyIso == null);
		System.assert(objDeliveryCost.formattedValue == null);
		System.assert(objDeliveryCost.priceType == null);
		System.assert(objDeliveryCost.value == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.Product objProduct = new B2C_HybrisOrderDetailsRes.Product(System.JSON.createParser(json));
		System.assert(objProduct != null);
		System.assert(objProduct.availableForPickup == null);
		System.assert(objProduct.code == null);
		System.assert(objProduct.purchasable == null);
		System.assert(objProduct.stock == null);
		System.assert(objProduct.url == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.Product_Z objProduct_Z = new B2C_HybrisOrderDetailsRes.Product_Z(System.JSON.createParser(json));
		System.assert(objProduct_Z != null);
		System.assert(objProduct_Z.availableForPickup == null);
		System.assert(objProduct_Z.code == null);
		System.assert(objProduct_Z.name == null);
		System.assert(objProduct_Z.purchasable == null);
		System.assert(objProduct_Z.stock == null);
		System.assert(objProduct_Z.url == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.DeliveryOrderGroups objDeliveryOrderGroups = new B2C_HybrisOrderDetailsRes.DeliveryOrderGroups(System.JSON.createParser(json));
		System.assert(objDeliveryOrderGroups != null);
		System.assert(objDeliveryOrderGroups.entries == null);
		System.assert(objDeliveryOrderGroups.totalPriceWithTax == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.UnconsignedEntries objUnconsignedEntries = new B2C_HybrisOrderDetailsRes.UnconsignedEntries(System.JSON.createParser(json));
		System.assert(objUnconsignedEntries != null);
		System.assert(objUnconsignedEntries.entryNumber == null);
		System.assert(objUnconsignedEntries.product == null);
		System.assert(objUnconsignedEntries.quantity == null);
		System.assert(objUnconsignedEntries.totalPrice == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.Entries objEntries = new B2C_HybrisOrderDetailsRes.Entries(System.JSON.createParser(json));
		System.assert(objEntries != null);
		System.assert(objEntries.entryNumber == null);
		System.assert(objEntries.product == null);
		System.assert(objEntries.quantity == null);
		System.assert(objEntries.totalPrice == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.Promotion objPromotion = new B2C_HybrisOrderDetailsRes.Promotion(System.JSON.createParser(json));
		System.assert(objPromotion != null);
		System.assert(objPromotion.code == null);
		System.assert(objPromotion.enabled == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.Entries_Z objEntries_Z = new B2C_HybrisOrderDetailsRes.Entries_Z(System.JSON.createParser(json));
		System.assert(objEntries_Z != null);
		System.assert(objEntries_Z.orderEntry == null);
		System.assert(objEntries_Z.quantity == null);
		System.assert(objEntries_Z.shippedQuantity == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.AppliedOrderPromotions objAppliedOrderPromotions = new B2C_HybrisOrderDetailsRes.AppliedOrderPromotions(System.JSON.createParser(json));
		System.assert(objAppliedOrderPromotions != null);
		System.assert(objAppliedOrderPromotions.description == null);
		System.assert(objAppliedOrderPromotions.promotion == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.AppliedProductPromotions objAppliedProductPromotions = new B2C_HybrisOrderDetailsRes.AppliedProductPromotions(System.JSON.createParser(json));
		System.assert(objAppliedProductPromotions != null);
		System.assert(objAppliedProductPromotions.consumedEntries == null);
		System.assert(objAppliedProductPromotions.description == null);
		System.assert(objAppliedProductPromotions.promotion == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.TotalPrice objTotalPrice = new B2C_HybrisOrderDetailsRes.TotalPrice(System.JSON.createParser(json));
		System.assert(objTotalPrice != null);
		System.assert(objTotalPrice.currencyIso == null);
		System.assert(objTotalPrice.value == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.Country objCountry = new B2C_HybrisOrderDetailsRes.Country(System.JSON.createParser(json));
		System.assert(objCountry != null);
		System.assert(objCountry.isocode == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.DeliveryMode objDeliveryMode = new B2C_HybrisOrderDetailsRes.DeliveryMode(System.JSON.createParser(json));
		System.assert(objDeliveryMode != null);
		System.assert(objDeliveryMode.code == null);
		System.assert(objDeliveryMode.deliveryCost == null);
		System.assert(objDeliveryMode.description == null);
		System.assert(objDeliveryMode.name == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		B2C_HybrisOrderDetailsRes.Stock objStock = new B2C_HybrisOrderDetailsRes.Stock(System.JSON.createParser(json));
		System.assert(objStock != null);
	}
}