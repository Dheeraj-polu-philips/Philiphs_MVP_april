/**
@Classname :      B2C_WatchDogUpdater 
@Description :     This class is written to update the account record in every 15 minutes for the set account.
@Author:                Riddhi Basnal
@Last Modified:    04/01/2016
**/
public inherited sharing class B2C_WatchDogUpdater Implements Schedulable {

    public void execute(SchedulableContext SC) {

        String accountId = Label.B2C_Account_ID;
        try {
            Account accRec = [SELECT Id FROM Account WHERE Id =: accountId];
            accRec.Middle_Name__c = String.valueOf(System.now());
            Update accRec;
        } catch (Exception e) {
            System.debug(e);
        }
    }
}