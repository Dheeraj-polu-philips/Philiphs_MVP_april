Public Class B2C_WorkOrderInformationIterator
{
  
  Public static void WorkOrderIterator(List<B2C_WorkOrderClass.WorkOrderWrapperObject> WOInformation,String ExceptionMessage)
  {
    Map<String,String> WOMap= new Map<String,String>();
    for(B2C_WorkOrderClass.WorkOrderWrapperObject WOalias : WOInformation)
    {
      //Main Data Put Start
      WOMap.put('mainDataBatchDocumenttype',WOalias.mainDataBatchDocumenttype);
      WOMap.put('mainDataCustomerIDCall',WOalias.mainDataCustomerIDCall);
      WOMap.put('mainDataIncidentNumberCall',WOalias.mainDataIncidentNumberCall);
      WOMap.put('mainDataIncidentNumberManufacturer',WOalias.mainDataIncidentNumberManufacturer);
      WOMap.put('mainDataBatchDocumenttype',WOalias.mainDataBatchDocumenttype);
      WOMap.put('mainDataSystemResultInfo',WOalias.mainDataSystemResultInfo);
      WOMap.put('mainDataIncidentNumberWorkshop',WOalias.mainDataIncidentNumberWorkshop);
      //Owner Data Put Start
      WOMap.put('ownerAddressDataAdditionName',WOalias.ownerAddressDataAdditionName);
      WOMap.put('ownerAddressDataContactFax',WOalias.ownerAddressDataContactFax);
      WOMap.put('ownerAddressDataContactPerson',WOalias.ownerAddressDataContactPerson);
      WOMap.put('ownerAddressDataContactPhone',WOalias.ownerAddressDataContactPhone);
      WOMap.put('ownerAddressDataIdentificationNumber',WOalias.ownerAddressDataIdentificationNumber);
      WOMap.put('ownerAddressDataCity',WOalias.ownerAddressDataCity);
      WOMap.put('ownerAddressDataContactEMail',WOalias.ownerAddressDataContactEMail);
      WOMap.put('ownerAddressDataContactPhone2',WOalias.ownerAddressDataContactPhone2);
      WOMap.put('ownerAddressDataCountry',WOalias.ownerAddressDataCountry);
      WOMap.put('ownerAddressDataCustomerGroup',WOalias.ownerAddressDataCustomerGroup);
      WOMap.put('ownerAddressDataFirstName',WOalias.ownerAddressDataFirstName);
      WOMap.put('ownerAddressDataLanguage',WOalias.ownerAddressDataLanguage);
      WOMap.put('ownerAddressDataName',WOalias.ownerAddressDataName);
      WOMap.put('ownerAddressDataSalutation',WOalias.ownerAddressDataSalutation);
      WOMap.put('ownerAddressDataSocialFiscalnumber',WOalias.ownerAddressDataSocialFiscalnumber);
      WOMap.put('ownerAddressDataState',WOalias.ownerAddressDataState);
      WOMap.put('ownerAddressDataStreet',WOalias.ownerAddressDataStreet);
      WOMap.put('ownerAddressDataZipcode',WOalias.ownerAddressDataZipcode);
      //Pickup Data
      WOMap.put('pickupLogDataTransportDataForwarderData',WOalias.pickupLogDataTransportDataForwarderData);
      WOMap.put('pickupLogDataTransportDataUniqueOrderID',WOalias.pickupLogDataTransportDataUniqueOrderID);
      //Product Data
      WOMap.put('productDataBrand',WOalias.ownerAddressDataLanguage);
      WOMap.put('productDataExtendedGuaranteeNumber',WOalias.productDataExtendedGuaranteeNumber);
      WOMap.put('productDataExtendedGuaranteeNumberProof',WOalias.productDataExtendedGuaranteeNumberProof);
      WOMap.put('productDataProductTypeNumber',WOalias.productDataProductTypeNumber);
      WOMap.put('productDataProductTypeNumberSWAP',WOalias.productDataProductTypeNumberSWAP);
      WOMap.put('productDataPurchaseDate',WOalias.productDataPurchaseDate);
      WOMap.put('productDataReasonForSWAP',WOalias.productDataReasonForSWAP);
      WOMap.put('productDataSecondSerialNumber',WOalias.productDataSecondSerialNumber);
      WOMap.put('productDataSerialNumber',WOalias.productDataSerialNumber);
      //Recipient Data
      WOMap.put('repairDataCallCenterAgentID',WOalias.repairDataCallCenterAgentID);
      WOMap.put('repairDataConsumerDataConsent',WOalias.repairDataConsumerDataConsent);
      WOMap.put('repairDataErrorConditionCode',WOalias.repairDataErrorConditionCode);
      WOMap.put('repairDataErrorDescription',WOalias.repairDataErrorDescription);
      WOMap.put('repairDataErrorDescriptionConfirmed',WOalias.repairDataErrorDescriptionConfirmed);
      WOMap.put('repairDataErrorRepairCode',WOalias.repairDataErrorRepairCode);
      WOMap.put('repairDataHandlingCustomerGroup',WOalias.repairDataHandlingCustomerGroup);
      WOMap.put('repairDataHandlingType',WOalias.repairDataHandlingType);
      WOMap.put('repairDataOriginCreationDate',WOalias.repairDataOriginCreationDate);
      WOMap.put('repairDataRepairPreferredAppointmentDate',WOalias.repairDataRepairPreferredAppointmentDate);
      WOMap.put('repairDataRepairPreferredAppointmentInfo',WOalias.repairDataRepairPreferredAppointmentInfo);
      WOMap.put('repairDataTypeOfOrder',WOalias.repairDataTypeOfOrder);
      //Return Log Data
      WOMap.put('returnLogDataTransportDataForwarderData',WOalias.returnLogDataTransportDataForwarderData);
      WOMap.put('returnLogDataTransportDataUniqueOrderID',WOalias.returnLogDataTransportDataUniqueOrderID);
      //Status Data
      WOMap.put('statusDataCommentExternal',WOalias.statusDataCommentExternal);
      WOMap.put('statusDataCommentInternal',WOalias.statusDataCommentInternal);
      WOMap.put('statusDataConsumerStateDescription',WOalias.statusDataConsumerStateDescription);
      WOMap.put('statusDataDescription',WOalias.statusDataDescription);
      WOMap.put('statusDataState',WOalias.statusDataState);
      WOMap.put('statusDataTimeStamp',WOalias.statusDataTimeStamp);
      //workshop data
      WOMap.put('workshopAddressDataCity',WOalias.workshopAddressDataCity);
      WOMap.put('workshopAddressDataContactEMail',WOalias.workshopAddressDataContactEMail);
      WOMap.put('workshopAddressDataContactPhone',WOalias.workshopAddressDataContactPhone);
      WOMap.put('workshopAddressDataIdentificationNumber',WOalias.workshopAddressDataIdentificationNumber);
      WOMap.put('workshopAddressDataName',WOalias.workshopAddressDataName);
      WOMap.put('workshopAddressDataStreet',WOalias.workshopAddressDataStreet);
      WOMap.put('workshopAddressDataZipcode',WOalias.workshopAddressDataZipcode);
      WOMap.put('ExceptionMessage',ExceptionMessage);
    }
    
     B2C_ErrorHandling.CaseErrorHandling(WOMap);
  }
  
  Public static void WorkOrderIteratorOutBound(List<B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject> WOInformation,String ExceptionMessage)
  {
    Map<String,String> WOMap= new Map<String,String>();
    for(B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject WOalias : WOInformation)
    {
      //Main Data Put Start
      WOMap.put('mainDataBatchDocumenttype',WOalias.mainDataBatchDocumenttype);
      WOMap.put('mainDataCustomerIDCall',WOalias.mainDataCustomerIDCall);
      WOMap.put('mainDataIncidentNumberCall',WOalias.mainDataIncidentNumberCall);
      WOMap.put('mainDataIncidentNumberManufacturer',WOalias.mainDataIncidentNumberManufacturer);
      WOMap.put('mainDataBatchDocumenttype',WOalias.mainDataBatchDocumenttype);
      WOMap.put('mainDataSystemResultInfo',WOalias.mainDataSystemResultInfo);
      WOMap.put('mainDataIncidentNumberWorkshop',WOalias.mainDataIncidentNumberWorkshop);
      //Owner Data Put Start
      WOMap.put('ownerAddressDataAdditionName',WOalias.ownerAddressDataAdditionName);
      WOMap.put('ownerAddressDataContactFax',WOalias.ownerAddressDataContactFax);
      WOMap.put('ownerAddressDataContactPerson',WOalias.ownerAddressDataContactPerson);
      WOMap.put('ownerAddressDataContactPhone',WOalias.ownerAddressDataContactPhone);
      WOMap.put('ownerAddressDataIdentificationNumber',WOalias.ownerAddressDataIdentificationNumber);
      WOMap.put('ownerAddressDataCity',WOalias.ownerAddressDataCity);
      WOMap.put('ownerAddressDataContactEMail',WOalias.ownerAddressDataContactEMail);
      WOMap.put('ownerAddressDataContactPhone2',WOalias.ownerAddressDataContactPhone2);
      WOMap.put('ownerAddressDataCountry',WOalias.ownerAddressDataCountry);
      WOMap.put('ownerAddressDataCustomerGroup',WOalias.ownerAddressDataCustomerGroup);
      WOMap.put('ownerAddressDataFirstName',WOalias.ownerAddressDataFirstName);
      WOMap.put('ownerAddressDataLanguage',WOalias.ownerAddressDataLanguage);
      WOMap.put('ownerAddressDataName',WOalias.ownerAddressDataName);
      WOMap.put('ownerAddressDataSalutation',WOalias.ownerAddressDataSalutation);
      WOMap.put('ownerAddressDataSocialFiscalnumber',WOalias.ownerAddressDataSocialFiscalnumber);
      WOMap.put('ownerAddressDataState',WOalias.ownerAddressDataState);
      WOMap.put('ownerAddressDataStreet',WOalias.ownerAddressDataStreet);
      WOMap.put('ownerAddressDataZipcode',WOalias.ownerAddressDataZipcode);
      //Pickup Data
      WOMap.put('pickupLogDataTransportDataForwarderData',WOalias.pickupLogDataTransportDataForwarderData);
      WOMap.put('pickupLogDataTransportDataUniqueOrderID',WOalias.pickupLogDataTransportDataUniqueOrderID);
      //Product Data
      WOMap.put('productDataBrand',WOalias.ownerAddressDataLanguage);
      WOMap.put('productDataExtendedGuaranteeNumber',WOalias.productDataExtendedGuaranteeNumber);
      WOMap.put('productDataExtendedGuaranteeNumberProof',WOalias.productDataExtendedGuaranteeNumberProof);
      WOMap.put('productDataProductTypeNumber',WOalias.productDataProductTypeNumber);
      WOMap.put('productDataProductTypeNumberSWAP',WOalias.productDataProductTypeNumberSWAP);
      WOMap.put('productDataPurchaseDate',WOalias.productDataPurchaseDate);
      WOMap.put('productDataReasonForSWAP',WOalias.productDataReasonForSWAP);
      WOMap.put('productDataSecondSerialNumber',WOalias.productDataSecondSerialNumber);
      WOMap.put('productDataSerialNumber',WOalias.productDataSerialNumber);
      //Recipient Data
      WOMap.put('repairDataCallCenterAgentID',WOalias.repairDataCallCenterAgentID);
      WOMap.put('repairDataConsumerDataConsent',WOalias.repairDataConsumerDataConsent);
      WOMap.put('repairDataErrorConditionCode',WOalias.repairDataErrorConditionCode);
      WOMap.put('repairDataErrorDescription',WOalias.repairDataErrorDescription);
      WOMap.put('repairDataErrorDescriptionConfirmed',WOalias.repairDataErrorDescriptionConfirmed);
      WOMap.put('repairDataErrorRepairCode',WOalias.repairDataErrorRepairCode);
      WOMap.put('repairDataHandlingCustomerGroup',WOalias.repairDataHandlingCustomerGroup);
      WOMap.put('repairDataHandlingType',WOalias.repairDataHandlingType);
      WOMap.put('repairDataOriginCreationDate',WOalias.repairDataOriginCreationDate);
      WOMap.put('repairDataRepairPreferredAppointmentDate',WOalias.repairDataRepairPreferredAppointmentDate);
      WOMap.put('repairDataRepairPreferredAppointmentInfo',WOalias.repairDataRepairPreferredAppointmentInfo);
      WOMap.put('repairDataTypeOfOrder',WOalias.repairDataTypeOfOrder);
      //Return Log Data
      WOMap.put('returnLogDataTransportDataForwarderData',WOalias.returnLogDataTransportDataForwarderData);
      WOMap.put('returnLogDataTransportDataUniqueOrderID',WOalias.returnLogDataTransportDataUniqueOrderID);
      //Status Data
      WOMap.put('statusDataCommentExternal',WOalias.statusDataCommentExternal);
      WOMap.put('statusDataCommentInternal',WOalias.statusDataCommentInternal);
      //WOMap.put('statusDataConsumerStateDescription',WOalias.statusDataConsumerStateDescription);
      WOMap.put('statusDataDescription',WOalias.statusDataDescription);
      WOMap.put('statusDataState',WOalias.statusDataState);
      WOMap.put('statusDataTimeStamp',WOalias.statusDataTimeStamp);
      //workshop data
      WOMap.put('workshopAddressDataCity',WOalias.workshopAddressDataCity);
      WOMap.put('workshopAddressDataContactEMail',WOalias.workshopAddressDataContactEMail);
      WOMap.put('workshopAddressDataContactPhone',WOalias.workshopAddressDataContactPhone);
      WOMap.put('workshopAddressDataIdentificationNumber',WOalias.workshopAddressDataIdentificationNumber);
      WOMap.put('workshopAddressDataName',WOalias.workshopAddressDataName);
      WOMap.put('workshopAddressDataStreet',WOalias.workshopAddressDataStreet);
      WOMap.put('workshopAddressDataZipcode',WOalias.workshopAddressDataZipcode);
      WOMap.put('ExceptionMessage',ExceptionMessage);
    }
    
     B2C_ErrorHandling.OutBoundErrorHandling(WOMap);
  }

  Public static void WorkOrderIteratorOutBoundSAP(List<B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject> WOInformation,String ExceptionMessage)
  {
    Map<String,String> WOMap= new Map<String,String>();
    for(B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject WOalias : WOInformation)
    {
      //Main Data Put Start
      WOMap.put('mainDataBatchDocumenttype',WOalias.mainDataBatchDocumenttype);
      WOMap.put('mainDataCustomerIDCall',WOalias.mainDataCustomerIDCall);
      WOMap.put('mainDataIncidentNumberCall',WOalias.mainDataIncidentNumberCall);
      WOMap.put('mainDataIncidentNumberManufacturer',WOalias.mainDataIncidentNumberManufacturer);
      WOMap.put('mainDataBatchDocumenttype',WOalias.mainDataBatchDocumenttype);
      WOMap.put('mainDataSystemResultInfo',WOalias.mainDataSystemResultInfo);
      WOMap.put('mainDataIncidentNumberWorkshop',WOalias.mainDataIncidentNumberWorkshop);
      //Owner Data Put Start
      WOMap.put('ownerAddressDataAdditionName',WOalias.ownerAddressDataAdditionName);
      WOMap.put('ownerAddressDataContactFax',WOalias.ownerAddressDataContactFax);
      WOMap.put('ownerAddressDataContactPerson',WOalias.ownerAddressDataContactPerson);
      WOMap.put('ownerAddressDataContactPhone',WOalias.ownerAddressDataContactPhone);
      WOMap.put('ownerAddressDataIdentificationNumber',WOalias.ownerAddressDataIdentificationNumber);
      WOMap.put('ownerAddressDataCity',WOalias.ownerAddressDataCity);
      WOMap.put('ownerAddressDataContactEMail',WOalias.ownerAddressDataContactEMail);
      WOMap.put('ownerAddressDataContactPhone2',WOalias.ownerAddressDataContactPhone2);
      WOMap.put('ownerAddressDataCountry',WOalias.ownerAddressDataCountry);
      WOMap.put('ownerAddressDataCustomerGroup',WOalias.ownerAddressDataCustomerGroup);
      WOMap.put('ownerAddressDataFirstName',WOalias.ownerAddressDataFirstName);
      WOMap.put('ownerAddressDataLanguage',WOalias.ownerAddressDataLanguage);
      WOMap.put('ownerAddressDataName',WOalias.ownerAddressDataName);
      WOMap.put('ownerAddressDataSalutation',WOalias.ownerAddressDataSalutation);
      WOMap.put('ownerAddressDataSocialFiscalnumber',WOalias.ownerAddressDataSocialFiscalnumber);
      WOMap.put('ownerAddressDataState',WOalias.ownerAddressDataState);
      WOMap.put('ownerAddressDataStreet',WOalias.ownerAddressDataStreet);
      WOMap.put('ownerAddressDataZipcode',WOalias.ownerAddressDataZipcode);
      //Pickup Data
      WOMap.put('pickupLogDataTransportDataForwarderData',WOalias.pickupLogDataTransportDataForwarderData);
      WOMap.put('pickupLogDataTransportDataUniqueOrderID',WOalias.pickupLogDataTransportDataUniqueOrderID);
      //Product Data
      WOMap.put('productDataBrand',WOalias.ownerAddressDataLanguage);
      WOMap.put('productDataExtendedGuaranteeNumber',WOalias.productDataExtendedGuaranteeNumber);
      WOMap.put('productDataExtendedGuaranteeNumberProof',WOalias.productDataExtendedGuaranteeNumberProof);
      WOMap.put('productDataProductTypeNumber',WOalias.productDataProductTypeNumber);
      WOMap.put('productDataProductTypeNumberSWAP',WOalias.productDataProductTypeNumberSWAP);
      WOMap.put('productDataPurchaseDate',WOalias.productDataPurchaseDate);
      WOMap.put('productDataReasonForSWAP',WOalias.productDataReasonForSWAP);
      WOMap.put('productDataSecondSerialNumber',WOalias.productDataSecondSerialNumber);
      WOMap.put('productDataSerialNumber',WOalias.productDataSerialNumber);
      //Recipient Data
      WOMap.put('repairDataCallCenterAgentID',WOalias.repairDataCallCenterAgentID);
      WOMap.put('repairDataConsumerDataConsent',WOalias.repairDataConsumerDataConsent);
      WOMap.put('repairDataErrorConditionCode',WOalias.repairDataErrorConditionCode);
      WOMap.put('repairDataErrorDescription',WOalias.repairDataErrorDescription);
      WOMap.put('repairDataErrorDescriptionConfirmed',WOalias.repairDataErrorDescriptionConfirmed);
      WOMap.put('repairDataErrorRepairCode',WOalias.repairDataErrorRepairCode);
      WOMap.put('repairDataHandlingCustomerGroup',WOalias.repairDataHandlingCustomerGroup);
      WOMap.put('repairDataHandlingType',WOalias.repairDataHandlingType);
      WOMap.put('repairDataOriginCreationDate',WOalias.repairDataOriginCreationDate);
      WOMap.put('repairDataRepairPreferredAppointmentDate',WOalias.repairDataRepairPreferredAppointmentDate);
      WOMap.put('repairDataRepairPreferredAppointmentInfo',WOalias.repairDataRepairPreferredAppointmentInfo);
      WOMap.put('repairDataTypeOfOrder',WOalias.repairDataTypeOfOrder);
      //Return Log Data
      WOMap.put('returnLogDataTransportDataForwarderData',WOalias.returnLogDataTransportDataForwarderData);
      WOMap.put('returnLogDataTransportDataUniqueOrderID',WOalias.returnLogDataTransportDataUniqueOrderID);
      //Status Data
      WOMap.put('statusDataCommentExternal',WOalias.statusDataCommentExternal);
      WOMap.put('statusDataCommentInternal',WOalias.statusDataCommentInternal);
      //WOMap.put('statusDataConsumerStateDescription',WOalias.statusDataConsumerStateDescription);
      WOMap.put('statusDataDescription',WOalias.statusDataDescription);
      WOMap.put('statusDataState',WOalias.statusDataState);
      WOMap.put('statusDataTimeStamp',WOalias.statusDataTimeStamp);
      //workshop data
      WOMap.put('workshopAddressDataCity',WOalias.workshopAddressDataCity);
      WOMap.put('workshopAddressDataContactEMail',WOalias.workshopAddressDataContactEMail);
      WOMap.put('workshopAddressDataContactPhone',WOalias.workshopAddressDataContactPhone);
      WOMap.put('workshopAddressDataIdentificationNumber',WOalias.workshopAddressDataIdentificationNumber);
      WOMap.put('workshopAddressDataName',WOalias.workshopAddressDataName);
      WOMap.put('workshopAddressDataStreet',WOalias.workshopAddressDataStreet);
      WOMap.put('workshopAddressDataZipcode',WOalias.workshopAddressDataZipcode);
      WOMap.put('ExceptionMessage',ExceptionMessage);
    }
    
     B2C_ErrorHandling.OutBoundErrorHandling(WOMap);
  }


}