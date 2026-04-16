/**
@Classname :       B2C_UpdateWorkOrderInfo
@Description :     This class is written to update Account and Asset for data coming from Workshops.
@Author:           Anurag Singh
@Last Modified:    06/10/2015
**/
public with sharing class B2C_UpdateWorkOrderInfo
{
    public static final String PIPE_HTML_ENCODED = '&#124;';
    
    /**
    @Description: Updates Existing Account using Information Coming from Workshops.
    @Param :      Case,Workshop Information,Boolean
    @Return:      Void.
    **/
    
    
    /**
    @Description:US3691316 SonarQube fixes made
    @Author : Shanvi Kayal
    **/
    
    Public static void updateExistingAccount(Account existingAccount, Case existingCase, B2C_WorkOrderClass.WorkOrderWrapperObject  accountInformation, Boolean isPersonAccount)
    {
        Boolean isUpdateAccount = false;
       
        if (existingCase != null && String.valueOf(existingCase.AccountId) != null && String.valueOf(existingCase.AccountId) != '') 
        {
                ID existingaccountid= existingCase.AccountId;
               
            existingAccount = [
                SELECT Id, RecordType.Name, Permission_Granted__c, Language__c, Salutation, PersonOtherStreet,
                ShippingStreet, ShippingCity, ShippingStateCode, Shipping_Township_Borough_Municipality__c,
                ShippingState, ShippingCountryCode, ShippingPostalCode, PersonOtherPostalCode, PersonOtherCity,
                PersonOtherCountryCode, PersonOtherState, PersonOtherStateCode, Township_Borough_Municipality__c,
                PersonHomePhone, PersonEmail, Fax, PersonMobilePhone, Tax_Number__c, Validated_Home_Address__c,
                Validated_Shipping_Address__c, Home_Street__c, Home_House_Number__c, Shipping_House_Number__c,
                Shipping_Street__c, BillingStreet, BillingPostalCode, BillingCity, BillingCountryCode, BillingState,
                Phone, Other_Email__c, Validated_Billing_Address__c, Billing_Street__c, Billing_House_Number__c,
                TempBillingSplitCheck__c, TempShippingSplitCheck__c
                FROM Account
                WHERE Id = :existingaccountid
            ];               
            
        }

         //Added by Nithin as part of US-3969922
        if(existingAccount != null && label.B2C_Ignore_Workshop_Acc_Update.equalsIgnoreCase('yes'))
        {
            return;
        }
        //End of changes done by nithin

        if (accountInformation.repairDataConsumerDataConsent != null &&
            accountInformation.repairDataConsumerDataConsent != '' &&
            existingAccount.Permission_Granted__c != accountInformation.repairDataConsumerDataConsent) 
                {
          
      existingAccount.Permission_Granted__c = accountInformation.repairDataConsumerDataConsent;
      isUpdateAccount = True;
          
        }

        If(accountInformation.ownerAddressDataLanguage != null && accountInformation.ownerAddressDataLanguage != '')
        {
            map<string,Language__c> languageCSMap = Language__c.getAll();
            for(Language__c lang:languageCSMap.values())
            {
                if ((lang.ISO_Code__c == accountInformation.ownerAddressDataLanguage) && (existingAccount.Language__c != lang.name))
                {
                    existingAccount.Language__c = lang.name;
                    isUpdateAccount = true;
                }
            }
        }
    
        If(accountInformation.ownerAddressDataSalutation != null && accountInformation.ownerAddressDataSalutation != '' && IspersonAccount &&
           existingAccount.Salutation != accountInformation.ownerAddressDataSalutation && IspersonAccount)
        {
      existingAccount.Salutation = accountInformation.ownerAddressDataSalutation;
      isUpdateAccount = True;
        }
        
        If(accountInformation.ownerAddressDataStreet != null && accountInformation.ownerAddressDataStreet != '')
        {
            //Fetch Format custom settings
            List<B2C_Trillium_HouseNumStreet__c> houseStreetFormat = B2C_Trillium_HouseNumStreet__c.getAll().values();
            List<B2C_Trillium_StreetHouseNum__c> streetHouseFormat = B2C_Trillium_StreetHouseNum__c.getAll().values();  
            Boolean houseStreet=false;
            Boolean streetHouse=false;  
            If(!isPersonAccount)
            {
                //Split House number and street is being sent
                If(accountInformation.ownerAddressDataStreetNo != null && accountInformation.ownerAddressDataStreetNo != '' 
        && accountInformation.ownerAddressDataStreet != null &&accountInformation.ownerAddressDataStreet != '' &&
        accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '' )
        {
          If((existingAccount.Billing_House_Number__c != accountInformation.ownerAddressDataStreetNo) || 
          (existingAccount.Billing_Street__c != accountInformation.ownerAddressDataStreet))
                {
            //Populate seperate and combined street and hno for business acc.
            existingAccount.Billing_House_Number__c = accountInformation.ownerAddressDataStreetNo;
            existingAccount.Billing_Street__c = accountInformation.ownerAddressDataStreet;
            existingAccount.Validated_Billing_Address__c = true;
            existingAccount.TempBillingSplitCheck__c = true;
            //Make combination to show on standard field
            for(B2C_Trillium_HouseNumStreet__c alias:houseStreetFormat)
            {
              if(alias.country__c == accountInformation.ownerAddressDataCountry)
              {
                houseStreet = true;
                break;
              }
            }
            if(houseStreet == False)
            {
              for(B2C_Trillium_StreetHouseNum__c alias:streetHouseFormat)
              {
                if(alias.country__c == accountInformation.ownerAddressDataCountry)
                {
                  streetHouse=true;
                  break;
                }
              }   
            }
            if(houseStreet == true)
            {
              existingAccount.BillingStreet = accountInformation.ownerAddressDataStreetNo + ' ' + accountInformation.ownerAddressDataStreet;
            }
            if(streetHouse == true)
            {
              existingAccount.BillingStreet = accountInformation.ownerAddressDataStreet + ' ' + accountInformation.ownerAddressDataStreetNo;
            } 
            isUpdateAccount = True;
        }
        }
        //Combined hno and street is being sent in the street WSDL field.
                else If(existingAccount.BillingStreet != accountInformation.ownerAddressDataStreet)
        {
          existingAccount.BillingStreet = accountInformation.ownerAddressDataStreet;
          existingAccount.Validated_Billing_Address__c = false;
          existingAccount.Billing_House_Number__c = null;
          existingAccount.Billing_Street__c = null;
          isUpdateAccount = True;
        }
            }
            else
            {
                //Split House number and street is being sent
                If(accountInformation.ownerAddressDataStreetNo != null && accountInformation.ownerAddressDataStreetNo != '' 
        && accountInformation.ownerAddressDataStreet != null && accountInformation.ownerAddressDataStreet != '' &&
        accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '')
        {
        If((existingAccount.Home_House_Number__c != accountInformation.ownerAddressDataStreetNo) ||
        (existingAccount.Home_Street__c != accountInformation.ownerAddressDataStreet))
                {
          //Populate seperate and combined street and hno for Person acc.
          existingAccount.Home_House_Number__c = accountInformation.ownerAddressDataStreetNo;
          existingAccount.Home_Street__c = accountInformation.ownerAddressDataStreet;
          existingAccount.Validated_Home_Address__c = true;
          existingAccount.TempHomeSplitCheck__c = true;
          //Make combination to show on standard field
          for(B2C_Trillium_HouseNumStreet__c alias:houseStreetFormat)
          {
            if(alias.country__c == accountInformation.ownerAddressDataCountry)
            {
              houseStreet = true;
              break;
            }
          }
          if(houseStreet == False)
          {
            for(B2C_Trillium_StreetHouseNum__c alias:streetHouseFormat)
            {
              if(alias.country__c == accountInformation.ownerAddressDataCountry)
              {
                streetHouse=true;
                break;
              }
            }   
          }
          if(houseStreet == true)
          {
            existingAccount.PersonOtherStreet = accountInformation.ownerAddressDataStreetNo + ' ' + accountInformation.ownerAddressDataStreet;
          }
          if(streetHouse == true)
          {
            existingAccount.PersonOtherStreet = accountInformation.ownerAddressDataStreet + ' ' + accountInformation.ownerAddressDataStreetNo;
          }
             
          isUpdateAccount = True;
                }
                }
        //Combined hno and street is being sent in the street WSDL field.
                else If(existingAccount.PersonOtherStreet != accountInformation.ownerAddressDataStreet)
        {

          existingAccount.PersonOtherStreet = accountInformation.ownerAddressDataStreet;
          existingAccount.Validated_Home_Address__c = false;
          existingAccount.Home_House_Number__c = null;
          existingAccount.Home_Street__c = null;
          isUpdateAccount = True;
        }          
                If(existingAccount.ShippingStreet == Null || existingAccount.ShippingStreet == '')
                {
                    //Split House number and street is being sent
                    If(accountInformation.ownerAddressDataStreetNo != null && 
                       accountInformation.ownerAddressDataStreetNo != '' && 
                       accountInformation.ownerAddressDataStreet != null && 
                       accountInformation.ownerAddressDataStreet != '' && 
                       accountInformation.ownerAddressDataCountry != null && 
                       accountInformation.ownerAddressDataCountry != '' &&
                       existingAccount.Shipping_House_Number__c != accountInformation.ownerAddressDataStreetNo &&
                      existingAccount.Shipping_Street__c != accountInformation.ownerAddressDataStreet )
                    {
                       //Populate seperate and combined street and hno for Person acc.
                        existingAccount.Shipping_House_Number__c = accountInformation.ownerAddressDataStreetNo;
                        existingAccount.Shipping_Street__c = accountInformation.ownerAddressDataStreet;
                        existingAccount.Validated_Shipping_Address__c  = true;
                        existingAccount.TempShippingSplitCheck__c = true;
                        //Make combination to show on standard field
                        for(B2C_Trillium_HouseNumStreet__c alias:houseStreetFormat)
                        {
                            if(alias.country__c == accountInformation.ownerAddressDataCountry)
                            {
                                houseStreet = true;
                                break;
                            }
                        }
                        if(houseStreet == False)
                        {
                            for(B2C_Trillium_StreetHouseNum__c alias:streetHouseFormat)
                            {
                                if(alias.country__c == accountInformation.ownerAddressDataCountry)
                                {
                                    streetHouse=true;
                                    break;
                                }
                            }   
                        }
                        if(houseStreet == true)
                        {
                            existingAccount.ShippingStreet = accountInformation.ownerAddressDataStreetNo + ' ' + accountInformation.ownerAddressDataStreet;
                        }
                        if(streetHouse == true)
                        {
                            existingAccount.ShippingStreet = accountInformation.ownerAddressDataStreet + ' ' + accountInformation.ownerAddressDataStreetNo;
                        } 
                        isUpdateAccount = True; 
                    }
          //Combined hno and street is being sent in the street WSDL field.
                    else If(existingAccount.ShippingStreet  != accountInformation.ownerAddressDataStreet)
          {
            existingAccount.ShippingStreet = accountInformation.ownerAddressDataStreet;
            existingAccount.Validated_Shipping_Address__c = false;
            existingAccount.Shipping_House_Number__c = null;
            existingAccount.Shipping_Street__c = null;
            isUpdateAccount = True;
          }
                    if(accountInformation.ownerAddressDataCity != null && accountInformation.ownerAddressDataCity != '')
                        existingAccount.ShippingCity = accountInformation.ownerAddressDataCity;
                    if(accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '' && 
                       accountInformation.ownerAddressDataState != null && accountInformation.ownerAddressDataState != '')
                    {
                        
                        If(accountInformation.ownerAddressDataCountry == 'BR' || accountInformation.ownerAddressDataCountry == 'JP' || accountInformation.ownerAddressDataCountry == 'J2')
                        {
                            string sString = accountInformation.ownerAddressDataState;
                            If(sString.contains('|'))
                            {
                                string newString = sString .replace(PIPE_HTML_ENCODED, '|');
                                string[] splitted = newString.split('\\|');
                                existingAccount.ShippingStateCode = splitted[0];
                                existingAccount.Shipping_Township_Borough_Municipality__c=splitted[1];
                            }
                            else
                            {
                                existingAccount.ShippingStateCode = accountInformation.ownerAddressDataState;
                            }
                        }
                        else
                        {   
                          existingAccount.ShippingStateCode = accountInformation.ownerAddressDataState;
                        }
                    }
                    if(accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '')
                        existingAccount.ShippingCountrycode = accountInformation.ownerAddressDataCountry;
                    if(accountInformation.ownerAddressDataZipCode != null && accountInformation.ownerAddressDataZipCode != '')    
                        existingAccount.ShippingPostalCode = accountInformation.ownerAddressDataZipCode;
                    isUpdateAccount=True;
                }
            }
        }

        If(accountInformation.ownerAddressDataZipcode != null && accountInformation.ownerAddressDataZipcode != '')
        {
            If(!isPersonAccount)
            {
                If(existingAccount.BillingPostalCode != accountInformation.ownerAddressDataZipcode)
                {
                    existingAccount.BillingPostalCode = accountInformation.ownerAddressDataZipcode;
                    isUpdateAccount = True;
                }
            }
            else If(existingAccount.PersonOtherPostalCode != accountInformation.ownerAddressDataZipcode)
      {
        existingAccount.PersonOtherPostalCode = accountInformation.ownerAddressDataZipcode;
        isUpdateAccount = True;
      }
        }

        If(accountInformation.ownerAddressDataCity != null && accountInformation.ownerAddressDataCity != '')
        {
            If(!isPersonAccount)
            {
                If(existingAccount.BillingCity != accountInformation.ownerAddressDataCity)
                {
                    existingAccount.BillingCity = accountInformation.ownerAddressDataCity;
                    isUpdateAccount = True;
                }
            }
            else If(existingAccount.PersonOtherCity != accountInformation.ownerAddressDataCity)
            {
        existingAccount.PersonOtherCity = accountInformation.ownerAddressDataCity;
        isUpdateAccount = True;
            }
        }

        If(accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '') {
            If(!isPersonAccount)
            {
                If(existingAccount.BillingCountryCode != accountInformation.ownerAddressDataCountry)
                {
                    existingAccount.BillingCountryCode = accountInformation.ownerAddressDataCountry;
                    isUpdateAccount = True;
                }
            }
            else
            {
                If(existingAccount.PersonOtherCountryCode != accountInformation.ownerAddressDataCountry)
                {
                    existingAccount.PersonOtherCountryCode = accountInformation.ownerAddressDataCountry;
                    isUpdateAccount = True;
                }
            }
        }

        If(accountInformation.ownerAddressDataState != null && accountInformation.ownerAddressDataState != '')
        {
            If(!isPersonAccount)
            {
                if(accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '' &&
                   accountInformation.ownerAddressDataState != null && accountInformation.ownerAddressDataState != '' && existingAccount.BillingState != accountInformation.ownerAddressDataState)
                {
                    
                        
                        if(accountInformation.ownerAddressDataCountry=='BR'|| accountInformation.ownerAddressDataCountry == 'JP' || accountInformation.ownerAddressDataCountry == 'J2')
                        {
                            string sString = accountInformation.ownerAddressDataState;
                            if(sString.contains('|'))
                            {
                                string newString = sString .replace(PIPE_HTML_ENCODED, '|');
                                string[] splitted = newString.split('\\|');
                                existingAccount.BillingStateCode = splitted[0];
                                existingAccount.Billing_Township_Borough_Municipality__c = splitted[1];
                            }
                            else
                            {
                              existingAccount.BillingStateCode = accountInformation.ownerAddressDataState;
                            }
                        }
                        else
                        { 
                            existingAccount.BillingStateCode  = accountInformation.ownerAddressDataState;
                        } 
                        isUpdateAccount=True;
                    
                }
            }
            else
            {
                if(accountInformation.ownerAddressDataCountry != null && accountInformation.ownerAddressDataCountry != '' && accountInformation.ownerAddressDataState != null && 
                   accountInformation.ownerAddressDataState != '' && existingAccount.PersonOtherState != accountInformation.ownerAddressDataState)
                {
                    
                        
                        if(accountInformation.ownerAddressDataCountry=='BR'|| accountInformation.ownerAddressDataCountry == 'JP' || accountInformation.ownerAddressDataCountry == 'J2')
                        {
                            string sString = accountInformation.ownerAddressDataState;
                            if(sString.contains('|'))
                            {
                                string newString = sString .replace(PIPE_HTML_ENCODED, '|');
                                string[] splitted = newString.split('\\|');
                                existingAccount.PersonOtherStateCode = splitted[0];
                                existingAccount.Township_Borough_Municipality__c = splitted[1];
                            }
                            else
                            {
                              existingAccount.PersonOtherStateCode = accountInformation.ownerAddressDataState;
                            }
                        }
                        else
                        { 
                            existingAccount.PersonOtherStateCode = accountInformation.ownerAddressDataState;
                        } 
                        isUpdateAccount = True;
                    
                }
            }
        }

        If(accountInformation.ownerAddressDataContactPhone != null && accountInformation.ownerAddressDataContactPhone != '')
        {
            if(!isPersonAccount)
            {
                if(existingAccount.phone != accountInformation.ownerAddressDataContactPhone)
                {
                    existingAccount.phone = accountInformation.ownerAddressDataContactPhone;
                    isUpdateAccount = True;
                }
            }
            else
            {
                if(existingAccount.PersonHomePhone != accountInformation.ownerAddressDataContactPhone)
                {
                    existingAccount.PersonHomePhone = accountInformation.ownerAddressDataContactPhone;
                    isUpdateAccount = True;
                }
            }
        }

        If(accountInformation.ownerAddressDataContactEMail != null && accountInformation.ownerAddressDataContactEMail != '')
        {
            If(!isPersonAccount)
            {
                If(existingAccount.Other_Email__c != accountInformation.ownerAddressDataContactEMail)
                {
                    existingAccount.Other_Email__c = accountInformation.ownerAddressDataContactEMail;
                    isUpdateAccount = True;
                }
            }
            else
            {
                If(existingAccount.PersonEmail != accountInformation.ownerAddressDataContactEMail)
                {
                    existingAccount.PersonEmail = accountInformation.ownerAddressDataContactEMail;
                    isUpdateAccount = True;
                }
            }
        }

        If(accountInformation.ownerAddressDataContactFax != null && accountInformation.ownerAddressDataContactFax != '' && 
           existingAccount.Fax != accountInformation.ownerAddressDataContactFax)
        {
            
            
                existingAccount.Fax = accountInformation.ownerAddressDataContactFax;
                isUpdateAccount = True;
            
        }

        If(accountInformation.ownerAddressDataContactPhone2 != null && accountInformation.ownerAddressDataContactPhone2 != '' && IspersonAccount &&
           existingAccount.PersonMobilePhone != accountInformation.ownerAddressDataContactPhone2)
        {
            
            
                existingAccount.PersonMobilePhone = accountInformation.ownerAddressDataContactPhone2;
                isUpdateAccount = True;
            
        }
        If(accountInformation.ownerAddressDataSocialFiscalnumber != null && accountInformation.ownerAddressDataSocialFiscalnumber != '' &&
           existingAccount.Tax_Number__c != accountInformation.ownerAddressDataSocialFiscalnumber)
        {
            
            
                existingAccount.Tax_Number__c = accountInformation.ownerAddressDataSocialFiscalnumber;
                isUpdateAccount = True;
            
        }

        If(existingAccount != null && isUpdateAccount)
        {
             existingAccount = B2C_AccountDAO.workOrderAccountUpdate(accountInformation, existingAccount);
        }
    }
    
     /**
    @Description: Updates Existing Asset using Information Coming from Workshops.
    @Param :      Workshop Information,Case
    @Return:      Void.
    **/
    Public static Void updateAsset(B2C_WorkOrderClass.WorkOrderWrapperObject  workOrderInformation, Asset existingAsset, Case existingCase)
    {
        boolean isAssetUpdate = false;
        if(existingCase != null && String.Valueof(existingCase.assetId) != null && String.valueof(existingCase.assetId) != '')
        {
            
            
                existingAsset = [select id, name, Contract_Number__c, Product2Id, SerialNumber, PurchaseDate,product2.name from Asset where id =: existingCase.assetId];
            
        }
        
        If(workOrderInformation.productDataExtendedGuaranteeNumber != null && workOrderInformation.productDataExtendedGuaranteeNumber != '' && 
           existingAsset.Contract_Number__c != workOrderInformation.productDataExtendedGuaranteeNumber)
        {
            
            
                existingAsset.Contract_Number__c = workOrderInformation.productDataExtendedGuaranteeNumber;
                isAssetUpdate = true;
            
        }
        
        if(workOrderInformation.productDataProductTypeNumber != existingAsset.product2.name)
        {
            try
            {
                Product2 pr;
                if(B2C_Product2DAO.getWOProd(workOrderInformation.productDataProductTypeNumber, workOrderInformation.mainDataManufacturerCountryID,
                                             workOrderInformation.OwnerAddressDataLanguage) != null)

                {
                    pr = B2C_Product2DAO.getWOProd(workOrderInformation.productDataProductTypeNumber,workOrderInformation.mainDataManufacturerCountryID,workOrderInformation.OwnerAddressDataLanguage);

                }
                else
                {
                    pr = B2C_Product2DAO.getWOProdwithoutCountry(workOrderInformation.productDataProductTypeNumber);
                }
                if(pr != null)
                {
                    existingAsset.Product2Id = pr.id;
                    isAssetUpdate = true;
                    existingAsset.name = workOrderInformation.productDataProductTypeNumber+'['+system.now().format()+']';
                }           
            }
            catch(exception e)
            {
                system.debug('Exception---------->'+e);
            }
        }
        
        If(workOrderInformation.productDataSerialNumber != null && workOrderInformation.productDataSerialNumber != ''
           && existingAsset.SerialNumber != workOrderInformation.productDataSerialNumber)
        {
            
                existingAsset.SerialNumber = workOrderInformation.productDataSerialNumber;
                isAssetUpdate = true;
            
        }
        If(workOrderInformation.productDataPurchaseDate != null && workOrderInformation.productDataPurchaseDate != '' && 
           existingAsset.PurchaseDate != date.Parse(workOrderInformation.productDataPurchaseDate))
        {
            
            
                existingAsset.PurchaseDate = date.Parse(workOrderInformation.productDataPurchaseDate);
                isAssetUpdate = true;
            
        }
        
        If(isAssetUpdate = true)
        {
            B2C_AssestDAO.updateWOAsset(workOrderInformation, existingAsset);
        }
    }
    
    /**
    @Description: Updates Existing Case using Information Coming from Workshops.
    @Param :      Workshop Information
    @Return:      Void.
    @Created By: Jairaj Jadhav
    @Last Modified Date: 23-06-2015
    **/
    Public static Void updateCaseWorkshopInfo(B2C_WorkOrderClass.WorkOrderWrapperObject  workOrderInformation , Case existingCase) //US2888150
    {
        if(workOrderInformation != null)
        {         
            boolean isCaseUpdate = false;
            if(existingCase != null)
            {
            
                //US220660 - This field is used to send the case number back to workshops if it failed to send it on an insert.
                if(workOrderInformation.mainDataIncidentNumberCall == null || workOrderInformation.mainDataIncidentNumberCall == '')
                {
                    existingCase.Send_Case_Number_TNT_Update__c = true;
                    isCaseUpdate = true;
                }
                if(workOrderInformation.mainDataIncidentNumberWorkshop != null && workOrderInformation.mainDataIncidentNumberWorkshop != ''&& 
                   existingCase.External_Work_Order_Number__c != workOrderInformation.mainDataIncidentNumberWorkshop)
                {
                    
                    
                        existingCase.External_Work_Order_Number__c = workOrderInformation.mainDataIncidentNumberWorkshop;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.repairDataTypeOfOrder !=null && workOrderInformation.repairDataTypeOfOrder != ''&& 
                   existingCase.Work_Order_Warranty__c != workOrderInformation.repairDataTypeOfOrder)
                {
                    
                    
                        existingCase.Work_Order_Warranty__c = workOrderInformation.repairDataTypeOfOrder;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.repairDataHandlingType != null && workOrderInformation.repairDataHandlingType != '' &&
                   existingCase.Service_Scenario__c != workOrderInformation.repairDataHandlingType)
                {
                    
                    
                        existingCase.Service_Scenario__c = workOrderInformation.repairDataHandlingType;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.repairDataRepairPreferredAppointmentDate != null && workOrderInformation.repairDataRepairPreferredAppointmentDate != ''&&
                  existingCase.Appointment_Date__c != date.Parse(workOrderInformation.repairDataRepairPreferredAppointmentDate))
                {
                   
                        existingCase.Appointment_Date__c = date.Parse(workOrderInformation.repairDataRepairPreferredAppointmentDate);
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.repairDataRepairPreferredAppointmentInfo != null && workOrderInformation.repairDataRepairPreferredAppointmentInfo != ''&&
                  existingCase.Appointment_Time__c != workOrderInformation.repairDataRepairPreferredAppointmentInfo)
                {
                    
                    
                        existingCase.Appointment_Time__c = workOrderInformation.repairDataRepairPreferredAppointmentInfo;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.repairDataErrorDescription !=null && workOrderInformation.repairDataErrorDescription != '' &&
                  existingCase.Error_Description__c != workOrderInformation.repairDataErrorDescription)
                {
                    
                        existingCase.Error_Description__c = workOrderInformation.repairDataErrorDescription;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.repairDataErrorConditionCode !=null && workOrderInformation.repairDataErrorConditionCode!='' && 
                  existingCase.Condition_Code__c!=workOrderInformation.repairDataErrorConditionCode)
                {
                    
                    
                        existingCase.Condition_Code__c = workOrderInformation.repairDataErrorConditionCode;
                        isCaseUpdate = true;

                }
             
                if(workOrderInformation.repairDataErrorSymptomCode !=null && workOrderInformation.repairDataErrorSymptomCode != ''&& 
                  existingCase.Symptom_Code__c != workOrderInformation.repairDataErrorSymptomCode)
                {
                   
                    
                        existingCase.Symptom_Code__c = workOrderInformation.repairDataErrorSymptomCode;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.repairDataErrorRepairCode !=null && workOrderInformation.repairDataErrorRepairCode != '' &&
                  existingCase.WO_Repair_Code__c != workOrderInformation.repairDataErrorRepairCode)
                {
                    
                    
                        existingCase.Wo_Repair_Code__c = workOrderInformation.repairDataErrorRepairCode;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.returnLogDataTransportDataForwarderData != null && workOrderInformation.returnLogDataTransportDataForwarderData != '' &&
                  existingCase.Forwarder_Data__c != workOrderInformation.returnLogDataTransportDataForwarderData)
                {
                    
                    
                        existingCase.Forwarder_Data__c = workOrderInformation.returnLogDataTransportDataForwarderData;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.returnLogDataTransportDataUniqueOrderID != null && workOrderInformation.returnLogDataTransportDataUniqueOrderID != ''&&
                  existingCase.Tracking_Number__c != workOrderInformation.returnLogDataTransportDataUniqueOrderID)
                {
                   
                    
                        existingCase.Tracking_Number__c = workOrderInformation.returnLogDataTransportDataUniqueOrderID;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.statusDataDescription != null && workOrderInformation.statusDataDescription != ''&&
                  existingCase.Work_Order_Status__c != workOrderInformation.statusDataDescription)
                {
                    
                    
                        existingCase.Work_Order_Status__c = workOrderInformation.statusDataDescription;
                        isCaseUpdate = true;
                    
                }
             
          
             
                if(workOrderInformation.statusDataCommentExternal != null && workOrderInformation.statusDataCommentExternal != '' &&
                  existingCase.External_Comments__c != workOrderInformation.statusDataCommentExternal)
                {
                    
                    
                        existingCase.External_Comments__c = workOrderInformation.statusDataCommentExternal;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.statusDataCommentInternal != null && workOrderInformation.statusDataCommentInternal != '' &&
                  existingCase.Internal_Comments__c != workOrderInformation.statusDataCommentInternal)
                {
                   
                   
                        existingCase.Internal_Comments__c = workOrderInformation.statusDataCommentInternal;
                        isCaseUpdate = true;
                    
                }
             
                if(workOrderInformation.StatusDataConsumerStateDescription != null && workOrderInformation.StatusDataConsumerStateDescription != '' &&
                  existingCase.Work_Order_Status_Consumer__c != workOrderInformation.StatusDataConsumerStateDescription)
                {
                   
                   
                        existingCase.Work_Order_Status_Consumer__c = workOrderInformation.StatusDataConsumerStateDescription;
                        isCaseUpdate = true;
                    
                }
                
                if(workOrderInformation.repairDataOriginCreationDate != null && workOrderInformation.repairDataOriginCreationDate != '' && 
                  existingCase.Work_Order_Creation_Date__c != dateTime.valueofGMT(workOrderInformation.repairDataOriginCreationDate))
                {
                    
                    
                        existingCase.Work_Order_Creation_Date__c = dateTime.valueofGMT(workOrderInformation.repairDataOriginCreationDate);
                        isCaseUpdate = true;
                    
                }
                
                if(workOrderInformation.attachmentDataURL != null && workOrderInformation.attachmentDataURL!= '') 
                {
                   existingCase.View_Order__c ='<a href="'+workOrderInformation.attachmentDataURL+'">Click Here</a>';
                   isCaseUpdate = true;
                }
                else if(existingCase.Workshop__r.Website != null && existingCase.Workshop__r.Website != '')
                {
                    existingCase.View_Order__c = '<a href="'+existingCase.Workshop__r.Website+''+workOrderInformation.mainDataIncidentNumberWorkshop+'">Click Here</a>';
                    isCaseUpdate = true;
                }
                else
                {
                    if(existingCase.View_Order__c != null && existingCase.View_Order__c != '')
                    {

                        existingCase.View_Order__c = '';
                        isCaseUpdate = true;
                    }
                }
                
                if(workOrderInformation.billingDataValue != null && workOrderInformation.billingDataValue != '' && 
                  existingCase.Consumer_Contribution_Amount__c != integer.valueOf(workOrderInformation.billingDataValue))
                {
                    
                    
                        existingCase.Consumer_Contribution_Amount__c = integer.valueOf(workOrderInformation.billingDataValue);
                        isCaseUpdate = true;
                    
                }
                

                
                if(workOrderInformation.costDataTotalAmount != null && workOrderInformation.costDataTotalAmount != '' &&
                  existingCase.Refund_Amount__c != integer.valueOf(workOrderInformation.costDataTotalAmount))
                {
                    
                    
                        existingCase.Refund_Amount__c = integer.valueOf(workOrderInformation.costDataTotalAmount);
                        isCaseUpdate = true;
                    
                }
                
                if(workOrderInformation.costDataCurrency != null && workOrderInformation.costDataCurrency != '' &&
                  existingCase.Currency_Code__c != workOrderInformation.costDataCurrency)
                {
                    
                    
                        existingCase.Currency_Code__c = workOrderInformation.costDataCurrency;
                        isCaseUpdate = true;
                    
                }
                //US152969 - Sequencing of messages in salesforce
                if(workOrderInformation.statusDataTimeStamp != null && workOrderInformation.statusDataTimeStamp != '' &&
                  existingCase.WO_Last_Update_Date__c != DateTime.valueofGMT(workOrderInformation.statusDataTimeStamp))
                {
                    
                    
                        existingCase.WO_Last_Update_Date__c = DateTime.valueofGMT(workOrderInformation.statusDataTimeStamp);
                        isCaseUpdate = true;
                    
                }
                if(workOrderInformation.ownerAddressDataCustomerGroup == 'D')
                {
                    B2C_UpdateWorkOrderInfo.updateExistingAccount(null,existingCase,workOrderInformation, false);
                }
                else
                {
                    B2C_UpdateWorkOrderInfo.updateExistingAccount(null,existingCase,workOrderInformation, true);
                }
                if(existingCase.AssetId!= null)
                {
                    B2C_UpdateWorkOrderInfo.updateAsset(workOrderInformation,null,existingCase);
                }
                
                
                if(existingCase != null && isCaseUpdate == true)
                {
                    //getting the product code of asset on the case
                    //existingProductCode = existingCase.asset.product2.name; 
                    existingCase = B2C_CaseDAO.UpdateCase(workOrderInformation,existingCase);
                }
            }
        }
    }
}