@isTest
global class WC_MSPCalloutClassResMockFailed implements HttpCalloutMock {
    // Implement this interface method
    global HttpResponse respond(HttpRequest req){
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(400); // Bad Request or other error status
        res.setBody('{"status": "error", "message": "Invalid input provided."}');
        return res;
    }
}