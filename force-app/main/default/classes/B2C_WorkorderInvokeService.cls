/**
@Classname :      B2C_WorkorderInvokeService
@Description :    This class is written for web service call to TNT Workshops.
@Author:           Subhrajyoti
@Modified by:      Shirin Chhabriya
@modified on:    26/08/2015

US 2779983 PIL : Technical Debt - B2C_WorkorderInvokeService : caused by: System.NullPointerException
Modifiedby : Vedha S
Modified on: 25/10/2023
**/
global with Sharing class  B2C_WorkorderInvokeService {
    public static Boolean isB2C_ReprocessOutboundErrrorLogsBatchRunning = false;
    public static Id accBusinessRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();
    public static Id accPersonRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
    public static Map<String,Language__c> languageISOMap = new Map<String,Language__c>();
	public static final String latestTimeFormat = 'yyyy-MM-dd\'T\'HH:mm:ss';
    public static final String statusDesc = 'I12 – General System Error';
    public static final String statusOrder = '117 - Order is created';
    
    @future(callout=true)
    Global static void sendWorkOrderRequest(Set<Id> caseid,Map<Id,Boolean> insertoperation){
        system.debug('insertoperation'+insertoperation);
        try{
            //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
            B2C_MulesoftServices reqMs = new B2C_MulesoftServices();
            //code end
            List<B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject> workOrderClassList = new List<B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject>();
            if(caseid!=null){
                List<Case> caseObjList=new List<Case>(); //2779983
                caseObjList = B2C_CaseDAO.getWorkOrderCase(caseid); //2779983 
                Map<Id,Datetime> mapofWOStatusDateValue = new Map<Id,DateTime>();
                for(CaseHistory chis : [select OldValue, NewValue,field,createddate,caseid from CaseHistory where field='Work_Order_Status__c' and caseid in:caseid]){
                    Datetime latestrecord;
                    if(mapofWOStatusDateValue.containskey(chis.caseid)){
                        latestrecord= mapofWOStatusDateValue.get(chis.caseid);
                        if(latestrecord < chis.createddate){
                            mapofWOStatusDateValue.put(chis.caseid,chis.createddate);
                        }
                    }
                    else{
                        mapofWOStatusDateValue.put(chis.caseid,chis.createddate);
                    }
                }
                languageISOMap = Language__c.getAll();
                List<Case>listofCaseupdate = new List<Case>();
                if(caseObjList!=null){
                    for(Case newcase:caseObjList){
                        B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject 
                            workOrderInfo = new B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject(); 
                        B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort 
                            req = new B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort();
                        Boolean response;
                        Boolean isInsert= insertoperation.get(newcase.id); 
                        // Setting the header attributes
                        Blob headerValue = Blob.valueOf('CC-Salesforce:wvgYOIJ02ED[/kS');
                        String authorizationHeader = 'Basic '+ EncodingUtil.base64Encode(headerValue);
                        req.inputHttpHeaders_x = new Map<String,String>();
                        req.inputHttpHeaders_x.put('Authorization',authorizationHeader);
                        if(newcase.Workshop__r.Claimer_Id__c !=null && newcase.Workshop__r.Claimer_Id__c !='')
                            req.inputHttpHeaders_x.put('claimerId', newcase.Workshop__r.Claimer_Id__c); 
                        //Capturing the Work Order Information
                        workOrderInfo.mainDataManufacturerName = 'PHILIPS';
                        workOrderInfo.mainDataVersionNumber = 14;
                        workOrderInfo.ownerAddressDataAdditionName = '';
                        workOrderInfo.mainDataIncidentNumberCall = newCase.CaseNumber; 
                        Datetime latesttime = mapofWOStatusDateValue.get(newCase.id);
                        if(isInsert != null){
                            if(newCase.Work_Order_Status__c == '111 - Order created partly'){
                                workOrderInfo.mainDataBatchDocumenttype = 'ORD';
                            }else{
                                workOrderInfo.mainDataBatchDocumenttype = 'ORU';
                            }    
                        }
                        if(latesttime != null){
                            workOrderInfo.statusDataTimeStamp = String.valueof(latesttime.format(latestTimeFormat));
                        }
                        if(newcase.Li_ion_battery_Issue__c!= null) {
                            if(newcase.Li_ion_battery_Issue__c== true && newcase.workshop__r.name.contains('Infotip')) {
                                workOrderInfo.SafetyIssueFlag = 'true';
                            }
                            if(newcase.Li_ion_battery_Issue__c== false && newcase.workshop__r.name.contains('Infotip')) {
                                workOrderInfo.SafetyIssueFlag = 'false';
                            }
                        }
                        
                        sendMethod1(newCase,workOrderInfo);
                        sendMethod2(newCase,workOrderInfo);
                        sendMethod3(newCase,workOrderInfo);
                        system.debug('isInsert'+isInsert);
                        if(isInsert!=null && newCase.Workshop__r.Claimer_Id__c!= '2296186' && isInsert==true && !Test.isRunningTest()){
                            if(newCase.External_Work_Order_Number__c!= null && newCase.External_Work_Order_Number__c!= ''){
                                workOrderInfo.statusDataDescription =statusOrder;
                                String shortWOStatus1 = (workOrderInfo.statusDataDescription).substring(0,3);
                                workOrderInfo.statusDataState = shortWOStatus1;
                                    //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2. This function will send updated data to mulesoft using integration
                                if ((workOrderInfo.ownerAddressDataStreet != '' && workOrderInfo.ownerAddressDataStreet != null ) && 
                                    (workOrderInfo.ownerAddressDataStreetNo != '' && workOrderInfo.ownerAddressDataStreetNo != null)) {
                                    workOrderInfo.ownerAddressDataStreet = workOrderInfo.ownerAddressDataStreet.replace(workOrderInfo.ownerAddressDataStreetNo, '');
                                }
                                response = reqMS.updateWorkOrderInformation(workOrderInfo);
                            }
                            else {
                                try{
                                    //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2. This function will send data to mulesoft using integration
                                    if((workOrderInfo.ownerAddressDataStreet != '' && workOrderInfo.ownerAddressDataStreet != null ) && 
                                    (workOrderInfo.ownerAddressDataStreetNo != '' && workOrderInfo.ownerAddressDataStreetNo != null)) {
                                        workOrderInfo.ownerAddressDataStreet = workOrderInfo.ownerAddressDataStreet.replace(workOrderInfo.ownerAddressDataStreetNo, '');
                                    }
                                    response = reqMS.createWorkOrderInformation(workOrderInfo);
                                }
                                catch(Exception e){
                                    newCase.Work_Order_Status__c = statusDesc;
                                    listofCaseupdate.add(newCase);
                                    workOrderInfo.StatusDataDescription=statusDesc;
                                    workOrderInfo.StatusDataState='I12';
                                    workOrderClassList.add(workOrderInfo);
                                    B2C_WorkOrderInformationIterator.WorkOrderIteratorOutBound(workOrderClassList,e.getStackTraceString() + '..' + String.valueOf(e));
                                    captureErrorLog.logError('outbound', e.getStackTraceString(), e.getMessage() , '', String.valueOf(e.getLineNumber()), 'Salesforce');
                                    throw e;
                                }
                            }                             
                        }
                        else if( isInsert!=null && newCase.Workshop__r.Claimer_Id__c!= '2296186' && isInsert==false && !Test.isRunningTest() ){                            
                            //US220660 - This field is used to send the case number back to workshops if it failed to send it on an insert.
                            if(newCase.Send_Case_Number_TNT_Update__c == True){
                                newCase.Send_Case_Number_TNT_Update__c = False;
                                listofCaseupdate.add(newcase);
                                workOrderInfo.statusDataDescription = statusOrder;
                                String shortWOStatus1 = (workOrderInfo.statusDataDescription).substring(0,3);
                                workOrderInfo.statusDataState = shortWOStatus1;
                                try{
                                    //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2. This function will send updated data to mulesoft using integration
                                    if((workOrderInfo.ownerAddressDataStreet != '' && workOrderInfo.ownerAddressDataStreet != null )&& 
                                        (workOrderInfo.ownerAddressDataStreetNo != '' && workOrderInfo.ownerAddressDataStreetNo != null)) {
                                        workOrderInfo.ownerAddressDataStreet = workOrderInfo.ownerAddressDataStreet.replace(workOrderInfo.ownerAddressDataStreetNo, '');
                                    } 
                                    response = reqMS.updateWorkOrderInformation(workOrderInfo);
                                }
                                catch(Exception e){
                                    captureErrorLog.logError('outbound', e.getStackTraceString(), e.getMessage() , '', String.valueOf(e.getLineNumber()), 'Salesforce');
                                    throw e;
                                }
                            }
                            else if(newCase.External_Work_Order_Number__c== null && newCase.External_Work_Order_Number__c== ''){
                                try{//User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
                                    //This function will send data to mulesoft using integration
                                    if((workOrderInfo.ownerAddressDataStreet != '' && workOrderInfo.ownerAddressDataStreet != null )&& 
                                        (workOrderInfo.ownerAddressDataStreetNo != '' && workOrderInfo.ownerAddressDataStreetNo != null)) {
                                        workOrderInfo.ownerAddressDataStreet = workOrderInfo.ownerAddressDataStreet.replace(workOrderInfo.ownerAddressDataStreetNo, '');
                                    }
                                    response = reqMS.createWorkOrderInformation(workOrderInfo);
                                }
                                catch(Exception e){
                                    newCase.Work_Order_Status__c = statusDesc;
                                    listofCaseupdate.add(newCase);
                                    workOrderInfo.StatusDataDescription = statusDesc;
                                    workOrderInfo.StatusDataState='I12';
                                    workOrderClassList.add(workOrderInfo);
                                    B2C_WorkOrderInformationIterator.WorkOrderIteratorOutBound(workOrderClassList,e.getStackTraceString() + '..' + String.valueOf(e));
                                    captureErrorLog.logError('outbound', e.getStackTraceString(), e.getMessage() , '', String.valueOf(e.getLineNumber()), 'Salesforce');
                                    throw e;
                                }
                            }
                            else{
                                try{//User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
                                    //This function will send updated data to mulesoft using integration  
                                    if((workOrderInfo.ownerAddressDataStreet != '' && workOrderInfo.ownerAddressDataStreet != null ) && 
                                        (workOrderInfo.ownerAddressDataStreetNo != '' && workOrderInfo.ownerAddressDataStreetNo != null)) {
                                        workOrderInfo.ownerAddressDataStreet = workOrderInfo.ownerAddressDataStreet.replace(workOrderInfo.ownerAddressDataStreetNo, '');
                                    }
                                    response = reqMS.updateWorkOrderInformation(workOrderInfo);
                                }
                                catch(Exception e){
                                    newCase.Work_Order_Status__c = statusDesc;
                                    listofCaseupdate.add(newCase);
                                    workOrderInfo.StatusDataDescription = statusDesc;
                                    workOrderInfo.StatusDataState='I12';
                                    workOrderClassList.add(workOrderInfo);
                                    B2C_WorkOrderInformationIterator.WorkOrderIteratorOutBound(workOrderClassList,e.getStackTraceString() + '..' + String.valueOf(e));
                                    captureErrorLog.logError('outbound', e.getStackTraceString(), e.getMessage() , '', String.valueOf(e.getLineNumber()), 'Salesforce');
                                    throw e;
                                }
                            }                            
                        } 
                    }
                }
                //Update Case Again
                if(!listofCaseupdate.IsEmpty() && listofCaseupdate.size()>0){
                    try{
                        update listofCaseupdate;
                    }catch(DmlException e){       
                        system.debug('Exception occured in updating listofCaseupdate in method sendWorkOrderRequest :-'+e.getMessage());
                        captureErrorLog.logError('outbound', e.getStackTraceString(), e.getMessage() , '', String.valueOf(e.getLineNumber()), 'Salesforce');
                        throw e;
                    }
                }
            }           
        }
    
        catch(exception ex) {
            captureErrorLog.logError('outbound', ex.getStackTraceString(), ex.getMessage() , '', String.valueOf(ex.getLineNumber()), 'Salesforce');
            throw ex;
        } 
    }
    
    public static void sendMethod1(Case newCase, B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo){
        if(newCase.Workshop__c != null){
            workOrderInfo.mainDataCustomerIDCall = newCase.Workshop__r.Name;
            workOrderInfo.workshopAddressDataName = newCase.Workshop__r.Name;
            if(newCase.Workshop__r.BillingStreet!=null){
                workOrderInfo.workshopAddressDataStreet = newCase.Workshop__r.BillingStreet;
            }
            if(newCase.Workshop__r.BillingPostalCode!=null){
                workOrderInfo.workshopAddressDataZipcode = newCase.Workshop__r.BillingPostalCode;
            }
            if(newCase.Workshop__r.BillingCity!=null){
                workOrderInfo.workshopAddressDataCity = newCase.Workshop__r.BillingCity;
            }
            if(newCase.Workshop__r.Phone!=null){
                workOrderInfo.workshopAddressDataContactPhone = newCase.Workshop__r.Phone;
            }
            if(newCase.Workshop__r.Claimer_Id__c!=null && newCase.Workshop__r.Claimer_Id__c!=''){
                workOrderInfo.workshopAddressDataIdentificationNumber = newCase.Workshop__r.Claimer_Id__c;
            }
            if(newCase.Workshop__r.Other_Email__c != null){
                workOrderInfo.workshopAddressDataContactEMail = newCase.Workshop__r.Other_Email__c;
            }
        }
        if(newCase.Work_Order_No__c != null){
            workOrderInfo.mainDataIncidentNumberManufacturer = newCase.Work_Order_No__c;
        }
        if(newCase.Product__c != null){
            if(newCase.Product__r.Product_Country__c != null){
                workOrderInfo.mainDataManufacturerCountryID = newCase.Product__r.Product_Country__c;
            }
            if(newCase.Product__r.Brand__c != null){
                workOrderInfo.productDataBrand= newCase.Product__r.Brand__c;
            }
            if(newCase.Product__r.Name != null){
                workOrderInfo.productDataProductTypeNumber= newCase.Product__r.Name;
            }
        }
        if(newCase.Asset != null ){                      
            if(newCase.Asset.SerialNumber != null){
                workOrderInfo.productDataSerialNumber= newCase.Asset.SerialNumber;
            }
            if(newCase.Asset.PurchaseDate != null){
                workOrderInfo.productDataPurchaseDate = String.valueof(newCase.Asset.PurchaseDate);
            }
            if(newCase.Asset.Contract_Number__c!=null && newCase.Asset.Contract_Number__c!=''){
                workOrderInfo.productDataExtendedGuaranteeNumber = newCase.Asset.Contract_Number__c;
            }
            if(newCase.Asset.Extended_Warranty__c != null && newCase.Asset.Extended_Warranty__c ){
                workOrderInfo.productDataExtendedGuaranteeNumberProof='true' ;
            }
            else{
                 workOrderInfo.productDataExtendedGuaranteeNumberProof='false' ;
                }
        }                    
            workOrderInfo.productDataProductTypeNumberSWAP = '';
            workOrderInfo.productDataReasonForSWAP = '';
            workOrderInfo.repairDataErrorDescriptionConfirmed = '';
            workOrderInfo.pickupLogDataTransportDataForwarderData = '';
            workOrderInfo.pickupLogDataTransportDataUniqueOrderID = '';
        if(newCase.Forwarder_Data__c!=null && newCase.Forwarder_Data__c!='' ){
            workOrderInfo.returnLogDataTransportDataForwarderData = newCase.Forwarder_Data__c;
        }
        if(newCase.Tracking_Number__c !=null && newCase.Tracking_Number__c !='' ){
            workOrderInfo.returnLogDataTransportDataUniqueOrderID = newCase.Tracking_Number__c;
        }
        if(newCase.Work_Order_Creation_Date__c!=null){
            workOrderInfo.repairDataOriginCreationDate = String.valueof(newCase.Work_Order_Creation_Date__c.format(latestTimeFormat));
        }
        if(newCase.AssetId != null){
            workOrderInfo.productDataSecondSerialNumber = String.valueof(newCase.AssetId).substring(0,15);
        }
        if(newCase.External_Work_Order_Number__c!= null && newCase.External_Work_Order_Number__c!= '' ){
            workOrderInfo.mainDataIncidentNumberWorkshop =newCase.External_Work_Order_Number__c;
        }
        if(newCase.lastmodifiedbyid!= null){
            workOrderInfo.repairDataCallCenterAgentID=newCase.Lastmodifiedby.alias;
        }
        if(newCase.Work_Order_Warranty__c!= null){
            workOrderInfo.repairDataTypeOfOrder=newCase.Work_Order_Warranty__c;
        }
        if(newCase.Service_Scenario__c!= null){
            workOrderInfo.repairDataHandlingType=newCase.Service_Scenario__c;
        }                    
        if(newCase.Account !=  null && newCase.Account.RecordTypeId == accBusinessRecordTypeId){
            workOrderInfo.repairDataHandlingCustomerGroup = 'D';
            workOrderInfo.ownerAddressDataCustomerGroup = 'D';
            workOrderInfo.ownerAddressDataSalutation = '';
            workOrderInfo.ownerAddressDataContactPerson = '';
            workOrderInfo.ownerAddressDataFirstName = '';
            workOrderInfo.ownerAddressDataAdditionName = '';
            //US 158489 language mapping for business account
            if(newCase.Account.Language__c!=null){
                Language__c ISOLanguage = languageISOMap.get(newCase.Account.Language__c);
                if(ISOLanguage != null)
                                    workOrderInfo.ownerAddressDataLanguage = ISOLanguage.ISO_Code__c;
            }               
            if(newCase.Account.Other_Email__c != null){
                workOrderInfo.ownerAddressDataContactEMail = newCase.Account.Other_Email__c;
            }
            if(newCase.Workshop__r.Requires_Combined_Address__c){
                                //Send combined street and house number
                                workOrderInfo.ownerAddressDataStreet = newCase.Account.billingStreet;
            }
            else{
                 //Send seperate steet and house number
                 workOrderInfo.ownerAddressDataStreetNo = newCase.Account.Billing_House_Number__c;
                //workOrderInfo.ownerAddressDataStreet = newCase.Account.Billing_Street__c;
                 workOrderInfo.ownerAddressDataStreet = newCase.Account.billingStreet;
                }
            if(newCase.Account.BillingPostalCode != null){
                workOrderInfo.ownerAddressDataZipcode = newCase.Account.BillingPostalCode;
            }
            if(newCase.Account.BillingCity != null){
                workOrderInfo.ownerAddressDataCity = newCase.Account.BillingCity;
            }
            if(newCase.Account.BillingCountry !=null){
                workOrderInfo.ownerAddressDataCountry = newCase.Account.BillingCountryCode;
            }
                workOrderInfo.ownerAddressDataContactPhone2 = '';
   		}
    }
    
    public static void sendMethod2(Case newCase, B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo){
        if(newCase.Account.BillingState !=null){
            workOrderInfo.ownerAddressDataState = newCase.Account.BillingStateCode;
        }
        if(newCase.Account.Name != null){
            workOrderInfo.ownerAddressDataName= newCase.Account.Name;
        }
        if(newCase.Account.Phone != null){
            workOrderInfo.ownerAddressDataContactPhone = newCase.Account.Phone;
        }
        if(newCase.Account.Fax !=null){
            workOrderInfo.ownerAddressDataContactFax = newCase.Account.Fax;
        }
        if(newCase.Accountid !=null){
            workOrderInfo.ownerAddressDataIdentificationNumber = newCase.Accountid;
        }
        if(newCase.Account != null && newCase.Account.RecordTypeId == accPersonRecordTypeId){
            workOrderInfo.repairDataHandlingCustomerGroup = 'E';
            workOrderInfo.ownerAddressDataCustomerGroup = 'E';
            if(newCase.Account.Language__c!=null){
                Language__c ISOLanguage = languageISOMap.get(newCase.Account.Language__c);
                if(ISOLanguage != null)
                                    workOrderInfo.ownerAddressDataLanguage = ISOLanguage.ISO_Code__c;
            }               
            if(newCase.Account.Salutation != null){
                workOrderInfo.ownerAddressDataSalutation = newCase.Account.Salutation;
            }
            if(newCase.Account.LastName != null){
                workOrderInfo.ownerAddressDataName = newCase.Account.LastName;
            }
            if(newCase.Account.FirstName != null){
                workOrderInfo.ownerAddressDataFirstName = newCase.Account.FirstName;
            }
            if(newCase.Account.PersonEmail != null){
                workOrderInfo.ownerAddressDataContactEMail = newCase.Account.PersonEmail;
            }
            if(newCase.Account.PersonMobilePhone != null){
                workOrderInfo.ownerAddressDataContactPhone2 = newCase.Account.PersonMobilePhone;
            }
            workOrderInfo.ownerAddressDataAdditionName = '';
            if(newCase.Workshop__r.Requires_Combined_Address__c){   
                //Send combined street and house number
                workOrderInfo.ownerAddressDataStreet = newCase.Account.PersonOtherStreet;
            }
            else{ 
                //Send seperate steet and house number
                workOrderInfo.ownerAddressDataStreetNo = newCase.Account.Home_House_Number__c;
                workOrderInfo.ownerAddressDataStreet = newCase.Account.Home_Street__c;
                }
            if(newCase.Account.PersonOtherStreet!=null || newCase.Account.billingStreet !=null || newCase.Account.Home_Street__c !=null || newCase.Account.Mailing_Street__c !=null || newCase.Account.Shipping_Street__c !=null) {
                if (newCase.Account.PersonOtherStreet !=null)
                     workOrderInfo.ownerAddressDataStreet = newCase.Account.PersonOtherStreet;
                else if (newCase.Account.Home_Street__c !=null)
                     workOrderInfo.ownerAddressDataStreet = newCase.Account.Home_Street__c;
                else if (newCase.Account.Billing_Street__c !=null)
                     workOrderInfo.ownerAddressDataStreet = newCase.Account.billingStreet;
                else if (newCase.Account.Mailing_Street__c !=null)
                     workOrderInfo.ownerAddressDataStreet = newCase.Account.Mailing_Street__c;
                else
                     workOrderInfo.ownerAddressDataStreet = newCase.Account.Shipping_Street__c;
            }
            if(newCase.Account.PersonOtherPostalCode != null){
                 workOrderInfo.ownerAddressDataZipcode = newCase.Account.PersonOtherPostalCode;
            }
            if(newCase.Account.PersonOtherCity != null){
                 workOrderInfo.ownerAddressDataCity = newCase.Account.PersonOtherCity;
            }
            if(newCase.Account.PersonOtherCountry !=null){
                 workOrderInfo.ownerAddressDataCountry = newCase.Account.PersonOtherCountryCode;
             }
            if(newCase.Account.PersonOtherState !=null){
                workOrderInfo.ownerAddressDataState = newCase.Account.PersonOtherStateCode;
            }
            if(newCase.Account.Name != null){
                workOrderInfo.ownerAddressDataContactPerson = newCase.Account.Name;
            }
            if(newCase.Account.PersonHomePhone != null){
                workOrderInfo.ownerAddressDataContactPhone = newCase.Account.PersonHomePhone;
            }
            if(newCase.Account.Fax !=null){
                workOrderInfo.ownerAddressDataContactFax = newCase.Account.Fax;
            }
            if(newCase.Accountid !=null){
                workOrderInfo.ownerAddressDataIdentificationNumber = newCase.Accountid;
            }
        }  
        // Code added by Bindesh Kushwaha on 03-Jan 2017 for #CHG0030696
        /* 
          errorDescriptionMessage = newCase.Error_Description__c;     
          string encodedAmpMessage = errorDescriptionMessage.replace('&','&amp;');
          System.debug('@@Encoded Error Emessage' +encodedAmpMessage);
        */
            if(newCase.Error_Description__c!=null){
                workOrderInfo.repairDataErrorDescription = newCase.Error_Description__c;
            }
            if(newCase.Appointment_Date__c!=null){
                workOrderInfo.repairDataRepairPreferredAppointmentDate = String.valueof(newCase.Appointment_Date__c);
            }
            if(newCase.Appointment_Time__c!=null){
                workOrderInfo.repairDataRepairPreferredAppointmentInfo = newCase.Appointment_Time__c;
            }
            if(newCase.Account.Permission_Granted__c!=null){
                workOrderInfo.repairDataConsumerDataConsent = newCase.Account.Permission_Granted__c;
            }
            if(newCase.Replacement_Order_Status__c!=null && newCase.Replacement_Order_Status__c.contains('R55')){
                if(newCase.Ship_To_Consumer__c == true){
                    workOrderInfo.statusDataDescription = 'XX3 - Product send to consumer by Central Repair workshop';
                    String ShortWOStatus = (workOrderInfo.statusDataDescription).substring(0,3);
                    workOrderInfo.statusDataState = ShortWOStatus;
                }
                else{
                    workOrderInfo.statusDataDescription = '315 - Replacement set shipped';
                    String ShortWOStatus = (workOrderInfo.statusDataDescription).substring(0,3);
                    workOrderInfo.statusDataState = ShortWOStatus;
                }
            }
            else if(newCase.Work_Order_Status__c!=null){
                    workOrderInfo.statusDataDescription = newCase.Work_Order_Status__c;
                    String ShortWOStatus = (newCase.Work_Order_Status__c).substring(0,3);
                    workOrderInfo.statusDataState = ShortWOStatus;
            }
                        
    }
    
    public static void sendMethod3(Case newCase, B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo){
            if(newCase.External_Comments__c!=null && newCase.External_Comments__c!= ''){
                workOrderInfo.statusDataCommentExternal = newCase.External_Comments__c;
            }
            if(newCase.Internal_Comments__c!=null && newCase.Internal_Comments__c!=''){
                workOrderInfo.statusDataCommentInternal = newCase.Internal_Comments__c;
            }
            if(newCase.Condition_Code__c!= null && newCase.Condition_Code__c!= ''){
                workOrderInfo.repairDataErrorConditionCode=newCase.Condition_Code__c;
            }
            if(newCase.Symptom_Code__c!= null && newCase.Symptom_Code__c!= '' ){
                workOrderInfo.repairDataErrorSymptomCode=newCase.Symptom_Code__c;
            }
            if(newCase.Repair_Code__c!= null && newCase.Repair_Code__c!= ''){
                workOrderInfo.repairDataErrorRepairCode=newCase.Repair_Code__c;
            }
            //new field mapping for RMS
            if(newCase.Refund_Amount__c !=null){
                workOrderInfo.costDataTotalAmount = String.valueof(newCase.Refund_Amount__c);
            }
            if(newCase.Consumer_Contribution_Amount__c != null){
                workOrderInfo.billingDataValue = String.valueof(newCase.Consumer_Contribution_Amount__c);
            }
            if(newCase.Currency_Code__c != null){
                workOrderInfo.costDataCurrency = newCase.Currency_Code__c;
                workOrderInfo.billingDataCurrency = newCase.Currency_Code__c;
            }
            if(newCase.Account.Tax_Number__c != null && newCase.Account.Tax_Number__c != ''){
                workOrderInfo.ownerAddressDataSocialFiscalnumber = newCase.Account.Tax_Number__c;
            }
            
  }     
    
    
 
    Global static void sendWorkOrderRequest_NoFuture(Map<Id, Case> lstCasesToUpdate,Map<Id,Boolean> insertoperation) 
    {     
       //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
        B2C_MulesoftServices reqMs = new B2C_MulesoftServices();
        set<id> caseid = lstCasesToUpdate.keyset();
        List<B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject> workOrderClassList = new List<B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject>();
        if(!caseid.IsEmpty() && caseid!=null ){
            List<Case> caseObjList = new List<Case>(); //2779983
            caseObjList=B2C_CaseDAO.getWorkOrderCase(caseid);  //2779983
            Map<Id,Datetime> mapofWOStatusDateValue = new Map<Id,DateTime>();
             //2779983
            for(CaseHistory chis : [select OldValue, NewValue,field,createddate,caseid from CaseHistory where field='Work_Order_Status__c' and caseid in:caseid]){
                Datetime latestrecord;
                if(mapofWOStatusDateValue.containskey(chis.caseid)){
                    latestrecord= mapofWOStatusDateValue.get(chis.caseid);
                    if(latestrecord < chis.createddate){
                        mapofWOStatusDateValue.put(chis.caseid,chis.createddate);
                    }
                }
                else{
                    mapofWOStatusDateValue.put(chis.caseid,chis.createddate);
                }
            }
            Map<String,Language__c> languageISOMap = new Map<String,Language__c>();
            languageISOMap = Language__c.getAll();
            List<Case>listofCaseupdate = new List<Case>();
           
        if(!caseObjList.IsEmpty() && caseObjList!=null){
                for(Case newcase:caseObjList){
                    B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo = new B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject(); 
                    B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort req 
                        = new B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort();
                    Boolean response;
                    Boolean isInsert= insertoperation.get(newcase.id); 
                    // Setting the header attributes
                    Blob headerValue = Blob.valueOf('CC-Salesforce:wvgYOIJ02ED[/kS');
                    String authorizationHeader = 'Basic '+ EncodingUtil.base64Encode(headerValue);
                    req.inputHttpHeaders_x = new Map<String,String>();
                    req.inputHttpHeaders_x.put('Authorization',authorizationHeader);
                    if(newcase.Workshop__r.Claimer_Id__c !=null && newcase.Workshop__r.Claimer_Id__c !='')
                        req.inputHttpHeaders_x.put('claimerId', newcase.Workshop__r.Claimer_Id__c); 
                    //Capturing the Work Order Information
                    workOrderInfo.mainDataManufacturerName = 'PHILIPS';
                    workOrderInfo.mainDataVersionNumber = 14;
                    workOrderInfo.ownerAddressDataAdditionName = '';
                    workOrderInfo.mainDataIncidentNumberCall = newCase.CaseNumber; 
                    Datetime latesttime = mapofWOStatusDateValue.get(newCase.id);
                    if(isInsert != null){
                        if(newCase.Work_Order_Status__c == '111 - Order created partly'){
                            workOrderInfo.mainDataBatchDocumenttype = 'ORD';
                        }else{
                            workOrderInfo.mainDataBatchDocumenttype = 'ORU';
                        }    
                    }
                    if(latesttime != null) {
                        workOrderInfo.statusDataTimeStamp = String.valueof(latesttime.format(latestTimeFormat)); 
                    }
                    //added by Saheli Pal (Li-on battery)
                    if(newcase.Li_ion_battery_Issue__c== true && newcase.workshop__r.name.contains('Infotip')) {
                        workOrderInfo.SafetyIssueFlag = 'true';
                    }
                    if(newcase.Li_ion_battery_Issue__c== false && newcase.workshop__r.name.contains('Infotip')) {
                        workOrderInfo.SafetyIssueFlag = 'false';
                    }
                    //END
                    sendMethod4(newCase,workOrderInfo);
                    sendMethod5(newCase,workOrderInfo);
                    sendMethod6(newCase,workOrderInfo);
                    
                    if(isInsert!=null && newCase.Workshop__r.Claimer_Id__c!= '2296186' && isInsert==true && !Test.isRunningTest()){
                       
                           if(newCase.External_Work_Order_Number__c!= null && newCase.External_Work_Order_Number__c!= ''){
                                    workOrderInfo.statusDataDescription = statusOrder;
                                    String shortWOStatus1 = (workOrderInfo.statusDataDescription).substring(0,3);
                                    workOrderInfo.statusDataState = shortWOStatus1;
                                    //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
                    			    //This function will send updated data to mulesoft using integration
                    			    if((workOrderInfo.ownerAddressDataStreet != '' && workOrderInfo.ownerAddressDataStreet != null )&& (workOrderInfo.ownerAddressDataStreetNo != '' && workOrderInfo.ownerAddressDataStreetNo != null)) {
                                            workOrderInfo.ownerAddressDataStreet = workOrderInfo.ownerAddressDataStreet.replace(workOrderInfo.ownerAddressDataStreetNo, '');
                                    }           
                    				response = reqMS.updateWorkOrderInformation(workOrderInfo);
                    			}
                                else{   
                                   try{   
                                        //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2 //This function will send data to mulesoft using integration
                    				   if((workOrderInfo.ownerAddressDataStreet != '' && workOrderInfo.ownerAddressDataStreet != null )&& 
                                         (workOrderInfo.ownerAddressDataStreetNo != '' && workOrderInfo.ownerAddressDataStreetNo != null)) {
                                            workOrderInfo.ownerAddressDataStreet = workOrderInfo.ownerAddressDataStreet.replace(workOrderInfo.ownerAddressDataStreetNo, '');
                                        }
                    					response = reqMS.createWorkOrderInformation(workOrderInfo); 
                                    }
                                    catch(Exception e){
                                        newCase.Work_Order_Status__c = statusDesc;
                                        lstCasesToUpdate.remove(newCase.id);
                                        listofCaseupdate.add(newCase);
                                        workOrderInfo.StatusDataDescription = statusDesc;
                                        workOrderInfo.StatusDataState='I12';
                                        workOrderClassList.add(workOrderInfo);
                                        B2C_WorkOrderInformationIterator.WorkOrderIteratorOutBound(workOrderClassList,e.getStackTraceString() + '..' + String.valueOf(e));
                                        captureErrorLog.logError('outbound', e.getStackTraceString(), e.getMessage() , '', String.valueOf(e.getLineNumber()), 'Salesforce');
                                        throw e;
                                    }
                                }
                     
                        
                        if(isInsert==false && !Test.isRunningTest()){
                            
                                //US220660 - This field is used to send the case number back to workshops if it failed to send it on an insert.
                                if(newCase.Send_Case_Number_TNT_Update__c == True){
                                    newCase.Send_Case_Number_TNT_Update__c = False;
                                    listofCaseupdate.add(newcase);
                                    workOrderInfo.statusDataDescription = statusOrder;
                                    String shortWOStatus1 = (workOrderInfo.statusDataDescription).substring(0,3);
                                    workOrderInfo.statusDataState = shortWOStatus1;
                                    //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
                    			    //This function will send updated data to mulesoft using integration
                    			    if((workOrderInfo.ownerAddressDataStreet != '' && workOrderInfo.ownerAddressDataStreet != null ) && 
                                       (workOrderInfo.ownerAddressDataStreetNo != '' && workOrderInfo.ownerAddressDataStreetNo != null)) {
                                            workOrderInfo.ownerAddressDataStreet = workOrderInfo.ownerAddressDataStreet.replace(workOrderInfo.ownerAddressDataStreetNo, '');
                                    } 
                                    response = reqMS.updateWorkOrderInformation(workOrderInfo);
                    			}
                                else if(newCase.External_Work_Order_Number__c== null && newCase.External_Work_Order_Number__c== ''){
                                    try{	
                                        //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
                    					//This function will send data to mulesoft using integration
                    				if((workOrderInfo.ownerAddressDataStreet != '' && workOrderInfo.ownerAddressDataStreet != null )&& 
                                       (workOrderInfo.ownerAddressDataStreetNo != ''&& workOrderInfo.ownerAddressDataStreetNo != null)) {
                                            workOrderInfo.ownerAddressDataStreet = workOrderInfo.ownerAddressDataStreet.replace(workOrderInfo.ownerAddressDataStreetNo, '');
                                        }
                    					response = reqMS.createWorkOrderInformation(workOrderInfo);
                    				}
                                    catch(Exception e){
                                        newCase.Work_Order_Status__c = statusDesc;
                                        lstCasesToUpdate.remove(newCase.id);
                                        listofCaseupdate.add(newCase);
                                        workOrderInfo.StatusDataDescription = statusDesc;
                                        workOrderInfo.StatusDataState='I12';
                                        workOrderClassList.add(workOrderInfo);
                                        B2C_WorkOrderInformationIterator.WorkOrderIteratorOutBound(workOrderClassList,e.getStackTraceString() + '..' + String.valueOf(e));
                                        captureErrorLog.logError('outbound', e.getStackTraceString(), String.valueOf(e.getLineNumber()), '', '', 'Salesforce');
                                        throw e;
                                    }
                                }
                                else{
                                   try{
                                        //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
                    					//This function will send updated data to mulesoft using integration
                    					 if((workOrderInfo.ownerAddressDataStreet != '' && workOrderInfo.ownerAddressDataStreet != null ) &&
                                             (workOrderInfo.ownerAddressDataStreetNo != '' && workOrderInfo.ownerAddressDataStreetNo != null)){
                                            workOrderInfo.ownerAddressDataStreet = workOrderInfo.ownerAddressDataStreet.replace(workOrderInfo.ownerAddressDataStreetNo, '');
                                        }  
                    					  response = reqMS.updateWorkOrderInformation(workOrderInfo);
                    					//code end                                                                              
                                    }
                                    catch(Exception e){
                                        newCase.Work_Order_Status__c = statusDesc;
                                        lstCasesToUpdate.remove(newCase.id);
                                        listofCaseupdate.add(newCase);
                                        workOrderInfo.StatusDataDescription = statusDesc;
                                        workOrderInfo.StatusDataState='I12';
                                        workOrderClassList.add(workOrderInfo);
                                        B2C_WorkOrderInformationIterator.WorkOrderIteratorOutBound(workOrderClassList,e.getStackTraceString() + '..' + String.valueOf(e));
                                        captureErrorLog.logError('outbound', e.getStackTraceString(), e.getMessage() , '', String.valueOf(e.getLineNumber()), 'Salesforce');
                                        throw e;
                                    }
                                }
                            
                        } 
                    }
                }
                //Update Case Again
                if(listofCaseupdate.size()>0){  
                    try{                  
                    update listofCaseupdate;
                    }catch(DmlException e){        
                      system.debug('Exception occured in updating listofCaseupdate in method sendWorkOrderRequest_NoFuture :-'+e.getMessage());
                      captureErrorLog.logError('outbound', e.getStackTraceString(), String.valueOf(e.getLineNumber()), '', '', 'Salesforce');
                   }
                }
            }           
        }
        
    }

    public static void sendMethod4(Case newCase, B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo){
        if(newCase.Workshop__c != null){
            workOrderInfo.mainDataCustomerIDCall = newCase.Workshop__r.Name;
            workOrderInfo.workshopAddressDataName = newCase.Workshop__r.Name;
            if(newCase.Workshop__r.BillingStreet!=null){
                workOrderInfo.workshopAddressDataStreet = newCase.Workshop__r.BillingStreet;
            }
            if(newCase.Workshop__r.BillingPostalCode!=null){
                workOrderInfo.workshopAddressDataZipcode = newCase.Workshop__r.BillingPostalCode;
            }
            if(newCase.Workshop__r.BillingCity!=null){
                workOrderInfo.workshopAddressDataCity = newCase.Workshop__r.BillingCity;
            }
            if(newCase.Workshop__r.Phone!=null){
                workOrderInfo.workshopAddressDataContactPhone = newCase.Workshop__r.Phone;
            }
            if(newCase.Workshop__r.Claimer_Id__c!=null && newCase.Workshop__r.Claimer_Id__c!='') {
                workOrderInfo.workshopAddressDataIdentificationNumber = newCase.Workshop__r.Claimer_Id__c;
            }
            if(newCase.Workshop__r.Other_Email__c != null){
                workOrderInfo.workshopAddressDataContactEMail = newCase.Workshop__r.Other_Email__c;
            }
        }
        if(newCase.Work_Order_No__c != null && newCase.Work_Order_No__c != ''){
                workOrderInfo.mainDataIncidentNumberManufacturer = newCase.Work_Order_No__c;
        }
            if(newCase.Product__c != null){
                if(newCase.Product__r.Product_Country__c != null && newCase.Product__r.Product_Country__c != ''){
                    workOrderInfo.mainDataManufacturerCountryID = newCase.Product__r.Product_Country__c;
                }
                if(newCase.Product__r.Brand__c != null && newCase.Product__r.Brand__c != ''){
                    workOrderInfo.productDataBrand= newCase.Product__r.Brand__c;
                }
                if(newCase.Product__r.Name != null){
                    workOrderInfo.productDataProductTypeNumber= newCase.Product__r.Name;
                }
            }
            if(newCase.Asset != null){
                if(newCase.Asset.SerialNumber != null){
                    workOrderInfo.productDataSerialNumber= newCase.Asset.SerialNumber;
                }
                if(newCase.Asset.PurchaseDate != null){
                    workOrderInfo.productDataPurchaseDate = String.valueof(newCase.Asset.PurchaseDate);
                }
                if(newCase.Asset.Contract_Number__c!=null && newCase.Asset.Contract_Number__c!=''){
                    workOrderInfo.productDataExtendedGuaranteeNumber = newCase.Asset.Contract_Number__c;
                }
                if(newCase.Asset.Extended_Warranty__c != null && newCase.Asset.Extended_Warranty__c){
                    workOrderInfo.productDataExtendedGuaranteeNumberProof='true' ;
                }
                else{
                        workOrderInfo.productDataExtendedGuaranteeNumberProof='false' ;
                    }
            }
            workOrderInfo.productDataProductTypeNumberSWAP = '';
            workOrderInfo.productDataReasonForSWAP = '';
            workOrderInfo.repairDataErrorDescriptionConfirmed = '';
            workOrderInfo.pickupLogDataTransportDataForwarderData = '';
            workOrderInfo.pickupLogDataTransportDataUniqueOrderID = '';
                    //workOrderInfo.statusDataTimeStamp = '';
            if(newCase.Forwarder_Data__c!=null && newCase.Forwarder_Data__c!=''){
                workOrderInfo.returnLogDataTransportDataForwarderData = newCase.Forwarder_Data__c;
            }
            if(newCase.Tracking_Number__c !=null && newCase.Tracking_Number__c !=''){
                workOrderInfo.returnLogDataTransportDataUniqueOrderID = newCase.Tracking_Number__c;
            }
            if(newCase.Work_Order_Creation_Date__c!=null){
                workOrderInfo.repairDataOriginCreationDate = String.valueof(newCase.Work_Order_Creation_Date__c.format(latestTimeFormat));
            }
            if(newCase.AssetId != null){
                workOrderInfo.productDataSecondSerialNumber = String.valueof(newCase.AssetId).substring(0,15);
            }
            if(newCase.External_Work_Order_Number__c!= null && newCase.External_Work_Order_Number__c!= ''){
                workOrderInfo.mainDataIncidentNumberWorkshop =newCase.External_Work_Order_Number__c;
            }
            if(newCase.lastmodifiedbyid!= null){
                workOrderInfo.repairDataCallCenterAgentID=newCase.Lastmodifiedby.alias;
            }
            if(newCase.Work_Order_Warranty__c!= null){
                workOrderInfo.repairDataTypeOfOrder=newCase.Work_Order_Warranty__c;
            }
            if(newCase.Service_Scenario__c!= null){
                workOrderInfo.repairDataHandlingType=newCase.Service_Scenario__c;
            }                    
            if(newCase.Account != null && newCase.Account.RecordTypeId == accBusinessRecordTypeId){
                workOrderInfo.repairDataHandlingCustomerGroup = 'D';
                workOrderInfo.ownerAddressDataCustomerGroup = 'D';
                workOrderInfo.ownerAddressDataSalutation = '';
                workOrderInfo.ownerAddressDataContactPerson = '';
                workOrderInfo.ownerAddressDataFirstName = '';
                workOrderInfo.ownerAddressDataAdditionName = '';
                //US 158489 language mapping for business account
                if(newCase.Account.Language__c!=null){
                    Language__c ISOLanguage = languageISOMap.get(newCase.Account.Language__c);
                        if(ISOLanguage != null)
                            workOrderInfo.ownerAddressDataLanguage = ISOLanguage.ISO_Code__c;
                        }               
                        if(newCase.Account.Other_Email__c != null){
                            workOrderInfo.ownerAddressDataContactEMail = newCase.Account.Other_Email__c;
                        }
                        if(newCase.Workshop__r.Requires_Combined_Address__c){
                            //Send combined street and house number
                            workOrderInfo.ownerAddressDataStreet = newCase.Account.billingStreet;
                        }
                        else{
                           workOrderInfo.ownerAddressDataStreetNo = newCase.Account.Billing_House_Number__c;
                           workOrderInfo.ownerAddressDataStreet = newCase.Account.billingStreet;
                        }
                        if(newCase.Account.BillingPostalCode != null){
                            workOrderInfo.ownerAddressDataZipcode = newCase.Account.BillingPostalCode;
                        }
                        if(newCase.Account.BillingCity != null){
                            workOrderInfo.ownerAddressDataCity = newCase.Account.BillingCity;
                        }
                        if(newCase.Account.BillingCountry !=null){
                            workOrderInfo.ownerAddressDataCountry = newCase.Account.BillingCountryCode;
                        }
                        workOrderInfo.ownerAddressDataContactPhone2 = '';
                        if(newCase.Account.BillingState !=null){
                            workOrderInfo.ownerAddressDataState = newCase.Account.BillingStateCode;
                        }
                        if(newCase.Account.Name != null){
                            //workOrderInfo.ownerAddressDataContactPerson = newCase.Account.Name; Change made to Switch the Account Name 
                            workOrderInfo.ownerAddressDataName= newCase.Account.Name;
                        }
                        if(newCase.Account.Phone != null){
                            workOrderInfo.ownerAddressDataContactPhone = newCase.Account.Phone;
                        }
                        if(newCase.Account.Fax !=null){
                            workOrderInfo.ownerAddressDataContactFax = newCase.Account.Fax;
                        }
                        if(newCase.Accountid !=null){
                            workOrderInfo.ownerAddressDataIdentificationNumber = newCase.Accountid;
                        }
                    }    
		
    }  
    
    public static void sendMethod5(Case newCase, B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo){
        if(newCase.Account != null && newCase.Account.RecordTypeId == accPersonRecordTypeId){
            workOrderInfo.repairDataHandlingCustomerGroup = 'E';
            workOrderInfo.ownerAddressDataCustomerGroup = 'E';
            if(newCase.Account.Language__c!=null){
                Language__c ISOLanguage = languageISOMap.get(newCase.Account.Language__c);
                            if(ISOLanguage != null)
                                workOrderInfo.ownerAddressDataLanguage = ISOLanguage.ISO_Code__c;
            }               
            if(newCase.Account.Salutation != null){
                workOrderInfo.ownerAddressDataSalutation = newCase.Account.Salutation;
            }
            if(newCase.Account.LastName != null){
                workOrderInfo.ownerAddressDataName = newCase.Account.LastName;
            }
            if(newCase.Account.FirstName != null){
                workOrderInfo.ownerAddressDataFirstName = newCase.Account.FirstName;
            }
            if(newCase.Account.PersonEmail != null){
                workOrderInfo.ownerAddressDataContactEMail = newCase.Account.PersonEmail;
            }
            if(newCase.Account.PersonMobilePhone != null){
                workOrderInfo.ownerAddressDataContactPhone2 = newCase.Account.PersonMobilePhone;
            }
            workOrderInfo.ownerAddressDataAdditionName = '';
            if(newCase.Workshop__r.Requires_Combined_Address__c){
               workOrderInfo.ownerAddressDataStreet = newCase.Account.PersonOtherStreet;
            }
            else{
                 workOrderInfo.ownerAddressDataStreetNo = newCase.Account.Home_House_Number__c;
                workOrderInfo.ownerAddressDataStreet = newCase.Account.Home_Street__c;
            }
            if(newCase.Account.PersonOtherStreet!=null || newCase.Account.billingStreet !=null || newCase.Account.Home_Street__c !=null || 
               newCase.Account.Mailing_Street__c !=null || newCase.Account.Shipping_Street__c !=null) {
                    if (newCase.Account.PersonOtherStreet !=null)
                        workOrderInfo.ownerAddressDataStreet = newCase.Account.PersonOtherStreet;
                    else if (newCase.Account.Home_Street__c !=null)
                        workOrderInfo.ownerAddressDataStreet = newCase.Account.Home_Street__c;
                    else if (newCase.Account.Billing_Street__c !=null)
                        workOrderInfo.ownerAddressDataStreet = newCase.Account.billingStreet;
                    else if (newCase.Account.Mailing_Street__c !=null)
                        workOrderInfo.ownerAddressDataStreet = newCase.Account.Mailing_Street__c;
                    else
                        workOrderInfo.ownerAddressDataStreet = newCase.Account.Shipping_Street__c;
            } 
            if(newCase.Account.PersonOtherPostalCode != null){
                workOrderInfo.ownerAddressDataZipcode = newCase.Account.PersonOtherPostalCode;
            }
            if(newCase.Account.PersonOtherCity != null){
                workOrderInfo.ownerAddressDataCity = newCase.Account.PersonOtherCity;
            }
            if(newCase.Account.PersonOtherCountry !=null){
                workOrderInfo.ownerAddressDataCountry = newCase.Account.PersonOtherCountryCode;
            }
            if(newCase.Account.PersonOtherState !=null){
                workOrderInfo.ownerAddressDataState = newCase.Account.PersonOtherStateCode;
            }
            if(newCase.Account.Name != null){
                workOrderInfo.ownerAddressDataContactPerson = newCase.Account.Name;
            }
            if(newCase.Account.PersonHomePhone != null){
                workOrderInfo.ownerAddressDataContactPhone = newCase.Account.PersonHomePhone;
            }
            if(newCase.Account.Fax !=null){
                workOrderInfo.ownerAddressDataContactFax = newCase.Account.Fax;
            }
            if(newCase.Accountid !=null){
                workOrderInfo.ownerAddressDataIdentificationNumber = newCase.Accountid;
            }
        }
     }
    
     public static void sendMethod6(Case newCase, B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo){
            if(newCase.Error_Description__c!=null){
                workOrderInfo.repairDataErrorDescription = newCase.Error_Description__c;
            }
            if(newCase.Appointment_Date__c!=null){
                workOrderInfo.repairDataRepairPreferredAppointmentDate = String.valueof(newCase.Appointment_Date__c);
            }
            if(newCase.Appointment_Time__c!=null){
                workOrderInfo.repairDataRepairPreferredAppointmentInfo = newCase.Appointment_Time__c;
            }
            if(newCase.Account.Permission_Granted__c!=null){
                        workOrderInfo.repairDataConsumerDataConsent = newCase.Account.Permission_Granted__c;
            }
            if(newCase.Replacement_Order_Status__c!=null && newCase.Replacement_Order_Status__c.contains('R55')){
                if(newCase.Ship_To_Consumer__c == true){
                    workOrderInfo.statusDataDescription = 'XX3 - Product send to consumer by Central Repair workshop';
                    String ShortWOStatus = (workOrderInfo.statusDataDescription).substring(0,3);
                    workOrderInfo.statusDataState = ShortWOStatus;
                }
                else{
                    workOrderInfo.statusDataDescription = '315 - Replacement set shipped';
                    String ShortWOStatus = (workOrderInfo.statusDataDescription).substring(0,3);
                    workOrderInfo.statusDataState = ShortWOStatus;
                    }
            }
            else if(newCase.Work_Order_Status__c!=null){
                    workOrderInfo.statusDataDescription = newCase.Work_Order_Status__c;
                    String ShortWOStatus = (newCase.Work_Order_Status__c).substring(0,3);
                    workOrderInfo.statusDataState = ShortWOStatus;
            }
            if(newCase.External_Comments__c!=null && newCase.External_Comments__c!=''){
                    workOrderInfo.statusDataCommentExternal = newCase.External_Comments__c;
            }
            if(newCase.Internal_Comments__c!=null && newCase.Internal_Comments__c!=''){
                    workOrderInfo.statusDataCommentInternal = newCase.Internal_Comments__c;
            }
            if(newCase.Condition_Code__c!= null && newCase.Condition_Code__c!= ''){
                    workOrderInfo.repairDataErrorConditionCode=newCase.Condition_Code__c;
            }
            if(newCase.Symptom_Code__c!= null && newCase.Symptom_Code__c!= ''){
                    workOrderInfo.repairDataErrorSymptomCode=newCase.Symptom_Code__c;
            }
            if(newCase.Repair_Code__c!= null && newCase.Repair_Code__c!= '') {
                    workOrderInfo.repairDataErrorRepairCode=newCase.Repair_Code__c;
            }    
              //new field mapping for RMS
            if(newCase.Refund_Amount__c !=null){
                    workOrderInfo.costDataTotalAmount = String.valueof(newCase.Refund_Amount__c);
            }
            if(newCase.Consumer_Contribution_Amount__c != null){
                    workOrderInfo.billingDataValue = String.valueof(newCase.Consumer_Contribution_Amount__c);
            }
            if(newCase.Currency_Code__c != null){
                    workOrderInfo.costDataCurrency = newCase.Currency_Code__c;
                    workOrderInfo.billingDataCurrency = newCase.Currency_Code__c;
            }
            if(newCase.Account.Tax_Number__c != null && newCase.Account.Tax_Number__c != ''){
                        workOrderInfo.ownerAddressDataSocialFiscalnumber = newCase.Account.Tax_Number__c;
            }
     } 
        
}