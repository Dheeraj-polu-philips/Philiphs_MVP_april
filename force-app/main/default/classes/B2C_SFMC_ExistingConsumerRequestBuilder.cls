public class B2C_SFMC_ExistingConsumerRequestBuilder {
	
    public static String generateJSON(){
        OriginalData odata = new OriginalData();
        
        Locale loca = new Locale();
        loca.locale = 'nl-NL';
        
        Source so = new Source();
        so.id = '81282';
		
		ConsumerIdentity consuId = new ConsumerIdentity();
		consuId.identifierType = 'email';
		consuId.identifier = 'ravikant.r@teclever.com';
		
		Attributes attrib = new Attributes();
		attrib.consumerIdentity = consuId;
		attrib.source = so;
		attrib.locale = loca;
		
		Data data = new Data();
		data.type = 'consumerRegistration';
		data.attributes = attrib;
		
		odata.data = data;
		
		String JSONOutput = JSON.serializePretty(odata,true); 
		System.debug(loggingLevel.ERROR,'---sJSONOutput---:::'+JSONOutput);
        return JSONOutput;
    }
    
	public class Locale {
		public String locale {get;set;} 
	}
	
	public class Source {
		public String id {get;set;} 
	}
	
	public class ConsumerIdentity {
		public String identifierType {get;set;} 
		public String identifier {get;set;}
	}
	
	public class Attributes {
		public ConsumerIdentity consumerIdentity {get;set;} 
		public Source source {get;set;} 
		public Locale locale {get;set;} 
	}
	
	public class Data {
		public String type {get;set;}
		public Attributes attributes {get;set;} 

	}	
	public class OriginalData {
		public Data data{get;set;}
	}
}