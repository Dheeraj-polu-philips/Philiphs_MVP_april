/**===================================================================================
* @Class :           WC_AccountTriggerHandler
* @Author :          Mayank Agarwal
* @Version :         1.0
* @description :     AccountTriggerHandler Class 
* @Created Date :    19-Aug-2024
* @Iteration :       1
* @Date Modified            Modified By             Description of the update
________________________________________________________________________________
  19 Aug 2024               LTIMindtree           First Version (MVP 1.0)
==================================================================================*/

public class WC_AccountTriggerHandler{
    
    public List<Account> lstOldAccountRecs{get;set;}
    public List<Account> lstNewAccountRecs{get;set;}
    public Map<Id,Account> mapIdToOldAccountRecs{get;set;}
    public Map<Id,Account> mapIdToNewAccountRecs{get;set;}
    
    /**
      * @description : Constructor
      * @param : N/A
      * @return : N/A
    */
   
    public WC_AccountTriggerHandler(){
        lstOldAccountRecs=new List<Account>();
        lstNewAccountRecs=new List<Account>();
        mapIdToOldAccountRecs=new Map<Id,Account>();
        mapIdToNewAccountRecs=new Map<Id,Account>();
    }
    
    /**
     * @description : Method use to call 'autoCreateUpdateClaimer' method to create Claimer records
     * @param : List<Account> lstNewAccountRecs, List<Account> lstOldAccountRecs
     * @return : void
    */
    
    public static void createupdateClaimerRecs(List<Account> lstNewAccountRecs, List<Account> lstOldAccountRecs){ // Added List<Account> lstOldAccountRecs for 3595600
        WC_AutoCreateClaimerController new_WC_AutoCreateClaimerController=new WC_AutoCreateClaimerController();
        new_WC_AutoCreateClaimerController.autoCreateUpdateClaimer(lstNewAccountRecs, lstOldAccountRecs); // Added lstOldAccountRecs for 3595600
    }
    
}