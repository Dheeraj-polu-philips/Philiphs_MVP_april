/*****
ClassName: B2C_WorkOrderClassExt
Description: This is an extension class for B2C_WorkOrderClass.
Author: Jairaj Jadhav
Last Modified: 03rd March 2015
*****/

public with sharing class B2C_WorkOrderClassExt
{
    /***
@Description  : This method is written to map the details of workshop and insert WorkOrder Case in Salesforce.
@Author       : Jairaj Jadhav
@Last Modified: 04th March 2015
@Date Modified             Modified By             Description of the update
29-Oct-2020				Abhinaba Poddar			Added logic to update Business_Type__c of Case based on Business_Group_Code__c of Product as per US986739		
***/
    
    public static case mapCase(Asset asst,B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation,Product2 prod, Account acc)
    {
        Account workshop;
        If(WorkOrderInformation.workshopAddressDataIdentificationNumber!=null && WorkOrderInformation.workshopAddressDataIdentificationNumber!='')
        {
            workshop = B2C_AccountDAO.getWorkShopAccountInfo(WorkOrderInformation.workshopAddressDataIdentificationNumber);
        }        
        case newCase = new case();
        //US -374454 : Mark External WorkOrder Id as unique for new workorders  - SKundu //start //Vinod Beniwal add External_Work_Order_Number__c != null condition//
        List<Case> extWOList = [SELECT Id, External_Work_Order_Number__c,casenumber FROM Case 
                                WHERE External_Work_Order_Number__c != null AND External_Work_Order_Number__c = : WorkOrderInformation.mainDataIncidentNumberWorkshop Limit 1];
        if(extWOList.size() > 0){
            Error_Log__c errLog = new Error_Log__c();
            errLog.Error_Status__c = 'New';
            errLog.Type_of_Error__c = 'Data';
            errLog.Error_Qualification__c = 'Do Not Reprocess';
            errLog.Source__c = 'Workshops';
            errLog.Error_Description__c = 'Duplicate External Work Order Number for an existing Case -'+extWOList[0].caseNumber;
            errLog.Short_Description__c = 'The External Work Order Number send to be created is already existing in the system.'; 
            errLog.Resolution_Comments__c = 'Inform the Workshop team.';
            errLog.Operation_Type__c = 'ORD';
            errLog.Message_Body__c = 'class - B2C_WorkOrderClassExt; Method -mapCase';
            errLog.Link__c ='NA';
            errLog.Internal_ID__c =extWOList[0].caseNumber;
            errLog.Interface_Field_5__c ='';
            errLog.Interface_Field_4__c = '';
            errLog.Interface_Field_3__c ='' ;
            errLog.Interface_Field_2__c = '';
            errLog.Interface_Field_1__c = '';
            errLog.External_System__c ='Workshop';
            errLog.External_Status__c='';
            errLog.External_ID__c= WorkOrderInformation.mainDataIncidentNumberWorkshop;
            errLog.Direction__c ='Inbound';
            errLog.Country_Code__c ='';
            database.insert(errLog,false);
            newCase.addError('Case cannot be inserted - Duplicate External Work Order Number');
        }
        //US -374454    //End
        else{
            newCase.Origin = label.B2C_Case_Origin_Workshop_Interface;
            newCase.Case_Domain__c = 'CARE';
            If(WorkOrderInformation.CaseId!=null && WorkOrderInformation.CaseId!='')
                newCase.Origin = WorkOrderInformation.CaseId;
            If(WorkOrderInformation.IncidentID!=null && WorkOrderInformation.IncidentID!='')
                newCase.Case_Domain__c = WorkOrderInformation.IncidentID;
            If(WorkOrderInformation.CasePriority!=null && WorkOrderInformation.CasePriority!='')
                newCase.Case_Type__c = WorkOrderInformation.CasePriority;
            If(WorkOrderInformation.UserLanguage!=null && WorkOrderInformation.UserLanguage!='')
                newCase.Case_Reason__c = WorkOrderInformation.UserLanguage;
            If(WorkOrderInformation.CaseNumber!=null && WorkOrderInformation.CaseNumber!='')
                newCase.Case_Action_Resolution__c = WorkOrderInformation.CaseNumber;
            If(WorkOrderInformation.LoggedByUser!=null && WorkOrderInformation.LoggedByUser!='')
                newCase.Symptom_Code_1__c =  WorkOrderInformation.LoggedByUser;
			If(WorkOrderInformation.conHomeCountry!=null && WorkOrderInformation.conHomeCountry!='')
                    newCase.Home_Country__c =  WorkOrderInformation.conHomeCountry;            
            if(prod != null)
            {
                newCase.Product__c = prod.id;
                // Code part is used by WCMS - Vinod Beniwal//
                if(WorkOrderInformation.consumerDescription != null){
                    newCase.Description = WorkOrderInformation.consumerDescription;
                    newCase.WC_Claims__c = WorkOrderInformation.claimId;
                    newCase.Subject = WorkOrderInformation.productDataProductTypeNumber; //case subject
                }
                /*added by Vinod Beniwal - WCMS*/
                If(WorkOrderInformation.QRsymptomCode!=null && WorkOrderInformation.QRsymptomCode!='')
                    newCase.Q_R_Symptom_Coding__r.id =  WorkOrderInformation.QRsymptomCode;
                If(WorkOrderInformation.symtomcode2!=null && WorkOrderInformation.symtomcode2!='')
                    newCase.Symptom_Code_2__c =  WorkOrderInformation.symtomcode2;
                If(WorkOrderInformation.symtomcode3!=null && WorkOrderInformation.symtomcode3!='')
                    newCase.Symptom_Code_3__c =  WorkOrderInformation.symtomcode3;
                
                //End
                if(asst != null)
                {
                    newCase.assetid = asst.id;
                    if(newCase.assetid == null)
                    {
                        newCase.No_Info_Product__c = true;
                    }
                }
                else
                {
                    newCase.No_Info_Product__c = true;
                }
                
                //US986739 - Code block to update Business Type of Case based on Business_Group_Code__c of Product:START
                //Set<B2C_DA_BusinessGroupCodes__mdt> set_DA_BGCodes = B2C_DA_Utility.fetch_DA_BGCodes();
                
                List<B2C_DA_BusinessGroupCodes__mdt> lst_DA_BGCodes = [Select Business_Group_Code__c From B2C_DA_BusinessGroupCodes__mdt];
                Set<B2C_DA_BusinessGroupCodes__mdt> set_DA_BGCodes = new Set<B2C_DA_BusinessGroupCodes__mdt>();
                set_DA_BGCodes.addAll(lst_DA_BGCodes);
                boolean is_DA_BGCode = false;
                
                for(B2C_DA_BusinessGroupCodes__mdt s: set_DA_BGCodes)
                {
                    if(s.Business_Group_Code__c == prod.Business_Group_Code__c)
                    {
                        is_DA_BGCode = true;
                        break;
                    }
                }
                
                if(is_DA_BGCode)
                {
                    newCase.Business_Type__c = 'DA';
                }
                else
                {
                    newCase.Business_Type__c = 'PH';
                }
                //US986739 - Code block to update Business Type of Case based on Business_Group_Code__c of Product:END
            }
            else
            {
                newCase.No_Info_Product__c = true;
                If(WorkOrderInformation.productDataProductTypeNumber!=null && WorkOrderInformation.productDataProductTypeNumber!='') {
                    newCase.Description='Product Code: '+WorkOrderInformation.productDataProductTypeNumber+'\r\n';
                }
                If(WorkOrderInformation.productDataSerialNumber!=null && WorkOrderInformation.productDataSerialNumber!='') {
                    newCase.Description='Serial Number: '+WorkOrderInformation.productDataSerialNumber+'\r\n'+newCase.Description;
                }
                If(WorkOrderInformation.productDataPurchaseDate!=null && WorkOrderInformation.productDataPurchaseDate!='') {
                    newCase.Description='Purchase Date(MM/DD/YYYY): '+WorkOrderInformation.productDataPurchaseDate+'\r\n'+newCase.Description;
                }
                If(WorkOrderInformation.productDataExtendedGuaranteeNumber!=null && WorkOrderInformation.productDataExtendedGuaranteeNumber!='') {
                    newCase.Description='Contract Number: '+WorkOrderInformation.productDataExtendedGuaranteeNumber+'\r\n'+newCase.Description;
                }
                If(WorkOrderInformation.productDataExtendedGuaranteeNumberProof!=null && WorkOrderInformation.productDataExtendedGuaranteeNumberProof!='') {
                    newCase.Description='Extended Warranty: '+WorkOrderInformation.productDataExtendedGuaranteeNumberProof+'\r\n'+newCase.Description;
                }
            }
            if(acc != null)
            {
                newCase.accountid = acc.id;
                contact newContact=B2C_ContactDAO.getpersonContactInfo(acc.id);
                If(newContact!=null) {
                    newCase.Contactid=newContact.Id;
                }
            }
            
            
            
            If(workshop != null)
            {
                newCase.WorkShop__c = workshop.Id;  
                newCase.Work_Order_Type__c = 'Repair';//updated by Vinod WCMS??
            }
            If(WorkOrderInformation.mainDataIncidentNumberWorkshop != null && WorkOrderInformation.mainDataIncidentNumberWorkshop != '')
            {
                newCase.External_Work_Order_Number__c = WorkOrderInformation.mainDataIncidentNumberWorkshop;
            }
            
            If(WorkOrderInformation.repairDataTypeOfOrder !=null && WorkOrderInformation.repairDataTypeOfOrder != '')
            {
                newCase.Work_Order_Warranty__c = WorkOrderInformation.repairDataTypeOfOrder;
            }
            
            If(WorkOrderInformation.repairDataHandlingType !=null && WorkOrderInformation.repairDataHandlingType != '')
            {
                newCase.Service_Scenario__c = WorkOrderInformation.repairDataHandlingType;
                if(WorkOrderInformation.repairDataHandlingType == 'Exchange')
                {
                    newCase.Work_Order_Type__c = 'Exchange';
                }
                else
                {
                    newCase.Work_Order_Type__c = 'Repair';
                }
            }
            
            If(WorkOrderInformation.repairDataRepairPreferredAppointmentDate != null && WorkOrderInformation.repairDataRepairPreferredAppointmentDate != '')
            {
                newCase.Appointment_Date__c = date.Parse(WorkOrderInformation.repairDataRepairPreferredAppointmentDate);
            }
            
            If(WorkOrderInformation.repairDataRepairPreferredAppointmentInfo != null && WorkOrderInformation.repairDataRepairPreferredAppointmentInfo != '')
            {
                newCase.Appointment_Time__c = WorkOrderInformation.repairDataRepairPreferredAppointmentInfo;
            }
            
            If(WorkOrderInformation.repairDataErrorDescription !=null && WorkOrderInformation.repairDataErrorDescription != '')
            {  //User Story 1823889: PIL : CAPA Infotip : Back Up Plan (Dev and QA)
                //This code is added to as back up plan to mulesoft
                //data recieved repairDataErrorDescription needs to be passed on to other case fields.
                //<repairDataErrorDescription>test|Workshop/Interface|CARE|product related|Repair/WorkOrder|Advance Exchange|08-Quality issue|</repairDataErrorDescription>
                //if(WorkOrderInformation.repairDataErrorDescription.contains('\\|')){
                list<String> InfotipCapaDetails = WorkOrderInformation.repairDataErrorDescription.split('\\|');
                if(InfotipCapaDetails.size() >2){
                    if(InfotipCapaDetails.size() >0){
                        newCase.Error_Description__c =  InfotipCapaDetails[0] ;
                    }
                    
                    if(InfotipCapaDetails.size() >1){
                        newCase.Origin =  InfotipCapaDetails[1] ;
                    }
                    if(InfotipCapaDetails.size() >2){
                        newCase.Case_Domain__c =  InfotipCapaDetails[2] ;
                    }
                    if(InfotipCapaDetails.size() >3){
                        newCase.Case_Type__c =  InfotipCapaDetails[3] ;
                    }
                    if(InfotipCapaDetails.size() >4 /*string.isNotBlank(InfotipCapaDetails[4])*/){
                        newCase.Case_Reason__c =  InfotipCapaDetails[4] ;
                    }
                    if(InfotipCapaDetails.size() >5 ){
                        newCase.Case_Action_Resolution__c =  InfotipCapaDetails[5] ;
                    }
                    if(InfotipCapaDetails.size() >6 ){
                        newCase.Symptom_Code_1__c =  InfotipCapaDetails[6] ;
                    }
                    
                    
                    //}
                }  
                else{
                    newCase.Error_Description__c = WorkOrderInformation.repairDataErrorDescription;
                }
            }
            
            If(WorkOrderInformation.repairDataErrorConditionCode !=null && WorkOrderInformation.repairDataErrorConditionCode!='')
            {
                newCase.Condition_Code__c = WorkOrderInformation.repairDataErrorConditionCode;
            }
            
            If(WorkOrderInformation.repairDataErrorSymptomCode !=null && WorkOrderInformation.repairDataErrorSymptomCode != '')
            {
                newCase.Symptom_Code__c = WorkOrderInformation.repairDataErrorSymptomCode;
            }
            
            If(WorkOrderInformation.repairDataErrorRepairCode !=null && WorkOrderInformation.repairDataErrorRepairCode != '')
            {
                newCase.Wo_Repair_Code__c = WorkOrderInformation.repairDataErrorRepairCode;
            }
            
            If(WorkOrderInformation.returnLogDataTransportDataForwarderData != null && WorkOrderInformation.returnLogDataTransportDataForwarderData != '')
            {
                newCase.Forwarder_Data__c = WorkOrderInformation.returnLogDataTransportDataForwarderData;
            }
            
            If(WorkOrderInformation.returnLogDataTransportDataUniqueOrderID != null && WorkOrderInformation.returnLogDataTransportDataUniqueOrderID != '')
            {
                newCase.Tracking_Number__c = WorkOrderInformation.returnLogDataTransportDataUniqueOrderID;
            }
            
            newCase.Work_Order_Status__c = '';
            /*If(WorkOrderInformation.statusDataDescription != null && WorkOrderInformation.statusDataDescription != '')
{
newCase.Work_Order_Status__c = WorkOrderInformation.statusDataDescription;
}*/
            
            /*If(WorkOrderInformation.statusDataState != null && WorkOrderInformation.statusDataState != '')
{
newCase.Work_Order_Status_Code__c = WorkOrderInformation.statusDataState;
}*/
            
            If(WorkOrderInformation.statusDataCommentExternal != null && WorkOrderInformation.statusDataCommentExternal != '')
            {
                newCase.External_Comments__c = WorkOrderInformation.statusDataCommentExternal;
            }
            
            If(WorkOrderInformation.statusDataCommentInternal != null && WorkOrderInformation.statusDataCommentInternal != '')
            {
                newCase.Internal_Comments__c = WorkOrderInformation.statusDataCommentInternal;
            }
            
            If(WorkOrderInformation.StatusDataConsumerStateDescription != null && WorkOrderInformation.StatusDataConsumerStateDescription != '')
            {
                newCase.Work_Order_Status_Consumer__c = WorkOrderInformation.StatusDataConsumerStateDescription;
            }
            
            If(WorkOrderInformation.repairDataOriginCreationDate != null && WorkOrderInformation.repairDataOriginCreationDate != '')
            {
                newCase.Work_Order_Creation_Date__c = DateTime.ValueOfGMT(WorkOrderInformation.repairDataOriginCreationDate);
            }
            //US152969 - Sequencing of messages in salesforce
            If(WorkOrderInformation.statusDataTimeStamp != null && WorkOrderInformation.statusDataTimeStamp != '')
            {
                newCase.WO_Last_Update_Date__c = DateTime.ValueOfGMT(WorkOrderInformation.statusDataTimeStamp);
            }
            // End US152969
            If(WorkOrderInformation.attachmentDataURL!= null && WorkOrderInformation.attachmentDataURL!= '')
            {
                newCase.View_Order__c ='<a href="'+WorkOrderInformation.attachmentDataURL+'">Click Here</a>';
            }
            else if(workshop != null && workshop.website !=null && workshop.website != '')
            {
                newCase.View_Order__c = '<a href="'+workshop.website+''+WorkOrderInformation.mainDataIncidentNumberWorkshop+'">Click Here</a>';
            }
            else
            {
                //newCase.View_Order__c = '<a href="">Click Here</a>';
                newCase.View_Order__c = '';
            }
            
            If(WorkOrderInformation.statusDataDescription != null && WorkOrderInformation.statusDataDescription != '')
            {
                newCase.Work_Order_Status__c = WorkOrderInformation.statusDataDescription;
            }
            //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
            If(WorkOrderInformation.mainDataBatchDocumenttype != null && WorkOrderInformation.mainDataBatchDocumenttype == 'ORD'){
                newCase = B2C_CaseDAO.insertNewCase(WorkOrderInformation,newCase);
            } else {
                newCase = B2C_CaseDAO.UpdateCase(WorkOrderInformation,newCase);
            }
            //code end
        }
        return newCase;
    }
    
    /***
@Description  : This method is written to map the details of workshop and insert Asset in Salesforce.
@Author       : Jairaj Jadhav
@Last Modified: 03rd March 2015
***/
    public static asset mapAsset(B2C_WorkOrderClass.WorkOrderWrapperObject assetInformation,Product2 prod, Account acc)
    {
        asset newAsset = new asset();
        if(prod != null && Acc != null)
        {
            newAsset.product2id = prod.id;
            newAsset.name = prod.name+' ['+system.now().format()+']';
            newAsset.AccountId = Acc.id;
        }
        
        If(assetInformation.productDataSerialNumber != null && assetInformation.productDataSerialNumber != '')
        {
            newAsset.SerialNumber = assetInformation.productDataSerialNumber;
        }
        
        If(assetInformation.productDataPurchaseDate != null && assetInformation.productDataPurchaseDate != '')
        {
            newAsset.PurchaseDate = date.parse(assetInformation.productDataPurchaseDate);
        }
        
        If(assetInformation.productDataExtendedGuaranteeNumber != null && assetInformation.productDataExtendedGuaranteeNumber != '')
        {
            newAsset.Contract_Number__c = assetInformation.productDataExtendedGuaranteeNumber;
        }
        
        If(assetInformation.productDataExtendedGuaranteeNumberProof != null && assetInformation.productDataExtendedGuaranteeNumberProof != '')
        {
            newAsset.Extended_Warranty__c = boolean.valueOf(assetInformation.productDataExtendedGuaranteeNumberProof);
        }
        
        IF(newAsset != null)
        {
            if(newAsset.name != null)
            {
                /* Missing SR Number : add a field here which will indicate this asset is for PH Work order*/
                /*Not needed as Asset trigger for ACG is okay with exit check conditions*/
                newAsset = B2C_AssestDAO.insertWOAsset(assetInformation,newAsset);
                return newAsset;
            }
        }
        return null;
    }
    
    /***
@Description  : This method is written to map the details of workshop and insert Account in Salesforce.
@Author       : Jairaj Jadhav
@Last Modified: 03rd August 2015
***/
    Public static account mapAccount(B2C_JanrainConsumerDataWrapper janrainAccountData,B2C_WorkOrderClass.WorkOrderWrapperObject accountInformation, Boolean IspersonAccount)
    {
        Account newAccount = new Account();
        if(janrainAccountData != null)
        {
            if(janrainAccountData.uuid360 != null && janrainAccountData.uuid360 != '')
            {
                newAccount.UUID__c = janrainAccountData.uuid360;
            }
        }
        If(accountInformation.repairDataConsumerDataConsent != null && accountInformation.repairDataConsumerDataConsent != '')
        {
            newAccount.Permission_Granted__c = accountInformation.repairDataConsumerDataConsent;
        }
        
        If(accountInformation.ownerAddressDataLanguage != null && accountInformation.ownerAddressDataLanguage != '')
        {
            map<string,Language__c> languageCSMap = Language__c.getAll();
            for(Language__c lang:languageCSMap.values())
            {
                if (lang.ISO_Code__c == accountInformation.ownerAddressDataLanguage)
                {
                    newAccount.Language__c = lang.name;
                }
            }
        }
        
        //Added for US152970
        If(IsPersonAccount)
        {
            If(accountInformation.ownerAddressDataStreetNo != null && accountInformation.ownerAddressDataStreetNo != '' && accountInformation.ownerAddressDataStreet != null && accountInformation.ownerAddressDataStreet != '' && accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '')
            {
                //Fetch Format custom settings
                List<B2C_Trillium_HouseNumStreet__c> HouseStreetformat = B2C_Trillium_HouseNumStreet__c.getAll().values();
                List<B2C_Trillium_StreetHouseNum__c> StreetHouseformat = B2C_Trillium_StreetHouseNum__c.getAll().values();  
                Boolean Housestreet=false;
                Boolean Streethouse=false;  
                //Populate seperate and combined street and hno for Person acc.
                newAccount.Shipping_House_Number__c = accountInformation.ownerAddressDataStreetNo;
                newAccount.Shipping_Street__c = accountInformation.ownerAddressDataStreet;
                newAccount.Validated_Shipping_Address__c = true;
                newAccount.TempShippingSplitCheck__c = true;
                //Make combination to show on standard field
                for(B2C_Trillium_HouseNumStreet__c alias:HouseStreetformat)
                {
                    if(alias.country__c == accountInformation.ownerAddressDataCountry)
                    {
                        Housestreet = true;
                        break;
                    }
                }
                if(Housestreet == False)
                {
                    for(B2C_Trillium_StreetHouseNum__c alias:StreetHouseformat)
                    {
                        if(alias.country__c == accountInformation.ownerAddressDataCountry)
                        {
                            Streethouse=true;
                            break;
                        }
                    }   
                }
                if(Housestreet == true)
                {
                    newAccount.ShippingStreet = accountInformation.ownerAddressDataStreetNo + ' ' + accountInformation.ownerAddressDataStreet;
                }
                if(Streethouse == true)
                {
                    newAccount.ShippingStreet = accountInformation.ownerAddressDataStreet + ' ' + accountInformation.ownerAddressDataStreetNo;
                }                       
            }
            Else
            {
                //Combined hno and street is being sent in the street WSDL field.
                If(accountInformation.ownerAddressDataStreet != Null && accountInformation.ownerAddressDataStreet != '')
                {
                    newAccount.ShippingStreet =  accountInformation.ownerAddressDataStreet;
                }
            }
            if(accountInformation.ownerAddressDataCity != null && accountInformation.ownerAddressDataCity != '')
            {                
                newAccount.ShippingCity = accountInformation.ownerAddressDataCity;
            }
            if(accountInformation.ownerAddressDataState != null && accountInformation.ownerAddressDataState != '')
            {
                if(accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '')
                {
                    if(accountInformation.ownerAddressDataCountry=='BR'|| accountInformation.ownerAddressDataCountry == 'JP' || accountInformation.ownerAddressDataCountry == 'J2')
                    {
                        string sString = accountInformation.ownerAddressDataState;
                        if(sString.contains('|'))
                        {
                            string newString = sString .replace('&#124;', '|');
                            string[] splitted = newString.split('\\|');
                            newAccount.ShippingStateCode = splitted[0];
                            newAccount.Shipping_Township_Borough_Municipality__c = splitted[1];
                        }
                        else
                        {
                            newAccount.ShippingStateCode = accountInformation.ownerAddressDataState;
                        }
                    }
                    else
                    {
                        newAccount.ShippingStateCode = accountInformation.ownerAddressDataState;
                    }
                }  
            }
            if(accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '')
            {
                newAccount.ShippingCountryCode = accountInformation.ownerAddressDataCountry;
            }
            if(accountInformation.ownerAddressDataZipCode != null && accountInformation.ownerAddressDataZipCode != '')
            {
                newAccount.ShippingPostalCode = accountInformation.ownerAddressDataZipCode;
            } 
        }      
        If(accountInformation.ownerAddressDataSalutation != null && accountInformation.ownerAddressDataSalutation != '' && IspersonAccount)
        {
            newAccount.Salutation = accountInformation.ownerAddressDataSalutation;
        }
        
        If(accountInformation.ownerAddressDataName != null && accountInformation.ownerAddressDataName != '')
        {
            if(IspersonAccount)
            {
                newAccount.LastName = accountInformation.ownerAddressDataName;
            }
            else
            {
                newAccount.Name = accountInformation.ownerAddressDataName;
            }
        }
        
        If(accountInformation.ownerAddressDataFirstName != null && accountInformation.ownerAddressDataFirstName != '' && IspersonAccount)
        {
            newAccount.FirstName = accountInformation.ownerAddressDataFirstName;   
        }
        //Split House number and street is being sent
        If(accountInformation.ownerAddressDataStreetNo != null && accountInformation.ownerAddressDataStreetNo != '' && accountInformation.ownerAddressDataStreet != null && accountInformation.ownerAddressDataStreet != '' && accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '')
        {
            //Fetch Format custom settings
            List<B2C_Trillium_HouseNumStreet__c> HouseStreetformat = B2C_Trillium_HouseNumStreet__c.getAll().values();
            List<B2C_Trillium_StreetHouseNum__c> StreetHouseformat = B2C_Trillium_StreetHouseNum__c.getAll().values();  
            Boolean Housestreet=false;
            Boolean Streethouse=false;      
            If(!IsPersonAccount)
            {
                //Populate seperate and combined street and hno for business acc.
                newAccount.Billing_House_Number__c = accountInformation.ownerAddressDataStreetNo;
                newAccount.Billing_Street__c = accountInformation.ownerAddressDataStreet;
                newAccount.Validated_Billing_Address__c = true;
                newAccount.TempBillingSplitCheck__c = true;
                //Make combination to show on standard field
                for(B2C_Trillium_HouseNumStreet__c alias:HouseStreetformat)
                {
                    if(alias.country__c == accountInformation.ownerAddressDataCountry)
                    {
                        Housestreet = true;
                        break;
                    }
                }
                if(Housestreet == False)
                {
                    for(B2C_Trillium_StreetHouseNum__c alias:StreetHouseformat)
                    {
                        if(alias.country__c == accountInformation.ownerAddressDataCountry)
                        {
                            Streethouse=true;
                            break;
                        }
                    }   
                }
                if(Housestreet == true)
                {
                    newAccount.BillingStreet = accountInformation.ownerAddressDataStreetNo + ' ' + accountInformation.ownerAddressDataStreet;
                }
                if(Streethouse == true)
                {
                    newAccount.BillingStreet = accountInformation.ownerAddressDataStreet + ' ' + accountInformation.ownerAddressDataStreetNo;
                }                                    
            }
            else
            {
                //Populate seperate and combined street and hno for Person acc.
                newAccount.Home_House_Number__c = accountInformation.ownerAddressDataStreetNo;
                newAccount.Home_Street__c = accountInformation.ownerAddressDataStreet;
                newAccount.Validated_Home_Address__c = true;
                newAccount.TempHomeSplitCheck__c = true;
                //Make combination to show on standard field
                for(B2C_Trillium_HouseNumStreet__c alias:HouseStreetformat)
                {
                    if(alias.country__c == accountInformation.ownerAddressDataCountry)
                    {
                        Housestreet = true;
                        break;
                    }
                }
                if(Housestreet == False)
                {
                    for(B2C_Trillium_StreetHouseNum__c alias:StreetHouseformat)
                    {
                        if(alias.country__c == accountInformation.ownerAddressDataCountry)
                        {
                            Streethouse=true;
                            break;
                        }
                    }   
                }
                if(Housestreet == true)
                {
                    newAccount.PersonOtherStreet = accountInformation.ownerAddressDataStreetNo + ' ' + accountInformation.ownerAddressDataStreet;
                }
                if(Streethouse == true)
                {
                    newAccount.PersonOtherStreet = accountInformation.ownerAddressDataStreet + ' ' + accountInformation.ownerAddressDataStreetNo;
                }  
            }
        }
        else
        {
            //Combined hno and street is being sent in the street WSDL field.
            If(accountInformation.ownerAddressDataStreet != null && accountInformation.ownerAddressDataStreet != '' )
            {
                If(!IsPersonAccount)
                {
                    newAccount.BillingStreet = accountInformation.ownerAddressDataStreet;
                }
                else
                {
                    newAccount.PersonOtherStreet = accountInformation.ownerAddressDataStreet;
                }
            }
        }
        If(accountInformation.ownerAddressDataZipcode != null && accountInformation.ownerAddressDataZipcode != '')
        {
            If(!IsPersonAccount)
            {
                newAccount.BillingPostalCode = accountInformation.ownerAddressDataZipcode;
            }
            else
            {
                newAccount.PersonOtherPostalCode = accountInformation.ownerAddressDataZipcode;
            }
        }
        
        If(accountInformation.ownerAddressDataCity != null && accountInformation.ownerAddressDataCity != '')
        {
            If(!IsPersonAccount)
            {
                newAccount.BillingCity = accountInformation.ownerAddressDataCity;
            }
            else
            {
                newAccount.PersonOtherCity = accountInformation.ownerAddressDataCity;
            }
        }
        
        If(accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '')
        {
            If(!IsPersonAccount)
            {
                newAccount.BillingCountryCode = accountInformation.ownerAddressDataCountry;
            }
            else
            {
                newAccount.PersonOtherCountryCode = accountInformation.ownerAddressDataCountry;
            }
        }
        
        If(accountInformation.ownerAddressDataState != null && accountInformation.ownerAddressDataState != '')
        {
            If(!IsPersonAccount)
            {
                //newAccount.BillingState = accountInformation.ownerAddressDataState;
                if(accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '')
                {
                    if(accountInformation.ownerAddressDataCountry=='BR' || accountInformation.ownerAddressDataCountry == 'JP' || accountInformation.ownerAddressDataCountry == 'J2')
                    {
                        string sString = accountInformation.ownerAddressDataState;
                        if(sString.contains('|'))
                        {
                            string newString = sString .replace('&#124;', '|');
                            string[] splitted = newString.split('\\|');
                            newAccount.BillingStateCode = splitted[0];
                            newAccount.Billing_Township_Borough_Municipality__c = splitted[1];
                        }
                        else
                        {
                            newAccount.BillingStateCode = accountInformation.ownerAddressDataState;
                        }
                    }
                    else
                    {
                        newAccount.BillingStateCode = accountInformation.ownerAddressDataState;
                    }
                }  
            }
            else
            {
                if(accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '')
                {
                    if(accountInformation.ownerAddressDataCountry=='BR' || accountInformation.ownerAddressDataCountry == 'JP' || accountInformation.ownerAddressDataCountry == 'J2')
                    {
                        string sString = accountInformation.ownerAddressDataState;
                        if(sString.contains('|'))
                        {
                            string newString = sString .replace('&#124;', '|');
                            string[] splitted = newString.split('\\|');
                            newAccount.PersonOtherStateCode = splitted[0];
                            newAccount.Township_Borough_Municipality__c = splitted[1];
                        }
                        else
                        {
                            newAccount.PersonOtherStateCode = accountInformation.ownerAddressDataState;
                        }
                    }
                    else
                    {
                        newAccount.PersonOtherStateCode = accountInformation.ownerAddressDataState;
                    }
                }    
            }
        }
        
        If(accountInformation.ownerAddressDataContactPhone != null && accountInformation.ownerAddressDataContactPhone != '')
        {
            if(!IsPersonAccount)
            {
                newAccount.phone = accountInformation.ownerAddressDataContactPhone;
            }
            else
            {
                newAccount.PersonHomePhone = accountInformation.ownerAddressDataContactPhone;
            }
        }
        
        If(accountInformation.ownerAddressDataContactEMail != null && accountInformation.ownerAddressDataContactEMail != '')
        {
            If(!IsPersonAccount)
            {
                newAccount.Other_Email__c = accountInformation.ownerAddressDataContactEMail;
            }
            else
            {
                newAccount.PersonEmail = accountInformation.ownerAddressDataContactEMail;
            }
        }
        
        If(accountInformation.ownerAddressDataContactFax != null && accountInformation.ownerAddressDataContactFax != '')
        {
            newAccount.Fax = accountInformation.ownerAddressDataContactFax;
        }
        
        if(accountInformation.ownerAddressDataContactPhone2 != null && accountInformation.ownerAddressDataContactPhone2 != '' && IspersonAccount)
        {
            newAccount.PersonMobilePhone = accountInformation.ownerAddressDataContactPhone2;
        }
        
        If(accountInformation.ownerAddressDataSocialFiscalnumber != null && accountInformation.ownerAddressDataSocialFiscalnumber != '')
        {
            newAccount.Tax_Number__c = accountInformation.ownerAddressDataSocialFiscalnumber;
        }
        
        If(!IsPersonAccount)
        {
            newAccount.RecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId();
        }
        Else
        {
            newAccount.RecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        }
        if(newAccount != null && IsPersonAccount)
        {
            if(newAccount.lastName != null)
            {
                newAccount = B2C_AccountDAO.workOrderAccountInsert(accountInformation, newAccount);
                return newAccount;
            }
        }
        else if(newAccount != null && !IsPersonAccount)
        {
            if(newAccount.Name != null)
            {
                newAccount = B2C_AccountDAO.workOrderAccountInsert(accountInformation, newAccount);
                return newAccount;
            }
        }
        return null;
    }
}