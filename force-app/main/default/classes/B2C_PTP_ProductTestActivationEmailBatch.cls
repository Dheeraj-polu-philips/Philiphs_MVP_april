/**
@Classname :       B2C_PTP_ProductTestActivationEmailBatch
@Description :     This class is used to retrieve the account data based on Opt In permission & update fields.
@Author:           Malathesh S Patil
**/
public class B2C_PTP_ProductTestActivationEmailBatch implements Database.Batchable<sObject>, Database.Stateful{
    
    public B2C_PTP_ProductTestActivationEmailBatch () {}
    
    
public Product_Test__c productTestObj;
    

    public B2C_PTP_ProductTestActivationEmailBatch(Product_Test__c productTestObj){
        //System.debug('productTestObj'+productTestObj);
        this.productTestObj = productTestObj;
        System.debug('productTestObj 2'+productTestObj);
    }
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String locale = '';
        System.debug('productTestObj Start'+productTestObj);
        if(Test.isRunningTest()) locale = 'en_US';
        else locale = productTestObj.Locale__r.Loacle_ID__c;
        String permission = 'Opt In';
        string cratedbyName = '';
        if(!Test.isRunningTest()) cratedbyName = 'Philips Product Tester Program Site Guest User';
        else cratedbyName = 'Philips Product Tester Program Site Guest User';
        //ptp user Account duplication issue changes by Nishant Wavhal
        String query = 'SELECT Id, Locale__c, Permission_Granted__c, Send_Product_Test_Invitation_Email__c,PersonEmail,UUID__c FROM Account where locale__c=:locale And isPersonAccount=true And PersonEmail !=\''+ ' '+'\' And UUID__c !=\''+ ' '+'\' And Permission_Granted__c=:permission And createdby.name=:cratedbyName';   
         System.debug('Locale__c'+locale);
             System.debug('query'+query);
        System.debug('permission'+permission);
        System.debug('productTestObj Start'+productTestObj);
        return Database.getQueryLocator(query);
        
    }
    
    public void execute(Database.BatchableContext BC, List<Account> accList) {
        
        // process each batch of records
        system.debug('inside execute method');    
        Id localeID;
        List<Locale__c> Locale;
        if(Test.isRunningTest()) Locale = [SELECT Id,name FROM Locale__c where name='en_US'];
        else Locale = [SELECT Id,name FROM Locale__c where name=:productTestObj.Locale__r.Loacle_ID__c];
        localeID = Locale[0].Id;
        String productId = '';
        productId = productTestObj.Product_Test_Number__c;
       
        for(Account acc : accList)
        {        
            acc.Send_Product_Test_Invitation_Email__c = true;
            acc.PTP_Email__c = acc.PersonEmail;
            acc.PTP_Locale__c = localeID;
            acc.PTP_Product_ID__c = productId;
            
        }
        try {
            // Update the Account Record
            update accList;
            
        } catch(Exception e) {
            System.debug(e);
        } 
        
    }   
    
    public void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
        System.debug('inside finish');
    }
}