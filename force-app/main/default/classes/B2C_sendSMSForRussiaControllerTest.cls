/*************************************************
@Classname :       B2C_SendSMSController
@Description :     This class is written to cover B2C_sendSMSForRussiaController class.
@Author:           Sayali Jogee US 2353803
Date:   		   25/11/2022
***********************************************/

@isTest(SeeAllData=true)
public class B2C_sendSMSForRussiaControllerTest {
    
    
     static TestMethod void sendSMSGatewayTest() {
        
        String recipient = '+31616311424';
        String Message = 'Hi Test Message';
       //  String cntryCode = 'IN';
        
        test.startTest();
            
            try {
                // Create a fake response
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"example":"test"}');
                res.setStatusCode(200);
              // String responseBody = res.getBody();
                
                B2C_sendSMSForRussiaController.sendSMSGateway(recipient , Message);
            } catch (System.TypeException ex) {
                system.debug('SendSMS Failed'+ ex);
            }
        test.stopTest();
    }

}