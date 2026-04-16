/*****************************************************************************************************************************
  @Author  : Hrishikesh Upadhye
* @Date : 27-May-2025
* @Project: Oral Health care
* @Description  : Trigger handler of BP_DedicatedFunctionalOfficeTrigger to handle validation in SFDC for OHC. 
* @Test Class : BP_DedicatedFunctionalOfficeTriggerTest
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Hrishikesh Upadhye		27-May-2025		 Initial US-3757705 Linking a contact to multiple accounts
*****************************************************************************************************************************/
public without sharing class BP_DedicatedFunctionalOfficeHandler {
    public static String timeSlot = '09:00 - 17:00 Hrs';
    public static void validationMethod(List<BP_Dedicated_Functional_Office__c> newList){
        String contactId;
        List<BP_Dedicated_Functional_Office__c> dfoList = new List<BP_Dedicated_Functional_Office__c>();
        Set<Id> officeIdSet = new Set<Id>();

        //Record instance
        BP_Dedicated_Functional_Office__c dfoInstance = newList[0];
        contactId = newList[0].BP_Associated_DP__c;
                
        //Get existing related BP_Dedicated_Functional_Office__c records
        dfoList = [Select id,BP_Associated_DP__c,BP_Office_Name__c,BP_Office_Name__r.Name,BP_Working_Days__c,BP_Working_Hours__c 
                   from BP_Dedicated_Functional_Office__c 
                   where BP_Associated_DP__c=:contactId and ID !=: dfoInstance.Id];
        for(BP_Dedicated_Functional_Office__c dfoRec: dfoList){
            officeIdSet.add(dfoRec.BP_Office_Name__c);
            if(dfoRec.BP_Office_Name__c == dfoInstance.BP_Office_Name__c &&
              	(dfoRec.BP_Working_Hours__c == dfoInstance.BP_Working_Hours__c || 
              	dfoRec.BP_Working_Hours__c == timeSlot || 
              	dfoInstance.BP_Working_Hours__c == timeSlot) ){
                dfoInstance.addError(System.Label.BP_DedicatedFunctionalOffices_Error_Msg1);
                }else if(dfoRec.BP_Office_Name__c == dfoInstance.BP_Office_Name__c &&
                        dfoInstance.BP_Working_Days__c == dfoRec.BP_Working_Days__c){
                    dfoInstance.addError(System.Label.BP_DedicatedFunctionalOffices_Error_Msg4);
                }else if( workingDayExist(dfoInstance,dfoRec) && 
                         (dfoRec.BP_Working_Hours__c == dfoInstance.BP_Working_Hours__c || 
                          dfoRec.BP_Working_Hours__c == timeSlot || 
                          dfoInstance.BP_Working_Hours__c == timeSlot) ){
                    dfoInstance.addError(System.Label.BP_DedicatedFunctionalOffices_Error_Msg2);
                }
        }
        officeIdSet.add(dfoInstance.BP_Office_Name__c);
        
        if(officeIdSet.size() > 5){
            dfoInstance.addError(System.Label.BP_DedicatedFunctionalOffices_Error_Msg3);
        }
                
    }
    
    //To check working day already exists or not 
    public static boolean workingDayExist(BP_Dedicated_Functional_Office__c dfoInstance,
                                         BP_Dedicated_Functional_Office__c dfoRec){
        boolean isExists = false;
        List<String> daysList = new List<String>();
        List<String> tempDaysList = new List<String>();
        if(dfoInstance.BP_Working_Days__c == dfoRec.BP_Working_Days__c){
             isExists = true;                                    
        }else{
            daysList.addAll(dfoInstance.BP_Working_Days__c.split(';'));
        	tempDaysList.addAll(dfoRec.BP_Working_Days__c.split(';'));
        	for(String dayInstance:tempDaysList){
            	if(daysList.contains(dayInstance)){
                	isExists = true;
            	}
        	}
        }
                                              
        return isExists;                 
    }

}