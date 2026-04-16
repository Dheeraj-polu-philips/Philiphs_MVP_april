public class B2C_SFMC_NewProductRequestBuilder {
    public static String generateJSON(Asset a){
        OriginalData odata = new OriginalData();
        
        Attributes attrib = new Attributes();
        if(String.isNotEmpty(a.Account.UUID__c)){
            attrib.userUuid = a.Account.UUID__c;
        }
        attrib.registrationType = System.Label.B2C_SFMC_RegistrationTypeDefault;
        if(String.isNotEmpty(a.Product2.Name)){
            attrib.productId = a.Product2.Name;
        }
       /* if(String.isNotEmpty(a.Product2.Category__c)){
            attrib.catalog = a.Product2.Category__c;
        }*/
       /*Commented as per reply from Tomek
        if(String.isNotEmpty(a.Account.Locale__c)){
            attrib.locale = a.Account.Locale__c;
        }else {
            if(String.isNotEmpty(B2C_SFMC_LocaleGenerator.getLocale(a.Account.PersonOtherCountry,a.Account.Language__c))){
                attrib.locale = B2C_SFMC_LocaleGenerator.getLocale(a.Account.PersonOtherCountry,a.Account.Language__c);
            }else{
                if(String.isNotEmpty(a.Product2.LocaleId__r.Name)){
                    attrib.locale = a.Product2.LocaleId__r.Name;
                }
            }
        }
        system.debug('----locale----+++'+attrib.locale);*/
        attrib.micrositeId = System.Label.B2C_SFMC_SourceId;
        if(a.PurchaseDate !=null){
            attrib.purchased = String.valueOf(a.PurchaseDate);
        }
        if(String.isNotEmpty(a.SerialNumber)){
            attrib.serialNumber = a.SerialNumber;
        }
        if(String.isNotEmpty(a.Product2.Sector__c)){
            attrib.sector = a.Product2.Sector__c;
        }
        
        
        Data data = new Data();
        data.type = 'productRegistration';
        data.attributes = attrib;
        
        odata.data = data;
        
        String JSONOutput = JSON.serializePretty(odata,true); 
        System.debug(loggingLevel.ERROR,'---sJSONOutput---:::'+JSONOutput);
        return JSONOutput;
    }
    
   /* public static String generateJSON(){
        OriginalData odata = new OriginalData();
        
        Attributes attrib = new Attributes();
        attrib.userUuid = '';
        attrib.registrationType = 'IMPLICIT';
        attrib.productId = 'BT9999/99';
        attrib.catalog = 'CARE';
        attrib.locale = 'en_US';
        attrib.micrositeId = '81282';
        attrib.purchased = '2019-07-17';
        attrib.serialNumber = '59999999';
        attrib.sector = 'B2C';
        
        Data data = new Data();
        data.type = 'productRegistration';
        data.attributes = attrib;
        
        odata.data = data;
        
        String JSONOutput = JSON.serializePretty(odata,true); 
        System.debug(loggingLevel.ERROR,'---sJSONOutput---:::'+JSONOutput);
        return JSONOutput;
    }*/
    
    public class Attributes {
        public String userUuid {get;set;} 
        public String registrationType {get;set;} 
        public String productId {get;set;} 
        //public String catalog {get;set;} 
        public String locale {get;set;} 
        public String micrositeId {get;set;} 
        public String purchased {get;set;} 
        public String serialNumber {get;set;} 
        public String sector {get;set;} 
    }
    
    public class Data {
        public String type {get;set;}
        public Attributes attributes {get;set;} 
    }
    
    public class OriginalData {
        public Data data {get;set;}
    }
}