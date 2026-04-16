/*****************************************************************************************************
 * Class : B2C_SubmitReplacement
 * Version		  :	 2.0
 * Description      :  This class handles the Submit Replacement Order on click functionality and sends the request to ESB/DellBoomi
 * 					   The update logic is added to handle the DA cases which will be sent to DellBoomi through REST.
 * Modified Date     :  13-Nov-2020
 * Author          : Anustup Biswal
 * User Story      : US:1009080
 * 
 ****************************************************************************************************/

global inherited sharing class B2C_SubmitReplacement {
public  static void updateReplacementOrderStatus(List<Case> caseList){
        for(Case cs:caseList){
            if(cs.Ship_To_Consumer__c){
                cs.Work_Order_Status__c = 'XX3 - Replacement Order closed';
            }else{
                cs.Work_Order_Status__c = '315 - Replacement set shipped';
            }
            
        }
    }
    
    @AuraEnabled
    webservice static void submitReplacementOrder(id caseid){
        try{
        case cs = new case(id = caseid);
        cs.Replacement_Order_Status__c = '111 - Order Sent to Supplier';
        cs.Work_Order_Status__c = 'R12 - Replacement order sent (Manual)';
        update cs;
        }
        Catch(DmlException e){
        System.debug('An error occurs :- '+ e.getMessage());
       }
    }
    
    @AuraEnabled
    public static void submitRefundOrder(id caseId){
        system.debug('*******'+caseId);
        case cs = new case(id = caseId);
       // cs.Replacement_Order_Status__c = '111 - Order Sent to Supplier';
        cs.Work_Order_Status__c = 'R57 - Refund - Product will be refunded, finalize repair/exchange';
        system.debug('**Caseis***'+cs);
           try{
        update cs;
        }catch(DmlException e)
        {
            system.debug('Exception in updae cs :- ' +e.getMessage());
        }
        
    }
    @AuraEnabled 
    public static List<Case> getFieldsval(Id caseId) {
        
        List<case> caselis = new List<Case>(); 
        //Added Business Type field in the query
        caselis = [select id,Business_Type__c,Refund_Amount__c,AccountId,Workshop__c,AssetId,Work_Order_Type__c,Replacement_Order_Status__c,
                     Exchange_By_Model__c,Replacement_Order_Number__c,Account.ShippingStreet,Account.BillingStreet,Account.PersonOtherStreet,
                   Account.ShippingPostalCode,Account.BillingPostalCode,Account.PersonOtherPostalCode,
                   Account.ShippingCity,Account.BillingCity,Account.PersonOtherCity,Account.Phone,
                   Account.PersonHomePhone,Account.Other_Email__c,Account.PersonEmail from case where id=: caseId];
        system.debug('***Case List***'+caselis);
         
        return caselis;
    }
    
    @future(callout = true)
    @AuraEnabled
    webService static void sendReplacementOrderRequest(id caseid)
    {
        
        Set<id> caseIDSet = new Set<id>();
        List<Case> listofCaseupdate = new List<Case>();
        //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
        B2C_MulesoftServices reqMs = new B2C_MulesoftServices();
        //code end
        List<B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject>();
        caseIDSet.add(caseid);
        if(caseIDSet != null)
        {
            List<Case> caseObjList = B2C_CaseDAO.getWorkOrderCase(caseIDSet);
            Map<String,B2C_CountrySettings__c> countryCurrMap = new Map<String,B2C_CountrySettings__c>();
            countryCurrMap = B2C_CountrySettings__c.getAll();
            system.debug('@@@countryCurrMap ' +countryCurrMap);
            if(caseObjList != null)
            {
                system.debug('@@@caseObjList ' +caseObjList);
                for(Case newcase: caseObjList)
                {
                    //Added logic for DA cases which will be executed via Rest API through DellBoomi
                    if(newcase.Business_Type__c == 'DA')
					{
						B2C_DA_ReplacementOrderInvokeService.DAcaseCalloutMethod(newcase.id);
						System.debug('Reached B2C_DA_ReplacementOrderInvokeService');
					}
                    else
                    {
                    /*START US254023-Blueheart SAP FIL/PIL Salesforce Build - DEV ONLY*/
                    String orderInterface;
                    if(countryCurrMap.get(newCase.Country__c) != null)
                    {
                        orderInterface = countryCurrMap.get(newCase.Country__c).Order_Interface__c;
                    }
                    B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject workOrderInfo = new B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject(); 
                    B2C_XC4SFDCRepOrderToSAPRepOrd.XC4_SFDC_SAPFIL_RepOrder_EXP_XC4_SFDC_SAPFIL_RepOrderHttpPort Req = new B2C_XC4SFDCRepOrderToSAPRepOrd.XC4_SFDC_SAPFIL_RepOrder_EXP_XC4_SFDC_SAPFIL_RepOrderHttpPort();
                    Boolean response;
                    // Setting the header attributes
                    
                    if(orderInterface == 'SAP PIL')
                    {
                        Req.endpoint_x = label.B2C_SAP_PIL_EndPoint_for_Replacement_Order;
                    }
                    /*END US254023-Blueheart SAP FIL/PIL Salesforce Build - DEV ONLY*/
                    Blob headerValue = Blob.valueOf('CC-Salesforce:wvgYOIJ02ED[/kS');
                    String authorizationHeader = 'Basic '+ EncodingUtil.base64Encode(headerValue);
                    Req.inputHttpHeaders_x = new Map<String,String>();
                    Req.inputHttpHeaders_x.put('Authorization',authorizationHeader);
                    if(newcase.Workshop__r.Claimer_Id__c != null && newcase.Workshop__r.Claimer_Id__c !='')
                        Req.inputHttpHeaders_x.put('claimerId', newcase.Workshop__r.Claimer_Id__c); 

                    /***
                    Setting the Work Order Information for Case.
                    ***/
                    workOrderInfo.mainDataVersionNumber = 15;
                    workOrderInfo.mainDataManufacturerName = 'PHILIPS';
                    workOrderInfo.mainDataBatchDocumenttype = 'PAR';
                    if(newCase.Country__c != null && newCase.Country__c != '')
                    {
                            workOrderInfo.mainDataManufacturerCountryID = newCase.Country__c;
                    }
                    workOrderInfo.mainDataIncidentNumberCall = newCase.CaseNumber;
                    
                    if(newCase.Replacement_Order_Number__c != null && newCase.Replacement_Order_Number__c != '')
                    {
                        workOrderInfo.mainDataIncidentNumberManufacturer = newCase.Replacement_Order_Number__c;
                    }
                    if(newCase.RO_Sales_Info__c != null && newCase.RO_Sales_Info__c != '')
                    {
                        workOrderInfo.mainDataSystemResultInfo = newCase.RO_Sales_Info__c;
                    }
                    if(newCase.Exchange_By_Model__r.name != null && newCase.Exchange_By_Model__r.name != '')
                    {
                        workOrderInfo.productDataProductTypeNumber = newCase.Exchange_By_Model__r.name;
                    }
                    System.debug('countryCurrMap.get(newCase.Country__c) is -->'+countryCurrMap.get(newCase.Country__c));
                    if(countryCurrMap.get(newCase.Country__c) != null)
                    {
                        if((newCase.Work_Order_Warranty__c == 'In Warranty' || newCase.Work_Order_Warranty__c == 'Extended Warranty' || newCase.Work_Order_Warranty__c == 'Leniancy'))
                        {
                            if(countryCurrMap.get(newCase.Country__c).InWarranty_OrderType__c != null && countryCurrMap.get(newCase.Country__c).InWarranty_OrderType__c != '')
                            {
                                workOrderInfo.repairDataTypeOfOrder = countryCurrMap.get(newCase.Country__c).InWarranty_OrderType__c;
                                system.debug('repairDataTypeOfOrder---'+workOrderInfo.repairDataTypeOfOrder);
                            }
                            
                            if(countryCurrMap.get(newCase.Country__c).Conditions_InWarranty__c != null && countryCurrMap.get(newCase.Country__c).Conditions_InWarranty__c != '')
                            {
                                workOrderInfo.productDataWarrantyCardSerie = countryCurrMap.get(newCase.Country__c).Conditions_InWarranty__c;
                            }
                            
                            if(countryCurrMap.get(newCase.Country__c).InWarranty_StorageLocation__c != null && countryCurrMap.get(newCase.Country__c).InWarranty_StorageLocation__c != '')
                            {
                                workOrderInfo.partDataReturnDestination = countryCurrMap.get(newCase.Country__c).InWarranty_StorageLocation__c;
                            }
                            
                            if(countryCurrMap.get(newCase.Country__c).Conditions_InWarranty__c != null && countryCurrMap.get(newCase.Country__c).Conditions_InWarranty__c != '')
                            {
                                workOrderInfo.claimDataSupplierClaimIDNumber = countryCurrMap.get(newCase.Country__c).Conditions_InWarranty__c;
                            }
                            /*START US254023-Blueheart SAP FIL/PIL Salesforce Build - DEV ONLY*/
                            if(orderInterface == 'SAP PIL' )
                            {
                                if(countryCurrMap.get(newCase.Country__c).InWarranty_OTC_Number__c != null && countryCurrMap.get(newCase.Country__c).InWarranty_OTC_Number__c != '' ){
                                    if(newCase.Ship_To_Consumer__c == true){
                                        workOrderInfo.ownerAddressDataIdentificationNumber = countryCurrMap.get(newCase.Country__c).InWarranty_OTC_Number__c;
                                        workOrderInfo.recipientLogAddressDataIdentificationNumber = countryCurrMap.get(newCase.Country__c).InWarranty_OTC_Number__c;
                                    }
                                    else{
                                        workOrderInfo.ownerAddressDataIdentificationNumber = newCase.RO_Sold_To__c;
                                        //workOrderInfo.ownerAddressDataIdentificationNumber = newCase.RO_Sold_To__c!=null ? newCase.RO_Sold_To__c.unescapeHtml4() : newCase.RO_Sold_To__c;
                                        workOrderInfo.billingAddressDataIdentificationNumber = newCase.RO_Sold_To__c;	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
										workOrderInfo.recipientLogAddressDataIdentificationNumber = newCase.RO_Ship_To__c;
                                    }
                                }
                            }/*END US254023-Blueheart SAP FIL/PIL Salesforce Build - DEV ONLY*/
                        System.debug('WorkOrderInfo is5 -->'+workOrderInfo);
                        }
                        else if(newCase.Work_Order_Warranty__c == 'Out of Warranty')
                        {
                            System.debug('newCase.Work_Order_Warranty__c -->'+newCase.Work_Order_Warranty__c);
                            if(countryCurrMap.get(newCase.Country__c).OutOfWarranty_orderType__c != null && countryCurrMap.get(newCase.Country__c).OutOfWarranty_orderType__c != '')
                                
                            {
                                System.debug('OutOfWarranty_orderType__c -->'+countryCurrMap.get(newCase.Country__c).OutOfWarranty_orderType__c);
                                workOrderInfo.repairDataTypeOfOrder = countryCurrMap.get(newCase.Country__c).OutOfWarranty_orderType__c;
                            }
                            if(countryCurrMap.get(newCase.Country__c).Conditions_OutOfWarranty__c != null && countryCurrMap.get(newCase.Country__c).Conditions_OutOfWarranty__c != '')
                            {
                                workOrderInfo.productDataWarrantyCardSerie = countryCurrMap.get(newCase.Country__c).Conditions_OutOfWarranty__c;
                            }
                            
                            if(countryCurrMap.get(newCase.Country__c).OutOfWarranty_StorageLocation__c != null && countryCurrMap.get(newCase.Country__c).OutOfWarranty_StorageLocation__c != '')
                            {
                                workOrderInfo.partDataReturnDestination = countryCurrMap.get(newCase.Country__c).OutOfWarranty_StorageLocation__c;
                            }
                            
                            if(countryCurrMap.get(newCase.Country__c).Conditions_OutOfWarranty__c != null && countryCurrMap.get(newCase.Country__c).Conditions_OutOfWarranty__c != '')
                            {
                                workOrderInfo.claimDataSupplierClaimIDNumber = countryCurrMap.get(newCase.Country__c).Conditions_OutOfWarranty__c;
                            }
                            /*START US254023-Blueheart SAP FIL/PIL Salesforce Build - DEV ONLY*/
                            if(orderInterface == 'SAP PIL' )
                            {
                                if(countryCurrMap.get(newCase.Country__c).OutOfWarranty_OTC_Number__c != null && countryCurrMap.get(newCase.Country__c).OutOfWarranty_OTC_Number__c != '' )
                                {
                                    if(newCase.Ship_To_Consumer__c == true){
                                        workOrderInfo.ownerAddressDataIdentificationNumber = countryCurrMap.get(newCase.Country__c).OutOfWarranty_OTC_Number__c;
                                        workOrderInfo.recipientLogAddressDataIdentificationNumber = countryCurrMap.get(newCase.Country__c).OutOfWarranty_OTC_Number__c;
                                    }
                                    else{
                                        workOrderInfo.ownerAddressDataIdentificationNumber = newCase.RO_Sold_To__c;
                                        //workOrderInfo.ownerAddressDataIdentificationNumber = newCase.RO_Sold_To__c!=null ? newCase.RO_Sold_To__c.unescapeHtml4() : newCase.RO_Sold_To__c;
                                        workOrderInfo.billingAddressDataIdentificationNumber = newCase.RO_Sold_To__c;	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
										workOrderInfo.recipientLogAddressDataIdentificationNumber = newCase.RO_Ship_To__c;
                                    }
                                }
                            }/*END US254023-Blueheart SAP FIL/PIL Salesforce Build - DEV ONLY*/
                        System.debug('WorkOrderInfo is4 -->'+workOrderInfo);
                        }
                    }
                                        
                    if(newCase.Service_Scenario__c!= null && newCase.Service_Scenario__c!= '')
                    {
                        workOrderInfo.repairDataHandlingType = newCase.Service_Scenario__c;
                    }
                    if(newCase.Error_Description__c != null && newCase.Error_Description__c != '')
                    {
                        workOrderInfo.repairDataErrorDescription = newCase.Error_Description__c;
                    }
                    
                    /*if(countryCurrMap.get(newCase.Country__c) != null)
                    {
                        if(countryCurrMap.get(newCase.Country__c).Order_Reason__c != null && countryCurrMap.get(newCase.Country__c).Order_Reason__c != '')
                        {
                            workOrderInfo.productDataWarrantyCardSerie = countryCurrMap.get(newCase.Country__c).Order_Reason__c;
                        }
                    }*/
                    if(newCase.Ship_To_Consumer__c == true)
                    {
                        workOrderInfo.ownerAddressDataIdentificationNumber = '0000000438';
                    }
                    else if(newCase.RO_Sold_To__c != null && newCase.RO_Sold_To__c != '')
                    {
                        workOrderInfo.ownerAddressDataIdentificationNumber = newCase.RO_Sold_To__c;
                        //workOrderInfo.ownerAddressDataIdentificationNumber = newCase.RO_Sold_To__c!=null ? newCase.RO_Sold_To__c.unescapeHtml4() : newCase.RO_Sold_To__c;
						workOrderInfo.billingAddressDataIdentificationNumber = newCase.RO_Sold_To__c;	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                    }
                    if(newCase.Ship_To_Consumer__c == true)
                    {
                        workOrderInfo.recipientLogAddressDataIdentificationNumber = '0000000438';
                    }
                    else if(newCase.RO_Ship_To__c != null && newCase.RO_Ship_To__c != '')
                    {
                        workOrderInfo.recipientLogAddressDataIdentificationNumber = newCase.RO_Ship_To__c;
                    }                 
                    if(newCase.Currency_Code__c != null && newCase.Currency_Code__c != '')
                    {
                        workOrderInfo.costDataCurrency = newCase.Currency_Code__c;
                    }
                    if(newCase.Consumer_Contribution_Amount__c != null)
                    {
                       // workOrderInfo.costDataValue = string.valueOf(newCase.Consumer_Contribution_Amount__c);
                       // BUg 2498232
                        // workOrderInfo.billingDataValue = string.valueOf(newCase.Consumer_Contribution_Amount__c);commented on 01-02-2021 for Bug 2506278
                         workOrderInfo.costDataTotalAmount = string.valueOf(newCase.Consumer_Contribution_Amount__c);// BUg 2506278
                    }
                    System.debug('WorkOrderInfo is3 -->'+workOrderInfo);
                    /***
                    Setting the Work Order Information for Account if Business Account is being used on case.
                    ***/
                    if(newCase.Account.RecordType.Name == 'Business Account')
                    {
                        workOrderInfo.repairDataHandlingCustomerGroup = 'D';
                        workOrderInfo.ownerAddressDataCustomerGroup = 'D';
                        if(newCase.Account.Name != null && newCase.Account.Name != '')
                        {
                            workOrderInfo.ownerAddressDataName = newCase.Account.Name;
                            workOrderInfo.recipientLogAddressDataName = newCase.Account.Name;
							workOrderInfo.billingAddressDataName = newCase.Account.Name;	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                        }
                        workOrderInfo.ownerAddressDataFirstName = '';
                        if(newCase.Account.BillingStreet != null && newCase.Account.BillingStreet != '')
                        {
                            //House number and street needs to be sent separately
                            workOrderInfo.ownerAddressDataStreetNo = newCase.Account.Billing_House_Number__c;
                            //workOrderInfo.ownerAddressDataStreet = newCase.Account.Billing_Street__c;
                            workOrderInfo.ownerAddressDataStreet = newCase.Account.BillingStreet;
                        }
                        if(newCase.Account.BillingPostalCode != null && newCase.Account.BillingPostalCode != '')
                        {
                            workOrderInfo.ownerAddressDataZipcode = newCase.Account.BillingPostalCode;
                        }
                        if(newCase.Account.BillingCity != null && newCase.Account.BillingCity != '')
                        {
                            workOrderInfo.ownerAddressDataCity = newCase.Account.BillingCity;
                        }
                        if((newCase.Account.BillingStatecode != null && newCase.Account.BillingStatecode != '') ||
                        (newCase.Account.Billing_Township_Borough_Municipality__c != null && newCase.Account.Billing_Township_Borough_Municipality__c != ''))
                        {
                            workOrderInfo.ownerAddressDataState = newCase.Account.BillingStatecode + '|' + newCase.Account.Billing_Township_Borough_Municipality__c;
                            system.debug('ownerAddressDataState---'+workOrderInfo.ownerAddressDataState);
                            system.debug('BillingStatecode---'+newCase.Account.BillingStatecode);
                        }
                        if(newCase.Account.BillingCountry != null && newCase.Account.BillingCountry != '')
                        {
                            workOrderInfo.ownerAddressDataCountry = newCase.Account.BillingCountryCode;
                        }
                  
                        if(newCase.Account.Phone != null && newCase.Account.Phone != '')
                        {
                            workOrderInfo.ownerAddressDataContactPhone = newCase.Account.Phone;
                            workOrderInfo.recipientLogAddressDataContactPhone = newCase.Account.Phone;
							workOrderInfo.billingAddressDataContactPhone = newCase.Account.Phone;	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                        }
                        if(newCase.Account.Other_Email__c != null && newCase.Account.Other_Email__c != '')
                        {
                            workOrderInfo.ownerAddressDataContactEMail = newCase.Account.Other_Email__c;
                        }
                        System.debug('WorkOrderInfo is2 -->'+workOrderInfo);
                    }
                    
                    /***
                    Setting the Work Order Information for Account if Person Account is being used on case.
                    ***/
                    else if(newCase.Account.RecordType.Name == 'Person Account')
                    {
                        workOrderInfo.repairDataHandlingCustomerGroup = 'E';
                        workOrderInfo.ownerAddressDataCustomerGroup = 'E';
                        if(newCase.Account.LastName != null && newCase.Account.LastName != '')
                        {
                            workOrderInfo.ownerAddressDataName = newCase.Account.LastName;
                            workOrderInfo.recipientLogAddressDataName = newCase.Account.Name;
							workOrderInfo.billingAddressDataName = newCase.Account.LastName;	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                        }
                        if(newCase.Account.FirstName != null && newCase.Account.FirstName != '')
                        {
                            workOrderInfo.ownerAddressDataFirstName = newCase.Account.FirstName;
                        }
                        if(newCase.Account.ShippingStreet != null && newCase.Account.ShippingStreet != '')
                        {
                             //Street and house number needs to be sent separately
                            workOrderInfo.ownerAddressDataStreet = newCase.Account.ShippingStreet;
                            workOrderInfo.ownerAddressDataStreetNo = newCase.Account.Shipping_House_Number__c;
                            //workOrderInfo.ownerAddressDataStreet = newCase.Account.Shipping_Street__c;
                        }
                        if(newCase.Account.ShippingPostalCode != null && newCase.Account.ShippingPostalCode != '')
                        {
                            workOrderInfo.ownerAddressDataZipcode = newCase.Account.ShippingPostalCode ;
                        }
                        if(newCase.Account.ShippingCity != null && newCase.Account.ShippingCity != '')
                        {
                            workOrderInfo.ownerAddressDataCity = newCase.Account.ShippingCity ;
                        }
                        if((newCase.Account.ShippingStatecode != null && newCase.Account.ShippingStatecode != '') ||
                        (newCase.Account.Shipping_Township_Borough_Municipality__c != null && newCase.Account.Shipping_Township_Borough_Municipality__c != ''))
                        {
                            workOrderInfo.ownerAddressDataState = newCase.Account.ShippingStatecode + '|' + newCase.Account.Shipping_Township_Borough_Municipality__c;
                            system.debug('inside---');
                        }
                        if(newCase.Account.ShippingCountrycode != null && newCase.Account.ShippingCountrycode != '')
                        {
                            workOrderInfo.ownerAddressDataCountry = newCase.Account.ShippingCountrycode;
                        }
                        if(newCase.Account.PersonHomePhone != null && newCase.Account.PersonHomePhone != '')
                        {
                            workOrderInfo.ownerAddressDataContactPhone = newCase.Account.PersonHomePhone;
                            workOrderInfo.recipientLogAddressDataContactPhone = newCase.Account.PersonHomePhone;
							workOrderInfo.billingAddressDataContactPhone = newCase.Account.PersonHomePhone;	//Bug-2659324:Abhinaba Poddar:01-June-2023:Added code to fix this issue
                        }
                        if(newCase.Account.Tax_Number__c != null && newCase.Account.Tax_Number__c != '')
                        {
                            workOrderInfo.ownerAddressDataSocialFiscalnumber = newCase.Account.Tax_Number__c;
                        }
                        if(newCase.Account.PersonEmail != null && newCase.Account.PersonEmail != '')
                        {
                            workOrderInfo.ownerAddressDataContactEMail = newCase.Account.PersonEmail;
                        }
                        System.debug('WorkOrderInfo is1 -->'+workOrderInfo);
                    }
                    
                    if (!Test.isRunningTest())
                    {
                        try
                        {
                           System.debug('WorkOrderInfo is -->'+workOrderInfo);
                           System.debug('req is -->'+req);
                           //response = req.createRepOrdersInfo(workOrderInfo);
                           response = reqMs.createRepOrdersInfo(workOrderInfo);  //User Story 1633505: PIL : Mulesoft : Upgrade to the new architecture DEV2
                                                     
                        }
                        Catch(Exception e)
                        {
                           newCase.Replacement_Order_Status__c='I12 – General System Error';
                           listofCaseupdate.add(newcase);
                           workOrderInfo.StatusDataDescription='I12 – General System Error';
                           workOrderInfo.StatusDataState='I12';
                           WorkOrderClassList.add(workOrderInfo);
                           B2C_WorkOrderInformationIterator.WorkOrderIteratorOutBoundSAP(WorkOrderClassList,e.getStackTraceString() +'..'+ String.valueOf(e));
                        }   
                    }
                    }
                }
                
                if(listofCaseupdate.size()>0)
                {
                  try{
                  Update listofCaseupdate;
                }
               Catch(DmlException e){
                    System.debug('An error occurs :- '+ e.getMessage());
                   }
                }
            }
        }
    }
}