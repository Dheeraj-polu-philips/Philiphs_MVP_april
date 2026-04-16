/*===================================================================================
* Class :           WC_All_Claim_ReportController
* Author :          Vinod Beniwal
* Version :         1.0
* Description :     Controller for WC All Claim Report component.
* Created Date :    28 June 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________

==================================================================================*/
/**
* @description  Controller class for WC All Claim Report  component.
*/

public without sharing class  WC_All_Claim_ReportController {
    @AuraEnabled(cacheable=true)
    public static List<WCClaimWrapper> createData(Map<String,String> inputFilterMap) {
        string childQuery1='';
        string childQuery2='';
        Map<String, String> repairLocationMap = new Map<String, String>();
        Schema.DescribeFieldResult repairLocationField = WC_Claim__c.WC_Repair_Location__c.getDescribe();
        for (Schema.PicklistEntry entry : repairLocationField.getPicklistValues()) {
            repairLocationMap.put(entry.getValue(), entry.getLabel());
        }

        Map<String, String> claimStatusMap = new Map<String, String>();
        Schema.DescribeFieldResult claimStatusField = WC_Claim__c.WC_ClaimType__c.getDescribe();
        for (Schema.PicklistEntry entry : claimStatusField.getPicklistValues()) {
            claimStatusMap.put(entry.getValue(), entry.getLabel());
        }
        
        Map<String, String> stockRepairMap = new Map<String, String>();
        Schema.DescribeFieldResult stockRepairField = WC_Claim__c.WC_Stock_Repair__c.getDescribe();
        for (Schema.PicklistEntry entry : stockRepairField.getPicklistValues()) {
            stockRepairMap.put(entry.getValue(), entry.getLabel());
        }
        Id userId=UserInfo.getUserId();
        // skip Additional cost categories and Repair data for dealer
        List<User> userInfo = [SELECT Id,Contact.Account.WC_Claimer_Category__c,Contact.Account.CurrencyIsoCode 
								FROM User WHERE Id =: userId];		
		String category;
		if(!userInfo.isEmpty()){
			category = userInfo[0].Contact.Account.WC_Claimer_Category__c.contains('CA05') ? '' : 'WC_WorkShop';
		}	
        if(!string.IsBlank(category) && category == 'WC_WorkShop'){
             childQuery1 =',(SELECT id,WC_Charging_Type__c,WC_Quantity__c FROM ClaimAddCostCategory__r),';
             childQuery2 ='(SELECT WC_Spare_Part_Number__c,WC_Part_Price__c,WC_PCB__c,WC_Quantity__c,WC_Position_Identification__c,WC_Section__c,WC_Defect__c,WC_Repair__c FROM Claim_Repair_Data__r)';
        }
        String strQueryFilterFields = '';
        string communityUserCheck='';
        Id accountId = [SELECT AccountId FROM User WHERE Id = :userId LIMIT 1].AccountId;
        string poDateAPI='CreatedDate';
        String strQueyFields = 'SELECT Name,WC_Transport_per_Unit__c,WC_PO_Number__r.Name,WC_Claimant_Name__c,WC_Claimer_Id__c,WC_Claimant_Address__c,WC_Batch_Identification__c,WC_Claim_Id__c,'+
            'WC_Your_Reference__c,WC_ClaimType__c,WC_Status__c,WC_Product_Model_Name__c,WC_Production_number__c,WC_Purchase_Date__c,WC_Stock_Repair__c,WC_Date_Received_From_Consumer__c,'+
            'WC_Date_Received_by_repairer__c,WC_Repair_Completed_date__c,WC_Repair_Location__c,WC_Exchange_by_model__c,WC_Exchange_production_number__c,WC_Voucher_Identification__c,'+
            'WC_Dealer_ShipTo_Name__c,WC_Dealer_Ship_To_Identification__c,WC_Dealer_Ship_to_Address__c,WC_Dealer_Ship_to_City__c,WC_Dealer_Shipto_Country__c,WC_Dealer_Ship_To_Zip_Code__c,'+
            'WC_Dealer_Sold_To_Name__c,WC_Dealer_Sold_To_Identification__c,WC_Dealer_Sold_to_Address__c,WC_Dealer_Sold_to_City__c,WC_Dealer_Sold_to_Country__c,WC_Dealer_Sold_To_Zip_Code__c,'+
            'WC_Selling_Dealer_Ship_To_Name__c,WC_Selling_Dealer_Ship_To_Identification__c,WC_Selling_Dealer_Ship_To_Address__c,WC_Selling_Dealer_Ship_To_City__c,WC_Selling_Dealer_Ship_To_Country__c,'+
            'WC_Selling_Dealer_Ship_To_Zip_Code__c,WC_Selling_Dealer_Sold_To_Name__c,WC_Selling_Dealer_Sold_To_Identification__c,WC_Selling_Dealer_Sold_To_Address__c,WC_Selling_Dealer_Sold_To_City__c,'+
            'WC_Selling_Dealer_Sold_To_Country__c,WC_Selling_Dealer_Sold_To_Zip_Code__c,WC_Exchange_Product_to_consumer__c,WC_Consumer_Name__c,WC_Consumer_Phone_Number__c,WC_Consumer_Address__c,'+
            'WC_Consumer_City__c,WC_Consumer_Country__c,WC_Consumer_Zip_Code__c,WC_Consumer_EmailAddr__c,WC_Extended_Warranty_Identification__c,WC_Description__c,WC_Consumer_District__c,'+
            'WC_Consumer_Region__c,WC_Symptom__c,WC_Condition__c,WC_Section__c,WC_Defect__c,WC_Repair__c,CreatedDate,WC_CalloutError__c,WC_Repair_Description__c,WC_Miscellaneous__c,'+
            'WC_Proven_Purchase_Date__c,WC_PO_Number__r.WC_PO_Identification__c,WC_PO_Number__r.WC_Total_Amount__c,WC_PO_Number__r.WC_Vendor_Number__c,WC_PO_Number__r.WC_Confirmation_Date__c,'+
            'WC_PO_Number__r.WC_No_Of_Claims__c,WC_PO_Number__r.wc_Purchase_Organization__r.Name,WC_PO_Number__r.WC_Reimbursement_Number__c '+ childQuery1 + childQuery2 +
            ' FROM WC_Claim__c WHERE ';
        if(accountId != null){
            strQueyFields += communityUserCheck= '(Account__c = :accountId OR WC_Internal_Claimer_Acc__c =: accountId) AND ';
        }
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
        List<WC_Claim__c> clmlst = database.query(strQueyFields);
        List<WCClaimWrapper> wrplst = new List<WCClaimWrapper>();
        for (WC_Claim__c claim : clmlst) {
            WCClaimWrapper wrap = new WCClaimWrapper();
            wrap.name = claim.Name;
            wrap.clmId = claim.Id;
            wrap.purchaseOrderNumber = claim.WC_PO_Number__r.Name;
            wrap.confirmationDate = claim.WC_PO_Number__r.WC_Confirmation_Date__c;
            wrap.totalAmount = claim.WC_PO_Number__r.WC_Total_Amount__c;
            wrap.poId = claim.WC_PO_Number__c;
            wrap.claimantName = claim.WC_Claimant_Name__c;
            wrap.claimerId = claim.WC_Claimer_Id__c;
            wrap.claimantAddress = claim.WC_Claimant_Address__c;
            wrap.batchIdentification = claim.WC_Batch_Identification__c;
            wrap.claimId = claim.WC_Claim_Id__c;
            wrap.yourReference = claim.WC_Your_Reference__c;
            wrap.claimType = claimStatusMap.get(claim.WC_ClaimType__c);
            wrap.status = claim.WC_Status__c;
            wrap.productModelName = claim.WC_Product_Model_Name__c;
            wrap.productionNumber = claim.WC_Production_number__c;
            wrap.purchaseDate = claim.WC_Purchase_Date__c;
            wrap.stockRepair = stockRepairMap.get(claim.WC_Stock_Repair__c);
            wrap.dateReceivedFromConsumer = claim.WC_Date_Received_From_Consumer__c;
            wrap.dateReceivedByRepairer = claim.WC_Date_Received_by_repairer__c;
            wrap.repairCompletedDate = claim.WC_Repair_Completed_date__c;
            wrap.repairLocation = repairLocationMap.get(claim.WC_Repair_Location__c);
            wrap.exchangeByModel = claim.WC_Exchange_by_model__c;
            wrap.exchangeProductionNumber = claim.WC_Exchange_production_number__c;
            wrap.voucherIdentification = claim.WC_Voucher_Identification__c;
            wrap.dealerShipToName = claim.WC_Dealer_ShipTo_Name__c;
            wrap.dealerShipToIdentification = claim.WC_Dealer_Ship_To_Identification__c;
            wrap.dealerShipToAddress = claim.WC_Dealer_Ship_to_Address__c;
            wrap.dealerShipToCity = claim.WC_Dealer_Ship_to_City__c;
            wrap.dealerShipToCountry = claim.WC_Dealer_Shipto_Country__c;
            wrap.dealerShipToZipCode = String.valueOf(claim.WC_Dealer_Ship_To_Zip_Code__c);
            wrap.dealerSoldToName = claim.WC_Dealer_Sold_To_Name__c;
            wrap.dealerSoldToIdentification = claim.WC_Dealer_Sold_To_Identification__c;
            wrap.dealerSoldToAddress = claim.WC_Dealer_Sold_to_Address__c;
            wrap.dealerSoldToCity = claim.WC_Dealer_Sold_to_City__c;
            wrap.dealerSoldToCountry = claim.WC_Dealer_Sold_to_Country__c;
            wrap.dealerSoldToZipCode = String.valueOf(claim.WC_Dealer_Sold_To_Zip_Code__c);
            wrap.sellingDealerShipToName = claim.WC_Selling_Dealer_Ship_To_Name__c;
            wrap.sellingDealerShipToIdentification = claim.WC_Selling_Dealer_Ship_To_Identification__c;
            wrap.sellingDealerShipToAddress = claim.WC_Selling_Dealer_Ship_To_Address__c;
            wrap.sellingDealerShipToCity = claim.WC_Selling_Dealer_Ship_To_City__c;
            wrap.sellingDealerShipToCountry = claim.WC_Selling_Dealer_Ship_To_Country__c;
            wrap.sellingDealerShipToZipCode = String.valueOf(claim.WC_Selling_Dealer_Ship_To_Zip_Code__c);
            wrap.sellingDealerSoldToName = claim.WC_Selling_Dealer_Sold_To_Name__c;
            wrap.sellingDealerSoldToIdentification = claim.WC_Selling_Dealer_Sold_To_Identification__c;
            wrap.sellingDealerSoldToAddress = claim.WC_Selling_Dealer_Sold_To_Address__c;
            wrap.sellingDealerSoldToCity = claim.WC_Selling_Dealer_Sold_To_City__c;
            wrap.sellingDealerSoldToCountry = claim.WC_Selling_Dealer_Sold_To_Country__c;
            wrap.sellingDealerSoldToZipCode = String.valueOf(claim.WC_Selling_Dealer_Sold_To_Zip_Code__c);
            wrap.exchangeProductToConsumer = claim.WC_Exchange_Product_to_consumer__c;
            wrap.consumerName = claim.WC_Consumer_Name__c;
            wrap.consumerPhoneNumber = claim.WC_Consumer_Phone_Number__c;
            wrap.consumerAddress = claim.WC_Consumer_Address__c;
            wrap.consumerCity = claim.WC_Consumer_City__c;
            wrap.consumerCountry = claim.WC_Consumer_Country__c;
            wrap.consumerZipCode = string.valueOf(claim.WC_Consumer_Zip_Code__c);
            wrap.consumerEmailAddr = claim.WC_Consumer_EmailAddr__c;
            wrap.extendedWarrantyIdentification = claim.WC_Extended_Warranty_Identification__c;
            wrap.description = claim.WC_Description__c;
            wrap.consumerDistrict = claim.WC_Consumer_District__c;
            wrap.consumerRegion = claim.WC_Consumer_Region__c;
            wrap.symptom = claim.WC_Symptom__c;
            wrap.condition = claim.WC_Condition__c;
            wrap.section = claim.WC_Section__c;
            wrap.defect = claim.WC_Defect__c;
            wrap.repair = claim.WC_Repair__c;
            wrap.createdDate = claim.CreatedDate;
            
            List<WC_Claim_Repair_Data__c> repairList = claim.Claim_Repair_Data__r;
            Integer totalRecords = 10;
            if(category == 'WC_WorkShop'){
            for (Integer i = 0; i < totalRecords; i++) {
                WC_Claim_Repair_Data__c rd = (i < repairList.size()) ? repairList[i] : null;
                
                if (i == 0) {
                    wrap.partNumber = (rd != null) ? rd.WC_Spare_Part_Number__c : '';
                    wrap.quantity = (rd != null) ? rd.WC_Quantity__c : null;
                    wrap.position = (rd != null) ? rd.WC_Position_Identification__c : '';
                    wrap.sectionCode = (rd != null) ? rd.WC_Section__c : '';
                    wrap.defectCode = (rd != null) ? rd.WC_Defect__c : '';
                    wrap.repairCode = (rd != null) ? rd.WC_Repair__c : '';
                } else if (i == 1) {
                    wrap.partNumber1 = (rd != null) ? rd.WC_Spare_Part_Number__c : '';
                    wrap.quantity1 = (rd != null) ? rd.WC_Quantity__c : null;
                    wrap.position1 = (rd != null) ? rd.WC_Position_Identification__c : '';
                    wrap.sectionCode1 = (rd != null) ? rd.WC_Section__c : '';
                    wrap.defectCode1 = (rd != null) ? rd.WC_Defect__c : '';
                    wrap.repairCode1 = (rd != null) ? rd.WC_Repair__c : '';
                } else if (i == 2) {
                    wrap.partNumber2 = (rd != null) ? rd.WC_Spare_Part_Number__c : '';
                    wrap.quantity2 = (rd != null) ? rd.WC_Quantity__c : null;
                    wrap.position2 = (rd != null) ? rd.WC_Position_Identification__c : '';
                    wrap.sectionCode2 = (rd != null) ? rd.WC_Section__c : '';
                    wrap.defectCode2 = (rd != null) ? rd.WC_Defect__c : '';
                    wrap.repairCode2 = (rd != null) ? rd.WC_Repair__c : '';
                } else if (i == 3) {
                    wrap.partNumber3 = (rd != null) ? rd.WC_Spare_Part_Number__c : '';
                    wrap.quantity3 = (rd != null) ? rd.WC_Quantity__c : null;
                    wrap.position3 = (rd != null) ? rd.WC_Position_Identification__c : '';
                    wrap.sectionCode3 = (rd != null) ? rd.WC_Section__c : '';
                    wrap.defectCode3 = (rd != null) ? rd.WC_Defect__c : '';
                    wrap.repairCode3 = (rd != null) ? rd.WC_Repair__c : '';
                } else if (i == 4) {
                    wrap.partNumber4 = (rd != null) ? rd.WC_Spare_Part_Number__c : '';
                    wrap.quantity4 = (rd != null) ? rd.WC_Quantity__c : null;
                    wrap.position4 = (rd != null) ? rd.WC_Position_Identification__c : '';
                    wrap.sectionCode4 = (rd != null) ? rd.WC_Section__c : '';
                    wrap.defectCode4 = (rd != null) ? rd.WC_Defect__c : '';
                    wrap.repairCode4 = (rd != null) ? rd.WC_Repair__c : '';
                } else if (i == 5) {
                    wrap.partNumber5 = (rd != null) ? rd.WC_Spare_Part_Number__c : '';
                    wrap.quantity5 = (rd != null) ? rd.WC_Quantity__c : null;
                    wrap.position5 = (rd != null) ? rd.WC_Position_Identification__c : '';
                    wrap.sectionCode5 = (rd != null) ? rd.WC_Section__c : '';
                    wrap.defectCode5 = (rd != null) ? rd.WC_Defect__c : '';
                    wrap.repairCode5 = (rd != null) ? rd.WC_Repair__c : '';
                } else if (i == 6) {
                    wrap.partNumber6 = (rd != null) ? rd.WC_Spare_Part_Number__c : '';
                    wrap.quantity6 = (rd != null) ? rd.WC_Quantity__c : null;
                    wrap.position6 = (rd != null) ? rd.WC_Position_Identification__c : '';
                    wrap.sectionCode6 = (rd != null) ? rd.WC_Section__c : '';
                    wrap.defectCode6 = (rd != null) ? rd.WC_Defect__c : '';
                    wrap.repairCode6 = (rd != null) ? rd.WC_Repair__c : '';
                } else if (i == 7) {
                    wrap.partNumber7 = (rd != null) ? rd.WC_Spare_Part_Number__c : '';
                    wrap.quantity7 = (rd != null) ? rd.WC_Quantity__c : null;
                    wrap.position7 = (rd != null) ? rd.WC_Position_Identification__c : '';
                    wrap.sectionCode7 = (rd != null) ? rd.WC_Section__c : '';
                    wrap.defectCode7 = (rd != null) ? rd.WC_Defect__c : '';
                    wrap.repairCode7 = (rd != null) ? rd.WC_Repair__c : '';
                } else if (i == 8) {
                    wrap.partNumber8 = (rd != null) ? rd.WC_Spare_Part_Number__c : '';
                    wrap.quantity8 = (rd != null) ? rd.WC_Quantity__c : null;
                    wrap.position8 = (rd != null) ? rd.WC_Position_Identification__c : '';
                    wrap.sectionCode8 = (rd != null) ? rd.WC_Section__c : '';
                    wrap.defectCode8 = (rd != null) ? rd.WC_Defect__c : '';
                    wrap.repairCode8 = (rd != null) ? rd.WC_Repair__c : '';
                }
                else if (i == 9) {
                    wrap.partNumber9 = (rd != null) ? rd.WC_Spare_Part_Number__c : '';
                    wrap.quantity9 = (rd != null) ? rd.WC_Quantity__c : null;
                    wrap.position9 = (rd != null) ? rd.WC_Position_Identification__c : '';
                    wrap.sectionCode9 = (rd != null) ? rd.WC_Section__c : '';
                    wrap.defectCode9 = (rd != null) ? rd.WC_Defect__c : '';
                    wrap.repairCode9 = (rd != null) ? rd.WC_Repair__c : '';
                }
            }
            for (Integer j = 0; j < 13; j++) {
                if( claim.ClaimAddCostCategory__r.size() > j && claim.ClaimAddCostCategory__r[j] != null){
                    WC_Claim_Additional_Cost_Category__c cost = claim.ClaimAddCostCategory__r[j];
                    Decimal qty = cost.WC_Quantity__c;
                    String chargingType = cost.WC_Charging_Type__c;
                    if (chargingType == 'SC01') {
                        wrap.pickUpPerUnit = qty;
                    } else if (chargingType == 'SC02') {
                        wrap.transportPerUnit = qty;
                    } else if (chargingType == 'SC03') {
                        wrap.sparepartSundriesPerUnit = qty;
                    } else if (chargingType == 'SC04') {
                        wrap.pickUpPerValue = qty;
                    } else if (chargingType == 'SC05') {
                        wrap.transportPerValue = qty;
                    } else if (chargingType == 'SC06') {
                        wrap.sparepartSundriesPerValue = qty;
                    } else if (chargingType == 'SC07') {
                        wrap.othersPerValue = qty;
                    } else if (chargingType == 'SC08') {
                        wrap.othersPerUnit = qty;
                    } else if (chargingType == 'SC15') {
                        wrap.additionalLabour = qty;
                    } else if (chargingType == 'SC19') {
                        wrap.refundPerUnit = qty;
                    } else if (chargingType == 'SC93') {
                        wrap.publicTransportConsumer = qty;
                    } else if (chargingType == 'SC94') {
                        wrap.homeService = qty;
                    } else if (chargingType == 'SC20') {
                        wrap.ntfCheck = qty;
                    }
                }
            } 
        }        
            wrplst.add(wrap);
        }
        return wrplst;
    }
    
    public class WCClaimWrapper {
        @AuraEnabled public String clmId { get; set; }
        @AuraEnabled public String purchaseOrderNumber { get; set; }
        @AuraEnabled public Date confirmationDate { get; set; }
        @AuraEnabled public Decimal totalAmount { get; set; }
        @AuraEnabled public String poId { get; set; }
        
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String claimantName { get; set; }
        @AuraEnabled public String claimerId { get; set; }
        @AuraEnabled public String claimantAddress { get; set; }
        @AuraEnabled public String batchIdentification { get; set; }
        @AuraEnabled public String claimId { get; set; }
        @AuraEnabled public String yourReference { get; set; }
        @AuraEnabled public String claimType { get; set; }
        @AuraEnabled public String status { get; set; }
        
        @AuraEnabled public String productModelName { get; set; }
        @AuraEnabled public String productionNumber { get; set; }
        @AuraEnabled public Date purchaseDate { get; set; }
        @AuraEnabled public String stockRepair { get; set; }
        @AuraEnabled public Date dateReceivedFromConsumer { get; set; }
        @AuraEnabled public Date dateReceivedByRepairer { get; set; }
        @AuraEnabled public Date repairCompletedDate { get; set; }
        @AuraEnabled public String repairLocation { get; set; }
        @AuraEnabled public String exchangeByModel { get; set; }
        @AuraEnabled public String exchangeProductionNumber { get; set; }
        @AuraEnabled public String voucherIdentification { get; set; }
        
        @AuraEnabled public String dealerShipToName { get; set; }
        @AuraEnabled public String dealerShipToIdentification { get; set; }
        @AuraEnabled public String dealerShipToAddress { get; set; }
        @AuraEnabled public String dealerShipToCity { get; set; }
        @AuraEnabled public String dealerShipToCountry { get; set; }
        @AuraEnabled public String dealerShipToZipCode { get; set; }
        @AuraEnabled public String dealerSoldToName { get; set; }
        @AuraEnabled public String dealerSoldToIdentification { get; set; }
        @AuraEnabled public String dealerSoldToAddress { get; set; }
        @AuraEnabled public String dealerSoldToCity { get; set; }
        @AuraEnabled public String dealerSoldToCountry { get; set; }
        @AuraEnabled public String dealerSoldToZipCode { get; set; }
        
        @AuraEnabled public String sellingDealerShipToName { get; set; }
        @AuraEnabled public String sellingDealerShipToIdentification { get; set; }
        @AuraEnabled public String sellingDealerShipToAddress { get; set; }
        @AuraEnabled public String sellingDealerShipToCity { get; set; }
        @AuraEnabled public String sellingDealerShipToCountry { get; set; }
        @AuraEnabled public String sellingDealerShipToZipCode { get; set; }
        @AuraEnabled public String sellingDealerSoldToName { get; set; }
        @AuraEnabled public String sellingDealerSoldToIdentification { get; set; }
        @AuraEnabled public String sellingDealerSoldToAddress { get; set; }
        @AuraEnabled public String sellingDealerSoldToCity { get; set; }
        @AuraEnabled public String sellingDealerSoldToCountry { get; set; }
        @AuraEnabled public String sellingDealerSoldToZipCode { get; set; }
        @AuraEnabled public Boolean exchangeProductToConsumer { get; set; }
        
        @AuraEnabled public String consumerName { get; set; }
        @AuraEnabled public String consumerPhoneNumber { get; set; }
        @AuraEnabled public String consumerAddress { get; set; }
        @AuraEnabled public String consumerCity { get; set; }
        @AuraEnabled public String consumerCountry { get; set; }
        @AuraEnabled public String consumerZipCode { get; set; }
        @AuraEnabled public String consumerEmailAddr { get; set; }
        @AuraEnabled public String extendedWarrantyIdentification { get; set; }
        @AuraEnabled public String description { get; set; }
        @AuraEnabled public String consumerDistrict { get; set; }
        @AuraEnabled public String consumerRegion { get; set; }
        
        @AuraEnabled public String symptom { get; set; }
        @AuraEnabled public String condition { get; set; }
        @AuraEnabled public String section { get; set; }
        @AuraEnabled public String defect { get; set; }
        @AuraEnabled public String repair { get; set; }
        
        @AuraEnabled public Datetime createdDate { get; set; }
        
        @AuraEnabled public Decimal pickUpPerUnit { get; set; }
        @AuraEnabled public Decimal transportPerUnit { get; set; }
        @AuraEnabled public Decimal sparepartSundriesPerUnit { get; set; }
        @AuraEnabled public Decimal pickUpPerValue { get; set; }
        @AuraEnabled public Decimal transportPerValue { get; set; }
        @AuraEnabled public Decimal sparepartSundriesPerValue { get; set; }
        @AuraEnabled public Decimal othersPerValue { get; set; }
        @AuraEnabled public Decimal othersPerUnit { get; set; }
        @AuraEnabled public Decimal additionalLabour { get; set; }
        @AuraEnabled public Decimal refundPerUnit { get; set; }
        @AuraEnabled public Decimal publicTransportConsumer { get; set; }
        @AuraEnabled public Decimal homeService { get; set; }
        @AuraEnabled public Decimal ntfCheck { get; set; }
                
        @AuraEnabled public String partNumber { get; set; }
        @AuraEnabled public Decimal quantity { get; set; }
        @AuraEnabled public String position { get; set; }
        @AuraEnabled public String sectionCode { get; set; }
        @AuraEnabled public String defectCode { get; set; }
        @AuraEnabled public String repairCode { get; set; }        
        
        @AuraEnabled public String partNumber1 { get; set; }
        @AuraEnabled public Decimal quantity1 { get; set; }
        @AuraEnabled public String position1 { get; set; }
        @AuraEnabled public String sectionCode1 { get; set; }
        @AuraEnabled public String defectCode1 { get; set; }
        @AuraEnabled public String repairCode1 { get; set; }
        
        @AuraEnabled public String partNumber2 { get; set; }
        @AuraEnabled public Decimal quantity2 { get; set; }
        @AuraEnabled public String position2 { get; set; }
        @AuraEnabled public String sectionCode2 { get; set; }
        @AuraEnabled public String defectCode2 { get; set; }
        @AuraEnabled public String repairCode2 { get; set; }
        
        @AuraEnabled public String partNumber3 { get; set; }
        @AuraEnabled public Decimal quantity3 { get; set; }
        @AuraEnabled public String position3 { get; set; }
        @AuraEnabled public String sectionCode3 { get; set; }
        @AuraEnabled public String defectCode3 { get; set; }
        @AuraEnabled public String repairCode3 { get; set; }
        
        @AuraEnabled public String partNumber4 { get; set; }
        @AuraEnabled public Decimal quantity4 { get; set; }
        @AuraEnabled public String position4 { get; set; }
        @AuraEnabled public String sectionCode4 { get; set; }
        @AuraEnabled public String defectCode4 { get; set; }
        @AuraEnabled public String repairCode4 { get; set; }
        
        @AuraEnabled public String partNumber5 { get; set; }
        @AuraEnabled public Decimal quantity5 { get; set; }
        @AuraEnabled public String position5 { get; set; }
        @AuraEnabled public String sectionCode5 { get; set; }
        @AuraEnabled public String defectCode5 { get; set; }
        @AuraEnabled public String repairCode5 { get; set; }
        
        @AuraEnabled public String partNumber6 { get; set; }
        @AuraEnabled public Decimal quantity6 { get; set; }
        @AuraEnabled public String position6 { get; set; }
        @AuraEnabled public String sectionCode6 { get; set; }
        @AuraEnabled public String defectCode6 { get; set; }
        @AuraEnabled public String repairCode6 { get; set; }
        
        @AuraEnabled public String partNumber7 { get; set; }
        @AuraEnabled public Decimal quantity7 { get; set; }
        @AuraEnabled public String position7 { get; set; }
        @AuraEnabled public String sectionCode7 { get; set; }
        @AuraEnabled public String defectCode7 { get; set; }
        @AuraEnabled public String repairCode7 { get; set; }
        
        @AuraEnabled public String partNumber8 { get; set; }
        @AuraEnabled public Decimal quantity8 { get; set; }
        @AuraEnabled public String position8 { get; set; }
        @AuraEnabled public String sectionCode8 { get; set; }
        @AuraEnabled public String defectCode8 { get; set; }
        @AuraEnabled public String repairCode8 { get; set; }
        
        @AuraEnabled public String partNumber9 { get; set; }
        @AuraEnabled public Decimal quantity9 { get; set; }
        @AuraEnabled public String position9 { get; set; }
        @AuraEnabled public String sectionCode9 { get; set; }
        @AuraEnabled public String defectCode9 { get; set; }
        @AuraEnabled public String repairCode9 { get; set; }
    } 
}