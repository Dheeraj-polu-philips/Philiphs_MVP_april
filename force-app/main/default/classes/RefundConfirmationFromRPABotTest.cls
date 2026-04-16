@isTest(SeeAllData=false)
public class RefundConfirmationFromRPABotTest {

    @isTest
    public static void testProcessPostReq1() {
        RestRequest req = new RestRequest();
        req.requestURI = '/v1/updateRefundDetails';
		req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(refundTrackingWrapper_forUseCase1());
        
        RestContext.request = req;
		RestContext.response = new RestResponse();
        
        Test.startTest();
        Refund_Tracking__c rt = new Refund_Tracking__c();
        rt.ConsumerHomeCity__c = 'testCity';
        rt.ConsumerHomeCountryCode__c = 'PT';
        rt.ConsumerName__c = 'testName';
        rt.Email__c ='RPArefundtest@test.com';
        rt.Is_Submitted__c = false;
        //insert rt;
     	
        //B2C_createOHCCase.processPostReq();
        Test.stopTest();
    }
    
    private static String refundTrackingWrapper_forUseCase1() {
        String str = '{'
    	+'		\"Status\": \"C\", '
    	+'		\"SerialNumber\": \"R-0135\",'
    	+'		\"Remarks\": \"this is closed\"'
		+'		}';
        return str;
    }
}