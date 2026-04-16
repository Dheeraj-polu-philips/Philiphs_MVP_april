/**
@Classname :      B2C_Map_DSDF_CDM_Mulesoft
@Description :    This class is written to convert DSDF to CDM(mulesoft) format and vice versa
@Author:           Anup Kulkarni
@Modified by:      Anup Kulkarni
@modified on:    29-Nov-@021
**/

public class B2C_Map_DSDF_CDM_Mulesoft {

    public static set<string> SetOfInbnd_OutBoundVaribales = new set<string>{
        'attachmentDataURL',
        'billingDataCurrency',
        'billingDataValue',
        'claimDataSupplierClaimIDNumber',
        'costDataCurrency',
        'costDataTotalAmount',
        'costDataValue',
        'Inbound Variables',
        'mainDataBatchDocumenttype',
        'mainDataCustomerIDCall',
        'mainDataIncidentNumberCall',
        'mainDataIncidentNumberManufacturer',
        'mainDataIncidentNumberWorkshop',
        'mainDataManufacturerCountryID',
        'mainDataManufacturerName',
        'mainDataSystemResultInfo',
        'mainDataVersionNumber',
        'ownerAddressDataAdditionName',
        'ownerAddressDataCity',
        'ownerAddressDataContactEMail',
        'ownerAddressDataContactFax',
        'ownerAddressDataContactPerson',
        'ownerAddressDataContactPhone',
        'ownerAddressDataContactPhone2',
        'ownerAddressDataCountry',
        'ownerAddressDataCustomerGroup',
        'ownerAddressDataFirstName',
        'ownerAddressDataIdentificationNumber',
        'ownerAddressDataLanguage',
        'ownerAddressDataName',
        'ownerAddressDataSalutation',
        'ownerAddressDataSocialFiscalnumber',
        'ownerAddressDataState',
        'ownerAddressDataStreet',
        'ownerAddressDataStreetNo',
        'ownerAddressDataZipcode',
        'partDataReturnDestination',
        'pickupLogDataTransportDataForwarderData',
        'pickupLogDataTransportDataUniqueOrderID',
        'productDataBrand',
        'productDataExtendedGuaranteeNumber',
        'productDataExtendedGuaranteeNumberProof',
        'productDataProductTypeNumber',
        'productDataProductTypeNumberSWAP',
        'productDataPurchaseDate',
        'productDataReasonForSWAP',
        'productDataSecondSerialNumber',
        'productDataSerialNumber',
        'productDataWarrantyCardSerie',
        'recipientLogAddressDataCity',
        'recipientLogAddressDataContactPhone',
        'recipientLogAddressDataCountry',
        'recipientLogAddressDataIdentificationNumbe',
        'recipientLogAddressDataName',
        'recipientLogAddressDataStreet',
        'recipientLogAddressDataZipcode',
        'repairDataCallCenterAgentID',
        'repairDataConsumerDataConsent',
        'repairDataErrorConditionCode',
        'repairDataErrorDescription',
        'repairDataErrorDescriptionConfirmed',
        'repairDataErrorRepairCode',
        'repairDataErrorSymptomCode',
        'repairDataHandlingCustomerGroup',
        'repairDataHandlingType',
        'repairDataOriginCreationDate',
        'repairDataRepairPreferredAppointmentDate',
        'repairDataRepairPreferredAppointmentInfo',
        'repairDataTypeOfOrder',
        'recipientLogAddressDataIdentificationNumber',
        'returnLogDataTransportDataForwarderData',
        'returnLogDataTransportDataUniqueOrderID',
        'statusDataCommentExternal',
        'statusDataCommentInternal',
        'statusDataConsumerStateDescription',
        'statusDataDescription',
        'statusDataState',
        'statusDataTimeStamp',
        'workshopAddressDataCity',
        'workshopAddressDataContactEMail',
        'workshopAddressDataContactPhone',
        'workshopAddressDataIdentificationNumber',
        'workshopAddressDataName',
        'workshopAddressDataStreet',
        'workshopAddressDataZipcode',
         //added by Saheli Pal (Li-on)
        'SafetyIssueFlag',
         //END
        //Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue:START
        'billingAddressDataCity',
        'billingAddressDataContactPhone',
        'billingAddressDataCountry',
        'billingAddressDataIdentificationNumber',
        'billingAddressDataName',
        'billingAddressDataStreet',
        'billingAddressDataZipcode'
        //Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue:END
    };

   //this function converts XC3/Repair order and XC4/Replacement order to CDM structure B2C_XC3Repairorder2shops_Mulesoft
    public static B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft ConvertDSDFtoCDM(B2C_XC3Repairorder2shopsMmXC3Repairorder.WorkOrderWrapperObject WorkOrderInformation,B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject replacementOrderInformation) {
        try{
            System.debug('ConvertDSDFtoCDM_started');
            String strBody;
            
            if(replacementOrderInformation != null){
                //Convert WorkOrderInformation to Json and Map(string and object)
                strBody = JSON.serializepretty(replacementOrderInformation);  
            }else 
            {
                strBody = JSON.serializepretty(WorkOrderInformation);
                //strBody = JSON.serialize(WorkOrderInformation);
            }
            
            //strBody1 = String.valueOf(strBody);
            Map <String, Object> WorkOrderJsonMap = (Map <String, Object>) JSON.deserializeUntyped(strBody);
            //Map <String, Object> WorkOrderJsonMap = (Map <String, Object>)JSON.deserialize(strBody);
            
            system.debug('WorkOrderJsonMap : ' + WorkOrderJsonMap);
            //GET CDM JSON String
            //B2C_CDMJsonString_Mulesoft CDMJsonString_MS = new B2C_CDMJsonString_Mulesoft();
            String CDMvalueToBeReplaced = B2C_CDMJsonString_Mulesoft();//CDM to DSDF mapping place in the local function
            String DSDFMapValues = '\n';
            for (String variableToBeReplaced: SetOfInbnd_OutBoundVaribales) { //mainDataManufacturerCountryID
                if(WorkOrderJsonMap.containskey(variableToBeReplaced)){
                    String WO_variable_value = String.valueOf(WorkOrderJsonMap.get(variableToBeReplaced)); //WorkOrderJson.get('mainDataManufacturerCountryID'));
                    If(String.isEmpty(WO_variable_value)) {
                        //Only for replacement order ,if email and phone are null then send ""
                        if(replacementOrderInformation != null && (variableToBeReplaced == 'ownerAddressDataContactEMail' || variableToBeReplaced == 'ownerAddressDataContactPhone' ) ){ 
                            CDMvalueToBeReplaced = CDMvalueToBeReplaced.replace( variableToBeReplaced +'_value' , '');
                        }
                        else if(replacementOrderInformation != null && variableToBeReplaced == 'claimDataSupplierClaimIDNumber'){
                            system.debug('inside if >>');
                            CDMvalueToBeReplaced = CDMvalueToBeReplaced.replace( variableToBeReplaced +'_value' , '|||||');
                        }
                        else //if varible value is null then send 'null'
                        {
                            CDMvalueToBeReplaced = CDMvalueToBeReplaced.replace('"' + variableToBeReplaced +'_value' +'"' ,'null' );
                        }
                        
                    }
                    else{
                        if((variableToBeReplaced == 'repairDataErrorDescription') || (variableToBeReplaced == 'workshopAddressDataStreet') || (variableToBeReplaced == 'ownerAddressDataStreet') || (variableToBeReplaced == 'recipientLogAddressDataStreet') || (variableToBeReplaced == 'statusDataDescription') || (variableToBeReplaced == 'ownerAddressDataContactPhone') || (variableToBeReplaced == 'ownerAddressDataContactPhone2') || (variableToBeReplaced == 'recipientLogAddressDataContactPhone') || (variableToBeReplaced == 'workshopAddressDataContactPhone') || (variableToBeReplaced == 'ownerAddressDataContactEMail') ||(variableToBeReplaced == 'statusDataCommentExternal') || (variableToBeReplaced == 'statusDataCommentInternal')){
                            system.debug('inside new escape code');
                            //WO_variable_value = WO_variable_value.replaceAll('\\r', '.');
                            //WO_variable_value = WO_variable_value.replaceAll('\\n', '.');
                            //WO_variable_value = WO_variable_value.replaceAll('\\r\\n', '.');
                            //WO_variable_value = WO_variable_value.replaceAll('\r\n', '.');
                            //WO_variable_value = WO_variable_value.replaceAll('\n', '.');
                            //WO_variable_value = WO_variable_value.replaceAll('\r', '.');
                            //WO_variable_value = WO_variable_value.replaceAll('\t','');
                            WO_variable_value = WO_variable_value.replaceAll('\"','');
                            //WO_variable_value = WO_variable_value.replaceAll('\\\\','');
                            //WO_variable_value = EncodingUtil.URLENCODE(WO_variable_value,'UTF-8');
                        }
                        
                        CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\\r', '.');
                        CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\\n', '.');
                        CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\\r\\n', '.');
                        CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\r\n', '.');
                        CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\n', '.');
                        CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\r', '.');
                        CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\t','');
                        //CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\"','');
                        CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\\\\','');
                        CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\u2022','');
                        
                        //CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('\r\n|\n|\r','');//remove any new line in a field 
                        CDMvalueToBeReplaced = CDMvalueToBeReplaced.replace(variableToBeReplaced+'_value', WO_variable_value); //replace('mainDataManufacturerCountryID_value', 14.00)
                        DSDFMapValues = DSDFMapValues + variableToBeReplaced +':' + WO_variable_value + '\n';//for display purpose
                        
                    }
                }
                else{
                    
                    CDMvalueToBeReplaced = CDMvalueToBeReplaced.replace('"' + variableToBeReplaced +'_value' +'"' ,'null' ); //replace('mainDataManufacturerCountryID_value', 14.00)
                }
                if(WorkOrderJsonMap.containskey('ownerAddressDataIdentificationNumber')) {
                    Object val = WorkOrderJsonMap.get('ownerAddressDataIdentificationNumber');
                    val = (val!=null ? val.toString().unescapeHtml4() : val);
                    WorkOrderJsonMap.put('ownerAddressDataIdentificationNumber', val);
                }
            }
            System.debug('DSDFMapValues_are:   '+ DSDFMapValues);
            System.debug('WorkOrderJsonMap:   '+ WorkOrderJsonMap);
            
            //-------REPLACE DATA In HEADER----------------------//
            string   XCorrelationID  =B2C_MulesoftServices.getXCorrelationID(WorkOrderJsonMap);//WO160-0028237919-NA-ORU-I12-2436218
            List<String> ListXCorrelationID = XCorrelationID.split('-'); //WO160-0028237919-NA-ORU-I12-2436218
            string   ClaimerID = ListXCorrelationID[ListXCorrelationID.size()-1];//get last element claimer id 2436218
            CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('XCorrelationID_value',XCorrelationID );
            CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('ClaimerID_value', ClaimerID);
            //String currentTime = DateTime.now().format('yyyy-MM-dd\'T\'hh:mm:ss.SSS\'Z\'');
            CDMvalueToBeReplaced = CDMvalueToBeReplaced.replaceAll('capabilityConsumerTimestamp_value', DateTime.now().format('yyyyMMddhhmmssSSS'));
            //-------REPLACE DATA In HEADER END----------------------//
            
            //system.debug('CDMvalueToBeReplaced: ' + CDMvalueToBeReplaced);
            
            String CDMJson = B2C_Map_DSDF_CDM_Mulesoft.replaceReserveKeywordsInJSON(CDMvalueToBeReplaced,false);
            system.debug('WorkOrderInformation_after_removing_keywords - ' + CDMJson);
            B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft WorkOrderInformation_Ms  = (B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft) JSON.deserializeStrict(CDMJson, B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft.class);
            //system.debug('Formatted_CDM_JSON : ' + JSON.serializepretty(WorkOrderInformation_Ms )) ;
            System.debug('ConvertDSDFtoCDM_ended');
            return WorkOrderInformation_Ms;
        }
        
        catch(exception ex) {
            captureErrorLog.logError('', ex.getStackTraceString(), String.valueOf(ex.getLineNumber()), '', '', 'Salesforce');
            throw ex;
        }
    }

   //XXXXXXXXNEED to make changes for inbound COmment
    public static B2C_WorkOrderClass.WorkOrderWrapperObject ConvertCDMtoDSDF(B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft WorkOrderInfo_Ms) {
        try {
            B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation = new B2C_WorkOrderClass.WorkOrderWrapperObject();
            B2C_XC3Repairorder2shops_Mulesoft.body WorkOrderInformation_Ms = WorkOrderInfo_Ms.body;
            
            if (WorkOrderInformation_Ms != null) {
                if (WorkOrderInformation_Ms.ServiceWorkOrder != null) {
                    //WorkOrderInformation.mainDataVersionNumber                = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[0].VersionNumber;   //Hardcode string "14";
                    //WorkOrderInformation.mainDataManufacturerName             = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct. ManufacturerName; WorkOrderInformation_Ms.ServiceWorkOrder.Hardcode string "Philips";
                    if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct != null) {
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported != null) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported.size() > 0) {
                                
                                WorkOrderInformation.mainDataSystemResultInfo = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[0].CaseStatus.Description;
                                
                                if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[0].Incidents != null) {
                                    if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[0].Incidents.size() > 0) {
                                        WorkOrderInformation.mainDataIncidentNumberCall = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[0].Incidents[0].IncidentNumber;
                                        //Infotip CAPA
                                        WorkOrderInformation.ErrorDescription = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[0].Incidents[0].ErrorDescription;
                                        //End
                                    }
                                    if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[0].Incidents.size() > 1) {
                                        WorkOrderInformation.mainDataCustomerIDCall = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[0].Incidents[1].IncidentNumber;
                                    }
                                }
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported.size() > 1) {
                                WorkOrderInformation.mainDataBatchDocumenttype = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[1].UserLanguage;
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported.size() > 3) {
                                
                                WorkOrderInformation.repairDataErrorConditionCode = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].Incidents[0].ErrorConditionCode;
                                WorkOrderInformation.repairDataErrorDescription = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].Incidents[0].ErrorDescription;
                                WorkOrderInformation.repairDataErrorDescriptionConfirmed = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].Incidents[1].ErrorDescription;
                                WorkOrderInformation.repairDataErrorSymptomCode = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].Incidents[1].ErrorSymptomCode;
                                //Infotip CAPA
                                WorkOrderInformation.CaseId = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].CaseId;
                                system.debug('origin/caseId'+WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].CaseId);
                                WorkOrderInformation.IncidentID = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].IncidentID;
                                system.debug('domain/incidentId'+WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].IncidentID);
                                WorkOrderInformation.CasePriority = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].CasePriority;
                                WorkOrderInformation.UserLanguage = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].UserLanguage;
                                WorkOrderInformation.LoggedByUser = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].LoggedByUser;
                                WorkOrderInformation.CaseNumber = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.CasesReported[3].CaseNumber;    
                                //End
                            }
                        }
                        
                        WorkOrderInformation.mainDataManufacturerCountryID = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.ManufacturerCountry;
                        WorkOrderInformation.mainDataIncidentNumberManufacturer = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.ManufacturerNumber;
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Location != null) {
                            WorkOrderInformation.mainDataIncidentNumberWorkshop = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Location.LocationNumber; //, InstalledProduct/LocationType="workshop";
                            WorkOrderInformation.workshopAddressDataName = WorkOrderInformation_Ms.ServiceWorkOrder.Installedproduct.Location.LocationCode;
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Location.Addresses != null) {
                                if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Location.Addresses.size() > 0) {
                                    WorkOrderInformation.workshopAddressDataCity = WorkOrderInformation_Ms.ServiceWorkOrder.Installedproduct.Location.Addresses[0].City;
                                    WorkOrderInformation.workshopAddressDataZipcode = WorkOrderInformation_Ms.ServiceWorkOrder.Installedproduct.Location.Addresses[0].POBoxPostalCode;
                                    WorkOrderInformation.workshopAddressDataStreet = WorkOrderInformation_Ms.ServiceWorkOrder.Installedproduct.Location.Addresses[0].StreetAddressLine1;
                                    
                                }
                            }
                            
                            
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Location.ContactPoints != null) {
                                if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Location.ContactPoints.size() > 0) {
                                    WorkOrderInformation.workshopAddressDataIdentificationNumber = WorkOrderInformation_Ms.ServiceWorkOrder.Installedproduct.Location.ContactPoints[0].ContactPointID;
                                    WorkOrderInformation.workshopAddressDataContactPhone = WorkOrderInformation_Ms.ServiceWorkOrder.Installedproduct.Location.ContactPoints[0].Value; //where IInstalledproduct[.Location.ContactPoints[0].ContactPointSystem="Phone";
                                }
                                if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Location.ContactPoints.size() > 2) {
                                    WorkOrderInformation.workshopAddressDataContactEMail = WorkOrderInformation_Ms.ServiceWorkOrder.Installedproduct.Location.ContactPoints[2].Value; //where Installedproduct[.Location.ContactPoints[2].ContactPointSystem="Email";
                                }
                                
                            }
                        }
                        
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.ActivityLogs != null) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.ActivityLogs.size() > 2) {
                                WorkOrderInformation.statusDataCommentExternal = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.ActivityLogs[2].CommentExternal;
                                WorkOrderInformation.statusDataCommentInternal = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.ActivityLogs[2].CommentInternal;
                            }
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.businesspartnerroles != null) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.businesspartnerroles.size() > 0) {
                                
                                WorkOrderInformation.ownerAddressDataSocialFiscalnumber = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.BusinessPartnerRoles[0].BusinessPartner.Names[0].NameID;
                                
                                
                                if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.businesspartnerroles[0].businesspartner.Addresses != null) {
                                    WorkOrderInformation.costDataValue = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.BusinessPartnerRoles[0].BusinessPartner.Addresses[0].EntityUniqueID;
                                }
                                //if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.businesspartnerroles[0].businesspartner.ContactPoints != null) {
                                //if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.businesspartnerroles[0].businesspartner.ContactPoints.size() > 0) {
                                //}
                                //if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.businesspartnerroles[0].businesspartner.ContactPoints.size() > 3) {
                                //}
                                
                                //}
                                
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.businesspartnerroles.size() > 4) {
                                
                                
                                WorkOrderInformation.ownerAddressDataCity = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Addresses[0].city;
                                WorkOrderInformation.ownerAddressDataZipcode = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Addresses[0].poboxpostalcode;
                                WorkOrderInformation.ownerAddressDataState = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Addresses[0].region;
                                WorkOrderInformation.ownerAddressDataStreet = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Addresses[0].StreetAddressLine1;
                                WorkOrderInformation.ownerAddressDataStreetNo = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Addresses[0].StreetAddressLine2;
                                WorkOrderInformation.ownerAddressDataCustomerGroup = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.BusinessPartnerTypes[0].Type;
                                WorkOrderInformation.ownerAddressDataContactEMail = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[0].Value; //where installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[0].Value;//ContactPointSystem="Email";
                                WorkOrderInformation.ownerAddressDataContactFax = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[1].Value; //where installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[1].Value;//ContactPointSystem="Fax";
                                WorkOrderInformation.ownerAddressDataLanguage = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.LanguageofCommunication;
                                WorkOrderInformation.ownerAddressDataContactPerson = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Names[0].EntityUniqueID;
                                WorkOrderInformation.ownerAddressDataFirstName = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Names[0].FirstName;
                                //WorkOrderInformation.ownerAddressDataAdditionName = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Names[0].LastName;
                                WorkOrderInformation.ownerAddressDataSalutation = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Names[0].Suffix;
                                WorkOrderInformation.ownerAddressDataIdentificationNumber = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Addresses[0].housenumber;
                                WorkOrderInformation.ownerAddressDataCountry = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Addresses[0].country;
                                WorkOrderInformation.ownerAddressDataContactPhone = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[2].Value; //where installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[2].Value;//ContactPointSystem="Phone";
                                WorkOrderInformation.ownerAddressDataContactPhone2 = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[3].Value; //ContactPoints[3].Value;where installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[3].Value;//ContactPointSystem="Phone";
                                if(String.isBlank(WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[2].Value) &&
                                   String.isNotBlank(WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[3].Value) ){
                                       WorkOrderInformation.ownerAddressDataContactPhone =   WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.ContactPoints[2].Value;  
                                   }
                                if(String.isNotBlank(WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Addresses[0].AddressId)){
                                    WorkOrderInformation.ownerAddressDataName = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[4].BusinessPartner.Addresses[0].AddressId;//changed from NameID,LastName
                                }else
                                {
                                    WorkOrderInformation.ownerAddressDataName =  WorkOrderInformation.ownerAddressDataFirstName;
                                }
                                
                            }
                            WorkOrderInformation.recipientLogAddressDataCity = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[11].BusinessPartner.Addresses[0].city;
                            WorkOrderInformation.recipientLogAddressDataCountry = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[11].BusinessPartner.Addresses[0].country;
                            WorkOrderInformation.recipientLogAddressDataIdentificationNumber = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[11].BusinessPartner.Addresses[0].housenumber;
                            WorkOrderInformation.recipientLogAddressDataZipcode = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[11].BusinessPartner.Addresses[0].poboxpostalcode;
                            WorkOrderInformation.recipientLogAddressDataStreet = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[11].BusinessPartner.Addresses[0].StreetAddressLine1;
                            WorkOrderInformation.recipientLogAddressDataContactPhone = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[11].BusinessPartner.ContactPoints[2].Value; // where installedproduct.BusinessPartnerRoles[11].BusinessPartner.ContactPoints[2].ContactPointSystem="fax";
                            WorkOrderInformation.recipientLogAddressDataName = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[11].BusinessPartner.names[0].NameID;
                            //Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue:START
                            WorkOrderInformation.billingAddressDataCity = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[8].BusinessPartner.Addresses[0].city;
                            WorkOrderInformation.billingAddressDataCountry = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[8].BusinessPartner.Addresses[0].country;
                            WorkOrderInformation.billingAddressDataIdentificationNumber = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[8].BusinessPartner.Addresses[0].housenumber;
                            WorkOrderInformation.billingAddressDataZipcode = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[8].BusinessPartner.Addresses[0].poboxpostalcode;
                            WorkOrderInformation.billingAddressDataStreet = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[8].BusinessPartner.Addresses[0].StreetAddressLine1;
                            WorkOrderInformation.billingAddressDataContactPhone = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[8].BusinessPartner.ContactPoints[2].Value; // where installedproduct.BusinessPartnerRoles[11].BusinessPartner.ContactPoints[2].ContactPointSystem="fax";
                            WorkOrderInformation.billingAddressDataName = WorkOrderInformation_Ms.ServiceWorkOrder.installedproduct.BusinessPartnerRoles[8].BusinessPartner.names[0].NameID;
                            //Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue:END
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.catalogItems != null) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.catalogItems.size() > 0) {
                                
                                WorkOrderInformation.productDataBrand = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.catalogItems[0].ProductHierarchy.OpCompany;
                            }
                        }
                        
                        
                        
                        WorkOrderInformation.productDataProductTypeNumber = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.ProductTypeNumber;
                        String PurchaseDateTime = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.PurchaseDateTime;
                        if(String.isNotBlank(PurchaseDateTime) && PurchaseDateTime != '0000-00-00'){
                            WorkOrderInformation.productDataPurchaseDate = string.valueOf(date.valueOf(PurchaseDateTime).format());//'2021-03-26' to mm/dd/yy  
                        }
                        
                        
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.systeminfo != null) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.systeminfo.size() > 1) {
                                WorkOrderInformation.productDataSerialNumber = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.systeminfo[1].InstalledProductSerialNo;
                            }
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Warranty != null) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Warranty.size() > 0) {
                                WorkOrderInformation.productDataExtendedGuaranteeNumberProof = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Warranty[0].Attachments[0].URL;
                                WorkOrderInformation.productDataExtendedGuaranteeNumber = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Warranty[0].ExtendedGuaranteeNumber;
                                WorkOrderInformation.productDataSecondSerialNumber = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Warranty[0].SecondSerialNumber;
                                WorkOrderInformation.productDataWarrantyCardSerie = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Warranty[0].WarrantyCardSeries;
                            }
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Activitylogs != null) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Activitylogs.size() > 0) {
                                WorkOrderInformation.pickupLogDataTransportDataForwarderData = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Activitylogs[0].forwarderdata; //Activitytype=shipment .forwarderdata
                                WorkOrderInformation.returnLogDataTransportDataForwarderData = WorkOrderInformation_Ms.ServiceWorkOrder.InstalledProduct.Activitylogs[1].forwarderdata; //Activitytype=shipment .forwarderdata;
                            }
                        }
                        
                    }
                    if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders != null) {
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders.size() > 1) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[1].OrderNumber != null) {
                                WorkOrderInformation.productDataProductTypeNumberSWAP = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[1].OrderNumber; //=Replace, use ServiceOrders[1].OrderNumber;
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[1].ReplacementDetails != null) {
                                WorkOrderInformation.productDataReasonForSWAP = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[1].ReplacementDetails.ReplaceReason;
                            }
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders.size() > 2) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].AssociatedPersons != null) {
                                WorkOrderInformation.repairDataCallCenterAgentID = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].AssociatedPersons[0].PersonRoleID; //      For Role.Code - CallCentreAgent;
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].Description != null) {
                                WorkOrderInformation.repairDataConsumerDataConsent = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].Description;
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].HandlingCustomerGroup != null) {
                                WorkOrderInformation.repairDataHandlingCustomerGroup = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].HandlingCustomerGroup; // where ServiceOrderType="Repair";
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].HandlingTypeCode != null) {
                                WorkOrderInformation.repairDataHandlingType = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].HandlingTypeCode;
                            }
                            if(WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].OrderCreatedDateTime !=null){
                                string date1 = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].OrderCreatedDateTime;    
                                WorkOrderInformation.repairDataOriginCreationDate = date1.replace('T',' ') ; //, where ServiceOrderType="Repair";
                                //string OrderCreatedDateTime = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[6].OrderCreatedDateTime;    
                                //WorkOrderInformation.statusDataTimeStamp = date1.replace('T',' ') ; //, where ServiceOrderType="Repair";
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].OrderID != null) {
                                WorkOrderInformation.repairDataTypeOfOrder = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].OrderID;
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].RepairDetails != null) {
                                WorkOrderInformation.repairDataRepairPreferredAppointmentInfo = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].RepairDetails.PreferredAppointmentInfo; // where ServiceOrderType="Repair";
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].RepairDetails != null) {
                                string PreferredAppointmentDateTime = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].RepairDetails.PreferredAppointmentDateTime; 
                                if(String.isNotBlank(PreferredAppointmentDateTime) && PreferredAppointmentDateTime !='-'){
                                    WorkOrderInformation.repairDataRepairPreferredAppointmentDate = string.valueOf(date.valueOf(PreferredAppointmentDateTime).format()) ; //, where ServiceOrderType="Repair";
                                }
                                
                            }
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].RepairDetails != null) {
                                WorkOrderInformation.repairDataErrorRepairCode = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[2].RepairDetails.RepairCode; // where ServiceOrderType="Repair";
                                
                            }
                        }	
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders.size() > 3) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[3].Invoices != null) {
                                WorkOrderInformation.billingDataCurrency = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[3].Invoices[0].InvoiceItems[0].Payment.Currency_x;
                                WorkOrderInformation.billingDataValue = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[3].Invoices[0].TotalInvoiceValue;
                            }
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders.size() > 4) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[4].Deliveries != null) {
                                WorkOrderInformation.pickupLogDataTransportDataUniqueOrderID = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[4].Deliveries[0].DeliveryItems[0].Shipment.OrderNumber; // where ServiceOrder[4].Deliveries[0].DeliveryItems[0].Shipment.ShippingType="Pickup";
                            }
                            
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders.size() > 5) {
                            if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[4].Deliveries != null) {
                                WorkOrderInformation.returnLogDataTransportDataUniqueOrderID = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[5].Deliveries[0].DeliveryItems[0].Shipment.OrderNumber; // where ServiceOrder[5].Deliveries[0].DeliveryItems[0].Shipment.ShippingType="Return";
                            }
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders.size() > 6) {
                            WorkOrderInformation.statusDataDescription                      = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[6].Description;
                            WorkOrderInformation.statusDataConsumerStateDescription         = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[6].ExtendedCode;
                            if(WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[6].OrderCreatedDateTime !=null){
                                string OrderCreatedDateTime = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[6].OrderCreatedDateTime;    
                                WorkOrderInformation.statusDataTimeStamp = OrderCreatedDateTime.replace('T',' ') ; //, where ServiceOrderType="Repair";
                            }
                            
                            WorkOrderInformation.statusDataState = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[6].Status;
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders.size() > 7) {
                            WorkOrderInformation.claimDataSupplierClaimIDNumber = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[7].Invoices[0].Claims[0].RelatedClaimIDNumber;
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders.size() > 8) {
                            WorkOrderInformation.partDataReturnDestination = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[8].Deliveries[0].DeliveryItems[0].Shipment.PickUpDetails.ReturnLocationDetails.LocationCode;
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders.size() > 9) {
                            WorkOrderInformation.costDataCurrency = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[9].Invoices[0].Currency_x;
                            WorkOrderInformation.costDataTotalAmount = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[9].Invoices[0].TotalInvoiceValue;
                        }
                        if (WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders.size() > 10) {
                            WorkOrderInformation.attachmentDataURL = WorkOrderInformation_Ms.ServiceWorkOrder.ServiceOrders[10].Attachments[0].URL;                        
                        }
                    }
                }
            }
            
            system.debug('WorkOrderInformation:' + JSON.serializepretty(WorkOrderInformation));
            return WorkOrderInformation;
        }
        catch(exception ex) {
            captureErrorLog.logError('', ex.getStackTraceString(), String.valueOf(ex.getLineNumber()), '', '', 'Salesforce');
            throw ex;
        }  
    }

    //this function replaces Reserve keyowrd in json.eg 'case' => 'case_x'
    public static String replaceReserveKeywordsInJSON(String data, boolean mapFlag) {
        try {
            System.debug('replaceReserveKeywordsInJSON_started');
            //1.reaplce deafult values setin json
            //header data
            data = data.replace('"' + 'json' +'"' ,'null' );
            data = data.replace('"' + 'RepairOrder' +'"' ,'null' );
            data = data.replace('"' + 'philips-repair-order-api' +'"' ,'null' );
            //data = data.replace('"' + 'XC' +'"' ,'null' );
            //body data
            data = data.replaceAll('&#124;', '|');
            data = data.replace('"' + 'MAIN_DATA' +'"' ,'null' );
            data = data.replace('"' + 'PRODUCT_DATA' +'"' ,'null' );
            data = data.replace('"' + 'PICKUPLOG_DATA' +'"' ,'null' );
            data = data.replace('"' + 'RETURNLOG_DATA' +'"' ,'null' );
            data = data.replace('"' + 'DEALER_ADDRESS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'OWNER_ADDRESS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'SUBMITTER_ADDRESS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'SERVICE_ADDRESS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'RETURN_ADDRESS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'BILLING_ADDRESS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'PICKUPLOG_ADDRESS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'RETURNLOG_ADDRESS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'RECIPIENTLOG_ADDRESS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'STATUS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'REFERENCE_DATA' +'"' ,'null' );
            data = data.replace('"' + 'PART_DATA' +'"' ,'null' );
            data = data.replace('"' + 'COST_DATA' +'"' ,'null' );
            data = data.replace('"' + 'REPAIR_DATA' +'"' ,'null' );
            data = data.replace('"' + 'WORKSHOP_ADDRESS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'BILLING_DATA-BILLING_DATA-BILLING_DATA-BILLING_DATA-BILLING_DATA-BILLING_DATA' +'"' ,'null' );
            data = data.replace('"' + 'BILLING_DATA' +'"' ,'null' );
            data = data.replace('"' + 'BILLING_DATA-BILLING_DATA' +'"' ,'null' );
            data = data.replace('"' + 'PICKUPLOG_DATA-PICKUPLOG_DATA' +'"' ,'null' );
            data = data.replace('"' + 'RETURNLOG_DATA-RETURNLOG_DATA' +'"' ,'null' );
            data = data.replace('"' + 'STATUS_DATA-STATUS_DATA' +'"' ,'null' );
            data = data.replace('"' + 'CLAIM_DATA' +'"' ,'null' );
            data = data.replace('"' + 'CLAIM_DATA-CLAIM_DATA' +'"' ,'null' );
            data = data.replace('"' + 'ATTACHMENT_DATA' +'"' ,'null' );
            data = data.replace('"' + 'cid:337511100892-ATTACHMENT_DATA' +'"' ,'null' );
            //data = data.replaceAll('\r\n','.');//remove any new line in a field 
            //data = data.replaceAll('\t','');
            //data = data.replaceAll('\\\\','');
            
            
            //2.Replace replaces Reserve keyowrd in json 'case' => 'case_x'
            // Regex to match the start of the line and the key
            // surrounded by quotes and ending with a colon
            String regexFormat = '(?m)^\\s*"{0}"\\s*:';//'(?m)^\\s*"{0}"\\s*:'; orginal
            
            // Replacement format of the new key surrounded by
            // quotes and ending with a colon
            String replacementFormat = '"{0}":';//'"{0}":'
            
            // A map of existing key to replacement key
            Map < String, String > replacementsDSDFtoMS = new Map < String, String > {
                'Case_x' => 'Case',
                    'Service_Work_Order' => 'Service Work Order',
                    'Group_x' => 'Group',
                    'Organization_x' => 'Organization',
                    'Number_x' => 'Number',
                    'System_x' => 'System',
                    'Currency_x' => 'Currency',
                    'XCorrelationID' => 'X-Correlation-ID'
                    //'WorkOrderWrapperObject_mulesoft' => 'Body'
                    
                    };
                        //Reverse of above map
                        Map < String, String > replacementsMStoDSDF = new Map < String, String > {
                            //'Case' => 'Case_x',
                            'Service Work Order' => 'Service_Work_Order',
                                'Group' => 'Group_x',
                                'Organization' => 'Organization_x',
                                'Number' => 'Number_x',
                                'System' => 'System_x',
                                'Currency' => 'Currency_x',
                                'X-Correlation-ID' => 'XCorrelationID'
                                
                                //'Body' => 'WorkOrderWrapperObject_mulesoft'
                                //'MAIN_DATA' => 'abcd'
                                /*'Created By' => 'Created_By',
'Integration Status' => 'Integration_Status',
'Last Modified By' => 'Last Modified_By',
'Decision Integration Status' => 'Decision_Integration_Status',
'Business Cluster' => 'Business_Cluster'*/
                                
                                
                                };
                                    Map < String, String > replacements = new Map < String, String > ();
            system.debug('replacementsDSDFtoMS'+replacementsDSDFtoMS);
            system.debug('replacementsMStoDSDF'+replacementsMStoDSDF);
            if (mapFlag == true) { //Use replacementsDSDFtoMS if sending   data to   mulesoft
                replacements = replacementsDSDFtoMS;
            } else { //Use replacementsMStoDSDF if receiving data from mulesoft
                replacements = replacementsMStoDSDF;
            }
            // Since our JSON can come in formatted however the
            // endpoint wants, we need to format it to a standard
            // we know and can handle
            System.debug('replaceReserveKeywords JSON :' + data );
            String formattedJSON = JSON.serializePretty(JSON.deserializeUntyped(data));
            
            // Iterate over all the keys we want to replace
            for (String key: replacements.keySet()) {
                // Generate our regex based on the key
                String regex = String.format( regexFormat, new List < String > {key});
                // Generate our replacement
                String replacement = String.format(  replacementFormat, new List < String > { replacements.get(key)  }    );
                
                // Find all and replace
                formattedJSON = formattedJSON.replaceAll(regex, replacement);
            }
            System.debug('replaceReserveKeywordsInJSON_ended');
            return formattedJSON;
        }
        catch(exception ex) {
            captureErrorLog.logError('', ex.getStackTraceString(), String.valueOf(ex.getLineNumber()), '', '', 'Salesforce');
            throw ex;
        }
    }

    public static String DisplayDSDFValues(Map<String,String>MapofWOInformation) {
        
        //Map <String, Object> WorkOrderJsonMap = (Map <String, Object>) JSON.deserializeUntyped(strBody);
        //system.debug('WorkOrderJsonMap : ' + WorkOrderJsonMap);
        //GET CDM JSON String
        //B2C_CDMJsonString_Mulesoft CDMJsonString_MS = new B2C_CDMJsonString_Mulesoft();
        //String CDMvalueToBeReplaced = B2C_CDMJsonString_Mulesoft();//CDM to DSDF mapping place in the local function
        try {
            String DSDFMapValues = '\n';
            for (String Key: MapofWOInformation.keySet()) { //mainDataManufacturerCountryID
                String WO_variable_value = String.valueOf(MapofWOInformation.get(Key)); //WorkOrderJson.get('mainDataManufacturerCountryID'));                
                If(String.isEmpty(WO_variable_value)) {
                    //WO_variable_value = ''; //Replace null values with empty space
                    //CDMvalueToBeReplaced = CDMvalueToBeReplaced.replace('"' + variableToBeReplaced +'_value' +'"' ,'null' );
                }
                else{
                    //CDMvalueToBeReplaced = CDMvalueToBeReplaced.replace(variableToBeReplaced+'_value', WO_variable_value); //replace('mainDataManufacturerCountryID_value', 14.00)
                    DSDFMapValues = DSDFMapValues + Key +':' + WO_variable_value + '\n';//for display purpose
                }        
            }
            return DSDFMapValues;
        }
        catch(exception ex) {
            captureErrorLog.logError('', ex.getStackTraceString(), String.valueOf(ex.getLineNumber()), '', '', 'Salesforce');
            throw ex;
        }          
    }
    
    public static String B2C_CDMJsonString_Mulesoft() {
        String recipientLogData = 'RECIPIENTLOG_ADDRESS_DATA';
        String CDMjson = 
'{' +
'  "Header": {' +
'    "Type": "json",' +
'    "Resource": "RepairOrder",' +
'    "Source": "philips-repair-order-api",' +
'    "X-Correlation-ID": "XCorrelationID_value",' +
'    "CapabilityProvider": "",' +
'    "CapabilityConsumer": "XC",' +
'    "capabilityConsumerTimestamp": "capabilityConsumerTimestamp_value"' +
'  },' +
'  "Body": {' +
'    "ServiceWorkOrder": {' +
'      "InstalledProduct": {' +
'        "InstalledProductID": "MAIN_DATA",' +
'        "DealerProductNumber": "PRODUCT_DATA",' +
'        "SystemInfo": [' +
'          {' +
'            "IntegrationStatus": "PRODUCT_DATA",' +
'            "InstalledProductSerialNo": "PRODUCT_DATA"' +
'          },' +
'          {' +
'            "InstalledProductSerialNo": "productDataSerialNumber_value"' +
'          },' +
'          {' +
'            "InstalledProductSerialNo": "PRODUCT_DATA"' +
'          },' +
'          {' +
'            "InstalledProductID": "MAIN_DATA"' +
'          }' +
'        ],' +
'        "ProductName": "PRODUCT_DATA",' +
'        "SupplierPurchasePriceCurrency": "PRODUCT_DATA",' +
'        "PurchaseDateTime": "productDataPurchaseDate_value",' +
'        "SlipDocNumber": "PRODUCT_DATA",' +
'        "SalesDateTime": "PRODUCT_DATA",' +
'        "SupplierDeliveryNote": "PRODUCT_DATA",' +
'        "ProductTypeNumber": "productDataProductTypeNumber_value",' +
'        "SupplierPurchasePrice": "PRODUCT_DATA",' +
'        "Stockware": "PRODUCT_DATA",' +
'        "Color": "PRODUCT_DATA",' +
'        "CashRegisterNumber": "PRODUCT_DATA",' +
'        "FieldInstallationExtensions": "PRODUCT_DATA",' +
'        "ProductionDateTime": "PRODUCT_DATA",' +
'        "FieldInstallationType": "PRODUCT_DATA",' +
'        "NoSerialNumber": "PRODUCT_DATA",' +
'        "AcquisitionType": "PRODUCT_DATA",' +
'        "EAN": "PRODUCT_DATA",' +
'        "ProductionCode": "PRODUCT_DATA",' +
'        "SupplierPurchaseCountry": "PRODUCT_DATA",' +
'        "InstalledDateTime": "PRODUCT_DATA",' +
'        "BusinessPartnerRoles": [' +
'          {' +
'            "BusinessPartner": {' +
'              "BusinessPartnerTypes": [' +
'                {' +
'                  "Type": "MAIN_DATA"' +
'                }' +
'              ],' +
'              "Names": [' +
'                {' +
'                  "EntityUniqueID": "costDataValue_value",' +
'                  "NameID": "ownerAddressDataSocialFiscalnumber_value"' +
'                }' +
'              ]' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Names": [' +
'                {' +
'                  "FirstName": "PICKUPLOG_DATA"' +
'                }' +
'              ],' +
'              "BPUniqueID": "PICKUPLOG_DATA"' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Names": [' +
'                {' +
'                  "FirstName": "RETURNLOG_DATA"' +
'                }' +
'              ],' +
'              "BPUniqueID": "RETURNLOG_DATA"' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Addresses": [' +
'                {' +
'                  "Building": "DEALER_ADDRESS_DATA",' +
'                  "HouseNumber": "DEALER_ADDRESS_DATA",' +
'                  "StreetAddressLine2": "DEALER_ADDRESS_DATA",' +
'                  "StreetAddressLine1": "DEALER_ADDRESS_DATA",' +
'                  "City": "DEALER_ADDRESS_DATA",' +
'                  "POBoxPostalCode": "DEALER_ADDRESS_DATA",' +
'                  "Country": "DEALER_ADDRESS_DATA",' +
'                  "Region": "DEALER_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "BusinessPartnerTypes": [' +
'                {' +
'                  "Type": "DEALER_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "Names": [' +
'                {' +
'                  "EntityUniqueID": "DEALER_ADDRESS_DATA",' +
'                  "Suffix": "DEALER_ADDRESS_DATA",' +
'                  "NameID": "DEALER_ADDRESS_DATA",' +
'                  "FirstName": "DEALER_ADDRESS_DATA",' +
'                  "LastName": "DEALER_ADDRESS_DATA",' +
'                  "Prefix": "DEALER_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "LanguageofCommunication": "DEALER_ADDRESS_DATA",' +
'              "ContactPoints": [' +
'                {' +
'                  "ContactPointSystem": "EMAIL",' +
'                  "Value": "DEALER_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "FAX",' +
'                  "Value": "DEALER_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "DEALER_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "DEALER_ADDRESS_DATA"' +
'                }' +
'              ]' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Addresses": [' +
'                {' +
'                  "Building": "OWNER_ADDRESS_DATA",' +
'                  "HouseNumber": "ownerAddressDataIdentificationNumber_value",' +
'                  "StreetAddressLine2": "ownerAddressDataStreetNo_value",' +
'                  "StreetAddressLine1": "ownerAddressDataStreet_value",' +
'                  "City": "ownerAddressDataCity_value",' +
'                  "POBoxPostalCode": "ownerAddressDataZipcode_value",' +
'                  "Country": "ownerAddressDataCountry_value",' +
'                  "Region": "ownerAddressDataState_value",' +
'                  "AddressId": "ownerAddressDataName_value"' +
'                }' +
'              ],' +
'              "BusinessPartnerTypes": [' +
'                {' +
'                  "BPTypeID": "Owner",' +
'                  "Type": "ownerAddressDataCustomerGroup_value"' +
'                }' +
'              ],' +
'              "Identifiers": [' +
'                {' +
'                  "System": "ownerAddressDataIdentificationNumber",' +
'                  "Value": "ownerAddressDataIdentificationNumber_value"' +
'                },' +
'                {' +
'                  "System": "ownerAddressDataSocialFiscalnumber",' +
'                  "Value": "ownerAddressDataSocialFiscalnumber_value"' +
'                }' +
'              ],' +
'              "Names": [' +
'                {' +
'                  "EntityUniqueID": "ownerAddressDataContactPerson_value",' +
'                  "Suffix": "ownerAddressDataSalutation_value",' +
'                  "FirstName": "ownerAddressDataFirstName_value",' +
'                  "LastName": "ownerAddressDataName_value",' +
'                  "Prefix": "OWNER_ADDRESS_DATA",' +
'                  "NameID": "ownerAddressDataAdditionName_value"' +
'                }' +
'              ],' +
'              "LanguageofCommunication": "ownerAddressDataLanguage_value",' +
'              "ContactPoints": [' +
'                {' +
'                  "ContactPointSystem": "EMAIL",' +
'                  "Value": "ownerAddressDataContactEMail_value"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "FAX",' +
'                  "Value": "ownerAddressDataContactFax_value"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "ownerAddressDataContactPhone_value"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "ownerAddressDataContactPhone2_value"' +
'                },' +
'                {' +
'                  "ContactPointSystem": null,' +
'                  "Value": null' +
'                },' +
'                {' +
'                  "ContactPointSystem": null,' +
'                  "Value": null' +
'                }' +
'              ]' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Addresses": [' +
'                {' +
'                  "Building": "SUBMITTER_ADDRESS_DATA",' +
'                  "HouseNumber": "SUBMITTER_ADDRESS_DATA",' +
'                  "StreetAddressLine2": "SUBMITTER_ADDRESS_DATA",' +
'                  "StreetAddressLine1": "SUBMITTER_ADDRESS_DATA",' +
'                  "City": "SUBMITTER_ADDRESS_DATA",' +
'                  "POBoxPostalCode": "SUBMITTER_ADDRESS_DATA",' +
'                  "Country": "SUBMITTER_ADDRESS_DATA",' +
'                  "Region": "SUBMITTER_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "BusinessPartnerTypes": [' +
'                {' +
'                  "Type": "SUBMITTER_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "Names": [' +
'                {' +
'                  "EntityUniqueID": "SUBMITTER_ADDRESS_DATA",' +
'                  "Suffix": "SUBMITTER_ADDRESS_DATA",' +
'                  "NameID": "SUBMITTER_ADDRESS_DATA",' +
'                  "FirstName": "SUBMITTER_ADDRESS_DATA",' +
'                  "LastName": "SUBMITTER_ADDRESS_DATA",' +
'                  "Prefix": "SUBMITTER_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "LanguageofCommunication": "SUBMITTER_ADDRESS_DATA",' +
'              "ContactPoints": [' +
'                {' +
'                  "ContactPointUse": "EMAIL",' +
'                  "Value": "SUBMITTER_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointUse": "FAX",' +
'                  "Value": "SUBMITTER_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointUse": "PHONE",' +
'                  "Value": "SUBMITTER_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointUse": "PHONE",' +
'                  "Value": "SUBMITTER_ADDRESS_DATA"' +
'                }' +
'              ]' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Addresses": [' +
'                {' +
'                  "Building": "SERVICE_ADDRESS_DATA",' +
'                  "HouseNumber": "SERVICE_ADDRESS_DATA",' +
'                  "StreetAddressLine2": "SERVICE_ADDRESS_DATA",' +
'                  "StreetAddressLine1": "SERVICE_ADDRESS_DATA",' +
'                  "City": "SERVICE_ADDRESS_DATA",' +
'                  "POBoxPostalCode": "SERVICE_ADDRESS_DATA",' +
'                  "Country": "SERVICE_ADDRESS_DATA",' +
'                  "Region": "SERVICE_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "BusinessPartnerTypes": [' +
'                {' +
'                  "Type": "SERVICE_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "Names": [' +
'                {' +
'                  "EntityUniqueID": "SERVICE_ADDRESS_DATA",' +
'                  "Suffix": "SERVICE_ADDRESS_DATA",' +
'                  "NameID": "SERVICE_ADDRESS_DATA",' +
'                  "FirstName": "SERVICE_ADDRESS_DATA",' +
'                  "LastName": "SERVICE_ADDRESS_DATA",' +
'                  "Prefix": "SERVICE_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "LanguageofCommunication": "SERVICE_ADDRESS_DATA",' +
'              "ContactPoints": [' +
'                {' +
'                  "ContactPointUse": "EMAIL",' +
'                  "Value": "SERVICE_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointUse": "FAX",' +
'                  "Value": "SERVICE_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointUse": "PHONE",' +
'                  "Value": "SERVICE_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointUse": "PHONE",' +
'                  "Value": "SERVICE_ADDRESS_DATA"' +
'                }' +
'              ]' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Addresses": [' +
'                {' +
'                  "Building": "RETURN_ADDRESS_DATA",' +
'                  "HouseNumber": "RETURN_ADDRESS_DATA",' +
'                  "StreetAddressLine2": "RETURN_ADDRESS_DATA",' +
'                  "StreetAddressLine1": "RETURN_ADDRESS_DATA",' +
'                  "City": "RETURN_ADDRESS_DATA",' +
'                  "POBoxPostalCode": "RETURN_ADDRESS_DATA",' +
'                  "Country": "RETURN_ADDRESS_DATA",' +
'                  "Region": "RETURN_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "BusinessPartnerTypes": [' +
'                {' +
'                  "Type": "RETURN_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "Names": [' +
'                {' +
'                  "EntityUniqueID": "RETURN_ADDRESS_DATA",' +
'                  "Suffix": "RETURN_ADDRESS_DATA",' +
'                  "NameID": "RETURN_ADDRESS_DATA",' +
'                  "FirstName": "RETURN_ADDRESS_DATA",' +
'                  "LastName": "RETURN_ADDRESS_DATA",' +
'                  "Prefix": "RETURN_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "LanguageofCommunication": "RETURN_ADDRESS_DATA",' +
'              "ContactPoints": [' +
'                {' +
'                  "ContactPointSystem": "EMAIL",' +
'                  "Value": "RETURN_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "FAX",' +
'                  "Value": "RETURN_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "RETURN_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "RETURN_ADDRESS_DATA"' +
'                }' +
'              ]' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Addresses": [' +
'                {' +
'                  "Building": "BILLING_ADDRESS_DATA",' +
'                  "HouseNumber": "billingAddressDataIdentificationNumber_value",' +
'                  "StreetAddressLine2": "BILLING_ADDRESS_DATA",' +
'                  "StreetAddressLine1": "billingAddressDataStreet_value",' +
'                  "City": "billingAddressDataCity_value",' +
'                  "POBoxPostalCode": "billingAddressDataZipcode_value",' +
'                  "Country": "billingAddressDataCountry_value",' +
'                  "Region": "BILLING_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "BusinessPartnerTypes": [' +
'                {' +
'                  "Type": "BILLING_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "Names": [' +
'                {' +
'                  "EntityUniqueID": "BILLING_ADDRESS_DATA",' +
'                  "Suffix": "BILLING_ADDRESS_DATA",' +
'                  "NameID": "billingAddressDataName_value",' +
'                  "FirstName": "BILLING_ADDRESS_DATA",' +
'                  "LastName": "BILLING_ADDRESS_DATA",' +
'                  "Prefix": "BILLING_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "LanguageofCommunication": "BILLING_ADDRESS_DATA",' +
'              "ContactPoints": [' +
'                {' +
'                  "ContactPointSystem": "EMAIL",' +
'                  "Value": "BILLING_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "FAX",' +
'                  "Value": "BILLING_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "billingAddressDataContactPhone_value"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "BILLING_ADDRESS_DATA"' +
'                }' +
'              ]' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Addresses": [' +
'                {' +
'                  "Building": "PICKUPLOG_ADDRESS_DATA",' +
'                  "HouseNumber": "PICKUPLOG_ADDRESS_DATA",' +
'                  "StreetAddressLine2": "PICKUPLOG_ADDRESS_DATA",' +
'                  "StreetAddressLine1": "PICKUPLOG_ADDRESS_DATA",' +
'                  "City": "PICKUPLOG_ADDRESS_DATA",' +
'                  "POBoxPostalCode": "PICKUPLOG_ADDRESS_DATA",' +
'                  "Country": "PICKUPLOG_ADDRESS_DATA",' +
'                  "Region": "PICKUPLOG_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "BusinessPartnerTypes": [' +
'                {' +
'                  "Type": "PICKUPLOG_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "Names": [' +
'                {' +
'                  "EntityUniqueID": "PICKUPLOG_ADDRESS_DATA",' +
'                  "Suffix": "PICKUPLOG_ADDRESS_DATA",' +
'                  "NameID": "PICKUPLOG_ADDRESS_DATA",' +
'                  "FirstName": "PICKUPLOG_ADDRESS_DATA",' +
'                  "LastName": "PICKUPLOG_ADDRESS_DATA",' +
'                  "Prefix": "PICKUPLOG_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "LanguageofCommunication": "PICKUPLOG_ADDRESS_DATA",' +
'              "ContactPoints": [' +
'                {' +
'                  "ContactPointSystem": "EMAIL",' +
'                  "Value": "PICKUPLOG_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "FAX",' +
'                  "Value": "PICKUPLOG_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "PICKUPLOG_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "PICKUPLOG_ADDRESS_DATA"' +
'                }' +
'              ]' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Addresses": [' +
'                {' +
'                  "Building": "RETURNLOG_ADDRESS_DATA",' +
'                  "HouseNumber": "RETURNLOG_ADDRESS_DATA",' +
'                  "StreetAddressLine2": null,' +
'                  "StreetAddressLine1": "RETURNLOG_ADDRESS_DATA",' +
'                  "City": "RETURNLOG_ADDRESS_DATA",' +
'                  "POBoxPostalCode": "RETURNLOG_ADDRESS_DATA",' +
'                  "Country": "RETURNLOG_ADDRESS_DATA",' +
'                  "Region": "RETURNLOG_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "BusinessPartnerTypes": [' +
'                {' +
'                  "Type": "RETURNLOG_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "Names": [' +
'                {' +
'                  "EntityUniqueID": "RETURNLOG_ADDRESS_DATA",' +
'                  "Suffix": "RETURNLOG_ADDRESS_DATA",' +
'                  "NameID": "RETURNLOG_ADDRESS_DATA",' +
'                  "FirstName": "RETURNLOG_ADDRESS_DATA",' +
'                  "LastName": "RETURNLOG_ADDRESS_DATA",' +
'                  "Prefix": "RETURNLOG_ADDRESS_DATA"' +
'                }' +
'              ],' +
'              "LanguageofCommunication": "RETURNLOG_ADDRESS_DATA",' +
'              "ContactPoints": [' +
'                {' +
'                  "ContactPointSystem": "EMAIL",' +
'                  "Value": "RETURNLOG_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "FAX",' +
'                  "Value": "RETURNLOG_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "RETURNLOG_ADDRESS_DATA"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "RETURNLOG_ADDRESS_DATA"' +
'                }' +
'              ]' +
'            }' +
'          },' +
'          {' +
'            "BusinessPartner": {' +
'              "Addresses": [' +
'                {' +
'                  "Building": "'+recipientLogData+'",' +
'                  "HouseNumber": "recipientLogAddressDataIdentificationNumber_value",' +
'                  "StreetAddressLine2": "'+recipientLogData+'",' +
'                  "StreetAddressLine1": "recipientLogAddressDataStreet_value",' +
'                  "City": "recipientLogAddressDataCity_value",' +
'                  "POBoxPostalCode": "recipientLogAddressDataZipcode_value",' +
'                  "Country": "recipientLogAddressDataCountry_value",' +
'                  "Region": "'+recipientLogData+'"' +
'                }' +
'              ],' +
'              "BusinessPartnerTypes": [' +
'                {' +
'                  "BPTypeID": "ShipTo",' +
'                  "Type": "'+recipientLogData+'"' +
'                }' +
'              ],' +
'              "Names": [' +
'                {' +
'                  "EntityUniqueID": "'+recipientLogData+'",' +
'                  "Suffix": "'+recipientLogData+'",' +
'                  "NameID": "recipientLogAddressDataName_value",' +
'                  "FirstName": "'+recipientLogData+'",' +
'                  "LastName": "'+recipientLogData+'",' +
'                  "Prefix": "'+recipientLogData+'"' +
'                }' +
'              ],' +
'              "LanguageofCommunication": "'+recipientLogData+'",' +
'              "ContactPoints": [' +
'                {' +
'                  "ContactPointSystem": "EMAIL",' +
'                  "Value": "'+recipientLogData+'"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "FAX",' +
'                  "Value": "'+recipientLogData+'"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "recipientLogAddressDataContactPhone_value"' +
'                },' +
'                {' +
'                  "ContactPointSystem": "PHONE",' +
'                  "Value": "'+recipientLogData+'"' +
'                }' +
'              ]' +
'            }' +
'          }' +
'        ],' +
'        "ActivityLogs": [' +
'          {' +
'            "ForwarderData": "pickupLogDataTransportDataForwarderData_value",' +
'            "ActivityType": "SHIPMENT",' +
'            "LogBookNumber": "PICKUPLOG_DATA",' +
'            "AssociatedFileNames": "PICKUPLOG_DATA",' +
'            "MessageSeqNumber": "PICKUPLOG_DATA"' +
'          },' +
'          {' +
'            "ForwarderData": "returnLogDataTransportDataForwarderData_value",' +
'            "ActivityType": "SHIPMENT",' +
'            "LogBookNumber": "RETURNLOG_DATA",' +
'            "AssociatedFileNames": "RETURNLOG_DATA",' +
'            "MessageSeqNumber": "RETURNLOG_DATA"' +
'          },' +
'          {' +
'            "CommentExternal": "statusDataCommentExternal_value",' +
'            "LogBookNumber": "STATUS_DATA",' +
'            "CreditDocumentNumber": "STATUS_DATA",' +
'            "LogSeqNumber": "STATUS_DATA",' +
'            "CommentInternal": "statusDataCommentInternal_value",' +
'            "AssociatedFileNames": "STATUS_DATA",' +
'            "MessageSeqNumber": "STATUS_DATA"' +
'          },' +
'          {' +
'            "LogSeqNumber": "REFERENCE_DATA",' +
'            "MessageSeqNumber": "REFERENCE_DATA"' +
'          },' +
'          {' +
'            "LogSeqNumber": "PART_DATA",' +
'            "MessageSeqNumber": "PART_DATA"' +
'          },' +
'          {' +
'            "CostCategory": "COST_DATA",' +
'            "MessageSeqNumber": "COST_DATA"' +
'          }' +
'        ],' +
'        "CasesReported": [' +
'          {' +
'            "Incidents": [' +
'              {' +
'                "IncidentType": "MAIN_DATA",' +
'                "IncidentDetails": "MAIN_DATA",' +
'                "IncidentSystem": "MAIN_DATA",' +
'                "IncidentNumber": "mainDataIncidentNumberCall_value",' +
'                "IncidentParentNumber": "mainDataIncidentNumberCall_value"' +
'              },' +
'              {' +
'                "IncidentNumber": "mainDataCustomerIDCall_value"' +
'              }' +
'            ],' +
'            "VersionNumber": "14",' +
'            "LastUpdatedDateTime": "MAIN_DATA",' +
'            "CaseExtensions": [' +
'              {' +
'                "ConditionCode": "MAIN_DATA"' +
'              },' +
'              {' +
'                "ConditionCode": "MAIN_DATA"' +
'              }' +
'            ],' +
'            "LoggedByUser": "MAIN_DATA",' +
'            "CaseStatus": {' +
'              "Description": "mainDataSystemResultInfo_value",' +
'              "Code": "MAIN_DATA"' +
'            },' +
'            "UserLanguage": "MAIN_DATA"' +
'          },' +
'          {' +
'            "UserLanguage": "mainDataBatchDocumenttype_value"' +
'          },' +
'          {' +
'            "CaseExtensions": [' +
'              {' +
'                "Extensions": "PRODUCT_DATA",' +
'                "ConditionCode": "PRODUCT_DATA"' +
'              }' +
'            ]' +
'          },' +
'          {' +
'            "Incidents": [' +
'              {' +
'                "ErrorDescription": "repairDataErrorDescription_value",' + 
'                "ErrorConditionCode": "repairDataErrorConditionCode_value",' +
'                "ErrorCode": "REPAIR_DATA"' +
'              },' +
'              {' +
'                "ErrorDescription": "repairDataErrorDescriptionConfirmed_value",' +
'                "ErrorSymptomCode": "repairDataErrorSymptomCode_value"' +
'              }' +
'            ],' +
'           "Status": "SafetyIssueFlag_value"' +
'          },' +
'          {' +
'            "Incidents": [' +
'              {' +
'                "IncidentNumber": "REFERENCE_DATA"' +
'              }' +
'            ]' +
'          },' +
'          {' +
'            "TechnicalReportNumber": "PART_DATA",' +
'            "Incidents": [' +
'              {' +
'                "InitialFailure": "PART_DATA",' +
'                "ProductionFailure": "PART_DATA",' +
'                "ErrorSymptomCode": "PART_DATA",' +
'                "ErrorCode": "PART_DATA"' +
'              }' +
'            ]' +
'          }' +
'        ],' +
'        "ManufacturerName": "Philips",' +
'        "AssociatedWorkshopNumber": "MAIN_DATA",' +
'        "ManufacturerNumber": "mainDataIncidentNumberManufacturer_value",' +
'        "ManufacturerCountry": "mainDataManufacturerCountryID_value",' +
'        "Warranty": [' +
'          {' +
'            "AccessoriesExtensions": "PRODUCT_DATA",' +
'            "WarrantyCardSeries": "productDataWarrantyCardSerie_value",' +
'            "Attachments": [' +
'              {' +
'                "Url": "productDataExtendedGuaranteeNumberProof_value"' +
'              }' +
'            ],' +
'            "SecondSerialNumber": "productDataSecondSerialNumber_value",' +
'            "Accessories": "PRODUCT_DATA",' +
'            "ExtendedGuaranteeType": "PRODUCT_DATA",' +
'            "WarrantyCardNumber": "PRODUCT_DATA",' +
'            "ExtendedGuaranteeNumber": "productDataExtendedGuaranteeNumber_value"' +
'          }' +
'        ],' +
'        "CatalogItems": [' +
'          {' +
'            "ProductHierarchy": {' +
'              "OpCompany": "productDataBrand_value"' +
'            },' +
'            "Family": "PRODUCT_DATA"' +
'          }' +
'        ],' +
'        "Location": {' +
'          "LocationNumber": "mainDataIncidentNumberWorkshop_value",' +
'          "LocationType": "WORKSHOP",' +
'          "Description": "WORKSHOP_ADDRESS_DATA",' +
'          "AdditionalName": "WORKSHOP_ADDRESS_DATA",' +
'          "ContactPoints": [' +
'            {' +
'              "ContactPointSystem": "PHONE",' +
'              "EntityUniqueID": "WORKSHOP_ADDRESS_DATA",' +
'              "ContactPointId": "workshopAddressDataIdentificationNumber_value",' +
'              "Value": "workshopAddressDataContactPhone_value"' +
'            },' +
'            {' +
'              "ContactPointSystem": "PHONE",' +
'              "Value": "WORKSHOP_ADDRESS_DATA"' +
'            },' +
'            {' +
'              "ContactPointSystem": "EMAIL",' +
'              "Value": "workshopAddressDataContactEMail_value"' +
'            },' +
'            {' +
'              "ContactPointSystem": "FAX",' +
'              "Value": "WORKSHOP_ADDRESS_DATA"' +
'            },' +
'            {' +
'              "ContactPointSystem": "FAX",' +
'              "Value": "WORKSHOP_ADDRESS_DATA"' +
'            }' +
'          ],' +
'          "LocationID": "WORKSHOP_ADDRESS_DATA",' +
'          "LocationCode": "workshopAddressDataName_value",' +
'          "Title": "WORKSHOP_ADDRESS_DATA",' +
'          "Addresses": [' +
'            {' +
'              "StreetAddressLine2": "WORKSHOP_ADDRESS_DATA",' +
'              "StreetAddressLine1": "workshopAddressDataStreet_value",' +
'              "City": "workshopAddressDataCity_value",' +
'              "POBoxPostalCode": "workshopAddressDataZipcode_value",' +
'              "Country": "WORKSHOP_ADDRESS_DATA",' +
'              "Region": "WORKSHOP_ADDRESS_DATA"' +
'            }' +
'          ],' +
'          "ContactPersons": [' +
'            {' +
'              "Person": {' +
'                "Names": [' +
'                  {' +
'                    "FirstName": "WORKSHOP_ADDRESS_DATA"' +
'                  }' +
'                ]' +
'              }' +
'            }' +
'          ]' +
'        }' +
'      },' +
'      "ServiceOrders": [' +
'        {' +
'          "ServiceOrderItems": [' +
'            {' +
'              "OrderItemNumber": "MAIN_DATA"' +
'            }' +
'          ]' +
'        },' +
'        {' +
'          "OrderNumber": "productDataProductTypeNumberSWAP_value",' +
'          "Invoices": [' +
'            {' +
'              "Claims": [' +
'                {' +
'                  "ClaimedValue": "PRODUCT_DATA"' +
'                }' +
'              ],' +
'              "InvoiceNumber": "PRODUCT_DATA"' +
'            },' +
'            {' +
'              "InvoiceNumber": "PRODUCT_DATA"' +
'            }' +
'          ],' +
'          "ServiceOrderType": "REPLACE",' +
'          "ReplacementDetails": {' +
'            "ReplaceReason": "productDataReasonForSWAP_value",' +
'            "ReplacementType": "PRODUCT_DATA"' +
'          },' +
'          "Deliveries": [' +
'            {' +
'              "DeliveryItems": [' +
'                {' +
'                  "Shipment": {' +
'                    "PackageWeight": "PRODUCT_DATA",' +
'                    "PackageNumber": "PRODUCT_DATA"' +
'                  }' +
'                }' +
'              ]' +
'            }' +
'          ]' +
'        },' +
'        {' +
'          "Description": "repairDataConsumerDataConsent_value",' +
'          "OrderID": "repairDataTypeOfOrder_value",' +
'          "RepairDetails": {' +
'            "PreviousRepairNumber": "REPAIR_DATA",' +
'            "RepairCode": "repairDataErrorRepairCode_value",' +
'            "Timeframe": "REPAIR_DATA",' +
'            "RepairOOWRequested": "REPAIR_DATA",' +
'            "RepairOrigin": "REPAIR_DATA",' +
'            "PreviousRepairDate": "REPAIR_DATA",' +
'            "RepairPrice": "REPAIR_DATA",' +
'            "CustomerFixDateTime": "REPAIR_DATA",' +
'            "PreferredAppointmentInfo": "repairDataRepairPreferredAppointmentInfo_value",' +
'            "RepairFeeLimit": "REPAIR_DATA",' +
'            "PreferredAppointmentDateTime": "repairDataRepairPreferredAppointmentDate_value",' +
'            "RepairPriceConfirmed": "REPAIR_DATA"' +
'          },' +
'          "HandlingTypeCode": "repairDataHandlingType_value",' +
'          "OrderCreatedDateTime": "repairDataOriginCreationDate_value",' +
'          "Currency": "REPAIR_DATA",' +
'          "AssociatedPersons": [' +
'            {' +
'              "PersonRoleID": "repairDataCallCenterAgentID_value"' +
'            },' +
'            {' +
'              "PersonRoleID": "REPAIR_DATA"' +
'            },' +
'            {' +
'              "PersonRoleID": "REPAIR_DATA"' +
'            }' +
'          ],' +
'          "OrderCreatedBy": "REPAIR_DATA",' +
'          "TypeOfAccounting": "REPAIR_DATA",' +
'          "ServiceOrderItems": [' +
'            {' +
'              "SoftwareVersion_New": "REPAIR_DATA",' +
'              "SoftwareVersion_Previous": "REPAIR_DATA"' +
'            }' +
'          ],' +
'          "HandlingCustomerGroup": "repairDataHandlingCustomerGroup_value",' +
'          "ServiceOrderType": "REPAIR"' +
'        },' +
'        {' +
'          "Invoices": [' +
'            {' +
'              "InvoiceType": "CONSUMER",' +
'              "InvoiceItems": [' +
'                {' +
'                  "OrderValue": "BILLING_DATA-BILLING_DATA-BILLING_DATA-BILLING_DATA-BILLING_DATA-BILLING_DATA",' +
'                  "Payment": {' +
'                    "HandlingType": "BILLING_DATA",' +
'                    "AdditionalCodes": "BILLING_DATA-BILLING_DATA",' +
'                    "IdentificationCode": "BILLING_DATA",' +
'                    "BankDetails": "BILLING_DATA",' +
'                    "HolderName": "BILLING_DATA",' +
'                    "Number": "BILLING_DATA",' +
'                    "Currency": "billingDataCurrency_value"' +
'                  }' +
'                }' +
'              ],' +
'              "TotalInvoiceValue": "billingDataValue_value"' +
'            }' +
'          ]' +
'        },' +
'        {' +
'          "Invoices": [' +
'            {' +
'              "TotalInvoiceValue": "PICKUPLOG_DATA"' +
'            }' +
'          ],' +
'          "Deliveries": [' +
'            {' +
'              "DeliveryItems": [' +
'                {' +
'                  "Shipment": {' +
'                    "HandlingType": "PICKUPLOG_DATA",' +
'                    "PackagingDepot": "PICKUPLOG_DATA",' +
'                    "DropDetails": {' +
'                      "OwnDeliveryParcelStation": "PICKUPLOG_DATA"' +
'                    },' +
'                    "PackageWeight": "PICKUPLOG_DATA",' +
'                    "OrderNumber": "pickupLogDataTransportDataUniqueOrderID_value",' +
'                    "ShippingReceivingDepot": "PICKUPLOG_DATA",' +
'                    "ShippingOrderingDepot": "PICKUPLOG_DATA",' +
'                    "ShippingInformationLabelInfo": "PICKUPLOG_DATA-PICKUPLOG_DATA",' +
'                    "ShippingCancellationDigit": "PICKUPLOG_DATA",' +
'                    "ShippingNumber": "PICKUPLOG_DATA",' +
'                    "Currency": "PICKUPLOG_DATA",' +
'                    "ShippingParcelLabelNumber": "PICKUPLOG_DATA",' +
'                    "PackageLength": "PICKUPLOG_DATA",' +
'                    "Status": "PICKUPLOG_DATA",' +
'                    "ShippingType": "PICKUP",' +
'                    "PickUpDetails": {' +
'                      "OwnPickupParcelStation": "PICKUPLOG_DATA",' +
'                      "PreferredPickupDateTime": "PICKUPLOG_DATA-PICKUPLOG_DATA"' +
'                    },' +
'                    "InvoiceID": "PICKUPLOG_DATA",' +
'                    "PackageNumber": "PICKUPLOG_DATA",' +
'                    "PackageContainertype": "PICKUPLOG_DATA",' +
'                    "PackageHeight": "PICKUPLOG_DATA",' +
'                    "PackageWidth": "PICKUPLOG_DATA",' +
'                    "PackagingCountry": "PICKUPLOG_DATA"' +
'                  }' +
'                }' +
'              ],' +
'              "DeliveryDateTime": "PICKUPLOG_DATA"' +
'            }' +
'          ]' +
'        },' +
'        {' +
'          "Invoices": [' +
'            {' +
'              "TotalInvoiceValue": "RETURNLOG_DATA"' +
'            }' +
'          ],' +
'          "Deliveries": [' +
'            {' +
'              "DeliveryItems": [' +
'                {' +
'                  "Shipment": {' +
'                    "DropDetails": {' +
'                      "PreferredDeliveryDateTime": "RETURNLOG_DATA-RETURNLOG_DATA",' +
'                      "OwnDeliveryParcelStation": "RETURNLOG_DATA"' +
'                    },' +
'                    "OrderNumber": "returnLogDataTransportDataUniqueOrderID_value",' +
'                    "Currency": "RETURNLOG_DATA",' +
'                    "ShippingType": "RETURN",' +
'                    "InvoiceID": "RETURNLOG_DATA"' +
'                  }' +
'                }' +
'              ],' +
'              "DeliveryDateTime": "RETURNLOG_DATA"' +
'            },' +
'            {' +
'              "DeliveryItems": [' +
'                {' +
'                  "Shipment": {' +
'                    "HandlingType": "RETURNLOG_DATA",' +
'                    "PackagingDepot": "RETURNLOG_DATA",' +
'                    "PackageWeight": "RETURNLOG_DATA",' +
'                    "ShippingReceivingDepot": "RETURNLOG_DATA",' +
'                    "ShippingOrderingDepot": "RETURNLOG_DATA",' +
'                    "ShippingInformationLabelInfo": "RETURNLOG_DATA-RETURNLOG_DATA",' +
'                    "ShippingCancellationDigit": "RETURNLOG_DATA",' +
'                    "ShippingNumber": "RETURNLOG_DATA",' +
'                    "ShippingParcelLabelNumber": "RETURNLOG_DATA",' +
'                    "PackageLength": "RETURNLOG_DATA",' +
'                    "Status": "RETURNLOG_DATA",' +
'                    "ShippingType": "RETURN",' +
'                    "PickUpDetails": {' +
'                      "OwnPickupParcelStation": "RETURNLOG_DATA",' +
'                      "PreferredPickupDateTime": "RETURNLOG_DATA"' +
'                    },' +
'                    "PackageNumber": "RETURNLOG_DATA",' +
'                    "PackageContainertype": "RETURNLOG_DATA",' +
'                    "PackageHeight": "RETURNLOG_DATA",' +
'                    "PackageWidth": "RETURNLOG_DATA",' +
'                    "PackagingCountry": "RETURNLOG_DATA"' +
'                  }' +
'                }' +
'              ]' +
'            }' +
'          ]' +
'        },' +
'        {' +
'          "ExtendedCode": "statusDataConsumerStateDescription_value",' +
'          "Description": "statusDataDescription_value",' +
'          "RepairDetails": {' +
'            "StartDateTime": "STATUS_DATA-STATUS_DATA",' +
'            "EndDateTime": "STATUS_DATA-STATUS_DATA"' +
'          },' +
'          "OrderCreatedDateTime": "statusDataTimeStamp_value",' +
'          "Status": "statusDataState_value",' +
'          "AssociatedPersons": [' +
'            {' +
'              "Person": {' +
'                "Names": [' +
'                  {' +
'                    "FirstName": "STATUS_DATA"' +
'                  }' +
'                ]' +
'              }' +
'            }' +
'          ]' +
'        },' +
'        {' +
'          "ServiceOrderType": "CLAIM",' +
'          "Invoices": [' +
'            {' +
'              "Claims": [' +
'                {' +
'                  "OutgoingDateTime": "CLAIM_DATA",' +
'                  "CountrySalesOrigin": "CLAIM_DATA",' +
'                  "ClaimActivity": "CLAIM_DATA",' +
'                  "AuthorizationNumber": "CLAIM_DATA",' +
'                  "RelatedCreditNoteIDNumber": "CLAIM_DATA",' +
'                  "StockIndicator": "CLAIM_DATA",' +
'                  "SecondSerialNumber": "CLAIM_DATA",' +
'                  "IncomingDateTime": "CLAIM_DATA",' +
'                  "RelatedClaimIDNumber": "claimDataSupplierClaimIDNumber_value",' +
'                  "Taxes": "CLAIM_DATA-CLAIM_DATA",' +
'                  "Currency": "CLAIM_DATA",' +
'                  "GuranteeCode": "CLAIM_DATA"' +
'                }' +
'              ]' +
'            }' +
'          ]' +
'        },' +
'        {' +
'          "LinkedOrderID": "PART_DATA",' +
'          "Invoices": [' +
'            {' +
'              "Claims": [' +
'                {' +
'                  "Type": null' +
'                }' +
'              ],' +
'              "InvoiceType": "PART_DATA",' +
'              "InvoiceNumber": "PART_DATA"' +
'            }' +
'          ],' +
'          "OrderID": "PART_DATA",' +
'          "RepairDetails": {' +
'            "RepairCode": "PART_DATA"' +
'          },' +
'          "Attachments": [' +
'            {' +
'              "Hash": null' +
'            }' +
'          ],' +
'          "ExtendedCode": "PART_DATA",' +
'          "ServiceOrderItems": [' +
'            {' +
'              "OrderItemNumber": "PART_DATA",' +
'              "TargetQuantity": "PART_DATA",' +
'              "Currency": "PART_DATA",' +
'              "NetValue": "PART_DATA"' +
'            }' +
'          ],' +
'          "ConditionCode": "PART_DATA",' +
'          "ServiceOrderType": "SPAREPARTS",' +
'          "SectionCode": "PART_DATA",' +
'          "SparePartDetails": {' +
'            "PartDataNTFCode": "PART_DATA",' +
'            "ColourSelection": "PART_DATA",' +
'            "PositionNumber": "PART_DATA",' +
'            "MaterialPrice": "PART_DATA",' +
'            "PartDataBoardID": "PART_DATA",' +
'            "MaterialType": "PART_DATA",' +
'            "CatalogueItemID": "PART_DATA",' +
'            "PartDataBoardDescription": "PART_DATA",' +
'            "MaterialStatus": "PART_DATA",' +
'            "CounterStartColour": "PART_DATA",' +
'            "CounterEndBlack": "PART_DATA",' +
'            "MaterialSubstitute": "PART_DATA",' +
'            "MainFlagIRIS": null,' +
'            "MaterialCode": "PART_DATA",' +
'            "CounterStartBlack": "PART_DATA"' +
'          },' +
'          "Deliveries": [' +
'            {' +
'              "Status": "PART_DATA",' +
'              "DeliveryItems": [' +
'                {' +
'                  "Shipment": {' +
'                    "PickUpDetails": {' +
'                      "ReturnLocationDetails": {' +
'                        "LocationCode": "partDataReturnDestination_value"' +
'                      }' +
'                    }' +
'                  }' +
'                }' +
'              ],' +
'              "DeliveryDateTime": "PART_DATA",' +
'              "DeliveryNumber": "PART_DATA"' +
'            }' +
'          ]' +
'        },' +
'        {' +
'          "ServiceOrderType": "COST",' +
'          "Invoices": [' +
'            {' +
'              "Claims": [' +
'                {' +
'                  "Type": "COST_DATA"' +
'                }' +
'              ],' +
'              "Currency": "costDataCurrency_value",' +
'              "InvoiceItems": [' +
'                {' +
'                  "OrderValue": "COST_DATA",' +
'                  "MaterialNumber": "COST_DATA"' +
'                }' +
'              ],' +
'              "TotalInvoiceValue": "costDataTotalAmount_value"' +
'            }' +
'          ],' +
'          "ServiceOrderItems": [' +
'            {' +
'              "TargetQuantity": "COST_DATA"' +
'            }' +
'          ]' +
'        },' +
'        {' +
'          "Attachments": [' +
'            {' +
'              "Description": "ATTACHMENT_DATA",' +
'              "Title": "ATTACHMENT_DATA",' +
'              "Data": "cid:337511100892-ATTACHMENT_DATA",' +
'              "Hash": "ATTACHMENT_DATA",' +
'              "MimeType": "ATTACHMENT_DATA",' +
'              "Url": "attachmentDataURL_value",' +
'              "AlgorithmUsed": "ATTACHMENT_DATA",' +
'              "SequenceNumber": "ATTACHMENT_DATA"' +
'            }' +
'          ]' +
'        },' +
'        {' +
'          "BusinessPartnerRoles": [' +
'            {' +
'              "BusinessPartner": {' +
'                "BusinessPartnerTypes": [' +
'                  {' +
'                    "Type": "WORKSHOP_ADDRESS_DATA"' +
'                  }' +
'                ],' +
'                "LanguageofCommunication": "WORKSHOP_ADDRESS_DATA"' +
'              }' +
'            }' +
'          ]' +
'        }' +
'      ]' +
'    }' +
'  }' +
'}'   ;

        
        return CDMjson;
    }
}