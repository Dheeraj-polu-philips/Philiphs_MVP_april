/*****
ClassName: B2C_WorkOrderClass
Description: This class is written to receive requests related to Work Order and Replacement Order from Workshops, GCS
             and SAP FIL systems via ESB system.
Author: Jairaj Jadhav
Last Modified: 25th June 2015
*****/
global inherited sharing class B2C_WorkOrderClass
{
    global static string existingProductCode;
    
    //Added by PIL Team. US: 1000856 PIL :: CPU time limit exception in RMS/Infotip integration with Salesforce
    global static Boolean byPassTriggerMethod=false;
    
    /*****
    WrapperClassName: WorkOrderWrapperObject
    Description: This wrapper class maps the Work Order data with below given fields to get processed in the salesforce.
    Author: Jairaj Jadhav
    *****/
    global class WorkOrderWrapperObject
    {
        WebService final double mainDataVersionNumber =14; 
        WebService final String mainDataManufacturerName ='PHILIPS';
        Webservice String mainDataBatchDocumenttype ='ORU';
        WebService String mainDataManufacturerCountryID;
        Webservice String mainDataIncidentNumberCall;
        Webservice String mainDataIncidentNumberWorkshop;
        Webservice String mainDataIncidentNumberManufacturer;
        Webservice String mainDataCustomerIDCall;
        Webservice String productDataBrand;
        Webservice String productDataProductTypeNumber;
        Webservice String productDataSerialNumber;
        Webservice String productDataPurchaseDate;
        Webservice String productDataExtendedGuaranteeNumber;
        Webservice String productDataExtendedGuaranteeNumberProof;
        Webservice String productDataProductTypeNumberSWAP;
        Webservice String productDataReasonForSWAP;
        Webservice String productDataSecondSerialNumber;
        Webservice String repairDataOriginCreationDate;
        Webservice String repairDataCallCenterAgentID;
        Webservice String repairDataTypeOfOrder;
        Webservice String repairDataHandlingType;
        Webservice String repairDataHandlingCustomerGroup;
        Webservice String repairDataRepairPreferredAppointmentDate;
        Webservice String repairDataRepairPreferredAppointmentInfo;
        Webservice String repairDataErrorDescription;
        Webservice String repairDataErrorConditionCode;
        Webservice String repairDataErrorSymptomCode;
        Webservice String repairDataErrorRepairCode;
        Webservice String repairDataErrorDescriptionConfirmed;
        Webservice String repairDataConsumerDataConsent;
        Webservice String pickupLogDataTransportDataForwarderData;
        Webservice String pickupLogDataTransportDataUniqueOrderID;
        Webservice String returnLogDataTransportDataForwarderData;
        Webservice String returnLogDataTransportDataUniqueOrderID;
        Webservice String statusDataDescription;//SAP
        Webservice String statusDataState;
        Webservice String statusDataTimeStamp;
        Webservice String statusDataCommentExternal;
        Webservice String statusDataCommentInternal;
        Webservice String statusDataConsumerStateDescription;
        Webservice String workshopAddressDataName;
        Webservice String workshopAddressDataStreet;
        Webservice String workshopAddressDataZipcode;
        Webservice String workshopAddressDataCity;
        Webservice String workshopAddressDataContactPhone;
        Webservice String workshopAddressDataContactEMail;
        Webservice String workshopAddressDataIdentificationNumber;
        Webservice String ownerAddressDataCustomerGroup;
        Webservice String ownerAddressDataLanguage;
        Webservice String ownerAddressDataSalutation;
        Webservice String ownerAddressDataName;
        Webservice String ownerAddressDataFirstName;
        Webservice String ownerAddressDataAdditionName;
        Webservice String ownerAddressDataStreet;
        Webservice String ownerAddressDataStreetNo;
        Webservice String ownerAddressDataZipcode;
        Webservice String ownerAddressDataCity;
        Webservice String ownerAddressDataCountry;
        Webservice String ownerAddressDataState;
        Webservice String ownerAddressDataContactPerson;
        Webservice String ownerAddressDataContactPhone;
        Webservice String ownerAddressDataContactEMail;
        Webservice String ownerAddressDataContactFax;
        Webservice String attachmentDataURL;
        Webservice String ownerAddressDataContactPhone2;
        Webservice String billingDataCurrency;
        //RMS
        Webservice String costDataTotalAmount;
        Webservice String costDataCurrency;
        Webservice String billingDataValue;
        Webservice String ownerAddressDataSocialFiscalnumber; //SAP
        //End
        //GCS
        Webservice String mainDataSystemResultInfo;//SAP
        Webservice String recipientLogAddressDataIdentificationNumber;//SAP
        Webservice String ownerAddressDataIdentificationNumber;
        //End
        Webservice String productDataWarrantyCardSerie;//SAP
        Webservice String partDataReturnDestination;//SAP
        Webservice String claimDataSupplierClaimIDNumber;//SAP
        Webservice String recipientLogAddressDataName;//SAP
        Webservice String recipientLogAddressDataStreet;//SAP
        Webservice String recipientLogAddressDataZipcode;//SAP
        Webservice String recipientLogAddressDataCity;//SAP
        Webservice String recipientLogAddressDataCountry;//SAP
        Webservice String recipientLogAddressDataContactPhone;//SAP
        Webservice String costDataValue;//SAP
        //Infotip CAPA
        Webservice String ErrorDescription;
        Webservice String CaseId;
        Webservice String IncidentID;
        Webservice String CasePriority;
        Webservice String UserLanguage;
        Webservice String LoggedByUser;
        Webservice String CaseNumber;
		Webservice String consumerDescription;//WCMS - added by Vinod Beniwal//
        Webservice String claimId;//WCMS - added by Vinod Beniwal//
        Webservice String QRsymptomCode;//WCMS - added by Vinod Beniwal//
        Webservice String symtomcode2;//WCMS - added by Vinod Beniwal//
        Webservice String symtomcode3;//WCMS - added by Vinod Beniwal//
        Webservice String conHomeCountry;//WCMS - added by Vinod Beniwal//
		//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue:START
        Webservice String billingAddressDataName;
        Webservice String billingAddressDataStreet;
        Webservice String billingAddressDataZipcode;
        Webservice String billingAddressDataCity;
        Webservice String billingAddressDataCountry;
        Webservice String billingAddressDataContactPhone;
		Webservice String billingAddressDataIdentificationNumber;//SAP
		//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue:END
        //End
        public WorkOrderWrapperObject() {}
        
    }
    
    /*****
    WebService Method: upsertWorkOrderInformation
    Description: This webService method processes the data in salesforce on the basis of DML operation required and the system
    from which the request has been received. If ORU is received in mainDataBatchDocumenttype, it refers to an update request on
    case, Account and Asset from workshops. ORD refers to a create request on Case from workshops. CLR and CLS refers to Replacement
    order request on an existing case from GCS.
    Author: Jairaj Jadhav
    Last Modified: 25th June 2015
    *****/
    WebService Static void upsertWorkOrderInformation(WorkOrderWrapperObject WorkOrderInformation)
    {
         List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();
        Try
       {
        If(WorkOrderInformation != null)
        {
            //Added by PIL. US: 1000856 PIL :: CPU time limit exception in RMS/Infotip integration with Salesforce
    		bypassTriggerMethod=true;
            //End
            
            If(WorkOrderInformation.mainDataBatchDocumenttype != null && WorkOrderInformation.mainDataBatchDocumenttype == 'ORU')
             {
                If((WorkOrderInformation.mainDataIncidentNumberCall != null && WorkOrderInformation.mainDataIncidentNumberCall != '') || (WorkOrderInformation.mainDataIncidentNumberWorkshop != null && WorkOrderInformation.mainDataIncidentNumberWorkshop != ''))
                {
                      //US152969 - Sequencing of messages in salesforce
                      //Sequencing of records based on statusDataTimeStamp (Last updated time coming from WrokShops)
                      Case existingCase;
                      
                      If(WorkOrderInformation.mainDataIncidentNumberCall != null && WorkOrderInformation.mainDataIncidentNumberCall != '')
                      {
                          existingCase = B2C_CaseDAO.getWorkOrderexistingCaseInfo(WorkOrderInformation.mainDataIncidentNumberCall);
                      }
                      else if (WorkOrderInformation.mainDataIncidentNumberWorkshop != null && WorkOrderInformation.mainDataIncidentNumberWorkshop != '')
                      {
                          existingCase = B2C_CaseDAO.getWOCaseByExtWONo(WorkOrderInformation.mainDataIncidentNumberWorkshop);
                      }  
                    	//exception added for closing workorder status  141-Order closed
                      if(existingCase != null &&((WorkOrderInformation.statusDataTimeStamp != null && WorkOrderInformation.statusDataTimeStamp != '' && DateTime.ValueOfGMT(WorkOrderInformation.statusDataTimeStamp) >= existingCase.WO_Last_Update_Date__c) || existingCase.WO_Last_Update_Date__c==null || WorkOrderInformation.statusDataDescription.contains('141') ))  
                      {                 
                          Account existingAccount;
                          //US2888150
                          B2C_UpdateWorkOrderInfo.updateCaseWorkShopInfo(WorkOrderInformation,existingCase);      
                      }
                      else
                      {
                          //Capture the DSDF message in the ERROR LOG object
                           WorkOrderClassList.add(WorkOrderInformation);
                           
                           B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf('New Sequential Error Captured'));
                           
                      }
                      //End        
                }
             }
             else If(WorkOrderInformation.mainDataBatchDocumenttype != null && WorkOrderInformation.mainDataBatchDocumenttype == 'ORD')
             {  
                 //if((WorkOrderInformation.ownerAddressDataContactPhone == null || WorkOrderInformation.ownerAddressDataContactPhone == '' ) && (WorkOrderInformation.ownerAddressDataContactEMail== null || WorkOrderInformation.ownerAddressDataContactEMail== '') && (WorkOrderInformation.ownerAddressDataContactPhone2== null || WorkOrderInformation.ownerAddressDataContactPhone2== '')&&(WorkOrderInformation.ownerAddressDataCustomerGroup=='E') )
                 if(((WorkOrderInformation.ownerAddressDataContactPhone == null || WorkOrderInformation.ownerAddressDataContactPhone == '') && (WorkOrderInformation.ownerAddressDataContactPhone2== null || WorkOrderInformation.ownerAddressDataContactPhone2== '')) && (WorkOrderInformation.ownerAddressDataContactEMail== null || WorkOrderInformation.ownerAddressDataContactEMail== '') && (WorkOrderInformation.ownerAddressDataCustomerGroup=='E'))    
                 { 
                     
                    WorkOrderClassList.add(WorkOrderInformation);
                    
                    B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf('Home Phone, Mobile Phone and Email Id Missing for Consumer'));
                   
                 }  
                 else
                 {
                   B2C_InsertWorkOrderInfoClass.InsertWorkOrderInfo(WorkOrderInformation, null);
                   //B2C_InsertWorkOrderInfoClass.InsertWorkOrderInfo_future(JSON.serialize(WorkOrderInformation), null);
                 }  
             }
             else If(WorkOrderInformation.mainDataBatchDocumenttype != null && (WorkOrderInformation.mainDataBatchDocumenttype == 'CLS' || WorkOrderInformation.mainDataBatchDocumenttype == 'CLR'))
             {
                 //system.debug('Inside GCS');
                 B2C_ReplacementOrderGCS.gcsReplacementOrder(WorkOrderInformation);
             }
             //For SAP -> SFDC flow
             else If (WorkOrderInformation.mainDataBatchDocumenttype != null && WorkOrderInformation.mainDataBatchDocumenttype == 'PAU')
             {
                  //US152969 - Sequencing of messages in salesforce
                  //Sequencing of records based on statusDataTimeStamp (Last updated time coming from WrokShops)
                  
                  Case existingCase;
                   If(WorkOrderInformation.mainDataIncidentNumberCall != null && WorkOrderInformation.mainDataIncidentNumberCall != '')
                   {
                       existingCase= B2C_CaseDAO.getWorkOrderexistingCaseInfo(WorkOrderInformation.mainDataIncidentNumberCall);
                   }
                   
                   if(existingCase != null && ((WorkOrderInformation.statusDataTimeStamp != null && WorkOrderInformation.statusDataTimeStamp != '' && DateTime.ValueOfGMT(WorkOrderInformation.statusDataTimeStamp) >= existingCase.RO_Last_Update__c) || existingCase.RO_Last_Update__c==null)) 
                   { 
                       B2C_ReplacementOrderSAP.updateReplacementOrderStatus(WorkOrderInformation);
                   }
                   else
                   {
                       //Capture the DSDF message in the ERROR LOG object
                       WorkOrderClassList.add(WorkOrderInformation);
                       
                       B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf('New Sequential Error Captured'));
                       
                   } 
                   //End 
             }
            
        }
          }
        Catch(Exception e)
        {
           WorkOrderClassList.add(WorkOrderInformation);
           B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,e.getStackTraceString() +'--'+  String.valueOf(e));
        } 
    }
}