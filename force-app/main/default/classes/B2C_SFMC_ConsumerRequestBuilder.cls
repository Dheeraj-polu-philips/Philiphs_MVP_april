/****************************************************************************************
* Description   :   Class to Send SFMC Consumer Request
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * @Modified : Anustup for SFMC locale issue Line 22 : US-1299426
*****************************************************************************************/

public class B2C_SFMC_ConsumerRequestBuilder{
    public static String generateJSON(Account a){
        OriginalData odata = new OriginalData();
        
        Locale loca = new Locale();
        if(String.isNotEmpty(a.Locale__c)){
            loca.locale = a.Locale__c;
            //Added replacement of '_' to resolce SFMC issue
            if(loca.locale.contains('_'))
            {
                
                //loca.locale=loca.locale.replace('_','-');
                loca.locale = B2C_SFMC_LocaleGenerator.getLocaleForConsumerRegistration(a.PersonOtherCountry,a.Language__c);
                
            }
        }else{
            loca.locale = B2C_SFMC_LocaleGenerator.getLocaleForConsumerRegistration(a.PersonOtherCountry,a.Language__c);
        }
        
        Source so = new Source();
        so.id = System.Label.B2C_SFMC_SourceId;
        
        PrimaryAddress pd = new primaryAddress();
        if(String.isNotEmpty(a.PersonOtherStreet)){
            pd.address1 = a.PersonOtherStreet;
        }
        if(String.isNotEmpty(a.PersonOtherCity)){
            pd.locality = a.PersonOtherCity;
        }
        if(String.isNotEmpty(a.PersonOtherState)){
            pd.region = a.PersonOtherState;
        }
        if(String.isNotEmpty(a.PersonOtherPostalCode)){
            pd.postalCode = a.PersonOtherPostalCode;
        }
        if(String.isNotEmpty(a.PersonOtherCountryCode)){
            pd.country = a.PersonOtherCountryCode;
        }else{
            if(String.isEmpty(a.Id) && String.isNotEmpty(a.PersonOtherCountry) && String.isNotEmpty(getLocaleCountryCode(a.PersonOtherCountry))){
                pd.country = getLocaleCountryCode(a.PersonOtherCountry);
            }
        }
        
        Consents consent= new Consents();
        consent.id = System.Label.B2C_SFMC_ConsentId_Default;
        if(a.Permission_Granted__c==System.Label.B2C_OptIn){
            consent.optInProvided = true;
        }
        List<Consents> lstConsent = new List<Consents>();
        lstConsent.add(consent);
        
        ConsumerIdentity consuId= new ConsumerIdentity();
        
        if(a.Permission_Granted__c==System.Label.B2C_OptIn){
          consuId.consents = lstConsent;   
        }
        
        /*User Story: 1106809 - changed if-else block on line 56 to update the identifier with PersonEmail only */
        if(a.PersonEmail !=null){
            consuId.identifierType = 'email';
            consuId.identifier = a.PersonEmail;
        }
        //Added by Nithin Vemula to take identifier as UUID for existing customers(US-3330032)
        if(a.UUID__c!=null){
            consuId.identifierType = 'uuid';
            consuId.identifier = a.UUID__c;
        }
        if(String.isNotEmpty(a.FirstName)){
          consuId.givenName = a.FirstName;    
        }
        if(String.isNotEmpty(a.LastName)){
            consuId.familyName = a.LastName;
        }
        if(String.isNotEmpty(String.valueOf(a.Gender__c))){
            if(String.valueOf(a.Gender__c).equalsIgnoreCase('male')){
                consuId.gender = 'male';
            }
            if(String.valueOf(a.Gender__c).equalsIgnoreCase('female')){
                consuId.gender = 'female';
            }
        }
        if(pd !=null){
          consuId.primaryAddress=pd;   
        }
        
        Attributes attrib = new Attributes();
        attrib.consumerIdentity = consuId;
        attrib.source = so;
        attrib.locale = loca;
        
        Data data = new Data();
        data.type = 'consumerRegistration';
        data.attributes = attrib;
        
        odata.data = data;
        
        String JSONOutput = JSON.serializePretty(odata,true);
        return JSONOutput;
    }
    
    public static String getLocaleCountryCode(String country){
        String countryCode = '';
        if(String.isNotEmpty(country)){
            Map<String,B2C_SFMC_Locale_ConsumerRegistraion__c> localeForMicroService = new Map<String,B2C_SFMC_Locale_ConsumerRegistraion__c>();
            List<B2C_SFMC_Locale_ConsumerRegistraion__c>lstLocales = B2C_SFMC_Locale_ConsumerRegistraion__c.getAll().values();
            if(!lstLocales.isEmpty() && lstLocales.size()>0){
              for(B2C_SFMC_Locale_ConsumerRegistraion__c l : lstLocales){
                    localeForMicroService.put(l.Name.toUpperCase(),l);
                }
            }
            if(localeForMicroService !=null && localeForMicroService.size()>0){
                if(localeForMicroService.containskey(country.toUpperCase())){
                B2C_SFMC_Locale_ConsumerRegistraion__c setlocale = localeForMicroService.get(country.toUpperCase());
                
                if(setlocale !=null){
                    countryCode = setlocale.B2C_SFMC_CountryCode__c;
                }
                }
            }
        }
        return countryCode;
    }
        
    public class Locale {
        public String locale{get;set;} 
  }
    
    public class Source {
    public String id {get;set;}
  }
    
    public class Consents {
    public String id {get;set;} 
    public Boolean optInProvided {get;set;} 
    
  } 
    
    public class PrimaryAddress{
        public String address1{get;set;}
        
        public String locality{get;set;}
        public String region{get;set;}
        public String postalCode{get;set;}
        public String country{get;set;}
    }
    
    public class ConsumerIdentity {
        
        public String identifierType{get;set;} 
    public String identifier {get;set;} 
    public String givenName {get;set;} 
    public String familyName {get;set;} 
    public String gender {get;set;} 
        public PrimaryAddress primaryAddress{get;set;}
    public List<Consents> consents {get;set;}
  }
    
    public class Attributes {
    public ConsumerIdentity consumerIdentity {get;set;}
    public Source source{get;set;}
    public Locale locale{get;set;}
          
  }
    
    public class Data {
        public String type{get;set;} // in json: type
        public Attributes attributes{get;set;}
  }
    
    public class OriginalData{
        public Data data{get;set;}
    }
    
}