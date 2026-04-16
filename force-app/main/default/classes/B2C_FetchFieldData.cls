/* Author - Snehal Raut , used in Troubleshoot_New_Design aura component.
Method - getCountryData- fetched data from AccountBillingCountry
Method - getProductCategoryData - from fetched country we are fetching product category from  object Troubleshoot_Tree_XC
Method - fetchComplaintData - from fetched country, fetched product category we are fetching complaint from  object Troubleshoot_Tree_XC
*/
public without sharing class B2C_FetchFieldData {

    @AuraEnabled
    public static List<String>getCountryData()  //US-2747144:Abhinaba Poddar:03-Aug-2023:Updated method signature
    { 
        
        List<String> fetchedData = new List<String>();
        //US-2747144:Abhinaba Poddar:03-Aug-2023:Added below code - START
        List<B2C_Country_List__c> countryList = B2C_Country_List__c.getAll().values();
        for(B2C_Country_List__c country:countryList){
            fetchedData.add(country.BillingCountryCode__c);   
        }
        //US-2747144:Abhinaba Poddar:03-Aug-2023:Added below code - END      
        return fetchedData;
    }
@AuraEnabled
    public static List<String> getProductCategoryData(String objName, String fieldName, String selectedCountry)
    {
       
       List<String> fetchedData = new List<String>();
        try{
                
                for(sObject s:Database.Query('Select count(Id),'+fieldName+' FROM '+objName+' Where Country_XC__c =:selectedCountry GROUP BY '+fieldName))
                {
                    String fieldvalue = (String)s.get(fieldName);
                    fetchedData.add(fieldvalue);
                }
                
        }catch(Exception e)
        {
            system.debug('Exception for fetching product data****** '+e);
        }
        return fetchedData;
    }
    @AuraEnabled
    public static List<String> fetchComplaintData(String objName, String fieldName, String selectedCountry, String selectedProductCaegory)
    {
       
       List<String> fetchedData = new List<String>();
        try{
                
                for(sObject s:Database.Query('Select count(Id),'+fieldName+' FROM '+objName+' Where Country_XC__c =:selectedCountry AND Product_Category_XC__c =:selectedProductCaegory GROUP BY '+fieldName))
                {
                    String fieldvalue = (String)s.get(fieldName);
                    fetchedData.add(fieldvalue);
                }
                 
        }catch(Exception e)
        {
            system.debug('Exception for fetching Complaint data ****** '+e);
        }
        return fetchedData;
    }
    
   
}