/**===================================================================================
* @Class :           WC_SparePartSourceInfoHandler
* @Author :          Mayank Agarwal
* @Version :         1.0
* @description :     This class will contains the logic to perform during Create/Edit/Update WC_Spare_Part_SourceInfo__c Record
* @Created Date :    05-Dec-2024
* @Iteration :       1
* Date Modified             Modified By             Description of the update
  05-Dec-2024            Mayank Agarwal            Create related Price Sales Area records
================================================    ==================================*/

/* This class used as Helper class for the WC_Spare_Part_SourceInfo__c Object and for all the trigger event having seperate method to handle the business logic */

public without sharing class WC_SparePartSourceInfoHandler {
    public static String strType = 'Spare Part Sales Area';
    
    /**
      * @description : Method to create Price Sales Area records 
      * @param : List<WC_Spare_Part_SourceInfo__c> lstSTNew
      * @return : void 
    */
    
    public static void afterInsertHandler(List<WC_Spare_Part_SourceInfo__c> lstSTNew){
        List<WC_Price_Sales_Area__c> lstPSA = new List<WC_Price_Sales_Area__c>();
        map<String, List<WC_Spare_Part_Source_Sales_Area__mdt>> mapSPSSA = new map<String, List<WC_Spare_Part_Source_Sales_Area__mdt>>();
        map<ID, String> mapSPID_Name = new map<ID, String>(); // Added for 3641109
        Set<Id> setSPID = new Set<Id>(); // Added for 3641109
        for(WC_Spare_Part_Source_Sales_Area__mdt objSPSSA : [Select DeveloperName, MasterLabel, WC_Distribution_Channel__c, WC_Division__c, WC_Sales_Organization__c, WC_Source__c, WC_Country__c, 
                                                             WC_Currency__c from WC_Spare_Part_Source_Sales_Area__mdt]){ // Added WC_Currency__c for 3547822
            if(mapSPSSA.containsKey(objSPSSA.WC_Source__c)){
                mapSPSSA.get(objSPSSA.WC_Source__c).add(objSPSSA);
            } else {
                List<WC_Spare_Part_Source_Sales_Area__mdt> lstSPSSA = new List<WC_Spare_Part_Source_Sales_Area__mdt>();
                lstSPSSA.add(objSPSSA);
                mapSPSSA.put(objSPSSA.WC_Source__c, lstSPSSA);
            }
        }
        // Added for 3641109 Starts
        for(WC_Spare_Part_SourceInfo__c objSPSI : lstSTNew){
            setSPID.add(objSPSI.WC_Spare_Part__c);    
        }
        for(WC_Spare_Part__c objSP : [Select Id, Name from WC_Spare_Part__c where Id In : setSPID]){
            mapSPID_Name.put(objSP.Id, objSP.Name);    
        }
        // Added for 3641109 Ends
        for(WC_Spare_Part_SourceInfo__c objSPSI : lstSTNew){
            if(mapSPSSA.containsKey(objSPSI.WC_Source__c)){
                for(WC_Spare_Part_Source_Sales_Area__mdt objSPSSA : mapSPSSA.get(objSPSI.WC_Source__c)){
                    WC_Price_Sales_Area__c objPSA = new WC_Price_Sales_Area__c();
                    objPSA.WC_Sales_Organization__c = objSPSSA.WC_Sales_Organization__c;
                    objPSA.WC_Distribution_Channel__c = objSPSSA.WC_Distribution_Channel__c;
                    objPSA.WC_Division__c = objSPSSA.WC_Division__c;
                    objPSA.WC_Status_Date__c = objSPSI.WC_Status_Date__c;
                    objPSA.WC_Type__c = strType;
                    objPSA.WC_Description__c = objSPSI.WC_Description__c;
                    objPSA.WC_Spare_Part__c = objSPSI.WC_Spare_Part__c;
                    objPSA.WC_Status__c = objSPSI.WC_Status__c;
                    // Added for 3547822 Starts
                    Decimal decConCur = 1.0;
                    if(objSPSI.CurrencyISOCode != objSPSSA.WC_Currency__c){
                        if(objSPSI.CurrencyISOCode != 'EUR'){
                            decConCur=checkAndConvertPrice(objSPSI.CurrencyISOCode,'EUR');
                        }
                        decConCur=decConCur*(checkAndConvertPrice('EUR',objSPSSA.WC_Currency__c));
                    }
                    objPSA.CurrencyISOCode =  objSPSSA.WC_Currency__c;
                    if(objSPSI.WC_Internal_Price__c != null)
                        objPSA.WC_Internal_Price__c = objSPSI.WC_Internal_Price__c*decConCur;
                    if(objSPSI.WC_External_Price__c != null)
                        objPSA.WC_External_Price__c = objSPSI.WC_External_Price__c*decConCur;
                    // Added for 3547822 Ends
                    objPSA.WC_Country__c = objSPSSA.WC_Country__c;
                    objPSA.WC_Unique_Identification__c = 'SP_'+mapSPID_Name.get(objSPSI.WC_Spare_Part__c)+'_'+objSPSSA.WC_Sales_Organization__c+'_'+objSPSSA.WC_Distribution_Channel__c+'_'+objSPSSA.WC_Division__c+'_'+objSPSSA.WC_Country__c; // Updated for 3673151
                    objPSA.WC_Origin__c = objSPSI.WC_Source__c;
                    objPSA.WC_Claimable__c = objSPSI.WC_Claimable__c; // Added for 3547795
                    lstPSA.add(objPSA);
                }
            }
        }
         // Added by Navdeep
        if(lstPSA.size() > 0){
            database.upsert(lstPSA,WC_Price_Sales_Area__c.Fields.WC_Unique_Identification__c,false);
        }
        
        // Added by Navdeep
        List<Id> recordsToDelete = new List<Id>(); 
        for (WC_Spare_Part_SourceInfo__c deletedData : lstSTNew){
            recordsToDelete.add(deletedData.Id);
        }
        if(recordsToDelete.size() >0){
            try{
                Database.delete(recordsToDelete);
            }catch(DmlException e){system.debug('DeleteRecords======>>'+e.getMessage());}
         }
    }
    
    /**
      * @description : Fetch and Share the Currency Conversion Rates from WC_Currency_Conversion_Rates__mdt 
      * @param : String strFromCurr, String strToCurr
      * @return : Decimal 
    */
    
    // Added for 3547822 Starts
    public static Decimal checkAndConvertPrice(String strFromCurr, String strToCurr){
        Decimal cRate=1;
        for (WC_Currency_Conversion_Rates__mdt curcon : ([SELECT WC_Currency_Rate__c,WC_From_Currency__c,WC_To_Currency__c,WC_Quotation_Qer__c  FROM WC_Currency_Conversion_Rates__mdt 
                  WHERE WC_From_Currency__c = :strFromCurr and WC_To_Currency__c=:strToCurr])){
            cRate = curcon.WC_Currency_Rate__c / curcon.WC_Quotation_Qer__c ;
        }
        return cRate;    
    }
    // Added for 3547822 Ends
}