/**
@Classname :       B2C_ErrorHandling
@Description :     This class is written for error handling: US155599.
@Author:           Chiranjeeb Dhar
@Last Modified:    07/02/2015
30-Sep-2022  Abhinaba Poddar      US2250051:Added Limits to SOQL queries for performance improvement
**/

Global Class B2C_ErrorHandling
{
  @Future(callout=True)
  Global Static Void CaseErrorHandling(Map<String,String>MapofWOInformation)
  {
    
    B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo = new B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject(); 
    B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort Req = new B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort();
    Boolean response;
    Blob headerValue = Blob.valueOf('CC-Salesforce:wvgYOIJ02ED[/kS');
    String authorizationHeader = 'Basic '+ EncodingUtil.base64Encode(headerValue);
    Req.inputHttpHeaders_x = new Map<String,String>();
    Req.inputHttpHeaders_x.put('Authorization',authorizationHeader);
    
    String mainDataBatchDocumenttype = MapofWOInformation.get('mainDataBatchDocumenttype');
    Req.inputHttpHeaders_x.put('claimerId', mainDataBatchDocumenttype); 
     
    workOrderInfo.mainDataManufacturerName = 'PHILIPS';
    workOrderInfo.mainDataVersionNumber = 14;
    workOrderInfo.mainDataCustomerIDCall = MapofWOInformation.get('mainDataCustomerIDCall');
    workOrderInfo.mainDataIncidentNumberCall = MapofWOInformation.get('mainDataIncidentNumberCall');
    workOrderInfo.mainDataIncidentNumberManufacturer= MapofWOInformation.get('mainDataIncidentNumberManufacturer');
    workOrderInfo.mainDataSystemResultInfo = MapofWOInformation.get('mainDataSystemResultInfo');
    workOrderInfo.mainDataIncidentNumberWorkshop=MapofWOInformation.get('mainDataIncidentNumberWorkshop');
    
    workOrderInfo.ownerAddressDataAdditionName = '';
    workOrderInfo.ownerAddressDataContactFax = MapofWOInformation.get('ownerAddressDataContactFax');
    workOrderInfo.ownerAddressDataContactPerson = MapofWOInformation.get('ownerAddressDataContactPerson');
    workOrderInfo.ownerAddressDataContactPhone = MapofWOInformation.get('ownerAddressDataContactPhone');
    workOrderInfo.ownerAddressDataIdentificationNumber = MapofWOInformation.get('ownerAddressDataIdentificationNumber');
    workOrderInfo.ownerAddressDataCity = MapofWOInformation.get('ownerAddressDataCity');
    workOrderInfo.ownerAddressDataContactEMail = MapofWOInformation.get('ownerAddressDataContactEMail');
    workOrderInfo.ownerAddressDataContactPhone2 = MapofWOInformation.get('ownerAddressDataContactPhone2');
    workOrderInfo.ownerAddressDataCountry = MapofWOInformation.get('ownerAddressDataCountry');
    workOrderInfo.ownerAddressDataCustomerGroup = MapofWOInformation.get('ownerAddressDataCustomerGroup');
    workOrderInfo.ownerAddressDataFirstName= MapofWOInformation.get('ownerAddressDataFirstName');
    workOrderInfo.ownerAddressDataLanguage= MapofWOInformation.get('ownerAddressDataLanguage');
    workOrderInfo.ownerAddressDataName= MapofWOInformation.get('ownerAddressDataName');
    workOrderInfo.ownerAddressDataSalutation= MapofWOInformation.get('ownerAddressDataSalutation');
    workOrderInfo.ownerAddressDataSocialFiscalnumber= MapofWOInformation.get('ownerAddressDataSocialFiscalnumber');
    workOrderInfo.ownerAddressDataState= MapofWOInformation.get('ownerAddressDataState');
    workOrderInfo.ownerAddressDataStreet= MapofWOInformation.get('ownerAddressDataStreet');
    workOrderInfo.ownerAddressDataZipcode= MapofWOInformation.get('ownerAddressDataZipcode');
    
    workOrderInfo.pickupLogDataTransportDataForwarderData= MapofWOInformation.get('pickupLogDataTransportDataForwarderData');
    workOrderInfo.pickupLogDataTransportDataUniqueOrderID= MapofWOInformation.get('pickupLogDataTransportDataUniqueOrderID');
    
    workOrderInfo.productDataBrand= MapofWOInformation.get('productDataBrand');
    workOrderInfo.productDataExtendedGuaranteeNumber= MapofWOInformation.get('productDataExtendedGuaranteeNumber');
    workOrderInfo.productDataExtendedGuaranteeNumberProof= MapofWOInformation.get('productDataExtendedGuaranteeNumberProof');
    workOrderInfo.productDataProductTypeNumber= MapofWOInformation.get('productDataProductTypeNumber');
    workOrderInfo.productDataProductTypeNumberSWAP= MapofWOInformation.get('productDataProductTypeNumberSWAP');
    workOrderInfo.productDataPurchaseDate= MapofWOInformation.get('productDataPurchaseDate');
    workOrderInfo.productDataReasonForSWAP= MapofWOInformation.get('productDataReasonForSWAP');
    workOrderInfo.productDataSecondSerialNumber= MapofWOInformation.get('productDataSecondSerialNumber');
    workOrderInfo.productDataSerialNumber= MapofWOInformation.get('productDataSerialNumber');
    
    workOrderInfo.repairDataCallCenterAgentID= MapofWOInformation.get('repairDataCallCenterAgentID');
    workOrderInfo.repairDataConsumerDataConsent= MapofWOInformation.get('repairDataConsumerDataConsent');
    workOrderInfo.repairDataErrorConditionCode= MapofWOInformation.get('repairDataErrorConditionCode');
    workOrderInfo.repairDataErrorDescription= MapofWOInformation.get('repairDataErrorDescription');
    workOrderInfo.repairDataErrorDescriptionConfirmed= MapofWOInformation.get('repairDataErrorDescriptionConfirmed');
    workOrderInfo.repairDataErrorRepairCode= MapofWOInformation.get('repairDataErrorRepairCode');
    workOrderInfo.repairDataHandlingCustomerGroup= MapofWOInformation.get('repairDataHandlingCustomerGroup');
    workOrderInfo.repairDataHandlingType= MapofWOInformation.get('repairDataHandlingType');
    workOrderInfo.repairDataOriginCreationDate= MapofWOInformation.get('repairDataOriginCreationDate');
    workOrderInfo.repairDataRepairPreferredAppointmentDate= MapofWOInformation.get('repairDataRepairPreferredAppointmentDate');
    workOrderInfo.repairDataRepairPreferredAppointmentInfo= MapofWOInformation.get('repairDataRepairPreferredAppointmentInfo');
    workOrderInfo.repairDataTypeOfOrder= MapofWOInformation.get('repairDataTypeOfOrder');
    
    workOrderInfo.returnLogDataTransportDataForwarderData= MapofWOInformation.get('returnLogDataTransportDataForwarderData');
    workOrderInfo.returnLogDataTransportDataUniqueOrderID= MapofWOInformation.get('returnLogDataTransportDataUniqueOrderID');
    
    workOrderInfo.statusDataCommentExternal= MapofWOInformation.get('statusDataCommentExternal');
    workOrderInfo.statusDataCommentInternal= MapofWOInformation.get('statusDataCommentInternal');
    workOrderInfo.statusDataDescription= MapofWOInformation.get('statusDataDescription');
    workOrderInfo.statusDataState= MapofWOInformation.get('statusDataState');
    workOrderInfo.statusDataTimeStamp= MapofWOInformation.get('statusDataTimeStamp');
    
    workOrderInfo.workshopAddressDataCity= MapofWOInformation.get('workshopAddressDataCity');
    workOrderInfo.workshopAddressDataContactEMail= MapofWOInformation.get('workshopAddressDataContactEMail');
    workOrderInfo.workshopAddressDataContactPhone= MapofWOInformation.get('workshopAddressDataContactPhone');
    workOrderInfo.workshopAddressDataIdentificationNumber= MapofWOInformation.get('workshopAddressDataIdentificationNumber');
    workOrderInfo.workshopAddressDataName= MapofWOInformation.get('workshopAddressDataName');
    workOrderInfo.workshopAddressDataStreet= MapofWOInformation.get('workshopAddressDataStreet');
    workOrderInfo.workshopAddressDataZipcode= MapofWOInformation.get('workshopAddressDataZipcode');
    
    List<Account> accalias = new List<Account>();
    if(workOrderInfo.workshopAddressDataIdentificationNumber != Null)
    {
      //accalias = [Select Name from Account where Claimer_Id__c=: workOrderInfo.workshopAddressDataIdentificationNumber];
      accalias = [Select Name from Account where Claimer_Id__c=: workOrderInfo.workshopAddressDataIdentificationNumber LIMIT 1];	//US2250051:Abhinaba Poddar:30-Sep-2022:Added this line and commented the above one to solve performance issue
    }
    system.debug('Error Handling request-->'+workOrderInfo);
    if (!Test.isRunningTest())
    {
        if(mainDataBatchDocumenttype=='ORU')
        {
          //response = req.UpdateWorkOrderInformation(workOrderInfo); 
          Error_Log__c erroralias = new Error_Log__c();
           erroralias.Message_Body__c=String.Valueof(workOrderInfo);
           erroralias.External_ID__c=workOrderInfo.mainDataIncidentNumberWorkshop;
           erroralias.Internal_ID__c=workOrderInfo.mainDataIncidentNumberCall;
           erroralias.Error_Description__c=MapofWOInformation.get('ExceptionMessage');
           erroralias.Direction__c='Inbound';
           erroralias.Operation_Type__c=mainDataBatchDocumenttype;
           erroralias.Country_Code__c=workOrderInfo.ownerAddressDataCountry;
           if(accalias.size()>0)
           {
           erroralias.Source__c=accalias[0].Name;
           }
           else
           {
           erroralias.Source__c=workOrderInfo.workshopAddressDataIdentificationNumber;
           }
           if(erroralias.Error_Description__c=='New Sequential Error Captured')
           {
             erroralias.Error_Status__c='Closed';
           }
           else
           {
           erroralias.Error_Status__c='New';
           }
           if(erroralias.Internal_ID__c != Null)
           {
             //List<Case> CaseList = [Select Id,AccountId,AssetId from case where CaseNumber =: erroralias.Internal_ID__c];
             List<Case> CaseList = [Select Id,AccountId,AssetId from case where CaseNumber =: erroralias.Internal_ID__c LIMIT 1];	//US2250051:Abhinaba Poddar:30-Sep-2022:Added this line and commented the above one to solve performance issue
             if(caselist.size()>0)
             {
               //erroralias.Related_Record_Id__c=CaseList[0].Id;
               String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + CaseList[0].id;
               system.debug('URL is'+fullRecordURL );
               erroralias.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
             }
           }
           erroralias.Error_Description__c=MapofWOInformation.get('ExceptionMessage');
           erroralias.External_Status__c=workOrderInfo.statusDataDescription;
           Insert erroralias;
        }
        else
        {
           Error_Log__c erroralias = new Error_Log__c();
           erroralias.External_ID__c=workOrderInfo.mainDataIncidentNumberWorkshop;
           erroralias.Error_Description__c=MapofWOInformation.get('ExceptionMessage');
           erroralias.Message_Body__c=String.Valueof(workOrderInfo);
           erroralias.Direction__c='Inbound';
           erroralias.Operation_Type__c=mainDataBatchDocumenttype;
           erroralias.Country_Code__c=workOrderInfo.ownerAddressDataCountry;
           if(accalias.size()>0)
           {
           erroralias.Source__c=accalias[0].Name;
           }
           else
           {
           erroralias.Source__c=workOrderInfo.workshopAddressDataIdentificationNumber;
           }
           if(erroralias.Error_Description__c=='New Sequential Error Captured')
           {
             erroralias.Error_Status__c='Closed';
           }
           else
           {
           erroralias.Error_Status__c='New';
           }
           erroralias.External_Status__c=workOrderInfo.statusDataDescription;
           Insert erroralias;
           
          //response = req.CreateWorkOrderInformation(workOrderInfo); 
        } 
        system.debug('Error Handling Response-->'+response );
    }
  }
  
  Global Static Void OutBoundErrorHandling(Map<String,String>MapofWOInformation)
  {
    
    B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject workOrderInfo = new B2C_XC3Repairorder2shopsMmXc3Repairorder.WorkOrderWrapperObject(); 
    B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort Req = new B2C_XC3Repairorder2shopsMmXc3Repairorder.EXP_Aftercare2WorkShops_XC3_RepairOrders2ShopsHttpPort();
    Boolean response;
    Blob headerValue = Blob.valueOf('CC-Salesforce:wvgYOIJ02ED[/kS');
    String authorizationHeader = 'Basic '+ EncodingUtil.base64Encode(headerValue);
    Req.inputHttpHeaders_x = new Map<String,String>();
    Req.inputHttpHeaders_x.put('Authorization',authorizationHeader);
    
    String mainDataBatchDocumenttype = MapofWOInformation.get('mainDataBatchDocumenttype');
    Req.inputHttpHeaders_x.put('claimerId', mainDataBatchDocumenttype); 
     
    workOrderInfo.mainDataManufacturerName = 'PHILIPS';
    workOrderInfo.mainDataVersionNumber = 14;
    workOrderInfo.mainDataCustomerIDCall = MapofWOInformation.get('mainDataCustomerIDCall');
    workOrderInfo.mainDataIncidentNumberCall = MapofWOInformation.get('mainDataIncidentNumberCall');
    workOrderInfo.mainDataIncidentNumberManufacturer= MapofWOInformation.get('mainDataIncidentNumberManufacturer');
    workOrderInfo.mainDataSystemResultInfo = MapofWOInformation.get('mainDataSystemResultInfo');
    workOrderInfo.mainDataIncidentNumberWorkshop=MapofWOInformation.get('mainDataIncidentNumberWorkshop');
    
    workOrderInfo.ownerAddressDataAdditionName = '';
    workOrderInfo.ownerAddressDataContactFax = MapofWOInformation.get('ownerAddressDataContactFax');
    workOrderInfo.ownerAddressDataContactPerson = MapofWOInformation.get('ownerAddressDataContactPerson');
    workOrderInfo.ownerAddressDataContactPhone = MapofWOInformation.get('ownerAddressDataContactPhone');
    workOrderInfo.ownerAddressDataIdentificationNumber = MapofWOInformation.get('ownerAddressDataIdentificationNumber');
    workOrderInfo.ownerAddressDataCity = MapofWOInformation.get('ownerAddressDataCity');
    workOrderInfo.ownerAddressDataContactEMail = MapofWOInformation.get('ownerAddressDataContactEMail');
    workOrderInfo.ownerAddressDataContactPhone2 = MapofWOInformation.get('ownerAddressDataContactPhone2');
    workOrderInfo.ownerAddressDataCountry = MapofWOInformation.get('ownerAddressDataCountry');
    workOrderInfo.ownerAddressDataCustomerGroup = MapofWOInformation.get('ownerAddressDataCustomerGroup');
    workOrderInfo.ownerAddressDataFirstName= MapofWOInformation.get('ownerAddressDataFirstName');
    workOrderInfo.ownerAddressDataLanguage= MapofWOInformation.get('ownerAddressDataLanguage');
    workOrderInfo.ownerAddressDataName= MapofWOInformation.get('ownerAddressDataName');
    workOrderInfo.ownerAddressDataSalutation= MapofWOInformation.get('ownerAddressDataSalutation');
    workOrderInfo.ownerAddressDataSocialFiscalnumber= MapofWOInformation.get('ownerAddressDataSocialFiscalnumber');
    workOrderInfo.ownerAddressDataState= MapofWOInformation.get('ownerAddressDataState');
    workOrderInfo.ownerAddressDataStreet= MapofWOInformation.get('ownerAddressDataStreet');
    workOrderInfo.ownerAddressDataZipcode= MapofWOInformation.get('ownerAddressDataZipcode');
    
    workOrderInfo.pickupLogDataTransportDataForwarderData= MapofWOInformation.get('pickupLogDataTransportDataForwarderData');
    workOrderInfo.pickupLogDataTransportDataUniqueOrderID= MapofWOInformation.get('pickupLogDataTransportDataUniqueOrderID');
    
    workOrderInfo.productDataBrand= MapofWOInformation.get('productDataBrand');
    workOrderInfo.productDataExtendedGuaranteeNumber= MapofWOInformation.get('productDataExtendedGuaranteeNumber');
    workOrderInfo.productDataExtendedGuaranteeNumberProof= MapofWOInformation.get('productDataExtendedGuaranteeNumberProof');
    workOrderInfo.productDataProductTypeNumber= MapofWOInformation.get('productDataProductTypeNumber');
    workOrderInfo.productDataProductTypeNumberSWAP= MapofWOInformation.get('productDataProductTypeNumberSWAP');
    workOrderInfo.productDataPurchaseDate= MapofWOInformation.get('productDataPurchaseDate');
    workOrderInfo.productDataReasonForSWAP= MapofWOInformation.get('productDataReasonForSWAP');
    workOrderInfo.productDataSecondSerialNumber= MapofWOInformation.get('productDataSecondSerialNumber');
    workOrderInfo.productDataSerialNumber= MapofWOInformation.get('productDataSerialNumber');
    
    workOrderInfo.repairDataCallCenterAgentID= MapofWOInformation.get('repairDataCallCenterAgentID');
    workOrderInfo.repairDataConsumerDataConsent= MapofWOInformation.get('repairDataConsumerDataConsent');
    workOrderInfo.repairDataErrorConditionCode= MapofWOInformation.get('repairDataErrorConditionCode');
    workOrderInfo.repairDataErrorDescription= MapofWOInformation.get('repairDataErrorDescription');
    workOrderInfo.repairDataErrorDescriptionConfirmed= MapofWOInformation.get('repairDataErrorDescriptionConfirmed');
    workOrderInfo.repairDataErrorRepairCode= MapofWOInformation.get('repairDataErrorRepairCode');
    workOrderInfo.repairDataHandlingCustomerGroup= MapofWOInformation.get('repairDataHandlingCustomerGroup');
    workOrderInfo.repairDataHandlingType= MapofWOInformation.get('repairDataHandlingType');
    workOrderInfo.repairDataOriginCreationDate= MapofWOInformation.get('repairDataOriginCreationDate');
    workOrderInfo.repairDataRepairPreferredAppointmentDate= MapofWOInformation.get('repairDataRepairPreferredAppointmentDate');
    workOrderInfo.repairDataRepairPreferredAppointmentInfo= MapofWOInformation.get('repairDataRepairPreferredAppointmentInfo');
    workOrderInfo.repairDataTypeOfOrder= MapofWOInformation.get('repairDataTypeOfOrder');
    
    workOrderInfo.returnLogDataTransportDataForwarderData= MapofWOInformation.get('returnLogDataTransportDataForwarderData');
    workOrderInfo.returnLogDataTransportDataUniqueOrderID= MapofWOInformation.get('returnLogDataTransportDataUniqueOrderID');
    
    workOrderInfo.statusDataCommentExternal= MapofWOInformation.get('statusDataCommentExternal');
    workOrderInfo.statusDataCommentInternal= MapofWOInformation.get('statusDataCommentInternal');
    workOrderInfo.statusDataDescription= MapofWOInformation.get('statusDataDescription');
    workOrderInfo.statusDataState= MapofWOInformation.get('statusDataState');
    workOrderInfo.statusDataTimeStamp= MapofWOInformation.get('statusDataTimeStamp');
    
    workOrderInfo.workshopAddressDataCity= MapofWOInformation.get('workshopAddressDataCity');
    workOrderInfo.workshopAddressDataContactEMail= MapofWOInformation.get('workshopAddressDataContactEMail');
    workOrderInfo.workshopAddressDataContactPhone= MapofWOInformation.get('workshopAddressDataContactPhone');
    workOrderInfo.workshopAddressDataIdentificationNumber= MapofWOInformation.get('workshopAddressDataIdentificationNumber');
    workOrderInfo.workshopAddressDataName= MapofWOInformation.get('workshopAddressDataName');
    workOrderInfo.workshopAddressDataStreet= MapofWOInformation.get('workshopAddressDataStreet');
    workOrderInfo.workshopAddressDataZipcode= MapofWOInformation.get('workshopAddressDataZipcode');
    
    List<Account> accalias = new List<Account>();
    if(workOrderInfo.workshopAddressDataIdentificationNumber != Null)
    {
      //accalias = [Select Name from Account where Claimer_Id__c=: workOrderInfo.workshopAddressDataIdentificationNumber];
      accalias = [Select Name from Account where Claimer_Id__c=: workOrderInfo.workshopAddressDataIdentificationNumber LIMIT 1];	//US2250051:Abhinaba Poddar:30-Sep-2022:Added this line and commented the above one to solve performance issue
    }
    system.debug('Error Handling request-->'+workOrderInfo);
    if (!Test.isRunningTest())
    {
        if(mainDataBatchDocumenttype=='ORU')
        {
          //response = req.UpdateWorkOrderInformation(workOrderInfo); 
          Error_Log__c erroralias = new Error_Log__c();
           erroralias.Message_Body__c=String.Valueof(workOrderInfo);
           erroralias.External_ID__c=workOrderInfo.mainDataIncidentNumberWorkshop;
           erroralias.Internal_ID__c=workOrderInfo.mainDataIncidentNumberCall;
           if(erroralias.Internal_ID__c != Null)
           {
             //List<Case> CaseList = [Select Id,AccountId,AssetId from case where CaseNumber =: erroralias.Internal_ID__c];
             List<Case> CaseList = [Select Id,AccountId,AssetId from case where CaseNumber =: erroralias.Internal_ID__c LIMIT 1];	//US2250051:Abhinaba Poddar:30-Sep-2022:Added this line and commented the above one to solve performance issue
             if(caselist.size()>0)
             {
               //erroralias.Related_Record_Id__c=CaseList[0].Id;
               String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + CaseList[0].id;
               system.debug('URL is'+fullRecordURL );
               erroralias.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
             }
           }
           erroralias.Error_Description__c=MapofWOInformation.get('ExceptionMessage');
           erroralias.Direction__c='OutBound';
           erroralias.Operation_Type__c=mainDataBatchDocumenttype;
           erroralias.Country_Code__c=workOrderInfo.ownerAddressDataCountry;
           if(accalias.size()>0)
           {
           erroralias.Source__c=accalias[0].Name;
           }
           else
           {
           erroralias.Source__c=workOrderInfo.workshopAddressDataIdentificationNumber;
           }
           if(erroralias.Error_Description__c=='New Sequential Error Captured')
           {
             erroralias.Error_Status__c='Closed';
           }
           else
           {
           erroralias.Error_Status__c='New';
           }
           erroralias.Error_Description__c=MapofWOInformation.get('ExceptionMessage');
           erroralias.External_Status__c=workOrderInfo.statusDataDescription;
           Insert erroralias;
        }
          else if(mainDataBatchDocumenttype=='CLS') 
        {
           Error_Log__c erroralias = new Error_Log__c();
           erroralias.External_ID__c=workOrderInfo.mainDataIncidentNumberWorkshop;
           erroralias.Internal_ID__c=workOrderInfo.mainDataIncidentNumberCall;
           if(erroralias.Internal_ID__c != Null)
           {
             //List<Case> CaseList = [Select Id,AccountId,AssetId from case where CaseNumber =: erroralias.Internal_ID__c];
             List<Case> CaseList = [Select Id,AccountId,AssetId from case where CaseNumber =: erroralias.Internal_ID__c LIMIT 1];	//US2250051:Abhinaba Poddar:30-Sep-2022:Added this line and commented the above one to solve performance issue
             if(caselist.size()>0)
             {
               //erroralias.Related_Record_Id__c=CaseList[0].Id;
               String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + CaseList[0].id;
               system.debug('URL is'+fullRecordURL );
               erroralias.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
             }
           }
           erroralias.Error_Description__c=MapofWOInformation.get('ExceptionMessage');
           erroralias.Message_Body__c=String.Valueof(workOrderInfo);
           erroralias.Direction__c='Outbound';
           erroralias.Operation_Type__c=mainDataBatchDocumenttype;
           erroralias.Country_Code__c=workOrderInfo.ownerAddressDataCountry;
           if(accalias.size()>0)
           {
           erroralias.Source__c=accalias[0].Name;
           }
           else
           {
           erroralias.Source__c=workOrderInfo.workshopAddressDataIdentificationNumber;
           }
           if(erroralias.Error_Description__c=='New Sequential Error Captured')
           {
             erroralias.Error_Status__c='Closed';
           }
           else
           {
           erroralias.Error_Status__c='New';
           }
           erroralias.External_Status__c=workOrderInfo.statusDataDescription;
           Insert erroralias;
           
          //response = req.CreateWorkOrderInformation(workOrderInfo); 
        } 
        else
        {
           Error_Log__c erroralias = new Error_Log__c();
           erroralias.External_ID__c=workOrderInfo.mainDataIncidentNumberWorkshop;
           erroralias.Error_Description__c=MapofWOInformation.get('ExceptionMessage');
           erroralias.Message_Body__c=String.Valueof(workOrderInfo);
           erroralias.Direction__c='Outbound';
           erroralias.Operation_Type__c=mainDataBatchDocumenttype;
           erroralias.Country_Code__c=workOrderInfo.ownerAddressDataCountry;
           erroralias.Internal_ID__c=workOrderInfo.mainDataIncidentNumberCall;
           if(erroralias.Internal_ID__c != Null)
           {
             //List<Case> CaseList = [Select Id,AccountId,AssetId from case where CaseNumber =: erroralias.Internal_ID__c];
             List<Case> CaseList = [Select Id,AccountId,AssetId from case where CaseNumber =: erroralias.Internal_ID__c LIMIT 1];	//US2250051:Abhinaba Poddar:30-Sep-2022:Added this line and commented the above one to solve performance issue
             if(caselist.size()>0)
             {
               //erroralias.Related_Record_Id__c=CaseList[0].Id;
               String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + CaseList[0].id;
               system.debug('URL is'+fullRecordURL );
               erroralias.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
             }
           }
           if(accalias.size()>0)
           {
           erroralias.Source__c=accalias[0].Name;
           }
           else
           {
           erroralias.Source__c=workOrderInfo.workshopAddressDataIdentificationNumber;
           }
           if(erroralias.Error_Description__c=='New Sequential Error Captured')
           {
             erroralias.Error_Status__c='Closed';
           }
           else
           {
           erroralias.Error_Status__c='New';
           }
           erroralias.External_Status__c=workOrderInfo.statusDataDescription;
           Insert erroralias;
           
          //response = req.CreateWorkOrderInformation(workOrderInfo); 
        } 
        system.debug('Error Handling Response-->'+response );
    }
  }
}