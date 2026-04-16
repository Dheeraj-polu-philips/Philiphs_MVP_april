/*===================================================================================
* Class :           WC_PrintDebugLogs 
* Author :          LTIMindtree
* Version :         1.0
* Description :     Print informative messages using debug logs
* Created Date :    16-June-2025
* Iteration :       1 
* Date Modified            Modified By             Description of the update
________________________________________________________________________________

==================================================================================*/
public without sharing class WC_PrintDebugLogs {
    public static void printMessage(String msg){
        system.debug(msg);
    }
}