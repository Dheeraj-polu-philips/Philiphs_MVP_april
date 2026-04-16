/*******************************************************************************************
Name:       B2C_AccountsGDPR_Test
Copyright ©Philips
============================================================================================
Purpose: This apex class is used to test GDPR accounts for B2C_AccountsGDPR class
============================================================================================
History

VERSION        AUTHOR                  DATE             DETAIL 
1.0 		Shrivatsa Sanjeev		   21-May-2021      Related to 3155485 
********************************************************************************************/

@isTest
public class B2C_AccountsGDPR_Test {
	
    @isTest
    static void sendMailMethod1(){
        List<String> emailIds = new List<String>();
        for(Integer i = 0; i<20;i++){
            emailIds.add('gdpr@test'+i+'.com');
        }
        
        List<Account> accList = new List<Account>();

		for(Integer i = 0; i<20;i++){
    	Account acc = new Account();
    	acc.Salutation = 'Mr';
    	acc.FirstName = 'GDPR'+i;
    	acc.LastName = 'Test';
    	acc.PersonEmail='gdpr@test'+i+'.com';

    	accList.add(acc);
       }

  try{
    insert accList;
    System.debug('Records inserted successfully');
   }
        catch(DMLException e){
	System.debug('Records Error-->'+e.getMessage());    
        }
        
     Test.starTTest();
        B2C_AccountsGDPR.markGDPRAccounts(emailIds);
     Test.stopTest();   
 }
    
}