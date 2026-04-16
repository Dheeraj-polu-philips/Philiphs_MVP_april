/**
 Test Class to check Scenrios on lead creation to Populate OHC Terriotry, Disirct and region and to create records with same territories UserTerritory2Association 
    **/
@isTest
public class BP_LeadTriggerHandler_Test {
    //update List of Lead owners depends on the zip code cia terriory models
    static string BPIntegration_Profile = 'BP_OHC Integration Agent';
    static string NAM_MARKET = 'NAM';
    static testMethod void test_leadOwnerUpdate(){
        Profile pf=BP_TestSetup.profileName(BPIntegration_Profile);        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        List<Lead> newLeadList = new List<Lead>();
        system.runAs(ohcUser)
        {
            BP_Territory__c newogcMap = new BP_Territory__c();
            newogcMap.BP_Country__c = 'US';
            newogcMap.BP_District__c = 'Central RM District 3';
            newogcMap.BP_Market__c = NAM_MARKET;
            newogcMap.BP_Region__c = 'Central';
            newogcMap.BP_Territory__c = 'Columbus';
            newogcMap.BP_Unique_Code__c = '43307USNAM';
            newogcMap.BP_Zip_Code__c = '32159';
            insert newogcMap; 
        }
           
        
        for(integer i = 0;i<=5;i++) {
            Lead newLead = new Lead();
            newLead.BP_OHC_Market__c = NAM_MARKET;
            newLead.BP_Is_OHC_Lead__c = true;
            if(i==0){
                newLead.PostalCode = '36543';
                newLead.LastName = 'Test_7';  
            }
            if(i==1){
                newLead.PostalCode = '32159';
                newLead.LastName = 'Test_8';
            }
            if(i==2){
                newLead.PostalCode = '4304';
                newLead.LastName = 'Test_9'; 
            }
            if(i==3){
                newLead.PostalCode = '42223';
                newLead.LastName = 'Test_10';
            }
            if(i==4){
                newLead.PostalCode = '38487';
                newLead.LastName = 'Test_11';  
            }
            if(i==5){
                newLead.PostalCode = '34797';
                newLead.LastName = 'Test_12';
            }
            
            newLeadList.add(newLead);
        }
        
        insert newLeadList;
        for(Lead leadRec : newLeadList) {
            leadRec.PostalCode = '32159';
            
        }
        update newLeadList;
    }
    static testMethod void test_leadassign(){
        Profile pf=BP_TestSetup.profileName(BPIntegration_Profile);        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
       
        List<Territory2Type> terriType   = [SELECT id, DeveloperName from Territory2Type where  DeveloperName = 'Territory' LIMIT 1];
        List<Territory2Model> terrModel   = [SELECT id, DeveloperName from Territory2Model where  DeveloperName = 'OHC' LIMIT 1];
        List<Territory2> terr   = [SELECT id, DeveloperName from Territory2 where  DeveloperName = 'Columbus' LIMIT 1];
        
        List<Lead> newLeadList = new List<Lead>();
        system.runAs(ohcUser)
        {
            BP_Territory__c newogcMap = new BP_Territory__c();
            newogcMap.BP_Country__c = 'US';
            newogcMap.BP_Market__c = NAM_MARKET;
            newogcMap.BP_Territory__c = 'Denver';
            newogcMap.BP_Unique_Code__c = '43307USNAM';
            newogcMap.BP_Zip_Code__c = '32159';
            newogcMap.BP_District__c = 'West District 2';
            newogcMap.BP_Region__c = 'West';
            insert newogcMap;
        }
           
        
        for(integer i = 0;i<=2;i++) {
            Lead newLead = new Lead();
            newLead.BP_OHC_Market__c = NAM_MARKET;
            newLead.BP_Is_OHC_Lead__c = true;
            if(i==0){
                newLead.PostalCode = '36543';                
                newLead.LastName = 'Test_7'; 
                newLead.BP_Territory__c = 'Denver';

            }
            if(i==1){
                newLead.PostalCode = '32159';
                newLead.LastName = 'Test_8';
                      newLead.BP_District__c = 'West District 2';

            }
           
            if(i==2){
                newLead.PostalCode = '32159';
                newLead.LastName = 'Test_8';
                      newLead.BP_Region__c = 'West';

            }
           
            newLeadList.add(newLead);
        }
        
        insert newLeadList;
        for(Lead leadRec : newLeadList) {
            leadRec.PostalCode = '32159';
            
        }
        update newLeadList;

    }
}