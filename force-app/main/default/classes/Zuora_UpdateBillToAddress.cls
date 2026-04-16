/**
@Classname :       Zuora_UpdateBillToAddress
@Description :     US430234:This class is written to update Billing Account Contact Information of BillTo Fields at Zuora End.
@Author:           Prasad Suravkar

**/

public class Zuora_UpdateBillToAddress 
{
    @future (callout=true)
public static void updateBillTo(String zBillAddress1, String zBilltoId,String zBillAddress2,String zBillCity,String zBillState,String zBillPostal,String zBillCountry,String zBillWPhone,String zBillFax) 
{ List<Zuora__CustomerAccount__c> Accounts2 = new List<Zuora__CustomerAccount__c>();
         String fName;
         String lName;
          List < Zuora__CustomerAccount__c > Accounts  = new List < Zuora__CustomerAccount__c > ();
    for (Zuora__CustomerAccount__c contact: [Select Zuora__BillToId__c,Zuora__BillToName__c,Zuora__BillToAddress1__c,Zuora__BillToAddress2__c,Zuora__BillToCity__c,Zuora__BillToState__c,Zuora__BillToPostalCode__c,Zuora__BillToCountry__c,Zuora__BillToWorkPhone__c,Zuora__BillToFax__c from Zuora__CustomerAccount__c where Zuora__BillToId__c =:zBilltoId AND Zuora__BillToAddress1__c =: zBillAddress1 AND Zuora__BillToAddress2__c =:zBillAddress2 AND Zuora__BillToCity__c =:zBillCity AND Zuora__BillToState__c =:zBillState AND Zuora__BillToPostalCode__c =:zBillPostal AND Zuora__BillToCountry__c =:zBillCountry AND Zuora__BillToWorkPhone__c =:zBillWPhone AND Zuora__BillToFax__c =:zBillFax ]) 
    {
                  fName= (contact.Zuora__BillToName__c).SubStringBefore(' ');
                  lName = (contact.Zuora__BillToName__c).SubStringAfter(' ');
            try {
                    Zuora.zApi zapiInstance = new Zuora.zApi();
                    zApiInstance.setEndpoint(System.label.Zuora_Endpoint_Url);
                    if(!Test.isRunningTest())
                    {
                   zApiInstance.zlogin(System.label.Zuora_Username,System.label.Zuora_Password);   }
                   Zuora.zObject con = new Zuora.zObject('Contact');
                   con.setValue('Id',contact.Zuora__BillToId__c ); //an existing account
                   con.setValue('FirstName',fName);
                   con.setValue('LastName',lName);
                   con.setValue('Address1',contact.Zuora__BillToAddress1__c);
                   con.setValue('Address2',contact.Zuora__BillToAddress2__c);
                   con.setValue('City',contact.Zuora__BillToCity__c);
                   con.setValue('State',contact.Zuora__BillToState__c);
                   con.setValue('PostalCode',contact.Zuora__BillToPostalCode__c);
                   con.setValue('Country',contact.Zuora__BillToCountry__c);
                   con.setValue('WorkPhone',contact.Zuora__BillToWorkPhone__c);
                   con.setValue('Fax',contact.Zuora__BillToFax__c);
                   List<Zuora.zObject> objs = new List<Zuora.zObject> {con};
                   List<Zuora.zApi.SaveResult> results = zApiInstance.zupdate(objs);
					system.debug(loggingLevel.Error,'-----results----'+results);
                       for (Zuora.zApi.SaveResult result : results) 
                       {
                          if (result.Success)
                          {String updatedId = result.Id;
                          } else
                          {
                             Zuora.zObject[] errors = result.errors;
                             for (Zuora.zObject error : errors) 
                             {
                                String errorCode = (String)error.getValue('Code');
                                String message = (String)error.getValue('Message');
                             }
                          }
                       }
            }catch(Exception e){
              B2C_ErrorLoggerClass.ErrorLog log = new B2C_ErrorLoggerClass.ErrorLog();
              log.errorDescription =  'Error on zuora Exception '+e.getMessage() ;
              log.messageBody  = e.getCause()+' - Line Number : '+e.getLineNumber()+' - Stack Trace '+e.getStackTraceString();
         }
         }
}
}