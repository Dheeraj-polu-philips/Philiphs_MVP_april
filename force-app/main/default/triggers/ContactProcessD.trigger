/**  ContactProcessD - триггер для Contact / trigger for Contact
*    1. Отвечает за сообщение об ошибке / inform about Error
*    2. Отвечает за подтверждение сохранения / implements Commit after save for local base
*/
trigger ContactProcessD on Contact (after insert, after update, before insert, 
before update) {
    
    if(!BP_AccountTerrritoryValidation.getOHCUser(userinfo.getUserId())){ 
if (ObjectSettings__c.getValues('Contact') != null && ObjectSettings__c.getValues('Contact').Active__c == true){
    List<Contact> ContactList = Trigger.new;   
    // проверка на вставку/обновление контакта
    if(Trigger.isBefore && Trigger.isInsert ){   
      TriggerHelperD.CheckToken(ContactList, 'Contact', null);       
      TriggerHelperD.checkCommit(ContactList);
    }    
    
    // проверка на вставку/обновление контакта
    if(Trigger.isBefore &&  Trigger.isUpdate ){     
      TriggerHelperD.CheckToken(ContactList, 'Contact', Trigger.oldMap);       
      TriggerHelperD.checkCommit(ContactList);
    }           
          
    // Метод передает в DFG инфу по сохранению на вставку, отправляет commit
    if(Trigger.isAfter && Trigger.isInsert){ 
      TriggerHelperD.checkCommit2(ContactList, 'Contact', null);     
    }  

    if(Trigger.isAfter && Trigger.isUpdate){  
      TriggerHelperD.checkCommit2(ContactList, 'Contact', Trigger.oldMap);     
    } 
  } 
 } 
}