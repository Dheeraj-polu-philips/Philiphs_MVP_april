/**
@Classname :       B2C_AccountDAOTest
@Description :     This test class is written to cover getpersonAccountLst(). 
@Author:           Sandip Padekar
@Last Modified:    09/05/2014
**/

@isTest(SeeAllData=true)
public class B2C_AccountDAOTest{
    
    /**
    @Description: Cover getpersonAccountLst,getpersonAccountLst,getUUIDAccountList methods.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void getAccountRecordTest() {
        Account getPersonAccount = B2C_TestDataUtility.getPersonAccount() ;
        List<Account> getPersonAccountList = new List<Account>();
        B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation  = new B2C_WorkOrderClass.WorkOrderWrapperObject();
        Account dAcc = B2C_TestDataUtility.getDealerAcc(); 
        Account pAcc = B2C_TestDataUtility.getPersonAcc();
        List<Id> lstAccountId = new LIst<Id>();
        lstAccountId.add(pAcc.Id);
        set<Id> accountId = new set<Id>(); 
        accountId.add(pAcc.Id);   
        Account workShop = B2C_TestDataUtility.getWorkShop();
        product2 prod = B2C_TestDataUtility.getWOProd(); 
        Asset dAsset = B2C_TestDataUtility.getWOAsset(dAcc, prod);
        Asset pAsset = B2C_TestDataUtility.getWOAsset(pAcc, prod);
        
        workOrderInformation = B2C_TestDataUtility.workOrderInfo(workOrderInformation);
        test.startTest();
        insert getPersonAccount;
        Account getPersonAccount2 = B2C_TestDataUtility.getPersonAccount() ;
        system.assertequals(getPersonAccount.LastName,'Harrison');
        insert getPersonAccountList;
        for(Account accobj: getPersonAccountList){
                system.assertequals(accobj.LastName,'Harrison');
            }
        set<string> caseEmailIdSet = new set<string>();
        caseEmailIdSet.add('mayank.jain2007@gmail.com');
        set<id> caseAccountId = new set<id>();
        caseAccountId.add(getPersonAccount.id);
        list<id> listAccID = new list<id>();
        listAccID.add(getPersonAccount.id);
        B2C_AccountDAO.getPersonAccountRecordType();
        B2C_AccountDAO.getpersonAccountLst(caseEmailIdSet);
        B2C_AccountDAO.insertPersonAccountLst(WorkOrderInformation, getPersonAccountList);
        B2C_AccountDAO.getcaseAccountLst(caseAccountId);
        B2C_AccountDAO.getAccList(listAccID);
        B2C_AccountDAO.getWorkShopInfo(getPersonAccount.id);
        B2C_AccountDAO.getAccountRecord(getPersonAccount.id);
        B2C_AccountDAO.getSmsAccount(pAcc.Id);
        B2C_AccountDAO.getAccountForCase(lstAccountId);
        B2C_AccountDAO.getDealerAccount(accountId);
        B2C_AccountDAO.getPersonAccountList('select id from account limit 10' );
        B2C_AccountDAO.getUUIDAccountList('1b9f67c1-9b06-4d55-8e07-3b44937f4d7b');
        B2C_AccountDAO.insertPersonAccount(WorkOrderInformation, getPersonAccount );
        B2C_AccountDAO.updatePersonAccountLst(WorkOrderInformation, getPersonAccountList);
        B2C_AccountDAO.getpersonAccountInfo('searchParam1','searchParam2','searchParam3',true,'searchParam4','searchParam5');
        B2C_AccountDAO.getpersonAccountInfo('searchParam1','searchParam2','searchParam3',false,'searchParam4','searchParam5');
        B2C_AccountDAO.workOrderAccountUpdate(WorkOrderInformation, getPersonAccount);
        B2C_AccountDAO.workOrderAccountInsert(WorkOrderInformation, getPersonAccount2);
        B2C_AccountDAO.getWorkShopAccountInfo('54679');
        B2C_AccountDAO.getpersonAccountDuplicateCheck('972999999','testuser1278@yopmail.com','Firstname','lastName','899888998');
        B2C_AccountDAO.getAccountListAddress(caseAccountId);
        B2C_AccountDAO.getProgramAccountMap(lstAccountId);
        B2C_AccountDAO.updateIncomingAccountList(getPersonAccountList);
        test.stopTest();
       
    }
    

@isTest(SeeAllData=true)
        static void updateSubscriptionInfoTest() {
         List<Id> paramList = new List<Id>();
        
         Zuora__Subscription__c zsub = new Zuora__Subscription__c();
         zsub.BundleName__c ='Test';
         zsub.List_of_products2__c ='Test List';
        
         insert zsub;
         paramList.add(zsub.Id);
         
         Zuora__Product__c zproduct = new Zuora__Product__c();
         zproduct.Zuora__Description__c ='Test';
         zproduct.Name ='Test Product';
         zproduct.Zuora__SKU__c ='test';
        
         insert zproduct;
            Zuora__Product__c zpro=[Select id,Name from Zuora__Product__c where Name='Test Product' Limit 1];
            system.assertEquals(zpro.Name,'Test Product','name matched');
       
        
        Zuora__SubscriptionProductCharge__c zsubch = new Zuora__SubscriptionProductCharge__c();
        zsubch.Name='Shipping';
        zsubch.Zuora__Product__c = zproduct.id;
        zsubch.Zuora__Subscription__c =zsub.id; 
        
        insert zsubch;
        
        
        test.StartTest();
        //B2C_AccountDAO accDao = new B2C_AccountDAO();
        B2C_AccountDAO.updateSubscriptionInfo(paramList);
        test.StopTest();
    
    }
    // AccountDAO class --> populateAccountKeys method for populate FLE, FLH, FLP key on before insert : Snehal Raut 13-01-2020
    @isTest
    public static void testAccountInsert()
    {
        Map<Id,Account>oldaccMap=new Map<Id,Account>();
        List<Account> accList = B2C_TestDatafactoryClass.testAccountInsert(20);
        for(Account acc:[select id,LastName,Name,FLP_Key__c,FLE_Key__c,FLH_Key__c,IsPersonAccount from Account where Id =:accList[1].Id])
        {
            //System.assertEquals(acc.Name,'PopulateKeys1 Test Account1');
            //System.assertEquals(acc.FLE_Key__c,'PopulateKeys1TestAccount1test@test1.com');
            //System.assertEquals(acc.FLP_Key__c,'PopulateKeys1TestAccount1');
            //System.assertEquals(acc.FLH_Key__c,'PopulateKeys1TestAccount1');
        }
        Test.startTest();
        B2C_AccountDAO.populateAccountKeys(accList,oldaccMap,true);
        Test.stopTest();
        
    }
    // AccountDAO class --> populateAccountKeys method for populate FLE, FLH, FLP key on before insert : Snehal Raut 13-01-2020
    @isTest
    public static void testAccountUpdate()
    {
        Map<Id,Account>oldaccMap=new Map<Id,Account>();
        Map<Id,Account>oldaccMap1=new Map<Id,Account>();
        List<Account> updateaccList1 = new List<Account>(); 
        List<Account> updateaccList2 = new List<Account>(); 
        List<Account> updateaccListrecrdId = new List<Account>(); 
        List<Account> accList = B2C_TestDatafactoryClass.testAccountInsert(10);
       	Id personAccountRecordType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        
        for(Account acc:[select FirstName,LastName,PersonHomePhone,PersonMobilePhone,PersonEmail,B2B_Sold_to_Cust_ID__c,FLP_Key__c,IsPersonAccount, FLE_Key__c, FLH_Key__c,FLEId_key__c from Account where Id IN:accList])
        {
            oldaccMap.put(acc.Id,acc);
            acc.PersonHomePhone = '12345';
            acc.PersonMobilePhone = '45678';
            acc.PersonEmail = 'updatefle@test.com';
            acc.B2B_Sold_to_Cust_ID__c = '34567';
            acc.RecordTypeId = personAccountRecordType;
            updateaccList1.add(acc);
            
            
        }
        update updateaccList1;
        for(Account acc1 : [select id,FLP_Key__c,FLH_Key__c,FLE_Key__c,FLEId_key__c ,IsPersonAccount from Account where Id =:updateaccList1[4].Id])
        {
            //System.assertEquals(acc1.FLP_Key__c,'PopulateKeys4TestAccount445678');
            //System.assertEquals(acc1.FLH_Key__c,'PopulateKeys4TestAccount412345');
            //System.assertEquals(acc1.FLE_Key__c,'PopulateKeys4TestAccount4updatefle@test.com');
            //System.assertEquals(acc1.FLEId_key__c,'PopulateKeys4TestAccount4updatefle@test.com34567');
        }
        
        for(Account acc2:[select FirstName,LastName,PersonHomePhone,PersonMobilePhone,PersonEmail,B2B_Sold_to_Cust_ID__c,FLP_Key__c, FLE_Key__c,IsPersonAccount, FLH_Key__c,FLEId_key__c from Account where Id IN:accList])
        {
            oldaccMap1.put(acc2.Id,acc2);
            acc2.PersonMobilePhone = '45678';
            acc2.PersonHomePhone ='';
            acc2.PersonEmail ='';
            acc2.FirstName= '';
            acc2.B2B_Sold_to_Cust_ID__c='';
            acc2.RecordTypeId = personAccountRecordType;
            updateaccList2.add(acc2);
        }
        update updateaccList2;
        for(Account acc1 : [select id,FLP_Key__c,FLH_Key__c,FLE_Key__c,FLEId_key__c,IsPersonAccount from Account where Id =:updateaccList2[9].Id])
        {
            //System.assertEquals(acc1.FLP_Key__c,'TestAccount945678');
            //System.assertEquals(acc1.FLH_Key__c,'TestAccount9');
            //System.assertEquals(acc1.FLE_Key__c,'TestAccount9');
            //System.assertEquals(acc1.FLEId_key__c,'TestAccount9');
        }
        
        Test.startTest();
        B2C_AccountDAO.populateAccountKeys(updateaccList1,oldaccMap,false);
        B2C_AccountDAO.populateAccountKeys(updateaccList2,oldaccMap1,false);
        Test.stopTest();
    }
    
}