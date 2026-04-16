/***************************************************************************
    Created Date: FEB 2023
    Created By: Sayali Jogee
	Project: Oral Health care
    Description: This is the Wrapper class which gets called from Bp_ZoomFinderFinale
				in which  Salesforce receives request and sending Account details in respons.
****************************************************************************/
public class BP_ZoomFinderWrapper {

	public Boolean success;
	public Data data;
	
    
	public class Data {
		public CenterMap centerMap;
		public List<Results> results;
	}
    
	public class CenterMap {
		public Double latitude;
		public Double longitude;
	}

	public class Results {
		public Address address;
		public Location location;
		public String company_skey;
		public String title;
		public String email;
		public Double dist;
		public String website;
		public String in_office;
		public String take_home;
		public String quick_pro;
	}
	public class Address {
		public String address1;
		public String address2;
		public String city;
		public String state;
		public String zip;
		public String phone;
	}
	public class Location{
		public Double latitude;
		public Double longitude;
	}

    public 	BP_ZoomFinderWrapper(){
        
    }

}