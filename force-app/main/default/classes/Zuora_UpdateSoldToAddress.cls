/**
@Classname :       Zuora_UpdateSoldToAddress
@Description :     US430234:This class is written to update Billing Account Contact Information of SoldTo Fields at Zuora End.
@Author:           Prasad Suravkar

**/

public class Zuora_UpdateSoldToAddress{
@future (callout=true)
public static void updateSoldTo(String zSoldAddress1, String zSoldtoId,String zSoldAddress2,String zSoldCity,String zSoldState,String zSoldPostal,String zSoldCountry,String zSoldWPhone,String zSoldFax) {
List<Zuora__CustomerAccount__c> Accounts2 = new List<Zuora__CustomerAccount__c>();
 String fName;
 String lName;
  List < Zuora__CustomerAccount__c > Accounts  = new List < Zuora__CustomerAccount__c > ();
    for (Zuora__CustomerAccount__c contact: [Select Zuora__SoldToId__c,Zuora__SoldToName__c,Zuora__SoldToAddress1__c,Zuora__SoldToAddress2__c,Zuora__SoldToCity__c,Zuora__SoldToState__c,Zuora__SoldToPostalCode__c,Zuora__SoldToCountry__c,Zuora__SoldToWorkPhone__c,Zuora__SoldToFax__c from Zuora__CustomerAccount__c where Zuora__SoldToId__c =:zSoldtoId AND Zuora__SoldToAddress1__c =:zSoldAddress1 AND Zuora__SoldToAddress2__c =:zSoldAddress2 AND Zuora__SoldToCity__c =:zSoldCity AND Zuora__SoldToState__c =:zSoldState AND Zuora__SoldToPostalCode__c =:zSoldPostal AND Zuora__SoldToCountry__c =:zSoldCountry AND Zuora__SoldToWorkPhone__c =:zSoldWPhone AND Zuora__SoldToFax__c =:zSoldFax ]) {
      system.debug('Contact assign Before');
      fName= (contact.Zuora__SoldToName__c).SubStringBefore(' ');
      lName = (contact.Zuora__SoldToName__c).SubStringAfter(' ');
      system.debug('Contact assign After');
try {
    Zuora.zApi zapiInstance = new Zuora.zApi();
    system.debug('Initiated');
    zApiInstance.setEndpoint(System.label.Zuora_Endpoint_Url);
    if(!Test.isRunningTest())
   {
    zApiInstance.zlogin(System.label.Zuora_Username,System.label.Zuora_Password);}
    system.debug('Logged IN');
    Zuora.zObject con = new Zuora.zObject('Contact');
   con.setValue('Id',contact.Zuora__SoldToId__c );
   con.setValue('FirstName',fName);
   con.setValue('LastName',lName);
   con.setValue('Address1',contact.Zuora__SoldToAddress1__c);
   con.setValue('Address2',contact.Zuora__SoldToAddress2__c);
   con.setValue('City',contact.Zuora__SoldToCity__c);
   con.setValue('State',contact.Zuora__SoldToState__c);
   con.setValue('PostalCode',contact.Zuora__SoldToPostalCode__c);
   con.setValue('Country',contact.Zuora__SoldToCountry__c);
   con.setValue('WorkPhone',contact.Zuora__SoldToWorkPhone__c);
   con.setValue('Fax',contact.Zuora__SoldToFax__c); 
   system.debug('Set Address');
   
   List<Zuora.zObject> objs = new List<Zuora.zObject> {con};
   List<Zuora.zApi.SaveResult> results = zApiInstance.zupdate(objs);
 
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
                    
            } catch (Exception e) 
            {
              B2C_ErrorLoggerClass.ErrorLog log = new B2C_ErrorLoggerClass.ErrorLog();
              log.errorDescription = 'Error on zuora Exception '+e.getMessage() ;
              log.messageBody  = e.getCause()+' - Line Number : '+e.getLineNumber()+' - Stack Trace '+e.getStackTraceString();
         }
         }
}
}