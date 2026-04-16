/**
@Classname :       B2C_MaskInactiveUsersTwoYears
@Description :     This class is written for GDPR Inactive Users masking.
@Author:           Sujit Nirkhe
@Last Modified:    23/10/2019
**/
global class B2C_MaskInactiveUsersTwoYears implements Database.Batchable<sObject>,Database.stateful{
   public integer successCount = 0;
   public integer failCount = 0;
   global Database.QueryLocator start(Database.BatchableContext BC){
      String usrStr = 'Inactive'; 
      String query = 'SELECT CommunityNickname,AboutMe,Address,Alias,City,CompanyName,Email,Extension,Fax,FirstName,Id,IsActive,LastName,MobilePhone,Name,Phone,State,Street,Username FROM User WHERE IsActive = False AND LastLoginDate <  LAST_N_YEARS:2 AND FirstName != :usrStr';
      if(Test.isRunningTest()){
          query = 'SELECT CommunityNickname,AboutMe,Address,Alias,City,CompanyName,Email,Extension,Fax,FirstName,Id,IsActive,LastName,MobilePhone,Name,Phone,State,Street,Username FROM User Limit 1';
      }
      return Database.getQueryLocator(query);
   }

   global void execute(Database.BatchableContext BC, List<User> scope){
       List<User> userList = new List<User>();
       for(User u: scope){
           userList.add(u);
       }
       for(User u: userList){
           System.debug('UserId'+u.Id);
           u.FirstName = 'Inactive';
           u.LastName = 'User';
           u.Username = 'inactive_'+u.Username;
           u.City= null;
           u.Street= null;
           u.State = null;
           u.Country= null;
           u.postalCode = null;
           u.aboutMe = null;
           u.Extension = null;
           u.Fax = null;
           u.MobilePhone = null;
           u.Phone = null;
           u.alias = 'inUsr';
           
        }
        try{
            List<Error_Log__c> errorLogList = new List<Error_Log__c>();
            database.SaveResult[] ds =  Database.update(userList,false);
            for(Integer i=0;i<ds.size();i++)
            {
                database.SaveResult d = ds.get(i);
                System.debug('d value '+d.isSuccess());
                if(d.isSuccess()){
                    System.debug('before Success '+successCount);
                    successCount++;
                    System.debug('after Success '+successCount);
                }
                else{
                    System.debug('before Fail '+failCount);
                    failCount++;
                    System.debug('after Fail'+failCount);
                    //Create Error Log for Failed User Update
                    Error_Log__c errLog = new Error_Log__c();
                    errLog.Error_Status__c = 'New';
                    errLog.External_System__c = 'N/A';
                    errLog.Internal_ID__c = userList.get(i).Id;
                    //errLog.Message_Body__c = d.getErrors();
                    for (Database.Error e : d.getErrors()){  
                    errLog.Message_Body__c = errLog.Message_Body__c + ', '+e.getMessage()+' '+d.getId();
                    }
                    errLog.Type_of_Error__c = 'Data';
                    errLog.Error_Description__c= System.Label.GDPR_User_ERRDESC;
                    String fullRecordURL = URL.getOrgDomainUrl().toExternalForm() + '/' + userList.get(i).Id;
                    system.debug('URL is'+fullRecordURL );
                    errLog.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
                    errorLogList.add(errLog);
                }
            }
            if(errorLogList.size()>0)
                insert errorLogList;
        }catch(Exception e)
        {
            System.debug('User update failed : '+e);
        } 
    }

   global void finish(Database.BatchableContext BC){
       System.debug('SuccessCount is '+successCount);
       System.debug('FailCount is '+failCount);
       GDPR_Data_Retention_Details__c batchDetails = new GDPR_Data_Retention_Details__c();
       batchDetails.Object_Name__c = 'User';
       batchDetails.Success_Count__c = successCount;
       batchDetails.Failure_Count__c = failCount;
       batchDetails.Batch_Execution_Date__c = System.Today();
       insert batchDetails ;
   }
}