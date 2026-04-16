/*
Class Name: B2C_BSH_DetailController
=============================================================================================
Date             Modified By                   Description 
28 Nov 2025    Mehaboob Arshiya        US4045090: PIL : ATHR Apex P1 US -4
**/

public with sharing class B2C_BSH_DetailController {
	   
    @AuraEnabled
    public static  List<B2C_ASC_List__c> getASC(){
        
        List<B2C_ASC_List__c> ascList = new List<B2C_ASC_List__c>();
        ascList = [SELECT Id,Branch__c,Region__c, ASC_Email__c, ASC_Name__c, CSC_Email__c,CSC_Email_1__c,CSC_Email_2__c,RCCM_Email__c,BSH_Email__c 
                   FROM B2C_ASC_List__c 
                   WHERE ASC_Email__c != NULL Order by ASC_Name__c ];
        return ascList;
    }
     
    //Delete Account
    @AuraEnabled
    public static void deleteASC(B2C_ASC_List__c ascRec){
        Delete ascRec;
    } 
    
    @AuraEnabled
    public static boolean updateACSrec(List<B2C_ASC_List__c> editedSettingList){
        
        try{
           update editedSettingList; 
            return true;
        }
        catch(Exception e)
        {
            return false;
        }  
    }
    
    @AuraEnabled
    public static boolean createACSrec(B2C_ASC_List__c createSettingList){
        
        try{
           B2C_ASC_List__c ascList = new B2C_ASC_List__c();
            ascList.Name = createSettingList.Name;
            ascList.ASC_Name__c = createSettingList.Name;
            ascList.CSC_Email__c = createSettingList.CSC_Email__c;
            ascList.ASC_Email__c = createSettingList.ASC_Email__c;
            ascList.CSC_Email_1__c = createSettingList.CSC_Email_1__c;
            ascList.CSC_Email_2__c = createSettingList.CSC_Email_2__c;
            ascList.Branch__c = createSettingList.Branch__c;
            ascList.Region__c = createSettingList.Region__c;
            ascList.RCCM_Email__c = createSettingList.RCCM_Email__c;
            ascList.BSH_Email__c = createSettingList.BSH_Email__c;
           insert ascList; 
            return true;
        }
        catch(Exception e)
        {
            return false;
        }  
    }
    
}