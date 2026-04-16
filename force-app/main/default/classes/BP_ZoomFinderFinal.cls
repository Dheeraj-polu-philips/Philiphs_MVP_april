//https://philipsb2c--dev2.sandbox.my.salesforce.com/services/apexrest/findDentistTwo?lattitude=47.856999&longitude=12.346430&range=30&limit=50&categoryId='Zoom'
/***************************************************************************
Created Date: FEB 2023
Created By: Sayali Jogee
Description: Call in API for Zoom finder. Salesforce receives request and sending Account details in respons.
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0         Sayali Jogee            12-Feb-2023      Initial
1.1         Hrishikesh Upadhye      28-Aug-2025      Added error handling 
****************************************************************************/
@RestResource(urlMapping='/findDentist/*')
global without sharing class BP_ZoomFinderFinal {

    private static final String apiName = 'ZoomFinderAPI:: ';
    static string flagLine = 'Line no: ';
    @HttpGet
    global static void doGet() {
    RestRequest req = RestContext.request; // Retrieves the current HTTP request context
    RestResponse res = RestContext.response; // Retrieves the current HTTP response context
    
    try {
        Map<String, String> requestParam = req.params; // Gets the request parameters from the incoming request
        
        // Validate and parse request parameters
        Map<String, Object> parsedParams = validateAndParseParams(requestParam);
        Decimal lattitude = (Decimal)parsedParams.get('latitude'); // Extract latitude from parsed parameters
        Decimal longitude = (Decimal)parsedParams.get('longitude'); // Extract longitude from parsed parameters
        Decimal distance = (Decimal)parsedParams.get('distance'); // Extract distance from parsed parameters
        Integer limitVal = (Integer)parsedParams.get('limit'); // Extract limit value from parsed parameters
        String prdCategory = (String)parsedParams.get('category'); // Extract product category from parsed parameters

        // Get accounts within specified geographical range
        Map<Id, Account> mapAccIdAccount = getAccountsInRange(lattitude, longitude, distance);
        
        // Get product hierarchy list based on the specified category
        List<String> prdhierarchylist = getProductHierarchyList(prdCategory);
        
        Set<Id> accidSet = new Set<Id>(); // Initialize an empty set for account IDs
        // Check if both accounts and product hierarchy list are not empty
        if (!mapAccIdAccount.isEmpty() && !prdhierarchylist.isEmpty()) {
            // Get accounts that have order items matching the product hierarchy within the specified limits
            accidSet = getAccountsBasedOnOrderItems(mapAccIdAccount.keySet(), prdhierarchylist, limitVal);
        }
        
        // Build and send the HTTP response with the relevant data
        sendResponse(res, mapAccIdAccount, accidSet, lattitude, longitude);
        
    } catch (CustomException e) {
        // Handle custom exceptions and respond with status code 400 (Bad Request)
        handleException(res, e, 400);
    } catch (Exception e) {
        // Handle general exceptions, respond with status code 500 (Internal Server Error), and log the error
        handleException(res, new CustomException('INTERNAL_SERVER_ERROR', 'An internal server error occurred.'), 500);
        BP_Utility.captureErrorLog('BP_ZoomFinderFinal',
                                       'Line no: ' + e.getLineNumber() + ' Exception: ' + e.getMessage(),
                                       'doGet','','');
    }
}


    // Validate and parse parameters
   private static Map<String, Object> validateAndParseParams(Map<String, String> requestParam) {
    Map<String, Object> parsedParams = new Map<String, Object>(); // Initialize a map to hold parsed parameters
    
    // Check if all required parameters are present and not blank
    if (String.isNotBlank(requestParam.get('lattitude')) && 
        String.isNotBlank(requestParam.get('longitude')) && 
        String.isNotBlank(requestParam.get('range')) && 
        String.isNotBlank(requestParam.get('limit')) && 
        String.isNotBlank(requestParam.get('categoryId'))) {
        
        // Parse and store parameters in the parsedParams map with appropriate types
        parsedParams.put('latitude', Decimal.valueOf(requestParam.get('lattitude'))); // Convert latitude to Decimal
        parsedParams.put('longitude', Decimal.valueOf(requestParam.get('longitude'))); // Convert longitude to Decimal
        parsedParams.put('distance', Decimal.valueOf(requestParam.get('range'))); // Convert range to Decimal
        parsedParams.put('limit', Integer.valueOf(requestParam.get('limit'))); // Convert limit to Integer
        parsedParams.put('category', String.valueOf(requestParam.get('categoryId')).toLowerCase()); // Store category in lowercase
    } else {
        // If any mandatory fields are missing, throw a custom exception
        throw new CustomException('MANDATORY_FIELD_MISSING', 'Please fill mandatory fields (Latitude, Longitude, Range, Limit, and Category ID) to complete your request.');
    }
    
    return parsedParams; // Return the map containing parsed parameters
}


    // Fetch accounts based on geolocation
   private static Map<Id, Account> getAccountsInRange(Decimal lattitude, Decimal longitude, Decimal distance) {
    // Initialize a map to store Account IDs and their corresponding Account records
    Map<Id, Account> mapAccIdAccount = new Map<Id, Account>();

       //Explicitly log parameter usage to force recognition by statis analysis tools
       System.debug('Lattitude: ' + lattitude);
       System.debug('Longitude: ' + longitude);
       System.debug('Distance: ' + distance);
    // Query to find Accounts that are within a specified distance from a given latitude and longitude
    for (Account acc : [
        SELECT Id, Name, BillingLongitude, BillingLatitude, Phone, Website, 
                        WC_Email__c, BP_PowerCerv_Account_Id__c, BillingStreet, 
                        BillingCity, BillingState, BillingPostalCode 
                        FROM Account 
                        WHERE RecordType.Name = 'Business Account'  // Only Business Accounts
                        AND DISTANCE(BillingAddress, GEOLOCATION(:lattitude, :longitude), 'km') < :distance // Filter by distance
                        AND BP_is_OHC_Account__c = true // Only include OHC Accounts
                        ORDER BY DISTANCE(BillingAddress, GEOLOCATION(:lattitude, :longitude), 'km') DESC]) {
        // Add each found Account to the map using its Id as the key
        mapAccIdAccount.put(acc.Id, acc);
    }

    // Return the map containing Account IDs and their corresponding Account records
    return mapAccIdAccount;
}


    // Get product hierarchy list based on category
    private static List<String> getProductHierarchyList(String prdCategory) {
    // Initialize a list to hold product hierarchy names that match the specified category
    List<String> prdhierarchylist = new List<String>();

    // Iterate over all instances of the BP_OHCZoomFinderProducts__c custom object
    for (BP_OHCZoomFinderProducts__c zp : BP_OHCZoomFinderProducts__c.getAll().values()) {
        // Check if the product's category is not blank and if it matches the provided category
        if (!String.isBlank(zp.BP_ProductCategory__c) && prdCategory.contains(zp.BP_ProductCategory__c.toLowerCase())) {
            // Add the product name to the list if it matches
            prdhierarchylist.add(zp.Name);
        }
    }

    // Return the list of product hierarchy names that matched the specified category
    return prdhierarchylist;
}


    // Get accounts based on order items and product hierarchy
    private static Set<Id> getAccountsBasedOnOrderItems(Set<Id> accountIds, List<String> prdhierarchylist, Integer limitVal) {
        Set<Id> accidSet = new Set<Id>();
        Date eighteenMonthsAgo = Date.today().addMonths(-18);
        Map<Id, String> mapAccIdInOfc = new Map<Id, String>();
        Map<Id, String> mapAccIdTakeHome = new Map<Id, String>();
        Map<Id, String> mapAccIdQuickPro = new Map<Id, String>();
        
        for (OrderItem ordItem : [SELECT Order.AccountId, Product2.BP_ProdHierarchyDescription__c
                                  FROM OrderItem
                                  WHERE BP_Shipped_Dt__c >= :eighteenMonthsAgo
                                  AND Product2.BP_ProductHierarchy__c IN :prdhierarchylist
                                  AND Order.AccountId IN :accountIds]) {
                                      
            accidSet.add(ordItem.Order.AccountId);
            categorizeProducts(ordItem, mapAccIdInOfc, mapAccIdTakeHome, mapAccIdQuickPro);
            
            if (accidSet.size() == limitVal) {
                break;
            }
        }
        
        return accidSet;
    }

    // Categorize products into in-office, take-home, or quickpro
    private static void categorizeProducts(OrderItem ordItem, Map<Id, String> mapAccIdInOfc, Map<Id, String> mapAccIdTakeHome, Map<Id, String> mapAccIdQuickPro) {
        //Added null check - US3933339 by Hrishikesh Upadhye 28-08-2025 
        if(ordItem.Product2.BP_ProdHierarchyDescription__c!=null){
           	if (ordItem.Product2.BP_ProdHierarchyDescription__c.contains('In-office')) {
            	mapAccIdInOfc.put(ordItem.Order.AccountId, ordItem.Product2.BP_ProdHierarchyDescription__c);
            }
            if (ordItem.Product2.BP_ProdHierarchyDescription__c.contains('Take Home')) {
                mapAccIdTakeHome.put(ordItem.Order.AccountId, ordItem.Product2.BP_ProdHierarchyDescription__c);
            }
            if (ordItem.Product2.BP_ProdHierarchyDescription__c.contains('Quickpro')) {
                mapAccIdQuickPro.put(ordItem.Order.AccountId, ordItem.Product2.BP_ProdHierarchyDescription__c);
            } 
        }       
    }

    // Send the response back
    private static void sendResponse(RestResponse res, Map<Id, Account> mapAccIdAccount, Set<Id> accidSet, Decimal lattitude, Decimal longitude) {
        BP_ZoomFinderWrapper zfWrapper = new BP_ZoomFinderWrapper();
        BP_ZoomFinderWrapper.CenterMap cntr = new BP_ZoomFinderWrapper.CenterMap();
        BP_ZoomFinderWrapper.Data dt = new BP_ZoomFinderWrapper.Data();
        
        cntr.latitude = lattitude;
        cntr.longitude = longitude;
        List<BP_ZoomFinderWrapper.Results> resultLst = new List<BP_ZoomFinderWrapper.Results>();
        
        for (Id accId : accidSet) {
            Account acc = mapAccIdAccount.get(accId);
            BP_ZoomFinderWrapper.Results reslt = createResult(acc, lattitude, longitude);
            resultLst.add(reslt);
        }
        
        dt.results = resultLst;
        dt.centerMap = cntr;
        zfWrapper.data = dt;
        zfWrapper.success = true;
        res.statusCode = 200;
        res.addHeader('HttpOnly', 'true');
        res.responseBody = Blob.valueOf(JSON.serialize(zfWrapper));
    }

    // Create the result for each account
    private static BP_ZoomFinderWrapper.Results createResult(Account acc, Decimal lattitude, Decimal longitude) {
        BP_ZoomFinderWrapper.Results reslt = new BP_ZoomFinderWrapper.Results();
        BP_ZoomFinderWrapper.Address adrs = new BP_ZoomFinderWrapper.Address();
        
        adrs.address1 = String.valueOf(acc.BillingStreet);
        adrs.city = acc.BillingCity;
        adrs.state = acc.BillingState;
        adrs.zip = acc.BillingPostalCode;
        adrs.phone = acc.Phone;
        reslt.address = adrs;
        
        BP_ZoomFinderWrapper.Location loctn = new BP_ZoomFinderWrapper.Location();
        loctn.latitude = acc.BillingLatitude;
        loctn.longitude = acc.BillingLongitude;
        reslt.location = loctn;
        Decimal distanceVal = Decimal.valueOf(Location.getDistance(Location.newInstance(lattitude, longitude), Location.newInstance(acc.BillingLatitude, acc.BillingLongitude), 'km'));
        Decimal distance = distanceVal.setScale(2);
        reslt.dist = distance.doubleValue();
        reslt.company_skey = acc.BP_PowerCerv_Account_Id__c;
        reslt.title = acc.Name;
        reslt.email = acc.WC_Email__c;
        reslt.website = acc.Website;
        
        return reslt;
    }

    // Exception handling
    private static void handleException(RestResponse res, CustomException e, Integer errCode) {
        res.statusCode = errCode;
        res.addHeader('HttpOnly', 'true');
        res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{'error' => new Map<String, Object>{'code' => e.getErrorCode(), 'message' => e.getMessage()}}));
    }

    public class CustomException extends Exception {
        private String errorCode;
        private String message;
        
        public CustomException(String errorCode, String message) {
            this.message = message;
            this.errorCode = errorCode;
        }

        public String getErrorCode() {
            return errorCode;
        }

        public override String getMessage() {
            return message;
        }
    }
}