public class B2C_DisplayListofRecords {
      
    @AuraEnabled
     public static list<case> getRecord(String recordId){
        
        list<messagingsession> ms = [select id,MessagingEndUserId,CaseId,Case_Status__c from messagingsession where id =:recordId limit 1];     
        if(!ms.isEmpty())
        {   
          List<case> cs =[Select id,Status,type,CaseNumber,B2C_Messaging_User__c,Createddate,Product__r.name,Asset.Name from case where B2C_Messaging_User__c=: ms[0].MessagingEndUserId and status!='Closed'];
          return cs;
        }
        return null ;
     }   
}