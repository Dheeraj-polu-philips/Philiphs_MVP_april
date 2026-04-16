/*****************************************************************************************************************************
  @Author  : Hrishikesh Upadhye
* @Date : 21-Aug-2025
* @Project: Oral Health care
* @Description  : This class used test class for BP_AccountMergerHelper. 
* @Test Class : BP_AccountMergerHelper_Test
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Hrishikesh Upadhye		21-Aug-2025		 Initial
*****************************************************************************************************************************/
@isTest
public with sharing class BP_AccountMergerHelper_Test {

    static string GERMANY = 'Germany';
    Static string DACH = 'DACH';
    static string COUNTRY_CODE= 'DE';
    static string OHC_INTEGRATION_AGENT = 'BP_OHC Integration Agent';
    static string BUSINESS_ACCOUNT = 'Business_Account';

    @isTest
    static void testAccountMerger() {
        Profile pf=BP_TestSetup.profileName(OHC_INTEGRATION_AGENT);
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {
            List<Account> accounts = new List<Account>();
            Account winAcc= new Account(            
                name= 'TestFirstName' , BillingPostalCode='97297' , 
                BP_is_OHC_Account__c=true , BillingCountry=GERMANY ,
                BillingCity='Munich', 
                BillingCountryCode=COUNTRY_CODE , BP_Market__c=DACH , 
                BP_PowerCerv_Account_Id__c = '91111100',                                                        
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(BUSINESS_ACCOUNT).getRecordTypeId()
            );
            accounts.add(winAcc);
            insert winAcc;

            Account loseacc1= new Account(            
                name= 'TestFirstName1' , BillingPostalCode='97298' , 
                BP_is_OHC_Account__c=true , BillingCountry=GERMANY ,
                BillingCity='Berlin',BP_Override_the_Customer_Number__c= true, 
                BillingCountryCode=COUNTRY_CODE , BP_Market__c=DACH , 
                BP_PowerCerv_Account_Id__c = '9111110001',                                                        
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(BUSINESS_ACCOUNT).getRecordTypeId()
            );
            accounts.add(loseacc1);
            insert loseacc1;
            
			BP_Visit__c visitRec = new BP_Visit__c(BP_Account__c= loseacc1.Id,BP_TypeOfActivity__c='Presentation',
                                               BP_Type_Of_Contact__c='Visit',BP_Start__c=DateTime.NOW() ,
                                                   BP_End__c=DateTime.NOW().addMinutes(1));
            insert visitRec;
            
            BP_Sample_Survey__c survey = new BP_Sample_Survey__c(BP_Account__c=loseacc1.Id,BP_LikedFeatures__c='liked test',BP_CSAT_Score__c='9');
            insert survey;
            
            List<string> accoutIds = new List<string>{loseacc1.id};
            String windId = winAcc.id;
             BP_AccountMergerHelper accMer = New BP_AccountMergerHelper(windId,accoutIds);
            Test.startTest();
            
            System.enqueueJob(accMer);
         	
			Test.stopTest();
           List<account> updateAcc = [Select id,BP_PowerCerv_Account_Id__c,BP_Account_Winning_ID__c from Account where id IN :accoutIds];
            for(Account accup :updateAcc ){
            system.assertnotequals(null,accup.BP_Account_Winning_ID__c,'BP_PowerCerv_Account_Id__c Shouls be updated in case of errors');
            }
        }
    }
@isTest
    static void testNoAccountMerger() {
        Profile pf=BP_TestSetup.profileName(OHC_INTEGRATION_AGENT);
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName1', 'LastName1', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {
            List<Account> accounts = new List<Account>();
             Account winAcc= new Account(            
                name= 'TestFirstName2' , BillingPostalCode='97299' , 
                BP_is_OHC_Account__c=true , BillingCountry=GERMANY ,
                BillingCity='Munich', 
                BillingCountryCode=COUNTRY_CODE , BP_Market__c=DACH , 
                BP_PowerCerv_Account_Id__c = '91111100',BP_ZoomRecommendationLadder__c='No interest',                                                        
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(BUSINESS_ACCOUNT).getRecordTypeId()
            );
            accounts.add(winAcc);
            insert winAcc;

            Account acc2= new Account(            
                name= 'TestFirstName3' , BillingPostalCode='97297' , BP_is_OHC_Account__c=true ,
                BillingCountry=GERMANY ,BP_Override_the_Customer_Number__c= true, 
                BillingCountryCode=COUNTRY_CODE , BP_Market__c='NAM' ,BillingCity='Berlin',
                BP_PowerCerv_Account_Id__c = null,                                                        
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(BUSINESS_ACCOUNT).getRecordTypeId()
            );
            accounts.add(acc2);
            insert acc2;
            String windId = winAcc.id;
            List<string> accoutIdss = new List<string>{acc2.id};
             BP_AccountMergerHelper accMer1 = New BP_AccountMergerHelper(windId,accoutIdss);
            accMer1.updateObjList=accounts;
                Test.startTest();
            System.enqueueJob(accMer1);         	
			Test.stopTest();
             List<account> updateAcc1 = [Select id,BP_PowerCerv_Account_Id__c,BP_Account_Winning_ID__c,BP_Merge_Error__c from Account where id IN :accoutIdss];
            for(Account accupd :updateAcc1 ){
            system.assertequals(null,accupd.BP_Account_Winning_ID__c,'BP_PowerCerv_Account_Id__c Shouls not be updated in case of errors');
            system.assertequals(true,accupd.BP_Merge_Error__c,'Should be true');
   
            }
            List<BP_OHC_Error_Log__c>  errorLogs = [select id from BP_OHC_Error_Log__c];
            system.assert(!errorLogs.isEmpty(),'error Should be created');
          
        }
    }
    
    @isTest
    static void testCheckRecords() {
        Profile pf=BP_TestSetup.profileName(OHC_INTEGRATION_AGENT);
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName2', 'LastName2', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {
            List<Account> accounts = new List<Account>();
             Account winAcc= new Account(            
                name= 'TestFirstName4' , BillingPostalCode='97294' , 
                BP_is_OHC_Account__c=true , BillingCountry=GERMANY ,
                BillingCity='Berlin', 
                BillingCountryCode=COUNTRY_CODE , BP_Market__c=DACH , 
                BP_PowerCerv_Account_Id__c = '911111000',                                                        
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(BUSINESS_ACCOUNT).getRecordTypeId()
            );
            accounts.add(winAcc);
            insert accounts;
            accounts[0].BP_PowerCerv_Account_Id__c=null;
            
            List<Database.SaveResult> results = new List<Database.SaveResult>();
            results=Database.update(accounts,false);
            BP_AccountMergerHelper accMerrec = New BP_AccountMergerHelper('windId',new List<String>{winAcc.Id});
            Test.startTest();
            accMerrec.checkRecords(results,accounts);
			Test.stopTest();  
            
            List<BP_OHC_Error_Log__c>  errorLogs = [select id from BP_OHC_Error_Log__c];
            system.assertequals(0,errorLogs.size());
            
        }
    }
}