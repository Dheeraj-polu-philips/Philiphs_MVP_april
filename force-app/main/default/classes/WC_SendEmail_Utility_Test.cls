@isTest
private class WC_SendEmail_Utility_Test {
    
    @testSetup static void setupData(){
        Case cs = new case(Status='New',Origin='Phone');
        insert cs;
        
        List<wc_Claim__c> listClaim= WC_TestDataFactory.createClaim(false,1);
        listClaim[0].WC_Claim_Country__c = 'US';
        listClaim[0].WC_Case__c = cs.Id;
        Insert listClaim;
        
        Account shipto = [SELECT Id, Name,WC_Email__c FROM Account WHERE Id=:listClaim[0].WC_Dealer_Ship_To_Identification__c LIMIT 1];
        shipto.WC_Email__c = 'test@philips.com';
        shipto.Name = 'TestDate ShipTo';
        update shipto;
        
        ContentVersion content = new Contentversion(); 
        content.Title = 'CZDSTOU'; 
        content.PathOnClient = 'test';         
        content.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body');         
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        insert content;
        
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=listClaim[0].id;
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
        
        Blob b = Blob.valueOf('Test Data');
        Attachment attachment = new Attachment();
        attachment.ParentId = listClaim[0].Id;
        attachment.Name = 'Test Attachment for Parent';
        attachment.Body = b;
        
        insert(attachment);
    }
    
    @isTest
    static void testSendMail() {
        List<wc_Claim__c> claimList = [Select id,WC_Consumer_Name__c,WC_Your_Reference__c,WC_Product_Model__r.Name,WC_Exchange_by_Product__r.Name,
                                 WC_Dealer_Sold_To_Identification__r.WC_Email__c,WC_Dealer_Sold_To_Identification__r.Name,WC_Dealer_Ship_To_Identification__c,
                                 WC_Dealer_Sold_To_Identification__c,WC_Dealer_Ship_To_Identification__r.Name,WC_Dealer_Ship_To_Identification__r.WC_Email__c,
                                 WC_Quantity__c,WC_FOC_Tracking_URL__c,WC_RIW_Tracking_URL__c,WC_FOC_Delivery_Date__c,WC_FOC_Carrier_Name__c,WC_Shipment_Inbound_Carrier_Name__c,
                                 WC_Claim_Rejection_reason__c,WC_Shipment_Actual_Delivery_Date__c,WC_FOC_Order_Number__c,WC_RIW_Order_Number__c,
                                 WC_Dealer_Ship_To_Identification__r.WC_Home_Address__Street__s,WC_FOC_Requested_Delivery_Date__c,
                                 WC_Dealer_Ship_To_Identification__r.WC_Home_Address__StateCode__s,WC_Dealer_Ship_To_Identification__r.WC_Home_Address__CountryCode__s,
                                 WC_Dealer_Ship_To_Identification__r.WC_Home_Address__PostalCode__s,WC_Credit_Billing_Number__c,
                                 WC_Credit_Order_Number__c,WC_Credit_Order_Date__c,WC_FOC_Order_Date__c,WC_Case__r.CaseNumber,WC_Claim_Country__c,
                                 WC_Dealer_Ship_To_Identification__r.WC_Home_Address__c from wc_Claim__c Limit 1];
        
        // Step 2: Prepare input variables
        WC_SendEmail_Utility.InputVariables input = new WC_SendEmail_Utility.InputVariables();
        input.caseId = claimList[0].WC_Case__c; 
        input.claimId = claimList[0].Id;
        input.emailTempName = 'WC_Send_Email_On_Rejection';
        input.hasAttachment = true; 
        
        List<WC_SendEmail_Utility.InputVariables> inputs = new List<WC_SendEmail_Utility.InputVariables>();
        inputs.add(input);
        
        List<ContentVersion> contentVersion = [SELECT VersionData, Title FROM ContentVersion LIMIT 1];
        
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.startTest();
            System.assertEquals(claimList!=null, true);
            WC_SendEmail_Utility.sendMail(inputs);
            Test.stopTest();
        }
        
    }
}