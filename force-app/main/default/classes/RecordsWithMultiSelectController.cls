/**
@Classname :       RecordsWithMultiSelectController 
@Author:           Rohit Saraogi
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
-     08/02/2022  Rohit Saraogi        Controller for MultiSelectRecords Aura Component 
**/
public class RecordsWithMultiSelectController {
    
    //Method to automate the task defined for the clicked button 
    @AuraEnabled
    public static boolean emailObjectRecords(List <Id> recordIds , Boolean isEmailAll){
        System.debug('recordIds'+recordIds);
        System.debug('isEmailAll'+isEmailAll);
        
        List<Consumer__c> sendConsumerList = new List<Consumer__c>();
        try{
          //   Loop over Records where id in recordIds [which is pass from client side controller] 
            If (isEmailAll){
            	for(Consumer__c ConsumerList : [SELECT Id FROM Consumer__c WHERE Mail_Sent__c = false Order by CreatedDate desc LIMIT 500]){
                sendConsumerList.add(ConsumerList);
           }}Else{
              	for(Consumer__c ConsumerList : [SELECT Id FROM Consumer__c WHERE Id =:recordIds]){
                sendConsumerList.add(ConsumerList);  
            }  
            }
            update sendConsumerList;
        }catch(Exception e){
            System.debug('>>> ERROR ='+ e.getLineNumber() + e.getMessage());
        }
        
    list<Id>  ConsumeridList = new List<Id>();
         for(Consumer__c sc:sendConsumerList)
        {
            ConsumeridList.add(sc.id);
        }
	List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
	List<Consumer__c> scenariofetchedList = [select id,Scenario__c,Email_ID__c,Email_Template_ID__c,Mail_Sent__c,Mail_Sent_Timestamp__c   from Consumer__c where ID IN :ConsumeridList];
    List<Consumer__c> UpdateList = New List<Consumer__c>();
    OrgWideEmailAddress owea = new OrgWideEmailAddress();
    owea = [select id from OrgWideEmailAddress where DisplayName =: Label.No_Reply_Display_Name]; //Custom label added 
       
        for(Consumer__c con:scenariofetchedList)
        {
            String ScenarioName = con.Scenario__c;
            system.debug('ScenarioName' +ScenarioName);
            String SenderEmail = con.Email_ID__c;
            system.debug('SenderEmail' +SenderEmail);
            String emailTemplateid = con.Email_Template_ID__c ;
            system.debug('emailTemplateid' +emailTemplateid);
            con.Mail_Sent__c = true;
            con.Mail_Sent_Timestamp__c = System.now();
            
            If (emailTemplateid != Null)  {            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setOrgWideEmailAddressId(owea.Id);
            mail.setTargetObjectId(Label.ContactId);
            mail.toAddresses = new String[] {SenderEmail};
            mail.setTemplateID(emailTemplateid);
            mail.setSaveAsActivity(false);
            mail.setTreatTargetObjectAsRecipient(false);
            mail.setTreatBodiesAsTemplate(false);
            mail.setWhatId(con.ID);
            
            mails.add(mail);   
            UpdateList.add(con);
            }}
        
        update UpdateList;//Updates the record
        
        
        try{
	   		List<Messaging.SendEmailResult> results = Messaging.sendEmail(mails,false);//Sends Email
            System.debug('results'+results);
			 return true;            
       }
            catch(Exception e){
            System.debug('error+'+e.getmessage());
                return false;
            }
    }  
    //Method to automate the task defined for the clicked button 
    @AuraEnabled
    public static String deleteObjectRecords(List <Id> recordIds ,Boolean isDeleteAll){
        try{
            // Loop over Records where id in recordIds [which is pass from client side controller] 
            List<Consumer__c> updateConsumerListToDelete = new List<Consumer__c>();
            if(isDeleteAll) {
                List<Consumer__c> consumerToDelete = [SELECT Id FROM Consumer__c WHERE Mail_Sent__c = false];
                Delete consumerToDelete;
                return 'successful';
            }Else{
               for(Consumer__c consumerToDeleteselected : [SELECT Id FROM Consumer__c WHERE Id =:recordIds]){
                   updateConsumerListToDelete.add(consumerToDeleteselected);
               }
                update updateConsumerListToDelete;
                Delete updateConsumerListToDelete;
                return 'successful';  
               }
        } catch(Exception e) {
            System.debug('>>> ERROR ='+ e.getLineNumber() + e.getMessage());
        }
        return 'failed';
    }
    //Method to fetch the list of records
    @AuraEnabled public static lightningTableWraper getsObjectRecords(String ObjectName,String fieldstoget, Integer recLimit, Integer pageNumber){     
        Integer rl = recLimit;
        Integer pn = pageNumber -1;
        List<String> lstfieldstoget = fieldstoget.split(',');
        List<lightningTableColumnWrapper> lstTableColumn = new list<lightningTableColumnWrapper> ();
        
        DescribeSObjectResult objResult = Schema.getGlobalDescribe().get(ObjectName).getDescribe();
        
        for(String field : lstfieldstoget){
            lightningTableColumnWrapper colWrapper = new lightningTableColumnWrapper();
            DescribeFieldResult fieldResult = objResult.fields.getMap().get(field).getDescribe();
            colWrapper.label = fieldResult.getLabel();
            colWrapper.fieldName = fieldResult.getName();
            colWrapper.type = String.valueof(fieldResult.getType()).toLowerCase();
            colWrapper.sortable = true;
            lstTableColumn.add(colWrapper);
        }
        Id loggedUser = UserInfo.getUserId();
        String queryString = 'SELECT ' +String.escapeSingleQuotes(String.join(lstfieldstoget,',')) +
            ' FROM ' +String.escapeSingleQuotes(ObjectName) + ' WHERE Mail_Sent__c = FALSE Order by CreatedDate desc LIMIT ' +rl + ' OFFSET ' +(rl*pn);
         String queryString1 = 'SELECT COUNT() '+' FROM ' +String.escapeSingleQuotes(ObjectName) + ' WHERE Mail_Sent__c = FALSE ';
         String queryString2 = 'SELECT COUNT() '+' FROM ' +String.escapeSingleQuotes(ObjectName) + ' WHERE Mail_Sent_Timestamp__c = Today ';
        //Use code below to put a where condition in the records filter
        //+ ' WHERE *your field api*= ' + *your condition*;
        System.debug('queryString'+queryString);
        LightningTableWraper ltngTableWrapper = new LightningTableWraper();
        ltngTableWrapper.tableRecord = database.query(queryString);
        ltngTableWrapper.tableRecord1 = database.countQuery(queryString1);
        ltngTableWrapper.tableRecordsentcount = database.countQuery(queryString2);
        ltngTableWrapper.tableColumn = lstTableColumn;
        System.debug('queryString1'+queryString1);
        
        return ltngTableWrapper;
        
    }
 
    public class lightningTableColumnWrapper {
        @AuraEnabled
        public string label {get;set;}
        @AuraEnabled
        public String fieldName {get;set;}
        @AuraEnabled
        public string type {get;set;}
        @AuraEnabled
        public boolean sortable {get;set;}
    }
    
    public class lightningTableWraper{
        @AuraEnabled
        public List<sObject> tableRecord {get;Set;}
        @AuraEnabled
        public Integer tableRecord1 {get;Set;}
        @AuraEnabled
        public Integer tableRecordsentcount {get;Set;}
        @AuraEnabled
        public List<lightningTableColumnWrapper> tableColumn {get;set;}
    }
}