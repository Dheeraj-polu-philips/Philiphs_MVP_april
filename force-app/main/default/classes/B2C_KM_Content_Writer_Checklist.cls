/**
@Classname		:	B2C_KM_Content_Writer_Checklist
@Description	:	This class is written to fetch record of Content Writer Checklist. Used for flexi page component.
@Author			:	Piyush Sharma - May 3, 2021
**/
public class B2C_KM_Content_Writer_Checklist {
	@AuraEnabled
    public static List<B2C_KM_Content_Writer_Checklist__c> WebsiteArticleCheckList(){
        List<B2C_KM_Content_Writer_Checklist__c> cwCheckList = new List<B2C_KM_Content_Writer_Checklist__c>();
        List<B2C_KM_Content_Writer_Checklist__c> checkLists = [SELECT
                                                               Id,
                                                               Article_Type__c,
                                                               Check_List__c,
                                                               Serial_No__c
                                                               FROM B2C_KM_Content_Writer_Checklist__c
                                                               WHERE Article_Type__c = 'Website'
                                                               ORDER BY Serial_No__c ASC
                                                               LIMIT 1000
                                                              ];
        if(!checkLists.isEmpty()) {
            return checkLists;
        }
        return null;
    }
    
    @AuraEnabled
    public static List<B2C_KM_Content_Writer_Checklist__c> InternalArticleCheckList(){
        List<B2C_KM_Content_Writer_Checklist__c> cwCheckList = new List<B2C_KM_Content_Writer_Checklist__c>();
        List<B2C_KM_Content_Writer_Checklist__c> checkLists = [SELECT
                                                               Id,
                                                               Article_Type__c,
                                                               Check_List__c,
                                                               Serial_No__c
                                                               FROM B2C_KM_Content_Writer_Checklist__c
                                                               WHERE Article_Type__c = 'Internal'
                                                               ORDER BY Serial_No__c ASC
                                                               LIMIT 1000
                                                              ];
        if(!checkLists.isEmpty()) {
            return checkLists;
        }
        return null;
    }
}