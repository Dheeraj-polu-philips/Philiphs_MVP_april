@isTest(SeeAllData=false)
public class WC_ClaimEscalationTest {
    
    @TestSetup
    static void setupTestData() {
        List<WC_Claim__c> claimList= WC_TestDataFactory.createClaim(true,1);
        
        for(Integer counter= 0; counter < 1; counter++){ 
            WC_Claim__c objClaim = claimList[counter];
            objClaim.WC_OrderCreateDate_CO__c = Date.today().addDays(-45);
            objClaim.wc_With_Return__c = true;
            objClaim.wc_Status__c = 'Escalated';
            objClaim.WC_Shipment_Label_Tracking__c = '12345';
            objClaim.WC_ShipLabel_Date__c = Date.today().addDays(-60);
            objClaim.WC_Shipment_Actual_Delivery_Date__c = Math.Mod(counter, 2) == 0 ? null : Date.today().addDays(-60);
            objClaim.WC_RIW_Requested_Delivery_Date__c = Date.today().addDays(-30);
            objClaim.SO_Request_sent_to_SAP__c = Math.Mod(counter, 2) == 0 ? 'Credit':'FOC;RIW';
            objClaim.WC_Credit_Order_Status__c = '20';
            objClaim.WC_Ship_Received_Dt_DO__c = null;
            objClaim.WC_FOC_Requested_Delivery_Date__c = Date.today().addDays(-15);
            objClaim.WC_FOC_Actual_Delivery_Date__c = Math.Mod(counter, 2) == 0 ? null : Date.today().addDays(-60);
            objClaim.WC_Claim_Country__c='US';

        }
        if(!claimList.isEmpty()){
            Update claimList;
        }

    }

    @isTest
    static void testWC_ClaimEscalationBatch() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            WC_ClaimEscalation batchJob = new WC_ClaimEscalation();
            
            Test.startTest();
            Database.executeBatch(batchJob);
            Test.stopTest();
            
            List<WC_Claim__c> updatedClaims = [SELECT Id, wc_Status__c, WC_General_Description__c FROM WC_Claim__c WHERE wc_Status__c = 'Escalated'];
            System.debug('## updatedClaims'+updatedClaims);
            System.assert(updatedClaims.size() > 0, 'Some claims should have been escalated case 1');
            for (WC_Claim__c c : updatedClaims) {
                System.assert(c.WC_General_Description__c.contains('Product not received from DP')
                            || c.WC_General_Description__c.contains('Inbound defective not delivered to Philips')
                            || c.WC_General_Description__c.contains('Product not received at Logistician location')
                            || c.WC_General_Description__c.contains('Good receipt not done in SAP')
                            , 'Description should include escalation details  case 1');
            }
        }
    }
    
    @isTest
    static void testWC_ClaimEscalationCase2Batch() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            List<WC_Claim__c> updatedClaims = [SELECT Id, wc_Status__c, WC_General_Description__c FROM WC_Claim__c WHERE wc_Status__c = 'Escalated'];
            updatedClaims[0].SO_Request_sent_to_SAP__c = 'FOC';
            updatedClaims[0].WC_FOC_Actual_Delivery_Date__c = null;
            updatedClaims[0].WC_FOC_Requested_Delivery_Date__c = Date.today().addDays(-60);
            update updatedClaims[0];
            WC_ClaimEscalation batchJob = new WC_ClaimEscalation();
            
            Test.startTest();
            Database.executeBatch(batchJob);
            Test.stopTest();
            
            updatedClaims = [SELECT Id, wc_Status__c, WC_General_Description__c FROM WC_Claim__c WHERE wc_Status__c = 'Escalated'];
            System.assert(updatedClaims.size() > 0, 'Some claims should have been escalated case 2');
            for (WC_Claim__c c : updatedClaims) {
                System.assert(c.WC_General_Description__c.contains('Outbound order product not delivered') 
                            , 'Description should include escalation details case 2');
            }
        }
        
    }
    @isTest
    	static void testWC_ClaimEscalationCase3Batch() {
            user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
            System.runAs(testuser1){
                List<WC_Claim__c> updatedClaims = [SELECT Id, wc_Status__c, WC_General_Description__c FROM WC_Claim__c WHERE wc_Status__c = 'Escalated'];
                updatedClaims[0].SO_Request_sent_to_SAP__c = 'RIW';
                updatedClaims[0].WC_Shipment_Actual_Delivery_Date__c = null;
                updatedClaims[0].WC_RIW_Requested_Delivery_Date__c = Date.today().addDays(-60);
                update updatedClaims[0];
                WC_ClaimEscalation batchJob = new WC_ClaimEscalation();
                
                Test.startTest();
                Database.executeBatch(batchJob);
                Test.stopTest();
                
                updatedClaims = [SELECT Id, wc_Status__c, WC_General_Description__c FROM WC_Claim__c WHERE wc_Status__c = 'Escalated'];
                System.assert(updatedClaims.size() > 0, 'Some claims should have been escalated case 3');
                for (WC_Claim__c c : updatedClaims) {
                    System.assert(c.WC_General_Description__c.contains('Inbound defective not delivered to Philips') 
                                , 'Description should include escalation details case 3');
                }
            }
        }
     @isTest
    	static void testWC_ClaimEscalationCase4Batch() {
            user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
            System.runAs(testuser1){
                List<WC_Claim__c> updatedClaims = [SELECT Id, wc_Status__c, WC_General_Description__c FROM WC_Claim__c WHERE wc_Status__c = 'Escalated'];
                updatedClaims[0].SO_Request_sent_to_SAP__c = 'FOC';
                updatedClaims[0].WC_Ship_Received_Dt_DO__c = null;
                updatedClaims[0].WC_FOC_Actual_Delivery_Date__c = Date.today().addDays(-60);
                updatedClaims[0].WC_Shipment_Label_Tracking__c = '123456';
                update updatedClaims[0];
                WC_ClaimEscalation batchJob = new WC_ClaimEscalation();
                
                Test.startTest();
                Database.executeBatch(batchJob);
                Test.stopTest();
                
                updatedClaims = [SELECT Id, wc_Status__c, WC_General_Description__c FROM WC_Claim__c WHERE wc_Status__c = 'Escalated'];
                System.assert(updatedClaims.size() > 0, 'Some claims should have been escalated case 4');
                for (WC_Claim__c c : updatedClaims) {
                    System.assert(c.WC_General_Description__c.contains('Product not received at Logistician location') 
                                , 'Description should include escalation details case 4');
                }
            }
        }
    
    @isTest
    static void testWC_ClaimEscalationCase5Batch() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            List<WC_Claim__c> updatedClaims = [SELECT Id, wc_Status__c, WC_General_Description__c FROM WC_Claim__c WHERE wc_Status__c = 'Escalated'];
            updatedClaims[0].SO_Request_sent_to_SAP__c = 'RIW';
            updatedClaims[0].WC_RIW_Order_Status__c = '20';
            updatedClaims[0].WC_Shipment_Actual_Delivery_Date__c = Date.today().addDays(-60);
            update updatedClaims[0];
            WC_ClaimEscalation batchJob = new WC_ClaimEscalation();
            
            Test.startTest();
            Database.executeBatch(batchJob);
            Test.stopTest();
            
            updatedClaims = [SELECT Id, wc_Status__c, WC_General_Description__c FROM WC_Claim__c WHERE wc_Status__c = 'Escalated'];
            System.assert(updatedClaims.size() > 0, 'Some claims should have been escalated case 5');
            for (WC_Claim__c c : updatedClaims) {
                System.assert(c.WC_General_Description__c.contains('Good receipt not done in SAP') 
                            , 'Description should include escalation details case 5');
            }
        }
    }
    
	
    @isTest
    static void testWC_ClaimEscalationScheduled() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            Test.startTest();
            WC_ClaimEscalation schedulableJob = new WC_ClaimEscalation();
            String jobId = System.schedule('TestWC_ClaimEscalationJob', '0 0 12 * * ?', schedulableJob);
            Test.stopTest();
            
            CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE Id = :jobId];
            System.assertEquals('0 0 12 * * ?', ct.CronExpression, 'The cron expression should match');
        }
    }
}