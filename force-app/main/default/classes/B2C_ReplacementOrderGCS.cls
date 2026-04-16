/*****
ClassName: B2C_ReplacementOrderGCS
Description: This class is written to receive requests related to Replacement Order from GCS.
Author: Jairaj Jadhav
Last Modified: 25th June 2015
*****/
public class B2C_ReplacementOrderGCS
{
    /*****
    Method Name: gcsReplacementOrder
    Description: This method searches the existing case in salesforce on the basis of caseNumber and fill the data in
    Replacement Order section on case.
    Author: Jairaj Jadhav
    Last Modified: 25th June 2015
    *****/
    public static void gcsReplacementOrder(B2C_WorkOrderClass.WorkOrderWrapperObject gcsROInformation)
    {
        Case existingROCase;
        Product2 exchangeProduct;
        boolean isCaseUpdate = false;
        If(gcsROInformation.mainDataIncidentNumberCall != null && gcsROInformation.mainDataIncidentNumberCall != '')
        {
            existingROCase = B2C_CaseDAO.getWorkOrderexistingCaseInfo(gcsROInformation.mainDataIncidentNumberCall);
        }
        /*else if (gcsROInformation.mainDataIncidentNumberWorkshop != null && gcsROInformation.mainDataIncidentNumberWorkshop != '')
        {
            existingROCase = B2C_CaseDAO.getWOCaseByExtWONo(gcsROInformation.mainDataIncidentNumberWorkshop);
        }*/
        
        if(existingROCase != null)
        {
            if(existingROCase.Work_Order_Status_Consumer__c == 'Order closed')
            {
                //Sending 461 back to GCS.
                Set<Id> CaseIDGCS = new Set<Id>();
                CaseIDGCS.add(existingROCase.id);
                Map<id,Boolean> insertoperationGCS = new Map<id,Boolean>();
                insertoperationGCS.put(existingROCase.id,false);
                B2C_WorkorderInvokeServiceGCS.sendGCSRequest(CaseIDGCS,insertoperationGCS);
            }
            else
            {
                if(gcsROInformation.productDataProductTypeNumberSWAP != null && gcsROInformation.productDataProductTypeNumberSWAP != '' && gcsROInformation.mainDataManufacturerCountryID != null && gcsROInformation.mainDataManufacturerCountryID != '')
                {
                    if(existingROCase.Exchange_By_Model__c != null && gcsROInformation.productDataProductTypeNumberSWAP == existingROCase.Exchange_By_Model__r.name && gcsROInformation.mainDataManufacturerCountryID == existingROCase.Exchange_By_Model__r.Product_Country__c)
                    {
                    }
                    else
                    {
                        exchangeProduct = B2C_Product2DAO.getWOProd(gcsROInformation.productDataProductTypeNumberSWAP, gcsROInformation.mainDataManufacturerCountryID,gcsROInformation.OwnerAddressDataLanguage);
                        if(exchangeProduct != null && (existingROCase.Exchange_By_Model__c != exchangeProduct.id))
                        {
                            existingROCase.Exchange_By_Model__c = exchangeProduct.id;
                            isCaseUpdate = true;
                        }
                        else
                        {
                            if(existingROCase.Internal_Comments__c != null && existingROCase.Internal_Comments__c != '')
                            {
                                if(!existingROCase.Internal_Comments__c.contains('Exchange Product not found: ' + gcsROInformation.productDataProductTypeNumberSWAP))
                                {
                                    isCaseUpdate = true;
                                    existingROCase.Internal_Comments__c = existingROCase.Internal_Comments__c + '\r\n Exchange Product not found: ' + gcsROInformation.productDataProductTypeNumberSWAP;
                                }
                            }
                            else
                            {
                                isCaseUpdate = true;
                                existingROCase.Internal_Comments__c = 'Exchange Product not found: ' + gcsROInformation.productDataProductTypeNumberSWAP;
                            }
                        }
                    }
                }
                
                if(gcsROInformation.repairDataTypeOfOrder !=null && gcsROInformation.repairDataTypeOfOrder != '')
                {
                    if(existingROCase.Work_Order_Warranty__c != gcsROInformation.repairDataTypeOfOrder)
                    {
                        existingROCase.Work_Order_Warranty__c = gcsROInformation.repairDataTypeOfOrder;
                        isCaseUpdate = true;
                    }
                }
                //mapping Claim ID for GCS unique identification
                if(gcsROInformation.mainDataIncidentNumberWorkshop != null && gcsROInformation.mainDataIncidentNumberWorkshop != '')
                {
                    if(existingROCase.Claim_ID__c != gcsROInformation.mainDataIncidentNumberWorkshop)
                    {
                        existingROCase.Claim_ID__c = gcsROInformation.mainDataIncidentNumberWorkshop;
                        isCaseUpdate = true;
                    }
                }
                
                if(gcsROInformation.statusDataDescription != null && gcsROInformation.statusDataDescription != '')
                {
                    if(existingROCase.Work_Order_Status__c != gcsROInformation.statusDataDescription)
                    {
                        existingROCase.Work_Order_Status__c = gcsROInformation.statusDataDescription;
                        isCaseUpdate = true;
                    }
                    if(existingROCase.Standard_Exchange__c == 'Y' && gcsROInformation.statusDataDescription.contains('431') && exchangeProduct != null)
                    {
                        //Automatic
                        //existingROCase.Work_Order_Status__c = 'XX2 – Replacement order sent (Automatic)';
                        existingROCase.Replacement_Order_Status__c = '111 - Order Sent to Supplier';
                    }
                    else if(gcsROInformation.statusDataDescription.contains('431'))
                    {
                        //Manual
                        existingROCase.Replacement_Order_Status__c = '000 - Order Created';
                        isCaseUpdate = true;
                    }
                }
                
                if(gcsROInformation.mainDataSystemResultInfo != null && gcsROInformation.mainDataSystemResultInfo != '')
                {
                    if(existingROCase.RO_Sales_Info__c != gcsROInformation.mainDataSystemResultInfo)
                    {
                        existingROCase.RO_Sales_Info__c = gcsROInformation.mainDataSystemResultInfo;
                        isCaseUpdate = true;
                    }
                }
                
                /*if(gcsROInformation.ownerAddressDataIdentificationNumber != null && gcsROInformation.ownerAddressDataIdentificationNumber != '')
                {
                    if(existingROCase.RO_Sold_To__c != gcsROInformation.ownerAddressDataIdentificationNumber)
                    {
                        existingROCase.RO_Sold_To__c = gcsROInformation.ownerAddressDataIdentificationNumber;
                        isCaseUpdate = true;
                    }
                }*/
				//Bug-2659324:Abhinaba Poddar:01-June-2023:Commented above code and added below code to fix this issue:START
				if(gcsROInformation.billingAddressDataIdentificationNumber != null && gcsROInformation.billingAddressDataIdentificationNumber != '')
                {
					if(existingROCase.RO_Sold_To__c != gcsROInformation.billingAddressDataIdentificationNumber)
                    {
                        existingROCase.RO_Sold_To__c = gcsROInformation.billingAddressDataIdentificationNumber;
                        isCaseUpdate = true;
                    }
                }
				//Bug-2659324:Abhinaba Poddar:01-June-2023:Commented above code and added below code to fix this issue:END                
                if(gcsROInformation.recipientLogAddressDataIdentificationNumber != null && gcsROInformation.recipientLogAddressDataIdentificationNumber != '')
                {
                    if(existingROCase.RO_Ship_To__c != gcsROInformation.recipientLogAddressDataIdentificationNumber)
                    {
                        existingROCase.RO_Ship_To__c = gcsROInformation.recipientLogAddressDataIdentificationNumber;
                        isCaseUpdate = true;
                    }
                }
                
                if (isCaseUpdate == true)
                {
                    existingROCase = B2C_CaseDAO.UpdateCase(gcsROInformation,existingROCase);
                }
            }
        }
    }
}