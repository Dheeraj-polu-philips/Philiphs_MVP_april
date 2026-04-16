/**
@Classname :       B2C_Email2CaseService
@Description :     This class is written to handle inbound cases from emal(Email-to-case).
@Author:           Anurag Singh
@Last Modified:    05/29/2014
**/

/** Modification Log ===================================================================================================
Date                       Author                           Modification description 
04 July 2019        Rahul Gupta			 US-295738 - SR Number Issue/Adding Null check
**/
public with sharing class B2C_Email2CaseService {
    
    /**
@Description: Creates a map of Case to Tasks on Cases being updated to close.
@Param :      List of Cases being updated(Trigger.new).
@Return:      Void.
**/
    
    public static void Email2CaseHandler(List<Case> newTriggerList) {   
        Account personAccount = new Account();
        Contact contactRecord = new Contact();
        set<string> caseEmailId = new set<string>(); 
        Map<String,Account> emailAccountMap = new Map<String,Account>();
        Map<Id,Contact> accountContactMap = new Map<Id,Contact>();
        Map<string,Account> caseAccountMap = new Map<string,Account>();
        Map<string,Id> newcontactMap = new Map<string,Id>();
        //SOQL Optimization : commenting this line because it's not used anywhere
        //RecordType accountRecordtype=B2C_AccountDAO.getPersonaccountRecordtype();
        List<Account>accountsToInsertLst=new list<Account>();
        list<Account>personAccountLst;
        list<Contact>personContactLst;
        list<Contact>newPersonContactLst;
        B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation;
        
        
        for(Case newCase:newTriggerList) {
            //US-295738 - SR Number Issue/Adding Null check
            if(newCase.SuppliedEmail != null && newCase.SuppliedEmail != '')
                caseEmailId.add(newCase.SuppliedEmail);
            
        }
        if(caseEmailId.size()>0) {
            personAccountLst=B2C_AccountDAO.getpersonAccountLst(caseEmailId);
            if(personAccountLst.size()>0) {
                personContactLst=B2C_ContactDAO.getpersonContactLst(personAccountLst);
                for(account existingAccount :personAccountLst) {
                    emailAccountMap.put(existingAccount.PersonEmail,existingAccount);      
                }
                if(personContactLst.size()>0) {
                    for(Contact existingContact :personContactLst) {
                        accountContactMap.put(existingContact.AccountId,existingContact);      
                    }
                }
            }
        } 
        for(case newCase:newTriggerList) {
            if(newCase.SuppliedEmail!=null) {
                if(emailAccountMap.containsKey(newCase.SuppliedEmail)) {
                    personAccount = emailAccountMap.get(newCase.SuppliedEmail);
                    contactRecord =accountContactMap.get(emailAccountMap.get(newCase.SuppliedEmail).Id); 
                    newCase.AccountId=emailAccountMap.get(newCase.SuppliedEmail).Id;            
                    newCase.ContactId= ContactRecord.Id;
                    newCase.status = 'New';
                    newCase.Origin = 'Email';     
                }
                else {
                    personAccount = new Account();
                    if(newCase.SuppliedName!= null && newCase.SuppliedName!='') {
                        personAccount.lastName=newCase.SuppliedName;                 
                    }else {
                        personAccount.lastName=newCase.SuppliedEmail;
                    }
                    personAccount.PersonEmail= newCase.SuppliedEmail;
                    accountsToInsertLst.add(personAccount);
                    caseAccountMap.put(newCase.SuppliedEmail,personAccount);
                    newCase.status = 'New';
                    newCase.Origin = 'Email';              
                }
            }       
        }
        //Saheli Pal - trigger optimization (added accountsToInsertLst null check)
        if(!accountsToInsertLst.isEmpty()) {
            accountsToInsertLst=B2C_AccountDAO.insertPersonAccountLst(WorkOrderInformation, accountsToInsertLst);
            newPersonContactLst=B2C_ContactDAO.getpersonContactLst(accountsToInsertLst);
            if(!newPersonContactLst.Isempty() && newPersonContactLst!= null ) {
                for(Contact con:newPersonContactLst) {
                    newcontactMap.put(con.email,con.Id); 
                }
            } 
        }
        for(case newCase:newTriggerList) { 
            if(caseAccountMap.containsKey(newCase.SuppliedEmail)) {
                newCase.AccountId=caseAccountMap.get(newCase.SuppliedEmail).Id;
                newCase.ContactId=newcontactMap.get(newCase.SuppliedEmail);
            }
        }
    }
}