/***************************************************************************************************************************

Name: B2C_WorkOrderClass_Mulesoft

Copyright © Philips

============================================================================================================================

Purpose: This is a test class for {B2C_WorkOrderClass_Mulesoft} 
 
============================================================================================================================

Test Class:  B2C_WorkOrderClass_Mulesoft_Test

History

VERSION     AUTHOR                  DATE             DETAIL

1.0        Shanvi Kayal	     05/Feb/2025      Made changes for Sonar issues fixed ( User story:3570644 )


***************************************************************************************************************************/
 
@isTest
    public class B2C_WorkOrderClass_Mulesoft_Test {
     // Constants to define parts of a JSON structure used in the test    
    public static final String OPEN_BRACE= '          {' ;
    public static final String CLOSE_BRACE_COMMA= '          },';
    public static final String CLOSE_BRACE= '          }';
    public static final String CLOSE_BRACKET_COMMA = '        ],';
        
      // Constants for JSON structure within the test data
    public static final String BUSINESS_PARTNER_JSON = '            "BusinessPartner": {';
    public static final String ADDRESSES_JSON = '              "Addresses": [';
    public static final String OPEN_BRACE_INDENTED = '                {';
    public static final String ENTITY_UNIQUE_ID_JSON = '                  "EntityUniqueID": "",';
    public static final String CLOSE_BRACE_INDENTED = '                }';
    public static final String CLOSE_BRACKET_COMMA_INDENTED = '              ],' ;
        
            // Business partner types array and entries
    public static final String BUSINESS_PARTNER_TYPES_JSON = '              "BusinessPartnerTypes": [';
    public static final String TYPE_JSON = '                  "Type": ""';
    public static final String CLOSE_BRACE_COMMA_INDENTED = '                },';
        
            // JSON for names related to business partners
    public static final String NAMES_JSON = '              "Names": [';
    public static final String CLOSE_BRACKET_INDENTED = '              ]';
        
            // Closing braces for nested objects
    public static final String CLOSE_BRACE_INDENTED_LEVEL_2 = '            }';
        
            // Address-related fields inside BusinessPartner
    public static final String BUILDING_JSON = '                  "Building": "",';
    public static final String HOUSE_NUMBER_JSON = '                  "HouseNumber": "",';
    public static final String STREET_ADDRESS_LINE2_JSON = '                  "StreetAddressLine2": "",';
    public static final String STREET_ADDRESS_LINE1_JSON = '                  "StreetAddressLine1": "",';
    public static final String CITY_JSON = '                  "City": "",';
    public static final String PO_BOX_POSTAL_CODE_JSON = '                  "POBoxPostalCode": "",';
    public static final String COUNTRY_JSON = '                  "Country": "",';
    public static final String REGION_JSON = '                  "Region": ""';
        
            // Personal information fields within business partner names
    public static final String SUFFIX_JSON = '                  "Suffix": "",';
    public static final String NAME_ID_JSON = '                  "NameID": "",';
    public static final String FIRST_NAME_JSON = '                  "FirstName": "",';
    public static final String LAST_NAME_JSON = '                  "LastName": "",';
    public static final String PREFIX_JSON = '                  "Prefix": ""';
        
            // Communication details
    public static final String LANGUAGE_OF_COMMUNICATION_JSON = '              "LanguageofCommunication": "",';
    public static final String CONTACT_POINTS_JSON = '              "ContactPoints": [';
    public static final String CONTACT_POINT_SYSTEM_EMAIL_JSON = '                  "ContactPointSystem": "EMAIL",';
    public static final String VALUE_JSON = '                  "Value": ""';
    public static final String CONTACT_POINT_SYSTEM_FAX_JSON = '                  "ContactPointSystem": "FAX",';
    public static final String CONTACT_POINT_SYSTEM_PHONE_JSON = '                  "ContactPointSystem": "PHONE",';
    public static final String CONTACT_POINT_USE_PHONE_JSON = '                  "ContactPointUse": "PHONE",';
        
            // Logging and sequencing fields
    public static final String LOG_BOOK_NUMBER_JSON = '            "LogBookNumber": "",';
    public static final String ASSOCIATED_FILE_NAMES_JSON = '            "AssociatedFileNames": "",';
    public static final String MESSAGE_SEQ_NUMBER_JSON = '            "MessageSeqNumber": ""';
    public static final String LOG_SEQ_NUMBER_JSON = '            "LogSeqNumber": "",';
        
            // Incident-related fields
    public static final String INCIDENTS_JSON = '            "Incidents": [';
    public static final String JSON_OBJECT_OPEN = '              {';
    public static final String JSON_OBJECT_CLOSE_COMMA = '              },';
    public static final String JSON_OBJECT_CLOSE = '              }';
        
            // Various closing JSON arrays or objects
    public static final String JSON_ARRAY_CLOSE = '            ],';
    public static final String JSON_CONDITION_CODE = '                "ConditionCode": ""';
    public static final String JSON_CLOSING_BRACE_COMMA = '            },';
    public static final String JSON_ARRAY_CLOSING_BRACKET = '            ]';
        
           // Description field in JSON 
    public static final String JSON_DESCRIPTION_FIELD ='          "Description": "",';
        
            // JSON object start and end
    public static final String JSON_OPENING_BRACE = '            {';
    public static final String JSON_VALUE_EMPTY = '              "Value": ""';
        
            // Service order items array and invoices start
    public static final String JSON_ARRAY_COMMA_END = '          ],';
    public static final String JSON_OBJECT_START = '                  {';
    public static final String JSON_OBJECT_END = '                  }';
        
            // Arrays for service orders, claims, deliveries, and shipments
    public static final String JSON_ARRAY_END = '                ]';
    public static final String JSON_ARRAY_END_SMALL = '          ]';
    public static final String JSON_OBJECT_START_SMALL = '        {';
    public static final String JSON_SERVICE_ORDER_ITEMS_START = '          "ServiceOrderItems": [';
    public static final String JSON_COMMA_END_OBJECT = '        },';
        
            // Invoice and claims-related fields
    public static final String JSON_INVOICES_ARRAY_START = '          "Invoices": [';
    public static final String JSON_CLAIMS_ARRAY_START = '              "Claims": [';
        
            // Invoice and shipment details
    public static final String JSON_INVOICE_NUMBER = '              "InvoiceNumber": ""';
    public static final String JSON_DELIVERIES_START = '          "Deliveries": [';
    public static final String JSON_DELIVERY_ITEMS_START = '              "DeliveryItems": [';
        
         // Shipment and package-related fields   
    public static final String JSON_SHIPMENT_START = '                  "Shipment": {';
    public static final String JSON_PACKAGE_WEIGHT = '                    "PackageWeight": "",';
        
          // Repair details fields  
    public static final String JSON_REPAIR_DETAILS = '          "RepairDetails": {';
    public static final String JSON_PERSON_ROLE_ID = '              "PersonRoleID": ""';
    public static final String JSON_HANDLING_TYPE = '                    "HandlingType": "",';
    public static final String JSON_TOTAL_INVOICE_VALUE = '              "TotalInvoiceValue": ""';
        
          // Pickup details in shipment 
    public static final String JSON_COMMA_END_OBJECT_INTENDED = '                    },';
    public static final String JSON_PICKUP_DETAILS_START =  '                    "PickUpDetails": {';
    

        
        @isTest //positive unit test for the REST API POST call
        static void testInboundMulesoftCall() {
             // Fetching the current user based on the logged-in user's ID
            User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
            System.runAs(thisUser){     // Running the test as the retrieved user to ensure it has the correct permissions
            
            // Creating a new RestRequest object to simulate the REST API call
            RestRequest req = new RestRequest();
            RestResponse res = new RestResponse();

            ///SampleREST.NewAccountRequest wrapper = new SampleREST.NewAccountRequest();
            //wrapper.name = 'Ismail Test Post';
            //wrapper.description = 'This is a test account';

            req.requestURI = '/Workorder_MS/';        // Set the request URI to the endpoint for work orders
            req.httpMethod = 'POST';        // Specify the HTTP method to be POST for creating/updating work orders
            req.requestBody = Blob.valueOf(cdmJson);         // Setting the body of the request using the cdmJson string, which represents the work order data

            // Assigning the request and response objects to the RestContext
            RestContext.request = req;
            RestContext.response = res;
            //TEST for ORD
            // Start the test execution
            Test.startTest(); 
            // Call to the method that handles the upsert (insert or update) of work order information in Salesforc 
            B2C_WorkOrderClass_Mulesoft.upsertWorkOrderInformation();
            
            
            //TEST for ORU
            req.requestBody = Blob.valueOf(cdmJson.replaceall('ORD', 'ORU'));
            RestContext.request = req;
            RestContext.response = res;
            
            B2C_WorkOrderClass_Mulesoft.upsertWorkOrderInformation();
            req.requestBody = Blob.valueOf(cdmJson.replaceall('ORD', 'CLR'));
            RestContext.request = req;
            RestContext.response = res;
            B2C_WorkOrderClass_Mulesoft.upsertWorkOrderInformation();
           
            // End the test execution   
            Test.stopTest();
            
        }
            
        }
        /***********************************************************************************
     * Test case: testConvertCDMtoDSDF
     * Description: This unit test verifies the successful conversion of CDM JSON
     * to DSDF format using the ConvertCDMtoDSDF method.
     ***********************************************************************************/
        
        @isTest //positive unit test for the REST API POST call
        //test B2C_Map_DSDF_CDM_Mulesoft.ConvertCDMtoDSDF
        static void testConvertCDMtoDSDF() {
            User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];         // Fetching the current user based on the logged-in user's ID

            System.runAs(thisUser){
            String cdmJson = B2C_Map_DSDF_CDM_Mulesoft.B2C_CDMJsonString_Mulesoft();        // Calling the method to fetch the initial CDM JSON string
            cdmJson = B2C_Map_DSDF_CDM_Mulesoft.replaceReserveKeywordsInJSON(cdmJson, false);        // Replacing reserved keywords in the CDM JSON, passing false to avoid any specific processing
                
             // Removing values from productDataPurchaseDate_value and repairDataRepairPreferredAppointmentDate_value for the test
            cdmJson = cdmJson.replaceAll('productDataPurchaseDate_value', '');
            cdmJson = cdmJson.replaceAll('repairDataRepairPreferredAppointmentDate_value', '');
                
            // Deserializing the updated CDM JSON string into a WorkOrderWrapperObject_mulesoft object     
            B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft workOrderInformationMs =
                (B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft)
            JSON.deserializeStrict(CDMJson,B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft.class);
            Test.startTest(); 
            B2C_Map_DSDF_CDM_Mulesoft.ConvertCDMtoDSDF(workOrderInformationMs);          // Calling the method that converts the CDM to DSDF format

            Test.stopTest();
        }
        }
        
         /***********************************************************************************
     * Sample JSON test data used in test cases
     * - Header: Contains metadata like type and resource name.
     * - Body: Contains the main service work order data.
     ***********************************************************************************/
        public static String cdmJson =
            '{' +
            '  "Header": {' +  // Start of the Header object, contains metadata for the request
            '    "Type": "json",' +
            '    "Resource": "RepairOrder",' + // Specifies the resource type, which in this case is a "RepairOrder"
            '    "Source": "philips-repair-order-api",' + // The source from where the request originates, here it is the Philips Repair Order API
            '    "X-Correlation-ID": "NA-IT-PHILIPS_DA-9382280-ORD-113-2436218",' +
            '    "CapabilityProvider": "",' + // Placeholder for the system providing the capability, if applicable
            '    "CapabilityConsumer": "2436218",' +
            '    "capabilityConsumerTimestamp": "202112220648291410"' + // Timestamp when the consumer made the request, formatted as 'yyyyMMddHHmmssSSSS'
            '  },' +
            '  "Body": {' +  // Start of the Body object which contains the actual resource data
            '    "ServiceWorkOrder": {' +
            '      "InstalledProduct": {' +
            '        "InstalledProductID": "",' + // Unique ID for the installed product
            '        "DealerProductNumber": "",' +
            '        "SystemInfo": [' + // Start of SystemInfo array, contains system-specific data
            OPEN_BRACE +
            '            "IntegrationStatus": "",' +  // Status of integration with external systems
            '            "InstalledProductSerialNo": ""' +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            '            "InstalledProductSerialNo": "TW902050044948"' +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            '            "InstalledProductSerialNo": ""' +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            '            "InstalledProductID": ""' +  // Placeholder for installed product ID
            CLOSE_BRACE +
            CLOSE_BRACKET_COMMA +
            '        "ProductName": "",' +
            '        "SupplierPurchasePriceCurrency": "",' +
            '        "PurchaseDateTime": "2021-03-26",' +
            '        "SlipDocNumber": "",' +
            '        "SalesDateTime": "",' +
            '        "SupplierDeliveryNote": "",' +
            '        "ProductTypeNumber": "SM5570/10",' +
            '        "SupplierPurchasePrice": "",' +
            '        "Stockware": "",' +
            '        "Color": "",' +
            '        "CashRegisterNumber": "",' +
            '        "FieldInstallationExtensions": "",' +
            '        "ProductionDateTime": "",' +
            '        "FieldInstallationType": "",' +
            '        "NoSerialNumber": "",' +
            '        "AcquisitionType": "",' +
            '        "EAN": "",' +
            '        "ProductionCode": "",' +
            '        "SupplierPurchaseCountry": "",' +
            '        "InstalledDateTime": "",' +
            '        "BusinessPartnerRoles": [' +
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON + // Business partner details
            ADDRESSES_JSON +  // Address details within the business partner
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +  // Unique ID for the business entity
            '                  "AddressId": ""' +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            BUSINESS_PARTNER_TYPES_JSON +
            OPEN_BRACE_INDENTED +
            TYPE_JSON + // Type of business partner
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +
            '                  "NameID": ""' +  // ID of the name entry
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            '                  "FirstName": ""' +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED + // Closing bracket and comma for the array of business partners
            '              "BPUniqueID": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE + // Starting a new object for the business partner
            BUSINESS_PARTNER_JSON +  // Including business partner JSON structure
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            '                  "FirstName": ""' +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            '              "BPUniqueID": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA + // Closing brace for business partner details with a comma
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON +
            ADDRESSES_JSON +
            OPEN_BRACE_INDENTED +
            BUILDING_JSON +
            HOUSE_NUMBER_JSON +
            STREET_ADDRESS_LINE2_JSON +
            STREET_ADDRESS_LINE1_JSON +
            CITY_JSON +
            PO_BOX_POSTAL_CODE_JSON +
            COUNTRY_JSON +
            REGION_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            BUSINESS_PARTNER_TYPES_JSON +  // Types of business partner
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +
            SUFFIX_JSON + // Suffix for the name (e.g., Herr)
            NAME_ID_JSON +  // First name of the business partner
            FIRST_NAME_JSON + // Last name of the business partner
            LAST_NAME_JSON +
            PREFIX_JSON +
            CLOSE_BRACE_INDENTED +  // Closing name object
            CLOSE_BRACKET_COMMA_INDENTED +
            LANGUAGE_OF_COMMUNICATION_JSON +
            CONTACT_POINTS_JSON +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_EMAIL_JSON +
            VALUE_JSON + 
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_FAX_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +  // Phone number for the contact point
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON +
            ADDRESSES_JSON +
            OPEN_BRACE_INDENTED +
            BUILDING_JSON +
            HOUSE_NUMBER_JSON +
            '                  "StreetAddressLine2": "5/7",' +
            '                  "StreetAddressLine1": "Limanowskiego",' +
            '                  "City": "Szczecinek",' +
            '                  "POBoxPostalCode": "78-400",' +
            '                  "Country": "PL",' +
            '                  "Region": "",' +
            '                  "AddressId": "Wiśniewski"' +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            BUSINESS_PARTNER_TYPES_JSON +
            OPEN_BRACE_INDENTED +
            '                  "Type": "E"' +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +
            '                  "Suffix": "Herr",' +
            '                  "FirstName": "Marek",' +
            '                  "LastName": "Polska",' +
            PREFIX_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            '              "LanguageofCommunication": "ENU",' +
            CONTACT_POINTS_JSON +
            OPEN_BRACE_INDENTED +
            '                  "ContactPointSystem": "marekw200490@gmail.com",' +
            '                  "Value": "EMAIL"' +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            '                  "ContactPointSystem": "",' +
            '                  "Value": "FAX"' +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            '                  "Value": "+48516143810"' +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON +
            ADDRESSES_JSON +
            OPEN_BRACE_INDENTED +
            BUILDING_JSON +
            HOUSE_NUMBER_JSON +
            STREET_ADDRESS_LINE2_JSON +
            STREET_ADDRESS_LINE1_JSON +
            CITY_JSON +
            PO_BOX_POSTAL_CODE_JSON +
            COUNTRY_JSON +
            REGION_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            BUSINESS_PARTNER_TYPES_JSON +
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +
            SUFFIX_JSON +
            NAME_ID_JSON +
            FIRST_NAME_JSON +
            LAST_NAME_JSON +
            PREFIX_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            LANGUAGE_OF_COMMUNICATION_JSON +
            CONTACT_POINTS_JSON +
            OPEN_BRACE_INDENTED +
            '                  "ContactPointUse": "EMAIL",' +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            '                  "ContactPointUse": "FAX",' +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_USE_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_USE_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON +
            ADDRESSES_JSON +
            OPEN_BRACE_INDENTED +
            BUILDING_JSON +
            HOUSE_NUMBER_JSON +
            STREET_ADDRESS_LINE2_JSON +
            STREET_ADDRESS_LINE1_JSON +
            CITY_JSON +
            PO_BOX_POSTAL_CODE_JSON +
            COUNTRY_JSON +
            REGION_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            BUSINESS_PARTNER_TYPES_JSON +
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +
            SUFFIX_JSON +
            NAME_ID_JSON +
            FIRST_NAME_JSON +
            LAST_NAME_JSON +
            PREFIX_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            LANGUAGE_OF_COMMUNICATION_JSON +
            CONTACT_POINTS_JSON +
            OPEN_BRACE_INDENTED +
            '                  "ContactPointUse": "EMAIL",' +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            '                  "ContactPointUse": "FAX",' +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_USE_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_USE_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON +
            ADDRESSES_JSON +
            OPEN_BRACE_INDENTED +
            BUILDING_JSON +
            HOUSE_NUMBER_JSON +
            STREET_ADDRESS_LINE2_JSON +
            STREET_ADDRESS_LINE1_JSON +
            CITY_JSON +
            PO_BOX_POSTAL_CODE_JSON +
            COUNTRY_JSON +
            REGION_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            BUSINESS_PARTNER_TYPES_JSON +
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +
            SUFFIX_JSON +
            NAME_ID_JSON +
            FIRST_NAME_JSON +
            LAST_NAME_JSON +
            PREFIX_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            LANGUAGE_OF_COMMUNICATION_JSON +
            CONTACT_POINTS_JSON +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_EMAIL_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_FAX_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON +
            ADDRESSES_JSON +
            OPEN_BRACE_INDENTED +
            BUILDING_JSON +
            HOUSE_NUMBER_JSON +
            STREET_ADDRESS_LINE2_JSON +
            STREET_ADDRESS_LINE1_JSON +
            CITY_JSON +
            PO_BOX_POSTAL_CODE_JSON +
            COUNTRY_JSON +
            REGION_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            BUSINESS_PARTNER_TYPES_JSON +
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +
            SUFFIX_JSON +
            NAME_ID_JSON +
            FIRST_NAME_JSON +
            LAST_NAME_JSON +
            PREFIX_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            LANGUAGE_OF_COMMUNICATION_JSON +
            CONTACT_POINTS_JSON +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_EMAIL_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_FAX_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON +
            ADDRESSES_JSON +
            OPEN_BRACE_INDENTED +
            BUILDING_JSON +
            HOUSE_NUMBER_JSON +
            STREET_ADDRESS_LINE2_JSON +
            STREET_ADDRESS_LINE1_JSON +
            CITY_JSON +
            PO_BOX_POSTAL_CODE_JSON +
            COUNTRY_JSON +
            REGION_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            BUSINESS_PARTNER_TYPES_JSON +
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +
            SUFFIX_JSON +
            NAME_ID_JSON +
            FIRST_NAME_JSON +
            LAST_NAME_JSON +
            PREFIX_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            LANGUAGE_OF_COMMUNICATION_JSON +
            CONTACT_POINTS_JSON +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_EMAIL_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_FAX_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON +
            ADDRESSES_JSON +
            OPEN_BRACE_INDENTED +
            BUILDING_JSON +
            HOUSE_NUMBER_JSON +
            STREET_ADDRESS_LINE2_JSON +
            STREET_ADDRESS_LINE1_JSON +
            CITY_JSON +
            PO_BOX_POSTAL_CODE_JSON +
            COUNTRY_JSON +
            REGION_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            BUSINESS_PARTNER_TYPES_JSON +
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +
            SUFFIX_JSON +
            NAME_ID_JSON +
            FIRST_NAME_JSON +
            LAST_NAME_JSON +
            PREFIX_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            LANGUAGE_OF_COMMUNICATION_JSON +
            CONTACT_POINTS_JSON +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_EMAIL_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_FAX_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            BUSINESS_PARTNER_JSON +
            ADDRESSES_JSON +
            OPEN_BRACE_INDENTED +
            BUILDING_JSON +
            HOUSE_NUMBER_JSON +
            STREET_ADDRESS_LINE2_JSON +
            STREET_ADDRESS_LINE1_JSON +
            CITY_JSON +
            PO_BOX_POSTAL_CODE_JSON +
            COUNTRY_JSON +
            REGION_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            BUSINESS_PARTNER_TYPES_JSON +
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            NAMES_JSON +
            OPEN_BRACE_INDENTED +
            ENTITY_UNIQUE_ID_JSON +
            SUFFIX_JSON +
            NAME_ID_JSON +
            FIRST_NAME_JSON +
            LAST_NAME_JSON +
            PREFIX_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            LANGUAGE_OF_COMMUNICATION_JSON +
            CONTACT_POINTS_JSON +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_EMAIL_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_FAX_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_COMMA_INDENTED +
            OPEN_BRACE_INDENTED +
            CONTACT_POINT_SYSTEM_PHONE_JSON +
            VALUE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            CLOSE_BRACE +
            CLOSE_BRACKET_COMMA +
            '        "ActivityLogs": [' +
            OPEN_BRACE +
            '            "ForwarderData": "",' +
            '            "ActivityType": "SHIPMENT",' +
            LOG_BOOK_NUMBER_JSON +
            ASSOCIATED_FILE_NAMES_JSON +
            MESSAGE_SEQ_NUMBER_JSON +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            '            "ForwarderData": "",' +
            '            "ActivityType": "SHIPMENT",' +
            LOG_BOOK_NUMBER_JSON +
            ASSOCIATED_FILE_NAMES_JSON +
            MESSAGE_SEQ_NUMBER_JSON +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            '            "CommentExternal": "",' +
            LOG_BOOK_NUMBER_JSON +
            '            "CreditDocumentNumber": "",' +
            LOG_SEQ_NUMBER_JSON +
            '            "CommentInternal": "",' +
            ASSOCIATED_FILE_NAMES_JSON +
            MESSAGE_SEQ_NUMBER_JSON +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            LOG_SEQ_NUMBER_JSON +
            MESSAGE_SEQ_NUMBER_JSON +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            LOG_SEQ_NUMBER_JSON +
            MESSAGE_SEQ_NUMBER_JSON +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            '            "CostCategory": "",' +
            MESSAGE_SEQ_NUMBER_JSON +
            CLOSE_BRACE +
            CLOSE_BRACKET_COMMA +
            '        "CasesReported": [' +
            OPEN_BRACE +
            INCIDENTS_JSON +
            JSON_OBJECT_OPEN +
            '                "IncidentType": "",' +
            '                "IncidentDetails": "",' +
            '                "IncidentSystem": "",' +
            '                "IncidentNumber": "",' +
            '                "IncidentParentNumber": ""' +
            JSON_OBJECT_CLOSE_COMMA +
            JSON_OBJECT_OPEN +
            '                "IncidentNumber": "InfoTip PL"' +
            JSON_OBJECT_CLOSE +
            JSON_ARRAY_CLOSE +
            '            "VersionNumber": "14",' +
            '            "LastUpdatedDateTime": "",' +
            '            "CaseExtensions": [' +
            JSON_OBJECT_OPEN +
           JSON_CONDITION_CODE +
            JSON_OBJECT_CLOSE_COMMA +
            JSON_OBJECT_OPEN +
           JSON_CONDITION_CODE +
            JSON_OBJECT_CLOSE +
            JSON_ARRAY_CLOSE +
            '            "LoggedByUser": "",' +
            '            "CaseStatus": {' +
            '              "Description": "",' +
            '              "Code": ""' +
            JSON_CLOSING_BRACE_COMMA +
            '            "UserLanguage": ""' +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            '            "UserLanguage": "ORD"' +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            '            "CaseExtensions": [' +
            JSON_OBJECT_OPEN +
            '                "Extensions": "",' +
           JSON_CONDITION_CODE +
            JSON_OBJECT_CLOSE +
            JSON_ARRAY_CLOSING_BRACKET +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            INCIDENTS_JSON +
            JSON_OBJECT_OPEN +
            '                "ErrorDescription": "nie wykrywa dozownika gorącej wody. Po zmianie filtra wody nie można przepłukać urządzenia i dokończyć zmiany filtra.",' +
            '                "ErrorConditionCode": "",' +
            '                "ErrorCode": ""' +
            JSON_OBJECT_CLOSE_COMMA +
            JSON_OBJECT_OPEN +
            '                "ErrorDescription": "",' +
            '                "ErrorSymptomCode": ""' +
            JSON_OBJECT_CLOSE +
            JSON_ARRAY_CLOSING_BRACKET +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            INCIDENTS_JSON +
            JSON_OBJECT_OPEN +
            '                "IncidentNumber": ""' +
            JSON_OBJECT_CLOSE +
            JSON_ARRAY_CLOSING_BRACKET +
            CLOSE_BRACE_COMMA +
            OPEN_BRACE +
            '            "TechnicalReportNumber": "",' +
            INCIDENTS_JSON +
            JSON_OBJECT_OPEN +
            '                "InitialFailure": "",' +
            '                "ProductionFailure": "",' +
            '                "ErrorSymptomCode": "",' +
            '                "ErrorCode": ""' +
            JSON_OBJECT_CLOSE +
            JSON_ARRAY_CLOSING_BRACKET +
            CLOSE_BRACE +
            CLOSE_BRACKET_COMMA +
            '        "ManufacturerName": "Philips",' +
            '        "AssociatedWorkshopNumber": "",' +
            '        "ManufacturerNumber": "",' +
            '        "ManufacturerCountry": "PL",' +
            '        "Warranty": [' +
            OPEN_BRACE +
            '            "AccessoriesExtensions": "",' +
            '            "WarrantyCardSeries": "",' +
            '            "Attachments": [' +
            JSON_OBJECT_OPEN +
            '                "Url": "false"' +
            JSON_OBJECT_CLOSE +
            JSON_ARRAY_CLOSE +
            '            "SecondSerialNumber": "",' +
            '            "Accessories": "",' +
            '            "ExtendedGuaranteeType": "",' +
            '            "WarrantyCardNumber": "",' +
            '            "ExtendedGuaranteeNumber": ""' +
            CLOSE_BRACE +
            CLOSE_BRACKET_COMMA +
            '        "CatalogItems": [' +
            OPEN_BRACE +
            '            "ProductHierarchy": {' +
            '              "OpCompany": "Philips-DA"' +
            JSON_CLOSING_BRACE_COMMA +
            '            "Family": ""' +
            CLOSE_BRACE +
            CLOSE_BRACKET_COMMA +
            '        "Location": {' +
            '          "LocationNumber": "IT-PHILIPS_DA-9382280",' +
            '          "LocationType": "WORKSHOP",' +
            JSON_DESCRIPTION_FIELD +
            '          "AdditionalName": "Niku Serwis",' +
            '          "ContactPoints": [' +
            JSON_OPENING_BRACE +
            '              "ContactPointSystem": "PHONE",' +
            '              "EntityUniqueID": "",' +
            '              "ContactPointId": "2436218",' +
            '              "Value": "61 853 44 44"' +
            JSON_CLOSING_BRACE_COMMA +
            JSON_OPENING_BRACE +
            '              "ContactPointSystem": "PHONE",' +
            JSON_VALUE_EMPTY +
            JSON_CLOSING_BRACE_COMMA +
            JSON_OPENING_BRACE +
            '              "ContactPointSystem": "EMAIL",' +
            '              "Value": "killemail@infotip.de"' +
            JSON_CLOSING_BRACE_COMMA +
            JSON_OPENING_BRACE +
            '              "ContactPointSystem": "FAX",' +
            JSON_VALUE_EMPTY +
            JSON_CLOSING_BRACE_COMMA +
            JSON_OPENING_BRACE +
            '              "ContactPointSystem": "FAX",' +
            JSON_VALUE_EMPTY +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            '          "LocationID": "",' +
            '          "LocationCode": "QUADRA-NET 780033",' +
            '          "Title": "",' +
            '          "Addresses": [' +
            JSON_OPENING_BRACE +
            '              "StreetAddressLine2": "",' +
            '              "StreetAddressLine1": "ul. Jana Czochralskiego 8 ",' +
            '              "City": "Poznań",' +
            '              "POBoxPostalCode": "61-248",' +
            '              "Country": "PL",' +
            '              "Region": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            '          "ContactPersons": [' +
            JSON_OPENING_BRACE +
            '              "Person": {' +
            '                "Names": [' +
            JSON_OBJECT_START +
            '                    "FirstName": ""' +
            JSON_OBJECT_END +
            JSON_ARRAY_END +
            JSON_OBJECT_CLOSE +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            '        }' +
            '      },' +
            '      "ServiceOrders": [' +
            JSON_OBJECT_START_SMALL +
            JSON_SERVICE_ORDER_ITEMS_START +
            JSON_OPENING_BRACE +
            '              "OrderItemNumber": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            '          "OrderNumber": "",' +
            JSON_INVOICES_ARRAY_START +
            JSON_OPENING_BRACE +
            JSON_CLAIMS_ARRAY_START +
            OPEN_BRACE_INDENTED +
            '                  "ClaimedValue": ""' +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            JSON_INVOICE_NUMBER +
            JSON_CLOSING_BRACE_COMMA +
            JSON_OPENING_BRACE +
            JSON_INVOICE_NUMBER +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            '          "ServiceOrderType": "REPLACE",' +
            '          "ReplacementDetails": {' +
            '            "ReplaceReason": "",' +
            '            "ReplacementType": ""' +
            CLOSE_BRACE_COMMA +
            JSON_DELIVERIES_START +
            JSON_OPENING_BRACE +
           JSON_DELIVERY_ITEMS_START +
            OPEN_BRACE_INDENTED +
            JSON_SHIPMENT_START +
            JSON_PACKAGE_WEIGHT +
            '                    "PackageNumber": ""' +
            JSON_OBJECT_END +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            JSON_DESCRIPTION_FIELD +
            '          "OrderID": "",' +
            JSON_REPAIR_DETAILS +
            '            "PreviousRepairNumber": "",' +
            '            "RepairCode": "",' +
            '            "Timeframe": "",' +
            '            "RepairOOWRequested": "",' +
            '            "RepairOrigin": "",' +
            '            "PreviousRepairDate": "",' +
            '            "RepairPrice": "",' +
            '            "CustomerFixDateTime": "",' +
            '            "PreferredAppointmentInfo": "",' +
            '            "RepairFeeLimit": "",' +
            '            "PreferredAppointmentDateTime": "-",' +
            '            "RepairPriceConfirmed": ""' +
            CLOSE_BRACE_COMMA +
            '          "HandlingTypeCode": "",' +
            '          "OrderCreatedDateTime": "2021-10-22T09:40:03",' +
            '          "Currency": "",' +
            '          "AssociatedPersons": [' +
            JSON_OPENING_BRACE +
            JSON_PERSON_ROLE_ID +
            JSON_CLOSING_BRACE_COMMA +
            JSON_OPENING_BRACE +
            JSON_PERSON_ROLE_ID +
            JSON_CLOSING_BRACE_COMMA +
            JSON_OPENING_BRACE +
            JSON_PERSON_ROLE_ID +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            '          "OrderCreatedBy": "",' +
            '          "TypeOfAccounting": "",' +
            JSON_SERVICE_ORDER_ITEMS_START +
            JSON_OPENING_BRACE +
            '              "SoftwareVersion_New": "",' +
            '              "SoftwareVersion_Previous": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            '          "HandlingCustomerGroup": "E",' +
            '          "ServiceOrderType": "REPAIR"' +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            JSON_INVOICES_ARRAY_START +
            JSON_OPENING_BRACE +
            '              "InvoiceType": "CONSUMER",' +
            '              "InvoiceItems": [' +
            OPEN_BRACE_INDENTED +
            '                  "OrderValue": "-----",' +
            '                  "Payment": {' +
            JSON_HANDLING_TYPE +
            '                    "AdditionalCodes": "-",' +
            '                    "IdentificationCode": "",' +
            '                    "BankDetails": "",' +
            '                    "HolderName": "",' +
            '                    "Number": "",' +
            '                    "Currency": ""' +
            JSON_OBJECT_END +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            JSON_TOTAL_INVOICE_VALUE +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            JSON_INVOICES_ARRAY_START +
            JSON_OPENING_BRACE +
            JSON_TOTAL_INVOICE_VALUE +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            JSON_DELIVERIES_START +
            JSON_OPENING_BRACE +
           JSON_DELIVERY_ITEMS_START +
            OPEN_BRACE_INDENTED +
            JSON_SHIPMENT_START +
            JSON_HANDLING_TYPE +
            '                    "PackagingDepot": "",' +
            '                    "DropDetails": {' +
            '                      "OwnDeliveryParcelStation": ""' +
            JSON_COMMA_END_OBJECT_INTENDED +
            JSON_PACKAGE_WEIGHT +
            '                    "OrderNumber": "",' +
            '                    "ShippingReceivingDepot": "",' +
            '                    "ShippingOrderingDepot": "",' +
            '                    "ShippingInformationLabelInfo": "-",' +
            '                    "ShippingCancellationDigit": "",' +
            '                    "ShippingNumber": "",' +
            '                    "Currency": "",' +
            '                    "ShippingParcelLabelNumber": "",' +
            '                    "PackageLength": "",' +
            '                    "Status": "",' +
            '                    "ShippingType": "PICKUP",' +
           JSON_PICKUP_DETAILS_START +
            '                      "OwnPickupParcelStation": "",' +
            '                      "PreferredPickupDateTime": "-"' +
            JSON_COMMA_END_OBJECT_INTENDED +
            '                    "InvoiceID": "",' +
            '                    "PackageNumber": "",' +
            '                    "PackageContainertype": "",' +
            '                    "PackageHeight": "",' +
            '                    "PackageWidth": "",' +
            '                    "PackagingCountry": ""' +
            JSON_OBJECT_END +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            '              "DeliveryDateTime": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            JSON_INVOICES_ARRAY_START +
            JSON_OPENING_BRACE +
            JSON_TOTAL_INVOICE_VALUE +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            JSON_DELIVERIES_START +
            JSON_OPENING_BRACE +
           JSON_DELIVERY_ITEMS_START +
            OPEN_BRACE_INDENTED +
            JSON_SHIPMENT_START +
            '                    "DropDetails": {' +
            '                      "PreferredDeliveryDateTime": "-",' +
            '                      "OwnDeliveryParcelStation": ""' +
            JSON_COMMA_END_OBJECT_INTENDED +
            '                    "OrderNumber": "",' +
            '                    "Currency": "",' +
            '                    "ShippingType": "RETURN",' +
            '                    "InvoiceID": ""' +
            JSON_OBJECT_END +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            '              "DeliveryDateTime": ""' +
            JSON_CLOSING_BRACE_COMMA +
            JSON_OPENING_BRACE +
           JSON_DELIVERY_ITEMS_START +
            OPEN_BRACE_INDENTED +
            JSON_SHIPMENT_START +
            JSON_HANDLING_TYPE +
            '                    "PackagingDepot": "",' +
            JSON_PACKAGE_WEIGHT +
            '                    "ShippingReceivingDepot": "",' +
            '                    "ShippingOrderingDepot": "",' +
            '                    "ShippingInformationLabelInfo": "-",' +
            '                    "ShippingCancellationDigit": "",' +
            '                    "ShippingNumber": "",' +
            '                    "ShippingParcelLabelNumber": "",' +
            '                    "PackageLength": "",' +
            '                    "Status": "",' +
            '                    "ShippingType": "RETURN",' +
           JSON_PICKUP_DETAILS_START +
            '                      "OwnPickupParcelStation": "",' +
            '                      "PreferredPickupDateTime": ""' +
            JSON_COMMA_END_OBJECT_INTENDED +
            '                    "PackageNumber": "",' +
            '                    "PackageContainertype": "",' +
            '                    "PackageHeight": "",' +
            '                    "PackageWidth": "",' +
            '                    "PackagingCountry": ""' +
            JSON_OBJECT_END +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            JSON_DESCRIPTION_FIELD +
            '          "ExtendedCode": "",' +
            JSON_REPAIR_DETAILS +
            '            "StartDateTime": "-",' +
            '            "EndDateTime": "-"' +
            CLOSE_BRACE_COMMA +
            '          "OrderCreatedDateTime": "2021-10-22T11:40:03",' +
            '          "Status": "113",' +
            '          "AssociatedPersons": [' +
            JSON_OPENING_BRACE +
            '              "Person": {' +
            '                "Names": [' +
            JSON_OBJECT_START +
            '                    "FirstName": ""' +
            JSON_OBJECT_END +
            JSON_ARRAY_END +
            JSON_OBJECT_CLOSE +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            JSON_INVOICES_ARRAY_START +
            JSON_OPENING_BRACE +
            JSON_CLAIMS_ARRAY_START +
            OPEN_BRACE_INDENTED +
            '                  "OutgoingDateTime": "",' +
            '                  "CountrySalesOrigin": "",' +
            '                  "ClaimActivity": "",' +
            '                  "AuthorizationNumber": "",' +
            '                  "RelatedCreditNoteIDNumber": "",' +
            '                  "StockIndicator": "",' +
            '                  "SecondSerialNumber": "",' +
            '                  "IncomingDateTime": "",' +
            '                  "RelatedClaimIDNumber": "",' +
            '                  "Taxes": "-",' +
            '                  "Currency": "",' +
            '                  "GuranteeCode": ""' +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_INDENTED +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            '          "BusinessPartnerRoles": [' +
            JSON_OPENING_BRACE +
            '              "BusinessPartner": {' +
            '                "BusinessPartnerTypes": [' +
            JSON_OBJECT_START +
            '                    "Type": ""' +
            JSON_OBJECT_END +
            JSON_ARRAY_END +
            JSON_OBJECT_CLOSE +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            '          "LinkedOrderID": "",' +
            JSON_INVOICES_ARRAY_START +
            JSON_OPENING_BRACE +
            JSON_CLAIMS_ARRAY_START +
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            '              "InvoiceType": "",' +
            JSON_INVOICE_NUMBER +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            '          "OrderID": "",' +
            JSON_REPAIR_DETAILS +
            '            "RepairCode": ""' +
            CLOSE_BRACE_COMMA +
            '          "Attachments": [' +
            JSON_OPENING_BRACE +
            '              "Hash": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            '          "ExtendedCode": "",' +
            JSON_SERVICE_ORDER_ITEMS_START +
            JSON_OPENING_BRACE +
            '              "OrderItemNumber": "",' +
            '              "TargetQuantity": "",' +
            '              "Currency": "",' +
            '              "NetValue": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            '          "ConditionCode": "",' +
            '          "ServiceOrderType": "SPAREPARTS",' +
            '          "SectionCode": "",' +
            '          "SparePartDetails": {' +
            '            "PartDataNTFCode": "",' +
            '            "ColourSelection": "",' +
            '            "PositionNumber": "",' +
            '            "MaterialPrice": "",' +
            '            "PartDataBoardID": "",' +
            '            "MaterialType": "",' +
            '            "CatalogueItemID": "",' +
            '            "PartDataBoardDescription": "",' +
            '            "MaterialStatus": "",' +
            '            "CounterStartColour": "",' +
            '            "CounterEndBlack": "",' +
            '            "MaterialSubstitute": "",' +
            '            "MainFlagIRIS": "",' +
            '            "MaterialCode": "",' +
            '            "CounterStartBlack": ""' +
            CLOSE_BRACE_COMMA +
            JSON_DELIVERIES_START +
            JSON_OPENING_BRACE +
            '              "Status": "",' +
           JSON_DELIVERY_ITEMS_START +
            OPEN_BRACE_INDENTED +
            JSON_SHIPMENT_START +
           JSON_PICKUP_DETAILS_START +
            '                      "ReturnLocationDetails": {' +
            '                        "LocationCode": ""' +
            '                      }' +
            '                    }' +
            JSON_OBJECT_END +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            '              "DeliveryDateTime": "",' +
            '              "DeliveryNumber": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            JSON_INVOICES_ARRAY_START +
            JSON_OPENING_BRACE +
            JSON_CLAIMS_ARRAY_START +
            OPEN_BRACE_INDENTED +
            TYPE_JSON +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            '              "Currency": "",' +
            '              "InvoiceItems": [' +
            OPEN_BRACE_INDENTED +
            '                  "OrderValue": "",' +
            '                  "MaterialNumber": ""' +
            CLOSE_BRACE_INDENTED +
            CLOSE_BRACKET_COMMA_INDENTED +
            JSON_TOTAL_INVOICE_VALUE +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_COMMA_END +
            JSON_SERVICE_ORDER_ITEMS_START +
            JSON_OPENING_BRACE +
            '              "TargetQuantity": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            '          "Attachments": [' +
            JSON_OPENING_BRACE +
            '              "Description": "",' +
            '              "Title": "",' +
            '              "Data": "",' +
            '              "Hash": "",' +
            '              "MimeType": "",' +
            '              "Url": "https://www.infotip-rts.com/Issue.xhtml?Action=CallCC&OrderId=IS-PHILIPS_DA-9382280-1A459809-008F3050&Check=5724ad3f822800ff10f27864d1e9152c",' +
            '              "AlgorithmUsed": "",' +
            '              "SequenceNumber": ""' +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            JSON_COMMA_END_OBJECT +
            JSON_OBJECT_START_SMALL +
            '          "BusinessPartnerRoles": [' +
            JSON_OPENING_BRACE +
            '              "BusinessPartner": {' +
            '                "BusinessPartnerTypes": [' +
            JSON_OBJECT_START +
            '                    "Type": ""' +
            JSON_OBJECT_END +
            '                ],' +
            '                "LanguageofCommunication": ""' +
            JSON_OBJECT_CLOSE +
            CLOSE_BRACE_INDENTED_LEVEL_2 +
            JSON_ARRAY_END_SMALL +
            '        }' +
            '      ]' +
            '    }' +
            '  }' +
            '}';
    }