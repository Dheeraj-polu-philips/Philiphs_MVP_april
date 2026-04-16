@isTest                     
global class WC_MSPCalloutClassResMock implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req){       
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"APIHeader":{"correlationId":"001KK000004992YYAQ - a2jKK000000LAGqYAO - 2024-09-10 11:42:26","recordName":"Zoma Dental - Farmington","recordId":"001KK000004992YYAQ","consumer":"SFMFC","provider":"SAP PO","consumerTimestamp":"2024-09-10T11:42:28.882Z","testMode":"Yes","info1":"","info2":"","info3":""},"Material":{"DeterminedMaterialNumber":"000000881050701540","DeterminedMaterialDescription":"DIS507/01 ZDW 3 SYR 9-APPS 14%(ZDW1006)"},"Price":[{"ConditionType":"PNTP","Currency":"USD","NumberOfUnits":1,"UnitType":"ST","AmountValue":0.0,"value":"0.0"},{"ConditionType":"KW00","Currency":"USD","NumberOfUnits":1,"UnitType":"ST","AmountValue":2.39,"value":"2.39"},{"ConditionType":"YCIP","Currency":"","NumberOfUnits":0,"UnitType":"","AmountValue":10.24,"value":"Unable to calculate"}],"Stock":{"AvailabilityDate":"2024-09-10","AvailabilityQuantity":0.0}}');
        res.setStatusCode(200);
        return res;
    }
}