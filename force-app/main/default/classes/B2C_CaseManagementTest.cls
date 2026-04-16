/*
* @ClassName         : B2C_CaseManagementTest
* @Description       : This class is the test class which is covering the code of B2C_CaseManagement class.
* @Last Modified     : 21/8/2015
*/

@isTest(SeeAllData=False)
public without sharing  class B2C_CaseManagementTest{

@isTest static void test_putValueInCase(){
              
            List<Case> caseList = new List<Case>();       
    
            Profile profileName = B2C_UtilityClass.getHomeMonitoringProfileId();
            User userRecordTest=B2C_UtilityClass.getUserRecord(profileName); 
            insert userRecordTest;
            
            system.runAs(userRecordTest) {
            
            Account acc1 = B2C_UtilityClass.getAccountRecordForDupCheck1();
            insert acc1;
          	String uniqueUsername = 'testuser' + DateTime.now().getTime() + '@example.com';
            Integer random = Integer.valueof((Math.random() * 1000000));
            String randomNumber = String.valueOf(random);
            RecordType accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1];
        	Account acc2 = new account(RecordTypeId = accRec.Id,FirstName = 'Onkar',LastName = 'Raj',PersonEmail = uniqueUsername,PersonHomePhone= randomNumber,Retype_Home_Phone__pc = randomNumber, PersonMobilePhone =randomNumber,Retype_Mobile_Phone__pc = randomNumber,Phone_Type__pc = 'Other Work');
        	  
            //Account acc2 = B2C_UtilityClass.getAccountRecordForDupCheck1();
            acc2.type = 'Workshop';
            insert acc2;
                
            List<Asset> assetList = new List<Asset>();
            List<Product2> productList1 = new List<Product2>();
            productList1 = B2C_UtilityClass.getProductRecord();
            insert productList1;
                        
            Product2 prod1 = new Product2();
            prod1.name = 'Prod1';
            prod1.ProductCode = 'Prod1';
            prod1.Model_Number__c = 'Prod1';
            prod1.IsActive = true;
            prod1.For_Calculation__c = true;
            prod1.Group__c = 'Home Communicator1';
            insert prod1;
            
            Product2 prod2 = new Product2();
            prod2.name = 'Prod2';
            prod2.ProductCode = 'Prod2';
            prod2.Model_Number__c = 'Prod2';
            prod2.IsActive = true;
            prod2.For_Calculation__c = true;
            prod2.Group__c = 'Home Communicator2';
            insert prod2;
            
            Product2 prod3 = new Product2();
            prod3.name = 'Prod3';
            prod3.ProductCode = 'Prod3';
            prod3.Model_Number__c = 'Prod3';
            prod3.IsActive = true;
            prod3.For_Calculation__c = true;
            prod3.Group__c = 'Home Communicator3';
            insert prod3;
                
            assetList = B2C_UtilityClass.getAssetRecord2(acc1 ,productList1);
            assetList[0].Status = 'Active';
            assetList[1].Status = 'Active';
            assetList[2].Status = 'Active';
            insert assetList;
            
            Pricebook2 pricebook = B2C_UtilityClass.getHMPricebook();
            insert pricebook;
            serviceContract srvc1 = B2C_UtilityClass.testCaseManagement(acc1);
            srvc1.pricebook2id = pricebook.id;         
                         
            caseList = B2C_UtilityClass.getCaseRecord(acc1,productList1);
            caseList[0].Requested_Product_1__c = prod1.id;
            caseList[0].Requested_Product_2__c = prod2.id;
            caseList[0].Requested_Product_3__c = prod3.id;
            caseList[0].Ship_To_Party_Address__c= 'Same as Home Address';
            caseList[0].Account_Name__c = null;
            caseList[1].Ship_To_Party_Address__c= 'Same as Billing Address';
            caseList[0].Name__c = acc1.id;
            caseList[2].Ship_To_Party_Address__c= 'Same as Mailing Address';
            caseList[0].Name__c = acc1.id;
            caseList[3].Ship_To_Party_Address__c= 'Same as Shipping Address';
            caseList[0].Name__c = acc1.id;
            caseList[0].Caller_Name__c = acc1.id;
            caseList[1].Caller_Name__c = acc1.id;
            caseList[0].Origin = 'Online chat';
            caseList[1].Origin = 'Online chat';
            caseList[0].Service_Contract__c = srvc1.id;
    
            insert caseList;
            
            Map<id, case> oldmap = new map<id, case>(caseList);
            
            List<case> newCase = new List<case>();
            caseList[0].workshop__c = acc2.Id;
            caseList[0].Work_Order_Type__c = 'Repair';
            newCase.add(caseList[0]);
            update newCase;
            
            List<Task> listTask = new List<Task>();
            listTask = B2C_TestDataUtility.getTaskData(caseList);
            listTask[0].SoundBiteCampaignId__c = '21333112';
            insert listTask;
            
            test.startTest();
			//US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
			/*B2C_CaseManagement.updateManagerName(caseList);
            B2C_CaseManagement.populateModelnumber(caseList);
            B2C_CaseManagement.putValueInCase(caseList);*/
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
            B2C_CaseManagement.updateFirstOutboundActivityStatus(listTask);
			B2C_CaseManagement.updateApplicableForLionCheck(newCase, caseList, oldmap);
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
			/*B2C_CaseManagement.updateShipToCase(caseList);
            B2C_CaseManagement.validateAccountAddressonCase(caseList);*/
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
			B2C_CaseManagement.getAssetStatus(assetList[0].Id);
            B2C_CaseManagement.getWorkshopName(acc1.Id);
            //B2C_CaseManagement.assignRule(caseList); //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code
            
            test.stopTest();
        }
     }
     
     
 }