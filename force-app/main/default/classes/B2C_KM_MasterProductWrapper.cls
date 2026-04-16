public class B2C_KM_MasterProductWrapper {

    public Master_Product__c masterProduct{get; set;}
    public Boolean isSelected{get; set;}

    public B2C_KM_MasterProductWrapper (Master_Product__c masterProduct) {
        this.masterProduct= masterProduct;
        isSelected = false;
    }
}