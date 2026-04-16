public without sharing class WC_ReimbursementController {
    
    @AuraEnabled(cacheable=true)
    public static List<WC_Claim__c> getClaims(Map<String,String> inputFilterMap) {
        String strQueryFilterFields = '';
        string communityUserCheck='';
        string communityUserCheckHub='';
        User userRecord =[SELECT AccountId,Account.WC_Vendor_SAP_Id__c,Account.WC_Claimer_Category__c FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        Id accountId = userRecord.AccountId; 
        String sapId = userRecord.Account.WC_Vendor_SAP_Id__c;
        string poDateAPI='CreatedDate';
        String strQueyFields = 'Select Id,WC_Status__c,Name,WC_Vendor_SAP_Identification__c,WC_POExclusion__c,WC_Product_Model__c,WC_PO_Exclusion__c,WC_Reporting_organization__c,WC_PO_Number__r.WC_PO_Identification__c,WC_PO_Number__r.WC_Total_Amount__c,WC_PO_Number__r.WC_Vendor_Number__c,WC_PO_Number__r.WC_Confirmation_Date__c,WC_PO_Number__r.WC_No_Of_Claims__c,Account__r.WC_Claimer_Class__c,WC_Batch_Identification__c,WC_Claim_Id__c,WC_PO_Number__c,Account__r.WC_Vendor__r.Name,WC_Product_Model_Number__c,WC_Total_Credit_Amount_Cur__c,WC_Reimbursement_Number__c,WC_Batch_Number__c,WC_Your_Reference__c,WC_Claim_Rejection_reason__c,wc_Labour_charges_cur__c,wc_Handling_Collection_Point_charges__c,wc_Handling_Collection_Point_charges_cur__c,wc_Home_Service_charges_cur__c,wc_Spare_Part_charges_cur__c,wc_Small_Material_Charges_cur__c,wc_Handling_Product_Exchange_charges_cur__c,wc_Handling_Refund_Charges_cur__c,wc_Handling_repair_charges_cur__c,wc_Total_Amount_cur__c,WC_Amount_Addi_Labor__c,WC_Amount_Home_service__c,WC_Amount_NTF_Check__c,WC_Amount_Other_Per_Unit__c,WC_Amount_Other_Per_Value__c,WC_Amount_Pickup_service_per_unit__c,WC_Pick_Up_Service_per_value__c,WC_Amount_Public_Transport_Consumer__c,WC_Amount_Refund_per_unit__c,WC_Spare_Part_sundries_per_unit__c,WC_Spare_part_sundries_Per_Value__c,WC_Transport_per_Unit__c,WC_Transport_per_Value__c,WC_PO_Number__r.wc_Purchase_Organization__r.Name,WC_PO_Number__r.WC_Reimbursement_Number__c,WC_Product_Model__r.Name,Account__r.WC_Claimer_Id__c,CurrencyIsoCode ,WC_Management_Fees__c From WC_Claim__c WHERE (WC_PO_Number__r.WC_Confirmation_Date__c != Null OR WC_POExclusion__c = true) AND ';
        if(userRecord != null){
            if(userRecord.Account.WC_Claimer_Category__c == 'CA06'){
                strQueyFields += communityUserCheckHub= '(Account__c = :accountId OR WC_Internal_Claimer_Acc__c = :accountId OR WC_Vendor_SAP_Identification__c = :sapId) AND ';
            }
            else{
                strQueyFields += communityUserCheck= '(Account__c = :accountId OR WC_Internal_Claimer_Acc__c = :accountId) AND ';
            }
            
		}
        System.debug('inputFilterMap---'+inputFilterMap);
        for(String str : inputFilterMap.keyset()){
            if(String.isNotBlank(inputFilterMap.get(str))){
                if(str == 'POSTARTD'){
                    String gmtTime = inputFilterMap.get(str) + ' 00:00:00';
                    Datetime dateToDateTime = Datetime.valueOfGmt(gmtTime);
                    String formattedDateTime = dateToDateTime.formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
                    strQueryFilterFields += poDateAPI + '>=' + formattedDateTime + ' AND ';    
                }else if (str == 'POENDD'){
                    String gmtTime = inputFilterMap.get(str) + ' 00:00:00';
                    Datetime dateToDateTime = Datetime.valueOfGmt(gmtTime);
                    String formattedDateTime = dateToDateTime.addDays(1).formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');

                    strQueryFilterFields += poDateAPI+'<='+formattedDateTime+' AND ';
                }
                else if (inputFilterMap.get(str) == 'Not Rejected'){
                    strQueryFilterFields += str+' !=\''+'Rejected'+'\''+' AND ';
                }else if (inputFilterMap.get(str) == 'Rejected'){
                    strQueryFilterFields += str+' =\''+'Rejected'+'\''+' AND ';
                }
                else{
                    strQueryFilterFields += str+'=\''+inputFilterMap.get(str)+'\''+' AND ';    
                } 
            }
        }
        strQueryFilterFields = strQueryFilterFields.removeEnd('AND ');
        strQueyFields = strQueyFields+strQueryFilterFields;
        List<WC_Claim__c> lstObj = database.query(strQueyFields);
        return lstObj;
        
    }
    
    @AuraEnabled(Cacheable=true)
    public static map<string,string> getFieldLabel(){
        map<string,string> fieldLabelMap= new Map<string,string>();
        try{
            String fields = 'WC_Status__c,WC_Management_Fees__c,CurrencyIsoCode,Name,WC_Reporting_organization__c,wc_Total_Amount_cur__c,WC_Batch_Identification__c,WC_Claim_Id__c,WC_PO_Number__c,WC_Product_Model_Number__c,WC_Total_Credit_Amount_Cur__c,WC_Reimbursement_Number__c,WC_Batch_Number__c,WC_Your_Reference__c,WC_Claim_Rejection_reason__c,wc_Labour_charges_cur__c,wc_Handling_Collection_Point_charges__c,wc_Handling_Collection_Point_charges_cur__c,wc_Home_Service_charges_cur__c,wc_Spare_Part_charges_cur__c,wc_Small_Material_Charges_cur__c,WC_Rejected__c,WC_PO_Start_Date__c,WC_PO_End_Date__c,WC_Claimer_Id__c,WC_Product_Model__c,wc_Handling_Product_Exchange_charges_cur__c,wc_Handling_Refund_Charges_cur__c,wc_Handling_repair_charges_cur__c,WC_Amount_Addi_Labor__c,WC_Amount_Home_service__c,WC_Amount_NTF_Check__c,WC_Amount_Other_Per_Unit__c,WC_Amount_Other_Per_Value__c,WC_Amount_Pickup_service_per_unit__c,WC_Pick_Up_Service_per_value__c,WC_Amount_Public_Transport_Consumer__c,WC_Amount_Refund_per_unit__c,WC_Spare_Part_sundries_per_unit__c,WC_Spare_part_sundries_Per_Value__c,WC_Transport_per_Unit__c,WC_Transport_per_Value__c';
            Map<String,Schema.SObjectField> mfields = Schema.WC_Claim__c.SObjectType.getDescribe().fields.getMap();
            for(string rec : fields.split(',')){
                fieldLabelMap.put(rec,mfields.get(rec).getDescribe().getLabel());
            }
        }
        catch(Exception ex){
            System.debug('ex--'+ex.getMessage());
            System.debug('ex-Cause-'+ex.getCause());
            System.debug('ex line---'+ex.getLineNumber());
        }
        return fieldLabelMap;
    }
    
    @AuraEnabled(cacheable=true)
    Public static User getReportingOrg() {        
        User userCountry = [SELECT Id, AccountId, Account.WC_Reporting_Organization__c,Account.WC_Claimer_Category__c FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        return userCountry;
    }
    
    @AuraEnabled(Cacheable=true)
    public static map<string,string> getColoumnLabel(){
        String fields = 'WC_Vendor_Number__c,Name,WC_No_Of_Claims__c,WC_Confirmation_Date__c,wc_Purchase_Organization__c,WC_Reimbursement_Number__c';
        map<string,string> fieldLabelMap= new Map<string,string>();
        Map<String,Schema.SObjectField> mfields = Schema.WC_Purchase_Order__c.SObjectType.getDescribe().fields.getMap();
        for(string rec : fields.split(',')){
            fieldLabelMap.put(rec,mfields.get(rec).getDescribe().getLabel());
        }
        return fieldLabelMap;
        
    }    
    
}