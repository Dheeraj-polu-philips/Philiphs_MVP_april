public class B2C_PreciselyResponseWrapper {
	 @AuraEnabled
    public List<location> location; 
     @AuraEnabled
    public List<errorDetails> errorDetails;
    
    public class location{
    	 @AuraEnabled public address address;	
    }
      
    public class errorDetails{
    	 @AuraEnabled public string message;
         @AuraEnabled public string code;
          @AuraEnabled public string reason;
    }
    
    public class address{
        @AuraEnabled public string street;
        @AuraEnabled public string village;
        @AuraEnabled public string addressLastLine;
        @AuraEnabled public string state;
        @AuraEnabled public string city;
        @AuraEnabled public string region;
        @AuraEnabled public string postalCode;
       @AuraEnabled  public string country;
        
    }
}