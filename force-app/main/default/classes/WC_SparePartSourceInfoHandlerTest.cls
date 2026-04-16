@isTest
public class WC_SparePartSourceInfoHandlerTest {

    @isTest
    static void testAfterInsertHandler() {
        List<WC_Spare_Part__c> spareParts = new List<WC_Spare_Part__c>();
        for (Integer i = 0; i < 3; i++) {
            WC_Spare_Part__c part = new WC_Spare_Part__c(
                Name = 'TestPart' + i 
            );
            spareParts.add(part);
        }
        insert spareParts;

        List<WC_Spare_Part_SourceInfo__c> testSpareParts = new List<WC_Spare_Part_SourceInfo__c>();
            WC_Spare_Part_SourceInfo__c partInfo = new WC_Spare_Part_SourceInfo__c(
                WC_Description__c = 'Part Description',
                WC_Status_Date__c = Date.today(),
                WC_Source__c = 'Flextronics',  
                CurrencyISOCode = 'USD',
                WC_Spare_Part__c = spareParts[0].Id,  // Use the actual Id of the WC_Spare_Part__c record
                WC_Status__c = 'RC',
                WC_Internal_Price__c = 100,
                WC_External_Price__c = 150
            );
            testSpareParts.add(partInfo); 
        insert testSpareParts;
        
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.startTest();
          WC_SparePartSourceInfoHandler.afterInsertHandler(testSpareParts);
        Test.stopTest(); 
        }

        List<WC_Spare_Part_SourceInfo__c> deletedSpareParts = [SELECT Id FROM WC_Spare_Part_SourceInfo__c WHERE Id IN :testSpareParts];
        System.assertEquals(deletedSpareParts.size(), 0, 'The WC_Spare_Part_SourceInfo__c records should be deleted after processing.');

    }
}