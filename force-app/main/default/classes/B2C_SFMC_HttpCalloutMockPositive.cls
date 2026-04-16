@isTest
public class B2C_SFMC_HttpCalloutMockPositive implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest request) {     
        HttpResponse response = new HttpResponse();
        if(request.getEndpoint().endsWith('oauth2/token')){
            response.setHeader('Content-Type', 'application/json');
            String body='{"access_token":"access_token"}';
            response.setBody(body);
            response.setStatusCode(200);
        }
        if(request.getEndpoint().endsWith(System.Label.B2C_SFMC_CustomerRegistrationUrl)){
            response.setHeader('Content-Type', 'application/json');
            response.setBody(newConsumer);
            response.setStatusCode(200);
        }
        if(request.getEndpoint().endsWith(System.Label.B2C_SFMC_NewProductRegistrationUrl)){
            response.setHeader('Content-Type', 'application/json');
            response.setBody(newProductRegistration);
            response.setStatusCode(200);
        }
        B2C_JanRainSetting__c janrainsetting = B2C_JanRainSetting__c.getValues('JanRainSetting');
        string endurl = janrainsetting.B2C_URL__c;
        system.debug('----janrainurl httpmock---'+endurl);
        if(request.getEndpoint().startsWith(endurl)){
            system.debug('----janrainurl httpmock---'+endurl);
            response.setBody(janrain);
            response.setstatusCode(200);
        }
        return response; 
        
    }
    public String newConsumer = '{"data": {"attributes": {"uuid": "uuid","uuidHash": "uuidHash"}}}';
    public String newProductRegistration = '{"data": {"id": "ID","type": "type","attributes": {"userUuid": "userUuid","productId": "productId","catalog": "CARE","locale": "en_US","micrositeId": "micrositeId","purchased": "purchased","serialNumber": "serialNumber","sector": "B2C","created": "created"}}}';
    //public string janrain = '{"results":[{"givenname":"FirstName","receiveMarketingEmail":true,"familyname":"LastName","gender":"male","locale":"fr-BE","email":"testing@test.com","uuid":"xyz952","primaryAddress":{"country":"NL"}}],"result_count":1,"stat":"OK"}';
    //public string janrain = '{"results":[{"givenname":"FirstName","receiveMarketingEmail":true,"familyname":"LastName","gender":null,"email":"testing@test.com","uuid":"xyz952","primaryAddress":{"address1":null","address2":null,"address3":null,"houseNumber":null,"city":null,"state":null,"country":"NL","zip":null","mobile":null","phone":null"}}],"result_count":1,"stat":"OK"}';
    public string janrain ='{"result":{"givenName":"Mr","email":"va@getnada.com","uuidHash":"996cd9d2a501b05ba0fb782c742e43b591e89458df9382ed1ff4d9d48688745b","lastUpdated":"2021-02-03 05:59:35.841747 +0000","primaryAddress":{"address2":null,"phone":null,"houseNumber":null,"state":null,"address3":null,"country":"VA","zip":null,"dayTimePhoneNumber":null,"company":null,"city":null,"address1":null,"zipPlus4":null,"mobile":null,"stateAbbreviation":null},"uuid":"176418f0-b977-4a32-a2cf-e6e03bae94c5","created":"2020-11-06 09:34:28.759578 +0000","consentRecords":[{"doubleOptInStatus":"PENDING","sourceId":"81385","consentId":"DIRECT_MARKETING","optInProvided":true,"id":1627207778,"doubleOptInProvidedAt":"2021-02-03 05:59:35 +0000","optInProvidedAt":"2021-02-03 05:59:35 +0000"}],"locale":"it-IT","profiles":[],"marketingOptIn":{"locale":"it-IT","timestamp":null},"birthday":null,"lastLogin":null,"familyName":"VAtican","gender":null,"visitedMicroSites":[{"microSiteID":"81385","id":1627207779,"timestamp":"2020-11-06 09:34:28 +0000"}],"emailVerified":null,"hasCredentials":false,"receiveMarketingEmail":null},"stat":"ok"}';
}