/*****************************************************************************************************************************
* @Project: Oral Health care
* @Description  : This class used as test class for BP_ActivityUnmergeHelper, BP_OrderUnmergeHelper, BP_OpportunityUnmergeHelper. 
* @Test Class : BP_AccountUnmergeHelperTest
History
VERSION     AUTHOR                  DATE             DETAIL 
*****************************************************************************************************************************/
@isTest
public class BP_AccountUnmergeHelperTest {
    static string integrationProfile = 'BP_OHC Integration Agent';
    static string unitedState = 'United States';
    
    @isTest static void createActivityRecords(){
        Profile pf=BP_TestSetup.profileName(integrationProfile);
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser){
            Map<String,String> mapAccIds = new Map<String,String>();
            Set<String> setPcervIds = new Set<String>();
            Account objAcc = new Account(Name='OHC Account Test',BillingPostalCode='37010-6478',BP_is_OHC_Account__c=true,BP_PowerCerv_Account_Id__c='Test000',
                                         BillingCountry=unitedState,BillingCity='Minipolis',BP_Merged_Account_Powercerv_Id__c = 'Test101',BP_Market__c='NAM');
            Insert objAcc;
            //create contact
            Contact objCon = new contact(lastName='test',accountID=objAcc.Id,email='Test@philips.com');
            insert objCon;
            //create task
            Task objT = BP_TestSetup.createTask(objAcc.Id);
            objT.BP_Merged_Account_Powercerv_Id__c = 'Test101';
            Insert objT;
            //create event
            Event objEvt = BP_TestSetup.createEvent(objAcc.Id, objCon.Id);
            objEvt.BP_Merged_Account_Powercerv_Id__c = 'Test101';
            Insert objEvt;
            BP_Activities__c objStdAct = BP_TestSetup.createActivity(objAcc.Id, objCon.Id);
            objStdAct.BP_Merged_Account_Powercerv_Id__c = 'Test101';
            Insert objStdAct;
            //create unmerg account 
            Account objAcc1 = new Account(Name='OHC Acc Unmerge Test',BillingPostalCode='37010-4367',BP_is_OHC_Account__c=true,BP_PowerCerv_Account_Id__c='Test101',
                                          BillingCountry=unitedState,BillingCity='Minipolis',BP_IsUnmerge__c=True,BP_Market__c='NAM');
            Insert objAcc1;
            mapAccIds.put(objAcc1.BP_PowerCerv_Account_Id__c,objAcc1.Id);
            setPcervIds.add(objAcc1.BP_PowerCerv_Account_Id__c);
            BP_ActivityUnmergeHelper actunmrg = new BP_ActivityUnmergeHelper(mapAccIds);
            Test.startTest();
            System.enqueueJob(actunmrg);
            Test.stopTest();
        }
    }
    // This method will create order and Opportunity data. 
    @isTest static void createOrderTestRecords(){
        Profile pf=BP_TestSetup.profileName(integrationProfile);
        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser){
            Map<String,String> mapAccIds = new Map<String,String>();
            Set<String> setPcervIds = new Set<String>();
            Account objAcc = new Account(Name='OHC Account Test 1',BillingPostalCode='37010-4326',BP_is_OHC_Account__c=true,BP_PowerCerv_Account_Id__c='Test000',
                                         BillingCountry=unitedState,BillingCity='Minipolis',BP_Merged_Account_Powercerv_Id__c = 'Test101',BP_Market__c='NAM');
            Insert objAcc;
            //insert pricebook
            Pricebook2 pb = new Pricebook2(name='BP_PriceBook',isActive=true); 
            Insert pb;  
            Order objOrdr = BP_TestSetup.ohcOrder(objAcc.Id, '00001002', pb.Id);
            objOrdr.BP_Merged_Account_Powercerv_Id__c = 'Test101';
            Insert objOrdr;
            //insert opportunity
            Opportunity objOpp = BP_TestSetup.ohcOpportunity(objAcc.Id, 'Qualify');
            objOpp.BP_Merged_Account_Powercerv_Id__c = 'Test101';
            Insert objOpp;
            //create account for unmerge
            Account objAcc1 = new Account(Name='OHC Acc Unmerge Test 1',BillingPostalCode='37010-3453',BP_is_OHC_Account__c=true,BP_PowerCerv_Account_Id__c='Test101',
                                          BillingCountry=unitedState,BillingCity='Minipolis',BP_IsUnmerge__c=True,BP_Market__c='NAM');
            Insert objAcc1;
            mapAccIds.put(objAcc1.BP_PowerCerv_Account_Id__c,objAcc1.Id);
            setPcervIds.add(objAcc1.BP_PowerCerv_Account_Id__c);
            BP_OrderUnmergeHelper ordrjob = new BP_OrderUnmergeHelper(mapAccIds);
            Test.startTest();
            System.enqueueJob(ordrjob);
            Test.stopTest();
        }
    }
    //This method will create the ordeitem data and call the class
    @isTest static void createOppTestRecords(){
        Profile pf=BP_TestSetup.profileName(integrationProfile);
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser){
            Map<String,String> mapAccIds = new Map<String,String>();
            Account objAcc = new Account(Name='OHC Account Test 2',BillingPostalCode='37010-5377',BP_is_OHC_Account__c=true,BP_PowerCerv_Account_Id__c='Test000',
                                         BillingCountry=unitedState,BillingCity='Minipolis',BP_Merged_Account_Powercerv_Id__c = 'Test101',BP_Market__c='NAM');
            Insert objAcc; 
            //create pricebook
            Pricebook2 pb = new Pricebook2(name='BP_PriceBook',isActive=true); 
            Insert pb;
            Id pricebookId = Test.getStandardPricebookId();
            //create Product
            Product2 pr = BP_TestSetup.ohcProduct('7504257');
            Insert pr;
            List<PricebookEntry> priceList = new List<PricebookEntry>();
            priceList.add(new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = pr.Id,UnitPrice = 10000, IsActive = true));
            priceList.add(new PricebookEntry(Pricebook2Id = pb.Id, Product2Id = pr.Id,UnitPrice = 10000, IsActive = true));
            Insert priceList; 
            Set<Id> lstOrderId = new Set<Id>();
            Set<Id> lstAccId = new Set<Id>();
            Set<string> setManualOpp = new Set<string>();
            Order objOrdr = BP_TestSetup.ohcOrder(objAcc.Id, '00001002', pb.Id);
            objOrdr.BP_Merged_Account_Powercerv_Id__c = 'Test101';
            Insert objOrdr;
            lstAccId.add(objAcc.Id);
            lstOrderId.add(objOrdr.Id);
            Opportunity objOpp = BP_TestSetup.ohcOpportunity(objAcc.Id, 'Qualify');
            objOpp.BP_Merged_Account_Powercerv_Id__c = 'Test101';
            Insert objOpp;
            setManualOpp.add(objOpp.Id);
            PricebookEntry tempPBE = [SELECT id FROM PricebookEntry where Product2.BP_Part_No__c = '7504257' and Pricebook2.Name = 'BP_PriceBook'];
            system.debug(tempPBE.id);
            List<orderItem> orlList = new List<orderItem>();
            orlList.add(BP_TestSetup.ohcOrderItem('2019-12-26 16:00:00','',tempPBE.id,'10001-1',pr.id,objOrdr.id));
            orlList.add(BP_TestSetup.ohcOrderItem('2019-12-28 16:00:00','',tempPBE.id,'10002-1',pr.id,objOrdr.id));
            orlList.add(BP_TestSetup.ohcOrderItem('2020-05-10 16:00:00','2020-03-05-12-30-00',tempPBE.id,'10003-1',pr.id,objOrdr.id));
            Insert orlList;
            List<Id> lstOpp = new List<Id>();
            lstOpp.add(orlList[0].BP_Opportunity__c);
            lstOpp.add(orlList[1].BP_Opportunity__c);
            lstOpp.add(orlList[2].BP_Opportunity__c);
            //create account for unmerge
            Account objAcc1 = new Account(Name='OHC Acc Unmerge Test 2',BillingPostalCode='37010-4367',BP_is_OHC_Account__c=true,BP_PowerCerv_Account_Id__c='Test101',
                                          BillingCountry=unitedState,BillingCity='Minipolis',BP_IsUnmerge__c=True,BP_Market__c='NAM');
            Insert objAcc1;
            mapAccIds.put(objAcc.Id,objAcc1.Id);
            BP_OpportunityUnmergeHelper oppjob = new BP_OpportunityUnmergeHelper(lstOrderId,lstAccId,setManualOpp);
            
            Test.startTest();
            System.enqueueJob(oppjob);
            Test.stopTest();
        }
    }
}