/*===================================================================================
* Class :           WC_WrapperForPO
* Author :          Nancy Gopale
* Version :         1.0
* Description :     wrapper class for PO
* Created Date :    09 March 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  			               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
public class WC_WrapperForPO {
    public Decimal value1;
    public Decimal value2;
    public Decimal value3;
    public Decimal value4;
 
    // Constructor to initialize values
    public WC_WrapperForPO(Decimal v1, Decimal v2, Decimal v3, Decimal v4) {
        this.value1 = v1;
        this.value2 = v2;
        this.value3 = v3;
        this.value4 = v4;
    }
 
    // Method to sum values with another SalesData object
    public void addValues(WC_WrapperForPO other) {
        this.value1 += other.value1;
        this.value2 += other.value2;
        this.value3 += other.value3;
        this.value4 += other.value4;
    }
 
    // Method to return as string for debugging
    public override String toString() {
        return 'Value1=' + value1 + ', Value2=' + value2 + ', Value3=' + value3 + ', Value4=' + value4;
    }
}