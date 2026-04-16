/*===================================================================================
* Class :           WC_SalesOrderCalloutServiceClass 
* Author :          Nancy Gopale
* Version :         1.0
* Description :     Sales Order Request Creation
* Created Date :    15-Aug-2024
* Iteration :       1 
* Date Modified             Modified By             Description of the update
==================================================================================*/

public without sharing class WC_SalesOrderCalloutServiceClass {
    public static string encodingScheme = 'UTF-8';
    public static string lineNum = '- Line Number : ';  
    public static string st = '- Stack Trace';
    public static string clbatch = 'Claimer Batch number';
    public static string ccn = 'Claimer Claim number';
    public static string csysn = 'Country + Syst. Claim nr.';
    public static string cust = 'Customer';
    public static string clr='Claimer Reference'; 
    public static string clint='Sales Order Completed';
    public static string timestr = 'T:00:00:00';
    /* Method: getResponseForSalesOrder - To get the Response of Sales Order from SAP*/
    public class InputVariables{
        @InvocableVariable
        public id claimid;
        
        @InvocableVariable
        public String claimtype;
         @InvocableVariable
        public Boolean riw;
        @InvocableVariable
        public String soreqsap;
        @InvocableVariable
        public Boolean focexclusion;
         @InvocableVariable
        public Boolean creditexclusion;
         @InvocableVariable
        public Boolean riwexclusion;
    }
    @InvocableMethod(label = 'getResponseForSalesOrder')
    public static void getResponseForSalesOrder(List<InputVariables> inputVariables) {
        String responseBodyForSalesOrder;
         String requestBodyForSO='';
         String requestBodyForSOriw='';
         String responseBodyForriw;

        id clid;
        String cltype;
        Boolean riw;
          string soreqsap;
        boolean focexcl;
        boolean creditexcl;
        boolean riwexcl;
        for (InputVariables input:inputVariables){
            clid=input.claimid;
            cltype=input.claimtype;
            riw=input.riw;
            soreqsap=input.soreqsap;
             focexcl=input.focexclusion;
            creditexcl=input.creditexclusion;
            riwexcl=input.riwexclusion; 
        }
        
        if(clid != null){
            try {
               datetime todate=Date.today();
                string dt=todate.format('yyyyMMdd');
                WC_CalloutConfigurations__c soDetailsForToken = WC_CalloutConfigurations__c.getInstance('SalesOrderToken');
                String getAccessTokenForSO = getAccessToken(soDetailsForToken,clid);    
                if (getAccessTokenForSO != null) {
                    WC_CalloutConfigurations__c soAPIDetails = WC_CalloutConfigurations__c.getInstance('SalesOrderDigital');
                    String basedURLForSalesOrder = soAPIDetails.Base_URL__c;
                    String endPointForSalesOrder = soAPIDetails.End_Point_URL__c;
                    String endPointURLForSalesOrder = basedURLForSalesOrder + endPointForSalesOrder;
                    
                     
                   
                   if ((cltype=='1' && riw && string.isEmpty(soreqsap) && !(creditexcl) && !(riwexcl))||
                        (cltype=='E' && riw && string.isEmpty(soreqsap) && !( focexcl) && !(riwexcl)))
                    {
                        system.debug('inside 81');
                       
                        requestBodyForSO = generateJsonBody(clid);
                        requestBodyForSOriw = generateJsonBodyforRIW(clid);
                    }
                   else if ((cltype=='1' && riw && soreqsap=='Credit'  && !(creditexcl && riwexcl))||
                             (cltype=='E' && riw && soreqsap=='FOC' && !( focexcl && riwexcl))  )//not equal to RIW
                    {
                      

                        requestBodyForSOriw = generateJsonBodyforRIW(clid); 
                        
                    }
                     else if  ((cltype=='1' && riw && string.isEmpty(soreqsap) && !(creditexcl ) && riwexcl)||
                        (cltype=='E' && riw && string.isEmpty(soreqsap) && !( focexcl )&& riwexcl))
                   {
                      
                       
                       requestBodyForSO = generateJsonBody(clid);
                   }
                    else if  ((cltype=='1' && riw && string.isEmpty(soreqsap) && !(riwexcl ) && creditexcl)||
                        (cltype=='E' && riw && string.isEmpty(soreqsap) && !( riwexcl )&& focexcl))
                   {
                      
                       
                       requestBodyForSOriw = generateJsonBodyforRIW(clid);
                   }
                    else if (!(creditexcl ) && cltype=='1'){
                       requestBodyForSO = generateJsonBody(clid);
                    }
                    else if (!(focexcl ) && cltype=='E'){	                       
                       requestBodyForSO = generateJsonBody(clid);
                    }
                    HttpResponse resForSalesOrder = new HttpResponse();
                    HttpResponse resForSalesOrderriw = new HttpResponse();
                   
                    if (requestBodyForSOriw==''){
                    resForSalesOrder=httpCalloutMethod(requestBodyForSO, 'POST', endPointURLForSalesOrder, 
                                                       soAPIDetails.Header_Content__c,clid+' '+system.now(),getAccessTokenForSO);
                    }
                    else {
                        resForSalesOrder=httpCalloutMethod(requestBodyForSO, 'POST', 
                                                           endPointURLForSalesOrder, soAPIDetails.Header_Content__c,
                                                           clid+' '+system.now(),getAccessTokenForSO);
                        resForSalesOrderriw=httpCalloutMethod(requestBodyForSOriw, 'POST', endPointURLForSalesOrder, soAPIDetails.Header_Content__c,
                                                           clid+' '+system.now(),getAccessTokenForSO);

                    }
                        
                     WC_Claim__c c=[select id ,SO_Request_sent_to_SAP__c,WC_Interim_Status__c, WC_Status__c,wc_With_Return__c from WC_Claim__c where id=:clid];
                    responseBodyForSalesOrder = resForSalesOrder.getBody();
                        responseBodyForriw=resForSalesOrderriw.getBody();
                    boolean waitfl=false;
                    
                    if(cltype == '1')
                    { 
                        if (string.isempty(c.SO_Request_sent_to_SAP__c)){
                        if (resForSalesOrder.getStatusCode() == 200 &&  riw && resForSalesOrderRIW.getStatusCode() == 200 && !(creditexcl && riwexcl) ){ 
                            c.SO_Request_sent_to_SAP__c= 'Credit;RIW';
                            c.WC_Interim_Status__c=clint;
                        }
                        else if(resForSalesOrder.getStatusCode() == 200 && (resForSalesOrderRIW.getStatusCode() != 200 && riw)){ 
                            c.SO_Request_sent_to_SAP__c= 'Credit';
                            waitfl = true; 
                        }
                        else if(resForSalesOrder.getStatusCode() != 200 && !(creditexcl) && (resForSalesOrderRIW.getStatusCode() == 200  && riw )){
                            c.SO_Request_sent_to_SAP__c= 'RIW';
                            waitfl = true; 
                        }
                             else if(resForSalesOrder.getStatusCode() != 200 && creditexcl && (resForSalesOrderRIW.getStatusCode() != 200  && riw && !(riwexcl))){
                             c.WC_Credit_Order_Number__c='CEX'+dt;
                             c.WC_Credit_Order_Date__c=system.today();
                             c.WC_Credit_Exclusion__c=true;    
                            waitfl = true; 
                        }
                        else if(resForSalesOrder.getStatusCode() == 200 && !riw && c.WC_Status__c!='Wait'){ //Success
                            c.SO_Request_sent_to_SAP__c= 'Credit';
                            c.WC_Interim_Status__c=clint;
                            
                    }
                           
                       else if ( resForSalesOrder.getStatusCode() != 200 && creditexcl && riwexcl && riw && c.WC_Status__c!='Wait'){
                         c.WC_Credit_Order_Number__c='CEX'+dt;
                          c.WC_RIW_Order_Number__c='RIW'+dt;   
                        c.WC_Interim_Status__c=clint;
                        c.WC_Credit_Order_Date__c=system.today();
                        c.WC_RIW_Order_Status__c='40'; 
                        c.WC_Credit_Exclusion__c=true;
                        c.WC_RIW_Exclusion__c=true;   
                        }
                           else if (resForSalesOrderRIW.getStatusCode() == 200 && riw  && c.WC_Status__c!='Wait' && creditexcl && !(riwexcl)){
                              c.SO_Request_sent_to_SAP__c='RIW';
                        c.WC_Credit_Order_Number__c='CEX'+dt;
                        c.WC_Interim_Status__c=clint;
                        c.WC_Credit_Order_Date__c=system.today();
                       c.WC_Credit_Exclusion__c=true;    
                           }
                           
                           else if (resForSalesOrder.getStatusCode() != 200 && !riw  && c.WC_Status__c!='Wait' && creditexcl ){
                             
                        c.WC_Credit_Order_Number__c='CEX'+dt;
                        c.WC_Interim_Status__c=clint;
                        c.WC_Credit_Order_Date__c=system.today();
                         c.WC_Credit_Exclusion__c=true; 
                         c.WC_OrderCreateDate_CO__c=system.today();      
                           }
                             else if(resForSalesOrder.getStatusCode() != 200 && !riw && !(creditexcl) ){
                                
                            waitfl = true;
                        }
                        }
                        else if ( !(string.isempty(c.SO_Request_sent_to_SAP__c))){
                            if (c.SO_Request_sent_to_SAP__c=='Credit' && resForSalesOrderRIW.getStatusCode() == 200  && riw 
                               || (c.SO_Request_sent_to_SAP__c=='RIW' && resForSalesOrder.getStatusCode() == 200  && riw )){
                                c.SO_Request_sent_to_SAP__c='Credit;RIW';
                            c.WC_Interim_Status__c=clint;
                            }
                           
                        }   
                    }
                    else  if(cltype == 'E')
                   { 
                       if (string.isempty(c.SO_Request_sent_to_SAP__c) ){
                        if (resForSalesOrder.getStatusCode() == 200 && resForSalesOrderRIW.getStatusCode() == 200 && !(focexcl && riwexcl)){
                            c.SO_Request_sent_to_SAP__c= 'FOC;RIW';
                            c.WC_Interim_Status__c=clint;
                        }
                        else if(resForSalesOrder.getStatusCode() == 200 && (resForSalesOrderRIW.getStatusCode() != 200 && riw ) ){
                            c.SO_Request_sent_to_SAP__c= 'FOC';
                            waitfl = true;
                        }
                       else if(resForSalesOrder.getStatusCode() != 200 && !(focexcl) && (resForSalesOrderRIW.getStatusCode() == 200  && riw)){
                            c.SO_Request_sent_to_SAP__c= 'RIW';
                            waitfl = true; // WaitStatus
                        }
                            else if(resForSalesOrder.getStatusCode() != 200 && focexcl && (resForSalesOrderRIW.getStatusCode() != 200  && riw && !(riwexcl))){
                             c.WC_FOC_Order_Number__c='FEX'+dt;
                             c.WC_FOC_Actual_Delivery_Date__c=system.today();
                             c.WC_FOC_Exclusion__c=true;   
                            waitfl = true; // WaitStatus
                        }
                        else if(resForSalesOrder.getStatusCode() == 200 && !riw  && c.WC_Status__c!='Wait'){ //Success
                            c.SO_Request_sent_to_SAP__c= 'FOC'; 
                            
                            c.WC_Interim_Status__c=clint;
                            
                    }
                           else if(resForSalesOrder.getStatusCode() == 200 && riw  && c.WC_Status__c!='Wait' && !(focexcl) && riwexcl){ //Success
                            c.SO_Request_sent_to_SAP__c= 'FOC'; 
                            c.WC_Interim_Status__c=clint;
                            c.WC_RIW_Order_Number__c='RIW'+dt; 
                            c.WC_RIW_Order_Status__c='40'; 
                            c.WC_RIW_Exclusion__c=true;   
                            
                    }
                       else if ( resForSalesOrder.getStatusCode() != 200 && focexcl && riwexcl && riw && c.WC_Status__c!='Wait'){
                         c.WC_FOC_Order_Number__c='FEX'+dt;
                          c.WC_RIW_Order_Number__c='RIW'+dt;   
                        c.WC_Interim_Status__c=clint;
                        c.WC_FOC_Actual_Delivery_Date__c=system.today();
                        c.WC_RIW_Order_Status__c='40';  
                        c.WC_FOC_Exclusion__c=true;
                        c.WC_RIW_Exclusion__c=true;   
                        }
                          
                           else if (resForSalesOrder.getStatusCode() != 200 && !riw  && c.WC_Status__c!='Wait' && focexcl ){
                             
                        c.WC_FOC_Order_Number__c='FEX'+dt;
                        c.WC_Interim_Status__c=clint;
                        c.WC_FOC_Actual_Delivery_Date__c=system.today(); 
                        c.WC_FOC_Exclusion__c=true;
                        c.WC_OrderCreateDate_FOC__c= system.today();      
                           }
                        else if(resForSalesOrder.getStatusCode() != 200 && !riw && c.WC_Status__c!='Wait' && !(focexcl)){
                            waitfl = true;
                        }
                       }
                        else if (!(string.isempty(c.SO_Request_sent_to_SAP__c))){
                            if ((c.SO_Request_sent_to_SAP__c=='FOC' && resForSalesOrderRIW.getStatusCode() == 200  && riw )||
                               (c.SO_Request_sent_to_SAP__c=='RIW' && resForSalesOrder.getStatusCode() == 200  && riw )){
                                c.SO_Request_sent_to_SAP__c='FOC;RIW';
                            c.WC_Interim_Status__c=clint;
                            }
                           
                        } 
                    }
                    
                    else {
                        c.SO_Request_sent_to_SAP__c='';  
                        
                    }
                               
                    if (c.id!=null){
                        update c;
                }
                        if (requestBodyForSOriw==''){
                            
                            WC_APILogging_Utility.apilog(requestBodyForSO,responseBodyForSalesOrder,clid,cltype,resForSalesOrder.getStatusCode(),'SO','');
                        }
                        else {
                            
                            WC_APILogging_Utility.apilog(requestBodyForSO,responseBodyForSalesOrder,clid,cltype,resForSalesOrder.getStatusCode(),'SO','');
                            WC_APILogging_Utility.apilog(requestBodyForSOriw,responseBodyForriw,clid,'RIW',resForSalesOrderriw.getStatusCode(),'SO-RIW','');
                        }
                    if (waitfl){
                        WC_ErrorLoggerClass.ErrorLog log=new WC_ErrorLoggerClass.ErrorLog();
                            log.appName='WCMS';
                            log.direction='Outbound';
                            log.errorDescription='Error in WC_SalesOrderCalloutServiceClass - ' + responseBodyForriw;
                            log.errorStatus='New';
                            log.externalSystem='SAP';
                            log.messageBody=String.valueOf(resForSalesOrder.getStatusCode())+' - '+requestBodyForSO;
                            log.opType='SO';
                            WC_ErrorLoggerClass.addErrorLog(log);
                            WC_Claim__c objClaimNew = new WC_Claim__c();
                            objClaimNew.id=clid;
                            objClaimNew.WC_Status__c='Wait';
                            objClaimNew.WC_CalloutError__c='Error in WC_SalesOrderCalloutServiceClass-'+responseBodyForriw+ String.valueOf(resForSalesOrder.getStatusCode())+'-'+requestBodyForSO;
                            // Added for Storing exception message on Claim Record
                            update(objClaimNew);
                    }
                    waitfl=false;
                    }  
                   
                }
                
            
             catch (Exception ex) {
                WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_SalesOrderCalloutServiceClass',ex,'SO',clId,'Sales order');
                WC_Claim__c objClaimNew = new WC_Claim__c();
                            objClaimNew.id=clid;
                            objClaimNew.WC_Status__c='Wait';
                            objClaimNew.WC_CalloutError__c=ex.getMessage(); // Added for Storing exception message on Claim Record
                            update(objClaimNew);
              
            }
        }
    }
    
    /* Method: getAccessToken - To get the Access Token from Sales Order System */
    
    public static string getAccessToken(WC_CalloutConfigurations__c soAPIDetailsForToken, id claimId) {
        String token = '';
        try {
            String basedURLForToken = soAPIDetailsForToken.Base_URL__c;
            String endPointForToken = soAPIDetailsForToken.End_Point_URL__c;
            String endPointURLForToken = basedURLForToken + endPointForToken;
            
            String responseBody;

            HttpResponse resForToken = new HttpResponse();

            String clientId = soAPIDetailsForToken.Client_Id__c;
            String clientsecret = soAPIDetailsForToken.Client_Secret__c;
            String scope = soAPIDetailsForToken.Scope__c;
            String granttype = soAPIDetailsForToken.Grant_Type__c;
            String requestBodyForToken =
                'client_Id=' + EncodingUtil.urlEncode(clientId, encodingScheme) +
                '&client_secret=' + EncodingUtil.urlEncode(clientsecret, encodingScheme) +
                '&scope=' + EncodingUtil.urlEncode(scope, encodingScheme) +
                '&grant_type=' + EncodingUtil.urlEncode(granttype, encodingScheme);
            
            resForToken = httpCalloutMethod(requestBodyForToken, 'GET', endPointURLForToken, 
                                            soAPIDetailsForToken.Header_Content__c,'','');
            
            if (resForToken.getStatusCode() == 200) {
                responseBody = resForToken.getBody();
                
                Map < String, String > responseMapForToken = new Map < String, String > ();
                JSONParser parserForToken = JSON.createParser(responseBody);
                while (parserForToken.nextToken() != null) {
                    if ((parserForToken.getCurrentToken() == JSONToken.FIELD_NAME)) {
                        String fieldName = parserForToken.getText();
                        parserForToken.nextToken();
                        responseMapForToken.put(fieldName, parserForToken.getText());
                    }
                }
                
                if (responseMapForToken != null && responseMapForToken.get('access_token') != null) {
                    token = responseMapForToken.get('access_token');
                   
                }
                 
            } else if (resForToken.getStatusCode() != 200) {
                
                responseBody = resForToken.getBody();
                               
                Error_Log__c errorLog = new Error_Log__c ();
                errorLog.Direction__c = 'Outbound';
                errorLog.Error_Description__c = responseBody;
                errorLog.Message_Body__c = requestBodyForToken;
                errorLog.External_Status__c = String.valueOf(resForToken.getStatusCode());
                errorLog.Internal_ID__c = claimId;
                errorLog.External_System__c = endPointURLForToken;
                String linkURL = System.URL.getOrgDomainUrl().toExternalForm()+ '/' + claimId; 
                errorLog.Link__c = '<a href="'+linkURL+'">Click here</a>';
                errorLog.External_System__c = 'Sales_Order_For_Token';
                insert errorLog;
                
            }
        } catch (Exception ex) {
            System.debug('## Exception = ' + ex.getMessage());
            B2C_ErrorLoggerClass.ErrorLog log = new B2C_ErrorLoggerClass.ErrorLog();
            log.errorDescription = 'Error in WC_SalesOrderCalloutServiceClass.getAccessToken' + ex.getMessage();
            log.messageBody = ex.getCause() + lineNum + ex.getLineNumber() + st + ex.getStackTraceString();
            B2C_ErrorLoggerClass.addErrorLog(Log);
        }
        return token;
    }
    
  
   
    public static HttpResponse httpCalloutMethod(String requestBody, String requestMethod, String endPointURL, String headerContent, String correlationId, String accessToken){
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        try{
            req.setEndpoint(endPointURL);
            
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
             system.debug('exception in line ' +ex.getMessage() + ' - Line Number : ' + ex.getLineNumber() );
        }    
        return res;        
    }
    
    public static string generateJsonBody(id cl1){
        string doctyp;
        string salesorg;
        string distrchan;
        string div;
        string purchno;
        datetime reqdate;
        datetime curtime;
        string purchc;
        string purchs;
        string soldto;
        string shipto;
        string plant;
        string curency;
        string trans;
        string inwar;
        String edifact='';
        string prodname;
        string shiptolang;
        string internalord='';
        id shiptoid;
        String soldcustclass;
        String jsonOutput='';
        String mat='';
        string totalcredamt='';
        string unit;
        string condtype;
        string conspurdt;
         string shiptocur;
        string culture;
        try{
            WC_SalesOrderRequestWrapper sOReqWrap = new WC_SalesOrderRequestWrapper();
            WC_SalesOrderRequestWrapper.OrderHeader ohi=new WC_SalesOrderRequestWrapper.OrderHeader();
            WC_SalesOrderRequestWrapper.OrderLine oii=new WC_SalesOrderRequestWrapper.OrderLine();
            WC_SalesOrderRequestWrapper.OrderHeaderPartners ohp=new WC_SalesOrderRequestWrapper.OrderHeaderPartners();
            WC_SalesOrderRequestWrapper.Item_Y oriit=new WC_SalesOrderRequestWrapper.Item_Y();
            WC_SalesOrderRequestWrapper.OrderItemsTextIn orittext=new WC_SalesOrderRequestWrapper.OrderItemsTextIn();
            String dateFormat = 'yyyy-MM-dd\'T\'HH:mm:ss';
            DateTime dt = DateTime.now();
            String dateString = dt.format(dateFormat);
            
            curtime=system.now();
            List<string>partnrol=new List<string>{'AG','WE'};
                
                 WC_Claim__c c1=[select id,WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,WC_Dealer_Ship_To_Identification__r.id  
                          ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,WC_ClaimType__c,WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c
                          ,WC_Batch_Identification__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,Name,WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
                          ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
                          WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
                          WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
                          ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
                          ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,WC_Dealer_Shipto_Country__c,WC_Total_Credit_Amount_Cur__c,
                           WC_Special_Account_Assignment__c,WC_Internal_Claimer_Acc__r.WC_Ship_To_Partner__r.CurrencyIsoCode,WC_Claim_Id__c,
                                 WC_Sold_to_Language__c,WC_Sold_to_Currency__c,WC_Total_Credit_Amount_Sold_to__c,WC_Sold_to_Country__c
                                 from WC_Claim__c where id=:cl1 ];
            shiptocur=c1.WC_Sold_to_Currency__c;
            culture= c1.WC_Dealer_Ship_To_Identification__c != null ? c1.WC_Sold_to_Language__c+'-'+c1.WC_Sold_to_Country__c : null;
            if (c1.WC_ClaimType__c=='1'){
                
                WC_Domain_Classification__mdt cred=[select id , WC_Order_Type_Credit__c,WC_Sales_Org__c,WC_Distribution_Channel__c,WC_Division__c,
                                                    WC_Reference_Credit_Order__c,WC_Plant_Credit_Order__c,WC_Credit_Order_Condition_Type__c,WC_Reference_Edifact__c,
                                                    OTC_One_Time_Customer__c from WC_Domain_Classification__mdt where DeveloperName=:c1.WC_Credit_Domain__c ];
                doctyp=cred.WC_Order_Type_Credit__c;
                salesorg= cred.WC_Sales_Org__c;
                distrchan =cred.WC_Distribution_Channel__c;
                div = cred.WC_Division__c;
                reqdate =system.today();
                if (cred.WC_Reference_Credit_Order__c=='Claimer' && c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c<> null){
                    
                    purchno = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c;
                    
                }
                else if(cred.WC_Reference_Credit_Order__c==clbatch){
                    
                    purchno = (c1.WC_Batch_Identification__c!=null)?c1.WC_Batch_Identification__c: c1.Name ;
                    
                }
                else if (cred.WC_Reference_Credit_Order__c== ccn){
                    purchno= (string.valueof(c1.WC_Claim_Reference_ID__c)!=null)?string.valueof(c1.WC_Claim_Reference_ID__c): c1.WC_Claim_Id__c ;
                    
                }
                else if (cred.WC_Reference_Credit_Order__c== clr){
                    purchno = (c1.WC_Your_Reference__c!=null)? c1.WC_Your_Reference__c: c1.WC_Claim_Id__c;
                    
                }
                else if (cred.WC_Reference_Credit_Order__c== csysn){
                    purchno = c1.Name;
                    
                }
                else if (cred.WC_Reference_Credit_Order__c== cust){
                    purchno = WC_Utilities.validateSAPCustomerNumber(c1.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c);
                    
                }
                
                else{
                    purchno = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c;
                }
                
                
                
                if (cred.WC_Reference_Edifact__c=='Claimer' && c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c<> null){
                    
                    edifact = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c;
                    
                }
                else if(cred.WC_Reference_Edifact__c==clbatch){
                    system.debug('batch is '+c1.WC_Batch_Identification__c);
                    edifact = c1.WC_Batch_Identification__c;
                }
                else if (cred.WC_Reference_Edifact__c== ccn){
                    edifact= c1.WC_Claim_Id__c ;
                    
                }
                
                else if (cred.WC_Reference_Edifact__c== csysn){
                    edifact = c1.Name;
                    
                }
                else if (cred.WC_Reference_Edifact__c== cust){
                    edifact =WC_Utilities.validateSAPCustomerNumber( c1.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c);
                    
                }
                else if (cred.WC_Reference_Edifact__c== clr){
                    edifact = (c1.WC_Your_Reference__c!=null)? c1.WC_Your_Reference__c: c1.WC_Claim_Id__c;                    
                }
                
                else  {
                    edifact = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c;
                }
                
                
                if (!c1.WC_Exchange_Product_to_consumer__c){
                    soldto=WC_Utilities.validateSAPCustomerNumber( c1.WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c);
                    shipto=WC_Utilities.validateSAPCustomerNumber(c1.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c);
                }
                
                else {
                    
                    soldto=cred.OTC_One_Time_Customer__c;
                    shipto=cred.OTC_One_Time_Customer__c;
                }
                
                purchc = 'C'+ c1.WC_Claim_number__c;
                purchs = 'C'+ c1.WC_Claim_number__c;
                plant=cred.WC_Plant_Credit_Order__c;
                condtype='YNDC';
                totalcredamt=string.valueof(c1.WC_Total_Credit_Amount_Sold_to__c);
                unit='1';
                curency=shiptocur;
                for (account acc:[select id, WC_Bill_Block__c from account where id=:c1.WC_Internal_Claimer_Acc__c]){
                if (acc.WC_Bill_Block__c<> null){
                    ohi.BillBlock=acc.WC_Bill_Block__c;
                }
            }
                
                
            }
            else if (c1.WC_ClaimType__c=='E'){

                WC_Domain_Classification__mdt foc=[select id , WC_Order_Type_FOC__c,WC_Sales_Org__c,WC_Distribution_Channel__c,WC_Division__c,
                                                   WC_Reference_Free_Of_Charge_Order__c,WC_Plant_Free_Of_Charge_Order__c,
                                                   WC_Reference_Edifact__c,OTC_One_Time_Customer__c
                                                   from WC_Domain_Classification__mdt where DeveloperName=:c1.WC_Exchange_Domain__c ];
                
                
                if (foc<>null){
                doctyp =foc.WC_Order_Type_FOC__c;
                salesorg = foc.WC_Sales_Org__c;
                distrchan=foc.WC_Distribution_Channel__c;
                div= foc.WC_Division__c;
                reqdate =system.now();
                if (foc.WC_Reference_Free_Of_Charge_Order__c=='Claimer' && c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c<> null){
                    
                    purchno = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c;
                    
                }
                else if(foc.WC_Reference_Free_Of_Charge_Order__c==clbatch){
                      purchno = (c1.WC_Batch_Identification__c!=null)?c1.WC_Batch_Identification__c: c1.Name ;
                }
                else if (foc.WC_Reference_Free_Of_Charge_Order__c== ccn){
                    purchno = string.valueof(c1.WC_Claim_Reference_ID__c);
                    
                }
                else if (foc.WC_Reference_Free_Of_Charge_Order__c== clr){
                    purchno = (c1.WC_Your_Reference__c!=null)? c1.WC_Your_Reference__c: c1.WC_Claim_Id__c;                    
                }
                else if (foc.WC_Reference_Free_Of_Charge_Order__c== csysn){
                    purchno = c1.Name;
                    
                }
                else if (foc.WC_Reference_Free_Of_Charge_Order__c== cust){
                    purchno =WC_Utilities.validateSAPCustomerNumber(c1.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c);
                    
                }
                
                else if (c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c!=null){
                    purchno = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c;
                }
                    else {
                        purchno='';
                    }
                if (foc.WC_Reference_Edifact__c=='Claimer' && c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c<> null){
                    
                    edifact = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c;
                    
                }
                else if(foc.WC_Reference_Edifact__c==clbatch){
                    edifact = c1.WC_Batch_Identification__c;
                }
                else if (foc.WC_Reference_Edifact__c== ccn){
                 edifact= c1.WC_Claim_Id__c ;

                    
                }
                
                else if (foc.WC_Reference_Edifact__c==csysn){
                    edifact = c1.Name;
                    
                }
                else if (foc.WC_Reference_Edifact__c== cust){
                    edifact =WC_Utilities.validateSAPCustomerNumber( c1.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c);
                    
                }
                     else if (foc.WC_Reference_Edifact__c== clr){
                    edifact = (c1.WC_Your_Reference__c!=null)? c1.WC_Your_Reference__c: c1.WC_Claim_Id__c;                    
                }
                
                else if (c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c!=null){
                    edifact = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c;
                }
                    
                   
                     if (!c1.WC_Exchange_Product_to_consumer__c){
                    
                    soldto=WC_Utilities.validateSAPCustomerNumber( c1.WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c);
                    shipto=WC_Utilities.validateSAPCustomerNumber(c1.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c);
                }
                
                else {
                    
                    
                    soldto=foc.OTC_One_Time_Customer__c;
                    shipto=foc.OTC_One_Time_Customer__c;
                }
                
               
                
                purchc = 'F'+ c1.WC_Claim_number__c;
                purchs = 'F'+ c1.WC_Claim_number__c;
                plant=foc.WC_Plant_Free_Of_Charge_Order__c;
                
            }
            }
            
            shiptolang=c1.WC_Sold_to_Language__c;
            shiptoid=c1.WC_Dealer_Ship_To_Identification__r.id;
            soldcustclass=c1.WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c;
            
           List< WC_Customer_Business_Area__c> custarea=[select id, WC_Statistical_Internal_Order__c from WC_Customer_Business_Area__c where
                                                   WC_Customer_Name__c=:shiptoid and WC_Ship_To_Customer_Patner__c=:shiptoid];
            
           List< WC_Customer_Classification_Code__mdt >custclass=[select id, WC_Statistical_Internal_Order__c from WC_Customer_Classification_Code__mdt
                                                            where MasterLabel=:soldcustclass];
            if (custarea !=null){
                for (WC_Customer_Business_Area__c cust:custarea){
                internalord=cust.WC_Statistical_Internal_Order__c;
                }
            }
            else if (custclass!=null){
                for (WC_Customer_Classification_Code__mdt cc:custclass)
                internalord=cc.WC_Statistical_Internal_Order__c;
            }
            else{
                internalord='';
            }
            
            
            string lan;
            
            if(!String.IsBlank(culture)){
                for(WC_Languages__mdt lang:[select id,WC_Language_Id__c,WC_Base_Language_Id__c  from WC_Languages__mdt where WC_Culture_Info__c=:culture]){
                    if (lang !=null){
                lan=lang.WC_Base_Language_Id__c;
                
            }
                    else {
                        lan='ENU';
                    }
                }
            }
            else {
                lan='ENU';
            }
            
            list< SO_Language_translation__mdt> translate=[select id,DeveloperName, Identifcation__c,Language__c,Sequence__c,Translation__c,
                                                           Type_of_Order__c from SO_Language_translation__mdt where
                                                           Type_of_Order__c=:c1.WC_ClaimType__c and 
                                                           Language__c=:lan order by Sequence__c];
            if (translate.IsEmpty()){
                translate=[select id,DeveloperName, Identifcation__c,Language__c,Sequence__c,Translation__c,
                                                           Type_of_Order__c from SO_Language_translation__mdt where
                                                           Type_of_Order__c=:c1.WC_ClaimType__c and 
                                                           Language__c='ENU' order by Sequence__c];
            }
            
          
            
            for (SO_Language_translation__mdt tran:translate)       {
                
                for (WC_SO_In_Waranty_OOW__mdt inoow:[select id, In_Warranty_Text__c,Translation_identifcation__c,
                                               Language__c,OOW_Text__c from WC_SO_In_Waranty_OOW__mdt where
                                                      Language__c=:tran.Language__c]){
                
                if (tran.Language__c==inoow.Language__c && c1.WC_Claim_Type__c!='CT90' ){
                    inwar=inoow.In_Warranty_Text__c;
                }
                else{
                    inwar=inoow.OOW_Text__c;
                }
                                                      }
                
                if (tran.Identifcation__c=='CCB_YOUR_BATCH_NUMBER'){
                    trans=string.valueof(c1.WC_Batch_Identification__c);
                    if(!string.isblank(trans) || !string.isempty(trans)){
                         orittext.ClaimerBatchIdentification=tran.Translation__c+ ' '+trans;
                    }
                    else {
                        orittext.ClaimerBatchIdentification=tran.Translation__c+ '';
                    }
                   
                }
                
                else if (tran.Identifcation__c=='CCB_YOUR_CLAIM_NUMBER'){
                    
                    trans=string.valueof(c1.WC_Claim_Id__c);
                    if (!string.isblank(trans) || !string.isempty(trans)){
                         orittext.ClaimerClaimIdentification=tran.Translation__c+ ' '+trans;
                    }
                    else {
                        orittext.ClaimerClaimIdentification=tran.Translation__c+ '';
                    }
                    
                    
                    
                }
                else if (tran.Identifcation__c=='CCB_YOUR_REFERENCE'){
                     trans=string.valueof(c1.WC_Your_Reference__c);
                    if (!string.isblank(trans) || !string.isempty(trans)){
                         orittext.ClaimerReference=tran.Translation__c+ ' '+trans;
                    }
                    else {
                        orittext.ClaimerReference=tran.Translation__c;
                    }
                    
                    
                }
                else if (tran.Identifcation__c=='CCB_OUR_CLAIM_NUMBER'){
                    trans=string.valueof(c1.Name);
                    if (!string.isblank(trans) || !string.isempty(trans)){
                         orittext.ClaimerIdentification=tran.Translation__c+ ' '+trans;
                    }
                    else {
                        orittext.ClaimerIdentification=tran.Translation__c;
                    }
                }
                else if (tran.Identifcation__c=='CCB_WARRANTY'){
                    orittext.Warranty=tran.Translation__c+ ''+ inwar;
                }
                
                else if (tran.DeveloperName.contains('Edifact') ){
                    orittext.EdifactReference=edifact;
                    
                  }
                } 
            oriit.SpecialAccountAssigment='';
              if (doctyp!='YCR'){
            oriit.SpecialAccountAssigment=c1.WC_Special_Account_Assignment__c;
              }
            else {
                 oriit.SpecialAccountAssigment='';
            }
            prodname=c1.WC_Exchange_by_Product__r.Name; 
            ohi.DocumentType=doctyp;
            ohi.SalesOrganisation=salesorg;
            ohi.DistribuitionChannel=distrchan;
            ohi.Division=div;
            ohi.RequestDate=dateString;
            ohi.PurchaseNumber=purchno;
            ohi.PurchaseDate=dateString;
            ohi.PurchaseMethod=WC_ConstantHelper.Provider;
            ohi.OrderReason=WC_ConstantHelper.OrderReason;
           ohi.AssigmentNumber=purchno;
              if (c1.WC_Purchase_Date__c!=null){
                conspurdt=string.valueof(c1.WC_Purchase_Date__c)+timestr;
                
            }
            else {
                conspurdt=string.valueof(c1.WC_Derived_Purchase_Date__c)+timestr;
            }
            
            ohi.ConsumerPurchaseDate=conspurdt;
            
            
            List<WC_SalesOrderRequestWrapper.Item> ilist =new List<WC_SalesOrderRequestWrapper.Item>();
            
            for (String p:partnrol){
                
                if (p=='AG'){
                    WC_SalesOrderRequestWrapper.Item it1=new WC_SalesOrderRequestWrapper.Item();
                    it1.SoldTo=soldto; 
                    it1.Language = shiptolang;
                    if (c1.WC_Exchange_Product_to_consumer__c==true){
                        
                        it1.Name = c1.WC_Consumer_Name__c;
                        it1.Premise = c1.WC_Consumer_Address2__c;
                        it1.Street = c1.WC_Consumer_Address__c;
                        it1.region=c1.WC_Consumer_Region__c;
                        it1.district=c1.WC_Consumer_District__c;
                        it1.country=c1.WC_Consumer_Country__c;
                        it1.zip_code=c1.WC_Consumer_Zip_Code__c;
                        it1.city=c1.WC_Consumer_City__c;
                        it1.telephone=c1.WC_Consumer_Phone_Number__c;
                        it1.email=c1.WC_Consumer_EmailAddr__c;
                        it1.Language = shiptolang;
                        
                    }
                    ilist.add(it1);
                }
                
                else {
                    WC_SalesOrderRequestWrapper.Item it2=new WC_SalesOrderRequestWrapper.Item();
                    it2.ShipTo=ShipTo; 
                     it2.Language = shiptolang;
                    if (c1.WC_Exchange_Product_to_consumer__c==true ){
                        
                        it2.Name = c1.WC_Consumer_Name__c;
                        it2.Premise = c1.WC_Consumer_Address2__c;
                        it2.Street = c1.WC_Consumer_Address__c;
                        it2.region=c1.WC_Consumer_Region__c;
                        it2.district=c1.WC_Consumer_District__c;
                        it2.country=c1.WC_Consumer_Country__c;
                        it2.zip_code=c1.WC_Consumer_Zip_Code__c;
                        it2.city=c1.WC_Consumer_City__c;
                        it2.telephone=c1.WC_Consumer_Phone_Number__c;
                        it2.email=c1.WC_Consumer_EmailAddr__c;
                        it2.Language = shiptolang;
                    }
                    ilist.add(it2);
                }
            }
            
            ohp.item=ilist;
            oriit.OrderLineNumber=WC_ConstantHelper.OrderLineNumber;
            if (!string.isempty(c1.WC_12_CN_Number__c) || !string.isblank(c1.WC_12_CN_Number__c)){
            mat=c1.WC_12_CN_Number__c;
            }
            else {
                mat='';
            }
            oriit.BasicMaterial=mat;
            oriit.Material=mat;
            oriit.Plant=plant;
            oriit.Quantity=WC_ConstantHelper.Quantity;
            oriit.SalesUnit=WC_ConstantHelper.SalesUnit;
            oriit.PurchaseNumber_C=purchc;
            oriit.PurchaseNumber_S=purchs;
            if (doctyp!='YCR'){
            oriit.PriceConditionType=condtype;
            oriit.PriceConditionValue=totalcredamt;
            oriit.PriceConditionUnit=unit;
            oriit.CurrencyValue=curency;
            }
            oriit.EanNumber=mat;
            oriit.InternalOrder=internalord;
  
            oriit.OrderItemsTextIn=orittext;
            oii.item = new List<WC_SalesOrderRequestWrapper.Item_Y>();
            oii.item.add(oriit);
            ohi.OrderHeaderPartners=ohp;
            sOReqWrap.OrderHeader=ohi;
            sOReqWrap.OrderLine=oii;
            sOReqWrap.APIHeader=generateAPIHeader(c1.id,c1.WC_Claim_number__c,c1.WC_ClaimType__c);
            sOReqWrap.MessageSubject = WC_ConstantHelper.messagesubject;
            sOReqWrap.TransactionId = c1.id;
            jsonOutput = JSON.serialize(sOReqWrap,true);
            
            
            
            
        }
        catch(exception e){
              system.debug('exception in line ' +e.getMessage() + ' - Line Number : ' + e.getLineNumber() );
            WC_ErrorLoggerClass.createErrorLog('WCMS','','Sales Order',e,'sales order',cl1,'Sales order');
            WC_Claim__c objClaimNew = new WC_Claim__c();
            objClaimNew.id=cl1;
            objClaimNew.WC_Status__c='Wait';
            objClaimNew.WC_CalloutError__c=e.getMessage(); // Added for Storing exception message on Claim Record
            update(objClaimNew);
        }
       return JSONOutput;
         
    }
      
    
    public static string generateJsonBodyforRIW(id cl1){
        string doctyp;
        string salesorg;
        string distrchan;
        string div;
        string purchno;
        datetime reqdate;
        String requestBody = '';
        datetime curtime;
        string purchc;
        string purchs;
        string soldto;
        string shipto;
        string plant;
        string curency;
        string trans;
        string prodname;
        string shiptolang;
        string internalord='';
        id shiptoid;
        String soldcustclass;
        string inwar;
        String edifact;
        String mat='';
        string conspurdt;
        string shiptocur;
        string culture;
        try{
            WC_SalesOrderRequestWrapper sOReqWrap = new WC_SalesOrderRequestWrapper();
            WC_SalesOrderRequestWrapper.OrderHeader ohi=new WC_SalesOrderRequestWrapper.OrderHeader();
            WC_SalesOrderRequestWrapper.OrderLine oii=new WC_SalesOrderRequestWrapper.OrderLine();
            WC_SalesOrderRequestWrapper.OrderHeaderPartners ohp=new WC_SalesOrderRequestWrapper.OrderHeaderPartners();
            WC_SalesOrderRequestWrapper.Item_Y oriit=new WC_SalesOrderRequestWrapper.Item_Y();
            WC_SalesOrderRequestWrapper.OrderItemsTextIn orittext=new WC_SalesOrderRequestWrapper.OrderItemsTextIn();
           String dateFormat = 'yyyy-MM-dd\'T\'HH:mm:ss\'Z\'';
            DateTime dt = DateTime.now();
            String dateString = dt.format(dateFormat);
            curtime=system.now();
            List<string>partnrol=new List<string>{'AG','WE'};
                
             
             WC_claim__c    c1=[select id,WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,WC_Dealer_Ship_To_Identification__r.id  
                          ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Dealer_Ship_To_Identification__r.WC_Partner_Function__c
                          ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,WC_Return_Domain__c,WC_Eligible_for_RIW__c,WC_Claim_number__c,
                          CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,WC_Batch_Identification__c,WC_Exchange_Product_to_consumer__c,
                          WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,WC_Consumer_Zip_Code__c,WC_ClaimType__c,
                          WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c,
                          WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c,WC_Shipment_Label__c,WC_Claim_Reference_ID__c,WC_Claim_Id__c,
                          WC_Your_Reference__c , Name , WC_Claim_Class__c,WC_Consumer_City__c,WC_12_CN_Number__c,WC_Shipment_Label_Tracking__c,WC_Dealer_Shipto_Country__c,
                          WC_Derived_Purchase_Date__c,WC_Internal_Claimer_Acc__c,WC_Internal_Claimer_Acc__r.WC_Ship_To_Partner__r.CurrencyIsoCode ,
                           WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c     from WC_claim__c where id=:cl1 ];    
            if ( c1.WC_Eligible_for_RIW__c=true)
            {
                            

                WC_Domain_Classification__mdt riwreq=[select id , WC_Order_Type_RIW__c,WC_Sales_Org__c,WC_Distribution_Channel__c,WC_Division__c,
                                                      WC_Reference_Return_Order__c,WC_Plant_Return_Order__c,WC_RIW_Item_Category__c,WC_Reference_Edifact__c,OTC_One_Time_Customer__c
                                                      from WC_Domain_Classification__mdt where DeveloperName=:c1.WC_Return_Domain__c]; 
                doctyp =riwreq.WC_Order_Type_RIW__c;
                salesorg = riwreq.WC_Sales_Org__c;
                distrchan=riwreq.WC_Distribution_Channel__c;
                div = riwreq.WC_Division__c;
                shiptocur=c1.WC_Internal_Claimer_Acc__r.WC_Ship_To_Partner__r.CurrencyIsoCode;
                reqdate =system.now();
                if (riwreq.WC_Reference_Return_Order__c=='Claimer' && c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c<> null){
                    
                    purchno = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c;
                    
                }
                else if(riwreq.WC_Reference_Return_Order__c==clbatch){
                    purchno = c1.WC_Batch_Identification__c;
                }
                else if (riwreq.WC_Reference_Return_Order__c== ccn){
                    purchno = string.valueof(c1.WC_Claim_Reference_ID__c);
                    
                }
                else if (riwreq.WC_Reference_Return_Order__c== clr){
                    purchno = c1.WC_Your_Reference__c;
                    
                }
                else if (riwreq.WC_Reference_Return_Order__c== csysn){
                    purchno = c1.Name;
                    
                }
                else if (riwreq.WC_Reference_Return_Order__c== cust){
                    purchno =WC_Utilities.validateSAPCustomerNumber( c1.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c);
                    
                }
                else if (riwreq.WC_Reference_Return_Order__c== 'Shipment Identification'){
                    purchno =c1.WC_Shipment_Label_Tracking__c;
                    
                }
                
                else{
                    
                    purchno =c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c;
                }           
                
                
                purchc = 'R'+ c1.WC_Claim_number__c;
                purchs = 'R'+ c1.WC_Claim_number__c;
                plant=riwreq.WC_Plant_Return_Order__c;
                 if (riwreq.WC_Reference_Edifact__c=='Claimer' && c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c<> null){
                    
                    edifact = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Reference_Id__c;
                    
                }
                else if(riwreq.WC_Reference_Edifact__c==clbatch){
                    edifact = c1.WC_Batch_Identification__c;
                }
                else if (riwreq.WC_Reference_Edifact__c== ccn){
                    edifact = string.valueof(c1.WC_Claim_Id__c);
                    
                }
                
                else if (riwreq.WC_Reference_Edifact__c== csysn){
                    edifact = c1.Name;
                    
                }
                else if (riwreq.WC_Reference_Edifact__c== cust){
                    edifact =WC_Utilities.validateSAPCustomerNumber( c1.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c);
                    
                }
                
                else if (c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c!=null){
                    edifact = c1.WC_Internal_Claimer_Acc__r.WC_Claimer_Id__c;
                }
                    else
                    {
                      edifact='';  
                    }
                
                 if (!c1.WC_Exchange_Product_to_consumer__c){
                    soldto=WC_Utilities.validateSAPCustomerNumber( c1.WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c);
                    shipto=WC_Utilities.validateSAPCustomerNumber(c1.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c);
                }
                
                else {
                    
                    soldto=riwreq.OTC_One_Time_Customer__c;
                    shipto=riwreq.OTC_One_Time_Customer__c;
                }
                
            }
            
            
            curency=shiptocur;
            shiptolang=c1.WC_Dealer_Ship_To_Identification__r.Wc_language__c;
            shiptoid=c1.WC_Dealer_Ship_To_Identification__r.id;
            soldcustclass=c1.WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c;
            
            List< WC_Customer_Business_Area__c> custarea=[select id, WC_Statistical_Internal_Order__c from WC_Customer_Business_Area__c where
                                                   WC_Customer_Name__c=:shiptoid and WC_Ship_To_Customer_Patner__c=:shiptoid];
            
            if (custarea !=null){
                for (WC_Customer_Business_Area__c cust:custarea){
                internalord=cust.WC_Statistical_Internal_Order__c;
                }
            }
            else if (custarea==null){
                for (WC_Customer_Classification_Code__mdt cc:[select id, WC_Statistical_Internal_Order__c from WC_Customer_Classification_Code__mdt
                                                            where MasterLabel=:soldcustclass])
                internalord=cc.WC_Statistical_Internal_Order__c;
            }
            else{
                internalord='';
            }
              string lan;
            culture= c1.WC_Dealer_Ship_To_Identification__c != null ? c1.WC_Dealer_Ship_To_Identification__r.Wc_language__c+'-'+c1.WC_Dealer_Shipto_Country__c : null;
           if(!String.IsBlank(culture)){
                for(WC_Languages__mdt lang:[select id,WC_Language_Id__c,WC_Base_Language_Id__c  from WC_Languages__mdt where WC_Culture_Info__c=:culture]){
                    if (lang !=null){
                lan=lang.WC_Base_Language_Id__c;
                
            }
                    else {
                        lan='ENU';
                    }
                }
            }
            else {
                lan='ENU';
            }
            
            
            list< SO_Language_translation__mdt> translate=[select id,DeveloperName, Identifcation__c,Language__c,Sequence__c,Translation__c,
                                                           Type_of_Order__c from SO_Language_translation__mdt where
                                                           Type_of_Order__c=:c1.WC_ClaimType__c and 
                                                           Language__c=:lan order by Sequence__c];
														   
            
             if (translate.IsEmpty()){
                translate=[select id,DeveloperName, Identifcation__c,Language__c,Sequence__c,Translation__c,
                                                           Type_of_Order__c from SO_Language_translation__mdt where
                                                           Type_of_Order__c=:c1.WC_ClaimType__c and 
                                                           Language__c='ENU' order by Sequence__c];
            }
            for (SO_Language_translation__mdt tran:translate)       {
                
                for (WC_SO_In_Waranty_OOW__mdt inoow:[select id, In_Warranty_Text__c,Translation_identifcation__c,
                                               Language__c,OOW_Text__c from WC_SO_In_Waranty_OOW__mdt where
                                                      Language__c=:tran.Language__c]){
                
                if (tran.Language__c==inoow.Language__c && c1.WC_Claim_Type__c!='CT90' ){
                    inwar=inoow.In_Warranty_Text__c;
                }
                else{
                    inwar=inoow.OOW_Text__c;
                }
                                                      }
                
                if (tran.Identifcation__c=='CCB_YOUR_BATCH_NUMBER'){
                    trans=string.valueof(c1.WC_Batch_Identification__c);
                    if(!string.isblank(trans) || !string.isempty(trans)){
                         orittext.ClaimerBatchIdentification=tran.Translation__c+ ' '+trans;
                    }
                    else {
                        orittext.ClaimerBatchIdentification=tran.Translation__c+ '';
                    }
                   
                }
                
                else if (tran.Identifcation__c=='CCB_YOUR_CLAIM_NUMBER'){
                    
                    trans=string.valueof(c1.WC_Claim_Id__c);
                    if (!string.isblank(trans) || !string.isempty(trans)){
                         orittext.ClaimerClaimIdentification=tran.Translation__c+ ' '+trans;
                    }
                    else {
                        orittext.ClaimerClaimIdentification=tran.Translation__c+ '';
                    }
                    
                    
                    
                }
                else if (tran.Identifcation__c=='CCB_YOUR_REFERENCE'){
                     trans=string.valueof(c1.WC_Your_Reference__c);
                    if (!string.isblank(trans) || !string.isempty(trans)){
                         orittext.ClaimerReference=tran.Translation__c+ ' '+trans;
                    }
                    else {
                        orittext.ClaimerReference=tran.Translation__c;
                    }
                    
                    
                }
                else if (tran.Identifcation__c=='CCB_OUR_CLAIM_NUMBER'){
                    trans=string.valueof(c1.Name);
                    if (!string.isblank(trans) || !string.isempty(trans)){
                         orittext.ClaimerIdentification=tran.Translation__c+ ' '+trans;
                    }
                    else {
                        orittext.ClaimerIdentification=tran.Translation__c;
                    }
                }
                else if (tran.Identifcation__c=='CCB_WARRANTY'){
                    orittext.Warranty=tran.Translation__c+ ''+ inwar;
                }
                
                else if (tran.DeveloperName=='Credit_Edifact' || tran.DeveloperName=='FOC_Edifact'){
                    orittext.EdifactReference=edifact;
                  }
                } 
            WC_Transaction_Type__c transtype=[select id  ,WC_Special_Account_Assignment__c 
                                              from WC_Transaction_Type__c where WC_Claim_Class__c=:c1.WC_Claim_Class__c and
                                              WC_Claim_type__c=:c1.WC_Claim_Type__c limit 1];
            if (transtype<> null){
               
                    oriit.SpecialAccountAssigment=transtype.WC_Special_Account_Assignment__c;
                }
            
            else{
                oriit.SpecialAccountAssigment='001';
            }
           
            
            ohi.DocumentType=doctyp;
            ohi.SalesOrganisation=salesorg;
            ohi.DistribuitionChannel=distrchan;
            ohi.Division=div;
            ohi.RequestDate=dateString;
            ohi.PurchaseNumber=purchno;
            ohi.PurchaseDate=dateString;
            ohi.PurchaseMethod=WC_ConstantHelper.Provider;
            ohi.OrderReason=WC_ConstantHelper.OrderReason;
            ohi.AssigmentNumber=purchno;
            
            if (c1.WC_Purchase_Date__c!=null){
                
               conspurdt=string.valueof(c1.WC_Purchase_Date__c)+timestr;
                
            }
            else {
                
                conspurdt=string.valueof(c1.WC_Derived_Purchase_Date__c)+timestr;
            }
            ohi.ConsumerPurchaseDate=conspurdt;
            
           List<WC_SalesOrderRequestWrapper.Item> ilist =new List<WC_SalesOrderRequestWrapper.Item>();
            
            for (String p:partnrol){
                
                if (p=='AG'){
                    WC_SalesOrderRequestWrapper.Item it1=new WC_SalesOrderRequestWrapper.Item();
                    it1.SoldTo=soldto; 
                    if (c1.WC_Exchange_Product_to_consumer__c==true){
                        it1.Name = c1.WC_Consumer_Name__c;
                        it1.Premise = c1.WC_Consumer_Address2__c;
                        it1.Street = c1.WC_Consumer_Address__c;
                        it1.region=c1.WC_Consumer_Region__c;
                        it1.district=c1.WC_Consumer_District__c;
                        it1.country=c1.WC_Consumer_Country__c;
                        it1.zip_code=c1.WC_Consumer_Zip_Code__c;
                        it1.city=c1.WC_Consumer_City__c;
                        it1.telephone=c1.WC_Consumer_Phone_Number__c;
                        it1.email=c1.WC_Consumer_EmailAddr__c;
                        it1.Language = c1.WC_RTA_Lang_cntct_person__c;
                        
                    }
                    ilist.add(it1);
                }
                
                else {
                    WC_SalesOrderRequestWrapper.Item it2=new WC_SalesOrderRequestWrapper.Item();
                    it2.ShipTo=ShipTo; 
                    
                    if (c1.WC_Exchange_Product_to_consumer__c==true ){
                        it2.Name = c1.WC_Consumer_Name__c;
                        it2.Premise = c1.WC_Consumer_Address2__c;
                        it2.Street = c1.WC_Consumer_Address__c;
                        it2.region=c1.WC_Consumer_Region__c;
                        it2.district=c1.WC_Consumer_District__c;
                        it2.country=c1.WC_Consumer_Country__c;
                        it2.zip_code=c1.WC_Consumer_Zip_Code__c;
                        it2.city=c1.WC_Consumer_City__c;
                        it2.telephone=c1.WC_Consumer_Phone_Number__c;
                        it2.email=c1.WC_Consumer_EmailAddr__c;
                        it2.Language = c1.WC_RTA_Lang_cntct_person__c;
                    }
                    ilist.add(it2);
                }
            }
            
            ohp.item=ilist;
           prodname=c1.WC_Exchange_by_Product__r.Name; 
            oriit.OrderLineNumber=WC_ConstantHelper.OrderLineNumber;
             if (!string.isempty(c1.WC_12_CN_Number__c) || !string.isblank(c1.WC_12_CN_Number__c)){
            mat=c1.WC_12_CN_Number__c;
            }
            else {
                mat='';
            }
            
            oriit.BasicMaterial=mat;
            oriit.Material=mat;
            oriit.Plant=plant;
            oriit.Quantity=WC_ConstantHelper.Quantity;
            oriit.SalesUnit=WC_ConstantHelper.SalesUnit;
            oriit.PurchaseNumber_C=purchc;
            oriit.PurchaseNumber_S=purchs;
            oriit.CurrencyValue=curency;
            oriit.InternalOrder=internalord;
            oriit.EanNumber=mat;
            
            
            oriit.OrderItemsTextIn=orittext;
            oii.item = new List<WC_SalesOrderRequestWrapper.Item_Y>();
            oii.item.add(oriit);
            ohi.OrderHeaderPartners=ohp;
            sOReqWrap.OrderHeader=ohi;
            sOReqWrap.OrderLine=oii;
            sOReqWrap.APIHeader=generateAPIHeader(c1.id,c1.WC_Claim_number__c,c1.WC_ClaimType__c);
            sOReqWrap.MessageSubject = WC_ConstantHelper.messagesubject;
            sOReqWrap.TransactionId = c1.id;
            requestBody = JSON.serialize(sOReqWrap,true); 
            
            
            
        }
        catch(exception e){
             System.debug('Error updating records: ' + e.getMessage() + e.getLineNumber());
                B2C_ErrorLoggerClass.ErrorLog log = new B2C_ErrorLoggerClass.ErrorLog();
                log.errorDescription = 'Error in Claim closure: ' + e.getMessage();
                log.messageBody = e.getCause() + lineNum + e.getLineNumber() + st + e.getStackTraceString();
                B2C_ErrorLoggerClass.addErrorLog(log);
        }
       
         return requestBody;
    }
    
    public static  WC_SalesOrderRequestWrapper.APIHeader generateAPIHeader(id recordid, string clnum,string cltype){
        WC_SalesOrderRequestWrapper.APIHeader soreq=new WC_SalesOrderRequestWrapper.APIHeader();  
        
        
       
            soreq.Provider = WC_ConstantHelper.Provider;
            soreq.Consumer = '';
            soreq.CorrelationId=recordid + system.now().format();
            
            soreq.RecordName=clnum;
            soreq.RecordId=recordid;
            soreq.ConsumerTimestamp=system.now().format();
            soreq.TestMode=system.label.Test_Mode;
            soreq.info1=cltype;
            soreq.info2='';
            soreq.info3 = ''  ;
        
        return soreq;
        
    }
    
}