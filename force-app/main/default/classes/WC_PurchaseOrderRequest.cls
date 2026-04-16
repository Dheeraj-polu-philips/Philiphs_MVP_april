public class WC_PurchaseOrderRequest {
    public APIHeader APIHeader;
    public PurchaseOrder PurchaseOrder;
    
    public WC_PurchaseOrderRequest() {
        this.APIHeader = new APIHeader();
        this.PurchaseOrder = new PurchaseOrder();
    }

    public class APIHeader {
        public String correlationId;
        public String recordName;
        public String recordId;
        public String consumer;
        public String provider;
        public String consumerTimestamp;
        public String testMode;
        public String info1;
        public String info2;
        public String info3;
    }

    public class PurchaseOrderHeader {
        public String PurchaseOrderNumber;
        public String CompanyCode;
        public String DocumentType;
        public String Vendor;
        public String PurchaseOrganization;
        public String PurchaseGroup;
        public String CurrencyCode;
        public String ReimbursementIdentification;
    }

    public class PurchaseOrderItem {
        public String PurchaseOrderItemNumber;
        public String MaterialIdentification;
        public String PurchasePlant;
        public Decimal Quantity;
        public Decimal NetPrice;
        public String AccountAssignmentCategory;
        public string Distribution;
        public String GoodsReceipt;
        public String Measure;
        public String InvoiceReceipt;
    }

    public class OrderItemAccountAssignment {
        public String PurchaseOrderItemNumber;
        public Decimal SequenceNumber;
        public Decimal Value;
        public String GeneralLedgerAccount;
        public String BusinessArea;
        public String ItemNumber;
        public String OrderLineSchedule;
        public String GoodsReceiptCountry;
        public String MainArticleGroup;
        public String FunctonalArea;
        public String segment;
    }

    public class PurchaseOrder {
        public PurchaseOrderHeader PurchaseOrderHeader;
        public List<WC_PurchaseOrderRequest.PurchaseOrderItem> PurchaseOrderItem;
        public List<WC_PurchaseOrderRequest.OrderItemAccountAssignment> OrderItemAccountAssignment;
        
        public PurchaseOrder() {
            this.PurchaseOrderHeader = new PurchaseOrderHeader();
            this.PurchaseOrderItem = new List<WC_PurchaseOrderRequest.PurchaseOrderItem>();
            this.OrderItemAccountAssignment = new List<WC_PurchaseOrderRequest.OrderItemAccountAssignment>();
        }
    }
}