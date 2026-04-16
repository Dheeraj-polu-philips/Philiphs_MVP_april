/*===================================================================================
* Class :          	BP_AutoChangeTerritotryInSamplingTest 
* Author :          Sayali J (July 2023)
* Description :    This is the test class for the BP_AutoChangeTerritoryInSampling
==================================================================================*/
@isTest
public class BP_AutoChangeTerritotryInSamplingTest {

    static testmethod void samplingTest() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            //creating a list of Sampling records and passing itfor updating the territory
            List<BP_Sampling__c> smpLst = new List<BP_Sampling__c>();
            BP_Territory__c newogcMap = new BP_Territory__c();
            newogcMap.BP_Country__c = 'US';
            newogcMap.BP_Market__c = 'NAM';
            newogcMap.BP_Territory__c = 'Denver';
            newogcMap.BP_Unique_Code__c = '43307USNAM';
            newogcMap.BP_Zip_Code__c = '32159';
            newogcMap.BP_District__c = 'West District 2';
            newogcMap.BP_Region__c = 'West';
            insert newogcMap;
            
            List<List<BP_Sampling__c>> lstLstSmp = new List<List<BP_Sampling__c>>();
            
            BP_Sampling__c smp = new BP_Sampling__c();
            smp.BP_PrimaryPracticeAddress__CountryCode__s = 'US';
            smp.BP_Region__c = 'West';
            smp.BP_Territory__c  = 'Denver2';
            smp.BP_PrimaryPracticeAddress__PostalCode__s = '32159';
            smp.BP_District__c = 'West District 2';
            insert smp;
            smpLst.add(smp);
            lstLstSmp.add(smpLst);
            
            Test.startTest();        
            BP_AutoChangeTerritoryInSampling.getSampling(lstLstSmp);
            Test.stopTest();
        }     
        
    }

}