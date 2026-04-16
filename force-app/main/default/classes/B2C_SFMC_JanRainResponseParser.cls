/**
@Classname :       B2C_SFMC_JanRainResponseParser 
@Description :     Pareser (wrapper data structure) class for JainRain response JSON to be proceessed for apex methods.
@Author:           Wipro
**/
public class B2C_SFMC_JanRainResponseParser {
    public class PrimaryAddress {
        public String address1 {get;set;} 
        public String address2 {get;set;} 
        public String address3 {get;set;} 
        public String houseNumber {get;set;} 
        public String city {get;set;} 
        public String state {get;set;} 
        public String country {get;set;} 
        public String zip {get;set;} 
        public String mobile {get;set;} 
        public String phone {get;set;} 
    }
    public class Result {
        public String givenName {get;set;} 
        public String familyName {get;set;} 
        public String email {get;set;} 
        public PrimaryAddress primaryAddress {get;set;} 
        public String uuid {get;set;}  
        public String gender {get;set;} 
        public String locale {get;set;}
        public String lastUpdated {get;set;} 
        public Boolean receiveMarketingEmail {get;set;}
        public List<ConsentRecords> consentRecords {get;set;} 
    }
    public class ConsentRecords {
        public String doubleOptInStatus {get;set;} 
        public String sourceId {get;set;} 
        public String consentId {get;set;} 
        public Boolean optInProvided {get;set;} 
        public Integer id {get;set;} 
        public String doubleOptInProvidedAt {get;set;} 
        public String optInProvidedAt {get;set;} 

    }
    public Result result {get;set;} 
    //public Integer result_count {get;set;} 
    public String stat {get;set;}

    //parse to wrapper data
    public static B2C_SFMC_JanRainResponseParser parse(String json) {
        return (B2C_SFMC_JanRainResponseParser) System.JSON.deserialize(json, B2C_SFMC_JanRainResponseParser.class);
    }
}