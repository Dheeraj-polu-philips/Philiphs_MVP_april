public class B2C_PreciselyRequestWrapper {
	
        public  APIHeader APIHeader;
        public  address address;
   
    
    public class APIHeader{
        public  String correlationId;
        public  String recordName;
        public  String recordId;
        public  String consumer;
        public  String provider;
        public  DateTime consumerTimestamp;
        public  String testMode;
        public  String info1;
        public  String info2;
        public  String info3;        
    }
    
    public class address{
        public String country;
        public String postalCode;
        public String searchInput;
        public String city;
        public String street;
    }
}