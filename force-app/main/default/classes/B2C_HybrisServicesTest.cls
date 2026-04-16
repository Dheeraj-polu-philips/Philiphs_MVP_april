/**
@Classname :       B2C_HybrisServicesTest
@Description :     This class is written to cover B2C_HybrisServices class Methods
@Author:           Ramandeep Kaur
@Last Modified:    25/09/2017
**/

@isTest
public class B2C_HybrisServicesTest{
    
   @isTest static void testCallout() {
        // Set mock callout class 
        Test.setMock(HttpCalloutMock.class, new B2C_HybrisServicesMock(true));
        
        // Call method to test.
        // This causes a fake response to be sent
        // from the class that implements HttpCalloutMock. 
        B2C_HybrisServices inst = new B2C_HybrisServices();
        String res2 = B2C_HybrisServices.authenticate();
        B2C_HybrisOrderDetailsRes.B2C_HybrisOrderDetails res = inst.getOrderDetails('Test','1234');
        B2C_HybrisOrderOverviewResponseHandler.B2C_HybrisOrderOverviewResponse res1 = inst.getOrders('Test','1234');
              
    }
    
    @isTest static void testCalloutExceptions() {
        // Set mock callout class 
        Test.setMock(HttpCalloutMock.class, new B2C_HybrisServicesMock(false));
        
        // Call method to test.
        // This causes a fake response to be sent
        // from the class that implements HttpCalloutMock. 
        B2C_HybrisServices inst = new B2C_HybrisServices();
        String res2 = B2C_HybrisServices.authenticate();
        B2C_HybrisOrderDetailsRes.B2C_HybrisOrderDetails res = inst.getOrderDetails(null,null);
        B2C_HybrisOrderOverviewResponseHandler.B2C_HybrisOrderOverviewResponse res1 = inst.getOrders(null,null);
              
    }
}