/*****************************************************************************************************************************
* @Author  : Hrishikesh Upadhye
* @Date : 06-Aug-2025
* @Project: Oral Health care
* @Description  : This class is an utility class which contains the generic methods for OHC. 
* @Test Class : BP_UtilityTest
History
VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Hrishikesh Upadhye		06-Aug-2025		 Initial
*****************************************************************************************************************************/
public without sharing class BP_Utility {
    //this method is used to capture error log
    public static void captureErrorLog(String objName,string errDesc,string extId,String comment,String surveyId){
        BP_OHC_Error_Log__c ohcEL = new BP_OHC_Error_Log__c();
        ohcEL.BP_Object_Name__c=objName;
        ohcEL.BP_Error_Description__c=errDesc;
        ohcEL.BP_Record_External_Id__c=extId;
        ohcEL.BP_Record_Failure_Time__c= system.now();
        ohcEL.BP_Comments__c=comment;
        ohcEL.BP_Survey_Id__c = surveyId; //need for CustomerSure functionality
        insert ohcEL;
    }

}