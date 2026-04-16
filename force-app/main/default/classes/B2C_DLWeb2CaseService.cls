public with sharing class B2C_DLWeb2CaseService {
   /**
    @Description: contains the logic for identifying  web cases for Direct Life
    @Param :      List of Cases being processed(Trigger.new).
    @Return:      Void.
    **/
    
    public static void WebToCase(List<Case> newTriggerList) {
        list<case> caseToProcessList = new list<case>(); 
        list<Account> personAccountLst= new list<Account>();
        Id managedServicesId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(Label.B2C_Managed_Services).getRecordTypeId();      
        for(case webCase:newTriggerList) {
          if(webCase.IshomeMonitoring__C && webCase.Case_Domain__c==Label.B2C_AL_DL) {
            webCase.RecordTypeId=managedServicesId;
            caseToProcessList.add(webCase);
        }
       }
        if(caseToProcessList!=null && !caseToProcessList.IsEmpty()) {
           getPersonAccount(caseToProcessList);
        }
    }
    
      /**
    @Description: contains the logic for identifying cases with accounts
    @Param :      List of Cases being processed(Trigger.new).
    @Return:      Void.
    **/ 
    public static void getPersonAccount(list<case> caselist) {
        List<B2C_WebToCaseSetting__c> B2C_WebToCaseSetting=B2C_WebToCaseSetting__c.getall().values();
        List<B2C_WebToCaseSetting__c> B2C_WebToCaseSettingList = new list<B2C_WebToCaseSetting__c>();
        map<string,Account> accountUniqueIdMap = new map<string,Account>();    
        List<Account> personAccountList = new List<Account>();
        List<Account> accountsToUpdateList = new List<Account>();
        
        for(case cases:caselist) {
            if(cases.IsHomeMonitoring__c) {
                for(B2C_WebToCaseSetting__c web:B2C_WebToCaseSetting){ 
                    if (web.Branch__c == Label.B2C_Direct_Life) {
                       B2C_WebToCaseSettingList.add(web);
                       
                    }
                }
            }
        }
        
        personAccountList = Database.Query(B2C_Web2CaseService.getQueryString(B2C_WebToCaseSettingList,caselist));          
            if(personAccountList!=null) {
                for(Account uniqueAccountCheck:personAccountList) {
                    if(uniqueAccountCheck.FirstName!= null && uniqueAccountCheck.LastName!=null && uniqueAccountCheck.PersonEmail!=null) {
                        accountUniqueIdMap.put(uniqueAccountCheck.PersonEmail,uniqueAccountCheck);
                   
                    }
                   
                }
            }
            for(case caseAccountPresent : caselist ) {
                if(caseAccountPresent.IsHomeMonitoring__c) {              
                    if(accountUniqueIdMap.get(caseAccountPresent.SuppliedEmail.toLowerCase())!=null) {
                    caseAccountPresent.ContactId=accountUniqueIdMap.get(caseAccountPresent.SuppliedEmail.toLowerCase()).PersonContactId;        
                    caseAccountPresent.AccountId=accountUniqueIdMap.get(caseAccountPresent.SuppliedEmail.toLowerCase()).Id;        
                    accountsToUpdateList.add(updateAccount(caseAccountPresent,accountUniqueIdMap.get(caseAccountPresent.SuppliedEmail.toLowerCase())));
                    }
                    else {
                        caseAccountPresent.No_Info_Account__c=True;
                    }
                }
            }
            if(accountsToUpdateList!=null && !accountsToUpdateList.IsEmpty()) {
                B2C_WorkOrderClass.WorkOrderWrapperObject  WOInformation;
                B2C_AccountDAO.updatePersonAccountLst(WOInformation,accountsToUpdateList);
            }
        }
        
        
    public static account updateAccount(Case webCase,Account accountToUpdate) {
          if(webCase.Home_Phone__c!= null  && webCase.Home_Phone__c!='') {
              if(accountToUpdate.PersonOtherPhone==null || accountToUpdate.PersonOtherPhone=='') {
                  accountToUpdate.PersonOtherPhone=webCase.Home_Phone__c;
                }
            }
        return accountToUpdate;
    }   
  
  
}