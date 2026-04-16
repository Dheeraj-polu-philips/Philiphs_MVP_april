@isTest
global class B2C_PTP_UDIMock1 implements HttpCalloutMock{
	global HTTPResponse respond(HTTPRequest req) {
      String strResBody = '{"address.address1":"add1 Test","address.address2":"add2","address.address3":"add3","address.country":"IN","address.house_number":"123","address.locality":"pune","address.postal_code":"411","address.region":"maharastra","consent_email_marketing.opted_in":false,"consent_email_marketing.updated_at":"2020-08-12 03:48:01 +0000","created_at":"2020-08-12 03:48:01.113718 +0000","email":"newloginindia@mailinator.com","email_verified":true,"family_name":"LastName","gender":"female","given_name":"Test","global_sub":"capture-v1://philips.eval.janraincapture.com/nt5dqhp6uck5mcu57snuy8uk6c/user/2898ed64-0444-4b1f-bb4d-2cce1232edfd","locale":"en-IN","phonenumbers.main":"919158195681","sub":"2898ed64-0444-4b1f-bb4d-2cce1232edfd","updated_at":2450184660,"uuid":"2898ed64-0444-4b1f-bb4d-2cce1232edfd"}';
        system.debug('***strResBody****' +strResBody);
    
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(strResBody);
        return res;  
    }
}