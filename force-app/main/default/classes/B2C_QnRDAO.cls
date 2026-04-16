/**
@Classname :       B2C_QnRDAO
@Description :     This class is written to perform query/DML operation on Q&R Symptom Coding Object.
@Author:           Anjali
@Last Modified:    06/07/2017
**/

public with sharing class B2C_QnRDAO 
{
    /**
    @Description: Queries the  all the records in the Q&R Symptom Coding Object.
    @Return:      Q&R Symptom Coding Object
    **/
    
    public static List<Q_R_Symptom_Coding__c> symptomList = new List<Q_R_Symptom_Coding__c>();

    public static List<Q_R_Symptom_Coding__c> getSymptomCoding(Set<String> prodSubCat) {
           
           try{
            symptomList = [Select Id, Name, Product_Category_Name__c,Main_Article_Group_Code__c, Language__c, Code_1__c, Code_2__c, Code_3__c from Q_R_Symptom_Coding__c where Main_Article_Group_Code__c in :prodSubCat LIMIT 50000];
           
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return symptomList;
    }
}