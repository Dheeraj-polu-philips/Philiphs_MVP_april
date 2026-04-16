public without sharing class WC_ShipmentFedexCallout {
    public static string encodingScheme = 'UTF-8';
    public static String masterTrackingNumber;
    public static String encodedLabel;
    
    public class InputVariables{
        @InvocableVariable
        public Id recordId;
        @InvocableVariable
        public String nextaction;
        
    }
    
    @InvocableMethod(label = 'fedexShipmentCallOut')
    public static void fedexShipmentCallOut(List<InputVariables> inputVariables) {
        String recordId;
        string nextact;
        
        for (InputVariables input : inputVariables){
            recordId = input.recordId;
            nextact=input.nextaction;
        }
        generateFedexReq(recordId,nextact);
    }

    
    public static void generateFedexReq(string recordId, string nextact){
        
        string requestbody='';
        id symptomid;
        string productgrp;
        string retype='Warranty returns';
        String addres;
        String csno;
        String reason='';
        decimal wt;
        String wtval;
        List<string> resadd=new List<string>();
        String post;
        string recipad;
        string phone;
         List<string> recipadd=new List<string>();
        try{
            WC_ShipmentAPI_Fedex_Wrapper fedReqWrap = new WC_ShipmentAPI_Fedex_Wrapper();
            WC_ShipmentAPI_Fedex_Wrapper.RequestedShipment reqship=new WC_ShipmentAPI_Fedex_Wrapper.RequestedShipment();
            WC_ShipmentAPI_Fedex_Wrapper.Shipper shipper=new WC_ShipmentAPI_Fedex_Wrapper.Shipper();
            WC_ShipmentAPI_Fedex_Wrapper.Contact con=new WC_ShipmentAPI_Fedex_Wrapper.Contact();
            WC_ShipmentAPI_Fedex_Wrapper.Address add1=new WC_ShipmentAPI_Fedex_Wrapper.Address();
            WC_ShipmentAPI_Fedex_Wrapper.Recipients recip=new WC_ShipmentAPI_Fedex_Wrapper.Recipients();
            WC_ShipmentAPI_Fedex_Wrapper.Contact2 con2=new WC_ShipmentAPI_Fedex_Wrapper.Contact2();
            WC_ShipmentAPI_Fedex_Wrapper.Address2 add2=new WC_ShipmentAPI_Fedex_Wrapper.Address2();
            WC_ShipmentAPI_Fedex_Wrapper.ShippingChargesPayment shipchar=new WC_ShipmentAPI_Fedex_Wrapper.ShippingChargesPayment();
            WC_ShipmentAPI_Fedex_Wrapper.Payor pay=new WC_ShipmentAPI_Fedex_Wrapper.Payor();
            WC_ShipmentAPI_Fedex_Wrapper.ResponsibleParty resparty=new WC_ShipmentAPI_Fedex_Wrapper.ResponsibleParty();
            WC_ShipmentAPI_Fedex_Wrapper.AccountNumber accno=new WC_ShipmentAPI_Fedex_Wrapper.AccountNumber();
            WC_ShipmentAPI_Fedex_Wrapper.ShipmentSpecialServices sss=new WC_ShipmentAPI_Fedex_Wrapper.ShipmentSpecialServices();
            WC_ShipmentAPI_Fedex_Wrapper.ReturnShipmentDetail retship=new WC_ShipmentAPI_Fedex_Wrapper.ReturnShipmentDetail();
            WC_ShipmentAPI_Fedex_Wrapper.LabelSpecification label=new WC_ShipmentAPI_Fedex_Wrapper.LabelSpecification();
            WC_ShipmentAPI_Fedex_Wrapper.RequestedPackageLineItems reqpack=new WC_ShipmentAPI_Fedex_Wrapper.RequestedPackageLineItems();
            WC_ShipmentAPI_Fedex_Wrapper.Weight weight=new WC_ShipmentAPI_Fedex_Wrapper.Weight();
            WC_ShipmentAPI_Fedex_Wrapper.AccountNumber2 acc2=new WC_ShipmentAPI_Fedex_Wrapper.AccountNumber2();
            WC_ShipmentAPI_Fedex_Wrapper.Rma rma=new WC_ShipmentAPI_Fedex_Wrapper.Rma();
            WC_ShipmentAPI_Fedex_Wrapper.customsClearanceDetail ccd=new WC_ShipmentAPI_Fedex_Wrapper.customsClearanceDetail();
            WC_ShipmentAPI_Fedex_Wrapper.commercialInvoice ci=new WC_ShipmentAPI_Fedex_Wrapper.commercialInvoice();
            WC_ShipmentAPI_Fedex_Wrapper.customsOption co=new WC_ShipmentAPI_Fedex_Wrapper.customsOption();
            WC_ShipmentAPI_Fedex_Wrapper.commodities commod=new WC_ShipmentAPI_Fedex_Wrapper.commodities();
            WC_ShipmentAPI_Fedex_Wrapper.totalCustomsValue tcv=new WC_ShipmentAPI_Fedex_Wrapper.totalCustomsValue();
                        
            
            Wc_Claim__c c=[select id,WC_Q_R_Symptom_Coding_Id__c,WC_Product_Model__r.WC_Product_Group__r.Name,
                     WC_Unit_of_measure__c,WC_Weight__c,
                     WC_Claim_Country__c ,
                     WC_Dealer_Ship_To_Identification__r.WC_Home_Address__c, WC_Dealer_Ship_to_Address__c,
                     WC_Dealer_Ship_to_City__c, WC_Dealer_Ship_To_Zip_Code__c,WC_Dealer_Ship_To_Identification__r.WC_Home_Address__StateCode__s,
                     WC_Dealer_Ship_To_Identification__r.WC_Home_Address__CountryCode__s , CurrencyIsoCode,
                     WC_Dealer_Sold_To_Name__c, WC_Dealer_Sold_To_Identification__r.phone, 
                     WC_Product_Model__r.WC_Product_Group__r.WC_Description__c,WC_Shipment_Label_Tracking__c,WC_Shipment_Inbound_Carrier_Name__c,WC_Case__r.CaseNumber ,
                     WC_Dealer_Ship_To_Identification__r.WC_Country__c,WC_Your_Reference__c,WC_Product_Model__r.Name,WC_FCP_Plus_Price__c,
                     WC_Dealer_Sold_To_Identification__r.WC_Email__c,WC_Dealer_Sold_To_Identification__r.Name,WC_Exchange_by_Product__r.Name,
                     WC_Dealer_Ship_To_Identification__r.WC_Email__c,WC_Dealer_Ship_To_Identification__r.Name,WC_RIW_Tracking_URL__c
                     from Wc_Claim__c where id=:recordId];
            if (c<>null){
                symptomid=c.WC_Q_R_Symptom_Coding_Id__c;
                productgrp=c.WC_Product_Model__r.WC_Product_Group__r.Name;
                addres=c.WC_Dealer_Ship_to_Address__c;
                
            }
            
            
            if (addres.length()>35){
                resadd=breakLinebylength(addres,35);
                
            }
            else{
                resadd.add(addres);
            }
            
            post=string.valueof(c.WC_Dealer_Ship_To_Zip_Code__c).replaceAll('[^a-zA-Z0-9]','');
            if (post!=null && post.length()>10){
                post=post.substring(0,10);
            }
            else{
                post=post;
            }
                        
                if (c!=null){
                    csno= c.WC_Case__r.CaseNumber;
                }
                else{
                    csno=' ';
                }
      
                if (nextact=='Safety Escalation'){
                    retype='Safety Issue';
                }
                else{
                    
                    retype='Warranty returns'; 
                }
     
            WC_Shipment_FedEx__mdt fedex=[select id ,Account_owner__c,Category__c,City__c,Claim_Country__c,CompanyName__c,Country_Code__c,
                                          DropOff_PickupType__c,FedexaccountNumber__c,imageType__c,labelResponseOptions__c,labelStockType__c,
                                          Locale__c,PackagingType__c,PaymentType__c,PersonName__c,PhoneNumber__c,PostalCode__c,Product_Description__c,
                                          RecipientaccountNumber__c,returnType__c,Return_Type__c,serviceType__c,specialServiceTypes__c,StateOrProvinceCode__c,
                                          Street__c,shipmentPurpose__c,specialInstructions__c,type__c,quantityUnits__c
                                          from WC_Shipment_FedEx__mdt where Claim_Country__c=:c.WC_Claim_Country__c and Category__c=:productgrp
                                          and Return_Type__c=:retype ]; 
            
            fedReqWrap.labelResponseOptions=fedex.labelResponseOptions__c;
            acc2.Test=system.label.Test_Mode;
            acc2.value=fedex.FedexaccountNumber__c;//need to ask;
            
              add2.streetLines=new List<String>();
            recipad=fedex.Street__c;
            if (recipad.length()>35){
                recipadd=breakLinebylength(recipad,35);
                
            }
            else{
                recipadd.add(recipad);
            }
            
            add2.streetLines.addall(recipadd);
            add2.city=fedex.City__c;
            add2.countryCode=fedex.Country_Code__c;
            add2.postalCode=fedex.PostalCode__c;
            add2.stateOrProvinceCode=fedex.StateOrProvinceCode__c;
            
            
            
            con2.companyName=fedex.CompanyName__c;
            con2.personName=fedex.PersonName__c;
            con2.phoneNumber=fedex.PhoneNumber__c;
            
            recip.address=add2;
            recip.contact= con2;    
            
            label.imageType=fedex.imageType__c;
            label.labelStockType=fedex.labelStockType__c;
            
            accno.value=fedex.FedexaccountNumber__c;    
            resparty.accountNumber=accno;    
            pay.responsibleParty=  resparty;
            shipchar.paymentType=fedex.PaymentType__c;
            shipchar.payor= pay;    
            
            wtval=c.WC_Unit_of_measure__c;
            wt=c.WC_Weight__c; 
            if (wtval=='Lbs'){
                wtval='LB';
            }
            else if (wtval=='Kgs'){
                wtval='KG';
            }
            else{
                wtval=' ';
            }
            
            weight.units=wtval;
            weight.value=wt; 
            reqpack.Weight=weight;
            
            retship.returnType=fedex.returnType__c;
            sss.returnShipmentDetail=retship;
            sss.specialServiceTypes=new List<String>();
            sss.specialServiceTypes.add(fedex.specialServiceTypes__c);    
            reqship.blockInsightVisibility=false;
            reqship.serviceType=fedex.serviceType__c;//from mdt
            reqship.packagingType=fedex.PackagingType__c;//from mdt
            reqship.shipDatestamp=system.today();
            reqship.pickupType=fedex.DropOff_PickupType__c;
            reqship.requestedPackageLineItems=new List<WC_ShipmentAPI_Fedex_Wrapper.RequestedPackageLineItems>();
            reqship.requestedPackageLineItems.add(reqpack);
            reqship.recipients=new List<WC_ShipmentAPI_Fedex_Wrapper.Recipients>();
            reqship.recipients.add(recip);    
            if(c.WC_Dealer_Ship_to_City__c != null && c.WC_Dealer_Ship_to_City__c.length() > 35){
            add1.city=c.WC_Dealer_Ship_to_City__c.substring(0,35);
                
            }
            else{
               add1.city=c.WC_Dealer_Ship_to_City__c; 
            }
            
            add1.countryCode=c.WC_Dealer_Ship_To_Identification__r.WC_Home_Address__CountryCode__s;
            add1.postalCode=post;
            add1.stateOrProvinceCode=c.WC_Dealer_Ship_To_Identification__r.WC_Home_Address__StateCode__s;

            add1.streetLines=new List<String>();    
            add1.streetLines.addall(resadd);
            
            reason='CaseNumber : '+csno+' : '+
                'Product Description : '+c.WC_Product_Model__r.WC_Product_Group__r.WC_Description__c;
            
            if (reason!=null|| reason!=''){
                reason='CaseNumber : '+csno+' : '+
                    'Product Description : '+c.WC_Product_Model__r.WC_Product_Group__r.WC_Description__c;
                
            }
            else {
                reason=' ';
            }
            rma.reason=reason;
            
  			if(c.WC_Dealer_Sold_To_Name__c != null && c.WC_Dealer_Sold_To_Name__c.length() > 35){
                con.companyName=c.WC_Dealer_Sold_To_Name__c.substring(0, 35);
            }
            else{
                con.companyName=c.WC_Dealer_Sold_To_Name__c;
            }
            
            if(c.WC_Dealer_Sold_To_Name__c != null && c.WC_Dealer_Sold_To_Name__c.length() > 70){
                con.personName=c.WC_Dealer_Sold_To_Name__c.substring(0, 70); 
            }
            else{
                con.personName=c.WC_Dealer_Sold_To_Name__c; 

            }
            if(c.WC_Dealer_Sold_To_Identification__r.Phone != null){
                phone=string.valueof(c.WC_Dealer_Sold_To_Identification__r.Phone).replaceAll('[^a-zA-Z0-9]','');
            }
            else {
                phone='9999999999';
            }
           
            if (phone!=null && phone.length()>10){
                con.phoneNumber=phone.right(10);
            }
            else{
                con.phoneNumber=phone;
            }
            
            shipper.address=add1;
            shipper.contact=con;
            reqship.labelSpecification=label;
            reqship.shipmentSpecialServices=sss;
            reqship.shippingChargesPayment=shipchar;
            reqship.Shipper=shipper;
            
            if (add2.countryCode=='US' && add1.countryCode=='CA'){
                ci.shipmentPurpose=fedex.shipmentPurpose__c;
                ci.specialInstructions=fedex.specialInstructions__c;
                co.type=fedex.type__c; 
                commod.description=c.WC_Product_Model__r.WC_Product_Group__r.WC_Description__c;
                commod.countryOfManufacture='US';
                commod.quantityUnits=fedex.quantityUnits__c;
                commod.quantity='1';
                commod.weight=weight;
                tcv.amount=c.WC_FCP_Plus_Price__c;
                tcv.curr=c.CurrencyIsoCode;
                ccd.commercialInvoice=ci;
                ccd.commodities=new List<WC_ShipmentAPI_Fedex_Wrapper.commodities>();
                ccd.commodities.add(commod);
                ccd.customsOption=co;
                ccd.totalCustomsValue=tcv;
                reqship.customsClearanceDetail=ccd;
            }
            
            fedReqWrap.requestedShipment=reqship;
            fedReqWrap.accountNumber=acc2;
            
           
            
            requestbody=JSON.serialize(fedReqWrap,true);
            requestbody=requestBody.replace('curr', 'currency');
            
            String token = makeHttpCallout();
            if (token != null) {
                getFedResponse(token, requestbody,recordId); 
                
                if(masterTrackingNumber != null && encodedLabel != null){
                    System.debug('#shipmentIdentificationNumber==>' + masterTrackingNumber);
                    System.debug('#graphicImage==>' + encodedLabel);
                    WC_Utilities_ShipmentAPIResponse.createAttachment(encodedLabel,masterTrackingNumber,c);
                }
            }
        }
        catch(exception e){
            System.debug('Error updating records: ' + e.getMessage()+' '+ e.getLineNumber());
            WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_ShipmentFedexCallout',e,'Fedex',recordId,'Shipment');
            B2C_ErrorLoggerClass.ErrorLog log = new B2C_ErrorLoggerClass.ErrorLog();
            log.errorDescription = 'Error in SO: ' + e.getMessage();
            log.messageBody = e.getCause() + ' - Line Number : ' + e.getLineNumber() + ' - Stack Trace ' + e.getStackTraceString();
            B2C_ErrorLoggerClass.addErrorLog(log);
        }

    }
    
     public static String makeHttpCallout() {
         string token='';
           WC_CalloutConfigurations__c shipfd = WC_CalloutConfigurations__c.getInstance('ShipmentFedexToken');
            System.debug('## shipfd==> '+shipfd);
            String basedURLForToken = shipfd.Base_URL__c;
            String endPointForToken = shipfd.End_Point_URL__c;
            String endPointURLForToken = basedURLForToken + endPointForToken;         
            System.debug('## endPointURLForToken = ' + endPointURLForToken);
         
           HttpResponse resForToken = new HttpResponse();
         
            String clientId = shipfd.Client_Id__c;
            String clientsecret = shipfd.Client_Secret__c ;
            String scope = shipfd.Scope__c;
            String granttype = shipfd.Grant_Type__c;
            String requestBodyForToken =
                'client_Id=' + EncodingUtil.urlEncode(clientId, encodingScheme) +
                '&client_secret=' + EncodingUtil.urlEncode(clientsecret, encodingScheme) +
                '&scope=' + EncodingUtil.urlEncode(scope, encodingScheme) +
                '&grant_type=' + EncodingUtil.urlEncode(granttype, encodingScheme);
         system.debug('requestbody for tokn'+requestBodyForToken);
         
             resForToken = httpCalloutMethod(requestBodyForToken, 'GET', endPointURLForToken, 
                                            shipfd.Header_Content__c,'','');  
                     System.debug('## getStatusCode For Token = ' + resForToken.getStatusCode());
                     System.debug('## For Token = ' + resForToken);

         
         String responseBody = resForToken.getBody();
         if (resForToken.getStatusCode() == 200) {
             try {
                System.debug('## responseBody==>'+responseBody);
                 Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
                 System.debug('Parsed JSON Response: ' + responseMap);
                 
                 if (responseMap.containsKey('access_token')) {
                     token = (String) responseMap.get('access_token');
                 } else {
                     System.debug('Error: access_token not found in the response');
                 }
                 
             } catch (Exception ex) {
                 System.debug('## Exception = ' + ex.getMessage());
                 B2C_ErrorLoggerClass.ErrorLog log = new B2C_ErrorLoggerClass.ErrorLog();
                 log.errorDescription = 'Error in WC_TrackAndTrace.makeHttpCallout' + ex.getMessage();
                 log.messageBody = ex.getCause() + ' - Line Number : ' + ex.getLineNumber() + ' - Stack Trace ' + ex.getStackTraceString();
                 B2C_ErrorLoggerClass.addErrorLog(Log);
             }
         } else {
             System.debug('Error: Status Code ' + resForToken.getStatusCode() + ', Response Body: ' + responseBody);
         }
         
         System.debug('## responseBody' + responseBody);
         return token; 
    }

    private Static void getFedResponse(String token, String reqBody, id recordId) {
  
        WC_CalloutConfigurations__c shipmentFd = WC_CalloutConfigurations__c.getInstance('ShipmentFedexDigital');

                    String basedURLForFedex = shipmentFd.Base_URL__c;
                    String endPointForFedex = shipmentFd.End_Point_URL__c;
                    String endPointURLForFedex = basedURLForFedex + endPointForFedex;
        HttpRequest req = new HttpRequest();
        
        req.setEndpoint(endPointURLForFedex);
        req.setMethod('POST');
        req.setHeader('Content-Type', shipmentFd.Header_Content__c);
        req.setHeader('X-Correlation-ID', recordId+' '+system.now());
        req.setHeader('x-locale', shipmentFd.Scope__c);
        req.setHeader('Authorization', 'Bearer ' + token);
        
        req.setBody(reqBody);
        
        Http http = new Http();
        HttpResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('## responseMap fedresp res.getBody() ==>'+res.getBody());
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            System.debug('## responseMap fedresp ==>'+responseMap);
            Map<String, Object>   op = (Map<String, Object>) responseMap.get('output');
            List<Object> transship = (List<Object>)  op.get('transactionShipments');
            system.debug('transactionShipments is : '+transship);
            Map<String, Object> tresult = (Map<String, Object>)  transship[0];
            system.debug('transactionShipments is : '+tresult);
            masterTrackingNumber = (String) tresult.get('masterTrackingNumber');
            system.debug('mtn is : '+masterTrackingNumber);
            
            List<Object>   pieceres=(List<Object>)tresult.get('pieceResponses');
            Map<String, Object> piece = (Map<String, Object>)pieceres[0];
            system.debug('resp is : '+piece);
            List<Object>   packdoc=(List<Object>)piece.get('packageDocuments');
            Map<String, Object> encode = (Map<String, Object>)packdoc[0];
            encodedLabel = (String) encode.get('encodedLabel');
            System.debug('label # ' + encodedLabel);
            
            System.debug('## successfully called API');
            WC_APILogging_Utility.apilog(reqBody,res.getBody(),recordId,'',res.getStatusCode(), 'Shipment','');
        }
        else {
            WC_APILogging_Utility.apilog(reqBody,res.getBody(),recordId,'',res.getStatusCode(),'Shipment','');
            System.debug('Error: Status Code ' + res.getStatusCode() + ', Response Body: ' + res.getBody());
          
             Wc_Claim__c objClaimNew = new Wc_Claim__c();
            objClaimNew.id=recordId;
            objClaimNew.Wc_Status__c='Wait';
            update(objClaimNew);

        }
    }
    
    public static List<String> breakLinebylength(String input,integer len){
        List<String> res=new List<String>();
        integer curindex=0;
        
        while(curindex <input.length()){
            
            integer endind=Math.min(curindex+len, input.length());
            String chunk=input.substring(curindex,endind);
            res.add(chunk);
            curindex+=len;
        }
        system.debug('result is '+res);
        return res;
        
    }
     
    public static HttpResponse httpCalloutMethod(String requestBody, String requestMethod, String endPointURL, String headerContent, String correlationId, String accessToken){
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        try{
            req.setEndpoint(endPointURL);
            system.debug('---endPointURL---'+endPointURL);
            req.setMethod(requestMethod);
            req.setTimeout(120000);
            req.setHeader('Content-Type', headerContent);
            
            req.setHeader('X-Correlation-ID', '');
            if(accessToken != null || accessToken != ''){
                req.setHeader('Authorization', 'Bearer ' + accessToken + '');
            }
            req.setBody(requestBody);
            res = http.send(req);
        } catch (Exception ex) {
            System.debug('## Exception = ' + ex.getMessage());                     
        }    
        return res;        
    }
    

}