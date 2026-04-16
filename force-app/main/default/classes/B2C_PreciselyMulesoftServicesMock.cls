global class B2C_PreciselyMulesoftServicesMock implements HttpCalloutMock {
    
    Boolean  isPreciselyMockResponseSuccessful;
    
     public B2C_PreciselyMulesoftServicesMock(Boolean isPreciselyMockResponseSuccessful) {
        this.isPreciselyMockResponseSuccessful  = isPreciselyMockResponseSuccessful;
    }
    
    global HTTPResponse respond(HTTPRequest req) {
        
        HttpResponse res = new HttpResponse();		
		if (this.isPreciselyMockResponseSuccessful) {
            if (req.getEndpoint().contains('/oauth2/v2.0/token')) {                
                res = new HTTPResponse();
                res.setHeader('Content-Length', 'application/json');
                String json = '{'+
                 '    \"access_token\": \"Test123\",'+
                 '    \"token_type\": \"Test\" '+
                 '}';
                res.setBody(json);
                res.setStatusCode(200);   
			 }
             else if(req.getEndpoint().contains('/address/locations')){                 
                res = new HTTPResponse();
                res.setHeader('Content-Length', 'application/json');
              //  String strBody ='{"APIHeader":{"correlationId":"8011679e-bca0-4d72-adfc-07f5ca16dd29","recordName":"","recordId":"","consumer":"XCare","provider":"Precisely","consumerTimestamp":"2022-08-16T00:00:00.00Z","testMode":"N","info1":"","info2":"","info3":""},"address":{"country":"IND","postalCode":"600029","city":""}}';
               /*  String strBody = '{'+
                   ' "APIHeader":{"correlationId":"8011679e-bca0-4d72-adfc-07f5ca16dd29", "recordName": "Country_PostalCode_Street","recordId": "IND_700124_Dak","consumer": "XCare","provider": "Precisely","consumerTimestamp": "2024-02-20T18:26:50.037Z","testMode": "N","info1": "","info2": "","info3": ""},'+
    					 ' "location":[{"address":{"addressLastLine": "Dakbanglow More","state": "West Bengal", "city": "Barasat","postalCode": "700124", "country": "IND","street": "Dakbanglow More"}]'+
									'}';*/
                String strBody = '{'+
                   ' "APIHeader":{"correlationId":"8011679e-bca0-4d72-adfc-07f5ca16dd29", "recordName": "Country_PostalCode_Street","recordId": "IND_700124_Dak","consumer": "XCare","provider": "Precisely","consumerTimestamp": "2024-02-20T18:26:50.037Z","testMode": "N","info1": "","info2": "","info3": ""},'+
    					 ' "location":[{"address":{"addressLastLine": "Dakbanglow More","state": "NB", "city": "Eindhoven","postalCode": "5658 BE", "country": "NLD","street": "Zandkasteel"}]'+
									'}';
                res.setBody(strBody);
                res.setStatusCode(200); 
           }
				
		}
		 else{
          res.setStatusCode(400);
          res.setStatus('Invalid Search Text');     
		}
        return res;
		
	}

}