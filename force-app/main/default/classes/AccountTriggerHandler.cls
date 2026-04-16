public  class AccountTriggerHandler extends XC_TriggerHandlerFrameWork {
    
    public static boolean recursiveUpdateFlag = false;  //Ashish Singh: 11-04-2024: Boolean flag added to bypass recursive validation
    public static boolean recursiveUpdateFlag1 = false;
    // Added for Bug 3801478 Starts
    public static Id accPartnerRecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
    public List<Account> lstNewRecs = new List<Account>();
    public List<Account> lstOldRecs = new List<Account>();
    // Added for Bug 3801478 Ends
    protected override void beforeInsert() {        
        if (ohc_list.size() > 0) {
            ohcOperations();
        }
        if (ptp_list.size() > 0) {
        } 
        if (acg_list.size() > 0) {
            beforeInsertACG();  
        }
    }
    
    protected override void beforeUpdate() {
        if (ohc_list.size() > 0) {
            ohcOperations();
            beforeupateAccountUpdateCheck(); // Added By Naresh for user story : 2195862
        }
        if (ptp_list.size() > 0) {
            ptpOperations();
        } 
        if (acg_list.size() > 0) {
            beforeUpdateACG();  
        } 
    }
    
    protected override void afterInsert() {         
        if (ohc_list.size() > 0) {
            ohcOperations();
        }
        if (ptp_list.size() > 0) {
        } 
        if (acg_list.size() > 0) {
            afterInsertACG();   
        }
        //This works for SFMC irrespective of all Tracks
        //Iterating over all data - Fix SonarQube error 3490591 
         for(SObject accObj : trigger.new) {
            Account acc = (Account)accObj;
            if (String.isNotEmpty(acc.PersonOtherCountry) && !System.isFuture() && !System.isBatch() && acc.PersonEmail !=null){ 
                B2C_SFMC_ConsumerRegistration.crAfterInsert(acc);
            }
            // Added for Bug 3801478 Starts
            if(acc.RecordTypeId == accPartnerRecordTypeId){
                lstNewRecs.add(acc);
                lstOldRecs.add(acc);
            }
            // Added for Bug 3801478 Ends
         }
         //wcmsOperations(Trigger.new, Trigger.old); // Added for 3274622, Added Trigger.old for 3595600, Commented for Bug 3801478
         // Added for Bug 3801478 Starts
         if(lstNewRecs.size()>0){
             wcmsOperations(lstNewRecs, lstOldRecs); // Added for 3274622, Added Trigger.old for 3595600
         }
         // Added for Bug 3801478 Ends
    }
        
    protected override void afterUpdate() {
        if (ohc_list.size() > 0) {
            ohcOperations();
        }
        if (ptp_list.size() > 0) {
            ptpOperations();
        } 
        if (acg_list.size() > 0) {
            afterUpdateACG();   
        }
        //This works for SFMC irrespective of all Tracks
        //Iterating over all data - Fix SonarQube error 3490591
        for(Integer i=0; i<trigger.new.size(); i++){
            SObject sbNew = trigger.new[i];
            SObject sbOld = trigger.old[i];
            Account accNew = (Account)sbNew;
            Account accOld = (Account)sbOld;
            
            if (String.isNotEmpty(accNew.PersonOtherCountry) && !System.isFuture() && !System.isBatch() && accOld.PersonEmail !=null){ 
            
                    B2C_SFMC_ConsumerRegistration.crAfterUpdate(accNew,accOld);
            }
            // Added for Bug 3801478 Starts
            if(accNew.RecordTypeId == accPartnerRecordTypeId){
                lstNewRecs.add(accNew);
                lstOldRecs.add(accOld);
            }
            // Added for Bug 3801478 Ends
        } 
        //wcmsOperations(Trigger.new, Trigger.old); // Added for 3274622, Added Trigger.old for 3595600, Commented for Bug 3801478
        // Added for Bug 3801478 Starts
        if(lstNewRecs.size()>0){
            wcmsOperations(lstNewRecs, lstOldRecs); // Added for 3274622, Added Trigger.old for 3595600
        }
        // Added for Bug 3801478 Ends
    }
    
    // Added for 3274622 Starts
    /**
     * @description : Method use to call 'createupdateClaimerRecs' method to create Claimer records
     * @param : List<Account> lstNewAccountRecs, List<Account> lstOldAccountRecs
     * @return : void
    */
    public void wcmsOperations(List<Account> lstNewAccounts, List<Account> lstOldAccounts){ // Added List<Account> lstOldAccounts for 3595600
        try{
            BP_OHC_ByPassSetting__c cs=BP_OHC_ByPassSetting__c.getInstance();
            if(cs.BP_Account_TriggerByPass__c==False){
                WC_AccountTriggerHandler objACT = new WC_AccountTriggerHandler();
                WC_AccountTriggerHandler.createupdateClaimerRecs(lstNewAccounts, lstOldAccounts); // Added lstOldAccounts for 3595600
            }
        }catch(Exception ex){
            WC_ErrorLoggerClass.ErrorLog log=new WC_ErrorLoggerClass.ErrorLog();
            log.errorDescription='Error in AccountTriggerHandler - ' + ex.getMessage() ;
            log.messageBody=ex.getCause()+' - Line Number : '+ex.getLineNumber()+' - Stack Trace '+ex.getStackTraceString();
            WC_ErrorLoggerClass.addErrorLog(Log);
        }
    }
    // Added for 3274622 Ends
        
    public void ohcOperations() {
        if (trigger.isInsert && trigger.isBefore) {
            BP_AccountTriggerHelper.beforeOpperation((List<Account>)ohc_list,convertSobjToAccount(ohc_oldMap),true);
           
        }
        else if (trigger.isUpdate && trigger.isBefore) {
            BP_AccountTriggerHelper.beforeOpperation((List<Account>)ohc_list,convertSobjToAccount(ohc_oldMap),false);
            BP_AccountTriggerHelper.updateAnnouncement(convertSobjToAccount(ohc_oldMap),convertSobjToAccount(ohc_newMap));
           
        }
        else if (Trigger.isAfter && Trigger.isInsert) {
            BP_AccountTriggerHelper.chkForUnmerge((List<Account>)ohc_list);
           
        }
        else if (trigger.isAfter && trigger.isUpdate) {
            BP_AccountTriggerHelper.getAccountTerritory((List<Account>)ohc_list,convertSobjToAccount(ohc_oldMap),trigger.isInsert,trigger.isUpdate,trigger.isBefore,trigger.isAfter);
            BP_AccountTriggerHelper.updateOpportunityAccountQuota(convertSobjToAccount(ohc_oldMap),convertSobjToAccount(ohc_newMap));
            if (System.Label.BP_Account_Trigger_UKI_Check.toUpperCase()=='TRUE') {
                System.debug('Inside after account update ');
                BP_AccountTriggerHelper.assignTerritoryOnOpptunity(convertSobjToAccount(ohc_newMap),convertSobjToAccount(ohc_oldMap));
            }
            
        }
    }
        
    public void beforeInsertACG() {
        List<Account> newAccounts = (List<Account>) acg_list;
        Map<ID,Account> accMap = new Map<ID,Account>();
        if(!Test.isRunningTest()) {
            if(UserInfo.getUserId() != null){
                if(UserInfo.getName() != 'Automated Process') {
                    B2C_AccountTriggerService.accountDuplicateCheckNew(newAccounts);
                }
            }
        }
              
        //R4 Address validation for Accounts (US152428: Street name and House Number )
        B2C_AccountAddressValidator.validateaddress();
        
        //If check added by PIL Team: US:1000856 PIL :: CPU time limit exception in RMS/Infotip integration with Salesforce
        if (B2C_WorkOrderClass.bypassTriggerMethod==false) {
            //US-666011 Restrictions on First and Last Name
            B2C_AccountTriggerService.accountNameFormatted(newAccounts);
            B2C_AccountTriggerService.encryptData(newAccounts);
            B2C_AccountTriggerService.decryptData(newAccounts);
            /* Block to populate FLP/FLH/FLE ends here */
            	//Hrishikesh Upadhye:21-Nov-2025:Commented this code: START
             	//B2C_multiselectValidationCheckService.validateAccountMultiSelectPickLists(newAccounts);
             	//Hrishikesh Upadhye:21-Nov-2025:Commented this code: END
            //US686406
            //B2C_AccountTriggerService.phoneDuplicateCheckForAccount(newAccounts);
            if (XC_TriggerHandlerFrameWork.ACGPortalUserType()) {
                //B2B2C_Utility.Accountduplicatecheck(newAccounts);
            }
            if (!Test.isRunningTest()) {
                B2C_TriggerHelper.CaseFieldUpdatesExecuted();
            }
        } 
    }
    
    public void afterInsertACG() {
        List<Account> newAccounts = (List<Account>) acg_list;
        //If check added by PIL Team: US:1000856 PIL :: CPU time limit exception in RMS/Infotip integration with Salesforce
        if (B2C_WorkOrderClass.bypassTriggerMethod==false) {
            //When new level of program hierarchy introduced, should be shared with upper hierarchy
            B2B2C_UserSharingController.shareProgramWithUpperHierarchy(newAccounts);
            if (!Test.isRunningTest()) {
                B2C_TriggerHelper.CaseFieldUpdatesExecuted();
            }
        }
    }
    
    public void beforeUpdateACG() {
        Map<Id, Account> oldAccountsMap = convertSobjToAccount(acg_oldMap);
        Map<Id, Account> newAccountsMap = convertSobjToAccount(acg_newMap);
        List<Account> oldAccounts = convertSobjToAccount(acg_newMap).values();
        boolean encryptfirst=False;       
        //B2C_AccountDAO.populateAccountKeys(oldAccounts,oldAccountsMap,trigger.isInsert);
        if(recursiveUpdateFlag1 == false) {B2C_AccountAddressValidator.validateaddress();  
                                           recursiveUpdateFlag1 = true;
                                         system.debug('recursiveUpdateFlag'+recursiveUpdateFlag);}     
        //If check added by PIL Team: US:1000856 PIL :: CPU time limit exception in RMS/Infotip integration with Salesforce
        if (B2C_WorkOrderClass.bypassTriggerMethod==false) {
            //US-686407
            if (!Test.isRunningTest()) {
                B2C_AccountTriggerService.DOBMandatory(oldAccounts);
            }
            B2C_AccountTriggerService.accountNameFormatted(oldAccounts);
            /* Block to populate FLP/FLH/FLE ends here */
            //Hrishikesh Upadhye:21-Nov-2025:Commented this code: START
            //B2C_multiselectValidationCheckService.validateAccountMultiSelectPickLists(oldAccounts); 
            ////Hrishikesh Upadhye:21-Nov-2025:Commented this code: End
            if (!(Validate_HM_Profiles__c.getInstance().isHomeMonitoring__c)) {
                if (!B2C_TriggerHelper.isCaseFieldUpdatesExecuted()) {
                    List<Account> modifiedPersonAccountList = new List<Account>();
                    List<Account> oldPersonAccountList = new List<Account>();
                    for(Account acc : oldAccounts) {                   
                        Account updateAccount = oldAccountsMap.get(acc.Id);   
                        if (updateAccount.RecordTypeId == Label.HM_Person_Account_Record_Type) {                  
                            modifiedPersonAccountList.add(acc);
                            oldPersonAccountList.add(updateAccount);
                        }  
                    }
                    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
                    /*
                    if ((modifiedPersonAccountList != Null && !modifiedPersonAccountList.isEmpty()) && 
                        (oldPersonAccountList != Null && !oldPersonAccountList.isEmpty())) {
                            B2C_CaseOnPersonAccountUpdateService.checkforUpdatedFields(newAccountsMap,oldAccountsMap);
                        }
					*/
                    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
                }  
            }
            
            for (Account acc:oldAccounts) {
                if (acc.personbirthdate != oldAccountsMap.get(acc.id).personbirthdate ||
                    acc.Allergies__pc!= oldAccountsMap.get(acc.id).Allergies__pc||
                    acc.Medical_Conditions_A_L__pc!= oldAccountsMap.get(acc.id).Medical_Conditions_A_L__pc||
                    acc.Medical_Conditions_M_Z__pc!= oldAccountsMap.get(acc.id).Medical_Conditions_M_Z__pc) {
                    encryptfirst = true;
                }
             
            }
            if(newAccountsMap.keyset().size() == 1){
                Account acc = newAccountsMap.values()[0];
                if(!Test.isRunningTest()){
                    if(UserInfo.getUserId() != null) {
                        if(UserInfo.getName() != 'Automated Process' && recursiveUpdateFlag == false) {//Ashish Singh: 11-04-2024: Boolean flag added to bypass recursive validation
                            if((acc.PersonMobilePhone != oldAccountsMap.get(acc.id).PersonMobilePhone && acc.PersonMobilePhone != null) || (acc.PersonOtherPhone != oldAccountsMap.get(acc.id).PersonOtherPhone && acc.PersonOtherPhone != null) || (acc.PersonEmail != oldAccountsMap.get(acc.id).PersonEmail && acc.PersonEmail !=null) || (acc.PersonHomePhone != oldAccountsMap.get(acc.id).PersonHomePhone && acc.FirstName != '' && acc.LastName != '')) {
                                B2C_AccountTriggerService.accountDuplicateCheckNew(newAccountsMap.values());        
                            }
                        }
                    }
                }
            }
            if (encryptfirst == true) {
                B2C_AccountTriggerService.encryptData(oldAccounts);
                B2C_AccountTriggerService.decryptData(oldAccounts);
            } 
            else {
                B2C_AccountTriggerService.decryptData(oldAccounts);
            }
            if (!Test.isRunningTest()){
                B2C_TriggerHelper.CaseFieldUpdatesExecuted();
            }
        }   
        recursiveUpdateFlag = true; //Ashish Singh: 11-04-2024: Boolean flag added to bypass recursive validation
    }
    
    public void afterUpdateACG() {
        Map<Id, Account> oldAccountsMap = convertSobjToAccount(acg_oldMap);
        Map<Id, Account> newAccountsMap = convertSobjToAccount(acg_newMap);
        List<Account> oldAccounts = (List<Account>)convertSobjToAccount(acg_newMap).values();
        B2C_AccountAddressValidator.dynamicFieldsForRMA(oldAccounts, newAccountsMap, oldAccountsMap);
        System.Limits.getCpuTime();
        //If check added by PIL Team: US:1000856 PIL :: CPU time limit exception in RMS/Infotip integration with Salesforce
        if (B2C_WorkOrderClass.bypassTriggerMethod==false) {
            B2C_AccountAddressValidator.populatePhoneInfoOnSCs(oldAccounts, oldAccountsMap);
            Set<ID> accountIDs = new Set<ID>();
            for (Account a : oldAccounts) {
                if ((oldAccountsMap.get( a.Id ).BillingCity != a.BillingCity) || (oldAccountsMap.get( a.Id ).BillingCountry!= a.BillingCountry) || (oldAccountsMap.get( a.Id ).BillingState!= a.BillingState) || (oldAccountsMap.get( a.Id ).BillingStreet != a.BillingStreet )|| (oldAccountsMap.get( a.Id ).BillingPostalCode != a.BillingPostalCode))
                    accountIDs.add(a.Id);
            }
            if (accountIDs.size() > 0)
                //Hrishikesh Upadhye:21-Nov-2025:Commented this code: START
                //B2C_AccountTriggerService.copyAddress2ServiceRole(accountIDs);
                ////Hrishikesh Upadhye:21-Nov-2025:Commented this code: END
            if (!Test.isRunningTest()) {
                B2C_TriggerHelper.CaseFieldUpdatesExecuted();
            } 
        }
    }
    
    public map<id,account> convertSobjToAccount(map<id,sObject> tempMap) {
        map<id,account> temp2Map = new map<id,account>();
        for (id tempID :tempMap.keySet()) {
            temp2Map.put(tempId,(account)tempMap.get(tempID));
        }
        return temp2Map;
    }
    
    public void ptpOperations() {
        Boolean isUpdate = false;
        if (trigger.isInsert) {
            B2C_UtilityClass.isInsert = 1;
            if (trigger.isBefore) {
                //Generic Methods added below
                List<Account> newAccounts = (List<Account>) ptp_list;
                Map<ID,Account> accMap = new Map<ID,Account>();
                B2C_AccountDAO.populateAccountKeys(newAccounts,accMap,trigger.isInsert);
                B2C_AccountTriggerService.accountDuplicateCheck(newAccounts);
                B2C_AccountAddressValidator.validateaddress();
                if (!Test.isRunningTest()) {
                    B2C_TriggerHelper.CaseFieldUpdatesExecuted();
                }
                //Generic methods end
            }
            else if (Trigger.isAfter) {
                //Generic Methods Added below
                if (!Test.isRunningTest()) {
                    B2C_TriggerHelper.CaseFieldUpdatesExecuted();
                }
                //Generic methods end 
            }
        }
        else if (trigger.isUpdate) {
            if (trigger.isBefore) {
                if (!isUpdate && B2C_UtilityClass.isInsert !=1) {
                    integer i = 0;
                    String profileNames= Label.B2C_PTP_EnforceAccountUpdateTriggerProfileNames;
                    list<String> profileNamesList =profileNames.split(',');
                    Id profileId=userinfo.getProfileId();
                    List<Profile> prfList= [Select Id,Name from Profile where Id=:profileId LIMIT 1];
                    String profileName;
                    if (prflist!=null && prflist.size() > 0)
                        profileName=prfList[0].Name;
                    for (String prof : profileNamesList) {
                        if(prof == profileName) {
                            i++;
                        }
                    }
                    if (i > 0) {
                        B2C_PTP_AccountTriggerHelper.checkDuplicateAccount(trigger.new);
                    }
                    isUpdate=true;
                }
                //Generic Methods added below
                List<Account> oldAccounts = convertSobjToAccount(ptp_newMap).values();
                Map<Id, Account> oldAccountsMap = convertSobjToAccount(ptp_oldMap);
                B2C_AccountDAO.populateAccountKeys(oldAccounts,oldAccountsMap,trigger.isInsert);
                B2C_AccountAddressValidator.validateaddress();
                if (!Test.isRunningTest()) {
                    B2C_TriggerHelper.CaseFieldUpdatesExecuted();
                }  
                //Generic methods end
            }
            else if(Trigger.isAfter) {
                B2C_PTP_AccountUtility.blacklistPTR_On_AccountBlacklist(trigger.new); 
                //Generic Methods Added Below
                Map<Id, Account> oldAccountsMap = convertSobjToAccount(ptp_oldMap);
                Map<Id, Account> newAccountsMap = convertSobjToAccount(ptp_newMap);
                List<Account> oldAccounts = (List<Account>)convertSobjToAccount(ptp_newMap).values();
                B2C_AccountAddressValidator.dynamicFieldsForRMA(oldAccounts, newAccountsMap, oldAccountsMap);
                if (!Test.isRunningTest()) {
                    B2C_TriggerHelper.CaseFieldUpdatesExecuted();
                }  
                //Generic methods end
            }  
        }
    }
    
    public void beforeupateAccountUpdateCheck() {    // Added By Naresh for user story 2195862
        List<Account> newAccounts = (List<Account>) ohc_list;
        BP_AccountTerrritoryValidationHandler.validateAccountUpdate(newAccounts);  
    }
}