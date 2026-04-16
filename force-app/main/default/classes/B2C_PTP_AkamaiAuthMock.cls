@isTest
global class B2C_PTP_AkamaiAuthMock implements HttpCalloutMock {
    // Implement this interface method
   global HTTPResponse respond(HTTPRequest req) {
        Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
        insert accObj;
        
        List<Account> listAccount = [SELECT Id, PersonContactId,UUID__c,PersonEmail FROM Account WHERE Id =: accObj.Id]; 
        
        String uuid = listAccount[0].UUID__c;
        String email = listAccount[0].PersonEmail;
       
		String strResBody = '{"address.country":"IN","consent_email_marketing.opted_in":true,"consent_email_marketing.updated_at":"2020-08-17 08:03:29 +0000","created_at":"2020-08-17 08:03:29.166963 +0000","email":"was1.shaik@wipro1.com","email_verified":true,"family_name":"Test","given_name":"Test","global_sub":"capture-v1://philips.eval.janraincapture.com/nt5dqhp6uck5mcu57snuy8uk6c/user/Test-123","locale":"en-IN","sub":"Test-123","updated_at":2733902520,"uuid":"Test-123"}';
        system.debug('***strResBody****' +strResBody);
    
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(strResBody);
        return res;
    }
}