@isTest(SeeAllData=False)
public class WC_ShipmentTrackingHandlerTest {
    static wc_Claim__c objClaim;
    static String strLogName = 'United Parcel Service';
    static String strTN = 'aeiou12345';
    static String strUIP = 'Paeiou12345';
    @TestSetup
    static void testSetupData() {
        // Create a Claim
        objClaim=WC_TestDataFactory.createClaim(true, 1)[0];
    }

    @isTest
    static void testMethod1() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            testSetupData();
            Test.startTest();
            List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
            lstClaim =[Select id,WC_Shipment_Inbound_Carrier_Name__c, WC_Shipment_Label_Tracking__c from wc_Claim__c limit 1];
            if(lstClaim.size()>0){
               lstClaim[0].WC_Shipment_Inbound_Carrier_Name__c = strLogName;
               lstClaim[0].WC_Shipment_Label_Tracking__c = strTN; 
            }
            List<WC_Shipment_Tracking__c> lstST = new List<WC_Shipment_Tracking__c>();
            WC_Shipment_Tracking__c objST1 = new WC_Shipment_Tracking__c();
            objST1.WC_Claims__c = lstClaim[0].id;
            objST1.WC_Field_API_Name__c='WC_FOC_Actual_Delivery_Date__c';
            objST1.WC_Logistician_Name__c=strLogName;
            objST1.WC_Tracking_Number__c=strTN;
            objST1.WC_Tracking_Type__c='P';
            objST1.WC_Unique_Identifier__c=strUIP;
            lstST.add(objST1);
            WC_Shipment_Tracking__c objST2 = new WC_Shipment_Tracking__c();
            objST2.WC_Claims__c = lstClaim[0].id;
            objST2.WC_Field_API_Name__c='WC_Shipment_Actual_Delivery_Date__c';
            objST2.WC_Logistician_Name__c=strLogName;
            objST2.WC_Tracking_Number__c=strTN;
            objST2.WC_Tracking_Type__c='P';
            objST2.WC_Unique_Identifier__c=strUIP;
            lstST.add(objST2);
            WC_Shipment_Tracking__c objST3 = new WC_Shipment_Tracking__c();
            objST3.WC_Claims__c = lstClaim[0].id;
            objST3.WC_Field_API_Name__c='WC_Ship_Received_Dt_DO__c';
            objST3.WC_Logistician_Name__c=strLogName;
            objST3.WC_Tracking_Number__c=strTN;
            objST3.WC_Tracking_Type__c='D';
            objST3.WC_Unique_Identifier__c='Daeiou12345';
            lstST.add(objST3);
            insert lstST;
            lstST.clear();
            objST1.WC_Tracking_Date_Info__c = System.Now();
            lstST.add(objST1);
            objST2.WC_Tracking_Date_Info__c = System.Now();
            lstST.add(objST2);
            objST3.WC_Tracking_Date_Info__c = System.Now();
            lstST.add(objST3);
            update lstST;
            Test.stopTest();
        }
    }
}