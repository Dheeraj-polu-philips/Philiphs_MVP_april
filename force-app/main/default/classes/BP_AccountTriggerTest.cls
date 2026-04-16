/**********************************************************************
* @Author  : Sameer Rath
* @Date : 06/05/2020
*  @Description  : Test Class for Account & opportunity Territory assignment classes.
************************************************************************8 */
@isTest
public class BP_AccountTriggerTest {   
    
    // Testing BP_UpdateOpportunityTerritoryController & BP_UpdateOpportunityTerritoryBatch in this method
    static string BPIntegration_Profile = 'BP_OHC Integration Agent';
    @istest
    public static void testBatchTerritory(){
        Profile pf=BP_TestSetup.profileName(BPIntegration_Profile);        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            // Data Createtion For OHC territory Mapping
            List<BP_Territory__c> ohcTerMapList = BP_TestSetup.territoryMapping();
            Insert OHCTerMapList;
            
            List<Account> accList= BP_TestSetup.ohcAccount();
            
            Test.startTest();
            //insert dach account
            Account objAcc = new Account(Name='OHC Account Test',BillingPostalCode='37010',BillingCountryCode ='DE',BP_is_OHC_Account__c=true,BP_PowerCerv_Account_Id__c='Test000',
                                         BillingCountry='Germany',BillingCity='Minipolis',BP_Merged_Account_Powercerv_Id__c = 'Test101',BP_Market__c='NAM');
            Insert objAcc;
            
            //insert account//37010//31901
            Insert accList;
            account ac =[select id,BillingPostalCode from account where BillingPostalCode='37010' limit 1];                        
            
            //Insert Opportunity 
            Opportunity op = BP_TestSetup.ohcOpportunity(ac.id,'Qualify');
            insert op;
            ac.BillingPostalCode='31901';
            update ac;
            
            Set<string> s=new Set<string>();
            for(opportunity op1: [select id,accountid from opportunity]){
                s.add(''+op1.accountid);
            }
            //calling updateopportunityTerritory batch
            BP_UpdateOpportunityTerritoryBatch b = new BP_UpdateOpportunityTerritoryBatch(s,true,'');
            Database.executeBatch(b, 100);
            BP_UpdateOpportunityTerritoryController.syncTerritoryBatch('ALL');  
            BP_UpdateOpportunityTerritoryController.getMarketValueSet();
            BP_UpdateOpportunityTerritoryController.userMarket();
            Test.stopTest();
        }
    }
    @isTest
    public static void ohcAccuntTest(){
        Profile pf=BP_TestSetup.profileName(BPIntegration_Profile);
        system.debug('BPIntegration_Profile' +BPIntegration_Profile);
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            // Data Createtion For OHC territory Mapping
            List<BP_Territory__c> ohcTerMapList = BP_TestSetup.territoryMapping();
            Insert OHCTerMapList;
            
            List<Account> accList= BP_TestSetup.ohcAccount();
            
            
            //insert account
            Insert accList;
            
            Account objAcc = new Account(Name='OHC Account Test2',BillingPostalCode='37010',BillingCountryCode ='DE',BP_is_OHC_Account__c=true,
                                         BillingCountry='Germany',BillingCity='Minipolis',BP_Market__c='NAM');
            Insert objAcc;
            
            
            //Update Account with changed postal code
            Account ac =[select id,BillingPostalCode,billingcountrycode from account where BillingPostalCode='37010'];
            ac.BillingPostalCode ='31901';
            ac.BP_Announcement__C='Test 1';
            update ac;
            
            Account act =[select id,billingcountrycode,BP_Announcement__C from account where name='OHC Account Test3'];
            act.BillingPostalCode =' J6A 2N9';
            act.BillingCountryCode ='CA';
            act.BP_Market__c='NAM';
            act.BP_Announcement__C ='Hi Announcement';
            act.BP_Account_Winning_ID__c = objAcc.id;
            update act;
            
            Account newAct = new Account(Name='OHC Child Acc1',
                                         BP_DLS_OHC_Created_Date__c='2018-02-01-08-00-00',
                                         parentid=act.Id,BillingPostalCode='37010',BillingCity='Minisp',
                                         BP_is_OHC_Account__c=true,BillingCountry='Germany',
                                         BillingCountryCode='DE',BP_Market__c='NAM'
                                        );
            insert newAct;
            
            Account newAct3 = new Account(Name='OHC Child Acc4',
                                          BP_DLS_OHC_Created_Date__c='2018-03-01-08-00-00',
                                          BP_is_OHC_Account__c=false, 
                                          parentid=act.Id,BillingPostalCode='e5r123',BillingCity='Marl',
                                          BillingCountry='Canada',
                                          BillingCountryCode='CA',BP_Market__c='NAM'
                                         );
            insert newAct3;
            
            Account upAcc = [select id,parentid from Account where  Name='OHC Child Acc1' limit 1];
            upAcc.parentid=ac.id;
            update upAcc;
            Account upAcc1 = [select id,parentid from Account where  Name='OHC Child Acc1' limit 1];
            upAcc1.parentid=null;
            update upAcc1;
            //Activity Test//
            List<BP_Activities__c> actList = new List<BP_Activities__c>();
            actList.add(new BP_Activities__c(BP_Activity_Date__c=system.now(),
                                             BP_Inbound_Activity__c=true,BP_Account__c=ac.id,BP_Activity_Class__c='Marketing',BP_details__c='spoke to office about ce event'));
            actList.add(new BP_Activities__c(BP_Activity_Date__c=system.now(),
                                             BP_Inbound_Activity__c=false,BP_Account__c=ac.id,BP_Activity_Class__c='Marketing',BP_details__c='spoke to office about ce event'));
            insert actList;
            
            Test.startTest();
            //Canada Zipcode
            Account acCN =[select id,BillingPostalCode from account where BillingPostalCode='e5r123' and BillingCountry='Canada' limit 1];
            system.assertEquals('e5r',acCN.BillingPostalCode.trim().substring(0,3));
            acCN.BillingPostalCode='e6r123'; 
            update acCN;
            Opportunity op = BP_TestSetup.ohcOpportunity(ac.id,'Qualify');
            insert op;
            BP_OppTerrAssignDefaultLogicFilter temp = new BP_OppTerrAssignDefaultLogicFilter ();
            temp.getOpportunityTerritory2Assignments(new list<id>{op.id});
            BP_OppTerrAssignDefaultLogicFilter.Territory2Priority testData  = 
                new BP_OppTerrAssignDefaultLogicFilter.Territory2Priority(op.id,1,false);
            system.assertEquals(testData.territory2Id, op.id);
            // Bach for batch more than 200 record
            BP_AccountTriggerHelper.OHCAccountCheck(accList);
            List<Account> listOrder = BP_TestSetup.bulkOhcAcc();
            insert listOrder;
            List<id> listIds = new List<id>();
            for(account acb : [select id from account where name like 'OHC Account Bulk%'])
            {
                listIds.add(acb.id);
            }
            BP_RunTerritoryAssignmentRules.assignTerritoriesToAccount(listIds);
            Set<string> s=new Set<string>();
            BP_UpdateOpportunityTerritoryBatch b = new BP_UpdateOpportunityTerritoryBatch(s,true,'');
            Database.executeBatch(b, 100);
            BP_AccountTriggerHelper.updateChildAccounts(listOrder);
            BP_AccountTriggerHelper.mergeSetup(act.id,act.BP_Account_Winning_ID__c);  
            Test.stopTest();
        }
    }
    
    //testing Insert/update/delete record based on operation'
    @isTest
    public static void manageUser(){
        Profile pf=BP_TestSetup.profileName(BPIntegration_Profile);
        User ohcUser= BP_TestSetup.createUser('FirstName', 'LastName', pf.Id);
        ohcUser.UserRole=[select id from UserRole where Name='BP NAM Global'];
        insert ohcUser;
        
        system.runAs(ohcUser)
        {
            List<BP_Territory__c> ter_list=BP_TestSetup.territoryMapping();
            insert ter_list;
            Test.startTest();
            Profile pf1=BP_TestSetup.profileName('BP_Sales Agent');
            User ohcUser1 = BP_TestSetup.createUser('First', 'Last', pf1.Id);
            ohcUser1.BP_Market__c='NAM';
            insert ohcUser1;
            List<BP_FlowInputs>inputList=new List<BP_FlowInputs>();
            BP_FlowInputs fp=new BP_FlowInputs();
            fp.opeartion='Insert';
            fp.role='Field Sales Rep';
            Territory2 terr=([Select id from Territory2 where Territory2Type.DeveloperName='Territory' limit 1]);
            fp.territory=terr.id;
            fp.userId=ohcUser1.id;
            inputList.add(fp);
            BP_RunTerritoryAssignmentRules.getAccountNames(inputList);
            inputList[0].opeartion='Update';
            inputList[0].role='Inside Sales Rep';
            inputList[0].inputObj=[select id from UserTerritory2Association where UserId=:ohcUser1.id and RoleInTerritory2='Field Sales Rep'];
            system.debug('The input is: '+inputList);
            BP_RunTerritoryAssignmentRules.getAccountNames(inputList);
            inputList[0].opeartion='Delete';
            BP_RunTerritoryAssignmentRules.getAccountNames(inputList);
            
            Test.stopTest();
        }
        
    }
    
    @isTest
    public static void ukiOpportunityTerritory(){
        Profile pf=BP_TestSetup.profileName(BPIntegration_Profile);
        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        
        // Data Createtion For OHC territory Mapping
        system.runAs(ohcUser)
        {
            List<BP_Territory__c> ohcTerMapList = BP_TestSetup.territoryMapping();
            Insert OHCTerMapList;
            
            Test.startTest();
            Account newAct = new Account(Name='OHC uki',BP_DLS_OHC_Created_Date__c='2018-02-01-08-00-00',
                                         BillingPostalCode='37010',BP_is_OHC_Account__c=true,BillingCity='Minis',
                                         BillingCountry='Ireland',BillingCountryCode='IE',BP_Market__c='UKI');
            insert newAct;
            
            Opportunity op = BP_TestSetup.ohcOpportunity(newAct.id,'Qualify');
            insert op;
            BP_OppTerrAssignDefaultLogicFilter temp = new BP_OppTerrAssignDefaultLogicFilter ();
            temp.getOpportunityTerritory2Assignments(new list<id>{op.id});
            BP_OppTerrAssignDefaultLogicFilter.Territory2Priority testData  = 
                new BP_OppTerrAssignDefaultLogicFilter.Territory2Priority(op.id,1,false);
            system.assertEquals(testData.territory2Id, op.id);
            
            //Update Account with blank postal code
            Account ac1 =[select id,BillingPostalCode,billingcountrycode from account where BillingPostalCode='37010'];
            system.assertEquals('37010',ac1.BillingPostalCode);
            ac1.BP_Special_Account_UKI__c=true;
            update ac1;
            
            Test.stopTest();
        }
    }
    
    //Naresh Chenikkayala :10-Oct-2023:Added for US-2826658
    @istest
    public static void accountTerrritoryValidationTest(){
        
        Profile pf=BP_TestSetup.profileName(BPIntegration_Profile);
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {
            List<BP_Territory__c> ohcDACHTerMapList = BP_TestSetup.territoryMappingDACH();
            Insert ohcDACHTerMapList;
            
            Test.startTest();             
            Account acc= new Account(Name='OHC Account Test3',BillingPostalCode='32159',
                                     BP_is_OHC_Account__c = true, BillingCountry='Germany',
                                     BillingCity='Minipolis',BillingCountryCode='DE',BP_Market__c='DACH', 
                                     phone = '98989', BP_Territory__c= ohcDACHTerMapList[0].Id);            
            system.debug('account for test is : ' +acc);
            Insert acc;
            
            account ac =[select id,Name,phone from account where BillingPostalCode='32159' limit 1];                                                
            ac.Name = 'Test Update';
            update ac;            
            
            Contact con = new Contact(FirstName = 'D2BContact', LastName = 'Test', MobilePhone = '+9187766543', Language__c = 'English',
                                      AccountId = acc.Id, Email = 'contacttest@test.com', BP_Market__c = 'DACH');     
            insert con;            
            Test.stopTest();
        }
        
    }   
}