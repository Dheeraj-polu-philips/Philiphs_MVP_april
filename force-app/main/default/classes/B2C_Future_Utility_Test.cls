@IsTest(seeAllData = false)
public class B2C_Future_Utility_Test {
    
    @IsTest
    public static void futureupdatetest()
    {
        RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        Account acc=new Account();
        acc.RecordTypeId = accRec.Id;
            acc.FirstName = 'Keyur' ;
            acc.LastName = 'Datta';
            acc.PersonMobilePhone = '8600847565';
            acc.Retype_Mobile_Phone__pc = '8600847565';
        	acc.Email_Address__c = 'test@test.com';
            //acc.PersonBirthdate = '2/25/2015';
            acc.Home_Phone_Ext__pc = '1234';
            acc.Phone_Type__pc = 'Work';
            acc.Other_Phone_Ext__pc = '1234';
            acc.Home_Complex_Facility_Name__pc = 'Fair Oaks';
            acc.PersonOtherStreet = 'El Camino Real';
            acc.PersonOtherCity = 'Sunnyvale';
            acc.PersonOtherState = 'California';
            acc.PersonOtherCountry = 'United States';
            acc.PersonOtherPostalCode = '411029';
            acc.Language__c = 'English';
            acc.Phone_Type__pc = 'Other Work';
        
        insert acc;
        
        
        RecordType accRec1 = [Select Id From RecordType Where SObjectType ='Account' and name = 'Business Account' limit 1];
        Account acc1 = new account();
        acc1.RecordTypeId = accRec1.Id;
        acc1.Name = 'Test Program';
        acc1.Program_Code__c='12345';
        
        ServiceContract serviceContract = new ServiceContract(); 
            serviceContract.Name = 'testServiceContract';
            serviceContract.AccountId= acc.id;
        	serviceContract.Program__c = acc1.id;
            serviceContract.Auxillary_Status__c = 'Pending Unit Assignment';
            serviceContract.Service_Status__c = 'New'; 
            serviceContract.Copy_Home_Address_to_Service__c = true;
            serviceContract.Address_status_1__c = 'Active';
            serviceContract.Home_Phone_1__c = '1234567890';
            serviceContract.Phone_Type_1__c = 'Additional Home';
            serviceContract.Retype_Home_Phone_1__c = '1234567890';
            serviceContract.Hidden_Key_Location_1__c = 'Under Door Mat';
            serviceContract.Hidden_Key_Location_2__c = 'Under Door Mat1';
            serviceContract.Household_Warnings_1__c = 'Ask to speak with sub';
            serviceContract.Household_Warnings_2__c = 'Ask to speak with sub';
        serviceContract.Payer_and_Payer_Type_Checked__c = True;
        insert serviceContract;
        
        insert acc1;
        Case cs=new Case();
        cs.Origin='Chat';
        cs.Status='New';
        cs.AccountId=acc.id;
        cs.Service_Contract__c=serviceContract.Id;
        cs.Program__c = acc.id;
        cs.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Test.startTest();
        insert cs;
        
        
        Map<Id,Id> MapContractProgram = new Map<Id,Id>();
        Set<Id> srvcid = new Set<Id>();
        MapContractProgram.put(serviceContract.Id,acc1.ID);
        srvcid.add(serviceContract.Id);
        System.debug('map'+MapContractProgram);
        System.debug('srvcid'+srvcid);
        
		B2C_Future_Utility.futureupdate(srvcid,MapContractProgram);
        System.debug('cs.Program__c'+cs.Program__c);
		
        List<case> caselist = new List<case>();
        caselist.add(cs);
        Map<Id,List<Case>>accountCaseMap = new Map<Id,List<Case>>();
        accountCaseMap.put(acc.id,caselist);
        Map<Id,Account> newMapAccountMap = new Map<Id,Account>();
        newMapAccountMap.put(acc.id,acc);
        
         String jsonstring = json.serialize(accountCaseMap);
         String jsonnewMapAccountMap = json.serialize(newMapAccountMap);
        B2C_Future_Utility.futuredynamicFieldsForRMA(jsonstring,jsonnewMapAccountMap);
        Test.stopTest();
        
    }

}