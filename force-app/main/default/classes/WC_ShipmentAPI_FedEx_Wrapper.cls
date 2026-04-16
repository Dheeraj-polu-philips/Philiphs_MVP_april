public class WC_ShipmentAPI_FedEx_Wrapper {
   public AccountNumber2 accountNumber{get; set;}
   public String labelResponseOptions{get; set;}
   public RequestedShipment requestedShipment{get; set;}
   public class RequestedShipment {
      public Boolean blockInsightVisibility{get; set;}
      public LabelSpecification labelSpecification{get; set;}
      public String packagingType{get; set;}
      public String pickupType{get; set;}
      public List<Recipients> recipients{get; set;}
      public List<RequestedPackageLineItems> requestedPackageLineItems{get; set;}
      public String serviceType{get; set;}
      public Date shipDatestamp{get; set;}
      public ShipmentSpecialServices shipmentSpecialServices{get; set;}
      public Shipper shipper{get; set;}
      public ShippingChargesPayment shippingChargesPayment{get; set;}
      public customsClearanceDetail customsClearanceDetail{get; set;}
 
   }
   public class Shipper {
      public Address address{get; set;}
      public Contact contact{get; set;}
   }
   public class Contact {
      public String companyName{get; set;}
      public String personName{get; set;}
      public String phoneNumber{get; set;}
   }
   public class Address {
      public String city{get; set;}
      public String countryCode{get; set;}
      public String postalCode{get; set;}
      public String stateOrProvinceCode{get; set;}
      public List<String> streetLines{get; set;}
   }
   public class Recipients {
      public Address2 address{get; set;}
      public Contact2 contact{get; set;}
   }
   public class Contact2 {
      public String companyName{get; set;}
      public String personName{get; set;}
      public String phoneNumber{get; set;}
   }
   public class Address2 {
      public String city{get; set;}
      public String countryCode{get; set;}
      public String postalCode{get; set;}
      public String stateOrProvinceCode{get; set;}
      public List<String> streetLines{get; set;}
   }
   public class ShippingChargesPayment {
      public String paymentType{get; set;}
      public Payor payor{get; set;}
   }
   public class Payor {
      public ResponsibleParty responsibleParty{get; set;}
   }
   public class ResponsibleParty {
      public AccountNumber accountNumber{get; set;}
   }
   public class AccountNumber {
      public String value{get; set;}
   }
   public class ShipmentSpecialServices {
      public ReturnShipmentDetail returnShipmentDetail{get; set;}
      public List<String> specialServiceTypes{get; set;}
   }
   public class ReturnShipmentDetail {
      public String returnType{get; set;}
      public Rma rma{get; set;}
   }
   public class Rma {
      public String reason{get; set;}
   }
   public class LabelSpecification { 
      public String imageType{get; set;}
      public String labelStockType{get; set;}
   }
   public class RequestedPackageLineItems {
      public Weight weight{get; set;}
   }
   public class Weight {
      public String units{get; set;}
      public decimal value{get; set;}
   }
   public class AccountNumber2 {
      public String Test{get; set;}
      public String value{get; set;}
   }
    public class customsClearanceDetail{
        public CommercialInvoice  commercialInvoice{get; set;}
        public  CustomsOption    customsOption{get; set;}
        public  List<Commodities>    commodities{get; set;}
        public TotalCustomsValue    totalCustomsValue{get; set;}
            
            }
    public class CommercialInvoice{
        public string shipmentPurpose{get; set;}
        public string specialInstructions{get; set;}
    }
    public class CustomsOption{
        public string type{get; set;}
        
    }
    public class Commodities{
        public string description{get; set;}
        public string countryOfManufacture{get; set;}
        public string quantity{get; set;}
        public string quantityUnits{get; set;}
        public Weight weight{get; set;}
    }
    public class TotalCustomsValue{
        public decimal amount{get; set;}
        public string curr{get; set;}
        
    }
   }