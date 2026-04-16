/*===================================================================================
* Class :          	B2C_TW_ScheduleCaseCallout 
* Author :          Srijan Saurya / Deepanshu Soni 
* Version :         1.0
* Description :     This class schedule the B2C_TW_CaseCallout class to run every 4 times in a day
* Created Date :    05-October-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update

==================================================================================*/
global class B2C_TW_ScheduleCaseCallout implements Schedulable{
    global void execute (SchedulableContext scMain){
        B2C_TW_CaseCallout.caseJSONForCallout();
    }
}