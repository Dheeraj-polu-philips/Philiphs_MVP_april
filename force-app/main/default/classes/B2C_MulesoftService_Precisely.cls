/**
@Classname :       B2C_MulesoftService_Precisely 
@Description :     AutoComplete the Address using Precisely API
@Author:           Vedha Shanmugasundaram
@created Date:    15/01/2024

@Description :     Street House Number format using custom settings US : 3051131
@Author:           Vedha Shanmugasundaram
@LastModifiedDate : 18/03/2024

@Description :     Precisely address validation auto populate incorrect values.
@Author:           Vedha Shanmugasundaram
@LastModifiedDate : 03/06/2024 

@Description :     Precisely address validation return List Index out bound 0 exception.
@Author:           Vedha Shanmugasundaram
@LastModifiedDate : 22/07/2024 

@Description :     PIL : [Technical] Invalid Search Postal Code Message -3390192.
@Author:           Vedha Shanmugasundaram
@LastModifiedDate : 20/09/2024 

**/
public class B2C_MulesoftService_Precisely {
    
    public static Map<String, B2C_Mulesoft_Setting__mdt> mapMulesoftSetting = B2C_Mulesoft_Setting__mdt.getAll();//all integration related details
    public static String uuid_CORRELATION;
    public static final string HOME_ADDRESS = 'Home Address';
    public static final string MAILING_ADDRESS = 'Mailing Address';
    public static final string SHIPPING_ADDRESS = 'Shipping Address';
    public static final string BILLING_ADDRESS = 'Billing Address';
    public static final string ALTERNATE_ADDRESS = 'Alternate Address';
    public static Boolean Housestreet=false;
    public static Boolean Streethouse=false;
    
    /**** generate accessToken ****/
    public Static String getaccessToken(){
        
        String access_token_url          = mapMulesoftSetting.get('access_token_url').Value__c;
        String precisely_client_id       = mapMulesoftSetting.get ('precisely_client_id').Value__c;
        String precisely_client_secret   = mapMulesoftSetting.get( 'precisely_client_secret').Value__c;
        String precisely_scope           = mapMulesoftSetting.get( 'precisely_scope').Value__c;
        Map<String, Object> results = new  Map<String, Object>();
        HttpRequest request = new HttpRequest();         
        request.setEndpoint(access_token_url);
        request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        
        String body =   'grant_type=client_credentials'+
            '&client_id='       + EncodingUtil.urlEncode(precisely_client_id,'UTF-8') +
            '&client_secret='   + EncodingUtil.urlEncode(precisely_client_secret,'UTF-8') +
            '&scope='           + EncodingUtil.urlEncode(precisely_scope,'UTF-8');
        
        request.setBody(body);
        request.setMethod('POST');
        
        Http http = new Http();
        HTTPResponse response = http.send(request);
        if(response.getStatusCode() == 200) {
            results = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            return String.valueOf(results.get('access_token'));            
        }
        else{
            return  String.valueOf(results.get('error'));
        }
    }
    
    /**** generate JSON body ****/
    public Static string generateJSONbody( String AccCountryName, String AccountPostalCode, String searchInput, String recordId, String AccCity,String Accstreet){
        Blob uuidb = Crypto.GenerateAESKey(128);
        String uuidh = EncodingUtil.ConvertTohex(uuidb);
        uuid_CORRELATION = uuidh.SubString(0,8)+ '-' + uuidh.SubString(8,12) + '-' + uuidh.SubString(12,16) + '-' + uuidh.SubString(16,20) + '-' + uuidh.substring(20);
        
        B2C_PreciselyRequestWrapper reqWrp = new B2C_PreciselyRequestWrapper();        
        B2C_PreciselyRequestWrapper.APIHeader apiHd = new B2C_PreciselyRequestWrapper.APIHeader();
        B2C_PreciselyRequestWrapper.address addwrp = new B2C_PreciselyRequestWrapper.address();
        
        apiHd.correlationId = uuid_CORRELATION;
        apiHd.recordName = '';
        apiHd.recordId = recordId != null && recordId != '' ? recordId :'';
        apiHd.consumer = 'XCare';
        apiHd.provider = 'Precisely';
        apiHd.consumerTimestamp = system.now();
        apiHd.testMode = 'N';
        apiHd.info1 = '';
        apiHd.info2 = '';
        apiHd.info3 = '';        
        reqWrp.APIHeader = apiHd; 
        
        addwrp.country =  AccCountryName != null ? AccCountryName : '' ;
        addwrp.postalCode =  AccountPostalCode != null ? AccountPostalCode : '';
        addwrp.searchInput = searchInput != null ||  searchInput != '' ? searchInput : '';
        addwrp.city= AccCity != null ? AccCity : '' ;
        addwrp.street =  Accstreet != null ? Accstreet : '' ;
        reqWrp.address = addwrp;
        
        String jsonBody = json.serialize(reqWrp);
        return jsonBody;
    }
    
    /*** get ISO code   ***/
    public Static string getISOCode(String AccCountryName){
        if( AccCountryName == System.Label.B2C_KoreaCountryName_SF){
            AccCountryName = System.Label.B2C_KoreaCountryName_Trillium ;
        }
        
        B2C_Precisely_ISOCode__c mappingRecords = B2C_Precisely_ISOCode__c.getValues(AccCountryName); 
        
        if(mappingRecords != null){            
            String CountryISO = mappingRecords.ISO_Code__c;        
            return CountryISO;      
        } else{
            return null;
        }        
    }
    
    /**** Request to Mulesoft ****/
    @AuraEnabled(cacheable=true)
    public static B2C_PreciselyResponseWrapper calloutToMulesoft(String AccCountryName, String AccPostalCode , String searchInput, String recordId, String AccCity, String AccStreet) {       
        HTTPResponse res;
        HttpRequest req = new HttpRequest();
        String getCountryISO;        
        String strBody , endpointURL , tokenAccess;  
        B2C_PreciselyResponseWrapper resWrp = new B2C_PreciselyResponseWrapper();          
        
        if(AccCountryName != null && AccCountryName != ''){
            getCountryISO = getISOCode(AccCountryName);			
        }       
        
        try {  
            endpointURL = mapMulesoftSetting.get('precisely_address_complete_url').Value__c;
            tokenAccess = B2C_MulesoftService_Precisely.getaccessToken();
            if(tokenAccess != 'Invalid token'  && AccPostalCode != null && AccPostalCode != '' && getCountryISO != null && getCountryISO != ''){
                strBody = generateJSONbody(getCountryISO,AccPostalCode,searchInput,recordId,AccCity,AccStreet);
                req.setEndpoint(endpointURL);
                req.setMethod('POST');
                req.setHeader('X-Correlation-ID',uuid_CORRELATION);
                req.setHeader('Content-Type', 'application/json');                
                req.setHeader('Authorization', 'Bearer ' + tokenAccess);             
                req.setTimeout(120000);
                req.setBody(strBody);
                
                Http http = new Http();                
                res = http.send(req);
                system.debug('res:'+res);
                resWrp = (B2C_PreciselyResponseWrapper) System.JSON.deserialize(res.getBody(), B2C_PreciselyResponseWrapper.class);
            }else{
                system.debug('get_mulesoftCallout Invalid Token'); 
            }
        }
        catch (Exception e) {
            system.debug('get_mulesoftCallout'+ ' getTokenaccess: ' + e.getLineNumber() + e.getMessage());
        }
        return resWrp;      
    }  
    
    /**** Address Resp from Mulesoft and Req 2nd callout ****/
    public static List<Object> getlocationlst(B2C_PreciselyResponseWrapper resWrp, String AccCountryName, String AccPostalCode , String recordId, String AccCity, String AccStreet){
        List<Object> locationLst = new List<Object>();
        try { 
            system.debug('resWrp'+resWrp);
            if(resWrp.location != null && resWrp.location.size()>0 && resWrp.location[0].address.postalCode != null )
            { 
                if((resWrp.location[0].address.postalCode).replace(' ','') == AccPostalCode){ // UK - post code with space 
                    
                    locationLst.add(resWrp.location[0].address);           
                } else if(resWrp.location[0].address.country == System.Label.B2C_JapanSFISO && //'JPN' - post code with (-)
                          AccPostalCode.substring(0, 3) + '-' + AccPostalCode.substring(3) == resWrp.location[0].address.postalCode)
                {
                    locationLst.add(resWrp.location[0].address);                    
                } else if(resWrp.location[0].address.postalCode == AccPostalCode){  // without any difference in post code b/w input and Resp 
                    
                    locationLst.add(resWrp.location[0].address); 
                } else { 													//if Pincode is not matched, make an another callout
                    string searchInput = AccPostalCode;  
                    Integer callouts = Limits.getCallouts();
                    if(callouts == 2)
                    {   
                        locationLst = mulesoftResponse( AccCountryName, AccPostalCode , searchInput, recordId, AccCity,  AccStreet);                    
                    }
                }
            }else if(resWrp.errorDetails != null && resWrp.errorDetails.size()>0){
                locationLst.add(resWrp.errorDetails);  
            } 
            else {
                system.debug('location is empty');
            }
        }
        catch (Exception e) {
            throw new AuraHandledException(e.getLineNumber() + e.getMessage());
        }
        return locationLst;
    }
    
    /**** Country & Pincode Search Resp from Mulesoft ****/
    @AuraEnabled(cacheable=true)
    public static List<Object> mulesoftResponse(String AccCountryName, String AccPostalCode , String searchInput, String recordId, String AccCity, String AccStreet) {       
        
        B2C_PreciselyResponseWrapper resWrp = new B2C_PreciselyResponseWrapper();          
        List<Object> locationLst = new List<Object>();  
        String AccPostcode;
        if(AccPostalCode != null && AccPostalCode != '' && AccPostalCode != 'undefined' && AccCountryName != null && AccCountryName != '' && AccCountryName != 'undefined'){
            if(AccPostalCode.contains('-') && AccCountryName=='United States'){
                List<String> valueStrList = AccPostalCode.split('-');
                AccPostcode = valueStrList[0];
            }else{ 
                AccPostcode = AccPostalCode;
            }
            resWrp = calloutToMulesoft( AccCountryName, AccPostcode , searchInput, recordId, AccCity,  AccStreet);            
            locationLst = getlocationlst(resWrp,AccCountryName, AccPostcode, recordId, AccCity,  AccStreet);
        }
        return locationLst;
    }  
    
    /**** Street & City search Resp ****/
    @AuraEnabled(cacheable=true)
    public static List<String> autoCompleteResponse(String AccCountryName, String AccPostalCode , String searchInput, String recordId, String AccCity, String AccStreet, Boolean iscitysearch) {       
        
        B2C_PreciselyResponseWrapper resWrp = new B2C_PreciselyResponseWrapper();          
        List<String> StreetLst = new List<String>();
        
        try { 
            AccCity = (AccCity == ' ' || AccCity == ',' || AccCity == '.'  )   ? '' : AccCity;    
            AccStreet = (AccStreet == ' ' || AccStreet == ',' || AccStreet == '.'  )   ? '' : AccStreet; 
            if(AccPostalCode != null && AccPostalCode != '' && AccPostalCode != 'undefined' 
               && AccCountryName != null && AccCountryName != '' && AccCountryName != 'undefined'
               && (AccCity != '' || AccStreet != '')){
                   resWrp = calloutToMulesoft( AccCountryName, AccPostalCode ,  searchInput, recordId, AccCity,  AccStreet);                      
                   if(resWrp.location != null){ 
                       for(B2C_PreciselyResponseWrapper.Location loc: resWrp.location){
                           String StreetName = loc.address.street;
                           String CityName = loc.address.city;
                           if(!iscitysearch && AccStreet != null && AccStreet !='' && StreetName.Contains(AccStreet) && CityName.Contains(AccCity) ){
                               StreetLst.add(loc.address.street);                        
                           }                    
                           if(iscitysearch && (AccCity != null && AccCity != '') && CityName.Contains(AccCity) ){
                               StreetLst.add(loc.address.city);
                           }                    
                       } 
                   }
               }
        }
        catch (Exception e) {      
            throw new AuraHandledException(e.getLineNumber() +  e.getMessage());
        }       
        return StreetLst;
    }   
    
    /*** Save Address ***/
    @AuraEnabled
    public static boolean getSaveAddress(String recordId, String addresstobeSaved, String accCountryCode , String accPincode ,String accStateCode, String accCity , String accStreet, String houseNumber , String accBorough ,  String countryName , String apartmentName){
        system.debug('apartmentName'+apartmentName);
        List<String> LstofAddress = addresstobeSaved != null ?addresstobeSaved.Split(','): null;         
        Account saveAccAddress = new Account(Id=recordId);
        apartmentName = apartmentName != null && apartmentName != '' ? apartmentName : '';
        Housestreet = false;
        Streethouse = false;
        boolean isSuccess;
        
        //Fetch the format of street from custom settings :  US : 3051131
        List<B2C_Trillium_HouseNumStreet__c> HouseStreetformat = B2C_Trillium_HouseNumStreet__c.getAll().values();
        List<B2C_Trillium_StreetHouseNum__c> StreetHouseformat = B2C_Trillium_StreetHouseNum__c.getAll().values();
        for(B2C_Trillium_HouseNumStreet__c alias:HouseStreetformat)
        {
            if(alias.country__c== accCountryCode ) 
            {
                Housestreet=true;
                break;
            }
        }
        if(Housestreet==false)
        {
            for(B2C_Trillium_StreetHouseNum__c alias:StreetHouseformat)
            {
                if(alias.country__c== accCountryCode ) 
                {
                    Streethouse=true;
                    break;
                }
            }   
        }        
        try{
            
            //Copy to Home Address
            if(LstofAddress != null && LstofAddress.contains(HOME_ADDRESS)){
                saveAccAddress.PersonOtherCountryCode = accCountryCode;                
                if(accCountryCode == 'BR' && accPincode != ''){
                    saveAccAddress.PersonOtherPostalCode  = accPincode.substring(0, 5) + '-' + accPincode.substring(5);
                }else{
                    saveAccAddress.PersonOtherPostalCode = accPincode;
                }
                saveAccAddress.PersonOtherStateCode = accStateCode;
                
                saveAccAddress.PersonOtherCity = accCity; 
                
                if(accStreet != Null && accStreet != '')
                {   //acct.ShippingStreet = this.Street;
                    if(houseNumber != Null && houseNumber != '' )
                    {
                        if(Streethouse==true){
                            saveAccAddress.PersonOtherStreet = accStreet + ' ' +houseNumber;
                        }
                        else if(Housestreet==true){
                            if(apartmentName != null){
                                saveAccAddress.PersonOtherStreet = houseNumber+ ' '+accStreet + ' '+ apartmentName;
                            }else {
                                saveAccAddress.PersonOtherStreet = houseNumber+ ' '+accStreet;
                            }
                        }
                        // Seperate steet and hno
                        saveAccAddress.Home_Street__c = accStreet;
                        saveAccAddress.Home_House_Number__c = houseNumber;
                        saveAccAddress.B2C_Home_Appartment__c = apartmentName != null ? apartmentName : '';
                        saveAccAddress.Validated_Home_Address__c = true;				
                    } 
                    else{
                        saveAccAddress.PersonOtherStreet = accStreet+' '+ apartmentName;
                        saveAccAddress.Home_Street__c = accStreet;
                        saveAccAddress.B2C_Home_Appartment__c = apartmentName != null ? apartmentName : '';
                        saveAccAddress.Validated_Home_Address__c = false;
                    }
                }else{
                    saveAccAddress.PersonOtherStreet = houseNumber + ''+apartmentName;
                    saveAccAddress.Home_Street__c = accStreet;
                    saveAccAddress.Home_House_Number__c = houseNumber+ ''+apartmentName;
                    saveAccAddress.B2C_Home_Appartment__c = apartmentName != null ? apartmentName : '';
                    saveAccAddress.Validated_Home_Address__c = false;
                } 
                
                saveAccAddress.Township_Borough_Municipality__c = accBorough;
                saveAccAddress.TempHomeSplitCheck__c = true;
                isSuccess = true;
            }
            //Copy to Mailing Address
            if(LstofAddress != null && LstofAddress.contains(MAILING_ADDRESS)){
                saveAccAddress.PersonMailingCountryCode = accCountryCode;
                if(accCountryCode == 'BR' && accPincode != ''){
                    saveAccAddress.PersonMailingPostalCode  = accPincode.substring(0, 5) + '-' + accPincode.substring(5);
                }else{
                    saveAccAddress.PersonMailingPostalCode = accPincode;
                }
                saveAccAddress.PersonMailingStateCode = accStateCode;
                saveAccAddress.PersonMailingCity = accCity;
                
                if(accStreet != Null && accStreet != '')
                {   //acct.ShippingStreet = this.Street;
                    if(houseNumber != Null && houseNumber != '')
                    {      
                        if(Streethouse==true)
                        {
                            saveAccAddress.PersonMailingStreet = accStreet+ ' ' +houseNumber;
                        }
                        else if(Housestreet==true)
                        {
                            if(apartmentName != null){
                                saveAccAddress.PersonMailingStreet = houseNumber+ ' '+accStreet + ' '+ apartmentName;
                            }else {
                                saveAccAddress.PersonMailingStreet = houseNumber+ ' '+accStreet;
                            }
                        }
                        // Seperate steet and hno
                        saveAccAddress.Mailing_Street__c = accStreet;
                        saveAccAddress.Mailing_House_Number__c = houseNumber;
                        saveAccAddress.B2C_Mailling_Appartment__c = apartmentName != null ? apartmentName : '';
                        saveAccAddress.Validated_Mailing_Address__c = true;
                    }      
                    else      
                    {
                        saveAccAddress.PersonMailingStreet = accStreet+' '+ apartmentName;  
                        saveAccAddress.Mailing_Street__c = accStreet;   
                        saveAccAddress.B2C_Mailling_Appartment__c = apartmentName != null ? apartmentName : '';
                        saveAccAddress.Validated_Mailing_Address__c = false;				
                    }
                }
                else
                {   	
                    saveAccAddress.PersonMailingStreet = houseNumber+ ''+apartmentName;
                    saveAccAddress.Mailing_Street__c = accStreet; 
                    saveAccAddress.Mailing_House_Number__c = houseNumber+ ''+apartmentName;
                    saveAccAddress.B2C_Mailling_Appartment__c = apartmentName;
                    saveAccAddress.Validated_Mailing_Address__c = false;
                } 
                saveAccAddress.TempMailingSplitCheck__c = true;
                isSuccess = true;
            }
            //Copy to Billing Address
            if(LstofAddress != null && LstofAddress.contains(BILLING_ADDRESS)){
                saveAccAddress.BillingCountryCode = accCountryCode;                
                if(accCountryCode == 'BR' && accPincode != ''){
                    saveAccAddress.BillingPostalCode  = accPincode.substring(0, 5) + '-' + accPincode.substring(5);
                }else{
                    saveAccAddress.BillingPostalCode = accPincode;
                }
                saveAccAddress.BillingStateCode = accStateCode;    
                saveAccAddress.BillingCity = accCity; 
                
                if(accStreet != null && accStreet != '')
                {   
                    if(houseNumber != null && houseNumber != '')
                    {
                        if(Streethouse==true)
                        {
                            saveAccAddress.BillingStreet = accStreet+ ' ' +houseNumber;
                        }
                        else if(Housestreet==true)
                        {
                            if(apartmentName != null){
                                saveAccAddress.BillingStreet = houseNumber+ ' '+accStreet + ' '+ apartmentName;
                            }else {
                                saveAccAddress.BillingStreet = houseNumber+ ' '+accStreet;
                            }
                        }
                        saveAccAddress.Billing_Street__c = accStreet;
                        saveAccAddress.Billing_House_Number__c = houseNumber;
                        saveAccAddress.B2C_Billing_Appartment__c = apartmentName != null ? apartmentName : '';
                        saveAccAddress.Validated_Billing_Address__c = true;
                    }else           
                    {       
                        saveAccAddress.BillingStreet = accStreet+' '+ apartmentName;
                        saveAccAddress.Billing_House_Number__c  = houseNumber;
                        saveAccAddress.B2C_Billing_Appartment__c = apartmentName != null ? apartmentName : '';
                        saveAccAddress.Validated_Billing_Address__c = false;
                    }
                }else
                {   
                    saveAccAddress.BillingStreet = houseNumber+ '' +apartmentName;
                    saveAccAddress.Billing_Street__c = accStreet;
                    saveAccAddress.Billing_House_Number__c  = houseNumber+ '' +apartmentName;
                    saveAccAddress.B2C_Billing_Appartment__c = apartmentName;
                    saveAccAddress.Validated_Billing_Address__c = false;
                } 
                saveAccAddress.Billing_Township_Borough_Municipality__c = accBorough;  
                saveAccAddress.TempBillingSplitCheck__c = true;
                isSuccess = true;
            }
            //Copy to Shipping Address
            if(LstofAddress != null && LstofAddress.contains(SHIPPING_ADDRESS)){
                saveAccAddress.ShippingCountryCode = accCountryCode;                
                if(accCountryCode == 'BR' && accPincode != ''){
                    saveAccAddress.ShippingPostalCode  = accPincode.substring(0, 5) + '-' + accPincode.substring(5);
                }else{
                    saveAccAddress.ShippingPostalCode = accPincode;
                }
                saveAccAddress.ShippingStateCode = accStateCode;
                saveAccAddress.ShippingCity = accCity; 
                
                if(accStreet != Null && accStreet != '')
                {   
                    if(houseNumber != Null && houseNumber != '')
                    {
                        if(Streethouse==true)
                        {
                            saveAccAddress.ShippingStreet = accStreet + ' ' +houseNumber;
                        }
                        else if(Housestreet==true)
                        {
                            if(apartmentName != null){
                                saveAccAddress.ShippingStreet = houseNumber+ ' '+accStreet + ' '+ apartmentName;
                            }else {
                                saveAccAddress.ShippingStreet = houseNumber+ ' '+accStreet;
                            }
                        }
                        else{
                            saveAccAddress.ShippingStreet = accStreet; 
                        }                        
                        saveAccAddress.Shipping_House_Number__c = houseNumber;
                        saveAccAddress.B2C_Shipping_Appartment__c = apartmentName != null ? apartmentName : '';
                        saveAccAddress.Validated_Shipping_Address__c = True;                        
                    }
                    else
                    {
                        saveAccAddress.ShippingStreet = accStreet+' '+ apartmentName;
                        saveAccAddress.Shipping_Street__c = accStreet;
                        saveAccAddress.B2C_Shipping_Appartment__c = apartmentName != null ? apartmentName : '';
                        saveAccAddress.Validated_Shipping_Address__c = false;
                    }       
                }
                else
                {  
                    saveAccAddress.ShippingStreet = houseNumber+ '' +apartmentName;
                    saveAccAddress.Shipping_Street__c = accStreet;
                    saveAccAddress.Shipping_House_Number__c = houseNumber+ '' +apartmentName;
                    saveAccAddress.B2C_Shipping_Appartment__c = apartmentName;
                    saveAccAddress.Validated_Shipping_Address__c = false;
                    
                }                 
                saveAccAddress.Shipping_Township_Borough_Municipality__c = accBorough;                
                saveAccAddress.TempShippingSplitCheck__c = true;
                isSuccess = true;
            }
            //Copy to Alternate Address
            if(LstofAddress != null && LstofAddress.contains(ALTERNATE_ADDRESS)){
                saveAccAddress.Alternate_Country__c = countryName; //AccCountryCode;
                if(accCountryCode == 'BR' && accPincode != ''){
                    saveAccAddress.Alternate_Zip_Postal_Code__c  = accPincode.substring(0, 5) + '-' + accPincode.substring(5);
                }else{
                    saveAccAddress.Alternate_Zip_Postal_Code__c = accPincode;
                }
                saveAccAddress.Alternate_State__c = accStateCode; 
                saveAccAddress.Alternate_City__c = accCity;
                saveAccAddress.Alternate_County__c = accCity;
                
                if(accStreet != Null && accStreet != '')
                {   //acct.ShippingStreet = this.Street;
                    if(houseNumber != Null && houseNumber != '')
                    {
                        if(Streethouse==true)
                        {
                            saveAccAddress.Alternate_Street__c = accStreet + ' ' +houseNumber;
                        }
                        else if(Housestreet==true)
                        {
                            if(apartmentName != null){
                                saveAccAddress.Alternate_Street__c = houseNumber+ ' '+accStreet + ' '+ apartmentName;
                            }else {
                                saveAccAddress.Alternate_Street__c = houseNumber+ ' '+accStreet;
                            }
                        }
                        //seperate fields for street and hno
                        saveAccAddress.Alternate_Street__c=  accStreet+ '' +apartmentName;
                        saveAccAddress.Alternate_House_Number__c = houseNumber;
                        saveAccAddress.B2C_Alternate_Appartment__c = apartmentName != null ? apartmentName : '';
                    }
                    else
                    {
                        saveAccAddress.Alternate_Street__c = accStreet+' '+ apartmentName;
                        saveAccAddress.Alternate_House_Number__c = houseNumber;
                        saveAccAddress.B2C_Alternate_Appartment__c = apartmentName != null ? apartmentName : '';
                    }       
                }
                else{
                    saveAccAddress.Alternate_Street__c = accStreet;
                    saveAccAddress.Alternate_House_Number__c = houseNumber+ '' +apartmentName;
                    saveAccAddress.B2C_Alternate_Appartment__c = apartmentName;
                }
                saveAccAddress.Alternate_Township_Borough_Municipality__c = accBorough;                       
                isSuccess = true;
            }
            if(LstofAddress != null && isSuccess){
                update saveAccAddress;
            }
        }
        catch (Exception e) {
            isSuccess = false;
            throw new AuraHandledException(e.getMessage());
        }
        return isSuccess;
    }        
    
    
    /*** create ErrorLog ***/
    @AuraEnabled
    public static boolean createErrorLog(String source , String msgBody , String errStatus , String errDesc){
        boolean iserrLogRec=False;
        if(!errDesc.contains('Invalid Search Postal Code')){
            Error_Log__c errLogRec = new Error_Log__c(Source__c = source, Message_Body__c = msgBody, Error_Status__c = errStatus, Error_Description__c = errDesc );
            insert errLogRec;
            iserrLogRec = true;
        }
        return iserrLogRec;
    }
}