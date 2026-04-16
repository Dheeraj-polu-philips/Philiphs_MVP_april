/**===================================================================================
* @Class :           WC_AutoCreateClaimerController
* @Author :          Mayank Agarwal
* @Version :         1.0
* @description :     Class to create Claimer records 
* @Created Date :    19-Aug-2024
* @Iteration :       1
* @Date Modified            Modified By             Description of the update
________________________________________________________________________________
  19 Aug 2024               LTIMindtree           First Version (MVP 1.0)
==================================================================================*/

public without sharing class WC_AutoCreateClaimerController{
    
    public List<Account> lstClaimerToUpdate;
    public List<Account> lstClaimerToCreate;
    public Map<Id,Account> mapIdToPartnerVendorUpdateClaimer;
    public Map<Id,Account> mapIdToPartnerVendorCreateClaimer;
    public Map<String,WC_Country_Config__mdt> mapCountryToCountryConfig;
    public Map<String,WC_Domain_Classification__mdt> mapDomainClass; // Added for 3595600
    public Id accClaimerRecordTypeId;
    public Id accPartnerRecordTypeId;
    public Id accVendorRecordTypeId; // Added for 3595600
    public Set<Id> setAccIds;
    public Map<Id,Account> mapOldAccounts; // Added for 3595600
    
    /**
      * @description : Constructor
      * @param : N/A
      * @return : N/A
    */
    
    public WC_AutoCreateClaimerController(){
        accClaimerRecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Claimer').getRecordTypeId();
        accPartnerRecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
        accVendorRecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Vendor').getRecordTypeId(); // Added for 3595600
        lstClaimerToUpdate=new List<Account>();
        lstClaimerToCreate=new List<Account>();
        mapIdToPartnerVendorUpdateClaimer=new Map<Id,Account>();
        mapIdToPartnerVendorCreateClaimer=new Map<Id,Account>();
        mapCountryToCountryConfig=new Map<String,WC_Country_Config__mdt>();
        mapDomainClass=new Map<String,WC_Domain_Classification__mdt>(); // Added for 3595600
        setAccIds=new Set<Id>();
        mapOldAccounts=new Map<Id,Account>(); // Added for 3595600
    }
    
    /**
      * @description : Method use to check Partner records to create Claimer records
      * @param : List<Account> lstNewAccount, List<Account> lstOldAccount
      * @return : void
    */
    
    public void autoCreateUpdateClaimer(List<Account> lstNewAccount, List<Account> lstOldAccount){ // Added List<Account> lstOldAccount for 3595600
        // Added for 3595600 Starts
        if(lstOldAccount != null){
            for(Account objOldAcc: lstOldAccount){
                 mapOldAccounts.put(objOldAcc.Id,objOldAcc);
            }
        }
        // Added for 3595600 Ends
        for(Account objAcc : lstNewAccount){
            if((objAcc.RecordTypeId==accPartnerRecordTypeId && (objAcc.WC_Partner_Function__c=='WE' || objAcc.WC_Partner_Function__c=='WL'))){//Added(objAcc.WC_Partner_Function__c=='WL')for 3595600
                setAccIds.add(objAcc.Id);
            }
        }
        if(setAccIds.size()>0){
            getPartnerVendorRecordDetails(setAccIds);
            getCountryConfigDetails();
            getDomainClassDetails(); // Added for 3595600
        }
        if(mapIdToPartnerVendorUpdateClaimer.size()>0){
            getClaimerRecords(mapIdToPartnerVendorUpdateClaimer);
        }
        if(mapIdToPartnerVendorCreateClaimer.size()>0){
            createClaimerRecords(mapIdToPartnerVendorCreateClaimer);
        }
        if(lstClaimerToUpdate.size()>0){
            Database.SaveResult[] saveClaimerToUpdateList=Database.update(lstClaimerToUpdate,false);
            insertFailedRecords(saveClaimerToUpdateList);
        }
        if(lstClaimerToCreate.size()>0){
            Database.SaveResult[] saveClaimerToCreateList=Database.insert(lstClaimerToCreate,false);
            insertFailedRecords(saveClaimerToCreateList);
        }
    }
    
    /**
     * @description : Method to query on the Account records
     * @param : Set<Id> setPartnerIds
     * @return : void
    */
    
    public void getPartnerVendorRecordDetails(Set<Id> setPartnerIds){
        for(Account objPartnerVendorAcc : [Select id,Name,WC_Authorization_AYS_RMS__c,WC_Claimer_Category__c,WC_Claimer_Class__c,Company_Code__c,
        WC_Credit_Exchange_allowed__c,CurrencyISOCode,
                                           WC_Goods_Supplier__c,WC_Goods_Supplier__r.CurrencyISOCode,
                                           WC_Group_Code__c,WC_Home_Address__City__s,WC_Home_Address__CountryCode__s,WC_Home_Address__PostalCode__s,
                                           WC_Home_Address__StateCode__s,
                                           WC_Home_Address__Street__s,WC_Partner_Function__c,WC_Physical_Exchange_allowed__c,WC_Reporting_Organization__c,
                                           WC_SAP_Identification__c,
                                           WC_Ship_To_Partner__c,WC_Start_Date__c,WC_Status__c,
                                           WC_Ship_To_Partner__r.CurrencyISOCode,
                                           WC_Customer_Name__c,WC_Customer_Name__r.WC_Country__c,WC_Customer_Name__r.WC_Group_Code__c,
                                           WC_Customer_Name__r.WC_Home_Address__CountryCode__s,WC_Customer_Name__r.WC_Language__c,
                                           WC_Sales_Area__c,WC_Sales_Area__r.WC_Company_Code__c,WC_Sales_Area__r.WC_Distribution_Channel__c,
                                           WC_Sales_Area__r.WC_Sales_Organization__c,
                                           WC_Purchase_Organization__c,WC_Purchase_Organization__r.Name,WC_Purchase_Organization__r.WC_Purchase_Organisation_Name__c,
                                           WC_Purchase_Organization__r.WC_Purchasing_Group__c,
                                           WC_Vendor_Name__c,WC_Vendor_Name__r.WC_Country__c,WC_Vendor_Name__r.WC_Group_Code__c,
                                           WC_Vendor_Name__r.WC_Home_Address__CountryCode__s,
                                           WC_Vendor_Name__r.WC_Language__c  // Updated for 3595600
                                           from Account where Id in :setPartnerIds]){
            mapIdToPartnerVendorUpdateClaimer.put(objPartnerVendorAcc.Id,objPartnerVendorAcc);
            mapIdToPartnerVendorCreateClaimer.put(objPartnerVendorAcc.Id,objPartnerVendorAcc);
        }
    }
    
    /**
     * @description : Method use to get WC_Country_Config__mdt
     * @param : 
     * @return : void
    */
    
    public void getCountryConfigDetails(){
        for(WC_Country_Config__mdt objCC : [Select Id,WC_Cluster__c,WC_Region__c,WC_Country_ISO_Code__c from WC_Country_Config__mdt]){
            mapCountryToCountryConfig.put(objCC.WC_Country_ISO_Code__c,objCC);    
        }
    }
    
    /**
     * @description : Method to get Domain Classification details
     * @param : 
     * @return : void
    */
    
    // Added for 3595600 Starts
    public void getDomainClassDetails(){
        for(WC_Domain_Classification__mdt objDC : [Select Id,WC_Company_Code__c,WC_Purchase_Organization__c from WC_Domain_Classification__mdt]){
            mapDomainClass.put(objDC.WC_Company_Code__c+'_'+objDC.WC_Purchase_Organization__c,objDC);    
        }
    }
    // Added for 3595600 Ends
    
    /**
     * @description : Method use to call 'updateCreateClaimerRecordForPartner' method to create Claimer records
     * @param : Map<Id,Account> mapIdToPartnerVendorAccounts
     * @return : void
    */
    public void getClaimerRecords(Map<Id,Account> mapIdToPartnerVendorAccounts){
        for(Account objClaimerAcc : [Select id,WC_Ship_To_Partner__c from Account where 
        RecordTypeId = :accClaimerRecordTypeId and WC_Ship_To_Partner__c in :mapIdToPartnerVendorAccounts.keySet()]){
            mapIdToPartnerVendorCreateClaimer.remove(objClaimerAcc.WC_Ship_To_Partner__c);
            updateCreateClaimerRecordForPartner(objClaimerAcc.id,mapIdToPartnerVendorAccounts.get(objClaimerAcc.WC_Ship_To_Partner__c));
        }
        // Added for 3595600 Starts
        for(Account objClaimerAcc : [Select id,WC_Goods_Supplier__c, WC_Ship_To_Partner__c from Account 
        where RecordTypeId = :accClaimerRecordTypeId and WC_Goods_Supplier__c in :mapIdToPartnerVendorAccounts.keySet()]){
            mapIdToPartnerVendorCreateClaimer.remove(objClaimerAcc.WC_Goods_Supplier__c);
            if(objClaimerAcc.WC_Ship_To_Partner__c == null){
            	updateCreateClaimerRecordForVendor(objClaimerAcc.id,mapIdToPartnerVendorAccounts.get(objClaimerAcc.WC_Goods_Supplier__c));
            }
        }
        // Added for 3595600 Ends
    }
    
    /**
     * @description : Method use to call 'updateCreateClaimerRecordForPartner' method to update Claimer records
     * @param : Map<Id,Account> mapIdToPartnerVendorAccounts
     * @return : void
    */
    
    public void createClaimerRecords(Map<Id,Account> mapIdToPartnerVendorAccounts){
        for(String strPartnerAccId : mapIdToPartnerVendorAccounts.keySet()){
            if(mapIdToPartnerVendorAccounts.get(strPartnerAccId).WC_Partner_Function__c=='WE'){ // Added for 3595600
                updateCreateClaimerRecordForPartner('',mapIdToPartnerVendorAccounts.get(strPartnerAccId));
            }
            // Added for 3595600 Starts
            if(mapIdToPartnerVendorAccounts.get(strPartnerAccId).WC_Partner_Function__c=='WL'){ // Added for 3595600
                updateCreateClaimerRecordForVendor('',mapIdToPartnerVendorAccounts.get(strPartnerAccId));
            }
            // Added for 3595600 Ends
        }
    }
    
    /**
     * @description : Method to create Claimer records
     * @param : String strClaimerRecId,Account objPartnerVendorAccount
     * @return : void
    */
    
    public void updateCreateClaimerRecordForPartner(String strClaimerRecId,Account objPartnerVendorAccount){
        Account objClaimerRec=new Account();
        if(strClaimerRecId==''){
            objClaimerRec.Name=objPartnerVendorAccount.Name;
            objClaimerRec.RecordTypeId=accClaimerRecordTypeId; 
            objClaimerRec.WC_Country__c=objPartnerVendorAccount.WC_Customer_Name__r.WC_Home_Address__CountryCode__s;
            objClaimerRec.WC_Credit_Exchange_allowed__c=True;
            objClaimerRec.WC_Customer__c=objPartnerVendorAccount.WC_Customer_Name__c;
            objClaimerRec.WC_Home_Address__City__s=objPartnerVendorAccount.WC_Home_Address__City__s;
            objClaimerRec.WC_Home_Address__CountryCode__s=objPartnerVendorAccount.WC_Home_Address__CountryCode__s;
            objClaimerRec.WC_Home_Address__PostalCode__s=objPartnerVendorAccount.WC_Home_Address__PostalCode__s;
            objClaimerRec.WC_Home_Address__StateCode__s=objPartnerVendorAccount.WC_Home_Address__StateCode__s;
            objClaimerRec.WC_Home_Address__Street__s=objPartnerVendorAccount.WC_Home_Address__Street__s;
            objClaimerRec.WC_Language__c=objPartnerVendorAccount.WC_Customer_Name__r.WC_Language__c;
            objClaimerRec.WC_Physical_Exchange_allowed__c=True;
            if(objPartnerVendorAccount.WC_Home_Address__CountryCode__s !=null && 
            mapCountryToCountryConfig.containskey(objPartnerVendorAccount.WC_Home_Address__CountryCode__s) 
                && mapCountryToCountryConfig.get(objPartnerVendorAccount.WC_Home_Address__CountryCode__s) != null){
                objClaimerRec.WC_Region__c=mapCountryToCountryConfig.get(objPartnerVendorAccount.WC_Home_Address__CountryCode__s).WC_Region__c;
                objClaimerRec.WC_Cluster__c=mapCountryToCountryConfig.get(objPartnerVendorAccount.WC_Home_Address__CountryCode__s).WC_Cluster__c;
            }  
            objClaimerRec.WC_Reporting_Organization__c='PH';
            objClaimerRec.WC_Sales_Area__c=objPartnerVendorAccount.WC_Sales_Area__c;
            objClaimerRec.WC_Ship_To_Partner__c=objPartnerVendorAccount.Id;
            objClaimerRec.WC_Start_Date__c=System.Today();
            objClaimerRec.WC_Status__c='Active';
            // US:3571158
            if(objPartnerVendorAccount.WC_Sales_Area__r.WC_Distribution_Channel__c=='05'
                && (objPartnerVendorAccount.WC_Sales_Area__r.WC_Sales_Organization__c=='US18' || objPartnerVendorAccount.WC_Sales_Area__r.WC_Sales_Organization__c=='US36')
                && (objPartnerVendorAccount.WC_Sales_Area__r.WC_Company_Code__c=='US18' || objPartnerVendorAccount.WC_Sales_Area__r.WC_Company_Code__c=='US36')){
                objClaimerRec.WC_Authorization_AYS_RMS__c='Dealer';
                objClaimerRec.WC_Claimer_Category__c='CA08';
                if(objPartnerVendorAccount.WC_Customer_Name__c !=null && objPartnerVendorAccount.WC_Customer_Name__r.WC_Group_Code__c=='Y001'){
                    objClaimerRec.WC_Claimer_Class__c='810001';    
                }
                else if(objPartnerVendorAccount.WC_Customer_Name__c !=null && objPartnerVendorAccount.WC_Customer_Name__r.WC_Group_Code__c=='Y007'){
                    objClaimerRec.WC_Claimer_Class__c='810002';
                }
                objClaimerRec.WC_Return_Process__c=True;
            }else{
                objClaimerRec.WC_Authorization_AYS_RMS__c='Dealer';
                objClaimerRec.WC_Claimer_Category__c='CA05';
                if(objPartnerVendorAccount.WC_Customer_Name__c !=null && objPartnerVendorAccount.WC_Customer_Name__r.WC_Group_Code__c=='Y001'){
                    objClaimerRec.WC_Claimer_Class__c='999999';    
                }
            }
            // Added for 3669834 Starts
            objClaimerRec.CurrencyISOCode=objPartnerVendorAccount.CurrencyISOCode;
            // Added for 3669834 Ends
            lstClaimerToCreate.add(objClaimerRec);
        }
        else{
            objClaimerRec.Id=strClaimerRecId;
            Boolean bolIsUpdate=False;
            if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) && mapOldAccounts.get(objPartnerVendorAccount.Id).Name != objPartnerVendorAccount.Name){
                objClaimerRec.Name=objPartnerVendorAccount.Name;
                bolIsUpdate=True;
            }
            if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) 
                && mapOldAccounts.get(objPartnerVendorAccount.Id).WC_Home_Address__City__s != objPartnerVendorAccount.WC_Home_Address__City__s){
                objClaimerRec.WC_Home_Address__City__s=objPartnerVendorAccount.WC_Home_Address__City__s;
                bolIsUpdate=True;
            }
            if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) 
                && mapOldAccounts.get(objPartnerVendorAccount.Id).WC_Home_Address__CountryCode__s != objPartnerVendorAccount.WC_Home_Address__CountryCode__s){
                objClaimerRec.WC_Home_Address__CountryCode__s=objPartnerVendorAccount.WC_Home_Address__CountryCode__s;
                bolIsUpdate=True;
            }
            if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) 
                && mapOldAccounts.get(objPartnerVendorAccount.Id).WC_Home_Address__PostalCode__s != objPartnerVendorAccount.WC_Home_Address__PostalCode__s){
                objClaimerRec.WC_Home_Address__PostalCode__s=objPartnerVendorAccount.WC_Home_Address__PostalCode__s;
                bolIsUpdate=True;
            }
            if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) 
                && mapOldAccounts.get(objPartnerVendorAccount.Id).WC_Home_Address__StateCode__s != objPartnerVendorAccount.WC_Home_Address__StateCode__s){
                objClaimerRec.WC_Home_Address__StateCode__s=objPartnerVendorAccount.WC_Home_Address__StateCode__s;
                bolIsUpdate=True;
            }
            if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) 
                && mapOldAccounts.get(objPartnerVendorAccount.Id).WC_Home_Address__Street__s != objPartnerVendorAccount.WC_Home_Address__Street__s){
                objClaimerRec.WC_Home_Address__Street__s=objPartnerVendorAccount.WC_Home_Address__Street__s;
                bolIsUpdate=True;
            }
            // Added for 3669834 Starts
            objClaimerRec.CurrencyISOCode=objPartnerVendorAccount.CurrencyISOCode;
            bolIsUpdate=True;
            // Added for 3669834 Ends
            if(bolIsUpdate){
                lstClaimerToUpdate.add(objClaimerRec);
            }
        }
    }
    
    // Added for 3595600 Starts
    
    /**
     * @description : Method use to update/create Claimer records
     * @param : String strClaimerRecId,Account objPartnerVendorAccount
     * @return : void
    */
    
    public void updateCreateClaimerRecordForVendor(String strClaimerRecId,Account objPartnerVendorAccount){
        String strCC_PO = objPartnerVendorAccount.Company_Code__c+'_'+objPartnerVendorAccount.WC_Purchase_Organization__r.WC_Purchase_Organisation_Name__c;
        if(mapDomainClass.containsKey(strCC_PO) && mapDomainClass.get(strCC_PO) != null){
            Account objClaimerRec=new Account();
            if(strClaimerRecId==''){
                objClaimerRec.Name=objPartnerVendorAccount.Name;
                objClaimerRec.RecordTypeId=accClaimerRecordTypeId; 
                objClaimerRec.WC_Country__c=objPartnerVendorAccount.WC_Vendor_Name__r.WC_Home_Address__CountryCode__s;
                objClaimerRec.WC_Vendor__c=objPartnerVendorAccount.WC_Vendor_Name__c;
                objClaimerRec.WC_Home_Address__City__s=objPartnerVendorAccount.WC_Home_Address__City__s;
                objClaimerRec.WC_Home_Address__CountryCode__s=objPartnerVendorAccount.WC_Home_Address__CountryCode__s;
                objClaimerRec.WC_Home_Address__PostalCode__s=objPartnerVendorAccount.WC_Home_Address__PostalCode__s;
                objClaimerRec.WC_Home_Address__StateCode__s=objPartnerVendorAccount.WC_Home_Address__StateCode__s;
                objClaimerRec.WC_Home_Address__Street__s=objPartnerVendorAccount.WC_Home_Address__Street__s;
                objClaimerRec.WC_Language__c=objPartnerVendorAccount.WC_Vendor_Name__r.WC_Language__c;
                if(objPartnerVendorAccount.WC_Home_Address__CountryCode__s !=null && mapCountryToCountryConfig.containskey(objPartnerVendorAccount.WC_Home_Address__CountryCode__s) 
                    && mapCountryToCountryConfig.get(objPartnerVendorAccount.WC_Home_Address__CountryCode__s) != null){
                    objClaimerRec.WC_Region__c=mapCountryToCountryConfig.get(objPartnerVendorAccount.WC_Home_Address__CountryCode__s).WC_Region__c;
                    objClaimerRec.WC_Cluster__c=mapCountryToCountryConfig.get(objPartnerVendorAccount.WC_Home_Address__CountryCode__s).WC_Cluster__c;
                }  
                objClaimerRec.WC_Reporting_Organization__c='PH';
                objClaimerRec.WC_Purchase_Organization__c=objPartnerVendorAccount.WC_Purchase_Organization__c;
                objClaimerRec.WC_Goods_Supplier__c=objPartnerVendorAccount.Id;
                objClaimerRec.WC_Start_Date__c=System.Today();
                objClaimerRec.WC_Status__c='Initial';
                objClaimerRec.WC_Claimer_Class__c='999999';
                objClaimerRec.WC_Authorization_AYS_RMS__c='Direct Workshops';
                objClaimerRec.WC_Claimer_Category__c='CA01';
                objClaimerRec.WC_IRIS_Code_Mandatory__c=True;
                objClaimerRec.WC_Service_Center__c=True;
                objClaimerRec.WC_SAP_Identification__c = objPartnerVendorAccount.WC_SAP_Identification__c;
                // Added for 3669834 Starts
                objClaimerRec.CurrencyISOCode=objPartnerVendorAccount.CurrencyISOCode;
                // Added for 3669834 Ends
                lstClaimerToCreate.add(objClaimerRec);
            }
            else{
                objClaimerRec.Id=strClaimerRecId;
                Boolean bolIsUpdate=False;
                if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) && mapOldAccounts.get(objPartnerVendorAccount.Id).Name != objPartnerVendorAccount.Name){
                    objClaimerRec.Name=objPartnerVendorAccount.Name;
                    bolIsUpdate=True;
                }
                if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) 
                    && mapOldAccounts.get(objPartnerVendorAccount.Id).WC_Home_Address__City__s != objPartnerVendorAccount.WC_Home_Address__City__s){
                    objClaimerRec.WC_Home_Address__City__s=objPartnerVendorAccount.WC_Home_Address__City__s;
                    bolIsUpdate=True;
                }
                if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) 
                    && mapOldAccounts.get(objPartnerVendorAccount.Id).WC_Home_Address__CountryCode__s != objPartnerVendorAccount.WC_Home_Address__CountryCode__s){
                    objClaimerRec.WC_Home_Address__CountryCode__s=objPartnerVendorAccount.WC_Home_Address__CountryCode__s;
                    bolIsUpdate=True;
                }
                if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) 
                    && mapOldAccounts.get(objPartnerVendorAccount.Id).WC_Home_Address__PostalCode__s != objPartnerVendorAccount.WC_Home_Address__PostalCode__s){
                    objClaimerRec.WC_Home_Address__PostalCode__s=objPartnerVendorAccount.WC_Home_Address__PostalCode__s;
                    bolIsUpdate=True;
                }
                if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) 
                    && mapOldAccounts.get(objPartnerVendorAccount.Id).WC_Home_Address__StateCode__s != objPartnerVendorAccount.WC_Home_Address__StateCode__s){
                    objClaimerRec.WC_Home_Address__StateCode__s=objPartnerVendorAccount.WC_Home_Address__StateCode__s;
                    bolIsUpdate=True;
                }
                if(mapOldAccounts.containsKey(objPartnerVendorAccount.Id) 
                    && mapOldAccounts.get(objPartnerVendorAccount.Id).WC_Home_Address__Street__s != objPartnerVendorAccount.WC_Home_Address__Street__s){
                    objClaimerRec.WC_Home_Address__Street__s=objPartnerVendorAccount.WC_Home_Address__Street__s;
                    bolIsUpdate=True;
                }
                // Added for 3669834 Starts
                objClaimerRec.CurrencyISOCode=objPartnerVendorAccount.CurrencyISOCode;
                // Added for 3669834 Ends
                if(bolIsUpdate){
                    lstClaimerToUpdate.add(objClaimerRec);
                }
            }
        }
    }
    
    // Added for 3595600 Ends

    /**
     * @description : Method to insert error logs for failed records
     * @param : List<Database.SaveResult> saveResultList
     * @return : void
    */
    
    public void insertFailedRecords(List<Database.SaveResult> saveResultList){
        for(Database.SaveResult sr : saveResultList){
            if (!sr.isSuccess()){
                for(Database.Error err : sr.getErrors()){
                    WC_ErrorLoggerClass.ErrorLog log=new WC_ErrorLoggerClass.ErrorLog();
                    log.errorDescription='The following error has occurred' + err.getMessage() ;
                    log.messageBody=err.getStatusCode()+' - Account fields that affected this error: '+err.getFields();
                    WC_ErrorLoggerClass.addErrorLog(Log);
                }
            }
        }
    }
}