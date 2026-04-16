@isTest
    public class B2C_MulesoftService_PreciselyTestclass {

    @isTest
    static void mulesoftCallout_Test()
    {    
        Id accRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();

        Account acc = new Account();
        acc.LastName = 'Test Account';
        acc.PersonEmail = 'Test@tt.com';
        acc.RecordTypeId = accRecordType;
        insert acc;

        B2C_Precisely_ISOCode__c isocode = new B2C_Precisely_ISOCode__c();
        isocode.Name = 'Netherlands';
        isocode.ISO_Code__c = 'NLD';
        insert isocode;

        String AccCountryName ='Netherlands';
        String AccPostalCode ='5658 BE';
        String recordId = acc.Id;
        String AccCity ='';
        String accStateCode ='';
        String accStreet=''; 
        String houseNumber='10';
        String AccCountrycode='NLD';
        String accBorough = '';
        Boolean iscitysearch=False;
        String countryName ='NLD';

        Test.setMock(HttpCalloutMock.class, new B2C_PreciselyMulesoftServicesMock(true));
        B2C_PreciselyResponseWrapper resp = new B2C_PreciselyResponseWrapper();

        test.startTest();
        string CountryISO = B2C_MulesoftService_Precisely.getISOCode(AccCountryName);
        List< Object> Addressresults = B2C_MulesoftService_Precisely.mulesoftResponse('Netherlands', '5658 BE' ,'', '', '', '');

        test.stopTest();
    }

    @isTest
    static void autoCompleteResponse_Test()
    {    
        Id accRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();

        Account acc = new Account();
        acc.LastName = 'Test Account';
        acc.PersonEmail = 'Test@tt.com';
        acc.RecordTypeId = accRecordType;
        insert acc;

        String AccCountryName ='Netherlands';
        String AccPostalCode ='5658 BE';
        String recordId = acc.Id;
        String AccCity ='Eindhoven';
        String accStateCode ='NB';
        String accStreet='Zandkasteel'; 
        String houseNumber='10';
        String AccCountrycode='NL';
        String accBorough = '';
        Boolean iscitysearch=False;
        String countryName ='NL';
        String appartment ='';

        B2C_Precisely_ISOCode__c isocode = new B2C_Precisely_ISOCode__c();
        isocode.Name = 'Netherlands';
        isocode.ISO_Code__c = 'NLD';
        insert isocode;   

        B2C_Trillium_StreetHouseNum__c streethouse = new B2C_Trillium_StreetHouseNum__c();
        streethouse.Name ='Netherlands';
        streethouse.Country__c='NL';
        streethouse.Country_Required__c=False;
        streethouse.Street_Required__c =False;
        insert streethouse;

        Test.setMock(HttpCalloutMock.class, new B2C_PreciselyMulesoftServicesMock(true));
        B2C_PreciselyResponseWrapper resp = new B2C_PreciselyResponseWrapper();
        test.startTest();
        string CountryISO = B2C_MulesoftService_Precisely.getISOCode(AccCountryName);
        List<String> Addressresults = B2C_MulesoftService_Precisely.autoCompleteResponse( AccCountryName, AccPostalCode , '', recordId, AccCity,  AccStreet,iscitysearch);
        boolean isSuccess = B2C_MulesoftService_Precisely.getSaveAddress( acc.Id,  
            'Alternate Address,Shipping Address,Billing Address,Home Address,Mailing Address', 
            AccCountrycode ,  AccPostalCode ,  accStateCode, accCity, accStreet, houseNumber,accBorough,countryName,appartment);
               System.AssertEquals(true,isSuccess);

        test.stopTest();
    }

    @isTest
    static void createErrorlog_Test()
    {    
        Id accRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();

        Account acc = new Account();
        acc.LastName = 'Test Account';
        acc.PersonEmail = 'Test@tt.com';
        acc.RecordTypeId = accRecordType;
        insert acc;

        String AccCountryName ='India';
        String AccPostalCode ='63045';
        String recordId = acc.Id;
        String AccCity ='';
        String accStateCode ='';
        String accStreet=''; 
        String houseNumber='10';
        String AccCountrycode='IN';
        String accBorough = '';
        Boolean iscitysearch=False;
        String countryName ='IN';
        String appartment ='';

        B2C_Precisely_ISOCode__c isocode = new B2C_Precisely_ISOCode__c();
        isocode.Name = 'India';
        isocode.ISO_Code__c = 'IND';
        insert isocode;   

        B2C_Trillium_StreetHouseNum__c streethouse = new B2C_Trillium_StreetHouseNum__c();
        streethouse.Name ='Netherlands';
        streethouse.Country__c='NL';
        streethouse.Country_Required__c=False;
        streethouse.Street_Required__c =False;
        insert streethouse;

        Test.setMock(HttpCalloutMock.class, new B2C_PreciselyMulesoftServicesMock(true));
        B2C_PreciselyResponseWrapper resp = new B2C_PreciselyResponseWrapper();
        test.startTest();
        string CountryISO = B2C_MulesoftService_Precisely.getISOCode(AccCountryName);
        List<String> Addressresults = B2C_MulesoftService_Precisely.autoCompleteResponse( AccCountryName, AccPostalCode , '', recordId, AccCity,  AccStreet,iscitysearch);
        boolean isSuccess = B2C_MulesoftService_Precisely.getSaveAddress( acc.Id,  
                'Alternate Address,Shipping Address,Billing Address,Home Address,Mailing Address',
                AccCountrycode ,  AccPostalCode ,  accStateCode, accCity, accStreet, houseNumber,accBorough,countryName,appartment);
        boolean iserrLogRec= B2C_MulesoftService_Precisely.createErrorLog('B2C_MulesoftService_Precisely.autoCompleteResponse',
                'autoCompleteResponse','New','Invalid Pincode');
                      System.AssertEquals(true,isSuccess);
                System.AssertEquals(true,iserrLogRec);
        test.stopTest();
    }
}