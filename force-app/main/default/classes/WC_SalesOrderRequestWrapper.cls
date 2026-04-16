public class WC_SalesOrderRequestWrapper {

	public class Item {
		
		 public String Name{get; set;}
        public String Premise{get; set;}
        public String Street{get; set;}
        public String region{get; set;}
        public String district{get; set;}
        public String country{get; set;}
        public String zip_code{get; set;}
        public String city{get; set;}
        public String telephone{get; set;}
        public String email{get; set;}
        public String Language{get; set;}
        public String ShipTo{get; set;}
        public String SoldTo{get; set;}
	}
  
  
	public class OrderHeaderPartners {
		public List<Item> Item{get; set;}
	}

	public APIHeader APIHeader{get; set;}
    public OrderHeader OrderHeader{get; set;}
    public OrderLine OrderLine{get; set;}
	public class OrderHeader {
		public String DocumentType{get; set;}
		public String SalesOrganisation{get; set;}
		public String DistribuitionChannel{get; set;}
		public String Division{get; set;}
		public string RequestDate{get; set;}
		public String PurchaseNumber{get; set;}
		public string PurchaseDate{get; set;}
		public String PurchaseMethod{get; set;}
		public string AssigmentNumber{get; set;}
        public string OrderReason{get; set;}
        public string ConsumerPurchaseDate;
        public string BillBlock;
		public OrderHeaderPartners OrderHeaderPartners{get; set;}
	}

	public class OrderItemsTextIn {
		public String ClaimerBatchIdentification{get; set;}
		public String ClaimerClaimIdentification{get; set;}
		public String ClaimerReference{get; set;}
        public String ClaimerIdentification{get; set;}
		public String Warranty{get; set;}
		public String EdifactReference{get; set;}
	}

    public class APIHeader {
        public String Provider{get; set;}
        public String Consumer{get; set;}
        public String CorrelationId{get; set;}
        public String RecordName{get; set;}
        public String  RecordId{get; set;}
        public string  ConsumerTimestamp{get; set;}
        public String    TestMode{get; set;}
        public String    info1{get; set;}
        public String    info2{get; set;}
        public String    info3{get; set;}
       
    }
      public String MessageSubject{get; set;}
      public String TransactionId{get; set;}

	public class OrderLine {
		public List<Item_Y> Item{get; set;}
	}

	

	public class Item_Y {
		public String OrderLineNumber{get; set;}
        public String Material{get; set;}
		public String BasicMaterial{get; set;}
		public String Plant{get; set;}
		public string Quantity{get; set;}
		public String SalesUnit{get; set;}
		public String PurchaseNumber_C{get; set;}
		public String PurchaseNumber_S{get; set;}
		public String EanNumber{get; set;}
		public String SpecialAccountAssigment{get; set;}
        public string  PriceConditionType{get; set;}
        public string PriceConditionValue{get; set;}
      public string PriceConditionUnit{get; set;} 
        public string Currencyvalue{get; set;}
       public string InternalOrder{get; set;}
		public OrderItemsTextIn OrderItemsTextIn{get; set;}
	}

	
	
}