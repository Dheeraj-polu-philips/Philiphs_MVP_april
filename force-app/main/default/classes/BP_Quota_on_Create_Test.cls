@istest
public class BP_Quota_on_Create_Test {

    public static final String profileName = 'BP_OHC Integration Agent'; 
    public static final String emailStr = 'Test@philips.com'; 
    public static final String periodVal = '2025 Q2';
    public static final String periodVal2 = '2025 Q3';
    public static final String stgeName = 'Closed Won';

    
    public static testMethod void checkQuotaOnCreateOne() {
        // Retrieve a Profile object using a predefined setup method with the profileName variable.
        Profile pf = BP_TestSetup.profileName(profileName);
        
        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        ohcUser.BP_Market__c = 'DACH';
        insert ohcUser;
        
        system.runAs(ohcUser) {
              Test.startTest();
            Account acc = new Account();
            acc.Name='OHC Account Test';
            acc.BillingPostalCode='5654NS';
            acc.BP_is_OHC_Account__c=true;
            acc.BillingCountry='Netherlands';
            acc.BillingCity='Eindhoven';
            acc.BillingCountryCode='NL';
            acc.BP_Market__c='DACH';
            insert acc;
            
            BP_OHC_ByPassSetting__c settingohc = new BP_OHC_ByPassSetting__c();
            settingohc.Name = 'Test Setting';
            settingohc.BP_AccountQuota_FlowsByPass__c = true;
            insert settingohc;  
            
            // Create a new Contact associated with the first Account in the list.
            contact con = new contact(lastName='test', accountID=acc.id, email=emailStr);
            insert con;
            
          	//Insert Opportunities in bulk
            List<Opportunity> oppList = new List<Opportunity>();
            Id ohcRTId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('BP_Oral_Health_Opportunity').getRecordTypeId();
            for (Integer i = 0; i < 150; i++) {
                oppList.add(new Opportunity(
                    AccountId = acc.id, RecordTypeId = ohcRTId,
                    CloseDate= system.Today(), 
                    name='Opp'+ i,
                    StageName = 'Closed Won'
                ));
            }
            insert oppList;
            
            
            List<BP_Quota__c> quotaList = New List<BP_Quota__c>();
            
            quotaList.add(new BP_Quota__c( BP_Account__c = acc.id,  Period__c = periodVal,
                							Quota_Amount__c = 1000, Name = 'test_quota1')); 
            
            
            quotaList.add(new BP_Quota__c(BP_Account__c = acc.id,
                                          Period__c = periodVal2, 
                                          Quota_Amount__c = 1000, 
                                          Name = 'test_quota2')); 
            Insert quotaList;
            
            BP_Quota_on_Create.updateOpportunities(quotaList);
             Test.stopTest();
        }
        
    }
    
    public static testMethod void checkQuotaOnCreateTwo() {
        Profile pf = BP_TestSetup.profileName(profileName);
        
        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        ohcUser.BP_Market__c = 'DACH';
        insert ohcUser;
        
        system.runAs(ohcUser) {
             Test.startTest();
            Account acc = new Account();
            acc.Name='OHC Account Test';
            acc.BillingPostalCode='5654NS';
            acc.BP_is_OHC_Account__c=true;
            acc.BillingCountry='Netherlands';
            acc.BillingCity='Eindhoven';
            acc.BillingCountryCode='NL';
            acc.BP_Market__c='DACH';
            insert acc;
            
            BP_OHC_ByPassSetting__c settingohc = new BP_OHC_ByPassSetting__c();
            settingohc.Name = 'Test Setting';
            settingohc.BP_AccountQuota_FlowsByPass__c = true;
            insert settingohc;  
            
            // Create a new Contact associated with the first Account in the list.
            contact con = new contact(lastName='test', accountID=acc.id, email=emailStr);
            insert con;
            
            // Create a new Opportunity associated with the first Account, using a predefined setup method.
          	Opportunity op = BP_TestSetup.ohcOpportunity(acc.id, 'Qualify');
            op.CloseDate = System.today() + 5;
            op.StageName = stgeName;
            insert op;
            
            // Create another Opportunity associated with the same Account.
            Opportunity op1 = BP_TestSetup.ohcOpportunity(acc.id, 'orderBooked');
            op1.CloseDate = System.today() + 5;
            op.StageName = stgeName;
            insert op1;
      
            List<BP_Quota__c> quotaList = New List<BP_Quota__c>();
            
            quotaList.add(new BP_Quota__c( BP_Account__c = acc.id,  Period__c = periodVal,
                							Quota_Amount__c = 1000, Name = 'test_quota1')); 
            
            
            quotaList.add(new BP_Quota__c(BP_Account__c = acc.id,
                                          Period__c = periodVal2, 
                                          Quota_Amount__c = 1000, 
                                          Name = 'test_quota2')); 
            Insert quotaList;
            
            BP_Quota_on_Create.updateOpportunities(quotaList);
             Test.stopTest();
        }
        
    }
    
}