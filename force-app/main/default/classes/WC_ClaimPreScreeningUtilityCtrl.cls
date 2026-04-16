/*===================================================================================
* @Class         :   WC_ClaimPreScreeningUtilityCtrl
* @Author        :   Mayank Agarwal
* @Version       :   1.0
* @description   :   Class for Pre-Screening Activities
* @Created Date  :   28-August-2024
* @Iteration     :   1 
* Date Modified             Modified By             Description of the update
==================================================================================*/

public without sharing class WC_ClaimPreScreeningUtilityCtrl{

    public static final string preScreening ='Pre-Screening'; 
    public static final string waitStatusValue ='Wait';
    public static final string strClaimOrigin = 'Service Desk';
    public static final string strJanrainError = 'Issue in Janrain Callout'; // Added for the Story 3865746
    public static final string rejectedStatusValue ='Rejected';
    public static final string refusedStatusValue ='Refused';
    
    public WC_ClaimPreScreeningUtilityCtrl(){
    }
    
    /**
      * @description : Method to do Pre-Screening Activities
      * @param : List<WC_Claim__c> objClaimLst
      * @return : void
    */
    
    @InvocableMethod(label='Run_PreScreening' description='Run PreScreening in submitted Status')
    public static void claimRecPreScreening(List<WC_Claim__c> objClaimLst){
        
        WC_Claim__c objClaim = new WC_Claim__c();
        List<WC_Claim_Repair_Data__c> claimRepairs = new List<WC_Claim_Repair_Data__c>();
        List<WC_Claim_Additional_Cost_Category__c> updatedClaimAdd = new List<WC_Claim_Additional_Cost_Category__c>();
        try{
            for(WC_Claim__c rec : objClaimLst){
                objClaim=rec;
            }
            if(validateClaim(objClaim)){
                return;
            }
            Boolean bolDC = False;
            Decimal decPipeline=0.0;
            Integer decWarranty=0;
            Integer decAddWarranty=0;
            Integer decLineancy=0;
            String strGPGPG='';
            String strPGCode='';
            String strDCPlantCode='';
            String strProdName='';
            String strOrgProdName='';
            String strAPGCurr='';
            Set<Id> setOfProdId = new Set<Id>();
            Map<Id,Account> mapAccountRec=new Map<Id,Account>();
            WC_Product_Group_Country__c objPGC=new WC_Product_Group_Country__c();
            List<WC_Product_Group_Country__c> lstPGC=new List<WC_Product_Group_Country__c>();
            if(objClaim !=null){
                Set<Id> setAccIds=new Set<Id>();
                if(objClaim.Account__c !=null){
                    setAccIds.add(objClaim.Account__c);}
                if(objClaim.WC_Dealer_Ship_To_Identification__c !=null){
                    setAccIds.add(objClaim.WC_Dealer_Ship_To_Identification__c);}
                if(objClaim.WC_Internal_Claimer_Acc__c !=null){ // Added for MVP1.1
                    setAccIds.add(objClaim.WC_Internal_Claimer_Acc__c);}
                for(Account objAcc:[Select id,CurrencyISOCode,WC_Claimer_Class__c,WC_Country__c,WC_Home_Address__CountryCode__s,
                                    WC_Purchase_Organization__c,WC_Purchase_Organization__r.Name,WC_Purchase_Organization__r.WC_Company_Code__c,
                                    WC_Sales_Area__c,WC_Sales_Area__r.WC_Sales_Organization__c,WC_Sales_Area__r.WC_Distribution_Channel__c,
                                    WC_Sales_Area__r.WC_Division__c,WC_Sales_Area__r.WC_Company_Code__c,
                                    WC_Ship_To_Partner__r.WC_Sales_Area__c,WC_Purchase_Organization__r.WC_Purchase_Organisation_Name__c,
                                    WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Sales_Organization__c,
                                    WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Distribution_Channel__c,
                                    WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Division__c,WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Company_Code__c,
                                    WC_Customer__r.WC_SAP_Identification__c,WC_Ship_To_Partner__r.WC_SAP_Identification__c,WC_Cla_Cur__c
                                    from Account where id IN :setAccIds]){
                    mapAccountRec.put(objAcc.id,objAcc);
                }
                
                //Updating Claim Origin Country
                if(!String.isBLANK(objClaim.WC_Consumer_Country__c)){
                    objClaim.WC_Claim_Origin_Country_Code__c=((objClaim.WC_Consumer_Country__c).length()>3 ? objClaim.WC_Consumer_Country__c.substring(0, 3): objClaim.WC_Consumer_Country__c);
                }
                else if(!String.isBLANK(objClaim.WC_Selling_Dealer_Ship_To_Country__c)){
                    objClaim.WC_Claim_Origin_Country_Code__c=objClaim.WC_Selling_Dealer_Ship_To_Country__c;    
                }
                else if(objClaim.WC_Internal_Claimer_Acc__c !=null && mapAccountRec.containsKey(objClaim.WC_Internal_Claimer_Acc__c)){
                    objClaim.WC_Claim_Origin_Country_Code__c=mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Country__c;    
                }
                else {
                    objClaim.WC_Claim_Origin_Country_Code__c=mapAccountRec.get(objClaim.Account__c).WC_Country__c;    
                }
                
                if(objClaim.Account__c !=null && mapAccountRec.containsKey(objClaim.Account__c)){
                    objClaim.WC_Claimer_Class_Code__c= mapAccountRec.get(objClaim.Account__c).WC_Claimer_Class__c;
                    objClaim.WC_Sold_To_SAP_Identification__c= mapAccountRec.get(objClaim.Account__c).WC_Customer__r.WC_SAP_Identification__c;
                    objClaim.WC_Ship_To_SAP_Identification__c= mapAccountRec.get(objClaim.Account__c).WC_Ship_To_Partner__r.WC_SAP_Identification__c;
                }
                
                //Updating Claim CurrencyISOCode
                if(objClaim.Account__c !=null && mapAccountRec.containsKey(objClaim.Account__c)){
                    objClaim.CurrencyISOCode=mapAccountRec.get(objClaim.Account__c).WC_Cla_Cur__c; // Commented for 3597312 
                }
                
                //Updating Claim Country (New Field)
                if(objClaim.WC_Internal_Claimer_Acc__c != null && mapAccountRec.containsKey(objClaim.WC_Internal_Claimer_Acc__c)){
                    objClaim.WC_Claim_Country__c=mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Country__c;
                }
                else {
                        objClaim.WC_Claim_Country__c=mapAccountRec.get(objClaim.Account__c).WC_Country__c;
                }

                //Finding Domain classification and updating Claim Domain Fields
                // Updated for Bug: 3660818 Starts
                String strHACC=(objClaim.WC_Internal_Claimer_Acc__c !=null &&
                                mapAccountRec.containsKey(objClaim.WC_Internal_Claimer_Acc__c)) ? 
                                mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Country__c : 
                                (objClaim.Account__c !=null &&
                                mapAccountRec.containsKey(objClaim.Account__c)) ? 
                                mapAccountRec.get(objClaim.Account__c).WC_Country__c : '';
                // Updated for Bug: 3660818 Ends
                
                // Added on 30th June 2025 for Production Issue Fix Starts
                String strHACC_Ven= (objClaim.Account__c !=null &&
                                mapAccountRec.containsKey(objClaim.Account__c)) ? 
                                mapAccountRec.get(objClaim.Account__c).WC_Country__c : strHACC;
                // Added on 30th June 2025 for Production Issue Fix Ends
                
                String strPOName=(objClaim.Account__c !=null && mapAccountRec.containsKey(objClaim.Account__c) &&
                                  mapAccountRec.get(objClaim.Account__c).WC_Purchase_Organization__c !=null) ? 
                                  mapAccountRec.get(objClaim.Account__c).WC_Purchase_Organization__r.WC_Purchase_Organisation_Name__c : '';
                
                String strPOCC=(objClaim.Account__c !=null && mapAccountRec.containsKey(objClaim.Account__c) && 
                                mapAccountRec.get(objClaim.Account__c).WC_Purchase_Organization__c !=null) ? 
                                mapAccountRec.get(objClaim.Account__c).WC_Purchase_Organization__r.WC_Company_Code__c : '';
                
                // added by Thanusha - for 3597312 Starts
                String strSACC=(objClaim.WC_Internal_Claimer_Acc__c !=null && mapAccountRec.containsKey(objClaim.WC_Internal_Claimer_Acc__c) &&
                                mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Ship_To_Partner__r.WC_Sales_Area__c !=null) ? 
                                mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Company_Code__c : '';                
                
                String strCC=(objClaim.WC_Consumer_Country__c!='' && objClaim.WC_Consumer_Country__c != null ? objClaim.WC_Consumer_Country__c :strHACC);
                
                String strSASO=(objClaim.WC_Internal_Claimer_Acc__c !=null && mapAccountRec.containsKey(objClaim.WC_Internal_Claimer_Acc__c) && 
                                mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Ship_To_Partner__r.WC_Sales_Area__c !=null) ? 
                                mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Sales_Organization__c : '';
                
                String strSADC=(objClaim.WC_Internal_Claimer_Acc__c !=null && mapAccountRec.containsKey(objClaim.WC_Internal_Claimer_Acc__c) && 
                                mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Ship_To_Partner__r.WC_Sales_Area__c !=null) ? 
                                mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Distribution_Channel__c : '04';
                
                String strSADD=(objClaim.WC_Internal_Claimer_Acc__c !=null && mapAccountRec.containsKey(objClaim.WC_Internal_Claimer_Acc__c) && 
                                mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Ship_To_Partner__r.WC_Sales_Area__c !=null) ? 
                                mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Division__c : 'PH';
                
                // Added for 3597312 Ends
                Set<String> stHCC=new Set<String>();
                if(strHACC != '' && strHACC != Null){
                    stHCC.add(strHACC);
                }
                if(strCC !='' && strCC !=null && strHACC != strCC){
                    stHCC.add(strCC);            
                }
                // Added on 30th June 2025 for Production Issue Fix Starts
                if(strHACC_Ven !='' && strHACC_Ven !=null && strHACC != strHACC_Ven){
                    stHCC.add(strHACC_Ven);            
                }
                // Added on 30th June 2025 for Production Issue Fix Ends
                
                // Added for Bug 3745651 Starts
                if((objClaim.Account__c != objClaim.WC_Internal_Claimer_Acc__c
                    && mapAccountRec.containsKey(objClaim.Account__c)
                    && mapAccountRec.get(objClaim.Account__c).WC_Country__c != null
                    && !stHCC.contains(mapAccountRec.get(objClaim.Account__c).WC_Country__c))){
                    stHCC.add(mapAccountRec.get(objClaim.Account__c).WC_Country__c);
                }
                // Added for Bug 3745651 Ends
                
                Set<String> stCCs=new Set<String>();
                if(strPOCC != '' && strPOCC != Null){
                    stCCs.add(strPOCC);
                }
                if(strSACC !='' && strSACC !=null && strPOCC != strSACC){
                    stCCs.add(strSACC);            
                }
                
                for(WC_Domain_Classification__mdt objmtdDC:getDomainClassification(stHCC,stCCs)){
                    if(objmtdDC.WC_Distribution_Channel__c==strSADC && objmtdDC.WC_Division__c==strSADD && objmtdDC.WC_Sales_Org__c==strSASO && objmtdDC.WC_Company_Code__c == strSACC){
                        if(objmtdDC.WC_Country_Region__c !=null && objClaim.WC_Consumer_Country__c !='' && objClaim.WC_Consumer_Country__c != null
                            && objmtdDC.WC_Country_Region__r.WC_Country_ISO_Code__c==strCC){
                            bolDC=True;
                            objClaim.WC_Exchange_Domain__c=objmtdDC.DeveloperName;
                            objClaim.WC_Return_Domain__c=objmtdDC.DeveloperName;
                            strDCPlantCode=objmtdDC.WC_Plant_Return_Order__c;
                        }
                        else if(objmtdDC.WC_Country_Region__c !=null && objmtdDC.WC_Country_Region__r.WC_Country_ISO_Code__c==strHACC){
                            bolDC=True;
                            objClaim.WC_Credit_Domain__c=objmtdDC.DeveloperName;
                            objClaim.WC_Exchange_Domain__c=objmtdDC.DeveloperName;
                            objClaim.WC_Return_Domain__c=objmtdDC.DeveloperName;
                            if(strDCPlantCode=='')
                                strDCPlantCode=objmtdDC.WC_Plant_Return_Order__c;
                        }
                    }
                    if(objmtdDC.WC_Purchase_Organization__c !=null && objmtdDC.WC_Purchase_Organization__c==strPOName && objmtdDC.WC_Company_Code__c == strPOCC
                        && objmtdDC.WC_Distribution_Channel__c==strSADC && objmtdDC.WC_Division__c==strSADD
                        && objmtdDC.WC_Country_Region__r.WC_Country_ISO_Code__c ==strHACC_Ven){ //Added 'objmtDC.WC_Country_Region__r.WC_Country_ISO_Code__c ==strHACC_Ven' on 30th June 2025 for Production Issue Fix 
                        bolDC=True;
                        objClaim.WC_Reimbursement_Domain__c=objmtdDC.DeveloperName;                                                
                    }    
                }
                
                //Finding Warranty Related Details from Product Group Country
                if(objClaim.WC_Claim_Country__c!='' && objClaim.WC_Exchange_by_Product__c!=null && objClaim.WC_Product_Model__c !=null && strSADC !=null){
                    Master_Product__c masterProductRecord = new Master_Product__c();
                    setOfProdId.add(objClaim.WC_Exchange_by_Product__c);
                    setOfProdId.add(objClaim.WC_Product_Model__c);
                    for(Master_Product__c masterProductRecordNew : [SELECT Id,Name,WC_Product_Group__c,Main_Article_Group_Code__c,
                                                                    Business_Group_Code__c, WC_Product_Group__r.Name,
                                                                    WC_Product_Group__r.WC_Production_Nr_Unique__c,
                                                                    Article_Group_Code__c,Business_Unit_Code__c,
                                                                    Product_Division_Code__c,Reporting_Organization__c 
                                                                    FROM Master_Product__c WHERE Id IN : setOfProdId LIMIT 2]
         
                    ){
                        if(masterProductRecordNew.Id == objClaim.WC_Exchange_by_Product__c){
                            masterProductRecord = masterProductRecordNew;
                            objClaim.WC_Business_Group_Code__c = masterProductRecordNew.Business_Group_Code__c;
                            objClaim.WC_Article_Group_Code__c = masterProductRecordNew.Article_Group_Code__c;
                            objClaim.WC_Main_Article_Group_Code__c = masterProductRecordNew.Main_Article_Group_Code__c;
                            objClaim.WC_Business_Unit_Code__c = masterProductRecordNew.Business_Unit_Code__c;
                            objClaim.WC_Product_Division_Code__c = masterProductRecordNew.Product_Division_Code__c;
                            objClaim.WC_Reporting_organization__c = masterProductRecordNew.Reporting_Organization__c;
                            
                            strPGCode=masterProductRecord.Main_Article_Group_Code__c;
                            strProdName=masterProductRecordNew.Name;
                            objClaim.WC_Product_Group_Name__c =masterProductRecordNew.WC_Product_Group__r.Name;
                            objClaim.WC_Production_Nr_Unique__c =masterProductRecordNew.WC_Product_Group__r.WC_Production_Nr_Unique__c;
                        }
                        if(masterProductRecordNew.Id == objClaim.WC_Product_Model__c){
                            strOrgProdName=masterProductRecordNew.Name;
                        }                                            
                    }
                    if(masterProductRecord !=null){
                        for(WC_Product_Group_Country__c objPGCNew : [Select id,WC_Product_Group__r.Name, WC_Additional_Warranty__c,WC_Leniency_Period__c,WC_Pipeline_months__c,
                                                                     WC_Product_Group__c,WC_Warranty_Period_Months__c,WC_Pipeline_Distribution_channel_03__c,
                                                                     WC_Pipeline_Distribution_channel_04__c,WC_Pipeline_Distribution_channel_05__c,WC_Pipeline_Without_Purchase_Proof__c,
                                                                     WC_Pipeline_Distribution_channel_90__c from WC_Product_Group_Country__c 
                                                                     where WC_Product_Group__c = :masterProductRecord.WC_Product_Group__c 
                                                                     AND WC_Country__c=:objClaim.WC_Claim_Country__c limit 1]){ // Added 'WC_Pipeline_Without_Purchase_Proof__c' for 3597312 
                            objPGC=objPGCNew;
                            lstPGC.add(objPGCNew);
                        }
                    }
                    if(!lstPGC.isEmpty()){
                        if(strSADC=='03')
                            decPipeline=objPGC.WC_Pipeline_Without_Purchase_Proof__c+objPGC.WC_Pipeline_Distribution_channel_03__c; // Added for the Story 3597312
                        else if(strSADC=='04')
                            decPipeline=objPGC.WC_Pipeline_Without_Purchase_Proof__c+objPGC.WC_Pipeline_Distribution_channel_04__c; // Added for the Story 3597312
                        else if(strSADC=='05')
                            decPipeline=objPGC.WC_Pipeline_Without_Purchase_Proof__c+objPGC.WC_Pipeline_Distribution_channel_05__c; // Added for the Story 3597312
                        else if(strSADC=='90')
                            decPipeline=objPGC.WC_Pipeline_Without_Purchase_Proof__c+objPGC.WC_Pipeline_Distribution_channel_90__c; // Added for the Story 3597312
                        decAddWarranty=Integer.ValueOf(objPGC.WC_Additional_Warranty__c);
                        decLineancy=Integer.ValueOf(objPGC.WC_Leniency_Period__c);
                        decWarranty=Integer.ValueOf(objPGC.WC_Warranty_Period_Months__c);
                        strGPGPG=objPGC.WC_Product_Group__c;
                    }
                }
                
                //Finding and Updating Claim Associate Product Group
                if(!string.isBlank(strGPGPG)){ 
                    if(objClaim.WC_Claim_Origin__c == strClaimOrigin){ // Getting APG for D2PIL -- added by Thanusha
                        APGWrapper objAPG=getAssociatedProductGroup(objClaim.WC_Claim_Country__c,objClaim.Account__c,
                                                                    mapAccountRec.get(objClaim.Account__c).WC_Claimer_Class__c,objPGC.WC_Product_Group__c);
                        strAPGCurr=objAPG.strCurrencyISOCode;
                        objClaim.WC_Associated_Product_Group_id__c=objAPG.strAPGID;
                        if(objClaim.WC_Product_Net_Price__c != null){
                            objClaim.WC_Total_Credit_Amount_Cur__c=(objClaim.WC_ClaimType__c!='E')?
                            (objClaim.WC_Product_Net_Price__c*(objAPG.strCredPerExch/100)):0;// implemented for User Story: 3499288
                        }
                    }else{ // Getting APG for AYS
                        // Added on 30th June 2025 for Production Issue Fix Starts
                        String cty = mapAccountRec.get(objClaim.Account__c).WC_Country__c;
                        boolean cur=false;
                        if(objClaim.WC_ClaimType__c == 'E' || objClaim.WC_ClaimType__c == '1' || objClaim.WC_ClaimType__c == 'A'){
                            APGWrapper objAPG=getAssociatedProductGroup(mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Country__c,objClaim.WC_Internal_Claimer_Acc__c,
                                                                    mapAccountRec.get(objClaim.WC_Internal_Claimer_Acc__c).WC_Claimer_Class__c,objPGC.WC_Product_Group__c);
                            strAPGCurr=objAPG.strCurrencyISOCode;
                            cur=true;
                            objClaim.WC_Associated_Product_Group_id__c=objAPG.strAPGID;
                            if(objClaim.WC_Product_Net_Price__c != null){
                                objClaim.WC_Total_Credit_Amount_Cur__c=(objClaim.WC_ClaimType__c!='E')?(objClaim.WC_Product_Net_Price__c*(objAPG.strCredPerExch/100)):0;// implemented for User Story: 3499288
                            }                     
                        }
                        APGWrapper objAPG=getAssociatedProductGroup(mapAccountRec.get(objClaim.Account__c).WC_Country__c,objClaim.Account__c,
                        mapAccountRec.get(objClaim.Account__c).WC_Claimer_Class__c,objPGC.WC_Product_Group__c);
                        if(cur==false){
                            strAPGCurr=objAPG.strCurrencyISOCode;   
                        }
                        if(objClaim.WC_Associated_Product_Group_id__c == null){
                            objClaim.WC_Associated_Product_Group_id__c=objAPG.strAPGID; 
                        }
                        objClaim.WC_Associated_Product_Group_Vendor__c=objAPG.strAPGID;
                        // Added on 30th June 2025 for Production Issue Fix Ends
                        
                        // Added for Updating Currency ISO on Claim Additional Cost Category -- Thanusha
                        if(objClaim.WC_Claim_Origin__c == 'EXCEL' || objClaim.WC_Claim_Origin__c == 'EACEM'){
                            List<WC_Claim_Additional_Cost_Category__c> claimAdds =[SELECT Id,CurrencyIsoCode,WC_Claims__c,WC_Charging_Type__c,WC_Unit_Price__c
                                                                                            FROM WC_Claim_Additional_Cost_Category__c 
                                                                                            WHERE WC_Claims__c =: objClaim.Id];
                            if(!claimAdds.isEmpty() && objClaim.WC_Associated_Product_Group_Vendor__c!= null){
                                List<WC_Additional_Cost_Category__c> addCosts = [SELECT Id,CurrencyIsoCode,WC_Associated_Product_Group__c,WC_Additional_Cost_Category__c,WC_Charging_Amount_Per_Unit__c
                                                                                FROM WC_Additional_Cost_Category__c 
                                                                                WHERE WC_Associated_Product_Group__c =:objClaim.WC_Associated_Product_Group_Vendor__c];
                                Map<String, WC_Additional_Cost_Category__c> addCostMap = new Map<String, WC_Additional_Cost_Category__c>();
                                for(WC_Additional_Cost_Category__c addCost : addCosts){
                                    addCostMap.put(addCost.WC_Additional_Cost_Category__c,addCost);
                                }
                                for (WC_Claim_Additional_Cost_Category__c claimAdd : claimAdds) {
                                    if (addCostMap.containsKey(claimAdd.WC_Charging_Type__c)) {
                                        String currencyIso = addCostMap.get(claimAdd.WC_Charging_Type__c).CurrencyIsoCode;
                                        if (currencyIso != null) {
                                            claimAdd.CurrencyIsoCode = currencyIso;
                                        }
                                        claimAdd.WC_Unit_Price__c = addCostMap.get(claimAdd.WC_Charging_Type__c).WC_Charging_Amount_Per_Unit__c != null?
                                        addCostMap.get(claimAdd.WC_Charging_Type__c).WC_Charging_Amount_Per_Unit__c:0;
                                        updatedClaimAdd.add(claimAdd);
                                    }
                                }
                            }
                            claimRepairs = [SELECT Id,WC_IRIS_Flag__c,WC_Condition__c,WC_Defect__c, WC_Repair__c, WC_Section__c, WC_Claimable__c,
                                                                        WC_Symptom__c,WC_Spare_Part_Number__c,WC_Price_Sales_Area__c, WC_Spare_Part__c FROM WC_Claim_Repair_Data__c
                                                                        WHERE WC_Claims__c =: objClaim.Id];
                            Set<String> sparePartNames = new Set<String>();  
                            List<WC_Price_Sales_Area__c> priceSalesAreaList = new List<WC_Price_Sales_Area__c>();
                            Map<String, WC_Price_Sales_Area__c> priceSalesAreaMap = new Map<String, WC_Price_Sales_Area__c>();                                          
                            if(!claimRepairs.isEmpty()){
                                for (WC_Claim_Repair_Data__c claimRepair : claimRepairs) {  
                                    if(claimRepair.WC_Spare_Part_Number__c != null && claimRepair.WC_Spare_Part_Number__c != '')
                                        sparePartNames.add(claimRepair.WC_Spare_Part_Number__c);
                                }
                                priceSalesAreaList = [
                                    SELECT Id, WC_Description__c, WC_Spare_Part__r.Name, WC_Spare_Part__r.Id, WC_Claimable__c,
                                        WC_External_Price__c, WC_Spare_Part__c, WC_Distribution_Channel__c, CurrencyIsoCode,
                                        WC_Sales_Organization__c, WC_Division__c, WC_Internal_Price__c, WC_Country__c 
                                    FROM WC_Price_Sales_Area__c
                                    WHERE WC_Spare_Part__r.Name IN :sparePartNames
                                    AND WC_Distribution_Channel__c ='04'
                                    AND WC_Country__c =: cty  
                                ];
                                for(WC_Price_Sales_Area__c priceSalesArea : priceSalesAreaList){
                                    priceSalesAreaMap.put(priceSalesArea.WC_Spare_Part__r.Name, priceSalesArea);
                                }
                                for(WC_Claim_Repair_Data__c claimRepair : claimRepairs){
                                    claimRepair.WC_Price_Sales_Area__c = priceSalesAreaMap.get(claimRepair.WC_Spare_Part_Number__c)  != null
                                    ?priceSalesAreaMap.get(claimRepair.WC_Spare_Part_Number__c).Id : null;
                                    claimRepair.WC_Spare_Part__c = priceSalesAreaMap.get(claimRepair.WC_Spare_Part_Number__c)  != null
                                    ? priceSalesAreaMap.get(claimRepair.WC_Spare_Part_Number__c).WC_Spare_Part__c : null;
                                    claimRepair.WC_Claimable__c = priceSalesAreaMap.get(claimRepair.WC_Spare_Part_Number__c)  != null
                                    ? priceSalesAreaMap.get(claimRepair.WC_Spare_Part_Number__c).WC_Claimable__c : false;
                                    claimRepair.CurrencyIsoCode = priceSalesAreaMap.get(claimRepair.WC_Spare_Part_Number__c) != null
                                    ? priceSalesAreaMap.get(claimRepair.WC_Spare_Part_Number__c).CurrencyIsoCode : null;
                                }
                            }
                        }
                        // End for Updating Currency ISO on Claim Additional Cost Category -- Thanusha
                    }
                }
                //Finding and Claim Product Service Policy Fields
                ProductServiceWrapper objPSW=getProductServiceGroup(objClaim.WC_Claim_Country__c,objClaim.WC_Exchange_by_Product__c);
                objClaim.WC_Product_Service_Policy__c=objPSW.strProductServicePolicy;
                objClaim.WC_Product_Warranty_Period__c=objPSW.strProductWarrantyPeriod;
                //Deducing the Production Date from the Serial Number
                // Commented this, '/*&& objClaim.WC_Production_Date__c == null*/' as part of the Story 3497312
                if(!string.isBlank(objClaim.WC_Production_number__c) && objClaim.WC_Purchase_Date__c == null ){ 
                    try{
                    Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(WC_Utilities.getProductKey(objClaim.WC_Production_number__c));
                    objClaim.WC_Production_Date__c = date.valueOf((String) jsonMap.get('prodDate'));
                    objClaim.WC_SR_Eval_Key__c = (String) jsonMap.get('serialNo');

                    }catch(Exception ex){
                        System.debug('Bypass the exception');
                    }
                }
                //Derive the Derived Production Date if Purchase Date is not provided
                if(objClaim.WC_Purchase_Date__c!=null){
                    objClaim.WC_Derived_Purchase_Date__c = null;
                }
                else if(objClaim.WC_Production_Date__c != null){ // Removed, 'objClaim.WC_Purchase_Date__c==null' on 30th June 2025 for Production Issue Fix
                    date dpd=objClaim.WC_Production_Date__c.addMonths(Integer.ValueOf(decPipeline));
                    if (dpd>=objClaim.WC_Date_Received_From_Consumer__c){
                        objClaim.WC_Derived_Purchase_Date__c=objClaim.WC_Date_Received_From_Consumer__c.adddays(-1);
                    }
                    else{
                        objClaim.WC_Derived_Purchase_Date__c=dpd;
                    }
                }
                
                //Derive if the Claim is IN Warranty or Out Of Warranty
                if((objClaim.WC_Has_Extended_Warranty__c==False && !string.isBlank(strOrgProdName))){ // Removed, 'objClaim.WC_Extended_Warranty_Date__c==null' on 30th June 2025 for Production Issue Fix
                    try{
                        if((!string.isBlank(objClaim.WC_Extended_Warranty_Identification__c) && objClaim.WC_Claim_Origin__c != strClaimOrigin)){
                            WC_JanrainProductDataWrapper objWC_JanrainProductDataWrapper=WC_JanRainDataForContractNo.makeHttpCallout(objClaim.WC_Extended_Warranty_Identification__c,
                                                                                            strOrgProdName);
                            if(objWC_JanrainProductDataWrapper != null && strOrgProdName!=''){
                                if(objWC_JanrainProductDataWrapper.statusDetails == 'Success' && objWC_JanrainProductDataWrapper.productId==strOrgProdName){ // Added for the Bug 3874514
                                    objClaim.WC_Has_Extended_Warranty__c = (objWC_JanrainProductDataWrapper.warrantyIsExpired != null ? 
                                    !(objWC_JanrainProductDataWrapper.warrantyIsExpired):objClaim.WC_Has_Extended_Warranty__c);
                                    objClaim.WC_Extended_Warranty_Date__c = (objWC_JanrainProductDataWrapper.lastSolicitDate != null ? 
                                    Date.ValueOf(objWC_JanrainProductDataWrapper.lastSolicitDate) : null);
                                    objClaim.WC_Invalid_Extended_Warranty_Details__c=False;
                                } // Added for the Bug 3874514 Starts
                                else if(objWC_JanrainProductDataWrapper.statusDetails == 'No Data'){
                                    objClaim.WC_Invalid_Extended_Warranty_Details__c=True;
                                }
                                else if(objWC_JanrainProductDataWrapper.statusDetails == 'Error'){
                                    objClaim.WC_Invalid_Extended_Warranty_Details__c=True;
                                    objClaim.WC_Status__c=waitStatusValue; // Added for the Story 3865746
                                    objClaim.WC_CalloutError__c=strJanrainError; // Added for the Story 3865746
                                }
                                // Added for the Bug 3874514 Ends
                            }    
                        }       
                        else if(!string.isBlank(objClaim.WC_Consumer_EmailAddr__c) && objClaim.WC_Claim_Origin__c == strClaimOrigin){
                            B2C_JanrainProductDataWrapper objJanrainData=WC_JanRainData.invokeJanRainFromUI(objClaim.WC_Consumer_EmailAddr__c,strOrgProdName);
                            if(objJanrainData != null && strOrgProdName!='' && objJanrainData.productModelNumber==strOrgProdName){
                                objClaim.WC_Has_Extended_Warranty__c = (objJanrainData.extendedWarranty != null ? 
                                    objJanrainData.extendedWarranty:objClaim.WC_Has_Extended_Warranty__c);
                                objClaim.WC_Extended_Warranty_Date__c = (objJanrainData.warrantyEndDate != null ? 
                                    Date.ValueOf(objJanrainData.warrantyEndDate) : null);
                                objClaim.WC_Invalid_Extended_Warranty_Details__c=False;  
                            }
                            else{
                                objClaim.WC_Invalid_Extended_Warranty_Details__c=True; 
                                objClaim.WC_Status__c=waitStatusValue; // Added for Production Bug on 14th July 2025
                                objClaim.WC_CalloutError__c=strJanrainError; // Added for Production Bug on 14th July 2025   
                            }
                        }
                        else{
                            objClaim.WC_Invalid_Extended_Warranty_Details__c=False;    
                        }
                    }catch(Exception ex){
                        WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_ClaimPreScreeningUtilityCtrl',ex,'Janrain',objClaim.Id,preScreening);
                        WC_Claim__c objClaimNew = new WC_Claim__c();
                        objClaimNew.id=objClaim.id;
                        objClaim.WC_Status__c=waitStatusValue;
                        objClaim.WC_CalloutError__c=ex.getMessage(); // Added for Storing exception message on Claim Record
                        update(objClaim);
                    }
                }
                
                // Added for 3644541 Ends
                if(objClaim.WC_Date_Received_From_Consumer__c!=null){
                    Date dtPurDate= (objClaim.WC_Purchase_Date__c!=null ? objClaim.WC_Purchase_Date__c : objClaim.WC_Derived_Purchase_Date__c);
                    // Added for Story 3519986 Starts
                    // Added for Bug 3844267 Starts
                    if(objClaim.WC_Product_Warranty_Period__c > 0 && Integer.ValueOf(objClaim.WC_Product_Warranty_Period__c) > Integer.ValueOf(decWarranty)){
                        decWarranty = Integer.ValueOf(objClaim.WC_Product_Warranty_Period__c);
                    }
                    // Added for Bug 3844267 Ends 
                    // Added for Story 3519986 Ends
                    WarrantyWrapper newWarrantyWrapper=new WarrantyWrapper(objClaim.WC_Has_Extended_Warranty__c,objClaim.WC_Extended_Warranty_Date__c,objClaim.WC_Date_Received_From_Consumer__c,
                                                                           dtPurDate,decLineancy,decAddWarranty,decWarranty);
                    WarrantyWrapperClaim objWWC=getInWarranty(newWarrantyWrapper);
                    // Added by sanjay US-3475359
                    objClaim.WC_Warranty_Code__c = objWWC.bolInWarranty == True ? 'GC00' : 'GC02';
                    objClaim.WC_Out_of_Warranty__c = objWWC.bolInWarranty == True ? False : True;
                    objClaim.WC_In_Warranty__c=objWWC.bolInWarranty;
                    objClaim.WC_Claim_Type__c=objWWC.strClaimType;
                }
                
                //Derive RIW
                if(objClaim.wc_With_Return__c == true){
                    Q_R_Symptom_Coding__c objQRSymptomCoding=new Q_R_Symptom_Coding__c();
                    if(objClaim.WC_Q_R_Symptom_Coding_Id__c != null){
                        for(Q_R_Symptom_Coding__c objQRSymptomCodingNew : [SELECT Id,Next_Action__c from Q_R_Symptom_Coding__c 
                                                                            where id = :objClaim.WC_Q_R_Symptom_Coding_Id__c LIMIT 1]){
                            objQRSymptomCoding = objQRSymptomCodingNew;
                        }
                    }
                    else if(objClaim.WC_Q_R_Symptom_Coding_Id__c == null 
                            && objClaim.WC_Symptom_Code_1__c != null
                            && objClaim.WC_Symptom_Code_2__c != null
                            && objClaim.WC_Symptom_Code_3__c != null){
                        for(Q_R_Symptom_Coding__c objQRSymptomCodingNew2 : [SELECT Id,Id__c,Name,Code_1__c,Code_2__c,Code_3__c,Language__c,Next_Action__c,Product_Category_Name__c,
                                                                            Rationale__c,Additional_Information__c,IsActive__c,Main_Article_Group_Code__c 
                                                                            FROM Q_R_Symptom_Coding__c 
                                                                            WHERE Main_Article_Group_Code__c = :strPGCode AND IsActive__c=TRUE AND Language__c='en_US' 
                                                                            AND Code_1__c =:objClaim.WC_Symptom_Code_1__c AND Code_2__c =:objClaim.WC_Symptom_Code_2__c
                                                                            AND Code_3__c =:objClaim.WC_Symptom_Code_3__c LIMIT 1]){
                            objQRSymptomCoding = objQRSymptomCodingNew2;
                        }
                    }
                    if(objQRSymptomCoding != null && objQRSymptomCoding.Next_Action__c == 'Safety Escalation'){
                        objClaim.WC_Eligible_for_RIW__c=getRIWCheck(objClaim.WC_Claim_Country__c,objPGC.WC_Product_Group__r.Name,'Safety Escalation');
                    }
                    else{
                        objClaim.WC_Eligible_for_RIW__c=getRIWCheck(objClaim.WC_Claim_Country__c,objPGC.WC_Product_Group__r.Name,'Quality Escalation');
                       }
                }
                
                //Derive Claim Class
                objClaim.WC_Claim_Class__c=getClaimClass(objClaim.WC_ClaimType__c); 
                if(objClaim.WC_Claim_Class__c!=null && objClaim.WC_Claim_Type__c!=null ){
                    for ( WC_Transaction_Type__c transtype: [select id,WC_Special_Account_Assignment__c ,WC_POCA__c,WC_Functional_Area__c
                                              from WC_Transaction_Type__c where
                                              WC_Claim_Class__c=:objClaim.WC_Claim_Class__c and
                                              WC_Claim_type__c=:objClaim.WC_Claim_Type__c ]){
                        objClaim.WC_Special_Account_Assignment__c=transtype.WC_Special_Account_Assignment__c;
                        objClaim.WC_POCA__c=transtype.WC_POCA__c;   
                        objClaim.WC_Functional_Area__c= transtype.WC_Functional_Area__c;                        
                    }
                }
            }
            
            if(objClaim.WC_ClaimType__c == 'E' || objClaim.WC_ClaimType__c == '1' || objClaim.WC_ClaimType__c == 'A'){
                objClaim.WC_Distribution_Channel__c= mapAccountRec.get(objClaim.Account__c).WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Distribution_Channel__c;   
            }
            else{
                objClaim.WC_Distribution_Channel__c= mapAccountRec.get(objClaim.Account__c).WC_Sales_Area__r.WC_Distribution_Channel__c;
            }
            
            Set<Id> setAccIds = new Set<Id>();
            Map<Id,String> mapCC_Claim = new Map<Id,String>();
            Id accId;
            Set<Id> setNewAccIds = new Set<Id>(); // Added for 3719961
            if(string.isBlank(objClaim.WC_ConfigSetting_Vendor__c) && objClaim.Account__c != null){
                    setAccIds.add(objClaim.Account__c);
                    accId=objClaim.Account__c;
                    setNewAccIds.add(objClaim.Account__c);
            }
            if(string.isBlank(objClaim.WC_Claimer_Config_Setting__c) && objClaim.WC_Internal_Claimer_Acc__c != null){
                setAccIds.add(objClaim.WC_Internal_Claimer_Acc__c);    
            }
            if(setAccIds.size()>0 && !string.isBlank(objClaim.WC_Claim_Country__c)){                                            
                for(WC_Claimer_Configuration__c objCC : [Select id,WC_Account_Claimer__c 
                                                        from WC_Claimer_Configuration__c    
                                                        where WC_Account_Claimer__c IN :setAccIds 
                                                        AND WC_Country__c=:objClaim.WC_Claim_Country__c]){
                    mapCC_Claim.put(objCC.WC_Account_Claimer__c, String.valueOf(objCC.Id));    
                }
            }
            if(mapCC_Claim.size()>0){
                if(string.isBlank(objClaim.WC_Claimer_Config_Setting__c) && objClaim.WC_Internal_Claimer_Acc__c != null 
                && !string.isBlank(objClaim.WC_Claim_Country__c) && mapCC_Claim.containskey(objClaim.WC_Internal_Claimer_Acc__c)){
                    objClaim.WC_Claimer_Config_Setting__c=mapCC_Claim.get(objClaim.WC_Internal_Claimer_Acc__c);
                }
                // Added for 3719961 Starts
                for(Id setAccsId : setNewAccIds){
                    if(string.isBlank(objClaim.WC_ConfigSetting_Vendor__c) && objClaim.Account__c != null 
                    && mapCC_Claim.containskey(objClaim.Account__c)){
                        objClaim.WC_ConfigSetting_Vendor__c=mapCC_Claim.get(objClaim.Account__c);    
                    }
                }
                // Added for 3719961 Starts
            }
            if(!bolDC || string.isBlank(objClaim.WC_Associated_Product_Group_id__c)){
                String strFieldName='';
                if(!bolDC){
                    strFieldName='Domain Classification';
                }
                if(string.isBlank(objClaim.WC_Associated_Product_Group_id__c)){
                    strFieldName=strFieldName!='' ? strFieldName+' and Associated Product Group' : 'Associated Product Group';    
                }
                objClaim.WC_Status__c='Wait';
                objClaim.WC_CalloutError__c='The following error has occurred in claimRecPreScreening method of WC_ClaimPreScreeningUtilityCtrl class :'+
                ' Value of '+strFieldName+' is missing';
                WC_ErrorLoggerClass.ErrorLog log=new WC_ErrorLoggerClass.ErrorLog();
                log.appName='WCMS';
                log.direction='';
                log.errorDescription='The following error has occurred in claimRecPreScreening method of WC_ClaimPreScreeningUtilityCtrl class ';
                log.errorStatus='New';
                log.externalSystem='';
                log.internalId=objClaim.Id;
                log.messageBody='Value of '+strFieldName+' is missing';
                log.opType=preScreening;
                WC_ErrorLoggerClass.addErrorLog(Log);
            }
            else{
                createClaimReimbursementRecord(objClaim,strAPGCurr);
            }
            objClaim.WC_Interim_Status__c = 'Pre-Screening Completed';
            update objClaim;
            if(!claimRepairs.isEmpty()){
                try{
                    update claimRepairs;
                }
                catch(exception e){
                    WC_ErrorLoggerClass.createErrorLog('WCMS','Update','Prescreening',e,'',objClaim.Id,'Updating Currency in Claim Repair Data');
                    system.debug('error '+e.getMessage());
                }
            }
            if(!updatedClaimAdd.isEmpty()){
                try{
                    update updatedClaimAdd;
                }
                catch(exception e){
                    WC_ErrorLoggerClass.createErrorLog('WCMS','Update','Prescreening',e,'',objClaim.Id,'Updating Currency in Claim Additional');
                    system.debug('error '+e.getMessage());
                }
            }
        }catch(Exception ex){
            WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_ClaimPreScreeningUtilityCtrl',ex,'Janrain',objClaim.Id,preScreening);
            WC_Claim__c objClaimNew = new WC_Claim__c();
            objClaimNew.id=objClaim.id;
            objClaim.WC_Status__c='Wait';
            objClaim.WC_CalloutError__c=ex.getMessage(); // Added for Storing exception message on Claim Record
            update(objClaim);
        }
    }
    
    /**
      * @description : Method to get Domain Classification
      * @param : Set<String> strHCC,Set<String> strCCs
      * @return : List<WC_Domain_Classification__mdt>
    */
    
    public static List<WC_Domain_Classification__mdt> getDomainClassification(Set<String> strHCC,Set<String> strCCs){
        List<WC_Domain_Classification__mdt> mdtDC = new List<WC_Domain_Classification__mdt>([Select DeveloperName,WC_Company_Code__c,WC_Country_Region__r.WC_Country_ISO_Code__c,
                                                                                             WC_Distribution_Channel__c,WC_Division__c,WC_Plant_Return_Order__c,WC_Purchase_Organization__c,
                                                                                             WC_Sales_Org__c from WC_Domain_Classification__mdt where WC_Country_Region__c in 
                                                                                             (Select Id from WC_Country_Config__mdt where WC_Country_ISO_Code__c IN :strHCC) 
                                                                                             AND WC_Company_Code__c IN :strCCs]);
        return mdtDC;
    }
    
    /**
      * @description : Method to get Associated Product Group
      * @param : String strClaimCountry,String strClaimAccId,String strClaimClass,String strPG
      * @return : APGWrapper
    */
    
    public static APGWrapper getAssociatedProductGroup(String strClaimCountry,String strClaimAccId,String strClaimClass,String strPG){
        String strAPG='';
        Decimal strCPE=0.0;
        String strCurr='';
        APGWrapper newAPGWrapper=new APGWrapper(strAPG,strCPE,strCurr);
        for(WC_Associated_Product_Group__c objAPG:[Select Id,WC_Credit_Percent_for_Exchange__c,Name,WC_Claimer_Account__c,WC_Claimer_Class__r.WC_Claimer_Class_Code__c,CurrencyISOCode,
                                                   WC_Product_Group_Country__r.WC_Additional_Warranty__c,WC_Product_Group_Country__r.WC_Leniency_Period__c,
                                                   WC_Product_Group_Country__r.WC_Pipeline_months__c,WC_Product_Group_Country__r.WC_Warranty_Period_Months__c
                                                   from WC_Associated_Product_Group__c 
                                                   where WC_Product_Group_Country__r.WC_Country__c =:strClaimCountry AND WC_Product_Group_Country__r.WC_Product_Group__c=:strPG
                                                   AND (WC_Claimer_Account__c=:strClaimAccId OR WC_Claimer_Class__r.WC_Claimer_Class_Code__c=:strClaimClass)]){
            if(objAPG.WC_Claimer_Account__c==strClaimAccId && strClaimAccId != null){
                newAPGWrapper.strAPGID=objAPG.Id;
                newAPGWrapper.strCredPerExch=objAPG.WC_Credit_Percent_for_Exchange__c;
                newAPGWrapper.strCurrencyISOCode=objAPG.CurrencyISOCode;
                break;
            }
            else if(String.isBlank(strAPG) && objAPG.WC_Claimer_Class__r.WC_Claimer_Class_Code__c==strClaimClass && strClaimClass != null){
                newAPGWrapper.strAPGID=objAPG.Id;
                newAPGWrapper.strCredPerExch=objAPG.WC_Credit_Percent_for_Exchange__c;
                newAPGWrapper.strCurrencyISOCode=objAPG.CurrencyISOCode;                                               
            }
        }
        return newAPGWrapper;
    }
    
    /**
      * @description : Wrapper Class for Associated Product Group
    */
    
    public Class APGWrapper{
        String strAPGID;
        Decimal strCredPerExch;
        String strCurrencyISOCode;
        public APGWrapper(String strAPG, Decimal strCPE, String strCurr){
            this.strAPGID = strAPG;
            this.strCredPerExch = strCPE;
            this.strCurrencyISOCode = strCurr;
        }
    }
    
    /**
      * @description : Method to get Product Service Group
      * @param : String strCountry, String strMasterProduct
      * @return : ProductServiceWrapper
    */
    
    public static ProductServiceWrapper getProductServiceGroup(String strCountry, String strMasterProduct){
        String strPSP='';
        Decimal decPWP=0.0;
        ProductServiceWrapper newProductServiceWrapper=new ProductServiceWrapper(strPSP,decPWP);
        for(WC_Product_Service_Policy__c objProductServicePolicy : [Select id,WC_Service_Policy__c,WC_Warranty_Period__c from WC_Product_Service_Policy__c where WC_Country__c = :strCountry 
                                                                    AND WC_Master_Product__c = :strMasterProduct limit 1]){
            if(objProductServicePolicy != null){
                newProductServiceWrapper.strProductServicePolicy=objProductServicePolicy.Id;
                newProductServiceWrapper.strProductWarrantyPeriod=objProductServicePolicy.WC_Warranty_Period__c;
            }
        }
        return newProductServiceWrapper;
    }
    
    /**
      * @description : Wrapper Class for Product Service Details
    */
    
    public Class ProductServiceWrapper{
        String strProductServicePolicy;
        Decimal strProductWarrantyPeriod;
        public ProductServiceWrapper(String strPSP, Decimal strPWP){
            this.strProductServicePolicy = strPSP;
            this.strProductWarrantyPeriod = strPWP;
        }
    }
    
    /**
      * @description : Method to get Production Date
      * @param : String strProdNum
      * @return : string
    */
    
    public static string getProductionDate(String strProdNum){
        return WC_Utilities.getProductKey(strProdNum);
    }
    
    /**
      * @description : Method to get Warranty Details
      * @param : WarrantyWrapper objWarrantyWrapper
      * @return : WarrantyWrapperClaim
    */
   
    public static WarrantyWrapperClaim getInWarranty(WarrantyWrapper objWarrantyWrapper){
        Boolean bolInWarranty=False;
        String strClaimTypeCT02 = 'CT02'; // Added for Story 3181033
        String strClaimTypeCT08 = 'CT08'; // Added for Story 3181033
        String strClaimTypeCT10 = 'CT10'; // Added for Story 3181033
        WarrantyWrapperClaim objWarrantyWrapperClaim=new WarrantyWrapperClaim(False,'CT90',False); 
        if(objWarrantyWrapper.dtPurchaseDate !=null && objWarrantyWrapper.intWarranty !=null && objWarrantyWrapper.dtConsumerDate !=null
            && ((objWarrantyWrapper.dtPurchaseDate).addMonths(objWarrantyWrapper.intWarranty))>=(objWarrantyWrapper.dtConsumerDate)){
            objWarrantyWrapperClaim.bolInWarranty=True;
            objWarrantyWrapperClaim.strClaimType='CT01';
        }
        // Updated for the Story 3499349
        else if((objWarrantyWrapper.dtPurchaseDate !=null && objWarrantyWrapper.intWarranty !=null && objWarrantyWrapper.intAddWarranty !=null && objWarrantyWrapper.dtConsumerDate !=null
                && ((objWarrantyWrapper.dtPurchaseDate).addMonths(objWarrantyWrapper.intWarranty+objWarrantyWrapper.intAddWarranty))>=(objWarrantyWrapper.dtConsumerDate))){
            objWarrantyWrapperClaim.bolInWarranty=True;
            objWarrantyWrapperClaim.strClaimType=strClaimTypeCT08;
        }
        // Updated for the Story 3499349
        else if((objWarrantyWrapper.bolHasExtWarranty !=null && objWarrantyWrapper.dtExtWarrantyDate !=null && objWarrantyWrapper.dtConsumerDate !=null
                && (objWarrantyWrapper.bolHasExtWarranty) && (objWarrantyWrapper.dtExtWarrantyDate >= objWarrantyWrapper.dtConsumerDate))
                || (objWarrantyWrapper.bolHasExtWarranty !=null && objWarrantyWrapper.dtExtWarrantyDate !=null && objWarrantyWrapper.intLineancy !=null && objWarrantyWrapper.dtConsumerDate !=null
                && ((((objWarrantyWrapper.dtExtWarrantyDate).addDays(objWarrantyWrapper.intLineancy))>=(objWarrantyWrapper.dtConsumerDate))))){
            objWarrantyWrapperClaim.bolInWarranty=True;
            objWarrantyWrapperClaim.strClaimType=strClaimTypeCT10;
        }
        // Updated for the Story 3499349
        else if((objWarrantyWrapper.dtPurchaseDate !=null && objWarrantyWrapper.intWarranty !=null && objWarrantyWrapper.intAddWarranty !=null && objWarrantyWrapper.intAddWarranty > 0 
                && objWarrantyWrapper.intLineancy !=null && objWarrantyWrapper.dtConsumerDate !=null
                && (((objWarrantyWrapper.dtPurchaseDate).addMonths(objWarrantyWrapper.intWarranty+objWarrantyWrapper.intAddWarranty)).addDays(objWarrantyWrapper.intLineancy))
                >= (objWarrantyWrapper.dtConsumerDate))){
            objWarrantyWrapperClaim.bolInWarranty=True;
            objWarrantyWrapperClaim.strClaimType=strClaimTypeCT08;
        }
        // Updated for the Story 3499349
        else if(objWarrantyWrapper.dtPurchaseDate !=null && objWarrantyWrapper.intWarranty !=null && objWarrantyWrapper.intLineancy !=null && objWarrantyWrapper.dtConsumerDate !=null 
                && (((objWarrantyWrapper.dtPurchaseDate).addMonths(objWarrantyWrapper.intWarranty)).addDays(objWarrantyWrapper.intLineancy))>=(objWarrantyWrapper.dtConsumerDate)){
            objWarrantyWrapperClaim.bolInWarranty=True;
            objWarrantyWrapperClaim.strClaimType=strClaimTypeCT02;    
        }
        else{
            objWarrantyWrapperClaim.bolInWarranty=False;
            objWarrantyWrapperClaim.strClaimType='CT90';
        }
        return objWarrantyWrapperClaim;
    }
    
    /**
      * @description : Wrapper Class for Warranty Details
    */
    
    public Class WarrantyWrapper{
        Boolean bolHasExtWarranty;
        Date dtExtWarrantyDate;
        Date dtConsumerDate;
        Date dtPurchaseDate;
        Integer intLineancy;
        Integer intAddWarranty;
        Integer intWarranty;
        public WarrantyWrapper(Boolean bolExtWar,Date dtExtWar,Date dtCon,Date dtPur,Integer intLin,Integer intAddWar,Integer intWar){
            this.bolHasExtWarranty = bolExtWar;
            this.dtExtWarrantyDate = dtExtWar;
            this.dtConsumerDate = dtCon;
            this.dtPurchaseDate = dtPur;
            this.intLineancy = intLin;
            this.intAddWarranty = intAddWar;
            this.intWarranty = intWar;
        }
    }
    
    /**
      * @description : Wrapper Class for Warranty Claim Details
    */
    
   public Class WarrantyWrapperClaim{
        public  Boolean bolInWarranty;
        public  String strClaimType;
        public Boolean bolExtendedLeniency; // Added for Story 3181033
        public WarrantyWrapperClaim(Boolean bolInWar, String strCT, Boolean bolExtLin){
            this.bolInWarranty = bolInWar;
            this.strClaimType = strCT;
            this.bolExtendedLeniency = bolExtLin; // Added for Story 3181033
        }
    }
    
    /**
      * @description : Method to check RIW
      * @param : String strClaimCountry,String strProdGrp,String strNextAction
      * @return : Boolean
    */
    
    public static Boolean getRIWCheck(String strClaimCountry,String strProdGrp,String strNextAction){
        Boolean bolRIW=False;
        for(WC_RIW_Classification__mdt objRIWClassification : [Select id,WC_Eligible_For_RIW__c from WC_RIW_Classification__mdt where 
                                                               WC_Category_Product_Group__c=:strProdGrp AND WC_Country__c=:strClaimCountry 
                                                               AND WC_Return_Type_Issue_Type__c=:strNextAction limit 1]){
            if(objRIWClassification != null){
                bolRIW=objRIWClassification.WC_Eligible_For_RIW__c;
            }
         }
        return bolRIW;
    }
    
    /**
      * @description : Method to create Claim Reimbursement Record
      * @param : WC_Claim__c objClaim, String strCurr
      * @return : Void
    */
    
    public static void createClaimReimbursementRecord(WC_Claim__c objClaim, String strCurr){
        String strCRID='';
        List<WC_ClaimReimbursement__c> lstClaimReimbursement=new List<WC_ClaimReimbursement__c>();
        for(WC_ClaimReimbursement__c objCR : [Select id,WC_Claims__c,WC_Associated_Product_Group__c from WC_ClaimReimbursement__c where WC_Claims__c = :objClaim.id limit 1]){
                strCRID=objCR.id;
        }
        WC_ClaimReimbursement__c objClaimReimbursement=new WC_ClaimReimbursement__c();
        objClaimReimbursement.WC_Claims__c=objClaim.Id;
        objClaimReimbursement.WC_Associated_Product_Group__c = (!String.isBlank(objClaim.WC_Associated_Product_Group_Vendor__c) ? Id.ValueOf(objClaim.WC_Associated_Product_Group_Vendor__c) : null);
        if(!String.isBlank(strCRID)){
            objClaimReimbursement.Id=strCRID;    
        }
        objClaimReimbursement.CurrencyISOCode=strCurr;
        lstClaimReimbursement.add(objClaimReimbursement);
        if(lstClaimReimbursement.size()>0){
            Database.SaveResult[] saveClaimReimbursement;
            if(!String.isBlank(strCRID)){
                saveClaimReimbursement=Database.update(lstClaimReimbursement,false);
            }
            else{
                saveClaimReimbursement=Database.insert(lstClaimReimbursement,false);
            }
            for(Database.SaveResult sr : saveClaimReimbursement){
                if (!sr.isSuccess()){
                    for(Database.Error err : sr.getErrors()){
                        WC_ErrorLoggerClass.ErrorLog log=new WC_ErrorLoggerClass.ErrorLog();
                        log.appName='WCMS';
                        log.direction='';
                        log.errorDescription='The following error has occurred in createClaimReimbursementRecord method of WC_ClaimPreScreeningUtilityCtrl class '+err.getMessage();
                        log.errorStatus='New';
                        log.externalSystem='';
                        log.internalId=objClaim.Id;
                        log.messageBody=err.getStatusCode()+' - Claim Reimbursement fields that affected this error: '+err.getFields();
                        log.opType='Pre-Screening';
                        WC_ErrorLoggerClass.addErrorLog(Log);
                    }
                }
            }
        }
    }
    
    /**
      * @description : Method to get Claim Class
      * @param : String strClaimType
      * @return : String
    */

    public static String getClaimClass(String strClaimType){
        String strClaimClass='';
        if(strClaimType=='1'){
            strClaimClass='CC02';
        }
        if(strClaimType=='E'){
            strClaimClass='CC09';
        }
        // Added for 3597312 Starts
        if(strClaimType=='R'){
            strClaimClass='CC01';
        }
        if(strClaimType=='A'){
            strClaimClass='CC03';
        }
        if(strClaimType=='C'){
            strClaimClass='CC04';
        }
        if(strClaimType=='T'){
            strClaimClass='CC05';
        }
        if(strClaimType=='F'){
            strClaimClass='CC07';
        }
        // Added for 3597312 Ends
        return strClaimClass;
    }
    
    /**
      * @description : Method to validate Claim
      * @param : WC_Claim__c objClaim
      * @return : Boolean
    */
    
    public static Boolean validateClaim(WC_Claim__c objClaim){
        Boolean waitStatus=false;
        Account accRec = new Account();
        Account accRec2 = new Account();

        if(objClaim != null){
            if(objClaim.Account__c != null){
                accRec = [Select Id,WC_Status__c from Account where Id=:objClaim.Account__c Limit 1];
            }
            if(objClaim.WC_Internal_Claimer_Acc__c != null){
                accRec2 = [Select Id,WC_Status__c from Account where Id=:objClaim.WC_Internal_Claimer_Acc__c Limit 1];
            }
            if(objClaim.WC_Internal_Claimer_Acc__c == null){
               objClaim.WC_CalloutError__c= 'Internal Claimer is missing.';
               objClaim.WC_Status__c = waitStatusValue;
               waitStatus=true;
            }
            else if (objClaim.Account__c == null ){
                objClaim.WC_Claim_Rejection_reason__c= 'Claimer ID is missing/Incorrect.';
                objClaim.WC_Status__c=rejectedStatusValue;
                waitStatus=true;
            }
            else if((objClaim.Account__c != null && accRec.WC_Status__c != 'Active') || (objClaim.WC_Internal_Claimer_Acc__c != null && accRec2.WC_Status__c != 'Active')){
                objClaim.WC_CalloutError__c = 'Claimer/Ship to Claimer is Inactive.';
                objClaim.WC_Status__c = waitStatusValue;
                waitStatus=true;
            }
            else if(objClaim.WC_Product_Model__c == null){
                objClaim.WC_Claim_Rejection_reason__c = 'Claimed Product is missing/Incorrect.';
                objClaim.WC_Status__c = refusedStatusValue;
                waitStatus=true;
                
            }else if (objClaim.WC_Exchange_by_Product__c == null){
                objClaim.WC_Claim_Rejection_reason__c = 'Exchange by Product is missing/Incorrect.';
                objClaim.WC_Status__c = refusedStatusValue;
                waitStatus=true;
            }
            else if((objClaim.WC_ClaimType__c =='E' || objClaim.WC_ClaimType__c =='1') && objClaim.WC_Dealer_Ship_To_Identification__c == null){
                   objClaim.WC_Claim_Rejection_reason__c= 'Dealer - Ship to Identification is missing/Incorrect.';
                   objClaim.WC_Status__c = rejectedStatusValue;
                   waitStatus=true;
            }
        }
        if(waitStatus == true){
            update objClaim;
            return true;
        }
        return false;
    }
}