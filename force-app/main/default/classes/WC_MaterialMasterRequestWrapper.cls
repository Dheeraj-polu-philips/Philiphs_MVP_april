/**===================================================================================
* @Class :           WC_MaterialMasterRequestWrapper 
* @Author :          Mayank Agarwal
* @Version :         1.0
* @description :     3569345 - Request Wrapper Class for Material Master
* @Created Date :    29-Jan-2025
* @Iteration :       1
* @Date Modified             Modified By             Description of the update
_________________________________________________________________________
  29-Jan-2025               LTIMindtree             Second version (MVP 1.1)
==================================================================================*/


public class WC_MaterialMasterRequestWrapper{
    /** 
    *  @description : Field use to store Material Details
    */
    public list<Material> Material{get;set;}
    
    /**
      * @description : Inner Wrapper Class to Store Material Details
    */
    
    public class Material{
        /** 
        *  @description : Field use to store Material Number
        */
        public String MaterialNo {get;set;}
        
        /** 
        *  @description : Field use to store Product
        */
        public String Product {get;set;}
        
        /** 
        *  @description : Field use to store Product Hierarchy
        */
        public String ProdHier {get;set;}
        
        /** 
        *  @description : Field use to store Model Description
        */
        public String ModelDesc {get;set;}
        
        /** 
        *  @description : Field use to store Relevant Hazardous
        */
        public String RelHaz {get;set;}
        
        /** 
        *  @description : Field use to store Material Group
        */
        public String MaterialGrp {get;set;}
        
        /** 
        *  @description : Field use to store Deletion Flag
        */
        public String DelFlag {get;set;}
        
        /** 
        *  @description : Field use to store EAN Number
        */
        public String EanNum {get;set;}
        
        /** 
        *  @description : Field use to store EAN IND
        */
        public String EanInd {get;set;}
        
        /** 
        *  @description : Field use to store EAN CAT
        */
        public String EanCat {get;set;}
        
        /** 
        *  @description : Field use to store Hazardous Material Number
        */
        public String HazMatNo {get;set;}
        
        /** 
        *  @description : Field use to store Unique PSA Number
        */
        public String UniquePSANo {get;set;}
        
        /** 
        *  @description : Field use to store Sales Organization
        */
        public String SalesOrg {get;set;}
        
        /** 
        *  @description : Field use to store D Channel
        */
        public String DChannel {get;set;}
        
        /** 
        *  @description : Field use to store Division
        */
        public String Division {get;set;}
        
        /** 
        *  @description : Field use to store D Chain Status Date
        */
        public String DChainStatusDt {get;set;}
        
        /** 
        *  @description : Field use to store D Chain Status
        */
        public String DChainStatus {get;set;}
        
        /** 
        *  @description : Field use to store Sales Unit
        */
        public String SalesUnit {get;set;}
        
        /** 
        *  @description : Field use to store PA1
        */
        public String PA1 {get;set;}
        
        /** 
        *  @description : Field use to store PA2
        */
        public String PA2 {get;set;}
        
        /** 
        *  @description : Field use to store PA3
        */
        public String PA3 {get;set;}
        
        /** 
        *  @description : Field use to store PA4
        */
        public String PA4 {get;set;}
        
        /** 
        *  @description : Field use to store PA5
        */
        public String PA5 {get;set;}
        
        /** 
        *  @description : Field use to store PA6
        */
        public String PA6 {get;set;}
        
        /** 
        *  @description : Field use to store PA7
        */
        public String PA7 {get;set;}
        
        /** 
        *  @description : Field use to store PA8
        */
        public String PA8 {get;set;}
        
        /** 
        *  @description : Field use to store PA9
        */
        public String PA9 {get;set;}
        
        /** 
        *  @description : Field use to store PA10
        */
        public String PA10 {get;set;}
        
        /** 
        *  @description : Field use to store Claimable
        */
        public String Claimable {get;set;}
        
        /** 
        *  @description : Field use to store Material Description
        */
        public String MaterialDesc {get;set;}
        
        /** 
        *  @description : Field use to store Deletion Flag D Chain
        */
        public String DelFlagDChain {get;set;}
        
        /** 
        *  @description : Field use to store Material Type
        */
        public String MatType {get;set;}
    }   
}