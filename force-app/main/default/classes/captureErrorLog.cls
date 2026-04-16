public class captureErrorLog {
    
    public static void logError(String direction, String errorDesc, String messageBody, String operationType, String shortDesc, String source) {
        Error_Log__c errorLog = new Error_Log__c();
        errorLog.Direction__c = direction;
        errorLog.Error_Description__c = errorDesc;
        errorLog.Message_Body__c = messageBody;
        errorLog.Operation_Type__c = operationType;
        errorLog.Short_Description__c = shortDesc;
        errorLog.Source__c = source;
        insert errorLog;
    }
}