@isTest
public with sharing class BP_TransferActivitiesInTerritory_Test {
    public static testMethod void territoryAssignment()
    {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcUser=BP_TestSetup.createUser('OHC', 'Integration User', pf.Id);
        insert ohcUser;
        system.runas(ohcUser)
        {
            List<Account> accList=BP_TestSetup.ohcAccount();
        	insert accList;
            
            List<Territory2Type> terriType   = [SELECT id, DeveloperName from Territory2Type where  DeveloperName = 'Territory' LIMIT 1];
            Territory2Model terrModel = new Territory2Model();
            terrModel .DeveloperName='ModelName';
            terrModel.Name = 'Name';
            insert terrModel;
        	
            Territory2 objTerr = new Territory2(DeveloperName = 'TestTerritory', Territory2ModelId=terrModel.Id, Name='TestTerritory', Territory2TypeId=terriType[0].Id);
            insert objTerr;
            ObjectTerritory2Association ojbTer2Association = new ObjectTerritory2Association(ObjectId = accList[0].id, Territory2Id =objTerr.id, AssociationCause='Territory2Manual');
            insert ojbTer2Association;
            Profile p = BP_TestSetup.profileName('BP_Sales Agent');
            User u1=BP_TestSetup.createUser('Sales', 'DemoAgent1', p.Id);
            u1.Username='DemoUser1'+System.currentTimeMillis()+'@demouser1.com';
            insert u1;
            User u2=BP_TestSetup.createUser('Sales', 'DemoAgent2', p.Id);
            u2.Username='DemoUser2'+System.currentTimeMillis()+'@demouser2.com';
            insert u2;
            
            Contact con=new Contact(firstname='demo',lastname='contact',accountId=accList[0].id);
            insert con;
            
            List<Opportunity> oppList = new List<Opportunity>();
            oppList.add(BP_TestSetup.ohcOpportunity(accList[0].id,'Develop'));
            insert oppList;
            List<sObject> activityList = new List<sObject>();
            Task t= BP_testSetup.createTask(accList[0].id);
            t.OwnerId=u1.id;
            activityList.add(t);
            Task t1= BP_TestSetup.createTask(oppList[0].id);
            t1.OwnerId=u1.id;
            activityList.add(t1);
            insert activityList;
            
            Test.startTest();
            List<BP_FlowInputs> inputList = new List<BP_FlowInputs>();
            inputList.add(new BP_FlowInputs());
            inputList[0].territory=objTerr.id;
            inputList[0].userId=u1.id;
            inputList[0].newUserId=u2.id;
            BP_TransferActivitiesInTerritory.transferActivities(inputList);
            Test.stopTest();
        }
    }
    static void accountCreation()
    {
        List<Account> accList=BP_TestSetup.ohcAccount();
        insert accList;
    }
    static void territoryCreation(){
        List<Territory2Type> terriType   = [SELECT id, DeveloperName from Territory2Type where  DeveloperName = 'Territory' LIMIT 1];
        Territory2Model terrModel = new Territory2Model();
        terrModel .DeveloperName='ModelName';
        terrModel.Name = 'Name';
        insert terrModel;
        
        Territory2 objTerr = new Territory2(DeveloperName = 'TestTerritory', Territory2ModelId=terrModel.Id, Name='TestTerritory', Territory2TypeId=terriType[0].Id);
        insert objTerr;
    }
}