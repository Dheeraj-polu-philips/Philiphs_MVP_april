@isTest
private class B2C_CTIExtensionTest {
    @isTest
    static void testOnScreenPopWithoutSearchParam() {
        // Test data
        String testData = '{}';
        // Call the method
        B2C_CTIExtension ctiExt = new B2C_CTIExtension();
        String result = ctiExt.onScreenPop(testData);
        // Verify the result
        System.assertEquals('{"url":"/apex/B2C_CreateCasePage"}', result);
    }
    
    @isTest
    static void testOnScreenPopWithNoMatchingAccount() {
        String testData = '{"searchValue":"+3140222222","interaction":{"id":"612b278b-4a32-40c0-9bfe-31d0475ed93c","phone":"tel:+3140222222","name":"Phillips","isConnected":false,"isDisconnected":false,"isDone":false,"state":"ALERTING","isCallback":false,"isDialer":false,"isChat":false,"isEmail":false,"isMessage":false,"isVoicemail":false,"remoteName":"Phillips","recordingState":"active","securePause":false,"displayAddress":"+3140222222","queueName":"B2C-UK-CC-Phone","ani":"+3140222222","calledNumber":"+31402100309","totalIvrDurationSeconds":12,"direction":"Inbound","isInternal":false}}';
        B2C_CTIExtension ctiExt = new B2C_CTIExtension();
        String result = ctiExt.onScreenPop(testData);
        //String encodedVal = EncodingUtil.urlEncode('+3140222222' , 'UTF-8');
        //System.assertEquals('{"url":"/apex/B2C_CreateCasePage?phKey='+encodedVal+'&domKey=B2C-UK-CC-Phone"}', result);
    }
}