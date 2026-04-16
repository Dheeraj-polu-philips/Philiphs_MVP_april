/**
@Classname :       B2C_BusinessHoursDAO
@Description :     This class is written to perform query/DML operation on BusinessHours Object.
@Author:           Anurag Singh
@Last Modified:    09/29/2015
**/

public with sharing class B2C_BusinessHoursDAO {


    /**
    @Description: Queries the  BusinessHours based on Name
    @param:    Set<String(Name)>
    @Return:      BusinessHours
    **/
    public static List<BusinessHours> getBusinessHoursbyName(set<string> businessHourNamesSet) { 
    
    List<BusinessHours> bhList = [SELECT Id,Name FROM BusinessHours WHERE Name=:businessHourNamesSet];
    return bhList;
    }
    
    


}