@isTest(SeeAllData=false)
public class WC_ShipmentFedexCalloutTest {
	@TestSetup
    static void setupTestData() {
        List<WC_Claim__c> claimList= WC_TestDataFactory.createClaim(false,2);
        claimList[0].WC_Claim_Country__c = 'CA';
        claimList[0].wc_ClaimType__c ='E';
        claimList[0].wc_With_Return__c = true;
        insert claimList;
        Account soldto = [SELECT Id, Name,WC_Email__c FROM ACcount WHERE Id=:claimList[0].WC_Dealer_Sold_To_Identification__c LIMIT 1];
        soldto.WC_Email__c = 'partner.malave.thanusha@philips.com';
        soldto.WC_Language__c = 'en';
        soldto.Name = 'TestDate ShipTo';
        soldto.Phone = '9999999999';        
        update soldto;
        Account shipto = [SELECT Id, Name,WC_Home_Address__Street__s FROM ACcount WHERE Id=:claimList[0].WC_Dealer_Ship_To_Identification__c LIMIT 1];
        shipto.WC_Home_Address__Street__s = 'WC_Home_Address__Street__sWC_Home_Address__Street__s'+
            'WC_Home_Address__Street__sWC_Home_Address__Street__sWC_Home_Address__Street__sWC_Home_Address__Street__s';
        update shipto;
        Master_Product__c productModel = [SELECT Name,WC_Product_Group__c FROM Master_Product__c WHERE Id=:claimList[0].WC_Product_Model__c LIMIT 1];
        WC_Product_Group__c productGroup = [SELECT Name FROM WC_Product_Group__c WHERE Id=:productModel.WC_Product_Group__c LIMIT 1];
        productGroup.Name = '6300';
        update productGroup;
        
        List<WC_CalloutConfigurations__c> lstCC=new List<WC_CalloutConfigurations__c>();
        lstCC=createCalloutConfig(True);
        
        

    }

    @isTest
    static void testWC_ClaimEscalationBatch() {
        
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID() limit 1];
        System.runAs(testuser1){
            WC_Claim__c updatedClaims = [SELECT Id, WC_Q_R_Symptom_Coding_Id__c,WC_Product_Model__r.WC_Product_Group__r.Name,
                        WC_Unit_of_measure__c,WC_Weight__c,
                        WC_Claim_Country__c ,
                        WC_Dealer_Ship_To_Identification__r.WC_Home_Address__c, WC_Dealer_Ship_to_Address__c,
                        WC_Dealer_Ship_to_City__c, WC_Dealer_Ship_To_Zip_Code__c,WC_Dealer_Ship_To_Identification__r.WC_Home_Address__StateCode__s,
                        WC_Dealer_Ship_To_Identification__r.WC_Home_Address__CountryCode__s , CurrencyIsoCode,
                        WC_Dealer_Sold_To_Name__c, WC_Dealer_Sold_To_Identification__r.phone, 
                        WC_Product_Model__r.WC_Product_Group__r.WC_Description__c,WC_Shipment_Label_Tracking__c,WC_Shipment_Inbound_Carrier_Name__c,WC_Case__r.CaseNumber ,
                        WC_Dealer_Ship_To_Identification__r.WC_Country__c,WC_Your_Reference__c,WC_Product_Model__r.Name,WC_FCP_Plus_Price__c,
                        WC_Dealer_Sold_To_Identification__r.WC_Email__c,WC_Dealer_Sold_To_Identification__r.Name,WC_Exchange_by_Product__r.Name,
                        WC_Dealer_Ship_To_Identification__r.WC_Email__c,WC_Dealer_Ship_To_Identification__r.Name,WC_RIW_Tracking_URL__c FROM WC_Claim__c LIMIT 1];
            
            String nextAction =[select Id,Next_Action__c FROM Q_R_Symptom_Coding__c LIMIT 1].Next_Action__c;
            
            WC_ShipmentAPI_Fedex_Wrapper fedReqWrap = new WC_ShipmentAPI_Fedex_Wrapper();
            fedReqWrap.labelResponseOptions ='234567';

            Test.setMock(HttpCalloutMock.class, new WC_ShipmentResponse()); // actual API
            Test.startTest();
                WC_ShipmentFedexCallout.generateFedexReq(updatedClaims.Id,nextAction);
            Test.stopTest();
            System.debug('## updatedClaims'+updatedClaims);
            System.assertEquals(updatedClaims.WC_Shipment_Label_Tracking__c, updatedClaims.WC_Shipment_Label_Tracking__c);
        }
       
    }
    public static List<WC_CalloutConfigurations__c> createCalloutConfig(Boolean doInsert){
        List<WC_CalloutConfigurations__c> lstCC=new List<WC_CalloutConfigurations__c>();
        
        WC_CalloutConfigurations__c objCC = new WC_CalloutConfigurations__c();
        objCC.Base_URL__c='callout:Material_Price_Stock_Token';
        objCC.Client_Id__c='TestClientId';
        objCC.Client_Secret__c='TestClientSecret';
        objCC.End_Point_URL__c='/oauth2/v2.0/token';
        objCC.Grant_Type__c='client_credentials';
        objCC.Header_Content__c='application/x-www-form-urlencoded';
        objCC.Name='ShipmentFedexToken';
        objCC.Scope__c='api://itaap-digitalit-material-price-stock-non-prod/.default';
        lstCC.add(objCC);
        
        WC_CalloutConfigurations__c objCC1 = new WC_CalloutConfigurations__c();
        objCC1.Base_URL__c='callout:Material_Price_Stock'; 
        objCC1.Correlation_Id__c='123-456-789';
        objCC1.End_Point_URL__c='/digitalit/wcms-material-price-stock';
        objCC1.Header_Content__c='application/json';
        objCC1.Name='ShipmentFedexDigital';
        objCC1.Scope__c='api://itaap-digitalit-material-price-stock-non-prod/.default';
        
        lstCC.add(objCC1);
        
        if(doInsert){
            insert lstCC;
        }
        return lstCC;
    }

    
    
}