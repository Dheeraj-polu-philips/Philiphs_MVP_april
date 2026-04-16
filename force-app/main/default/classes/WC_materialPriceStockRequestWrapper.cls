/*===================================================================================
* Class :           WC_materialPriceStockResponseWrapper 
* Author :          Gaurav Sharma
* Version :         1.0
* Description :     3020288 - Callout class for Material Price Stock to get the response and update in Claim Item and Price Book
* Created Date :    27-May-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/


public class WC_materialPriceStockRequestWrapper {
        public apiHeaderRequestWrapper APIHeader {get;set;}
        public materialInfoRequestWrapper MaterialInfo {get;set;}

    public class apiHeaderRequestWrapper {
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

    public class materialInfoRequestWrapper {
        public String CustomerNumber;
        public String OrderType;
        public String SalesOrganisation;
        public String DistributionChannel;
        public String Division;
        public String BasicMaterialNumber;
        public String CurrencyValue;
        public conditionTypeRequestWrapper ConditionType;
        public String Plant;
        public String StorageLocation;
    }

    public class conditionTypeRequestWrapper {
        public String NetPriceConditionType;
        public String ListPriceConditionType;
        public String InterCompanyCostConditions;
        public String FactoryCostPriceConditions;
        public String ConsumerAdvicePriceCostConditions;
    }
}