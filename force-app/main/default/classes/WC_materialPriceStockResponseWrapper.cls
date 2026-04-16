/*===================================================================================
* Class :           WC_materialPriceStockResponseWrapper 
* Author :          Gaurav Sharma
* Version :         1.0
* Description :     3020288 - Callout class for Material Price Stock to get the response and update in Claim Item and Price Book
* Created Date :    27-May-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/



public class WC_materialPriceStockResponseWrapper {
    public apiHeaderResponseWrapper APIHeader {get;set;}
    public materialInfoResponseWrapper Material {get;set;}
    public List<priceResponseWrapper> Price {get;set;} 
    public stockResponseWrapper Stock {get;set;} 
    
    public class apiHeaderResponseWrapper {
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
    
    public class materialInfoResponseWrapper {
        public String DeterminedMaterialNumber;
        public String DeterminedMaterialDescription;        
    }
    
    public class priceResponseWrapper {
        public String ConditionType;
        public String PriceCurrency;
        public String NumberOfUnits;
        public String UnitType;
        public String AmountValue;
        public String value;     
    }
    
    public class stockResponseWrapper {
        public String AvailabilityDate;
        public String AvailabilityQuantity;            
    }
}