/*===================================================================================
* Class :           WC_claimscreen_utlityClass
* Test Class :      WC_claimscreen_utlityClassTest
* Author :          Vinod Beniwal
* Version :         1.0
* Description :     US3120989 - Customization for Dealer sold to Identification Field of Claim entry form
* Created Date :    26-April-2024
* Iteration :       1
* Date Modified :    26-April-2025           Modified By             Description of the update
==================================================================================*/

public without sharing class WC_claimscreen_utlityClass {
    public static string phyEx = 'Physical Exchange';
    public static string phyExR = System.Label.Physical_Exchange_with_return;
    public static string phyExWR = System.Label.Physical_Exchange_without_return;
    public static string crExR = System.Label.Credit_Exchange_with_return;   
    public static string crExWR = System.Label.Credit_Exchange_without_return;
    public static string vreq = System.Label.Voucher_Request;
    public static string collpnt = System.Label.Collection_Point;
    public static string repreq  = System.Label.Repair_request;
    public static string transport  = System.Label.Transport;
    public static string refund  = System.Label.Refund;
    
    
    @AuraEnabled(cacheable=false)
    public static account fetchRecordType(string actId){
        Account acc = [SELECT id, Name, RecordType.Name,WC_Customer__c,WC_Customer_Name__c,WC_Ship_To_Partner__c,
                       WC_Physical_Exchange_allowed__c,WC_Credit_Exchange_allowed__c,WC_Collection_Point_Allowed__c,WC_Voucher_Allowed__c,
                       WC_Refund_Allowed__c FROM Account WHERE Id =: actId];
        return acc;
    }
    
    @AuraEnabled(cacheable=false)
    public static accountWrapper fetchSoldToAccountDetails(String actId){
        boolean ays;
        User usr  = [SELECT Id, Name,Profile.UserLicense.Name,ContactId, IsActive,Contact.Account.Name,Contact.Account.RecordType.Name,
                     Contact.Account.WC_Ship_To_Partner__c,Contact.Account.WC_Customer__c,Contact.Account.WC_Country__c,Contact.Account.WC_Vendor_SAP_Id__c,
                     Contact.Account.WC_Claimer_Id__c , Contact.Account.WC_Home_Address__c,Contact.Account.WC_IRIS_Code_Mandatory__c,
                     Contact.Account.WC_Vendor_Name__c, Contact.Account.WC_Vendor_Name__r.WC_SAP_Identification__c FROM User WHERE Id=: userinfo.getuserid()];
        ays = usr.ContactId != null;
        system.debug('*actId '+actId);
        
        List<WC_Claimer_Configuration__c> clmconfiglst = new List<WC_Claimer_Configuration__c> ();
        string profileName = [SELECT Name FROM Profile WHERE Id =: UserInfo.getProfileId() LIMIT 1].Name;
        accountWrapper actwrapper = new accountWrapper();
        List<Account> shiptoNclaimerInfo = new List<Account>();
        List<String> configcntries = new List<String>();
        List<Account> soldToAct = new List<Account>();
        Map<String,List<String>> claimOptions = new Map<String,List<String>>();
        if(!ays){
            Account acc = [SELECT id, Name, RecordType.Name,WC_Customer__c,WC_Customer_Name__c,WC_Ship_To_Partner__c,WC_Return_Process__c,WC_Country__c,
                           WC_Physical_Exchange_allowed__c,WC_Credit_Exchange_allowed__c,WC_Collection_Point_Allowed__c,WC_Voucher_Allowed__c,
                           WC_Refund_Allowed__c,WC_Ship_To_Partner__r.WC_Customer_Name__r.RecordType.Name,WC_Service_Center__c FROM Account WHERE Id =: actId];
            if(acc.RecordType.Name == 'Claimer' && !ays){
                shiptoNclaimerInfo =[SELECT Id,WC_Ship_To_Partner__c, WC_Ship_To_Partner__r.Name, WC_Ship_To_Partner__r.WC_Home_Address__c,WC_Claimer_Id__c ,Name,WC_Home_Address__c,
                                     WC_Ship_To_Partner__r.WC_SAP_Identification__c, WC_Return_Process__c, WC_Physical_Exchange_allowed__c,WC_Repair__c,WC_Transport__c,
                                     WC_Credit_Exchange_allowed__c,WC_Collection_Point_Allowed__c,WC_Voucher_Allowed__c, WC_Refund_Allowed__c,
                                     WC_Country__c FROM Account WHERE WC_Customer__c =: acc.WC_Customer__c AND Id=: acc.Id
                                     AND WC_Ship_To_Partner__c != null AND WC_Ship_To_Partner__r.WC_Partner_Function__c ='WE' 
                                     AND WC_Status__c = 'Active'];
                clmconfiglst = [SELECT id,WC_Account_Claimer__c, WC_Authorization_Process__c, WC_Authorized_Service_Partner__c,
                                WC_Buy_Finished_Goods__c, WC_Central_Workshop__c, WC_Check_Request__c, WC_Claimer_Class__c, 
                                WC_Claimer_Reference_Id__c,  WC_Collection_Point_Allowed__c,   WC_Consumer_Data_Mandatory__c, 
                                WC_Country__c, WC_Credit_Exchange_allowed__c, WC_Dealer_Credit_Price_Allowed__c, WC_End_Date__c,
                                WC_Exchange_By_Selling_Dealer__c, WC_Exclusion_Credit_Order__c, WC_Exclusion_Exchange_Order__c, 
                                WC_Exclusion_Purchase_Order__c, WC_Exclusion_Return_Order__c, WC_IRIS_Code_Mandatory__c,  
                                WC_Management_Fees__c, WC_Maximum_Amount_For_UpliftOfSpareParts__c, WC_NTF_Check__c,WC_Transport__c,
                                WC_Open_Box_Allowed__c, WC_Physical_Exchange_allowed__c,  WC_Purchase_Bill_Mandatory__c,WC_Repair__c,
                                WC_Refund_Allowed__c, WC_Return_Process__c, WC_Safety_Symptom_Coding__c, WC_Self_Billing_Applicable__c,
                                WC_Selling_Dealer_Data_Mandatory__c, WC_Service_Center__c,  WC_Start_Date__c,  WC_Uplift_For_Extended_Guarantee__c, 
                                WC_Uplift_For_Spare_Parts__c, WC_Voucher_Allowed__c, WC_Workshop__c  FROM WC_Claimer_Configuration__c
                                WHERE WC_Account_Claimer__c=: acc.id];
                
                
                soldToAct = [SELECT Id,Name, WC_PartnerID__c, WC_Home_Address__c,WC_Customer_Name__c,
                             WC_Partner_Function__c,WC_SAP_Identification__c , RecordType.Name 
                             FROM Account WHERE Id=: acc.WC_Customer__c LIMIT 1];
            }
            else if(acc.RecordType.Name == 'Business Account'){
                shiptoNclaimerInfo =[SELECT Id,WC_Ship_To_Partner__c, WC_Ship_To_Partner__r.Name, WC_Ship_To_Partner__r.WC_Home_Address__c,WC_Claimer_Id__c ,Name,WC_Home_Address__c,
                                     WC_Ship_To_Partner__r.WC_SAP_Identification__c,WC_Return_Process__c, WC_Physical_Exchange_allowed__c,WC_Repair__c,WC_Transport__c,
                                     WC_Credit_Exchange_allowed__c,WC_Collection_Point_Allowed__c,WC_Voucher_Allowed__c, WC_Refund_Allowed__c,
                                     WC_Country__c FROM Account WHERE WC_Customer__c =: acc.Id AND WC_Status__c = 'Active'
                                     AND WC_Ship_To_Partner__c != null AND WC_Ship_To_Partner__r.WC_Partner_Function__c ='WE'];
                
                soldToAct = [SELECT Id,Name, WC_PartnerID__c, WC_Home_Address__c,WC_Customer_Name__c,
                             WC_Partner_Function__c,WC_SAP_Identification__c, RecordType.Name
                             FROM Account WHERE Id=: acc.Id LIMIT 1];
            }
        }
        else if(usr.Contact.Account.RecordType.Name == 'Claimer' && ays){
            shiptoNclaimerInfo =[SELECT Id,WC_Ship_To_Partner__c, WC_Ship_To_Partner__r.Name, WC_Ship_To_Partner__r.WC_Home_Address__c,WC_Claimer_Id__c ,Name,WC_Home_Address__c,
                                 WC_Ship_To_Partner__r.WC_SAP_Identification__c, WC_Return_Process__c, WC_Physical_Exchange_allowed__c,WC_Repair__c,WC_Transport__c,
                                 WC_Credit_Exchange_allowed__c,WC_Collection_Point_Allowed__c,WC_Voucher_Allowed__c, WC_Refund_Allowed__c,
                                 WC_Country__c FROM Account WHERE Id=: usr.Contact.Account.Id AND WC_Status__c = 'Active'];
            clmconfiglst = [SELECT id,WC_Account_Claimer__c, WC_Authorization_Process__c, WC_Authorized_Service_Partner__c,
                            WC_Buy_Finished_Goods__c, WC_Central_Workshop__c, WC_Check_Request__c, WC_Claimer_Class__c, 
                            WC_Claimer_Reference_Id__c,  WC_Collection_Point_Allowed__c,   WC_Consumer_Data_Mandatory__c, 
                            WC_Country__c, WC_Credit_Exchange_allowed__c, WC_Dealer_Credit_Price_Allowed__c, WC_End_Date__c,
                            WC_Exchange_By_Selling_Dealer__c, WC_Exclusion_Credit_Order__c, WC_Exclusion_Exchange_Order__c, 
                            WC_Exclusion_Purchase_Order__c, WC_Exclusion_Return_Order__c, WC_IRIS_Code_Mandatory__c,  
                            WC_Management_Fees__c, WC_Maximum_Amount_For_UpliftOfSpareParts__c, WC_NTF_Check__c,WC_Transport__c,
                            WC_Open_Box_Allowed__c, WC_Physical_Exchange_allowed__c,  WC_Purchase_Bill_Mandatory__c,WC_Repair__c,
                            WC_Refund_Allowed__c, WC_Return_Process__c, WC_Safety_Symptom_Coding__c, WC_Self_Billing_Applicable__c,
                            WC_Selling_Dealer_Data_Mandatory__c, WC_Service_Center__c,  WC_Start_Date__c,  WC_Uplift_For_Extended_Guarantee__c, 
                            WC_Uplift_For_Spare_Parts__c, WC_Voucher_Allowed__c, WC_Workshop__c  FROM WC_Claimer_Configuration__c
                            WHERE WC_Account_Claimer__c=: usr.Contact.Account.Id];
            if( usr.Contact.Account.WC_Customer__c != null){
                soldToAct = [SELECT Id,Name, WC_PartnerID__c, WC_Home_Address__c,WC_Customer_Name__c,
                             WC_Partner_Function__c,WC_SAP_Identification__c , RecordType.Name 
                             FROM Account WHERE Id=: usr.Contact.Account.WC_Customer__c LIMIT 1];
            }
        }
        
        
        
        if(shiptoNclaimerInfo.size()>0){
            for(account ac : shiptoNclaimerInfo){
                List<String> templst = new List<String>();
                if(ays == false){
                    templst.add(phyExR);
                    templst.add(phyExWR);
                    templst.add(crExR);
                    templst.add(crExWR);
                    if(profileName  == 'WC BusinessAdminProfile' || profileName  == 'WC_System_Administrator' 
                       || profileName  == 'System Administrator' || profileName  == 'BP_Administrator'){
                           templst.add(vreq);
                           templst.add(collpnt);
                           templst.add(repreq);
                           templst.add(transport);
                       }
                }
                
                else if(ays){
                    Set<String> lst = new Set<String>();
                    /*add repair and transport claim entry*/
                    
                    if(clmconfiglst.size()>0){
                        
                        Set<String> tempcntries = new Set<String>();
                        for(integer i= 0;i<clmconfiglst.size();i++){
                            tempcntries.add(clmconfiglst[i].WC_Country__c);
                            
                            if(clmconfiglst[i].WC_Return_Process__c  ){
                                if(clmconfiglst[i].WC_Physical_Exchange_allowed__c){
                                    lst.add(phyExR);
                                    lst.add(phyEXWR);
                                }
                                if(clmconfiglst[i].WC_Credit_Exchange_allowed__c){
                                    lst.add(crExR);
                                    lst.add(crExWR);
                                }
                            }
                            else{
                                if(clmconfiglst[i].WC_Physical_Exchange_allowed__c){
                                    lst.add(phyExWR);
                                }
                                if(clmconfiglst[i].WC_Credit_Exchange_allowed__c){
                                    lst.add(crExWR);
                                }
                            }
                            if(clmconfiglst[i].WC_Collection_Point_Allowed__c){
                                lst.add(collpnt);
                            }
                            if(clmconfiglst[i].WC_Voucher_Allowed__c){
                                lst.add(vreq);
                            }
                            if(clmconfiglst[i].WC_Transport__c){
                                lst.add(transport);
                            }
                            if(clmconfiglst[i].WC_Repair__c){
                                lst.add(repreq);
                            }
                            if(clmconfiglst[i].WC_Refund_Allowed__c){
                                lst.add(refund);
                            }
                        }
                        configcntries.addAll(new List<String>(tempcntries));
                    }
                    
                    if(ac.WC_Return_Process__c){
                        if(ac.WC_Physical_Exchange_allowed__c){
                            lst.add(phyExR);
                            lst.add(phyEXWR);
                        }
                        if(ac.WC_Credit_Exchange_allowed__c){
                            lst.add(crExR);
                            lst.add(crExWR);
                        }
                    }
                    else{
                        if(ac.WC_Physical_Exchange_allowed__c){
                            lst.add(phyExWR);
                        }
                        if(ac.WC_Credit_Exchange_allowed__c){
                            lst.add(crExWR);
                        }
                    }
                    if(ac.WC_Collection_Point_Allowed__c){
                        lst.add(collpnt);
                    }
                    if(ac.WC_Voucher_Allowed__c){
                        lst.add(vreq);
                    }
                    if(ac.WC_Repair__c){
                        lst.add(repreq);
                    }
                    if(ac.WC_Transport__c){
                        lst.add(transport);
                    }
                    if(ac.WC_Refund_Allowed__c){
                        lst.add(refund);
                    }
                    configcntries.add(ac.WC_Country__c);
                    
                    templst.addAll(new List<String>(lst));
                }
                
                claimOptions.put(ac.id,templst);
            }
        }
        
        
        actwrapper.ClaimTypeOptions = claimOptions;
        actwrapper.SoldToAccount = soldToAct.size()!=0 ? soldToAct[0]: null;
        actwrapper.SoldToRecordType = soldToAct.size()!=0 ? soldToAct[0].RecordType.Name: null;
        actwrapper.ShiptoInfo = shiptoNclaimerInfo;
        actwrapper.ActVsConfigCountries = configcntries;
        actwrapper.LoggedUser= usr;
        actwrapper.AYS = ays;
        return actwrapper;
    }
    
    @AuraEnabled
    public static String updateClaim(String claimID , claimWrapper cl, String claimstatus){
        
        boolean ays;
        User usr  = [SELECT Id,ContactId FROM User WHERE Id=: userinfo.getuserid()];
        ays = usr.ContactId != null;
        if(claimID != null){
            WC_Claim__c clm = new WC_Claim__c(Id = claimID);
            Boolean isChange = false;
            clm.id = claimID;
            
            if(cl.MSPCalloutResponse == false || cl.janrainCalloutResponse == false){
                clm.WC_status__c = 'Wait';
                if(cl.MSPCalloutResponse == false){
                    clm.WC_CalloutError__c = cl.MSPCalloutError;
                }
                else{
                    clm.WC_CalloutError__c = cl.janrainCalloutError;
                }
            }
            else{
                if(claimstatus != null && claimstatus =='Savecalled'){
                    clm.WC_status__c = 'Draft';
                }
                else{
                    clm.WC_status__c = 'Submitted';
                }
            }
            if( cl.ShiptoId != clm.WC_Dealer_Ship_To_Identification__c){
                clm.WC_Dealer_Ship_To_Identification__c = cl.ShiptoId  == ''? null : cl.ShiptoId;
                isChange = true;
            }
            if(cl.SoldToId != clm.WC_Dealer_Sold_To_Identification__c){
                clm.WC_Dealer_Sold_To_Identification__c = cl.SoldToId  == ''? null : cl.SoldToId;
                isChange = true;
            }
            if(cl.ClaimerId != null && cl.ClaimerId != clm.Account__c){
                clm.Account__c = cl.ClaimerId  == ''? null : cl.ClaimerId;
                isChange = true;
            }
            if(cl.isCommunityUser){
                if(cl.BusinessPartnerClaimerId != clm.WC_Internal_Claimer_Acc__c){
                    clm.WC_Internal_Claimer_Acc__c = cl.BusinessPartnerClaimerId;
                    isChange = true;
                }
                if(cl.VendorSAP != clm.WC_Vendor_SAP_Identification__c){
                    clm.WC_Vendor_SAP_Identification__c = cl.VendorSAP;
                    isChange = true;
                }
            }
            
            if(cl.reference != null && cl.reference !=  clm.WC_Your_Reference__c){
                clm.WC_Your_Reference__c = cl.reference;
                isChange = true;
            }
            if(cl.typeofClaim != null && cl.typeofClaim !=  clm.WC_claimtype__c){
                clm.WC_claimtype__c = cl.typeofClaim;  
                isChange = true;
            }
            clm.wc_With_Return__c = cl.Withreturn;
            
            if(cl.product != null && cl.product != clm.WC_Product_Model__c){
                clm.WC_Product_Model__c = cl.product;
                isChange = true;
            }
            if(cl.serialNumber!= null && cl.serialNumber !=  clm.WC_Production_number__c){
                clm.WC_Production_number__c = cl.serialNumber;
                isChange = true;
            }
            if(cl.productionDate != null && cl.productionDate !=  clm.WC_Production_Date__c){
                clm.WC_Production_Date__c = cl.productionDate;
                isChange = true;
            }
            if(cl.serialNum != null && cl.serialNum !=  clm.WC_SR_Eval_Key__c){
                clm.WC_SR_Eval_Key__c = cl.serialNum;
                isChange = true;
            }
            if(cl.ServiceLocation != null && cl.ServiceLocation !=  clm.WC_Repair_Location__c){
                clm.WC_Repair_Location__c = cl.ServiceLocation;
                isChange = true;
            }
            clm.WC_Purchase_Date__c = cl.purchaseDate;
            if(cl.repairtype != null){
                if(cl.repairtype == 'None'){
                    clm.WC_Stock_Repair__c = null;
                }else{
                    clm.WC_Stock_Repair__c = cl.repairtype;
                }
                isChange = true;
            }
            if(cl.DOAConsumer != null && cl.DOAConsumer !=  clm.WC_Date_Received_From_Consumer__c){
                clm.WC_Date_Received_From_Consumer__c = cl.DOAConsumer;
                isChange = true;
            }
            if(cl.DOAServiceDesk != null && cl.DOAServiceDesk != clm.WC_Date_Received_by_repairer__c){
                clm.WC_Date_Received_by_repairer__c = cl.DOAServiceDesk;
                isChange = true;
            } 
            if(cl.isCommunityUser && cl.RepairCompDt != clm.WC_Repair_Completed_date__c){
                clm.WC_Repair_Completed_date__c = cl.RepairCompDt;
            }else{
                clm.WC_Repair_Completed_date__c = date.today(); //added later
            }
            
            
            if(cl.exbyproduct != null && cl.exbyproduct != clm.WC_Exchange_by_Product__c){
                clm.WC_Exchange_by_Product__c = cl.exbyproduct;
                isChange = true;
            } 
            if(cl.WC_12_CN_Number != null && cl.WC_12_CN_Number != clm.WC_12_CN_Number__c){
                clm.WC_12_CN_Number__c = cl.WC_12_CN_Number.replaceFirst('^0+', '');
            }
            if(cl.WC_12_CN_Number == null){
                clm.WC_12_CN_Number__c = null;
            }
            clm.WC_Return_Domain__c = cl.WC_Return_Domain;
            clm.WC_Credit_Domain__c = cl.WC_Credit_Domain;
            clm.WC_Product_Net_Price__c = cl.WC_Product_Net_Price;
            clm.WC_FCP_Plus_Price__c = cl.WC_FCP_Plus_Price;
            clm.WC_Availability_Date__c = cl.WC_Availability_Date;
            clm.WC_Availability_Quantity__c = cl.WC_Availability_Quantity;
            clm.WC_MSP_Response__c = cl.WC_MSP_Response;
            clm.WC_CoNQ_Margin_Correction_EUR__c = cl.WC_CoNQ_Margin_Correction_EUR; // Added for the Story 3949777
            
            if(cl.extendedWarranty != null && cl.extendedWarranty != clm.WC_Has_Extended_Warranty__c){
                clm.WC_Has_Extended_Warranty__c = cl.extendedWarranty;
                isChange = true;
            }
            if(cl.summary != null && cl.summary != clm.WC_Description__c){
                clm.WC_Description__c = cl.summary;
                isChange = true;
            }
            if(cl.qrsymptomId != clm.WC_Q_R_Symptom_Coding_Id__c){
                clm.WC_Q_R_Symptom_Coding_Id__c = cl.qrsymptomId== ''? null : cl.qrsymptomId;
                isChange = true;
            }
            if(cl.symptomCoding1 != clm.WC_Symptom_Code_1__c){
                clm.WC_Symptom_Code_1__c = cl.symptomCoding1== ''? null : cl.symptomCoding1;
                isChange = true;
            }
            if(cl.symptomCoding2 != clm.WC_Symptom_Code_2__c){
                clm.WC_Symptom_Code_2__c = cl.symptomCoding2 == ''? null : cl.symptomCoding2;
                isChange = true;
            }
            if(cl.symptomCoding3 != clm.WC_Symptom_Code_3__c){
                clm.WC_Symptom_Code_3__c = cl.symptomCoding3== ''? null : cl.symptomCoding3;
                isChange = true;
            }
            if(cl.warrantyEndDate != null && cl.warrantyEndDate != clm.WC_Extended_Warranty_Date__c){
                clm.WC_Extended_Warranty_Date__c = cl.warrantyEndDate;
                isChange = true;
            }
            if(cl.returnType != null && cl.returnType != clm.WC_Shipment__c){
                clm.WC_Shipment__c = cl.returnType;
                isChange = true;
            }
            if(cl.packagetype != null && cl.packagetype != clm.WC_Unit_of_measure__c){
                clm.WC_Unit_of_measure__c = cl.packagetype;
                isChange = true;
            }
            if(cl.weight != clm.WC_Weight__c){
                clm.WC_Weight__c = cl.weight;
                isChange = true;
            }
            
            // US-3510206
            if(cl.symptomCode != null && cl.symptomCode != clm.WC_Symptom__c){
                clm.WC_Symptom__c = cl.symptomCode;
                isChange = true;
            }
            if(cl.sectionCode != null && cl.sectionCode != clm.WC_Section__c){
                clm.WC_Section__c = cl.sectionCode;
                isChange = true;
            }
            if(cl.defectCode != null && cl.defectCode != clm.WC_Defect__c){
                clm.WC_Defect__c = cl.defectCode;
                isChange = true;
            }
            if(cl.repairCode != null && cl.repairCode != clm.WC_Repair__c){
                clm.WC_Repair__c = cl.repairCode;
                isChange = true;
            }
            if(cl.conditionCode != null && cl.conditionCode != clm.WC_Condition__c){
                clm.WC_Condition__c = cl.conditionCode;
                isChange = true;
            }
            
            if(cl.BatchIdentification != clm.WC_Batch_Identification__c){
                clm.WC_Batch_Identification__c = cl.BatchIdentification == ''? null : cl.BatchIdentification;
                isChange = true;
            }
            if(cl.ClaimIdentification != clm.WC_Claim_Id__c){
                clm.WC_Claim_Id__c = cl.ClaimIdentification == ''? null : cl.ClaimIdentification;
                isChange = true;
            }
            if(cl.typeofClaim == 'E' || cl.typeofClaim == '1' || cl.typeofClaim == 'A'){
                clm.WC_NTF_Check__c = ntfCheck(cl.isCommunityUser,cl.BusinessPartnerClaimerId);
            }else{
                clm.WC_NTF_Check__c = ntfCheck(cl.isCommunityUser, cl.ClaimerId);
            }
            // consumer
            
            if(cl.ConName != clm.WC_Consumer_Name__c){
                clm.WC_Consumer_Name__c = cl.ConName == ''? null : cl.ConName;
                isChange = true;
            }
            if(cl.ConAddress != clm.WC_Consumer_Address__c){
                clm.WC_Consumer_Address__c = cl.ConAddress == ''? null : cl.ConAddress;
                isChange = true;
            }
            if(cl.ConPincode != clm.WC_Consumer_Zip_Code__c){
                clm.WC_Consumer_Zip_Code__c = cl.ConPincode == ''? null : cl.ConPincode;
                isChange = true;
            }
            
            if(cl.ConCountry != clm.WC_Consumer_Country__c){
                clm.WC_Consumer_Country__c = cl.ConCountry == ''? null : cl.ConCountry;
                isChange = true;
            }
            if(cl.ConCity != clm.WC_Consumer_City__c){
                clm.WC_Consumer_City__c = cl.ConCity == ''? null : cl.ConCity;
                isChange = true;
            }
            if(cl.ConPhone != clm.WC_Consumer_Phone_Number__c){
                clm.WC_Consumer_Phone_Number__c = cl.ConPhone == ''? null : cl.ConPhone;
                isChange = true;
            }
            if(cl.ConEmail != clm.WC_Consumer_EmailAddr__c){
                clm.WC_Consumer_EmailAddr__c = cl.ConEmail == ''? null : cl.ConEmail;
                isChange = true;
            }
            if(cl.ConExtended != clm.WC_Extended_Warranty_Identification__c){
                clm.WC_Extended_Warranty_Identification__c = cl.ConExtended == ''? null : cl.ConExtended;
                isChange = true;
            }
            if((clm.WC_Extended_Warranty_Identification__c == null && ays) || (clm.WC_Consumer_EmailAddr__c == null && !ays)){
                clm.WC_Has_Extended_Warranty__c = false;
                clm.WC_Extended_Warranty_Date__c = null;
            }
            if(cl.WC_Associated_Product_Group_id != clm.WC_Associated_Product_Group_id__c){
                clm.WC_Associated_Product_Group_id__c = cl.WC_Associated_Product_Group_id == ''? null : cl.WC_Associated_Product_Group_id;
                isChange = true;
            }
            if(cl.WC_Associated_Product_Group_Vendor != clm.WC_Associated_Product_Group_Vendor__c){
                clm.WC_Associated_Product_Group_Vendor__c = cl.WC_Associated_Product_Group_Vendor == ''? null : cl.WC_Associated_Product_Group_Vendor;
                isChange = true;
            }
            if(cl.VoucherNumber != clm.WC_Voucher_Identification__c){
                clm.WC_Voucher_Identification__c = cl.VoucherNumber;
                isChange = true;
            }
            
            // selling ship to
            
            if(cl.SellingShipToName != clm.WC_Selling_Dealer_Ship_To_Name__c){
                clm.WC_Selling_Dealer_Ship_To_Name__c = cl.SellingShipToName==''? null : cl.SellingShipToName;
                isChange = true;
            }
            if(cl.SellingShipToSAP != clm.WC_Selling_Dealer_Ship_To_Identification__c){
                clm.WC_Selling_Dealer_Ship_To_Identification__c = cl.SellingShipToSAP ==''? null : cl.SellingShipToSAP;
                isChange = true;
            }
            if(cl.SellingShipToAddress != clm.WC_Selling_Dealer_Ship_To_Address__c){
                clm.WC_Selling_Dealer_Ship_To_Address__c = cl.SellingShipToAddress ==''? null : cl.SellingShipToAddress;
                isChange = true;
            }
            if(cl.SellingShipToZipCode != clm.WC_Selling_Dealer_Ship_To_Zip_Code__c){
                clm.WC_Selling_Dealer_Ship_To_Zip_Code__c = cl.SellingShipToZipCode ==''? null : cl.SellingShipToZipCode;
                isChange = true;
            }
            if(cl.SellingShipToCity != clm.WC_Selling_Dealer_Ship_To_City__c){
                clm.WC_Selling_Dealer_Ship_To_City__c = cl.SellingShipToCity ==''? null : cl.SellingShipToCity;
                isChange = true;
            }
            if(cl.SellingShipToCountry != clm.WC_Selling_Dealer_Ship_To_Country__c){
                clm.WC_Selling_Dealer_Ship_To_Country__c = cl.SellingShipToCountry ==''? null : cl.SellingShipToCountry;
                isChange = true;
            }
            // selling sold to
            if(cl.SellingSoldToName != clm.WC_Selling_Dealer_Sold_To_Name__c){
                clm.WC_Selling_Dealer_Sold_To_Name__c = cl.SellingSoldToName ==''? null : cl.SellingSoldToName;
                isChange = true;
            }
            if(cl.SellingSoldToSAP != clm.WC_Selling_Dealer_Sold_To_Identification__c){
                clm.WC_Selling_Dealer_Sold_To_Identification__c = cl.SellingSoldToSAP ==''? null : cl.SellingSoldToSAP;
                isChange = true;
            }
            if(cl.SellingSoldToAddress != clm.WC_Selling_Dealer_Sold_To_Address__c){
                clm.WC_Selling_Dealer_Sold_To_Address__c = cl.SellingSoldToAddress ==''? null : cl.SellingSoldToAddress;
                isChange = true;
            }
            if(cl.SellingSoldToZipCode != clm.WC_Selling_Dealer_Sold_To_Zip_Code__c){
                clm.WC_Selling_Dealer_Sold_To_Zip_Code__c = cl.SellingSoldToZipCode ==''? null : cl.SellingSoldToZipCode;
                isChange = true;
            }
            if(cl.SellingSoldToCity != clm.WC_Selling_Dealer_Sold_To_City__c){
                clm.WC_Selling_Dealer_Sold_To_City__c = cl.SellingSoldToCity ==''? null : cl.SellingSoldToCity;
                isChange = true;
            }
            if(cl.SellingSoldToCountry != clm.WC_Selling_Dealer_Sold_To_Country__c){
                clm.WC_Selling_Dealer_Sold_To_Country__c = cl.SellingSoldToCountry ==''? null : cl.SellingSoldToCountry;
                isChange = true;
            }
            
            try{
                if(isChange = true){
                    try{
                        update clm; 
                    }
                    catch(exception ex){
                        system.debug('Error : '+ex.getMessage());
                        system.debug('Stack Trace 1: '+ex.getStackTraceString());
                    }
                    
                    if (cl.spareParts != null && !cl.spareParts.isEmpty()) {
                        List<WC_Claim_Repair_Data__c> sparePartsListInsert = new List<WC_Claim_Repair_Data__c>();
                        List<WC_Claim_Repair_Data__c> sparePartsListUpdate = new List<WC_Claim_Repair_Data__c>();
                        
                        for (SparePartWrapper sp : cl.spareParts) {
                            WC_Claim_Repair_Data__c claimRepairData = new WC_Claim_Repair_Data__c();
                            claimRepairData.WC_Claims__c = clm.Id; 
                            claimRepairData.WC_Spare_Part__c = sp.PartNumberAPI;
                            claimRepairData.WC_Spare_Part_Number__c = sp.PartNumber;
                            claimRepairData.WC_Description__c = sp.PartNumberDes;
                            claimRepairData.WC_Quantity__c = sp.Quantity;
                            claimRepairData.WC_Position_Identification__c = sp.Position;
                            claimRepairData.WC_Section__c = sp.Section;
                            claimRepairData.WC_Defect__c = sp.Defect;
                            claimRepairData.WC_Repair__c = sp.Repair;
                            claimRepairData.WC_Claimable__c = sp.claimable;
                            claimRepairData.WC_Price_Sales_Area__c =sp.PriceSalesArea;
                            claimRepairData.CurrencyIsoCode =sp.CurrencyIsoCode;
                            if(sp.ClaimRepairId != null){
                                claimRepairData.Id = sp.ClaimRepairId;
                                sparePartsListUpdate.add(claimRepairData);
                            }else{
                                sparePartsListInsert.add(claimRepairData);
                            }
                            
                        }
                        // Insert all Spare Part records
                        if (!sparePartsListInsert.isEmpty()) {
                            insert sparePartsListInsert;
                        }
                        // Update all Spare Part records
                        if (!sparePartsListUpdate.isEmpty()) {
                            update sparePartsListUpdate;
                        }
                    }
                    return 'Success';
                }
                else {
                    return '';
                }                
            }
            catch(exception e){
                WC_ErrorLoggerClass.createErrorLog('WCMS','Edit','WC_claimscreen_utlityClass',e,'',clm.id,'Claim Screen UI');
                return e.getMessage()+' '+e.getStackTraceString();
            }
        }else{
            WC_claimscreen_utlityClass.saveClaim(cl);
        }
        return null;
    }
    
    @AuraEnabled
    public static WC_Claim__c editClaim(String cid){
        WC_Claim__c clm = [SELECT Id, WC_Product_Model__r.Name,Name, CreatedById,WC_Product_Model__r.WC_Product_Group__c,WC_status__c,WC_Dealer_Ship_To_Identification__c,WC_Dealer_Sold_To_Identification__c,
                           Account__c,WC_Your_Reference__c,WC_claimtype__c,wc_With_Return__c,WC_Product_Model__c,WC_Production_number__c,WC_Production_Date__c,WC_12_CN_Number__c,WC_SR_Eval_Key__c,
                           WC_Purchase_Date__c,WC_Stock_Repair__c,WC_Date_Received_From_Consumer__c,WC_Date_Received_by_repairer__c,WC_Repair_Completed_date__c,WC_Dealer_Ship_To_Identification__r.Name,
                           WC_Exchange_by_Product__c,WC_Has_Extended_Warranty__c,WC_Extended_Warranty_Identification__c,WC_Summary__c,WC_Product_Model__r.Business_Group_Code__c,
                           WC_Associated_Product_Group_Vendor__c,WC_Associated_Product_Group_id__c,WC_Description__c,
                           WC_Q_R_Symptom_Coding_Id__c,WC_Shipment__c, WC_Package_Type__c, WC_Pickup_Date__c, WC_Pickup_Time__c, WC_Weight__c, WC_Value__c, WC_of_Units__c,WC_Voucher_Identification__c,
                           WC_Return_Domain__c, WC_Credit_Domain__c, WC_Product_Net_Price__c, WC_FCP_Plus_Price__c, WC_Availability_Date__c, WC_Availability_Quantity__c, WC_MSP_Response__c,
                           WC_Symptom__c,WC_Section__c,WC_Defect__c,WC_Repair__c,WC_Condition__c,WC_Batch_Identification__c,WC_Claim_Id__c,WC_Exchange_by_Product__r.Name,
                           WC_Consumer_Name__c,WC_Consumer_Address__c,WC_Consumer_Zip_Code__c,WC_Consumer_Country__c,WC_Consumer_City__c,WC_Consumer_Phone_Number__c,WC_Consumer_EmailAddr__c,
                           WC_Selling_Dealer_Ship_To_Identification__c,WC_Selling_Dealer_Ship_To_Address__c,WC_Selling_Dealer_Ship_To_City__c,WC_Selling_Dealer_Ship_To_Country__c,
                           WC_Selling_Dealer_Ship_To_Zip_Code__c,WC_Repair_Location__c,WC_Selling_Dealer_Ship_To_Name__c,
                           WC_Selling_Dealer_Sold_To_Identification__c,WC_Selling_Dealer_Sold_To_Address__c,WC_Selling_Dealer_Sold_To_City__c,WC_Selling_Dealer_Sold_To_Country__c,
                           WC_Selling_Dealer_Sold_To_Zip_Code__c,WC_Internal_Claimer_Acc__c,WC_Vendor_SAP_Identification__c,WC_Selling_Dealer_Sold_To_Name__c,
                           WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c,WC_Dealer_Ship_To_Identification__r.WC_Home_Address__c,
                           WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,WC_CoNQ_Margin_Correction_EUR__c,
                           WC_Dealer_Sold_To_Identification__r.WC_Home_Address__c,WC_Dealer_Sold_To_Identification__r.Name,
                           (SELECT Id,WC_Spare_Part__c,WC_Price_Sales_Area__c,WC_Price_Sales_Area__r.WC_Description__c,WC_Spare_Part__r.Name,WC_Claimable__c,
                            WC_Quantity__c,WC_Repair__c, WC_Position_Identification__c,WC_Section__c,WC_Defect__c FROM Claim_Repair_Data__r),
                           (SELECT Id,WC_Quantity__c,WC_Charging_Type__c,WC_Unit_Price__c FROM ClaimAddCostCategory__r)
                           FROM  WC_Claim__c WHERE Id=:cid];  // Added 'WC_MSP_Response__c' for the Story 3486279
        return clm;
    }
    
    @AuraEnabled
    public static WC_Claim__c saveClaim(claimWrapper cl){
        System.debug('## cl==>'+cl);
        WC_Claim__c clm = new WC_Claim__c();
        clm.WC_status__c = 'Draft';        
        clm.WC_Dealer_Sold_To_Identification__c = cl.SoldToId;
        clm.WC_Dealer_Sold_To_Name__c = cl.soldtoName;
        clm.WC_Dealer_Sold_to_Address__c = cl.SoldtoStreet;
        clm.WC_Dealer_Sold_to_City__c = cl.SoldtoCity;
        clm.WC_Dealer_Sold_to_Country__c = cl.SoldtoCountry;
        clm.WC_Dealer_Sold_To_Zip_Code__c = cl.SoldtoZipCode;
        
        clm.WC_Dealer_Ship_To_Identification__c = cl.ShiptoId;
        clm.Account__c = cl.ClaimerId;
        clm.WC_Your_Reference__c = cl.reference;
        clm.WC_claimtype__c = cl.typeofClaim;  
        
        clm.wc_With_Return__c = boolean.valueof(cl.Withreturn);
        clm.WC_Product_Model__c = cl.product;
        clm.WC_Production_number__c = cl.serialNumber;
        clm.WC_SR_Eval_Key__c = cl.serialNum;
        clm.WC_Production_Date__c = cl.productionDate;
        clm.WC_Purchase_Date__c = cl.purchaseDate;
        if(cl.repairtype != null){
            if(cl.repairtype == 'None'){
                clm.WC_Stock_Repair__c = null;
            }else{
                clm.WC_Stock_Repair__c = cl.repairtype;
            }
        }
        clm.WC_Repair_Location__c = cl.ServiceLocation;
        clm.WC_Date_Received_From_Consumer__c = cl.DOAConsumer;
        clm.WC_Date_Received_by_repairer__c = cl.DOAServiceDesk; //updated
        clm.WC_Voucher_Identification__c = cl.VoucherNumber; //updated
        clm.WC_Exchange_by_Product__c = cl.exbyproduct;
        if(cl.extendedWarranty != null){
            clm.WC_Has_Extended_Warranty__c = cl.extendedWarranty ;
        }
        if(cl.warrantyEndDate != null){
            clm.WC_Extended_Warranty_Date__c = cl.warrantyEndDate ;
        }
        clm.WC_Repair_Completed_date__c = cl.RepairCompDt;
        clm.WC_Internal_Claimer_Acc__c = cl.BusinessPartnerClaimerId;
        clm.WC_Vendor_SAP_Identification__c = cl.VendorSAP;
        
        clm.WC_Claimer_Id__c = cl.claimer_id;
        clm.WC_Claimant_Address__c = cl.claimeraddress;
        clm.WC_Description__c = cl.summary;
        clm.WC_Q_R_Symptom_Coding_Id__c = cl.qrsymptomId;
        clm.WC_Symptom_Code_1__c = cl.symptomCoding1;
        clm.WC_Symptom_Code_2__c = cl.symptomCoding2;
        clm.WC_Symptom_Code_3__c = cl.symptomCoding3;
        clm.Name = 'ClaimFromUI';
        if(!cl.isCommunityUser){
            clm.WC_Claim_Origin__c = 'Service Desk'; //this to be changed to claim origin//
        }else{
            clm.WC_Claim_Origin__c = 'Screen';
        }
        clm.WC_Shipment__c = cl.returnType;
        if(cl.WC_12_CN_Number != null ){
            clm.WC_12_CN_Number__c = cl.WC_12_CN_Number.replaceFirst('^0+', '');
        }
        
        clm.WC_Return_Domain__c = cl.WC_Return_Domain;
        clm.WC_Credit_Domain__c = cl.WC_Credit_Domain;     
        clm.WC_Product_Net_Price__c = cl.WC_Product_Net_Price;        
        clm.WC_FCP_Plus_Price__c = cl.WC_FCP_Plus_Price;   
        clm.WC_Availability_Date__c = cl.WC_Availability_Date;        
        clm.WC_Availability_Quantity__c = cl.WC_Availability_Quantity;
        clm.WC_MSP_Response__c = cl.WC_MSP_Response; // Added for the Story 3486279
        clm.WC_CoNQ_Margin_Correction_EUR__c = cl.WC_CoNQ_Margin_Correction_EUR; // Added for the Story 3949777
        //US-3510206
        clm.WC_Symptom__c = cl.symptomCode;
        clm.WC_Section__c=cl.sectionCode;
        clm.WC_Defect__c = cl.defectCode;
        clm.WC_Repair__c = cl.repairCode;
        clm.WC_Condition__c = cl.conditionCode;
        
        
        clm.WC_Batch_Identification__c = cl.BatchIdentification;
        clm.WC_Claim_Id__c = cl.ClaimIdentification;
        clm.WC_Extended_Warranty_Identification__c = cl.ConExtended;
        if(cl.typeofClaim == 'E' || cl.typeofClaim == '1' || cl.typeofClaim == 'A'){
            clm.WC_NTF_Check__c = ntfCheck(cl.isCommunityUser,cl.BusinessPartnerClaimerId);
        }else{
            clm.WC_NTF_Check__c = ntfCheck(cl.isCommunityUser, cl.ClaimerId);
        }
        
        clm.WC_Consumer_Name__c=cl.ConName;
        clm.WC_Consumer_Address__c = cl.ConAddress;
        clm.WC_Consumer_Zip_Code__c = cl.ConPincode;
        clm.WC_Consumer_Country__c = cl.ConCountry;
        clm.WC_Consumer_City__c = cl.ConCity;
        clm.WC_Consumer_Phone_Number__c = cl.ConPhone;
        clm.WC_Consumer_EmailAddr__c = cl.ConEmail;
        
        // selling 
        clm.WC_Selling_Dealer_Ship_To_Name__c = cl.SellingShipToName;
        clm.WC_Selling_Dealer_Ship_To_Address__c = cl.SellingShipToAddress;
        clm.WC_Selling_Dealer_Ship_To_Zip_Code__c = cl.SellingShipToZipCode;
        clm.WC_Selling_Dealer_Ship_To_City__c = cl.SellingShipToCity;
        clm.WC_Selling_Dealer_Ship_To_Country__c = cl.SellingShipToCountry;
        clm.WC_Selling_Dealer_Ship_To_Identification__c = cl.SellingShipToSAP;
        
        clm.WC_Selling_Dealer_Sold_To_Name__c = cl.SellingSoldToName;
        clm.WC_Selling_Dealer_Sold_To_Address__c = cl.SellingSoldToAddress;
        clm.WC_Selling_Dealer_Sold_To_Zip_Code__c = cl.SellingSoldToZipCode;
        clm.WC_Selling_Dealer_Sold_To_City__c = cl.SellingSoldToCity;
        clm.WC_Selling_Dealer_Sold_To_Country__c = cl.SellingSoldToCountry;
        clm.WC_Selling_Dealer_Sold_To_Identification__c = cl.SellingSoldToSAP;
        
        
        clm.WC_Associated_Product_Group_id__c = cl.WC_Associated_Product_Group_id;
        clm.WC_Associated_Product_Group_Vendor__c = cl.WC_Associated_Product_Group_Vendor;
        
        
        if(cl.packageType != null){
            clm.WC_Unit_of_measure__c = cl.packageType;       
        }
        if( cl.weight != null){
            clm.WC_Weight__c = cl.weight;
        }
        try{
            insert clm ;
            Boolean isSafety = false;
            
            
            return clm;
            
        }
        catch(exception e){
            WC_ErrorLoggerClass.createErrorLog('WCMS','Save','WC_claimscreen_utlityClass',e,'',clm.id,'Claim Screen UI');
            system.debug('error '+e.getMessage());
            return null;
        }
    }
    
    @AuraEnabled
    public static List<WC_Claim_Additional_Cost_Category__c> saveCostCategories(List<additonalcostWrapper> acclst, string claimid,string mthd){
        List<WC_Claim_Additional_Cost_Category__c> wccstlst = new List<WC_Claim_Additional_Cost_Category__c>();
        List<WC_Claim_Additional_Cost_Category__c> wccstlstInsert = new List<WC_Claim_Additional_Cost_Category__c>();
        List<WC_Claim_Additional_Cost_Category__c> wccstlstUpdate = new List<WC_Claim_Additional_Cost_Category__c>();
        List<WC_Claim_Additional_Cost_Category__c> wccstlstDelete = new List<WC_Claim_Additional_Cost_Category__c>();
        for(integer i=0;i<acclst.size();i++){
            WC_Claim_Additional_Cost_Category__c accat = new WC_Claim_Additional_Cost_Category__c();
            if(acclst[i].Id != null){
                accat.Id = acclst[i].Id;
            }
            if(acclst[i].Id == null){
                accat.WC_Claims__c = claimid;
            }
            accat.WC_Quantity__c = acclst[i].WC_Quantity;
            accat.WC_Charging_Type__c= acclst[i].WC_Additional_Cost_Category;
            accat.WC_Unit_Price__c = acclst[i].WC_Charging_Amount_Per_Unit;
            accat.CurrencyIsoCode = acclst[i].CurrencyIsoCode;
            if(acclst[i].Id != null && acclst[i].WC_Quantity > 0){
                wccstlstUpdate.add(accat);
            }else if(acclst[i].Id == null && acclst[i].WC_Quantity > 0){
                wccstlstInsert.add(accat);
            }else{
                if (acclst[i].Id != null){
                wccstlstDelete.add(accat);
                }
            }
        }
        
        if(wccstlstInsert != null && !wccstlstInsert.isEmpty() ){
            insert wccstlstInsert;
        }
        if(wccstlstUpdate != null && !wccstlstUpdate.isEmpty()){
            update wccstlstUpdate;
        }
        if(wccstlstDelete != null && !wccstlstDelete.isEmpty()){
            delete wccstlstDelete;
        }
        return wccstlst;
    }
    
    public class ClaimWrapper {
        @AuraEnabled public String SoldToId { get; set; }
        @AuraEnabled public String soldtoName { get; set; }
        @AuraEnabled public String SoldtoStreet { get; set; }
        @AuraEnabled public String SoldtoCity { get; set; }
        @AuraEnabled public String SoldtoCountry { get; set; }
        @AuraEnabled public String SoldtoZipCode { get; set; }
        
        @AuraEnabled public String ShiptoId { get; set; }
        @AuraEnabled public String shiptoName { get; set; }
        @AuraEnabled public String ShiptoStreet { get; set; }
        @AuraEnabled public String ShiptoCity { get; set; }
        @AuraEnabled public String ShiptoCountry { get; set; }
        @AuraEnabled public String ShiptoZipCode { get; set; }
        
        @AuraEnabled public String ClaimerId { get; set; }
        @AuraEnabled public String BusinessPartnerClaimerId { get; set; }
        @AuraEnabled public String VendorSAP { get; set; }
        @AuraEnabled public String claimer_id { get; set; }
        @AuraEnabled public String claimeraddress { get; set; }
        
        @AuraEnabled public String typeofClaim { get; set; }
        @AuraEnabled public boolean Withreturn { get; set; }
        @AuraEnabled public String reference { get; set; }
        @AuraEnabled public boolean consentsurvey { get; set; }
        
        @AuraEnabled public String product { get; set; }
        @AuraEnabled public String serialNumber { get; set; }
        @AuraEnabled public date productionDate { get; set; }
        @AuraEnabled public String serialNum { get; set; }
        @AuraEnabled public date purchaseDate { get; set; }
        @AuraEnabled public String repairtype { get; set; }
        @AuraEnabled public String ServiceLocation { get; set; }
        @AuraEnabled public date DOAConsumer { get; set; }
        @AuraEnabled public date DOAServiceDesk { get; set; }
        @AuraEnabled public date RepairCompDt { get; set; }
        @AuraEnabled public String exbyproduct { get; set; }
        @AuraEnabled public String VoucherNumber { get; set; }
        
        @AuraEnabled public String exIdentification { get; set; }
        @AuraEnabled public boolean extendedWarranty { get; set; }
        @AuraEnabled public String qrsymptomId { get; set; }
        @AuraEnabled public String symptomCoding1 { get; set; }
        @AuraEnabled public String symptomCoding2 { get; set; }
        @AuraEnabled public String symptomCoding3 { get; set; }
        @AuraEnabled public String summary { get; set; }
        @AuraEnabled public date warrantyEndDate { get; set; }
        
        @AuraEnabled public String returnType { get; set; }
        @AuraEnabled public decimal weight { get; set; }
        @AuraEnabled public String packageType { get; set; } 
        
        @AuraEnabled public String WC_Return_Domain { get; set; } 
        @AuraEnabled public String WC_Credit_Domain { get; set; } 
        @AuraEnabled public Decimal WC_Product_Net_Price { get; set; } 
        @AuraEnabled public Decimal WC_FCP_Plus_Price { get; set; } 
        @AuraEnabled public Date WC_Availability_Date { get; set; } 
        @AuraEnabled public Decimal WC_Availability_Quantity { get; set; }
        @AuraEnabled public String WC_MSP_Response { get; set; } // Added for the Story 3486279
        @AuraEnabled public Decimal WC_CoNQ_Margin_Correction_EUR {get;set;} // Added for the Story 3949777
        
        @AuraEnabled public boolean MSPCalloutResponse { get; set; } 
        @AuraEnabled public string MSPCalloutError { get; set; } 
        
        @AuraEnabled public boolean janrainCalloutResponse { get; set; } 
        @AuraEnabled public string janrainCalloutError { get; set; } 
        @AuraEnabled public string WC_12_CN_Number {get ; set;}
        @AuraEnabled public List<SparePartWrapper> spareParts { get; set; }
        @AuraEnabled public List<WC_Price_Sales_Area__c> priceSalesAreaList { get; set; }
        //US-3510206
        @AuraEnabled public String symptomCode { get; set; }
        @AuraEnabled public String sectionCode { get; set; }
        @AuraEnabled public String defectCode { get; set; }
        @AuraEnabled public String repairCode { get; set; }
        @AuraEnabled public String conditionCode { get; set; }
        
        @AuraEnabled public String BatchIdentification { get; set; }
        @AuraEnabled public String ClaimIdentification { get; set; }
        
        @AuraEnabled public String ConsumerType { get; set; }
        @AuraEnabled public String ConName { get; set; }
        @AuraEnabled public String ConAddress { get; set; }
        @AuraEnabled public String ConPincode { get; set; }
        @AuraEnabled public String ConCountry { get; set; }
        @AuraEnabled public String ConCity { get; set; }
        @AuraEnabled public String ConEmail { get; set; }
        @AuraEnabled public String ConPhone { get; set; }
        @AuraEnabled public String ConExtended { get; set; }
        @AuraEnabled public Boolean isCommunityUser { get; set; }
        
        @AuraEnabled public String SellingSoldToName { get; set; }
        @AuraEnabled public String SellingSoldToSAP { get; set; }
        @AuraEnabled public String SellingSoldToAddress { get; set; }
        @AuraEnabled public String SellingSoldToZipCode { get; set; }
        @AuraEnabled public String SellingSoldToCity { get; set; }
        @AuraEnabled public String SellingSoldToCountry { get; set; }
        
        @AuraEnabled public String SellingShipToName { get; set; }
        @AuraEnabled public String SellingShipToSAP { get; set; }
        @AuraEnabled public String SellingShipToAddress { get; set; }
        @AuraEnabled public String SellingShipToZipCode { get; set; }
        @AuraEnabled public String SellingShipToCity { get; set; }
        @AuraEnabled public String SellingShipToCountry { get; set; }
        
        @AuraEnabled public String WC_Associated_Product_Group_id { get; set; }
        @AuraEnabled public String WC_Associated_Product_Group_Vendor { get; set; }
        
    }
    
    public class SparePartWrapper {
        @AuraEnabled public Id ClaimRepairId { get; set; }
        @AuraEnabled public Id PartNumberAPI { get; set; }
        @AuraEnabled public Id PriceSalesArea { get; set; }
        @AuraEnabled public Boolean claimable { get; set; }
        @AuraEnabled public Decimal Quantity { get; set; }
        @AuraEnabled public String PartNumber { get; set; }
        @AuraEnabled public String PartNumberDes { get; set; }
        @AuraEnabled public String Position { get; set; }
        @AuraEnabled public String Section { get; set; }
        @AuraEnabled public String Defect { get; set; }
        @AuraEnabled public String Repair { get; set; }
        @AuraEnabled public String CurrencyIsoCode { get; set; }
    }
    
    public class additonalcostWrapper{
        @AuraEnabled public String Id { get; set; }
        @AuraEnabled public String WC_Associated_Product_Group { get; set; }
        @AuraEnabled public Integer WC_Max_No_of_Units { get; set; }
        @AuraEnabled public String WC_Additional_Cost_Category { get; set; }
        @AuraEnabled public String CurrencyIsoCode { get; set; }
        @AuraEnabled public Decimal WC_Charging_Amount_Per_Unit { get; set; }
        @AuraEnabled public Integer WC_Quantity { get; set; }
    }
    
    // used in wcClaimConsumer2 Component
    // Added by : Thanusha Malave
    @AuraEnabled(cacheable=true)
    public static List<Q_R_Symptom_Coding__c> getQRSymptomCodingRecords(Id masterProduct) {
        if(masterProduct != null){
            Master_Product__c masterProductRecord = [SELECT Id, Main_Article_Group_Code__c FROM Master_Product__c 
                                                     WHERE Id = :masterProduct LIMIT 1];
            return [SELECT Id, Id__c, Name, Code_1__c, Code_2__c, Code_3__c, Language__c, Next_Action__c, Product_Category_Name__c, 
                    Rationale__c, Additional_Information__c, IsActive__c, Main_Article_Group_Code__c 
                    FROM Q_R_Symptom_Coding__c 
                    WHERE Main_Article_Group_Code__c = :masterProductRecord.Main_Article_Group_Code__c
                    AND IsActive__c = TRUE 
                    AND Language__c = 'en_US'  
                    LIMIT 50000];
        }
        return null;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Q_R_Symptom_Coding__c> getQRSymptomCodingWithMAGC(String magc) {
        return [SELECT Id, Id__c, Name, Code_1__c, Code_2__c, Code_3__c, Language__c, Next_Action__c, Product_Category_Name__c, 
                Rationale__c, Additional_Information__c, IsActive__c, Main_Article_Group_Code__c 
                FROM Q_R_Symptom_Coding__c 
                WHERE Main_Article_Group_Code__c = :magc
                AND IsActive__c = TRUE 
                AND Language__c = 'en_US'  
                LIMIT 50000];
    }
    
    @AuraEnabled(cacheable=true)
    public static Q_R_Symptom_Coding__c editSymptomCoding (String qRid) {
        Q_R_Symptom_Coding__c qrcode = [SELECT Id, Id__c, Name, Code_1__c, Code_2__c, Code_3__c, Language__c, Next_Action__c, Product_Category_Name__c, 
                                        Rationale__c, Additional_Information__c, IsActive__c, Main_Article_Group_Code__c 
                                        FROM Q_R_Symptom_Coding__c WHERE Id =: qRid];
        return qrcode;
    }
    
    // used in wcClaimClaimedProduct2
    @AuraEnabled
    public static Master_Product__c msterproductDetails (String productId){
        Master_Product__c mp = [SELECT id,WC_Claimable__c, BP_EAN_Number__c, ExtendedWarranty__c, Name, Product_Division_Code__c, 
                                Product_Division_Name__c, Product_Name__c, WC_International_Article_Number_EAN_UPC__c, Business_Group_Code__c,
                                WC_Material_Number__c, WC_Model_Number__c,WC_Product_Group__r.Name,WC_Product_Group__c 
                                FROM Master_Product__c WHERE Id =: productId];
        return mp;
    }
    
    @AuraEnabled(cacheable=true)
    public static String fetchJanrainConsumerData(String email, String productName) {
        return JSON.serialize(WC_JanRainData.invokeJanRainFromUI(email,productName));
    }
    @AuraEnabled(cacheable=true)
    public static String makeHttpCallout(String contractNo, String productName) {
        return JSON.serialize(WC_JanRainDataForContractNo.makeHttpCallout(contractNo,productName));
    }
    
    public class AccountWrapper{
        @AuraEnabled public Account SoldToAccount { get; set; }
        @AuraEnabled public String SoldToRecordType { get; set; }
        @AuraEnabled public List<Account> ShiptoInfo { get; set; }
        @AuraEnabled public List<String> ActVsConfigCountries {get; set;}
        @AuraEnabled public boolean AYS {get; set;}
        @AuraEnabled public Map<String,List<String>> ClaimTypeOptions { get; set; }
        @AuraEnabled public User LoggedUser { get; set; }
    }
    
    
    @AuraEnabled
    public static List<WC_Additional_Cost_Category__c> fecthaddcostcategory(string prdgpId){
        LIST<WC_Additional_Cost_Category__c> add = [SELECT id,WC_Associated_Product_Group__r.WC_Claimer_Account__r.Name,WC_Max_No_of_Units__c,CurrencyIsoCode,
                                                    WC_Additional_Cost_Category__c,WC_Charging_Amount_Per_Unit__c  FROM WC_Additional_Cost_Category__c 
                                                    WHERE WC_Associated_Product_Group__c =:prdgpId];
        return add;
    }
    
    // Added by Thanusha: used for SpareParts
    /**
    @description start
    @description start Execute method to query price sales area records
    @param BC
    @return Database.QueryLocator
    */
    @AuraEnabled(cacheable=true)
    public static List<WC_Price_Sales_Area__c> getPriceSalesAreas(String claimOriginCountry, String searchKey) {
        List<WC_Price_Sales_Area__c> priceSalesRecords= new List<WC_Price_Sales_Area__c>();
        if(String.isBlank(searchKey)){
            priceSalesRecords = [SELECT Id,WC_Description__c,WC_Spare_Part__r.Name,WC_Spare_Part__r.Id, WC_External_Price__c ,WC_Spare_Part__c,WC_Distribution_Channel__c,
                                                            WC_Sales_Organization__c,WC_Division__c,WC_Internal_Price__c,WC_Country__c,WC_Claimable__c,CurrencyIsoCode
                                                            FROM WC_Price_Sales_Area__c
                                                            WHERE WC_Country__c  =: claimOriginCountry AND
                                                            WC_Distribution_Channel__c ='04' AND
                                                            WC_Spare_Part__r.Name != null LIMIT 3000];
        }else{
            String searchKeyLike = '%'+searchKey+'%';
            priceSalesRecords = [SELECT Id,WC_Description__c,WC_Spare_Part__r.Name,WC_Spare_Part__r.Id, WC_External_Price__c ,WC_Spare_Part__c,WC_Distribution_Channel__c,
                                                            WC_Sales_Organization__c,WC_Division__c,WC_Internal_Price__c,WC_Country__c,WC_Claimable__c,CurrencyIsoCode
                                                            FROM WC_Price_Sales_Area__c
                                                            WHERE WC_Country__c  =: claimOriginCountry AND
                                                            WC_Distribution_Channel__c ='04' AND
                                                            WC_Spare_Part__r.Name != null AND WC_Spare_Part__r.Name LIKE :searchKeyLike LIMIT 3000];
        }
        if(priceSalesRecords.size() > 0){
            return priceSalesRecords;
        }
        
        return null;
    }
    
    public static Id getPriceSalesAreaId(Id claimerId, String partNumber) {
        List<Account> claimerInfo = [SELECT Id,WC_Home_Address__CountryCode__s,RecordType.Name,WC_Ship_To_Partner__c  ,WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Division__c,WC_Country__c,
                                     WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Distribution_Channel__c,WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Sales_Organization__c
                                     FROM Account WHERE Id  =:claimerId ];
        List<WC_Price_Sales_Area__c> priceSalesAreaList = [SELECT Id,WC_Description__c,WC_Spare_Part__r.Name,WC_Spare_Part__r.Id, WC_External_Price__c ,
                                                           WC_Spare_Part__c,WC_Distribution_Channel__c,WC_Sales_Organization__c,WC_Division__c,
                                                           WC_Internal_Price__c,WC_Country__c 
                                                           FROM WC_Price_Sales_Area__c
                                                           WHERE WC_Spare_Part__r.Name =: partNumber];
        if(claimerInfo.size()>0){                                                    
            for (WC_Price_Sales_Area__c record : priceSalesAreaList) {
                if (record.WC_Spare_Part__r.Name == partNumber && record.WC_Distribution_Channel__c ==claimerInfo[0].WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Distribution_Channel__c
                    &&  record.WC_Sales_Organization__c == claimerInfo[0].WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Sales_Organization__c
                    &&  record.WC_Division__c == claimerInfo[0].WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Division__c) {
                        return record.Id; 
                    }
            }
        }
        return null; 
    }
    
    
    
    @AuraEnabled
    public static String deleteClaimRepairDataRecord(List<Id> recordIds) {
        String resultMessage = '';
        try {
            List<WC_Claim_Repair_Data__c> recordToDelete = [SELECT Id FROM WC_Claim_Repair_Data__c WHERE Id IN :recordIds];
            if(recordToDelete != null){
                delete recordToDelete;
            }
            resultMessage = 'Record deleted successfully!';
        } catch (Exception e) {
            resultMessage = 'Error occurred';
        }
        return resultMessage;
    }
    
    @auraEnabled 
    public static List<WC_Contact_Us__mdt> fetchContactUsData(){
        User usr = [SELECT id,Contact.Account.WC_Country__c FROM User WHERE id=:userinfo.getuserid()];
        List<WC_Claimer_Configuration__c> wclst = [SELECT id,WC_Account_Claimer__c, WC_Authorization_Process__c, WC_Authorized_Service_Partner__c,
                                                   WC_Buy_Finished_Goods__c, WC_Central_Workshop__c, WC_Check_Request__c, WC_Claimer_Class__c, 
                                                   WC_Claimer_Reference_Id__c,  WC_Collection_Point_Allowed__c,   WC_Consumer_Data_Mandatory__c, 
                                                   WC_Country__c, WC_Credit_Exchange_allowed__c, WC_Dealer_Credit_Price_Allowed__c, WC_End_Date__c,
                                                   WC_Exchange_By_Selling_Dealer__c, WC_Exclusion_Credit_Order__c, WC_Exclusion_Exchange_Order__c, 
                                                   WC_Exclusion_Purchase_Order__c, WC_Exclusion_Return_Order__c, WC_IRIS_Code_Mandatory__c,  
                                                   WC_Management_Fees__c, WC_Maximum_Amount_For_UpliftOfSpareParts__c, WC_NTF_Check__c,WC_Transport__c,
                                                   WC_Open_Box_Allowed__c, WC_Physical_Exchange_allowed__c,  WC_Purchase_Bill_Mandatory__c,WC_Repair__c,
                                                   WC_Refund_Allowed__c, WC_Return_Process__c, WC_Safety_Symptom_Coding__c, WC_Self_Billing_Applicable__c,
                                                   WC_Selling_Dealer_Data_Mandatory__c, WC_Service_Center__c,  WC_Start_Date__c,  WC_Uplift_For_Extended_Guarantee__c, 
                                                   WC_Uplift_For_Spare_Parts__c, WC_Voucher_Allowed__c, WC_Workshop__c  FROM WC_Claimer_Configuration__c
                                                   WHERE WC_Account_Claimer__c=: usr.contact.AccountId];
        
        Set<String> usrcntry = new Set<String>(); 
        if(wclst.size()>0){
            for(WC_Claimer_Configuration__c wc : wclst){
                usrcntry.add(wc.WC_Country__c);
            }
        }
        usrcntry.add(usr.contact.Account.WC_Country__c);
        List<String> cntrylst = new List<String>();
        cntrylst.addAll(usrcntry);
        List<WC_Contact_Us__mdt> cntuslst = [SELECT Label, Additional_Information__c, Country__c, Email__c,Contact_person_Name__c
                                             FROM WC_Contact_Us__mdt 
                                             WHERE Country__c IN: cntrylst];
        return cntuslst;
    }
    
    @auraEnabled 
    public static String fetchActId(){
        String actId = [SELECT id,Name,Contact.AccountId, Contact.Account.RecordType.Name  FROM User WHERE id =: userinfo.getuserid()].Contact.AccountId;
        return actId;
    }
    
    @AuraEnabled(cacheable=false)
    public static User fetchUser(){
        Id userId =UserInfo.getUserId();
        User user = [Select Id, Name, IsActive, Profile.UserLicense.Name,Contact.Account.Name,
                     Contact.Account.WC_Claimer_Id__c , Contact.Account.WC_Home_Address__c From User WHERE Id =: userId];
        
        return user;
    }
    
    
    @AuraEnabled(cacheable=false)
    public static List<Account> fetchClaimer(){
        List<Account> accs = [SELECT Id,WC_Ship_To_Partner__c,WC_Customer__c ,Name, WC_Ship_To_Partner__r.Name, WC_Ship_To_Partner__r.WC_Partner_Function__c,
                              WC_Ship_To_Partner__r.RecordType.Name,WC_Customer__r.WC_SAP_Identification__c, WC_Customer__r.WC_Home_Address__c,WC_Home_Address__c,
                              WC_Ship_To_Partner__r.WC_SAP_Identification__c, WC_Ship_To_Partner__r.WC_Home_Address__c, WC_Customer__r.Name,RecordType.Name
                              FROM Account WHERE RecordType.Name LIKE '%Claimer%' AND WC_Ship_To_Partner__r.WC_Partner_Function__c LIKE '%WE%'];
        return accs;
    }
    @AuraEnabled(cacheable=false)
    public static List<Account> fetchClaimer1(String searchKey ){
        String searchKeySt = '%' + searchKey + '%';
        List<Account> accs = [SELECT Id,WC_Ship_To_Partner__c,WC_Customer__c ,Name, WC_Ship_To_Partner__r.Name, WC_Ship_To_Partner__r.WC_Partner_Function__c,WC_SAP_Identification__c,
                              WC_Ship_To_Partner__r.RecordType.Name,WC_Customer__r.WC_SAP_Identification__c, WC_Customer__r.WC_Home_Address__c,WC_Home_Address__c,WC_Country__c,
                              WC_Ship_To_Partner__r.WC_SAP_Identification__c, WC_Ship_To_Partner__r.WC_Home_Address__c, WC_Customer__r.Name,RecordType.Name,WC_Claimer_Id__c
                              FROM Account WHERE RecordType.Name = 'Claimer' AND WC_Ship_To_Partner__r.WC_Partner_Function__c = 'WE' 
                              AND (WC_Ship_To_Partner__r.WC_SAP_Identification__c LIKE :searchKeySt OR WC_Ship_To_Partner__r.Name LIKE :searchKeySt OR WC_Claimer_Id__c LIKE :searchKeySt) LIMIT 50];
        
        return accs;
    }
    @AuraEnabled(cacheable=false)
    public static List<WC_Voucher__c> fetchVoucher(String searchKey){
        String searchKeySt = '%' + searchKey + '%';
        List<WC_Voucher__c> vcs = [SELECT Id,Name, WC_Product_Name__c, WC_Claim_Number__c,WC_Voucher_Number__c, WC_Serial_number__c ,WC_Expiration_Date__c 
                                   FROM WC_Voucher__c  
                                   WHERE WC_Expiration_Date__c >= TODAY AND WC_Claim_Number__c = null AND WC_Voucher_Number__c LIKE :searchKeySt LIMIT 50];
        return vcs;
    }
    @AuraEnabled(cacheable=false)
    public static List<Master_product__c> fetchProducts(String searchKey){
        String searchKeySt = '%' + searchKey + '%';
        List<Master_product__c> products = [SELECT Id,Name ,WC_Claimable__c, BP_EAN_Number__c, ExtendedWarranty__c, Product_Division_Code__c, 
                                            Product_Division_Name__c, Product_Name__c, WC_International_Article_Number_EAN_UPC__c, Business_Group_Code__c,
                                            WC_Material_Number__c, WC_Model_Number__c,WC_Product_Group__r.Name,WC_Product_Group__c 
                                            FROM Master_product__c WHERE WC_Product_Group__c != null AND Name LIKE :searchKeySt LIMIT 50];
        return products;
    }
    @AuraEnabled(cacheable=false)
    public static List<Master_product__c> fetchProductsExch(String searchKey,String businessGroup){
        String searchKeySt = '%' + searchKey + '%';
        List<Master_product__c> products = [SELECT Id,Name ,WC_Claimable__c, BP_EAN_Number__c, ExtendedWarranty__c, Product_Division_Code__c, 
                                            Product_Division_Name__c, Product_Name__c, WC_International_Article_Number_EAN_UPC__c, Business_Group_Code__c,
                                            WC_Material_Number__c, WC_Model_Number__c,WC_Product_Group__r.Name,WC_Product_Group__c 
                                            FROM Master_product__c WHERE WC_Product_Group__c != null AND Name LIKE :searchKeySt 
                                            AND Business_Group_Code__c =:businessGroup LIMIT 50];
        return products;
    }
    @AuraEnabled(cacheable=false)
    public static List<Map<String, String>> fetchCountry() {
        
        List<Map<String, String>> countryOptions = new List<Map<String, String>>();
        
        // Describe the picklist field
        SObjectField countryField = Account.WC_Home_Address__CountryCode__s;
        Schema.DescribeFieldResult fieldResult = countryField.getDescribe();
        
        // Retrieve picklist values and map them to a serializable format
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            Map<String, String> picklistMap = new Map<String, String>();
            picklistMap.put('label', entry.getLabel());
            picklistMap.put('value', entry.getValue());
            countryOptions.add(picklistMap);
        }
        
        return countryOptions;
    }
    
    @AuraEnabled(cacheable=false)
    public static List<Map<String, String>> fetchAssProGrp(Id businessClaimer,Id claimerId,String shipTo, String claimType, Id productId){
        
        List<Map<String, String>> assPrdGpIds = new List<Map<String, String>>();
        Master_Product__c objMP = [SELECT Id,WC_Product_Group__c FROM Master_Product__c WHERE Id =:productId];
        Account loggedClaimer = [SELECT Id,WC_Claimer_Class__c,WC_Home_Address__CountryCode__s,WC_Ship_To_Partner__r.Id
                                 FROM Account WHERE Id =:claimerId ];
        if(claimType =='E' || claimType =='1' || claimType =='A'){
            Account businessClaimerAcc = [SELECT Id,WC_Claimer_Class__c,WC_Home_Address__CountryCode__s,WC_Ship_To_Partner__r.Id
                                          FROM Account WHERE Id =:businessClaimer ];
            String assPrdGpId1 = getASPId(businessClaimerAcc.WC_Home_Address__CountryCode__s,businessClaimerAcc.Id,businessClaimerAcc.WC_Claimer_Class__c,objMP);
            String assPrdGpId2 = getASPId(shipTo,loggedClaimer.Id,loggedClaimer.WC_Claimer_Class__c,objMP);
            assPrdGpIds.add(new Map<String, String>{
                'ASP1' => assPrdGpId1,
                    'ASP2' => assPrdGpId2
                    });
        }else{
            String assPrdGpId = getASPId(shipTo,loggedClaimer.Id,loggedClaimer.WC_Claimer_Class__c,objMP);
            assPrdGpIds.add(new Map<String, String>{
                'ASP1' => assPrdGpId,
                    'ASP2' => assPrdGpId
                    });
        }
        return assPrdGpIds;
        
    }
    public static String getASPId(String productGroupCountry,String claimerAcc,String claimerClass, Master_Product__c objMP){
        
        String assPrdGpId = '';
        
        for(WC_Associated_Product_Group__c objAPG:[Select Id,Name,WC_Claimer_Account__c,WC_Claimer_Class__r.Name,WC_Credit_Percent_for_Exchange__c,
                                                   WC_Claimer_Class__r.WC_Claimer_Class_Code__c from WC_Associated_Product_Group__c 
                                                   where WC_Product_Group_Country__r.WC_Country__c =: productGroupCountry 
                                                   AND WC_Product_Group_Country__r.WC_Product_Group__c=:objMP.WC_Product_Group__c
                                                   AND (WC_Claimer_Account__c=:claimerAcc
                                                        OR WC_Claimer_Class__r.WC_Claimer_Class_Code__c=:claimerClass)]){
                                                            if(objAPG.WC_Claimer_Account__c == claimerAcc && claimerAcc != null){
                                                                assPrdGpId = objAPG.id;
                                                                break;
                                                            }
                                                            else if( objAPG.WC_Claimer_Class__r.WC_Claimer_Class_Code__c == claimerClass && claimerClass != null){
                                                                assPrdGpId = objAPG.id;
                                                            }                                       
                                                            
                                                        }
        return assPrdGpId;
    }
    
    public static Boolean ntfCheck(Boolean isCommunityUser, Id claimerId) {
        
        if(isCommunityUser == true && claimerId != null){
            Account claimerAccount = [SELECT Id,WC_NTF_Check__c FROM Account WHERE Id=:claimerId];
            if(claimerAccount!= null){
                return claimerAccount.WC_NTF_Check__c;
            }
            
        }
        return false;
    }
    
    /* safety word check */
    public static boolean safetycheck(String str, String lang){
        Boolean isSafety = false;
        String userLanguage = lang.toUpperCase();
        system.debug('userLanguage : '+userLanguage);
        List<String> safetykeywrds= new List<String>();
        List<String> templst = new List<String>();
        Safety_Word_By_Language__c strKey = Safety_Word_By_Language__c.getValues(userLanguage); 
        system.debug('strKey : '+strKey);
        if(strKey != NULL && strKey.Name != NULL ){
            templst.addAll((strKey.Word_Set_1__c + ',' + strKey.Word_Set_2__c + ',' + strKey.Word_Set_3__c + ',' + strKey.Word_Set_4__c + ',' + strKey.Word_Set_5__c + ',' + 
                            strKey.Word_Set_6__c + ',' + strKey.Word_Set_7__c + ',' + strKey.Word_Set_8__c + ',' + strKey.Word_Set_9__c + ',' + strKey.Word_Set_10__c).toLowerCase().Split(','));   
        }
        system.debug('templst : '+templst);
        for(String kywrdstring : templst){
            if(kywrdstring.contains('^')){
                kywrdstring.replace('^',' ');
            }
            else if(kywrdstring.contains('+')){
                kywrdstring.replace('+',' ');
            } 
            safetykeywrds.add(kywrdstring);
        }
        system.debug('safetykeywrds : '+safetykeywrds);
        List<String> sentences = str.replaceAll('\\^','').split('\\.(\\s+|$)');
        system.debug('sentences : '+sentences);
        List<String> finaldes = new List<String>();
        List<String> finaldes2 = new List<String>();
        for(String chkstr : sentences){
            system.debug('chkstr : '+chkstr);
            List<String> summaryValues =  chkstr.toLowerCase().replaceAll(',','').split(' ');  
            finaldes2.addAll(summaryValues);
            for (Integer i = 0; i < summaryValues.size(); i++) {
                if (i>0 && i<summaryValues.size()) {
                    finaldes.add(' '+summaryValues[i]);
                }
                else{
                    finaldes.add(summaryValues[i]);
                }
            }
        }
        for(String chksfty : safetykeywrds){
            string ex = chksfty.replace('^',' ');
            string pls = chksfty.replace('+',' ');
            if(finaldes.contains(ex) || finaldes.contains(pls) || finaldes2.contains(chksfty) && 
               (finaldes != null || finaldes2 != null)){
                   isSafety = true;
               }
            if(str == chksfty){
                system.debug(str+' Words : '+chksfty);
                isSafety = true;
            }
        }
        system.debug('isSafety : '+isSafety);
        return isSafety;
    }
    
    public static void createRecords(WC_Claim__c claim, Boolean isSafety){
        B2C_WorkOrderClass.WorkOrderWrapperObject workOrderInformation = new B2C_WorkOrderClass.WorkOrderWrapperObject();
        workOrderInformation.claimId = claim.id;
        WorkOrderInformation.conHomeCountry = claim.WC_Consumer_Country__c; //case Home Country 
        WorkOrderInformation.ownerAddressDataCustomerGroup = 'E';
        WorkOrderInformation.consumerDescription = claim.WC_Description__c; //case descripton
        workOrderInformation.productDataProductTypeNumber = claim.WC_Product_Model__r.Name;
        workOrderInformation.mainDataManufacturerCountryID = claim.WC_Consumer_Country__c;
        List<String> nameParts = claim.WC_Consumer_Name__c.split(' ');
        if (nameParts.size() == 1) {
            workOrderInformation.ownerAddressDataName = claim.WC_Consumer_Name__c;
        } else {
            workOrderInformation.ownerAddressDataFirstName = nameParts[0];
            nameParts.remove(0);
            workOrderInformation.ownerAddressDataName = String.join(nameParts,' ');
        }
        if(claim.WC_Consumer_Country__c != null && claim.WC_Consumer_Country__c.length()>2){
            workOrderInformation.ownerAddressDataCountry = claim.WC_Consumer_Country__c.left(2);
        }else{
            workOrderInformation.ownerAddressDataCountry = claim.WC_Consumer_Country__c;
        }
        workOrderInformation.ownerAddressDataZipcode = claim.WC_Consumer_Zip_Code__c;
        workOrderInformation.ownerAddressDataContactPhone2 = '';
        workOrderInformation.ownerAddressDataContactPhone = claim.WC_Consumer_Phone_Number__c;
        WorkOrderInformation.CaseId = 'Warranty Claim';
        WorkOrderInformation.IncidentID = 'Care';
        workOrderInformation.ownerAddressDataContactEMail = claim.WC_Consumer_EmailAddr__c;
        workOrderInformation.productDataSerialNumber = claim.WC_Production_number__c;
        WorkOrderInformation.mainDataBatchDocumenttype = 'ORD';
        WorkOrderInformation.productDataPurchaseDate = String.valueOf(claim.WC_Purchase_Date__c.month()) + '/' + 
            String.valueOf(claim.WC_Purchase_Date__c.day()) + '/' + String.valueOf(claim.WC_Purchase_Date__c.year());
        WorkOrderInformation.productDataExtendedGuaranteeNumber = claim.WC_Extended_Warranty_Identification__c;
        WorkOrderInformation.productDataExtendedGuaranteeNumberProof = String.valueOf(claim.WC_Has_Extended_Warranty__c);
        if(isSafety == true){
            workOrderInformation.CasePriority = 'Safety Issue';
            workOrderInformation.UserLanguage = 'Device related'; //case reason
        }else{
            workOrderInformation.CasePriority = 'Product Related';
            workOrderInformation.UserLanguage = 'Repair/WorkOrder'; //case reason
            workOrderInformation.CaseNumber = 'Advance Exchange';
        }
        try{
            B2C_InsertWorkOrderInfoClass.InsertWorkOrderInfo(workOrderInformation, 'false');
        }
        catch(exception ex){
            WC_ErrorLoggerClass.createErrorLog('WCMS','B2C_InsertWorkOrderInfoClass InsertWorkOrderInfo',ex.getMessage(),ex,'',claim.id,'Claim Update');
        }
    }
    
    @future
    public static void updateclaim (String acc){
        WC_Claim__c wc = new WC_Claim__c();
        wc.WC_Consumer__c = acc;
        try{
            update wc;
        }
        catch(exception ex){
            system.debug('Update Claim Error : '+ex.getMessage());
            system.debug('Stack Trace update claim: '+ex.getStackTraceString());
        }
    }
    @AuraEnabled(cacheable=true)
    public static map<String,object> claimDetails(String recordId){
        map<String,object> mapObj = new map<String,object>();
        map<String,object> mapButtonTranslation = WC_CommunityUtility.getPicklistTranslations('WC_News__c','WC_Buttons__c',new List<String>{'Cancel'});
        map<String,object> mapSectionTranslation =  WC_CommunityUtility.getPicklistTranslations('WC_News__c','WC_Section_Names__c',new List<String>{'ClaimEdit'});
        AccountWrapper wrapperObjAccount = new AccountWrapper();
        WC_Claim__c objClaim = editClaim(recordId);
        if(objClaim.Account__c != null){
            wrapperObjAccount = fetchSoldToAccountDetails(objClaim.Account__c);
        }
        mapObj.put('Claim',objClaim);
        mapObj.put('Account',wrapperObjAccount);
        mapObj.putAll(mapButtonTranslation);
        mapObj.putAll(mapSectionTranslation);
        return mapObj;
        
    }
    
    public static void updateCaseIdsonClaim(List<String> claimIds){
        List<Case> cselst = [
            SELECT Id, Account.PersonHomePhone, Account.PersonEmail,Product__r.Name,WC_Claims__c  
            FROM Case 
            WHERE 
            WC_Claims__c IN :claimIds
        ];
        Map<String,String> claimVsCase = new Map<String,String>();
        for(case cc : cselst){
            claimVsCase.put(cc.WC_Claims__c,cc.id);
        }
        List<WC_claim__c> claimUpdates = new List<WC_Claim__c>();
        for(String claimId : claimIds){
            if(claimVsCase.containsKey(claimId)){
                WC_Claim__c clm = new WC_Claim__c();
                clm.id = claimId;
                clm.WC_Case__c = claimVsCase.get(claimId);
                claimUpdates.add(clm);
            }
        }
        try{
            update claimUpdates;
        }
        catch(Exception e){
            WC_ErrorLoggerClass.createErrorLog('WCMS','WC_claimscreen_utlityClass finish',String.join(claimIds, ','),e,'',null,'Claim Update');
        }
    }
    
    @AuraEnabled
    public static void deleteRec(String recordId) {
        try {
            if (String.isNotBlank(recordId)) {
                delete [SELECT Id FROM WC_Claim_Additional_Cost_Category__c WHERE Id = :recordId LIMIT 1];
            }
        } catch (Exception ex) {
            throw new AuraHandledException('Error deleting record: ' + ex.getMessage());
        }
    }
    
}