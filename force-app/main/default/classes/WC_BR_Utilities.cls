/*===================================================================================
* Class :           WC_BR_Utilities SIT Org
* Author :          Sanjay jangid
* Version :         1.0
* Description :     This class used in Business Rule screening.
* Created Date :    12-August-2024
* Iteration :       
* Date Modified             Modified By             Description of the update
==================================================================================*/
/**
* @description  This class used in Business Rule screening.
*/
Public without sharing class WC_BR_Utilities {
    public static final string tobeReviewedStatus ='To be Reviewed'; 
    public static final string acceptedStatus ='Accepted'; 
    public static final string refusedStatus ='Refused'; 
    public static final string rejectedStatus ='Rejected'; 
    public static final string businessRuleStatus ='Business Rules Completed'; 
    public static final string conditionCode ='Condition Code';
    public static final string repairCode ='Repair Code';
    public static final string defectCode ='Defect Code';
    public static final string symptomCode ='Symptom Code';
    public static final string sectionCode ='Section Code';
    public static final string notApplicable ='Not Applicable';
    /**
* @description  getBRResult
* @param claimIdList
*/
    @InvocableMethod(label='Run_BusinessRule')
    public static void getBRResult(List<Id> claimIdList){
        String claimId;
        boolean mnrStatus = false;
        Map <String,String> ruleResult = new Map<String,String>();
        Map<String,Integer> resultCount = new Map<String,Integer>{'Accepted' => 0,'Refused' => 0,'Rejected' => 0,'To be Reviewed' => 0};
            for(Id rec : claimIdList){
                claimId = String.valueOf(rec);
            }
        WC_Claim__c clmRec = new WC_Claim__c();
        WC_Country_Config__mdt countryConfig = new WC_Country_Config__mdt();
        WC_Associated_Product_Group__c apg = new WC_Associated_Product_Group__c();
        WC_Associated_Product_Group__c apgWhom = new WC_Associated_Product_Group__c();
        WC_Product_Service_Policy__c prodServicePol = new WC_Product_Service_Policy__c();
        WC_Claimer_Configuration__c claimerConfig = new WC_Claimer_Configuration__c();
        List<WC_Voucher__c> vocherLst = new List<WC_Voucher__c>();
        Map<String,WC_Additional_Cost_Category__c> masterData = new Map<String,WC_Additional_Cost_Category__c> ();
        Set<String> chargingType = new Set<String>();
        boolean claimerConfigAuthProcess;
        boolean claimerConfigIRISCoding;
        Map<String,Integer> duplicateProd = new Map<String,Integer>();
        List<WC_IRIS_Codes__c> validCONList = new List<WC_IRIS_Codes__c>();
        List<WC_IRIS_Codes__c> validRPCList = new List<WC_IRIS_Codes__c>();
        List<WC_IRIS_Codes__c> validDEFList = new List<WC_IRIS_Codes__c>();
        List<WC_IRIS_Codes__c> validSECList = new List<WC_IRIS_Codes__c>();
        List<WC_IRIS_Codes__c> validSYMList = new List<WC_IRIS_Codes__c>();
        Set<String> conSet = new Set<String>();
        Set<String> defSet = new Set<String>();
        Set<String> rpcSet = new Set<String>();
        Set<String> secSet = new Set<String>();
        Set<String> symSet = new Set<String>();
        Map<String,Set<String>> validCodeMap = new Map<String,Set<String>>();
        try{
            if(!String.isBlank(claimId)){
                clmRec=[SELECT Id,Name,WC_Consumer_Name__c,WC_Product_Model__c,WC_Production_number__c,WC_Claim_Id__c,WC_Product_Model__r.WC_Model_Number__c,WC_Stock_Repair__c,
                        WC_Product_Model__r.Business_Unit_Code__c,WC_Claim_Type__c,WC_ClaimType__c,Account__r.WC_Authorization_Process__c,WC_Product_Model__r.Name,Account__c,
                        Account__r.WC_Open_Box_Allowed__c,Account__r.WC_Voucher_Allowed__c,WC_Dealer_Ship_To_Identification__c,WC_Exchange_Product_to_consumer__c,
                        WC_Claim_Country__c,WC_Repair_Completed_date__c,WC_Quantity__c,WC_Has_Extended_Warranty__c,WC_CSX_Rule__c,WC_Invalid_Extended_Warranty_Details__c,
                        WC_Extended_Warranty_Identification__c,WC_Date_Received_From_Consumer__c,WC_Date_Received_by_repairer__c,
                        CreatedDate,WC_Purchase_Date__c,WC_Claim_Reference_ID__c,WC_Batch_Identification__c,
                        WC_Associated_Product_Group_id__c,WC_Product_Service_Policy__c,WC_Derived_Purchase_Date__c,WC_Consumer_Address2__c,
                        WC_Product_Net_Price__c,WC_FCP_Plus_Price__c,Account__r.WC_NTF_Check__c,WC_Device_fault_Confirmation__c,WC_Consumer_District__c,
                        WC_Voucher_Identification__c,WC_Refusal_Count__c,WC_ACC_Rule__c, WC_ASR_Rule__c,WC_EXN_Rule__c,WC_Consumer_Region__c,
                        WC_CCL_Rule__c, WC_ASE_Rule__c, WC_AUT_Rule__c, WC_BLK_Rule__c, WC_CCA_Rule__c, WC_CLA_Rule__c,WC_Description__c,
                        WC_CLD_Rule__c, WC_CLR_Rule__c, WC_CON_Rule__c, WC_CQE_Rule__c, WC_DCC_Rule__c, WC_DCD_Rule__c,WC_MNI_Rule__c, 
                        WC_DEF_Rule__c, WC_EBM_Rule__c, WC_ICC_Rule__c, WC_MCC_Rule__c, WC_MNR_Rule__c, WC_OWA_Rule__c,WC_Associated_Product_Group_Vendor__c, 
                        WC_PRI_Rule__c, WC_RPC_Rule__c,WC_SEC_Rule__c,WC_SNP_Rule__c,WC_SPM_Rule__c,WC_SPQ_Rule__c,WC_RDA_Rule__c,WC_SYM_Rule__c,
                        WC_TCC_Rule__c,WC_VOC_Rule__c,WC_Exchange_by_Product__c,WC_Exchange_by_Product__r.Business_Unit_Code__c,WC_Internal_Claimer_Acc__c,
                        WC_Internal_Claimer_Acc__r.WC_IRIS_Code_Mandatory__c,WC_Internal_Claimer_Acc__r.WC_Authorization_Process__c,WC_Production_Date__c,
                        WC_Condition__c,WC_Repair__c,WC_Section__c,WC_Defect__c,WC_Symptom__c,Account__r.WC_IRIS_Code_Mandatory__c,
                        WC_VOU_Rule__c,WC_VOV_Rule__c,WC_VOX_Rule__c,WC_XPU_Rule__c,WC_CTR_Rule__c,WC_DAT_Rule__c,WC_Total_Credit_Amount__c,WC_Claimer_Config_Setting__c,
                        (SELECT Id,Name,WC_Quantity__c,WC_Spare_Part__r.WC_IsModule__c,WC_Price_Sales_Area__r.WC_Claimable__c,WC_Condition__c,WC_Repair__c,
                         WC_Section__c,WC_Defect__c,WC_Symptom__c FROM Claim_Repair_Data__r),
                        (SELECT Id,Name,WC_Charging_Type__c,WC_Quantity__c,WC_Unit_Price__c FROM ClaimAddCostCategory__r) 
                        FROM WC_Claim__c WHERE Id =:claimId];  
            }
            // Added for US-3840147
            for(Schema.FieldSetMember fld :SObjectType.WC_Claim__c.FieldSets.WC_BR_Field_Set.getFields()) {
               if(clmRec.get(fld.getFieldPath()) != notApplicable){
                  clmRec.put(fld.getFieldPath(),notApplicable); 
               }
            }

            // Checking for Claimer Config Setting
            if(!String.isBlank(clmRec.WC_Claimer_Config_Setting__c)){
                claimerConfig = [SELECT Id,WC_Authorization_Process__c,WC_IRIS_Code_Mandatory__c FROM WC_Claimer_Configuration__c 
                                 WHERE Id =:clmRec.WC_Claimer_Config_Setting__c];
                claimerConfigAuthProcess = claimerConfig.WC_Authorization_Process__c;
                claimerConfigIRISCoding =  claimerConfig.WC_IRIS_Code_Mandatory__c;    
            }else {
                claimerConfigAuthProcess = clmRec.WC_Internal_Claimer_Acc__r.WC_Authorization_Process__c;
                claimerConfigIRISCoding = clmRec.Account__r.WC_IRIS_Code_Mandatory__c;
            }
            
            if(claimerConfigIRISCoding){
                if(!String.isBlank(clmRec.WC_Condition__c)){
                    conSet.add(clmRec.WC_Condition__c);
                }
                if(!String.isBlank(clmRec.WC_Repair__c)){
                    rpcSet.add(clmRec.WC_Repair__c);
                }
                if(!String.isBlank(clmRec.WC_Section__c)){
                    secSet.add(clmRec.WC_Section__c);
                }
                if(!String.isBlank(clmRec.WC_Defect__c)){
                    defSet.add(clmRec.WC_Defect__c);
                }
                if(!String.isBlank(clmRec.WC_Symptom__c)){
                    symSet.add(clmRec.WC_Symptom__c);
                }
                // Check if Claim Type Repair
                if(clmRec.WC_ClaimType__c == 'R' && clmRec.Claim_Repair_Data__r.Size()>0){
                    for(WC_Claim_Repair_Data__c rec : clmRec.Claim_Repair_Data__r){
                        if(!String.isBlank(rec.WC_Condition__c)){
                            conSet.add(rec.WC_Condition__c);
                        }
                        if(!String.isBlank(rec.WC_Defect__c)){
                            defSet.add(rec.WC_Defect__c);
                        }
                        if(!String.isBlank(rec.WC_Repair__c)){
                            rpcSet.add(rec.WC_Repair__c);
                        }
                        if(!String.isBlank(rec.WC_Section__c)){
                            secSet.add(rec.WC_Section__c);
                        }
                        if(!String.isBlank(rec.WC_Symptom__c)){
                            symSet.add(rec.WC_Symptom__c);
                        }
                    }
                }
            }  
            
            if(conSet.size()>0){
                validCONList=[SELECT Id,WC_Code__c,WC_Code_Type__c FROM WC_IRIS_Codes__c WHERE WC_Code_Type__c = :conditionCode AND WC_Code__c IN :conSet];
                if(validCONList.size()>0){
                    for(WC_IRIS_Codes__c rec :validCONList ){
                        if(validCodeMap.containskey(rec.WC_Code_Type__c)){
                            validCodeMap.get(rec.WC_Code_Type__c).add(rec.WC_Code__c);
                        }
                        else{
                            validCodeMap.put(rec.WC_Code_Type__c,new Set<String>{rec.WC_Code__c});
                        }
                    } 
                }
            }
            if(defSet.size()>0){
                validDEFList=[SELECT Id,WC_Code__c,WC_Code_Type__c FROM WC_IRIS_Codes__c WHERE WC_Code_Type__c = :defectCode AND  WC_Code__c IN :defSet];
                if(validDEFList.size()>0){
                    for(WC_IRIS_Codes__c rec :validDEFList ){
                        if(validCodeMap.containskey(rec.WC_Code_Type__c)){
                            validCodeMap.get(rec.WC_Code_Type__c).add(rec.WC_Code__c);
                        }
                        else{
                            validCodeMap.put(rec.WC_Code_Type__c,new Set<String>{rec.WC_Code__c});
                        }
                    }
                }                
            }
            if(rpcSet.size()>0){
                validRPCList=[SELECT Id,WC_Code__c,WC_Code_Type__c FROM WC_IRIS_Codes__c WHERE WC_Code_Type__c = :repairCode AND  WC_Code__c IN :rpcSet];
                if(validRPCList.size()>0){
                    for(WC_IRIS_Codes__c rec :validRPCList ){
                        if(validCodeMap.containskey(rec.WC_Code_Type__c)){
                            validCodeMap.get(rec.WC_Code_Type__c).add(rec.WC_Code__c);
                        }
                        else{
                            validCodeMap.put(rec.WC_Code_Type__c,new Set<String>{rec.WC_Code__c});
                        }
                    }
                }
            }
            if(secSet.size()>0){
                validSECList=[SELECT Id,WC_Code__c,WC_Code_Type__c FROM WC_IRIS_Codes__c WHERE WC_Code_Type__c = :sectionCode AND  WC_Code__c IN :secSet];
                if(validSECList.size()>0){
                    for(WC_IRIS_Codes__c rec :validSECList){
                        if(validCodeMap.containskey(rec.WC_Code_Type__c)){
                            validCodeMap.get(rec.WC_Code_Type__c).add(rec.WC_Code__c);
                        }
                        else{
                            validCodeMap.put(rec.WC_Code_Type__c,new Set<String>{rec.WC_Code__c});
                        }
                    }
                }
            }
            if(symSet.size()>0){
                validSYMList=[SELECT Id,WC_Code__c,WC_Code_Type__c FROM WC_IRIS_Codes__c WHERE WC_Code_Type__c = :symptomCode AND  WC_Code__c IN :symSet];
                if(validSYMList.size()>0){
                    for(WC_IRIS_Codes__c rec :validSYMList){
                        if(validCodeMap.containskey(rec.WC_Code_Type__c)){
                            validCodeMap.get(rec.WC_Code_Type__c).add(rec.WC_Code__c);
                        }
                        else{
                            validCodeMap.put(rec.WC_Code_Type__c,new Set<String>{rec.WC_Code__c});
                        }
                    }
                }
            }
            if(!String.isBlank(clmRec.WC_Product_Service_Policy__c)){
                prodServicePol= [SELECT  Id,Name,WC_Master_Product__c,WC_Service_Policy__c,Authorization_Process_Applicable__c,WC_Claimable__c FROM WC_Product_Service_Policy__c
                                 WHERE Id =:clmRec.WC_Product_Service_Policy__c];
            }
            if(!String.isBlank(clmRec.WC_Claim_Country__c)){
                countryConfig=[SELECT Id,Repair_Time_limit_In_days__c,WC_Country_ISO_Code__c,DeveloperName,
                               WC_Max_Refusal__c,WC_Max_Claim_Time_To_Claim_Months__c FROM WC_Country_Config__mdt 
                               WHERE WC_Country_ISO_Code__c =:clmRec.WC_Claim_Country__c];
            }
            if(!String.isBlank(clmRec.WC_Associated_Product_Group_id__c)){
                apgWhom = [SELECT Id,WC_Blocked_For_Claiming__c,WC_Voucher__c FROM WC_Associated_Product_Group__c 
                           WHERE Id = :clmRec.WC_Associated_Product_Group_id__c];
            }
            // ASP group for vendor 
            if(!String.isBlank(clmRec.WC_Associated_Product_Group_Vendor__c)){
                apg = [SELECT Id,WC_Blocked_For_Claiming__c,WC_Voucher__c,(SELECT Id,Name,WC_Charging_Amount_Per_Unit__c,WC_Max_No_of_Units__c,
                                                                           WC_Additional_Cost_Category__c FROM Additional_Cost_Categories__r) FROM WC_Associated_Product_Group__c 
                       WHERE Id = :clmRec.WC_Associated_Product_Group_Vendor__c];
                
                if(apg.Additional_Cost_Categories__r.size()>0){
                    for(WC_Additional_Cost_Category__c rec : apg.Additional_Cost_Categories__r){
                        masterData.put(rec.WC_Additional_Cost_Category__c,rec);
                    }  
                }
            }
            // Need a country for filtring the data 
            List<WC_BR_Config_Setting__mdt> activeRuleList=[SELECT Id,WC_Country__c,WC_Result__c,WC_Rule_Desc_Int__c,WC_Rule_Desc_Ext__c,
                                                            WC_Rule_Name__c,WC_Status__c FROM WC_BR_Config_Setting__mdt
                                                            WHERE WC_Status__c = 'Active' AND WC_Country__c =:clmRec.WC_Claim_Country__c];
            for(WC_BR_Config_Setting__mdt record : activeRuleList){
                ruleResult.put(record.WC_Rule_Name__c,record.WC_Result__c);
            }
            /*****************************Rules Related to Cost Categories ACC MCC TCC********************************/
            if(clmRec.ClaimAddCostCategory__r.size() > 0){
                for(WC_Claim_Additional_Cost_Category__c rec : clmRec.ClaimAddCostCategory__r){
                    chargingType.add(rec.WC_Charging_Type__c);
                    if(masterData.containsKey(rec.WC_Charging_Type__c)){
                        if((rec.WC_Quantity__c > masterData.get(rec.WC_Charging_Type__c).WC_Max_No_of_Units__c) && ruleResult.containsKey('MCC')){
                            clmRec.WC_MCC_Rule__c=ruleResult.get('MCC');
                            //store the result count
                            resultCount.put(ruleResult.get('MCC'),resultCount.get(ruleResult.get('MCC'))+1);
                        }
                    }
                    else{
                        if(ruleResult.containsKey('ACC')){
                            clmRec.WC_ACC_Rule__c=ruleResult.get('ACC');
                            //store the result count
                            resultCount.put(ruleResult.get('ACC'),resultCount.get(ruleResult.get('ACC'))+1);
                        }  
                    }
                }
                if((clmRec.ClaimAddCostCategory__r.size() > chargingType.size()) && ruleResult.containsKey('TCC')){
                    clmRec.WC_TCC_Rule__c=ruleResult.get('TCC'); 
                    //store the result count
                    resultCount.put(ruleResult.get('TCC'),resultCount.get(ruleResult.get('TCC'))+1); 
                }
            }
            /*****************************ASE Rule********************************/
            if(clmRec.WC_ClaimType__c != 'E' && clmRec.WC_ClaimType__c != '1' && clmRec.WC_ClaimType__c !='A' ){
                //  do nothing
            }else if(prodServicePol.WC_Service_Policy__c == 'Repair' && 
                     (prodServicePol.Authorization_Process_Applicable__c && claimerConfigAuthProcess ) && 
                     ruleResult.containsKey('ASE')){
                         clmRec.WC_ASE_Rule__c=ruleResult.get('ASE');
                         //store the result count
                         resultCount.put(ruleResult.get('ASE'),resultCount.get(ruleResult.get('ASE'))+1);
                     }
            
            /*****************************ASR Rule********************************/
            if(clmRec.WC_ClaimType__c == 'R' && prodServicePol.WC_Service_Policy__c == 'Exchange' && 
               (prodServicePol.Authorization_Process_Applicable__c  && claimerConfigAuthProcess ) && ruleResult.containsKey('ASR') ){
                   clmRec.WC_ASR_Rule__c = ruleResult.get('ASR');
                   //store the result count
                   resultCount.put(ruleResult.get('ASR'),resultCount.get(ruleResult.get('ASR'))+1);
               }
            /*****************************VOU Rule********************************/
            if(clmRec.WC_ClaimType__c == 'A' && apgWhom.WC_Voucher__c == FALSE && ruleResult.containsKey('VOU')){
                clmRec.WC_VOU_Rule__c =ruleResult.get('VOU');
                //store the result count
                resultCount.put(ruleResult.get('VOU'),resultCount.get(ruleResult.get('VOU'))+1); 
            }
            /*****************************BLK Rule********************************/
            if((clmRec.WC_ClaimType__c =='E' || clmRec.WC_ClaimType__c =='1' || clmRec.WC_ClaimType__c =='A') && ruleResult.containsKey('BLK') ){
                // check for both Whom and  Myself
                if(apg.WC_Blocked_For_Claiming__c && apgWhom.WC_Blocked_For_Claiming__c){
                    clmRec.WC_BLK_Rule__c =ruleResult.get('BLK');
                    //store the result count
                    resultCount.put(ruleResult.get('BLK'),resultCount.get(ruleResult.get('BLK'))+1);
                }
            }
            else {
                // Check for Myself
                if(apg.WC_Blocked_For_Claiming__c){
                    clmRec.WC_BLK_Rule__c =ruleResult.get('BLK');
                    //store the result count
                    resultCount.put(ruleResult.get('BLK'),resultCount.get(ruleResult.get('BLK'))+1);
                }
            }
            /*****************************CCL Rule********************************/
            if(clmRec.WC_Exchange_Product_to_consumer__c && String.isBlank(clmRec.WC_Consumer_Name__c) && String.isBlank(clmRec.WC_Consumer_Address2__c) &&
               String.isBlank(clmRec.WC_Consumer_District__c) && String.isBlank(clmRec.WC_Consumer_Region__c) && String.isBlank(clmRec.WC_Description__c)
               && String.isBlank(clmRec.WC_Consumer_Country__c) && String.isBlank(clmRec.WC_Consumer_EmailAddr__c) && String.isBlank(clmRec.WC_Consumer_Phone_Number__c)
               && String.isBlank(clmRec.WC_Consumer_Zip_Code__c) && ruleResult.containsKey('CCL')){
                   clmRec.WC_CCL_Rule__c =ruleResult.get('CCL');
                   //store the result count
                   resultCount.put(ruleResult.get('CCL'),resultCount.get(ruleResult.get('CCL'))+1);
               }
            /*****************************CLA Rule********************************/
            if(prodServicePol.WC_Claimable__c == False && ruleResult.containsKey('CLA')){
                clmRec.WC_CLA_Rule__c =ruleResult.get('CLA');
                //store the result count
                resultCount.put(ruleResult.get('CLA'),resultCount.get(ruleResult.get('CLA'))+1);
            }
            /*****************************CLD Rule********************************/
                if(clmRec.WC_Repair_Completed_date__c !=null &&  ruleResult.containsKey('CLD') && 
                (clmRec.WC_Repair_Completed_date__c.addMonths(Integer.ValueOf(countryConfig.WC_Max_Claim_Time_To_Claim_Months__c))) <= Date.ValueOf(clmRec.CreatedDate)) { 
                    clmRec.WC_CLD_Rule__c =ruleResult.get('CLD');
                    //store the result count
                    resultCount.put(ruleResult.get('CLD'),resultCount.get(ruleResult.get('CLD'))+1);
                } 
            
            /*****************************CLR****************************/
            //Need to check Logic
            if(clmRec.Claim_Repair_Data__r.size() > 0 && ruleResult.containsKey('CLR')){
                for(WC_Claim_Repair_Data__c rec : clmRec.Claim_Repair_Data__r){
                    if((!String.isBlank(rec.WC_Price_Sales_Area__c)) && rec.WC_Price_Sales_Area__r.WC_Claimable__c == False){
                        clmRec.WC_CLR_Rule__c =ruleResult.get('CLR'); 
                        resultCount.put(ruleResult.get('CLR'),resultCount.get(ruleResult.get('CLR'))+1);
                    }
                }
            }
            //-------------------------------PRI Rule-----------------------
            //Need to check logic
            if(clmRec.Claim_Repair_Data__r.size() > 0 && ruleResult.containsKey('PRI') && clmRec.WC_ClaimType__c == 'R'){
                for(WC_Claim_Repair_Data__c rec : clmRec.Claim_Repair_Data__r){
                    if(rec.WC_Price_Sales_Area__c == null ||rec.WC_Quantity__c == null || rec.WC_Quantity__c <= 0){
                        clmRec.WC_PRI_Rule__c =ruleResult.get('PRI');//PRI applicable 
                        resultCount.put(ruleResult.get('PRI'),resultCount.get(ruleResult.get('PRI'))+1);
                    }
                }
                //store the result count
            }
            //************************************************************************************************
            // CON/RPC/SEC/DEF/SYM Rules Related to IRIS Coding // RPC/SEC/DEF REapir Data
            //--------------------------------------------------
            if(claimerConfigIRISCoding && clmRec.WC_ClaimType__c !='T'){
                if(ruleResult.containsKey('CON') && 
                (String.isBlank(clmRec.WC_Condition__c)|| (validCodeMap.get(conditionCode) == null || !validCodeMap.get(conditionCode).Contains(clmRec.WC_Condition__c)))){
                    clmRec.WC_CON_Rule__c =ruleResult.get('CON');//CON Applicable
                    //store the result count
                    resultCount.put(ruleResult.get('CON'),resultCount.get(ruleResult.get('CON'))+1);
                }
                if(ruleResult.containsKey('RPC') && (String.isBlank(clmRec.WC_Repair__c) || (validCodeMap.get(repairCode) == null || !validCodeMap.get(repairCode).Contains(clmRec.WC_Repair__c)))){
                    clmRec.WC_RPC_Rule__c =ruleResult.get('RPC');// RPC Applicable
                    //store the result count
                    resultCount.put(ruleResult.get('RPC'),resultCount.get(ruleResult.get('RPC'))+1);
                }
                if(ruleResult.containsKey('SEC') && (String.isBlank(clmRec.WC_Section__c) || (validCodeMap.get(sectionCode) == null || !validCodeMap.get(sectionCode).Contains(clmRec.WC_Section__c)))){
                    clmRec.WC_SEC_Rule__c =ruleResult.get('SEC'); // SEC Applicable
                    //store the result count
                    resultCount.put(ruleResult.get('SEC'),resultCount.get(ruleResult.get('SEC'))+1);
                }
                if(ruleResult.containsKey('DEF') && (String.isBlank(clmRec.WC_Defect__c) || (validCodeMap.get(defectCode) == null || !validCodeMap.get(defectCode).Contains(clmRec.WC_Defect__c)))){
                    clmRec.WC_DEF_Rule__c =ruleResult.get('DEF');// DEF Applicable
                    //store the result count
                    resultCount.put(ruleResult.get('DEF'),resultCount.get(ruleResult.get('DEF'))+1);
                }
                if(ruleResult.containsKey('SYM') && (String.isBlank(clmRec.WC_Symptom__c) || (validCodeMap.get(symptomCode) == null || !validCodeMap.get(symptomCode).Contains(clmRec.WC_Symptom__c)))){
                    clmRec.WC_SYM_Rule__c =ruleResult.get('SYM');// SYM Applicable
                    //store the result count
                    resultCount.put(ruleResult.get('SYM'),resultCount.get(ruleResult.get('SYM'))+1);
                }
                
                if(clmRec.WC_ClaimType__c =='R' && clmRec.Claim_Repair_Data__r.Size()>0){
                    for(WC_Claim_Repair_Data__c rec : clmRec.Claim_Repair_Data__r){
                        if(ruleResult.containsKey('RPC') && (String.isBlank(rec.WC_Repair__c) || (validCodeMap.get(repairCode) == null   
                         || !validCodeMap.get(repairCode).Contains(rec.WC_Repair__c)))){
                         clmRec.WC_RPC_Rule__c =ruleResult.get('RPC');// RPC Applicable
                         //store the result count
                        resultCount.put(ruleResult.get('RPC'),resultCount.get(ruleResult.get('RPC'))+1);
                         }
                        if(ruleResult.containsKey('SEC') && (String.isBlank(rec.WC_Section__c) || (validCodeMap.get(sectionCode) == null
                        || !validCodeMap.get(sectionCode).Contains(rec.WC_Section__c)))){
                        clmRec.WC_SEC_Rule__c =ruleResult.get('SEC'); // SEC Applicable
                         //store the result count
                        resultCount.put(ruleResult.get('SEC'),resultCount.get(ruleResult.get('SEC'))+1);
                         }
                        if(ruleResult.containsKey('DEF') && (String.isBlank(rec.WC_Defect__c) || (validCodeMap.get(defectCode) == null
                        || !validCodeMap.get(defectCode).Contains(rec.WC_Defect__c)))){
                        clmRec.WC_DEF_Rule__c =ruleResult.get('DEF');// DEF Applicable
                        //store the result count
                        resultCount.put(ruleResult.get('DEF'),resultCount.get(ruleResult.get('DEF'))+1);
                        }                        
                    }
                    
                }
            }
            
            for(WC_Claim_Repair_Data__c rec : clmRec.Claim_Repair_Data__r){
                if(duplicateProd.Containskey(rec.WC_Spare_Part__c)){
                    duplicateProd.put(rec.WC_Spare_Part__c,duplicateProd.get(rec.WC_Spare_Part__c)+1);
                }else{
                    duplicateProd.put(rec.WC_Spare_Part__c,1);
                }
                /*****************************SPM Rule********************************/
                if(rec.WC_Quantity__c>1 && rec.WC_Spare_Part__r.WC_IsModule__c && ruleResult.containsKey('SPM')){ 
                    clmRec.WC_SPM_Rule__c = ruleResult.get('SPM');
                    //store the result count
                    resultCount.put(ruleResult.get('SPM'),resultCount.get(ruleResult.get('SPM'))+1);
                } 
            }
            /*****************************SPQ Rule********************************/
            for(WC_Claim_Repair_Data__c rec : clmRec.Claim_Repair_Data__r){
                if((rec.WC_Quantity__c > 2 || duplicateProd.get(rec.WC_Spare_Part__c)>=2) && ruleResult.containsKey('SPQ')){
                    clmRec.WC_SPQ_Rule__c = ruleResult.get('SPQ');
                    //store the result count
                    resultCount.put(ruleResult.get('SPQ'),resultCount.get(ruleResult.get('SPQ'))+1);
                }
            }
            /*****************************CTR Rule********************************/
            if(clmRec.WC_Invalid_Extended_Warranty_Details__c && ruleResult.containsKey('CTR')){ 
                clmRec.WC_CTR_Rule__c =ruleResult.get('CTR');//CTR Applicable
                //Store the result count
                resultCount.put(ruleResult.get('CTR'),resultCount.get(ruleResult.get('CTR'))+1);
            }
            /*****************************DAT Rule********************************/
            if(((clmRec.WC_Date_Received_From_Consumer__c > Date.ValueOf(clmRec.createdDate)) ||(clmRec.WC_Date_Received_by_repairer__c > Date.ValueOf(clmRec.createdDate)) || 
                (clmRec.WC_Date_Received_From_Consumer__c > clmRec.WC_Repair_Completed_date__c) || 
                (clmRec.WC_Date_Received_by_repairer__c > clmRec.WC_Repair_Completed_date__c)|| 
                (clmRec.WC_Purchase_Date__c > clmRec.WC_Date_Received_From_Consumer__c) ||(clmRec.WC_Purchase_Date__c > clmRec.WC_Date_Received_by_repairer__c) ||
                (clmRec.WC_Derived_Purchase_Date__c > clmRec.WC_Date_Received_From_Consumer__c)
                ||(clmRec.WC_Derived_Purchase_Date__c > clmRec.WC_Date_Received_by_repairer__c)) && ruleResult.containsKey('DAT')) {
                    clmRec.WC_DAT_Rule__c =ruleResult.get('DAT'); // DAT Applicable
                    //store the result count
                    resultCount.put(ruleResult.get('DAT'),resultCount.get(ruleResult.get('DAT'))+1);
                }
            /*****************************DCC Rule********************************/
            if(!String.isBlank(clmRec.WC_Batch_Identification__c) && ruleResult.containsKey('DCC')){
                List<WC_Claim__c> claimL=[SELECT Id,WC_Claim_Id__c,WC_Batch_Identification__c FROM WC_Claim__c WHERE WC_Status__c NOT IN('Rejected', 'Refused','Submitted','Draft') AND
                                          WC_Claim_Id__c=:clmRec.WC_Claim_Id__c AND WC_Batch_Identification__c =:clmRec.WC_Batch_Identification__c AND Account__c =:clmRec.Account__c LIMIT 1];
                if(claimL.size()>0){
                    clmRec.WC_DCC_Rule__c = ruleResult.get('DCC'); //DCC Applicable
                    //store the result count
                    resultCount.put(ruleResult.get('DCC'),resultCount.get(ruleResult.get('DCC'))+1);
                }
            }
            /*****************************EXN Rule********************************/
            if(String.isBlank(clmRec.WC_Exchange_by_Product__c) && ruleResult.containsKey('EXN')){
                clmRec.WC_EXN_Rule__c = ruleResult.get('EXN'); 
                //store the result count
                resultCount.put(ruleResult.get('EXN'),resultCount.get(ruleResult.get('EXN'))+1);
            }
            /*****************************EBM Rule********************************/
            if(clmRec.WC_Product_Model__r.Business_Unit_Code__c != clmRec.WC_Exchange_by_Product__r.Business_Unit_Code__c &&  ruleResult.containsKey('EBM')){
                clmRec.WC_EBM_Rule__c = ruleResult.get('EBM'); 
                //store the result count
                resultCount.put(ruleResult.get('EBM'),resultCount.get(ruleResult.get('EBM'))+1);
            }        
            /*****************************ICC Rule********************************/
            if((String.isBlank(clmRec.WC_Associated_Product_Group_id__c) || String.isBlank(clmRec.WC_Product_Service_Policy__c)) && ruleResult.containsKey('ICC')){
                clmRec.WC_ICC_Rule__c = ruleResult.get('ICC');
                //store the result count
                resultCount.put(ruleResult.get('ICC'),resultCount.get(ruleResult.get('ICC'))+1);
            }
            /*****************************MNI Rule********************************/
            if(string.isBlank(clmRec.WC_Product_Model__c) && ruleResult.containsKey('MNI')){
                clmRec.WC_MNI_Rule__c = ruleResult.get('MNI');
                //store the result count
                resultCount.put(ruleResult.get('MNI'),resultCount.get(ruleResult.get('MNI'))+1);
            }
            /*****************************OWA Rule********************************/
            if(clmRec.WC_Claim_Type__c == 'CT90'  && ruleResult.containsKey('OWA')){
                clmRec.WC_OWA_Rule__c = ruleResult.get('OWA');
                //store the result count
                resultCount.put(ruleResult.get('OWA'),resultCount.get(ruleResult.get('OWA'))+1);
            }
            /*****************************RDA Rule********************************/
            if(((clmRec.WC_Stock_Repair__c == 'SR04' || clmRec.WC_Stock_Repair__c == 'SR01' ||clmRec.WC_Stock_Repair__c == 'SR02') 
                && clmRec.WC_Purchase_Date__c !=null) && ruleResult.containsKey('RDA')){
                    clmRec.WC_RDA_Rule__c = ruleResult.get('RDA');
                    //store the result count
                    resultCount.put(ruleResult.get('RDA'),resultCount.get(ruleResult.get('RDA'))+1);
                }
            //CSX Need to ask sudip // Not applicable 
            if(True){
                clmRec.WC_CSX_Rule__c = 'Not Applicable';
            }
            /*****************************SNP Rule********************************/
            if(clmRec.WC_Purchase_Date__c == null && clmRec.WC_Production_Date__c == null && ruleResult.containsKey('SNP')){
                clmRec.WC_SNP_Rule__c = ruleResult.get('SNP');
                //store the result count
                resultCount.put(ruleResult.get('SNP'),resultCount.get(ruleResult.get('SNP'))+1);
            }
            /*****************************VOC/VOV/VOX Rule********************************/
            if(clmRec.WC_Voucher_Identification__c != Null && clmRec.WC_ClaimType__c == 'A' && (ruleResult.containsKey('VOC') ||ruleResult.containsKey('VOV') || ruleResult.containsKey('VOX'))){
                vocherLst = [ SELECT Id,Name,WC_Expiration_Date__c,WC_Claim_Number__c,WC_Product_Name__c FROM WC_Voucher__c WHERE WC_Voucher_Number__c =:clmRec.WC_Voucher_Identification__c Limit 1];
                Date endDate;
                if(vocherLst.size()>0){
                    for(WC_Voucher__c rec : vocherLst){
                        endDate=rec.WC_Expiration_Date__c;
                    }
                }
                // VOC Applicable 
                if(vocherLst.size()>0  && vocherLst[0].WC_Claim_Number__c != null && ruleResult.containsKey('VOC')){
                    clmRec.WC_VOC_Rule__c = ruleResult.get('VOC');
                    //store the result count
                    resultCount.put(ruleResult.get('VOC'),resultCount.get(ruleResult.get('VOC'))+1);
                }
                // VOV Applicable 
                if(((vocherLst == null || vocherLst.isEmpty()) || clmRec.WC_Product_Model__r.Name != vocherLst[0].WC_Product_Name__c) && ruleResult.containsKey('VOV')){
                    clmRec.WC_VOV_Rule__c = ruleResult.get('VOV');
                    //store the result count
                    resultCount.put(ruleResult.get('VOV'),resultCount.get(ruleResult.get('VOV'))+1);
                }
                // VOX Applicable 
                if(vocherLst.size() > 0 && clmRec.WC_Date_Received_by_repairer__c > endDate && ruleResult.containsKey('VOX')){
                    clmRec.WC_VOX_Rule__c = ruleResult.get('VOX');
                    //store the result count
                    resultCount.put(ruleResult.get('VOX'),resultCount.get(ruleResult.get('VOX'))+1);
                }
            }
            /*****************************MNR Rule********************************/
            if(clmRec.WC_Refusal_Count__c >= countryConfig.WC_Max_Refusal__c && ruleResult.containsKey('MNR')){
                clmRec.WC_MNR_Rule__c = ruleResult.get('MNR');
                mnrStatus = true;
                //store the result count
                resultCount.put(ruleResult.get('MNR'),resultCount.get(ruleResult.get('MNR'))+1);
            }  
            /***********************Keep refused count logic with rule result **************************/
            if(resultCount.get(refusedStatus)>0){
                //status will be Refused
                if(mnrStatus == false){
                    clmRec.WC_Status__c=refusedStatus;
                }else{
                    clmRec.WC_Status__c=tobeReviewedStatus;
                }
                clmRec.WC_Interim_Status__c = businessRuleStatus;
                //Keep count of refusal US-3289571
                if(clmRec.WC_Refusal_Count__c>0){
                    clmRec.WC_Refusal_Count__c +=1; 
                }else{
                    clmRec.WC_Refusal_Count__c=1;
                }
            }else if(resultCount.get(rejectedStatus) > 0){
                //status will be Rejected
                clmRec.WC_Status__c=rejectedStatus;
                clmRec.WC_Claim_Result__c = rejectedStatus;
                clmRec.WC_Interim_Status__c = businessRuleStatus;
                clmRec.wc_Valorisation_Deleted_Date__c=system.now();
            }else if(resultCount.get(tobeReviewedStatus)> 0){
                //status will be To be reviewed 
                clmRec.WC_Status__c= tobeReviewedStatus;
                clmRec.WC_Interim_Status__c = businessRuleStatus;
            }
            else{
                clmRec.WC_Status__c = acceptedStatus;
                // Added for Story 3181033 Starts
                //split your label into a list of strings
                List<String> keywordChecklist = System.Label.ClaimType.split(',');
                if(keywordChecklist.contains(clmRec.WC_ClaimType__c) && clmRec.WC_Claim_Type__c != 'CT10' 
                   && clmRec.WC_Claim_Type__c != 'CT90'){
                       clmRec.WC_FCR_Relevant__c = true;// Changes related to US 3254265
                   }
                // Added for Story 3181033 Ends
                clmRec.WC_Interim_Status__c = businessRuleStatus;
            }
            //update claim with Rules result
            update clmRec;  
        }
        catch(Exception ex){
            WC_ErrorLoggerClass.createErrorLog('WCMS','','Business Rule',ex,'',null,'WC_BR_Utilities');            
            WC_Claim__c objClaimNew = new WC_Claim__c();
            objClaimNew.id=clmRec.id;
            objClaimNew.WC_Status__c='Wait';
			objClaimNew.WC_CalloutError__c=ex.getMessage(); // Added for Storing exception message on Claim Record
            update(objClaimNew);
        }
    }
}