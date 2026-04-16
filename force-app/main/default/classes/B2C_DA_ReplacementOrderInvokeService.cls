/*===================================================================================
* Class :          	B2C_DA_ReplacementOrderInvokeService 
* Author :          Anustup Biswal 
* Version :         1.0
* Description :     Call out to DellBoomi for DA specific replacement orders
* Created Date :    08-October-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
public class B2C_DA_ReplacementOrderInvokeService
{
    public static String jsonData;
    
    public static void DAcaseCalloutMethod(id caseid){
        Set<id> caseIDSet = new Set<id>(); 
        List<Case> listofCaseupdate = new List<Case>();
        caseIDSet.add(caseid);
        if(caseIDSet != null)
        {
            List<Case> caseObjList = B2C_CaseDAO.getWorkOrderCase(caseIDSet);
            Map<String,B2C_CountrySettings__c> countryCurrMap = new Map<String,B2C_CountrySettings__c>();
            countryCurrMap = B2C_CountrySettings__c.getAll();
            if(caseObjList != null)
            {		
                JSONGenerator jsonGen = JSON.createGenerator(true);
                jsonGen.writeStartObject();
                jsonGen.writeFieldName('createRepOrdersInfo');
                jsonGen.writeStartObject();
                jsonGen.writeFieldName('ReplacementOrdersInfo');
                jsonGen.writeStartObject();
                for(Case newcase: caseObjList)
                {
                    try
                    {
                        String orderInterface;
                        if(countryCurrMap.get(newCase.Country__c) != null)
                        {
                            orderInterface = countryCurrMap.get(newCase.Country__c).Order_Interface__c;
                        }
                        /***
						Setting the Work Order Information for Case.
						***/
                        jsonGen.writeStringField('mainDataVersionNumber','15');
                        jsonGen.writeStringField('mainDataManufacturerName','PHILIPS');
                        jsonGen.writeStringField('mainDataBatchDocumenttype','PAR');
                        if(newCase.Country__c != null && newCase.Country__c != '')
                        {
                            jsonGen.writeStringField('mainDataManufacturerCountryID',newCase.Country__c);
                        }
                        jsonGen.writeStringField('mainDataIncidentNumberCall',newCase.CaseNumber);
                        if(newCase.Replacement_Order_Number__c  != null && newCase.Replacement_Order_Number__c  != '')
                        {
                            jsonGen.writeStringField('mainDataIncidentNumberManufacturer',newCase.Replacement_Order_Number__c );
                        }
                        if(newCase.RO_Sales_Info__c != null && newCase.RO_Sales_Info__c != '')
                        {
                            jsonGen.writeStringField('mainDataSystemResultInfo',newCase.RO_Sales_Info__c);
                        }
                        if(newCase.Exchange_By_Model__r.name != null && newCase.Exchange_By_Model__r.name != '')
                        {
                            jsonGen.writeStringField('productDataProductTypeNumber',newCase.Exchange_By_Model__r.name);
                        }
                        //---------------------------------------
                        if(countryCurrMap.get(newCase.Country__c) != null)
                        {
                            if((newCase.Work_Order_Warranty__c == 'In Warranty' || newCase.Work_Order_Warranty__c == 'Extended Warranty' || newCase.Work_Order_Warranty__c == 'Leniancy'))
                            {
                                if(countryCurrMap.get(newCase.Country__c).InWarranty_OrderType__c != null)
                                {
                                    jsonGen.writeStringField('repairDataTypeOfOrder',countryCurrMap.get(newCase.Country__c).InWarranty_OrderType__c);
                                }
                                if(countryCurrMap.get(newCase.Country__c).Conditions_InWarranty__c != null)
                                {
                                    jsonGen.writeStringField('productDataWarrantyCardSerie',countryCurrMap.get(newCase.Country__c).Conditions_InWarranty__c);
                                }
                                if(countryCurrMap.get(newCase.Country__c).InWarranty_StorageLocation__c != null)
                                {
                                    jsonGen.writeStringField('partDataReturnDestination',countryCurrMap.get(newCase.Country__c).InWarranty_StorageLocation__c);
                                }
                                if(countryCurrMap.get(newCase.Country__c).Conditions_InWarranty__c != null)
                                {
                                    jsonGen.writeStringField('claimDataSupplierClaimIDNumber',countryCurrMap.get(newCase.Country__c).Conditions_InWarranty__c);
                                }
                                if(orderInterface == 'SAP PIL' && countryCurrMap.get(newCase.Country__c).InWarranty_OTC_Number__c != null && countryCurrMap.get(newCase.Country__c).InWarranty_OTC_Number__c != '' )
                                {
                                    if(newCase.Ship_To_Consumer__c == true) {
                                        jsonGen.writeStringField('ownerAddressDataIdentificationNumber',countryCurrMap.get(newCase.Country__c).InWarranty_OTC_Number__c);
                                        jsonGen.writeStringField('recipientLogAddressDataIdentificationNumber',countryCurrMap.get(newCase.Country__c).InWarranty_OTC_Number__c); 
                                    }
                                    else{
                                        jsonGen.writeStringField('ownerAddressDataIdentificationNumber',newCase.RO_Sold_To__c);
                                        jsonGen.writeStringField('billingAddressDataIdentificationNumber',newCase.RO_Sold_To__c);	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                                        jsonGen.writeStringField('recipientLogAddressDataIdentificationNumber',newCase.RO_Ship_To__c);
                                    }
                                }   
                            }
                            else if(newCase.Work_Order_Warranty__c == 'Out of Warranty')
                            {
                                if(countryCurrMap.get(newCase.Country__c).OutOfWarranty_orderType__c != null)
                                {
                                    jsonGen.writeStringField('repairDataTypeOfOrder',countryCurrMap.get(newCase.Country__c).OutOfWarranty_orderType__c);
                                }
                                if(countryCurrMap.get(newCase.Country__c).Conditions_OutOfWarranty__c != null)
                                {
                                    jsonGen.writeStringField('productDataWarrantyCardSerie',countryCurrMap.get(newCase.Country__c).Conditions_OutOfWarranty__c);
                                }
                                if(countryCurrMap.get(newCase.Country__c).OutOfWarranty_StorageLocation__c != null) 
                                {
                                    jsonGen.writeStringField('partDataReturnDestination',countryCurrMap.get(newCase.Country__c).OutOfWarranty_StorageLocation__c);
                                }
                                if(countryCurrMap.get(newCase.Country__c).Conditions_OutOfWarranty__c != null)
                                {
                                    jsonGen.writeStringField('claimDataSupplierClaimIDNumber',countryCurrMap.get(newCase.Country__c).Conditions_OutOfWarranty__c);
                                }
                                if(orderInterface == 'SAP PIL' && countryCurrMap.get(newCase.Country__c).OutOfWarranty_OTC_Number__c != null && countryCurrMap.get(newCase.Country__c).OutOfWarranty_OTC_Number__c != '')
                                {
                                    if(newCase.Ship_To_Consumer__c == true) {
                                        jsonGen.writeStringField('ownerAddressDataIdentificationNumber',countryCurrMap.get(newCase.Country__c).OutOfWarranty_OTC_Number__c);
                                        jsonGen.writeStringField('recipientLogAddressDataIdentificationNumber',countryCurrMap.get(newCase.Country__c).OutOfWarranty_OTC_Number__c);
                                    }
                                    else{
                                        jsonGen.writeStringField('ownerAddressDataIdentificationNumber',newCase.RO_Sold_To__c);
                                        jsonGen.writeStringField('billingAddressDataIdentificationNumber',newCase.RO_Sold_To__c);	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                                        jsonGen.writeStringField('recipientLogAddressDataIdentificationNumber',newCase.RO_Ship_To__c);
                                    }
                                }  
                            }
                        }
                        if(newCase.Service_Scenario__c != null && newCase.Service_Scenario__c != '')
                        {
                            jsonGen.writeStringField('repairDataHandlingType',newCase.Service_Scenario__c);
                        }
                        if(newCase.Error_Description__c != null && newCase.Error_Description__c != '')
                        {
                            jsonGen.writeStringField('repairDataErrorDescription',newCase.Error_Description__c);
                        }
                        if(newCase.Ship_To_Consumer__c == false && newCase.RO_Sold_To__c != null && newCase.RO_Sold_To__c != '')
                        {
                            jsonGen.writeStringField('ownerAddressDataIdentificationNumber',newCase.RO_Sold_To__c);
                            jsonGen.writeStringField('billingAddressDataIdentificationNumber',newCase.RO_Sold_To__c);	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                        }
                        if(newCase.Ship_To_Consumer__c == false && newCase.RO_Ship_To__c != null && newCase.RO_Ship_To__c != '')
                        {
                            jsonGen.writeStringField('recipientLogAddressDataIdentificationNumber',newCase.RO_Ship_To__c);
                        }
                        if(newCase.Currency_Code__c != null && newCase.Currency_Code__c != '') 
                        {
                            jsonGen.writeStringField('costDataCurrency',newCase.Currency_Code__c);
                        }
                        if(newCase.Consumer_Contribution_Amount__c != null) 
                        {
                            jsonGen.writeStringField('costDataValue',String.valueOf(newCase.Consumer_Contribution_Amount__c));
                        }
                        /***
						Setting the Work Order Information for Account if Business Account is being used on case.
						***/
                        if(newCase.Account.RecordType.Name == 'Business Account')
                        {
                            jsonGen.writeStringField('repairDataHandlingCustomerGroup','D');
                            jsonGen.writeStringField('ownerAddressDataCustomerGroup','D');
                            if(newCase.Account.Name != null && newCase.Account.Name != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataName',newCase.Account.Name);
                                jsonGen.writeStringField('recipientLogAddressDataName',newCase.Account.Name);
                                jsonGen.writeStringField('billingAddressDataName',newCase.Account.Name);	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                            }
                            if(newCase.Account.BillingStreet != null && newCase.Account.BillingStreet != '' && newCase.Account.Billing_House_Number__c != null && newCase.Account.Billing_House_Number__c != '')
                            {
                                //House number and street needs to be sent separately
                                jsonGen.writeStringField('ownerAddressDataStreetNo',newCase.Account.Billing_House_Number__c);
                                jsonGen.writeStringField('ownerAddressDataStreet',newCase.Account.Billing_Street__c);
                            }
                            if(newCase.Account.BillingPostalCode != null && newCase.Account.BillingPostalCode != '') 
                            {
                                jsonGen.writeStringField('ownerAddressDataZipcode',newCase.Account.BillingPostalCode);
                            }
                            if(newCase.Account.BillingCity != null && newCase.Account.BillingCity != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataCity',newCase.Account.BillingCity);
                            }
                            if((newCase.Account.BillingStatecode != null && newCase.Account.BillingStatecode != '') &&
                               (newCase.Account.Billing_Township_Borough_Municipality__c != null && newCase.Account.Billing_Township_Borough_Municipality__c != ''))
                            {
                                jsonGen.writeStringField('ownerAddressDataState',newCase.Account.ShippingStatecode + '|' + newCase.Account.Shipping_Township_Borough_Municipality__c);
                            }
                            if(newCase.Account.BillingCountryCode != null && newCase.Account.BillingCountryCode != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataCountry',newCase.Account.BillingCountryCode);
                            }
                            if(newCase.Account.Phone != null && newCase.Account.Phone != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataContactPhone',newCase.Account.Phone);
                                jsonGen.writeStringField('recipientLogAddressDataContactPhone',newCase.Account.Phone);
                                jsonGen.writeStringField('billingAddressDataContactPhone',newCase.Account.Phone);	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                            }
                            if(newCase.Account.Other_Email__c != null && newCase.Account.Other_Email__c != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataContactEMail',newCase.Account.Other_Email__c);
                            }
                        }
                        /***
						Setting the Work Order Information for Account if Person Account is being used on case.
						***/
                        else if(newCase.Account.RecordType.Name == 'Person Account')
                        {
                            jsonGen.writeStringField('repairDataHandlingCustomerGroup','E');
                            jsonGen.writeStringField('ownerAddressDataCustomerGroup','E');
                            if(newCase.Account.Name != null && newCase.Account.Name != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataName',newCase.Account.Name);
                                jsonGen.writeStringField('recipientLogAddressDataName',newCase.Account.Name);
                                jsonGen.writeStringField('billingAddressDataName',newCase.Account.Name);	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                            }
                            if(newCase.Account.FirstName != null && newCase.Account.FirstName != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataFirstName',newCase.Account.FirstName);
                            }
                            if(newCase.Account.ShippingStreet != null && newCase.Account.ShippingStreet != '' && newCase.Account.Shipping_House_Number__c != null && newCase.Account.Shipping_House_Number__c != '' )
                            {
                                //House number and street needs to be sent separately
                                jsonGen.writeStringField('ownerAddressDataStreetNo',newCase.Account.Shipping_House_Number__c);
                                jsonGen.writeStringField('ownerAddressDataStreet',newCase.Account.Shipping_Street__c); 
                            }
                            if(newCase.Account.ShippingPostalCode != null && newCase.Account.ShippingPostalCode != '') 
                            {
                                jsonGen.writeStringField('ownerAddressDataZipcode',newCase.Account.ShippingPostalCode);
                            }
                            if(newCase.Account.ShippingCity != null && newCase.Account.ShippingCity != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataCity',newCase.Account.ShippingCity);
                            }
                            if((newCase.Account.ShippingStatecode != null && newCase.Account.ShippingStatecode != '') &&
                               (newCase.Account.Shipping_Township_Borough_Municipality__c != null && newCase.Account.Shipping_Township_Borough_Municipality__c != ''))
                            {
                                jsonGen.writeStringField('ownerAddressDataState',newCase.Account.ShippingStatecode + '|' + newCase.Account.Shipping_Township_Borough_Municipality__c);
                            }
                            if(newCase.Account.ShippingCountrycode != null && newCase.Account.ShippingCountrycode != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataCountry',newCase.Account.ShippingCountrycode);
                            }
                            if(newCase.Account.PersonHomePhone != null && newCase.Account.PersonHomePhone != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataContactPhone',newCase.Account.PersonHomePhone);
                                jsonGen.writeStringField('recipientLogAddressDataContactPhone',newCase.Account.PersonHomePhone);
                                jsonGen.writeStringField('billingAddressDataContactPhone',newCase.Account.PersonHomePhone);	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                            }
                            if(newCase.Account.Tax_Number__c != null && newCase.Account.Tax_Number__c != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataSocialFiscalnumber',newCase.Account.Tax_Number__c);
                            }
                            if(newCase.Account.PersonEmail != null && newCase.Account.PersonEmail != '')
                            {
                                jsonGen.writeStringField('ownerAddressDataContactEMail',newCase.Account.PersonEmail);
                            }
                        }						  
                    }
                    catch(Exception e)
                    {
                        System.debug('inside catch'+e.getMessage());
                        if(e.getMessage()!=null)
                        {
                            newCase.Replacement_Order_Status__c='I12 – General System Error';
                            listofCaseupdate.add(newcase);
                            jsonGen.writeStringField('StatusDataDescription','I12 – General System Error');
                            jsonGen.writeStringField('StatusDataState','I12');
                        }
                    }
                }//end of for loop 
                jsonGen.writeEndObject();
                jsonGen.writeEndObject();
                jsonGen.writeEndObject();
                String jsonData = jsonGen.getAsString();
                caseCalloutWithJSON(jsonData);
            }
        }
    }
		
	//Future method starts
	//@future(callout=true)
	public static void caseCalloutWithJSON(String jsonData)
	{
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setEndpoint('callout:B2C_DA_DellBoomi');
        request.setMethod('POST');
        request.setBody(jsonData);
        request.setTimeout(120000);//US 2585329: Technicle Debt Read time out 
        HttpResponse response = new HttpResponse();
		String status=null;
        String statusCode=null;
        if(!Test.isRunningTest()){
            response = http.send(request);
           	String rcvres=response.getBody();
            Map<String,Object> rawObj = (Map<String,Object>) JSON.deserializeUntyped(rcvres);
            Map<String,Object> responseObj = (Map<String,Object>)rawObj.get('createRepOrdersInfoResp');
            Map<String,Object> responseObj1 = (Map<String,Object>)responseObj.get('acknowledgement');
        }
	}
}