/**
* @Classname : B2C_PTP_OfferLinkRegistration
* @Description : This class is used to create BearerToken by sending the request to Hybris
* @Author: Malathesh S Patil
*/
public class B2C_PTP_OfferLinkRegistration {
    
    public class AccessTokenWrapper{
        public String access_token;
        public String authorizationCode;
        
    }
    public class BearerTokenWrapper{
        public String access_token;   
    }
    public static B2C_PTP_OfferLinkRegistration__c offerLinkSetting = B2C_PTP_OfferLinkRegistration__c.getInstance('B2C_PTP_OfferLinkSetting');
   /* public void getHybrisAuthorizationCode(List<B2C_PTP_PTROverviewController.EnlistmentWrapper> lst){ 
        string  UUID;
          system.debug('lstsize'+lst.size());
         system.debug('lst'+lst);
        for(B2C_PTP_PTROverviewController.EnlistmentWrapper OfferList : lst){   
             system.debug('lstPerson_Account__c'+OfferList.ptr.Person_Account__c);
            UUID = OfferList.ptr.Person_Account__r.UUID__c;            
        }
        system.debug('uuid'+UUID);
		  String countryCode;
        if(lst.size()> 0){
                 countryCode = lst[0].ptr.Locale__c;
            }
            if(countryCode.contains('_')){
                countryCode = countryCode.substringAfter('_');
            }   
        HttpRequest req = new HttpRequest();
        if(offerLinkSetting != null){
            // Get Authorization Code
            String endpointURL = offerLinkSetting.B2C_PTP_OfferEndPointAuth__c+'dddd&uuid=' + UUID +'&client_id=' + offerLinkSetting.B2C_PTP_OfferClient_id__c + '&client_secret=' + offerLinkSetting.B2C_PTP_OfferClient_secret__c + '&type_name=user';      
            System.debug('endpointURL'+endpointURL);
            string getAuthCode = hybrisGenericCalloutMethod(endpointURL,'POST',null,null,null,null,false,50000);
            
            if(getAuthCode != null){
                AccessTokenWrapper authCodeResponse = (AccessTokenWrapper)JSON.deserialize(getAuthCOde ,AccessTokenWrapper.class);      
                //Get Access TOken
                String getTokenEndPointURL = offerLinkSetting.B2C_PTP_OfferEndPointAccess__c+ 'dddd&grant_type=authorization_code&&client_id=' + offerLinkSetting.B2C_PTP_OfferClient_id__c + '&client_secret=' + offerLinkSetting.B2C_PTP_OfferClient_secret__c + '&&code='+authCodeResponse.authorizationCode;
                string getAccessToken = hybrisGenericCalloutMethod(getTokenEndPointURL,'POST',null,null,null,null,false,50000);
                
                if(getAccessToken != null){
                    AccessTokenWrapper accessTokenResponse= (AccessTokenWrapper)JSON.deserialize(getAccessToken ,AccessTokenWrapper.class);//localeData.Country_Code__c+offerLinkSetting.B2C_PTP_CountryExtension__C                    
                    //Generate Bearer Token
                    String getBearerTokenPointURL = 'https://'+ offerLinkSetting.B2C_PTP_Offerhostport__c +'/'+offerLinkSetting.B2C_PTP_Offerwebroot__c +'/oauth/token?janrain='+accessTokenResponse.access_token+'&grant_type=janrain&client_id='+ offerLinkSetting.B2C_PTP_OfferBearer_Client_id__c +'&client_secret='+offerLinkSetting.B2C_PTP_OfferBearer_Client_secret__c;
                    string getBearerToken = hybrisGenericCalloutMethod(getBearerTokenPointURL ,'POST',null,null,null,null,true,50000);
                    system.debug('***getBearerToken :'+getBearerToken);
                    if(getBearerToken != null){
                        BearerTokenWrapper barearTokenResponse = (BearerTokenWrapper)JSON.deserialize(getBearerToken ,BearerTokenWrapper.class);                    
                        //Create OfferLink
                        String getOfferLinkEndPointURL = 'https://'+ offerLinkSetting.B2C_PTP_Offerhostport__c +'/pilcommercewebservices/v2/'+ countryCode+offerLinkSetting.B2C_PTP_CountryExtension__C +'/promotions/createOfferLinkForPTP';
                        string getOfferLink = hybrisGenericCalloutMethod(getOfferLinkEndPointURL ,'POST',lst,barearTokenResponse.access_token,null,null,false,50000);
                      //  AccessTokenWrapper offerLinkResponse = (AccessTokenWrapper)JSON.deserialize(getOfferLink ,AccessTokenWrapper.class);
                    }
                }
            }
        }
        
    } */
    
    //generic callout method for hybris
    public string hybrisGenericCalloutMethod(string endpointURL,string method,string barearTokenResponse, map<string, string> headers, string body,boolean actionType, integer timeOut){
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
     /*  if(lst != null){
            String offerEmail;
            String offerUUID;
            String offerPTRID;
            String offerCountryISOCode;
            String offerProductCode;
            String offerptpDiscountPercentage;
            for(B2C_PTP_PTROverviewController.EnlistmentWrapper OfferList : lst){  
                system.debug('***productCode :'+OfferList.ptr.Locale__c); 
                //system.debug('***productCode :'+OfferList.ptr ); 
                offerProductCode = OfferList.ptr.Product_Test__r.Product__r.Name;
                 offerUUID = OfferList.ptr.Person_Account__r.UUID__c;
                 offerEmail = OfferList.ptr.Email__c;
                 offerPTRID = OfferList.ptr.Id;
               // offerCountryISOCode = OfferList.ptr.Language__c;
               offerCountryISOCode = OfferList.ptr.Locale__c;
                offerptpDiscountPercentage = OfferList.ptr.Product_Test__r.Hybris_Discount__c+'';
            }
            if(offerCountryISOCode.contains('_')){
                offerCountryISOCode = offerCountryISOCode.substringAfter('_');
            }          
            reqObj .setHeader('Content-Type', 'application/x-www-form-urlencoded');
            reqObj .setHeader('Authorization', 'Bearer '+barearTokenResponse);
            JSONGenerator gen = JSON.createGenerator(true);
            gen.writeStartObject();
            gen.writeStringField('productCode',offerProductCode);
            gen.writeStringField('uuid',offerUUID);
            gen.writeStringField('emailId',offerEmail);
            gen.writeStringField('ptrId',offerPTRID);
            gen.writeStringField('countryIsoCode',offerCountryISOCode);
             gen.writeStringField('ptpDiscountPercentage',offerptpDiscountPercentage);
            gen.writeEndObject();               
           // body = gen.getAsString(); ptpDiscountPercentage
            body = 'productCode='+EncodingUtil.urlEncode(offerProductCode,'UTF-8')+'&uuid='+EncodingUtil.urlEncode(offerUUID,'UTF-8')+'&emailId='+EncodingUtil.urlEncode(offerEmail,'UTF-8')+'&ptrId='+EncodingUtil.urlEncode(offerPTRID,'UTF-8')+'&countryIsoCode='+EncodingUtil.urlEncode(offerCountryISOCode,'UTF-8')+'&ptpDiscountPercentage='+EncodingUtil.urlEncode(offerptpDiscountPercentage,'UTF-8');
            
            //'{ "productCode" : "S5370/81", "uuid" : "b1f84025-3adc-4d17-affe-3dc067a6aa3f", "emailId" : "deepkumar.raithatha@wipro.com", "ptrId" : "a354E000000M3lmQAC", "countryIsoCode" : "US"}';
         //   String strBodyAddProduct = EncodingUtil.urlEncode(offerProductCode,'UTF-8');
            
            system.debug('***body :'+body ); 
          //  reqObj.setBody(strBodyAddProduct);
           reqObj.setBody(body); 
            reqObj.setHeader('Content-Length', '512'); 
            
        }  */  
    //    system.debug('***body :'+body );        
        system.debug('***reqObj :'+reqObj.getBody());
        HttpResponse response = httpObj.send(reqObj);
        system.debug('***strResponse :'+response); 
        system.debug('***strResponse22 :'+response.getBody());
        
        if(response.getStatusCode() == 200 && response.getStatus() == 'OK'){
            resBody = response.getBody();
            system.debug('***strAccessTokenResponse :'+resBody ); 
            
        }
        else {
            //log error over here 
            system.debug('error:'+response); 
            B2C_PTP_HybrisBatch.calloutError = 'StatusCode:'+response.getStatusCode()+'status:'+response.getStatus() + 'body:'+response.getbody() ;
        }
        return resBody;
    }
    
     // This method use  to get the BearerToken from hybris 
     public string getHybrisBearerToken(string getUUID){ 
         string  UUID;
         if(getUUID == null){
              UUID = offerLinkSetting.B2C_PTP_UUID__c;
         }
         else{
             UUID = getUUID;
         }
             
       string returnValue ; 
        HttpRequest req = new HttpRequest();
        if(offerLinkSetting != null){
            // Get Authorization Code
            String endpointURL = offerLinkSetting.B2C_PTP_OfferEndPointAuth__c+'&uuid=' + UUID +'&client_id=' + offerLinkSetting.B2C_PTP_OfferClient_id__c + '&client_secret=' + offerLinkSetting.B2C_PTP_OfferClient_secret__c + '&type_name=user';      
            System.debug('endpointURL'+endpointURL);
            string getAuthCode = hybrisGenericCalloutMethod(endpointURL,'POST',null,null,null,false,50000);
            
            if(getAuthCode != null){
                AccessTokenWrapper authCodeResponse = (AccessTokenWrapper)JSON.deserialize(getAuthCOde ,AccessTokenWrapper.class);      
                //Get Access TOken
                String getTokenEndPointURL = offerLinkSetting.B2C_PTP_OfferEndPointAccess__c+'&grant_type=authorization_code&&client_id=' + offerLinkSetting.B2C_PTP_OfferClient_id__c + '&client_secret=' + offerLinkSetting.B2C_PTP_OfferClient_secret__c + '&&code='+authCodeResponse.authorizationCode;
                string getAccessToken = hybrisGenericCalloutMethod(getTokenEndPointURL,'POST',null,null,null,false,50000);
				system.debug('getTokenEndPointURL');                
                if(getAccessToken != null){
                    AccessTokenWrapper accessTokenResponse= (AccessTokenWrapper)JSON.deserialize(getAccessToken ,AccessTokenWrapper.class);                    
                    //Generate Bearer Token
                    String getBearerTokenPointURL = 'https://'+ offerLinkSetting.B2C_PTP_Offerhostport__c +'/'+offerLinkSetting.B2C_PTP_Offerwebroot__c +'/oauth/token?janrain='+accessTokenResponse.access_token+'&grant_type=janrain&client_id='+ offerLinkSetting.B2C_PTP_OfferBearer_Client_id__c +'&client_secret='+offerLinkSetting.B2C_PTP_OfferBearer_Client_secret__c;
                    string getBearerToken = hybrisGenericCalloutMethod(getBearerTokenPointURL ,'POST',null,null,null,true,50000);
                    system.debug('***getBearerToken :'+getBearerToken);
                    if(getBearerToken != null){
                         BearerTokenWrapper barearTokenResponse = (BearerTokenWrapper)JSON.deserialize(getBearerToken ,BearerTokenWrapper.class);       
                    returnValue = barearTokenResponse.access_token;
                    }
                   
                   
                }
            }
        }
        return returnValue;
    } 
    
    // This method use  to get the product stock from hybris 
    public  string hybrisProductCount(string productTestID,string LocaleID){
        // B2C_PTP_HybrisSetting__c hybrisSetting = B2C_PTP_HybrisSetting__c.getInstance('HybrisSetting');
        string BarearToken =getHybrisBearerToken(null);
        system.debug('BarearToken'+BarearToken);
         system.debug('productTestID'+productTestID);
          map<string, string> restHeader = new  map<string, string>();
			//  restHeader.put('Content-Type', 'application/json');
			  restHeader.put('Authorization', 'Bearer '+BarearToken);
        string productCount ='Product not found';
        string productStockStatus ='Product not found';
        if(BarearToken != 'false' && BarearToken != null){
              string productCode = [select id ,name,productCode from Product2 where id =:productTestID limit 1].name;
           // productCode='SC1993_00';      stockLevelStatus    
            Locale__c localeData= [select name, SFDC_Language_ID__c,Country_Code__c from Locale__c where id =: LocaleID];
            productCode = productCode.replace('/', '_');
            if(localeData.Country_Code__c=='GB'){
                localeData.Country_Code__c='UK';
            }
	      //  String endPointForProductCount ='https://'+ offerLinkSetting.B2C_PTP_Offerhostport__c +'/'+offerLinkSetting.B2C_PTP_Stockwebroot__c+'/v2/'+localeData.Country_Code__c+offerLinkSetting.B2C_PTP_CountryExtension__C+'/products/'+productCode+'/stock?location='+localeData.Country_Code__c+'&lang='+localeData.SFDC_Language_ID__c;
            	        String endPointForProductCount ='https://'+ offerLinkSetting.B2C_PTP_Offerhostport__c +'/'+offerLinkSetting.B2C_PTP_Stockwebroot__c+'/v2/'+localeData.Country_Code__c+offerLinkSetting.B2C_PTP_CountryExtension__C+'/products/'+productCode+'/stock?location='+localeData.Country_Code__c;

            string productStckBody = hybrisGenericCalloutMethod(endPointForProductCount ,'GET',null,restHeader,null,False,50000);
          
            if(productStckBody != null){
                system.debug('***strAccessTokenResponse :'+productStckBody);
                JSONParser parser = JSON.createParser(productStckBody );
                while (parser.nextToken() != null) {
                    if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && 
                        (parser.getText() == 'stockLevel')) {
                             parser.nextToken();
                             productCount =parser.getText();
                             
                        }
                     if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && 
                        (parser.getText() == 'stockLevelStatus')) {
                             parser.nextToken();
                             productStockStatus =parser.getText();
                             
                        }
                }
                system.debug('productCount=' + productCount);
            }
            else{
                productCount = 'Product not found';
            }
            if(productStockStatus == 'outOfStock'){
                productCount = '0';
            }
        system.debug('count'+productCount);
			       }
        return productCount ;
    }
}