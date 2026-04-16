@isTest
                        
private class B2C_HttpCalloutTest {
     @isTest static void testCallout() {
        // Set mock callout class 
        Test.setMock(HttpCalloutMock.class, new B2C_MockHttpResponseGenerator ());
        
        // Call method to test.
        // This causes a fake response to be sent
        // from the class that implements HttpCalloutMock. 
        String actualValue =  new B2C_HttpCallout().getContent('http://api.salesforce.com/foo/bar');
        
        // Verify response received contains fake values
        System.assertNotEquals(actualValue, null);
    }
}