/*
    Author : Sameer Rath
    Project: Oral Health care
    Sprint: SP_2040, 7:30:1 OHC
    Description: Process account Segmentation based on the market. 
*
*
*
*/
global with sharing class BP_SegmentationBatchProcess implements Database.Batchable<sObject> , Database.Stateful {
    public string market;
    public boolean anyError;
    public string tierName;
    public integer accCounts;
    
    public BP_SegmentationBatchProcess(string flagM,string tierFlag){
        market = flagM;
        tierName = tierFlag;
        anyError = false;
        accCounts = 0;
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id FROM Account WHERE bp_is_OHC_Account__c = true and BP_Market__c = :market';
        if(tierName != 'all'){
            query += ' AND BP_Segmentation__c =:tierName';
        }
        else
            tierName = 'All'; 
        system.debug('Query--> '+query);
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<Account> accList) {
        accCounts += accList.size();
        system.debug('ProcessedAccounts:: '+accCounts);
        //Create new instance for the batch class 
        BP_SegmentationAnalysis batchProcess = new BP_SegmentationAnalysis(market);
        if(!batchProcess.calculateAccountSegemenation(accList,market)){
            anyError = true;
        }    
    }
    
    global void finish(Database.BatchableContext bc) {
        // execute any post-processing operations like sending email
        string content = 'Hi,<br/><br> For the current quarter, the segmentation process of '+market;
            content+=' market is completed.<br/> Number of accounts Processed : <b>'+string.valueOf(accCounts)+'</b><br/> Tier: '+tierName;
        if(anyError){
            content += '<br/> <br/>There was error happened for some of the accounts. Please contact with support team.';
        }
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        string recipients = system.label.BP_Segmentaiton_Recipient;
        set<String> toAddresses = new set<String>();
        user u = [SELECT Email FROM User WHERE Id= :UserInfo.getUserId()];
        toAddresses.add(u.email);
        if(recipients != ''){
           for(string ss: recipients.split(',')){
               toAddresses.add(ss.trim());
           }
        }
        list<string> emailAddresses = new list<string>();
        emailAddresses.addAll(toAddresses);
        mail.setToAddresses(emailAddresses);
        mail.setSenderDisplayName('no-reply@philips.com');
        mail.setSubject('Confirmation on segmentation process of '+ market+' market');
        mail.setHtmlBody(content);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
    }
}