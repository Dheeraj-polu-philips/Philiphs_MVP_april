/**Author: Riddhi
Created Date:   09/12/2017
Description: US261080: Test class for apex class B2B2C_CaseFeedPost.
**/  
@isTest(seeAllData=false)
Public class B2B2C_CaseFeedPostTest{
 Public testmethod static void fetchUserCase(){
   
   User IntAgentUser = B2B2C_TestDataUtility.integrationUser();
    insert IntAgentUser;
   
   Account Progacc = B2B2C_TestDataUtility.getBusinessAccount();
    insert Progacc;    
        
   Contact con = B2B2C_TestDataUtility.getContact();
    con.AccountId = Progacc.Id;
    insert con; 
    
   User us = B2B2C_TestDataUtility.createPortalUser();
    us.contactId = con.id;
    insert us;
    
   Case testcase = B2B2C_TestDataUtility.getManagedServicesCase(Progacc); 
    System.runAs(IntAgentUser){
       insert testcase;
     }
   
   Map<id,id> caseMap = new Map<id,Id>();
    caseMap.put(Progacc.id,testcase.id);  
    B2B2C_CaseFeedPost.fetchPortalUserCase(caseMap);
   
              
 }

}