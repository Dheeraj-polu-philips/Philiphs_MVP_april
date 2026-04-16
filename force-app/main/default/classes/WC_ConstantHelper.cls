public without sharing class WC_ConstantHelper {
    
    public static final string Provider ='WCMS';    
    public static final string OrderReason='L03';
    public static final string SalesUnit='PCE';
    public static final string OrderLineNumber='000010';
    public static final string Quantity='1';    
    public static final string lineNumber = '- Line Number :';
    public static final string stackTrace='- Stack Trace';
    //Business Rule 
    public static final string statusApproved = 'Approved';
    public static final string statusRejected = 'Rejected';
    public static final string statusTobeReviewed = 'To be Reviewed';
    public static final string statusRefused = 'Refused';
    public static final string statusAccepted = 'Accepted';
    public static final string interimStatusBRCompleted = 'Business Rules Completed';
    public static final string messagesubject = 'SalesorderCreate';

    // WC_ClaimEscalation
    public static final Integer rule1 = 2; //CreditNote
    public static final Integer rule2 = 1; //Outbound product not delivered
    public static final Integer rule3 = 3; //Inbound Not delivered
    public static final Integer rule4 = 1; // Inbound Defective not delivered
    public static final Integer rule5 = 3; // Product not received at Logistician
    public static final Integer rule6 = 3; // Goods receipt

    // WC_Utilities_ShipmentAPIResponse
    public static final string shipmentStatus = 'Shipment Completed';
        
        
    }