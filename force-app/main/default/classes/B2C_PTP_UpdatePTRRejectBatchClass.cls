/*  Name: B2C_PTP_UpdatePTRRejectBatchClass
    Description: Reject all the PTR when country admin click reject remaining button on PTRoverview VF page.
    US: US304769
    Author: Rahul Sharma
    */
global class B2C_PTP_UpdatePTRRejectBatchClass implements Schedulable,Database.Batchable<sObject> 
{
    global final String query;
    global final String testalias = apexpages.currentpage().getparameters().get('id');
    String draft = Label.B2C_PTP_RecordsPaginationStatusDraft;
    global final Integer draftCount;
    global final Boolean isVoucherRejectEnbld;
    global B2C_PTP_UpdatePTRRejectBatchClass(String qry, Integer noOfRecordsDraft,Boolean isVoucherRejectEnabled)
    {
    query = qry;
    draftCount = noOfRecordsDraft;
    isVoucherRejectEnbld = isVoucherRejectEnabled;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        return Database.getQueryLocator(query);

    }
    
    //Batch Scheduler Execute Method
    global void execute(SchedulableContext SC)
    {
     
    }
    //Execute method 
    global void execute(Database.BatchableContext BC, List<Product_Test_Registration__c> scope) 
    {
    system.debug('Inside execute-->'+scope);
     List<Product_Test_Registration__c> ptrsToRejectUpdate = new List<Product_Test_Registration__c>();
     List<PTP_Voucher__c> vouchrs = new List<PTP_Voucher__c>();
      List<PTP_Voucher__c> vouchrsList = new List<PTP_Voucher__c>();
     //List<String> toaddress= new list<String>();
     Integer i = 0;
     if(isVoucherRejectEnbld == true)
         //1263822
         vouchrs = [Select id,Voucher_Used__c,Voucher_For__c,PTP_Voucher_Code__c,Voucher_Used_In_PTR__c from PTP_Voucher__c where  Voucher_Used_In_PTR__c =: false And Product_Test__c =: testalias And Voucher_For__c ='Rejected'];   
     if(scope.size()>0 && !scope.IsEmpty())
     {
    
      System.debug('vouchrs'+vouchrs);
       for(Product_Test_Registration__c ptr : scope){ 
         
          if(vouchrs.size()>i && isVoucherRejectEnbld == true){                    
                   ptr.PTP_Voucher_Code__c = vouchrs[i].PTP_Voucher_Code__c;
                   ptr.Voucher_Assigned__c = true;
                   ptr.Status__c = 'Rejected';
                   vouchrs[i].Voucher_Used_In_PTR__c = true;
                   vouchrsList.add(vouchrs[i]);  
                   i = i+1;
                   System.debug('vouchrsList'+vouchrsList);
                   ptrsToRejectUpdate.add(ptr);
                  
          }else{
               ptr.Status__c = 'Rejected';
               ptrsToRejectUpdate.add(ptr);
          }
           
              } 
       system.debug('before update'+ptrsToRejectUpdate);
       update ptrsToRejectUpdate; 
       if(isVoucherRejectEnbld == true)
       {
       try{
         update vouchrsList;
         }
         Catch(Exception e){System.debug('An error occurs'+ e.getMessage());}
         }
      }
    
    }   
    //Finish method  
    global void finish(Database.BatchableContext BC) 
    {
        System.debug('draftCount'+draftCount);        
        AsyncApexJob a = [Select Id, Status,ExtendedStatus, JobItemsProcessed,TotalJobItems, CreatedBy.Email, CreatedBy.Name from AsyncApexJob where Id =:BC.getJobId()];
        OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address LIKE '%producttester%'];
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] {a.CreatedBy.Email};
        mail.setToAddresses(toAddresses);
        mail.setOrgWideEmailAddressId(owea.get(0).Id);
        mail.setSubject('Rejection of New Registrations ' + a.Status);
        mail.setPlainTextBody('Hi ' + a.CreatedBy.Name+',' + '\n\nRejection of ' + draftCount + ' product test registrations is completed.' + '\n\nSalesforce Admin.');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
    
 }