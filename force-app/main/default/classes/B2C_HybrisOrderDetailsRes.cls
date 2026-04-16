/**
@Classname :       B2C_HybrisOrderDetailsRes
@Description :     This class is written to parse the response recieved for order details as JSON to apex wrapper.
@Author:           Anjali Shukla
@Last Modified:    14/09/2017
**/
public class B2C_HybrisOrderDetailsRes {
	public static void consumeObject(JSONParser parser) {
		Integer depth = 0;
		do {
			JSONToken curr = parser.getCurrentToken();
			if (curr == JSONToken.START_OBJECT || 
				curr == JSONToken.START_ARRAY) {
				depth++;
			} else if (curr == JSONToken.END_OBJECT ||
				curr == JSONToken.END_ARRAY) {
				depth--;
			}
		} while (depth > 0 && parser.nextToken() != null);
	}

	public class PaymentInfo {
		public DeliveryAddress billingAddress {get;set;} 
		public Boolean defaultPayment {get;set;} 
		public Boolean saved {get;set;} 

		public PaymentInfo(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'billingAddress') {
							billingAddress = new DeliveryAddress(parser);
						} else if (text == 'defaultPayment') {
							defaultPayment = parser.getBooleanValue();
						} else if (text == 'saved') {
							saved = parser.getBooleanValue();
						} else {
							System.debug(LoggingLevel.WARN, 'PaymentInfo consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Consignments {
		public String code {get;set;} 
		public List<Entries_Z> entries {get;set;} 
		public DeliveryAddress shippingAddress {get;set;} 
		public String status {get;set;} 
		public String statusDate {get;set;} 
		public String trackingID {get;set;} 
        public String ordertrackUrl {get;set;} 

		public Consignments(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'code') {
							code = parser.getText();
						} else if (text == 'entries') {
							entries = new List<Entries_Z>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								entries.add(new Entries_Z(parser));
							}
						} else if (text == 'shippingAddress') {
							shippingAddress = new DeliveryAddress(parser);
						} else if (text == 'status') {
							status = parser.getText();
						} else if (text == 'statusDate') {
							statusDate = parser.getText();
						} else if (text == 'trackingID') {
							trackingID = parser.getText();
						}else if (text == 'ordertrackUrl') {
							ordertrackUrl = parser.getText();
						}else {
							System.debug(LoggingLevel.WARN, 'Consignments consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class B2C_HybrisOrderDetails {
		public String type_Z {get;set;} // in json: type
		public List<AppliedOrderPromotions> appliedOrderPromotions {get;set;} 
		public List<AppliedProductPromotions> appliedProductPromotions {get;set;} 
		public List<AppliedVouchers> appliedVouchers {get;set;} 
		public Boolean calculated {get;set;} 
		public String code {get;set;} 
		public DeliveryAddress deliveryAddress {get;set;} 
		public DeliveryCost deliveryCost {get;set;} 
		public Integer deliveryItemsQuantity {get;set;} 
		public DeliveryMode deliveryMode {get;set;} 
		public List<DeliveryOrderGroups> deliveryOrderGroups {get;set;} 
		public List<Entries> entries {get;set;} 
		public String guid {get;set;} 
		public Boolean net {get;set;} 
		public DeliveryCost orderDiscounts {get;set;} 
		public PaymentInfo paymentInfo {get;set;} 
		public Integer pickupItemsQuantity {get;set;} 
		public ProductDiscounts productDiscounts {get;set;} 
		public String site {get;set;} 
		public String store {get;set;} 
		public ProductDiscounts subTotal {get;set;} 
		public DeliveryCost totalDiscounts {get;set;} 
		public Integer totalItems {get;set;} 
		public ProductDiscounts totalPrice {get;set;} 
		public ProductDiscounts totalPriceWithTax {get;set;} 
		public DeliveryCost totalTax {get;set;} 
		public User user {get;set;} 
		public List<Consignments> consignments {get;set;} 
		public String created {get;set;} 
		public Boolean guestCustomer {get;set;} 
	//	public String ordertrackUrl {get;set;} 
		public String status {get;set;} 
		public String statusDisplay {get;set;} 
		public List<UnconsignedEntries> unconsignedEntries {get;set;} 

		public B2C_HybrisOrderDetails(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'type') {
							type_Z = parser.getText();
						} else if (text == 'appliedOrderPromotions') {
							appliedOrderPromotions = new List<AppliedOrderPromotions>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								appliedOrderPromotions.add(new AppliedOrderPromotions(parser));
							}
						} else if (text == 'appliedProductPromotions') {
							appliedProductPromotions = new List<AppliedProductPromotions>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								appliedProductPromotions.add(new AppliedProductPromotions(parser));
							}
						} else if (text == 'appliedVouchers') {
							appliedVouchers = new List<AppliedVouchers>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								appliedVouchers.add(new AppliedVouchers(parser));
							}
						} else if (text == 'calculated') {
							calculated = parser.getBooleanValue();
						} else if (text == 'code') {
							code = parser.getText();
						} else if (text == 'deliveryAddress') {
							deliveryAddress = new DeliveryAddress(parser);
						} else if (text == 'deliveryCost') {
							deliveryCost = new DeliveryCost(parser);
						} else if (text == 'deliveryItemsQuantity') {
							deliveryItemsQuantity = parser.getIntegerValue();
						} else if (text == 'deliveryMode') {
							deliveryMode = new DeliveryMode(parser);
						} else if (text == 'deliveryOrderGroups') {
							deliveryOrderGroups = new List<DeliveryOrderGroups>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								deliveryOrderGroups.add(new DeliveryOrderGroups(parser));
							}
						} else if (text == 'entries') {
							entries = new List<Entries>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								entries.add(new Entries(parser));
							}
						} else if (text == 'guid') {
							guid = parser.getText();
						} else if (text == 'net') {
							net = parser.getBooleanValue();
						} else if (text == 'orderDiscounts') {
							orderDiscounts = new DeliveryCost(parser);
						} else if (text == 'paymentInfo') {
							paymentInfo = new PaymentInfo(parser);
						} else if (text == 'pickupItemsQuantity') {
							pickupItemsQuantity = parser.getIntegerValue();
						} else if (text == 'productDiscounts') {
							productDiscounts = new ProductDiscounts(parser);
						} else if (text == 'site') {
							site = parser.getText();
						} else if (text == 'store') {
							store = parser.getText();
						} else if (text == 'subTotal') {
							subTotal = new ProductDiscounts(parser);
						} else if (text == 'totalDiscounts') {
							totalDiscounts = new DeliveryCost(parser);
						} else if (text == 'totalItems') {
							totalItems = parser.getIntegerValue();
						} else if (text == 'totalPrice') {
							totalPrice = new ProductDiscounts(parser);
						} else if (text == 'totalPriceWithTax') {
							totalPriceWithTax = new ProductDiscounts(parser);
						} else if (text == 'totalTax') {
							totalTax = new DeliveryCost(parser);
						} else if (text == 'user') {
							user = new User(parser);
						} else if (text == 'consignments') {
							consignments = new List<Consignments>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								consignments.add(new Consignments(parser));
							}
						} else if (text == 'created') {
							created = parser.getText();
						} else if (text == 'guestCustomer') {
							guestCustomer = parser.getBooleanValue();
					/*	} else if (text == 'ordertrackUrl') {
							ordertrackUrl = parser.getText();*/
						} else if (text == 'status') {
							status = parser.getText();
						} else if (text == 'statusDisplay') {
							statusDisplay = parser.getText();
						} else if (text == 'unconsignedEntries') {
							unconsignedEntries = new List<UnconsignedEntries>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								unconsignedEntries.add(new UnconsignedEntries(parser));
							}
						} else {
							System.debug(LoggingLevel.WARN, 'B2C_HybrisOrderDetailsRes consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class User {
		public String name {get;set;} 
		public String uid {get;set;} 
        public String janrainUUID {get;set;}

		public User(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'name') {
							name = parser.getText();
						} else if (text == 'uid') {
							uid = parser.getText();
                        }    else if (text == 'janrainUUID') {
							janrainUUID = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'User consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class ConsumedEntries {
		public Integer adjustedUnitPrice {get;set;} 
		public Integer orderEntryNumber {get;set;} 
		public Integer quantity {get;set;} 

		public ConsumedEntries(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'adjustedUnitPrice') {
							adjustedUnitPrice = parser.getIntegerValue();
						} else if (text == 'orderEntryNumber') {
							orderEntryNumber = parser.getIntegerValue();
						} else if (text == 'quantity') {
							quantity = parser.getIntegerValue();
						} else {
							System.debug(LoggingLevel.WARN, 'ConsumedEntries consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class ProductDiscounts {
		public String currencyIso {get;set;} 
		public String formattedValue {get;set;} 
		public String priceType {get;set;} 
		public Integer value {get;set;} 

		public ProductDiscounts(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'currencyIso') {
							currencyIso = parser.getText();
						} else if (text == 'formattedValue') {
							formattedValue = parser.getText();
						} else if (text == 'priceType') {
							priceType = parser.getText();
						} else if (text == 'value') {
							value = parser.getIntegerValue();
						} else {
							System.debug(LoggingLevel.WARN, 'ProductDiscounts consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class DeliveryAddress {
		public Country country {get;set;} 
		public String firstName {get;set;} 
		public String houseNumber {get;set;} 
		public String id {get;set;} 
		public String lastName {get;set;} 
		public String line1 {get;set;} 
		public String phone1 {get;set;} 
		public String postalCode {get;set;} 
        public Country region {get;set;} 
		public String town {get;set;} 

		public DeliveryAddress(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'country') {
							country = new Country(parser);
						} else if (text == 'firstName') {
							firstName = parser.getText();
						} else if (text == 'houseNumber') {
							houseNumber = parser.getText();
						} else if (text == 'id') {
							id = parser.getText();
						} else if (text == 'lastName') {
							lastName = parser.getText();
						} else if (text == 'line1') {
							line1 = parser.getText();
						} else if (text == 'phone1') {
							phone1 = parser.getText();
						} else if (text == 'postalCode') {
							postalCode = parser.getText();
                        } else if (text == 'region') {
							region = new Country(parser);
						} else if (text == 'town') {
							town = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'DeliveryAddress consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class DeliveryCost {
		public String currencyIso {get;set;} 
		public String formattedValue {get;set;} 
		public String priceType {get;set;} 
		public Double value {get;set;} 

		public DeliveryCost(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'currencyIso') {
							currencyIso = parser.getText();
						} else if (text == 'formattedValue') {
							formattedValue = parser.getText();
						} else if (text == 'priceType') {
							priceType = parser.getText();
						} else if (text == 'value') {
							value = parser.getDoubleValue();
						} else {
							System.debug(LoggingLevel.WARN, 'DeliveryCost consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Product {
		public Boolean availableForPickup {get;set;} 
		public String code {get;set;} 
        public String name {get;set;}
		public Boolean purchasable {get;set;} 
		public Stock stock {get;set;} 
		public String url {get;set;} 

		public Product(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'availableForPickup') {
							availableForPickup = parser.getBooleanValue();
						} else if (text == 'code') {
							code = parser.getText();
                        } else if (text == 'name') {
							name = parser.getText();
						} else if (text == 'purchasable') {
							purchasable = parser.getBooleanValue();
						} else if (text == 'stock') {
							stock = new Stock(parser);
						} else if (text == 'url') {
							url = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Product consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class AppliedVouchers {
		public String code {get;set;} 
		public String name {get;set;} 
		public Integer value {get;set;} 

		public AppliedVouchers(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'code') {
							code = parser.getText();
						} else if (text == 'name') {
							name = parser.getText();
						} else if (text == 'value') {
							value = parser.getIntegerValue();
						} else {
							System.debug(LoggingLevel.WARN, 'AppliedVouchers consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Product_Z {
		public Boolean availableForPickup {get;set;} 
		public String code {get;set;} 
		public String name {get;set;} 
		public Boolean purchasable {get;set;} 
		public Stock stock {get;set;} 
		public String url {get;set;} 

		public Product_Z(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'availableForPickup') {
							availableForPickup = parser.getBooleanValue();
						} else if (text == 'code') {
							code = parser.getText();
						} else if (text == 'name') {
							name = parser.getText();
						} else if (text == 'purchasable') {
							purchasable = parser.getBooleanValue();
						} else if (text == 'stock') {
							stock = new Stock(parser);
						} else if (text == 'url') {
							url = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Product_Z consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class DeliveryOrderGroups {
		public List<Entries> entries {get;set;} 
		public DeliveryCost totalPriceWithTax {get;set;} 

		public DeliveryOrderGroups(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'entries') {
							entries = new List<Entries>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								entries.add(new Entries(parser));
							}
						} else if (text == 'totalPriceWithTax') {
							totalPriceWithTax = new DeliveryCost(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'DeliveryOrderGroups consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class UnconsignedEntries {
		public Integer entryNumber {get;set;} 
		public Product_Z product {get;set;} 
		public Integer quantity {get;set;} 
		public TotalPrice totalPrice {get;set;} 

		public UnconsignedEntries(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'entryNumber') {
							entryNumber = parser.getIntegerValue();
						} else if (text == 'product') {
							product = new Product_Z(parser);
						} else if (text == 'quantity') {
							quantity = parser.getIntegerValue();
						} else if (text == 'totalPrice') {
							totalPrice = new TotalPrice(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'UnconsignedEntries consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Entries {
		public Integer entryNumber {get;set;} 
		public Product product {get;set;} 
		public Integer quantity {get;set;} 
		public TotalPrice totalPrice {get;set;} 

		public Entries(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'entryNumber') {
							entryNumber = parser.getIntegerValue();
						} else if (text == 'product') {
							product = new Product(parser);
						} else if (text == 'quantity') {
							quantity = parser.getIntegerValue();
						} else if (text == 'totalPrice') {
							totalPrice = new TotalPrice(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Entries consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Promotion {
		public String code {get;set;} 
		public Boolean enabled {get;set;} 

		public Promotion(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'code') {
							code = parser.getText();
						} else if (text == 'enabled') {
							enabled = parser.getBooleanValue();
						} else {
							System.debug(LoggingLevel.WARN, 'Promotion consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Entries_Z {
		public Entries orderEntry {get;set;} 
		public Integer quantity {get;set;} 
		public Integer shippedQuantity {get;set;} 

		public Entries_Z(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'orderEntry') {
							orderEntry = new Entries(parser);
						} else if (text == 'quantity') {
							quantity = parser.getIntegerValue();
						} else if (text == 'shippedQuantity') {
							shippedQuantity = parser.getIntegerValue();
						} else {
							System.debug(LoggingLevel.WARN, 'Entries_Z consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class AppliedOrderPromotions {
		public String description {get;set;} 
		public Promotion promotion {get;set;} 

		public AppliedOrderPromotions(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'description') {
							description = parser.getText();
						} else if (text == 'promotion') {
							promotion = new Promotion(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'AppliedOrderPromotions consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class AppliedProductPromotions {
		public List<ConsumedEntries> consumedEntries {get;set;} 
		public String description {get;set;} 
		public Promotion promotion {get;set;} 

		public AppliedProductPromotions(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'consumedEntries') {
							consumedEntries = new List<ConsumedEntries>();
							while (parser.nextToken() != JSONToken.END_ARRAY) {
								consumedEntries.add(new ConsumedEntries(parser));
							}
						} else if (text == 'description') {
							description = parser.getText();
						} else if (text == 'promotion') {
							promotion = new Promotion(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'AppliedProductPromotions consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class TotalPrice {
		public String currencyIso {get;set;} 
		public Integer value {get;set;} 

		public TotalPrice(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'currencyIso') {
							currencyIso = parser.getText();
						} else if (text == 'value') {
							value = parser.getIntegerValue();
						} else {
							System.debug(LoggingLevel.WARN, 'TotalPrice consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Country {
		public String isocode {get;set;} 

		public Country(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'isocode') {
							isocode = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Country consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class DeliveryMode {
		public String code {get;set;} 
		public DeliveryCost deliveryCost {get;set;} 
		public String description {get;set;} 
		public String name {get;set;} 

		public DeliveryMode(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL) {
						if (text == 'code') {
							code = parser.getText();
						} else if (text == 'deliveryCost') {
							deliveryCost = new DeliveryCost(parser);
						} else if (text == 'description') {
							description = parser.getText();
						} else if (text == 'name') {
							name = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'DeliveryMode consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Stock {
		public Integer stockLevel {get;set;} 
		public Stock(JSONParser parser) {
			while (parser.nextToken() != JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != JSONToken.VALUE_NULL)
						{
                            if (text == 'stockLevel') {
										stockLevel = parser.getIntegerValue();
									} else {
							System.debug(LoggingLevel.WARN, 'Stock consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	
	public static B2C_HybrisOrderDetails parse(String json) {
		return new B2C_HybrisOrderDetails(System.JSON.createParser(json));
	}
}