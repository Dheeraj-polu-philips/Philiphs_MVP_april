public class B2C_SFMC_NewProductResponseParser {

	public class Attributes {
		public String userUuid {get;set;} 
		public String productId {get;set;} 
		public String catalog {get;set;} 
		public String locale {get;set;} 
		public String micrositeId {get;set;} 
		public String purchased {get;set;} 
		public String serialNumber {get;set;} 
		public String sector {get;set;} 
		public String created {get;set;} 
	}
	
	public class Data {
        public String id {get;set;} 
		public Attributes attributes {get;set;} 

	}
	
	public Data data {get;set;} 

	public static B2C_SFMC_NewProductResponseParser parse(String json) {
		//System.JSONParser parser = System.JSON.createParser(json);
		//return new B2C_SFMC_NewProductResponseParser(parser);
        return (B2C_SFMC_NewProductResponseParser) System.JSON.deserialize(json, B2C_SFMC_NewProductResponseParser.class);
	}
}