public without sharing class WC_PurchaseOrderUtilityClass {
    public static void purchaseorderMethod(String poId){
        
        List<WC_Purchase_Order__c> polst = [SELECT Id,Name, WC_AccountID__c, WC_Company_Code__c, WC_Document_Type__c, WC_Vendor_Number__c,WC_PO_Identification__c,
                                            wc_Purchase_Organization__r.Name, CurrencyIsoCode, WC_Reimbursement_Number__c,WC_Purchase_Group__c,
                                            WC_AccountID__r.WC_SAP_Identification__c,wc_Purchase_Organization__r.WC_Purchase_Organisation_Name__c
                                            FROM WC_Purchase_Order__c WHERE Id =: PoId ];
        
        List<WC_Purchase_Order_Line_Item__c> poitmlst = [SELECT id,Name,WC_Purchase_Order__r.Name, WC_Material_Identification__c,WC_OrderItemNumber__c,
                                                         WC_Purchase_Plant__c, WC_Quantity__c, WC_Net_Price__c, WC_Account_Assignment_Category__c, 
                                                         WC_Distribution__c, WC_Goods_Receipt__c, WC_Measure__c, WC_Invoice_Receipt__c 
                                                         FROM WC_Purchase_Order_Line_Item__c WHERE WC_Purchase_Order__c =: PoId and WC_Net_Price__c!=0];
        
        List<WC_Purchase_OrderItem_Account__c> oiacclst = [SELECT id,WC_Purchase_Order_Line_Item__r.Name, WC_Sequence_Number__c, WC_Amount__c, 
                                                           WC_General_Ledger_Account__c, WC_Business_Area__c, WC_Goods_Receipt_Country__c, 
                                                           WC_Purchase_Order_Line_Item__r.WC_OrderItemNumber__c,
                                                           WC_Main_Article_Group__c, WC_Functional_Area__c FROM WC_Purchase_OrderItem_Account__c
                                                           WHERE WC_Purchase_Order_Line_Item__r.WC_Purchase_Order__c =: PoId and WC_Amount__c!=0];
        
        WC_PurchaseOrderRequest poreq = new WC_PurchaseOrderRequest();
        for(WC_Purchase_Order__c po : polst){
            poreq.APIHeader.correlationId = po.id+' '+system.now();
            poreq.APIHeader.recordName = '';
            poreq.APIHeader.recordId = '';
            poreq.APIHeader.consumer = 'ITAAP';
            poreq.APIHeader.provider = 'SAP PO';
            poreq.APIHeader.consumerTimestamp = '2023-05-02T14:34:32.999T';
            poreq.APIHeader.testMode = 'Y';
            poreq.APIHeader.info1 = '';
            poreq.APIHeader.info2 = '';
            poreq.APIHeader.info3 = '';
            
            poreq.PurchaseOrder.PurchaseOrderHeader.PurchaseOrderNumber = po.WC_PO_Identification__c;
            poreq.PurchaseOrder.PurchaseOrderHeader.CompanyCode= po.WC_Company_Code__c;
            poreq.PurchaseOrder.PurchaseOrderHeader.DocumentType = po.WC_Document_Type__c;
            poreq.PurchaseOrder.PurchaseOrderHeader.Vendor = po.WC_AccountID__r.WC_SAP_Identification__c;
            poreq.PurchaseOrder.PurchaseOrderHeader.PurchaseOrganization = po.wc_Purchase_Organization__r.WC_Purchase_Organisation_Name__c;
            poreq.PurchaseOrder.PurchaseOrderHeader.PurchaseGroup = po.WC_Purchase_Group__c;
            poreq.PurchaseOrder.PurchaseOrderHeader.CurrencyCode = po.CurrencyIsoCode;
            poreq.PurchaseOrder.PurchaseOrderHeader.ReimbursementIdentification = po.WC_Reimbursement_Number__c;	
        }
        
        for(WC_Purchase_Order_Line_Item__c poitm : poitmlst){
            WC_PurchaseOrderRequest.PurchaseOrderItem item = new WC_PurchaseOrderRequest.PurchaseOrderItem();
            
            item.purchaseOrderItemNumber = poitm.WC_OrderItemNumber__c;
            item.materialIdentification = poitm.WC_Material_Identification__c;
            item.purchasePlant = poitm.WC_Purchase_Plant__c;
            item.quantity = poitm.WC_Quantity__c;
            item.netPrice = poitm.WC_Net_Price__c;
            item.accountAssignmentCategory = poitm.WC_Account_Assignment_Category__c;
            item.distribution = poitm.WC_Distribution__c;
            item.goodsReceipt = poitm.WC_Goods_Receipt__c;
            item.invoiceReceipt = poitm.WC_Invoice_Receipt__c;
            item.measure = poitm.WC_Measure__c;
            
            poreq.purchaseOrder.purchaseOrderItem.add(item);            
        }
        
        Integer i01 = 1;
        Integer i02 = 1;
        Integer i03 = 1;
        Integer i04 = 1;
        for(WC_Purchase_OrderItem_Account__c oiacc : oiacclst){
            WC_PurchaseOrderRequest.OrderItemAccountAssignment oi = new WC_PurchaseOrderRequest.OrderItemAccountAssignment();
            oi.BusinessArea = oiacc.WC_Business_Area__c;
            oi.PurchaseOrderItemNumber = oiacc.WC_Purchase_Order_Line_Item__r.WC_OrderItemNumber__c;
            if(oiacc.WC_Purchase_Order_Line_Item__r.WC_OrderItemNumber__c =='00010'){
                oi.SequenceNumber = i01;
                i01++;
            }else if(oiacc.WC_Purchase_Order_Line_Item__r.WC_OrderItemNumber__c =='00020'){
                oi.SequenceNumber = i02;
                i02++;
            }
            else if(oiacc.WC_Purchase_Order_Line_Item__r.WC_OrderItemNumber__c =='00030'){
                oi.SequenceNumber = i03;
                i03++;
            }
            else if(oiacc.WC_Purchase_Order_Line_Item__r.WC_OrderItemNumber__c =='00040'){
                oi.SequenceNumber = i04;
                i04++;
            }
            oi.Value = oiacc.WC_Amount__c;
            oi.GeneralLedgerAccount = oiacc.WC_General_Ledger_Account__c;
            oi.GoodsReceiptCountry = oiacc.WC_Goods_Receipt_Country__c;
            oi.MainArticleGroup = oiacc.WC_Main_Article_Group__c;
            oi.FunctonalArea = oiacc.WC_Functional_Area__c;
            oi.OrderLineSchedule = '1';
            oi.ItemNumber = oiacc.WC_Purchase_Order_Line_Item__r.WC_OrderItemNumber__c.right(2);
            
            poreq.purchaseOrder.OrderItemAccountAssignment.add(oi);            
        }
        system.debug(' ^^ '+poreq);
        String temppayload = JSON.serialize(poreq);
        String jsonPayload = temppayload.replace('CurrencyCode','Currency');
        System.debug('Generated JSON: ' + jsonPayload);
        
        WC_CalloutConfigurations__c poToken = WC_CalloutConfigurations__c.getInstance('PurchaseOrderToken');
        string accesstoken = WC_MSPCalloutClass.getAccessToken(poToken,'');
        system.debug('Brear token '+accesstoken);
        
        if(accesstoken != null && accesstoken != ''){
            WC_CalloutConfigurations__c poCreate = WC_CalloutConfigurations__c.getInstance('PurchaseOrderDigital');
            HttpResponse res = httpCalloutMethod(jsonPayload,'POST', poCreate.Base_URL__c+poCreate.End_Point_URL__c, poCreate.Header_Content__c, poid+' '+system.now(), accesstoken, poid);
            if(res.getStatusCode() == 200){
                system.debug('Successfully created');
            }
            else{
                system.debug('Error in PO callout');
            }
        }
    }
    
    public static HttpResponse httpCalloutMethod(String requestBody, String requestMethod, String endPointURL, String headerContent, String correlation_Id, String accessToken, string poid){
        Http http=new Http();
        HttpRequest req=new HttpRequest();
        HttpResponse res=new HttpResponse();
        req.setEndpoint(endPointURL);
        req.setMethod(requestMethod);
        req.setTimeout(120000);
        List<String> hdrs = headerContent.split(',');
        req.setHeader('Content-Type', hdrs[0]);
        req.setHeader('SOAPAction',hdrs[1]);
        req.setHeader('X-Correlation-ID',correlation_Id);
        req.setHeader('Authorization','Bearer '+accessToken+'');
        req.setBody(requestBody);
        system.debug(requestBody);
        res = http.send(req);
        system.debug(res.getBody());
        system.debug(res.getStatusCode());
        if(res.getStatusCode() !=null){
            String responseBody=res.getBody();  
            WC_APILogging_Utility.apilog(requestBody,responseBody,null,'',res.getStatusCode(),'PO-Create', poid); 
        }
        return res;
    }
}