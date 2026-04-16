/**
* @description       : 
* @author            : ChangeMeIn@UserSettingsUnder.SFDoc
* @group             : 
* @last modified on  : 05-23-2025
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public class WC_SafetyAndQualityCaseCreationBatch implements Database.Batchable<SObject>, Database.stateful, Database.AllowsCallouts  {
    
    public List<String> claimIds;
    public TW_Extraction_Detail__c twExdetail;
    public DateTime lastBatchRun;
    public DateTime currentDateTime;
    public WC_SafetyAndQualityCaseCreationBatch (DateTime lastBatchRun) {
        this.lastBatchRun = lastBatchRun;
        this.claimIds = new List<String>();
        currentDateTime = system.now();
    }
    
    /**
* @description  query all the claim records 
* @param bc
*/ 
    public Database.QueryLocator start(Database.BatchableContext bc) {
        twExdetail = [SELECT Id,WC_lastrun_Casecreation_batch__c FROM TW_Extraction_Detail__c LIMIT 1];
        String query = 'SELECT id, WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id, WC_ClaimType__c, Account__r.id, WC_Claim_Origin_Country_Code__c, WC_Purchase_Date__c, WC_Symptom__c,WC_Symptom_Code_1__c,WC_Symptom_Code_2__c, WC_Symptom_Code_3__c,WC_Q_R_Symptom_Coding_Id__c,' +
            'CurrencyIsoCode, WC_Product_Model__r.Main_Article_Group_Code__c, WC_FCP_Plus_Price__c, Account__r.WC_Ship_To_Partner__c, WC_Product_Model__r.Name, WC_Has_Extended_Warranty__c, ' +
            'WC_Product_Model__r.Article_Group_Code__c, WC_Total_Credit_Amount_Cur__c, WC_Claim_Country__c, WC_Consumer_EmailAddr__c, WC_Consumer_Country__c, WC_Extended_Warranty_Identification__c, ' +
            'WC_Dealer_Ship_To_Identification__r.WC_Sales_Area__r.WC_Sales_Organization__c, WC_Credit_Domain__c, WC_Claim_Origin__c, WC_Consumer_Zip_Code__c, ' +
            'Account__r.WC_SPM_Customer_Group__c, WC_Associated_Product_Group_id__c, WC_Status__c,  WC_Description__c,WC_Case__c, ' +
            'WC_Interim_Status__c, Account__r.WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Sales_Organization__c, WC_Consumer_Name__c, WC_Internal_Claimer_Acc__r.WC_Home_Address__CountryCode__s, ' +
            'Account__r.WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Distribution_Channel__c, WC_Reimbursement_Domain__c, WC_Consumer_Address__c, WC_Production_number__c, ' +
            'Account__r.WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Division__c, account__c, WC_Internal_Claimer_Acc__c, account__r.wc_vendor_name__c, ' +
            'WC_Dealer_Ship_To_Identification__r.WC_Sales_Area__r.WC_Distribution_Channel__c, WC_Voucher_Identification__c, WC_Consumer_Phone_Number__c, ' +
            'WC_Claimer_Class_Code__c, WC_Management_Fees__c,  Account__r.WC_Management_Fees__c, WC_Internal_Claimer_Acc__r.WC_Language__c, ' +
            'WC_Dealer_Ship_To_Identification__r.WC_Sales_Area__r.WC_Division__c, WC_Internal_Claimer_Acc__r.WC_Ship_To_Partner__r.CurrencyIsoCode, ' +
            'WC_In_Warranty__c, WC_Internal_Claimer_Acc__r.WC_Customer__r.WC_Customer_Classification_Code__c, Account__r.Wc_language__c ,' +
            'WC_Internal_Claimer_Acc__r.WC_Ship_To_SAP_Id__c ' +
            'FROM WC_Claim__c WHERE (WC_Status__c = \'Valorised\' OR WC_Status__c = \'Rejected\') AND WC_Case__c = null AND  WC_Claim_Origin__c != \'Service Desk\' AND WC_Consumer_Country__c !=null AND ( WC_Consumer_EmailAddr__c !=null OR WC_Consumer_Phone_Number__c !=null) AND WC_Consumer_Name__c !=null ';
        
        string frmt = 'yyyy-MM-dd\'T\'HH:mm:ss\'Z\'';
        if(twExdetail.WC_lastrun_Casecreation_batch__c == null){    
            query +=  'AND CreatedDate < '+DateTime.valueOf(currentDateTime).formatGMT(frmt);
        }
        else {
            String frmtLastDate = DateTime.valueOf(twExdetail.WC_lastrun_Casecreation_batch__c).formatGMT(frmt);
            String frmtCurrentDate = DateTime.valueOf(currentDateTime).formatGMT(frmt);       
            query += 'AND ((CreatedDate > '+frmtLastDate+' AND CreatedDate < '+frmtCurrentDate+' ) OR ( LastModifiedDate >'+frmtLastDate+ '))';
        }
        return Database.getQueryLocator(query);
    }
    
    /**
* @description  process all claim records 
* @param bc
* @param scope
*/ 
    public void execute(Database.BatchableContext bc, List<WC_Claim__c> scope) {
        for(WC_Claim__c wc : scope){
            try{
                if(String.isNotBlank(wc.WC_Description__c) && wc.WC_Description__c != null){
                    boolean isSafety = WC_claimscreen_utlityClass.safetycheck(wc.WC_Description__c, wc.Account__r.Wc_language__c);
                    if((wc.WC_Status__c == 'Rejected' && isSafety == true) || (wc.WC_Status__c == 'Valorised')){
                        WC_claimscreen_utlityClass.createRecords(wc,isSafety);
                        claimIds.add(wc.id);
                    }
                }
            }
            catch(exception ex){
                WC_ErrorLoggerClass.createErrorLog('WCMS','WC_SafetyAndQualityCaseCreationBatch finish ',ex.getMessage(),ex,'',wc.id,'Claim Update');
            }
        }
    }
    
    /**
* @description  update the extraction record, update the case Ids on claim
* @param bc
*/ 
    public void finish(Database.BatchableContext bc) {
        TW_Extraction_Detail__c tw = new TW_Extraction_Detail__c();
        tw.id = twExdetail.id;
        tw.WC_lastrun_Casecreation_batch__c = currentDateTime;
        try{
            update tw;
        }
        catch(exception ex){
            WC_ErrorLoggerClass.createErrorLog('WCMS','WC_SafetyAndQualityCaseCreationBatch finish ',ex.getMessage(),ex,'',null,'TW_Extraction_Detail__c Update');
        }
        if(claimIds.size()>0){
            try{
                WC_claimscreen_utlityClass.updateCaseIdsonClaim(claimIds); 
            }
            catch(exception ex){
                WC_ErrorLoggerClass.createErrorLog('WCMS','WC_SafetyAndQualityCaseCreationBatch finish ',ex.getMessage(),ex,'',null,'Claim Update');
            }
        }
    }
}