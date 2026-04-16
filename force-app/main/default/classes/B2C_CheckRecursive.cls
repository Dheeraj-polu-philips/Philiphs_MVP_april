/**
@Classname :      B2C_UpdateCaseAlertMessage
@Description :    This class is written to prevent recursion
@Author:           Anurag Singh NS
@last Modified:  17-June-2021 by Srijan Saurya (US1409956 - Conversion and insert/update of fields coming form Genesys in interation details on Task)
**/
public Class B2C_CheckRecursive {
    
    public static boolean StopTrigger = true;
    private static boolean run = true;
    public static boolean stopeBeforeUpdatecase = true;
    private static boolean isemailCheck=true;
    private static boolean IsFraudConsumer=true;
    public static boolean TNTexecuteonce=true;
    private static boolean isCaseRecursive=true;
    private static boolean isCheckSMSOpenMarket=true;
    private static boolean isproductRecursive=true;
    //SOQL Optimization
    private static boolean isRecursivenonComplianceService=true;
    private static boolean isRecursivevalidateServiceRoleMultiSelectPickLists=true;
    //Added for B2C_ActivityInteractionDetails 17-June-2021 by Srijan (US1409956)
    public static Boolean isActivityFirstTime = True;
    
    public static boolean runOnce(){
        if(run){
            run=false;
            return true;
        }else{
            return run;
        }
    }
    public static boolean sendEmailRecursiveCheck(){
        if(isemailCheck){
            isemailCheck=false;
            return true;
        }else{
            return isemailCheck;
        }
    }
    
    /*
@Description: Checks Recursiveness of B2C_FraudComsumerAlertService Class
@Param :      void
@Return:      Boolean.

*/
    public static boolean fraudConsumerRecursiveCheck(){
        if(IsFraudConsumer){
            IsFraudConsumer=false;
            return true;
        }else{
            return IsFraudConsumer;
        }
    }
    /*
@Description: Checks Recursiveness of B2C_SendSMSWorkOrderService Class
@Param :      void
@Return:      Boolean.

*/
    public static boolean sendSMSOpenMarketRecursiveCheck(){
        if(isCheckSMSOpenMarket){
            isCheckSMSOpenMarket=false;
            return true;
        }else{
            return isCheckSMSOpenMarket;
        }
    }
    /*
@Description: Checks Recursiveness in case trigger
@Param :      void
@Return:      Boolean.

*/
    public static boolean caseTriggerRecursiveCheck(){
        if(isCaseRecursive){
            isCaseRecursive=false;
            return true;
        }else{
            return isCheckSMSOpenMarket;
        }
    }
    /*
@Description: Checks Recursiveness on Product2trigger
@Param :      void
@Return:      Boolean.

*/
    public static boolean product2TriggerRecursiveCheck(){
        if(isproductRecursive) {
            isCaseRecursive=false;
            return true;
        }else{
            return isproductRecursive;
        }
    }
    
    /*
@Description: Checks Recursiveness on checkRecursivenonComplianceService method
@Return:      Boolean.
*/
    public static boolean checkRecursivenonComplianceService(){
        if(isRecursivenonComplianceService){
            isRecursivenonComplianceService=false;
            return true;
        }else{
            return isRecursivenonComplianceService;
        }
    }
    
    /*
@Description: Checks Recursiveness on checkRecursivenonServiceRoleMultiPicklist method
@Return:      Boolean.
*/
    public static boolean checkRecursivenonServiceRoleMultiPicklist(){
        if(isRecursivevalidateServiceRoleMultiSelectPickLists){
            isRecursivevalidateServiceRoleMultiSelectPickLists=false;
            return true;
        }else{
            return isRecursivevalidateServiceRoleMultiSelectPickLists;
        }
    }
}