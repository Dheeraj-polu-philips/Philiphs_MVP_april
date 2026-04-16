/**
@Classname :       B2C_SetAmbassadorOnCaseService
@Description :     This class is written to update the ambassador field on case
@Author:           Anurag Singh
@Last Modified:    02/02/2015
**/
public with sharing class B2C_SetAmbassadorOnCaseService {

    /**
    @Description: Update Ambassador field on case creation.
    @Param :      List of Cases being inserterd(Trigger.new).
    @Return:      Void.
    **/
    public static void setAmbassadoronCase (List<Case> newTriggerList) { 
    Set<Id> SystemUsersIdSet = new Set<Id>();
    List<String> systemUserNameList = new List<String>{ Label.B2C_Admin_User,Label.B2C_Integration_Agent};         
        If(systemUserNameList !=null && !systemUserNameList.IsEmpty()) {
            SystemUsersIdSet=B2C_OneContact_CaseDAO.SystemUserId(systemUserNameList);
        }
        for(Case caseLoopVar:newTriggerList) {
            If(SystemUsersIdSet!=null && !SystemUsersIdSet.IsEmpty()) {
                If(!SystemUsersIdSet.contains(UserInfo.getUserId())) {
                    caseLoopVar.ambassador__c=UserInfo.getUserId();          
                }
            }
            
        }
    
    }
}