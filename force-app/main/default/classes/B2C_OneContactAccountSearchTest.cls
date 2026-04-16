/**
@Classname :       B2C_OneContactAccountSearchTest
@Description :     This test class is written to cover B2C_OneContactAccountSearch. 
@Author:           Anurag Singh
@Last Modified:    03/17/2015
**/

@isTest(SeeAllData=false)
public class B2C_OneContactAccountSearchTest {
static TestMethod void B2C_OneContactAccountSearchTest(){
    User inTegrationUser = B2C_OneContact_TestDataUtility.getintegrationUser();
    User iUser = B2C_OneContact_TestDataUtility.getUser();
    //insert iUser;
    System.debug('iUser'+iUser.id);
    List<Account> accountInserList=B2C_OneContact_TestDataUtility.getAccountList();    
    List<Case> caseInserList=B2C_OneContact_TestDataUtility.getCaseList();
    
    System.runAs(iUser){
      insert caseInserList;  
    }
    
     List<Product2> productList=B2C_OneContact_TestDataUtility.getProductList();
     //List<Case> ambassadorCaseList=B2C_OneContact_TestDataUtility.getAmbassadorCaseList(accountInserList, productList);
   
    List<Task> taskList=B2C_OneContact_TestDataUtility.getTaskList();
    List<Task> updatedtaskList=B2C_OneContact_TestDataUtility.getUpdatedTaskList(taskList, caseInserList);
     //List<Case> attachmentCaseList=B2C_OneContact_TestDataUtility.getAttachmentCaseList(accountInserList);
    List<Task> attachmentTaskList=B2C_OneContact_TestDataUtility.getAttachmentTaskList(caseInserList);
      List<Attachment> attachmentList=B2C_OneContact_TestDataUtility.getAttachmentList(taskList);
    
   
     List<B2C_OC_I3Skills__c> CustomSettingList=B2C_OneContact_TestDataUtility.getCustomSettingList();
    
    Try{
        System.runAs(iUser){
            insert accountInserList;
            insert productList;
            insert CustomSettingList;
        }
    }Catch(DMLException Excep){
    system.debug('Insert FaliedFailed ' + Excep);
    }
    List<case> caseList=B2C_OneContact_TestDataUtility.getAmbassadorCaseList(accountInserList,productList);
    System.runAs(iUser)
    {   test.startTest();
        insert caseList; 
        //test.stopTest();
    }
    
     System.RunAs(iUser ) {
        system.debug('Insert tests' + caseList[1]);
        //test.startTest();
        B2C_OneContactAccountSearch.getAccountSearch('call','+917387766641',null);
        B2C_OneContactAccountSearch.getAccountSearch('call','+917387766642',null);
        B2C_OneContactAccountSearch.getAccountSearch('chat','test@gmail.com','Testproduct1');
        B2C_OneContactAccountSearch.getAccountSearch('chat','test1@gmail.com','');
        B2C_OneContactAccountSearch.getAccountSearch('chat','testing@gmail.com','Testproduct1');
        test.stopTest();
    
    }
    }
    
}