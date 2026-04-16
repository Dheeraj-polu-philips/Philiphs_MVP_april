/*
  This wrapper class is used to set the consumer product data values of the Jainrain System.
*/

public class WC_JanrainProductDataWrapper {

    public String userUuid {get;set;}
    public String productId {get;set;}
    public String purchased {get;set;}
    public String contractNumber {get;set;}
    public String registrationDate {get;set;}
    public Integer extendedWarrantyMonths {get;set;}
    public Boolean warrantyIsExpired {get;set;}
    public String extendedWarrantyExpires {get;set;}
    public String lastSolicitDate {get;set;}
    public String statusDetails {get;set;} // Added for the Bug 3874514
}