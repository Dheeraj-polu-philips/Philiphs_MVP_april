/**
@Classname :      B2C_WorkorderInvokeServiceGCS
@Description :    This class is written for web service call to TNT Workshops.
@Author:           Subhrajyoti

@ Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
5.6     04/29/2016  Yogesh Randive        Changed mapping of field workOrderInfo.mainDataManufacturerCountryID to newCase.Country__c
                                           to newCase.Country__c in GCSRequest and GCSRequest_NoFuture method. 
**/

global with Sharing class  B2C_WorkorderInvokeServiceGCS 
{
    @future(callout=true)
    Global static void sendGCSRequest(Set<Id> caseid,Map<Id,Boolean> insertoperation) 
    {     //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
        B2C_MulesoftServices reqMs = new B2C_MulesoftServices();
        //code end
        List<B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject>();
        List<Case> listofCaseupdate = new List<Case>();
        if(caseid!=null) 
        {
            List<CaseHistory> casehis= [select OldValue, NewValue,field,createddate,caseid from CaseHistory where field='Work_Order_Status__c' and caseid in:caseid];
            List<Case> caseObjList=B2C_CaseDAO.getWorkOrderCase(caseid); 
             if(caseObjList!=null)
            {
                for(Case newcase:caseObjList)
                {
                    B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo = new B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject(); 
                    B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort Req = new B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort();
                    Boolean response;
                    Boolean IsInsert= insertoperation.get(newcase.id); 
                    //The workorder status change from Case History
                    Map<Id,Datetime> mapofWOStatusDateValue = new Map<Id,DateTime>();
                    system.debug('@@@ casehis '+casehis);
                    for(CaseHistory chis : casehis)
                    {
                        Datetime latestrecord;
                        if(mapofWOStatusDateValue.containskey(chis.caseid))
                        {
                            latestrecord= mapofWOStatusDateValue.get(chis.caseid);
                            if(latestrecord < chis.createddate)
                            {
                                mapofWOStatusDateValue.put(chis.caseid,chis.createddate);
                            }
                        }
                        else
                        {
                            mapofWOStatusDateValue.put(chis.caseid,chis.createddate);
                        }
                    }
                    // Setting the header attributes
                    Blob headerValue = Blob.valueOf('CC-Salesforce:wvgYOIJ02ED[/kS');
                    String authorizationHeader = 'Basic '+ EncodingUtil.base64Encode(headerValue);
                    Req.inputHttpHeaders_x = new Map<String,String>();
                    Req.inputHttpHeaders_x.put('Authorization',authorizationHeader);
                    if(newcase.Workshop__r.Claimer_Id__c !=null && newcase.Workshop__r.Claimer_Id__c !='')
                        Req.inputHttpHeaders_x.put('claimerId', newcase.Workshop__r.Claimer_Id__c); 
                    //Capturing the Work Order Information
                    //Maindata info
                    workOrderInfo.mainDataManufacturerName = 'PHILIPS';
                    workOrderInfo.mainDataVersionNumber = 14;
                    system.debug('newCase.Workshop__r.Claimer_Id__c :' + newCase.Workshop__r.Claimer_Id__c);
                    if(newCase.Workshop__r.Claimer_Id__c!=null)
                    {
                        workOrderInfo.workshopAddressDataIdentificationNumber = newCase.Workshop__r.Claimer_Id__c;
                    }
                    if(newCase.Country__c != null) 
                    {
                        //Start  -  Yogesh Randive  -  Rally Id: US191313
                    
                        //workOrderInfo.mainDataManufacturerCountryID = newCase.Product__r.Product_Country__c;                        
                        workOrderInfo.mainDataManufacturerCountryID = newCase.Country__c;
                        
                        //End  -  Yogesh Randive  -  Rally Id: US191313
                    }
                    workOrderInfo.mainDataIncidentNumberCall = newCase.CaseNumber;   
                    if(newCase.Claim_ID__c!= null) 
                    {
                        workOrderInfo.mainDataIncidentNumberWorkshop =newCase.Claim_ID__c;
                    }
                    if(newCase.Work_Order_No__c != null) 
                    {
                        workOrderInfo.mainDataIncidentNumberManufacturer = newCase.Work_Order_No__c;
                    }
                    workOrderInfo.mainDataBatchDocumenttype = 'CLS'; 
                    /*if(newCase.RO_Sales_Info__c != null)
                    {
                        workOrderInfo.mainDataSystemResultInfo = newCase.RO_Sales_Info__c;
                    }*/
                    
                    //Product data info
                    if(newCase.Product__r.Brand__c != null) 
                    {
                        workOrderInfo.productDataBrand= newCase.Product__r.Brand__c;
                    }
                    if(newCase.Product__r.Name != null) 
                    {
                        workOrderInfo.productDataProductTypeNumber= newCase.Product__r.Name;
                    }
                    /*if(newCase.Asset.SerialNumber != null) 
                    {
                        workOrderInfo.productDataSerialNumber= newCase.Asset.SerialNumber;
                    }
                    if(newCase.Asset.PurchaseDate != null)
                    {
                        workOrderInfo.productDataPurchaseDate = String.valueof(newCase.Asset.PurchaseDate);
                    }
                    if(newCase.Asset.Contract_Number__c!=null)
                    {
                        workOrderInfo.productDataExtendedGuaranteeNumber = newCase.Asset.Contract_Number__c;
                    }*/
                    if(newCase.Exchange_By_Model__c != null)
                    {
                        workOrderInfo.productDataProductTypeNumberSWAP = newCase.Exchange_By_Model__r.name;
                    }
                    //Repair data info
                    /*if(newCase.Work_Order_Creation_Date__c!=null)
                    {
                        workOrderInfo.repairDataOriginCreationDate = String.valueof(newCase.Work_Order_Creation_Date__c.format('yyyy-MM-dd\'T\'HH:mm:ss'));
                    }
                    if(newCase.Work_Order_Warranty__c!= null) 
                    {
                        workOrderInfo.repairDataTypeOfOrder=newCase.Work_Order_Warranty__c;
                    }
                    if(newCase.Service_Scenario__c!= null) 
                    {
                        workOrderInfo.repairDataHandlingType=newCase.Service_Scenario__c;
                    }
                    if(newCase.Account.RecordType.Name=='Business Account')
                        workOrderInfo.repairDataHandlingCustomerGroup = 'D';
                    else
                        workOrderInfo.repairDataHandlingCustomerGroup = 'E';
                    if(newCase.Error_Description__c!=null)
                    {
                        workOrderInfo.repairDataErrorDescription = newCase.Error_Description__c;
                    }
                    if(newCase.Condition_Code__c!= null) 
                    {
                        workOrderInfo.repairDataErrorConditionCode=newCase.Condition_Code__c;
                    }
                     if(newCase.Symptom_Code__c!= null) 
                    {
                        workOrderInfo.repairDataErrorSymptomCode=newCase.Symptom_Code__c;
                    } 
                     if(newCase.Repair_Code__c!= null) 
                    {
                        workOrderInfo.repairDataErrorRepairCode=newCase.Repair_Code__c;
                    } */  
                    //Status Data info
                    if(newCase.Replacement_Order_Status__c != null && newCase.Replacement_Order_Status__c != '' && newCase.Replacement_Order_Status__c.contains('R55'))
                    {
                        workOrderInfo.statusDataDescription = '181 - Order completed';
                        String ShortWOStatus = (workOrderInfo.statusDataDescription).substring(0,3);
                        workOrderInfo.statusDataState = ShortWOStatus;
                    }
                    else if(newcase.Work_Order_Status__c.contains('R57'))
                    {
                        workOrderInfo.statusDataDescription = 'R57 - Refund - Product will be refunded, finalize repair/exchange';
                        String ShortWOStatus = (workOrderInfo.statusDataDescription).substring(0,3);
                        workOrderInfo.statusDataState = ShortWOStatus;
                    }
                    else if(newcase.Work_Order_Status_Consumer__c == 'Order closed')
                    {
                        workOrderInfo.statusDataDescription = '461';
                        String ShortWOStatus = (workOrderInfo.statusDataDescription).substring(0,3);
                        workOrderInfo.statusDataState = ShortWOStatus;
                    }
                    Datetime latesttime = mapofWOStatusDateValue.get(newCase.id);
                    if(latesttime != null)
                    {
                        system.debug(String.valueof(latesttime));
                        workOrderInfo.statusDataTimeStamp = String.valueof(latesttime.format('yyyy-MM-dd\'T\'HH:mm:ss')); 
                        system.debug(String.valueof(latesttime));
                    }
                    //Cost data info
                    if(newCase.Refund_Amount__c !=null)
                    {
                        workOrderInfo.costDataTotalAmount = String.valueof(newCase.Refund_Amount__c);
                    }
                    if(newCase.Currency_Code__c != null)
                    {
                        workOrderInfo.costDataCurrency = newCase.Currency_Code__c;
                    }
                     if(newCase.Consumer_Contribution_Amount__c != null)
                    {
                        workOrderInfo.billingDataValue = String.valueof(newCase.Consumer_Contribution_Amount__c);
                    }
                    if(IsInsert!=null)
                    {
                        if(IsInsert==false)
                        {
                            system.debug('Inside update'+newCase.External_Work_Order_Number__c);
                            if(newCase.External_Work_Order_Number__c!=null)                           
                            {
                                system.debug('Update on case');
                                try
                                {
                                //response = req.updateWorkOrderInformation(workOrderInfo);//User Story 1633505
                                response = reqMS.updateWorkOrderInformation(workOrderInfo);
                                }
                                Catch(Exception e)
                                {
                                  newCase.Work_Order_Status__c='I12 – General System Error';
                                  listofCaseupdate.add(newCase);
                                  workOrderInfo.StatusDataDescription='I12 – General System Error';
                                  workOrderInfo.StatusDataState='I12';
                                  WorkOrderClassList.add(workOrderInfo);
                                  system.debug('List is-->'+WorkOrderClassList);
                                  B2C_WorkOrderInformationIterator.WorkOrderIteratorOutBound(WorkOrderClassList,String.valueOf(e));
                                }
                            }                           
                            system.debug('Response for update-->'+response);
                        } 
                    }
                    system.debug('The request -->'+workOrderInfo);
                }
                
                 if(listofCaseupdate.size()>0)
                 {
                   try{
                   Update listofCaseupdate;
                   }catch(DmlException e)
                   {
                       system.debug('Exception in class B2C_WorkorderInvokeServiceGCS method sendGCSRequest :-'+e.getMessage());
                   }
                 }
            }
        }   
    }
    
    
    Global static void sendGCSRequest_NoFuture(Set<Id> caseid,Map<Id,Boolean> insertoperation) 
    {     //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
        B2C_MulesoftServices reqMs = new B2C_MulesoftServices();
        //code end
        List<B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject>();
        List<Case> listofCaseupdate = new List<Case>();
        if(caseid!=null) 
        {
            List<CaseHistory> casehis= [select OldValue, NewValue,field,createddate,caseid from CaseHistory where field='Work_Order_Status__c' and caseid in:caseid];
            List<Case> caseObjList=B2C_CaseDAO.getWorkOrderCase(caseid); 
             if(caseObjList!=null)
            {
                for(Case newcase:caseObjList)
                {
                    B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo = new B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject(); 
                    B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort Req = new B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort();
                    Boolean response;
                    Boolean IsInsert= insertoperation.get(newcase.id); 
                    //The workorder status change from Case History
                    Map<Id,Datetime> mapofWOStatusDateValue = new Map<Id,DateTime>();
                    system.debug('@@@ casehis '+casehis);
                    for(CaseHistory chis : casehis)
                    {
                        Datetime latestrecord;
                        if(mapofWOStatusDateValue.containskey(chis.caseid))
                        {
                            latestrecord= mapofWOStatusDateValue.get(chis.caseid);
                            if(latestrecord < chis.createddate)
                            {
                                mapofWOStatusDateValue.put(chis.caseid,chis.createddate);
                            }
                        }
                        else
                        {
                            mapofWOStatusDateValue.put(chis.caseid,chis.createddate);
                        }
                    }
                    // Setting the header attributes
                    Blob headerValue = Blob.valueOf('CC-Salesforce:wvgYOIJ02ED[/kS');
                    String authorizationHeader = 'Basic '+ EncodingUtil.base64Encode(headerValue);
                    Req.inputHttpHeaders_x = new Map<String,String>();
                    Req.inputHttpHeaders_x.put('Authorization',authorizationHeader);
                    if(newcase.Workshop__r.Claimer_Id__c !=null && newcase.Workshop__r.Claimer_Id__c !='')
                        Req.inputHttpHeaders_x.put('claimerId', newcase.Workshop__r.Claimer_Id__c); 
                    //Capturing the Work Order Information
                    //Maindata info
                    workOrderInfo.mainDataManufacturerName = 'PHILIPS';
                    workOrderInfo.mainDataVersionNumber = 14;
                    if(newCase.Workshop__r.Claimer_Id__c!=null)
                    {
                        workOrderInfo.workshopAddressDataIdentificationNumber = newCase.Workshop__r.Claimer_Id__c;
                    }
                    if(newCase.Country__c != null) 
                    {
                        //Start  -  Yogesh Randive  -  Rally Id: US191313
                    
                        //workOrderInfo.mainDataManufacturerCountryID = newCase.Product__r.Product_Country__c;                        
                        workOrderInfo.mainDataManufacturerCountryID = newCase.Country__c;
                        
                        //End  -  Yogesh Randive  -  Rally Id: US191313
                    }
                    workOrderInfo.mainDataIncidentNumberCall = newCase.CaseNumber;   
                    if(newCase.Claim_ID__c!= null) 
                    {
                        workOrderInfo.mainDataIncidentNumberWorkshop =newCase.Claim_ID__c;
                    }
                    if(newCase.Work_Order_No__c != null) 
                    {
                        workOrderInfo.mainDataIncidentNumberManufacturer = newCase.Work_Order_No__c;
                    }
                    workOrderInfo.mainDataBatchDocumenttype = 'CLS'; 
                    /*if(newCase.RO_Sales_Info__c != null)
                    {
                        workOrderInfo.mainDataSystemResultInfo = newCase.RO_Sales_Info__c;
                    }*/
                    
                    //Product data info
                    if(newCase.Product__r.Brand__c != null) 
                    {
                        workOrderInfo.productDataBrand= newCase.Product__r.Brand__c;
                    }
                    if(newCase.Product__r.Name != null) 
                    {
                        workOrderInfo.productDataProductTypeNumber= newCase.Product__r.Name;
                    }
                    /*if(newCase.Asset.SerialNumber != null) 
                    {
                        workOrderInfo.productDataSerialNumber= newCase.Asset.SerialNumber;
                    }
                    if(newCase.Asset.PurchaseDate != null)
                    {
                        workOrderInfo.productDataPurchaseDate = String.valueof(newCase.Asset.PurchaseDate);
                    }
                    if(newCase.Asset.Contract_Number__c!=null)
                    {
                        workOrderInfo.productDataExtendedGuaranteeNumber = newCase.Asset.Contract_Number__c;
                    }*/
                    if(newCase.Exchange_By_Model__c != null)
                    {
                        workOrderInfo.productDataProductTypeNumberSWAP = newCase.Exchange_By_Model__r.name;
                    }
                    //Repair data info
                    /*if(newCase.Work_Order_Creation_Date__c!=null)
                    {
                        workOrderInfo.repairDataOriginCreationDate = String.valueof(newCase.Work_Order_Creation_Date__c.format('yyyy-MM-dd\'T\'HH:mm:ss'));
                    }
                    if(newCase.Work_Order_Warranty__c!= null) 
                    {
                        workOrderInfo.repairDataTypeOfOrder=newCase.Work_Order_Warranty__c;
                    }
                    if(newCase.Service_Scenario__c!= null) 
                    {
                        workOrderInfo.repairDataHandlingType=newCase.Service_Scenario__c;
                    }
                    if(newCase.Account.RecordType.Name=='Business Account')
                        workOrderInfo.repairDataHandlingCustomerGroup = 'D';
                    else
                        workOrderInfo.repairDataHandlingCustomerGroup = 'E';
                    if(newCase.Error_Description__c!=null)
                    {
                        workOrderInfo.repairDataErrorDescription = newCase.Error_Description__c;
                    }
                    if(newCase.Condition_Code__c!= null) 
                    {
                        workOrderInfo.repairDataErrorConditionCode=newCase.Condition_Code__c;
                    }
                     if(newCase.Symptom_Code__c!= null) 
                    {
                        workOrderInfo.repairDataErrorSymptomCode=newCase.Symptom_Code__c;
                    } 
                     if(newCase.Repair_Code__c!= null) 
                    {
                        workOrderInfo.repairDataErrorRepairCode=newCase.Repair_Code__c;
                    } */  
                    //Status Data info
                    if(newCase.Replacement_Order_Status__c != null && newCase.Replacement_Order_Status__c != '' && newCase.Replacement_Order_Status__c.contains('R55'))
                    {
                        workOrderInfo.statusDataDescription = '181 - Order completed';
                        String ShortWOStatus = (workOrderInfo.statusDataDescription).substring(0,3);
                        workOrderInfo.statusDataState = ShortWOStatus;
                    }
                    else if(newcase.Work_Order_Status__c.contains('R57'))
                    {
                        workOrderInfo.statusDataDescription = 'R57 - Refund - Product will be refunded, finalize repair/exchange';
                        String ShortWOStatus = (workOrderInfo.statusDataDescription).substring(0,3);
                        workOrderInfo.statusDataState = ShortWOStatus;
                    }
                    else if(newcase.Work_Order_Status_Consumer__c == 'Order closed')
                    {
                        workOrderInfo.statusDataDescription = '461';
                        String ShortWOStatus = (workOrderInfo.statusDataDescription).substring(0,3);
                        workOrderInfo.statusDataState = ShortWOStatus;
                    }
                    Datetime latesttime = mapofWOStatusDateValue.get(newCase.id);
                    if(latesttime != null)
                    {
                        system.debug(String.valueof(latesttime));
                        workOrderInfo.statusDataTimeStamp = String.valueof(latesttime.format('yyyy-MM-dd\'T\'HH:mm:ss')); 
                        system.debug(String.valueof(latesttime));
                    }
                    //Cost data info
                    if(newCase.Refund_Amount__c !=null)
                    {
                        workOrderInfo.costDataTotalAmount = String.valueof(newCase.Refund_Amount__c);
                    }
                    if(newCase.Currency_Code__c != null)
                    {
                        workOrderInfo.costDataCurrency = newCase.Currency_Code__c;
                    }
                     if(newCase.Consumer_Contribution_Amount__c != null)
                    {
                        workOrderInfo.billingDataValue = String.valueof(newCase.Consumer_Contribution_Amount__c);
                    }
                    if(IsInsert!=null)
                    {
                        if(IsInsert==false)
                        {
                            system.debug('Inside update'+newCase.External_Work_Order_Number__c);
                            if(newCase.External_Work_Order_Number__c!=null)                           
                            {
                                system.debug('Update on case');
                                system.debug('GCS=======>'+workOrderInfo);
                                try
                                {
                                    //response = req.updateWorkOrderInformation(workOrderInfo);//User Story 1633505
                                    response = reqMs.updateWorkOrderInformation(workOrderInfo);
                                }
                                 
                                Catch(Exception e)
                                {
                                  newCase.Work_Order_Status__c='I12 – General System Error';
                                  listofCaseupdate.add(newCase);
                                  workOrderInfo.StatusDataDescription='I12 – General System Error';
                                  workOrderInfo.StatusDataState='I12';
                                  WorkOrderClassList.add(workOrderInfo);
                                  system.debug('List is-->'+WorkOrderClassList);
                                  B2C_WorkOrderInformationIterator.WorkOrderIteratorOutBound(WorkOrderClassList,String.valueOf(e));
                                }
                            }                           
                            system.debug('Response for update-->'+response);
                        } 
                    }
                }
                
                 if(listofCaseupdate.size()>0)
                 {
                  try{
                   Update listofCaseupdate;
                   }catch(DmlException e)
                   {
                       system.debug('Exception in class B2C_WorkorderInvokeServiceGCS method sendGCSRequest_NoFuture :-' +e.getMessage());
                   }
                 }
            }
        }   
    }
}