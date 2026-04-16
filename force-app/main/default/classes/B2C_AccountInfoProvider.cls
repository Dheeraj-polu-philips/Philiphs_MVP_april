global class B2C_AccountInfoProvider{

webService static Account getAccountIdIfo(String accountSFDCId) {
        try{Account acct = [SELECT Customer_ID__c,Legacy_Id__c,Legacy_Id_2__c ,Id FROM Account WHERE Id = :accountSFDCId];
        if(acct.Legacy_Id__c == null)
           acct.Legacy_Id__c = ''; 
        if(acct.Legacy_Id_2__c == null)
           acct.Legacy_Id_2__c = ''; 
        return acct;}
        catch (Exception e)
        {
            Account acct = new Account();
            acct.Legacy_Id__c = ''; 
            acct.Legacy_Id_2__c = ''; 
            acct.Id = accountSFDCId;
            return acct;
        }
    }
}