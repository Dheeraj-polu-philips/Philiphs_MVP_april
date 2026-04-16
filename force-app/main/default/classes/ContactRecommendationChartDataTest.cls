@isTest
public class ContactRecommendationChartDataTest {
    static final String IBERIA_MARKET ='Iberia';

    @isTest
    static void testGetWeeklyRecommendationData() {
        Profile pf_intergration=BP_TestSetup.profileName('BP_OHC Integration Agent');        
        
        User integrationUser = BP_TestSetup.createUser('Task', 'Test',pf_intergration.Id );
        integrationUser.BP_Market__c = IBERIA_MARKET;
        insert integrationUser;
       
        Test.startTest(); 
         System.runAs(integrationUser){
		
        Account acct1 = new Account(Name='Test1',BillingPostalCode='08196',BP_is_OHC_Account__c = true, 
                                    BillingCountry='Spain',BillingCountryCode='ES',BillingCity='Minipolis',
                                    BP_Market__c='Iberia',BP_Sales_Group__c = 'Spain',BP_Customer_Type__c= 'Iberia Distributor',
                                    BP_OHC_Email__c='test35@gmail.com',BP_Language__c='English', phone = '123456');
  		insert new List<Account>{acct1};
       
        Contact cont1 = new Contact(FirstName='John', LastName='Doe',Email = 'JohnDoe@test.com', 
                                    BP_Recommendation_Date__c = SYSTEM.TODAY() ,BP_SonyCare__c=1,BP_Oral__c=2,
                                    BP_Other__c=3,AccountId=acct1.Id);
        insert cont1; 
        
        Map<String, ContactRecommendationChartData.WeeklyRecommendationData> result = ContactRecommendationChartData.getWeeklyRecommendationData(cont1.Id);
		system.debug(result);
        }
        Test.stopTest();
    }

}