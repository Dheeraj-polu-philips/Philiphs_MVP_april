/**
@Classname :       B2C_ContactDAOTest
@Description :     This class is written to perform query/DML Contact Object.
@Author:           Neha Garg
@Last Modified:    09/04/2014
**/
@isTest(SeeAllData=false)
public class B2C_ContactDAOTest{
     static TestMethod void getcontactRecordTest(){
          Account getPersonAccount = B2C_TestDataUtility.getPersonAccount() ;
          List<Account> getPersonAccountList = B2C_TestDataUtility.getPersonAccountData() ;
          test.startTest();
          insert getPersonAccount;
          insert getPersonAccountList;
          B2C_ContactDAO.getcontactRecord(getPersonAccount.id);
          B2C_ContactDAO.getpersonContact(getPersonAccount);
          B2C_ContactDAO.getpersonContactLst(getPersonAccountList);
          test.stopTest();
     }
}