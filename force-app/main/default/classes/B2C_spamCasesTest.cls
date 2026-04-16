/**
@Classname :       B2C_spamCasesTest
@Description :     This class is the test class which is covering the code of B2C_spamCasesClass
@Author:           Pooja Muley
@Last Modified:    10/13/2016
**/
@isTest(SeeAllData=false)
public class   B2C_spamCasesTest{
    static TestMethod void myTest(){
        
        List<Case> caseList = new List<Case>();
        B2C_spamCases con = new B2C_spamCases();
        List<id> caseIds = new List<id>();
        Account acc1 = B2C_UtilityClass.getAccountRecordForDupCheck1();
        insert acc1;

        List<Asset> assetList = new List<Asset>();
        List<Product2> productList1 = new List<Product2>();
        productList1 = B2C_UtilityClass.getProductRecord();
        insert productList1;
        
        assetList = B2C_UtilityClass.getAssetRecord2(acc1 ,productList1);
        insert assetList;
        
        Pricebook2  pricebook = B2C_UtilityClass.getHMPricebook();
        insert pricebook;
        

        caseList = B2C_UtilityClass.getCaseRecord(acc1,productList1);
        insert caseList;
        List<Task> tasks = new List<Task>();
        for(Case cs : caseList){
            Task tsk = new Task();
            tsk.ActivityDate = Date.today().addDays(7);
            tsk.Subject='Sample Task';
            tsk.WhatId = cs.Id;
            tsk.OwnerId = UserInfo.getUserId();
            tsk.Status='Not Started';
            tasks.add(tsk);
        }
        insert tasks;
        for(Case cs : caseList){
            caseIds.add(cs.id);
        }

        Test.startTest();
        //B2C_spamCases.updateCasesandActivities(caseIds);
        B2C_spamCases.updateCasesandActy(caseIds);
        test.stopTest();
    }
    /**
     * Test Method for getProfileName
     **/
     @isTest
    static void testGetProfileName(){
        test.startTest();
        String profileName = B2C_spamCases.getProfileName();
        system.assert(profileName != null);
        Profile pro = [SELECT Id, Name FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        system.assertequals(pro.Name, 'Standard User' , 'Profile matched');
        test.stopTest();
    }    
}