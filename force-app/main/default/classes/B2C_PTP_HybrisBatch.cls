/**
* @Classname : B2C_PTP_HybrisPTRUpdate
* @Description :This class is used to create OfferLink by sending the request to Hybris (Async way)
* @Author: Nitesh Mishra
*/
global class B2C_PTP_HybrisBatch implements Database.Batchable<sObject> , Database.AllowsCallouts {
    public String query;  
    public list<String> queryID;
    public static string calloutError ;
    
    global B2C_PTP_HybrisBatch (list<String> queryIDList){
        //this.query = query;
        queryID = queryIDList;
        this.query='select id, OfferLink_Requested_Time__c,PTP_Hybris_Callout_Fail_Reason__c,Product_Assigned__c,Product_Test__r.Hybris_Discount__c,Locale__c, Hybris_Request_Count__c,Person_Account__r.UUID__c, Language__c,Product_Test__r.Product__r.Name,Email__c,status__C,Country_Admin_Action__c FROM Product_Test_Registration__c where id in: queryID ';  
        
    }
    global B2C_PTP_HybrisBatch (){
        //this.query = query;
        
    }
    global Database.QueryLocator start(Database.BatchableContext BC){
        string CountryAdminAction = 'Offerlink Requested';
        if(query == null){
            this.query='select id, OfferLink_Requested_Time__c,Product_Assigned__c,PTP_Hybris_Callout_Fail_Reason__c,Product_Test__r.Hybris_Discount__c,Locale__c, Hybris_Request_Count__c,Person_Account__r.UUID__c, Language__c,Product_Test__r.Product__r.Name,Email__c,status__C,Country_Admin_Action__c FROM Product_Test_Registration__c where Country_Admin_Action__c =: CountryAdminAction ';  
        }
        return Database.getQueryLocator(query);     
    }
    
    global void execute(Database.BatchableContext BC, List<Product_Test_Registration__c> records){
        try{
            boolean updatePTR = false;
            for(Product_Test_Registration__c rs : records){
                Datetime startDate = rs.OfferLink_Requested_Time__c;// Start date
                Datetime endDate = system.now();//End Date
                decimal decMinutes = 0;
                System.debug('endDate'+endDate );
                if(startDate != null && endDate != null){
                    decMinutes = ((endDate.getTime())/1000/60) - ((startDate.getTime())/1000/60);
                }
                
                System.debug('Minutes : '+decMinutes);
                if((decMinutes >= 240 &&  rs.Hybris_Request_Count__c < 3 &&  rs.Country_Admin_Action__c == 'Offerlink requested') || rs.Hybris_Request_Count__c == null ){
                    B2C_PTP_OfferLinkRegistration hybrisData = new B2C_PTP_OfferLinkRegistration ();
                    string BarearToken = hybrisData.getHybrisBearerToken(rs.Person_Account__r.UUID__c);
                    if(BarearToken != null && rs.Locale__c != null)
                    {
                        B2C_PTP_OfferLinkRegistration__c offerLinkSetting = B2C_PTP_OfferLinkRegistration__c.getInstance('B2C_PTP_OfferLinkSetting');
                        String countryCode = rs.Locale__c;
                        if(countryCode.contains('_')){
                            countryCode = countryCode.substringAfter('_');
                        }   
                        if(countryCode=='GB'){
                            countryCode='UK';
                        }
                        String getOfferLinkEndPointURL = 'https://'+ offerLinkSetting.B2C_PTP_Offerhostport__c +'/pilcommercewebservices/v2/'+ countryCode+offerLinkSetting.B2C_PTP_CountryExtension__C +'/promotions/createOfferLinkForPTP';
                        string getOfferLink = hybrisGenericCalloutMethodBatch(getOfferLinkEndPointURL ,'POST',rs,BarearToken,null,null,false,50000);
                        
                    }
                    if(calloutError != null){
                        rs.PTP_Hybris_Callout_Fail_Reason__c = calloutError;
                    }
                    rs.OfferLink_Requested_Time__c = system.now();
                    
                    if(rs.Hybris_Request_Count__c == null ){
                        rs.Hybris_Request_Count__c = 0; 
                    }
                    else{
                        rs.Hybris_Request_Count__c += 1;
                    }
                    
                    updatePTR = true;
                    
                }
                else if(decMinutes >= 240 &&  rs.Hybris_Request_Count__c >= 3 &&  rs.Country_Admin_Action__c == 'Offerlink requested'){
                    updatePTR = true;
                    rs.Country_Admin_Action__c = 'Offerlink Rejected';
                    //  rs.Hybris_Request_Count__c += 1;
                }
            }
            if(updatePTR)
                update records;
            system.debug('error'+ calloutError);
            calloutError = null;
            
        }
        catch(exception exp){
            system.debug(exp.getLineNumber());
            system.debug(exp.getMessage());
            system.debug(exp.getCause());
            string str = 'LineNumber:'+exp.getLineNumber() + 'Message:'+exp.getMessage();
            Product_Test_Registration__c errorUpdate = new Product_Test_Registration__c();
            errorUpdate.id = records[0].id;
            errorUpdate.PTP_Hybris_Callout_Fail_Reason__c = str;
            update errorUpdate;
            calloutError = null;
            
        }
    }
    global void finish(Database.BatchableContext BC){
        
        
    }
    // use to do hybris callout to get offerLink
    public string hybrisGenericCalloutMethodBatch(string endpointURL,string method,Product_Test_Registration__c lst,string barearTokenResponse, map<string, string> headers, string body,boolean actionType, integer timeOut){
        Product_Test_Registration__c PTRrecord = new Product_Test_Registration__c();
        string resBody = null;
        Http httpObj = new Http();    
        HttpRequest reqObj = new HttpRequest();
        if(headers != null){
            for(string headerKey : headers.keyset()){
                reqObj.setHeader(headerKey, headers.get(headerKey));
            }
        }
        reqObj.setEndpoint(endpointURL );
        reqObj.setMethod(method);
        reqObj.setTimeout(timeOut);
        system.debug('***actionType :'+actionType );
        if(actionType){
            system.debug('***actionType :'+actionType ); 
            //  reqObj.setHeader('Content-Type','application/json'); 
            reqObj.setHeader('Content-Length', '0'); 
        } 
        if(body != null){
            reqObj.setBody(body);
        }
        if(lst != null){
            String offerEmail;
            String offerUUID;
            String offerPTRID;
            String offerCountryISOCode;
            String offerProductCode;
            String offerptpDiscountPercentage;
            
            system.debug('***productCode :'+lst.Locale__c); 
            //system.debug('***productCode :'+OfferList.ptr ); 
            if(lst.Product_Assigned__c != null){
                offerProductCode = lst.Product_Assigned__c;   
            }
            else{
                offerProductCode = lst.Product_Test__r.Product__r.Name; 
            }
            
            offerUUID = lst.Person_Account__r.UUID__c;
            offerEmail = lst.Email__c;
            offerPTRID = lst.Id;
            offerCountryISOCode = lst.Locale__c;
            offerptpDiscountPercentage = lst.Product_Test__r.Hybris_Discount__c+'';
            system.debug('offerptpDiscountPercentage'+ offerptpDiscountPercentage);
            system.debug('lst.Product_Test__r.Hybris_Discount__c'+ lst.Product_Test__r.Hybris_Discount__c+'');
            if(offerptpDiscountPercentage.contains('.')){
                offerptpDiscountPercentage = offerptpDiscountPercentage.substringBefore('.');
            }  
            
            system.debug('offerptpDiscountPercentage'+ offerptpDiscountPercentage);
            if(offerCountryISOCode.contains('_')){
                offerCountryISOCode = offerCountryISOCode.substringAfter('_');
            }          
            reqObj .setHeader('Content-Type', 'application/x-www-form-urlencoded');
            //  reqObj .setHeader('Content-Type', 'application/x-www-form-urlencoded');
            reqObj .setHeader('Authorization', 'Bearer '+barearTokenResponse);
            
            // body = gen.getAsString();
            body = 'productCode='+EncodingUtil.urlEncode(offerProductCode,'UTF-8')+'&uuid='+EncodingUtil.urlEncode(offerUUID,'UTF-8')+'&emailId='+EncodingUtil.urlEncode(offerEmail,'UTF-8')+'&ptrId='+EncodingUtil.urlEncode(offerPTRID,'UTF-8')+'&countryIsoCode='+EncodingUtil.urlEncode(offerCountryISOCode,'UTF-8')+'&ptpDiscountPercentage='+EncodingUtil.urlEncode(offerptpDiscountPercentage,'UTF-8');
            
            //'{ "productCode" : "S5370/81", "uuid" : "b1f84025-3adc-4d17-affe-3dc067a6aa3f", "emailId" : "deepkumar.raithatha@wipro.com", "ptrId" : "a354E000000M3lmQAC", "countryIsoCode" : "US"}';
            //   String strBodyAddProduct = EncodingUtil.urlEncode(offerProductCode,'UTF-8');
            
            system.debug('***body :'+body ); 
            //  reqObj.setBody(strBodyAddProduct);
            reqObj.setBody(body); 
            reqObj.setHeader('Content-Length', '512'); 
            
        }
        //    system.debug('***body :'+body );        
        system.debug('***reqObj :'+reqObj.getBody());
        HttpResponse response = httpObj.send(reqObj);
        system.debug('***strResponse :'+response); 
        system.debug('***strResponse22 :'+response.getBody());
        
        if(response.getStatusCode() == 200 && response.getStatus() == 'OK'){
            resBody = response.getStatus();
            system.debug('***strAccessTokenResponse :'+resBody ); 
            
        }
        else {
            //log error over here 
            system.debug('error:'+response);
            B2C_PTP_HybrisBatch.calloutError = 'StatusCode:'+response.getStatusCode()+'status:'+response.getStatus() + 'body:'+response.getbody() ;
        }
        return resBody;
    }
    
}