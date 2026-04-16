public class B2C_SFMC_ConsumerReponseParser {

	public class Attributes {
		public String uuid;
		public String uuidHash;
	}

	public Data data;

	public class Data {
		public Attributes attributes;
	}

	
	public static B2C_SFMC_ConsumerReponseParser parse(String json) {
		return (B2C_SFMC_ConsumerReponseParser) System.JSON.deserialize(json, B2C_SFMC_ConsumerReponseParser.class);
	}
}