/**  LeadProcessD - триггер для Lead / trigger for Lead
*    1. Отвечает за сообщение об ошибке / inform about Error
*    2. Отвечает за подтверждение сохранения / implements Commit after save for local base
*/
trigger LeadProcessD on Lead (after insert, after update, before insert, 
before update) {
   List<Lead> LeadList = Trigger.new;


  if (ObjectSettings__c.getValues('Lead') != null && ObjectSettings__c.getValues('Lead').Active__c == true){    
    // проверка на вставку/обновление Lead
    if(Trigger.isBefore && Trigger.isInsert ){         
      TriggerHelperD.checkToken(LeadList, 'Lead', null);       
      TriggerHelperD.checkCommit(LeadList);
    }    
    
    if(Trigger.isBefore &&  Trigger.isUpdate ){         
      TriggerHelperD.checkToken(LeadList, 'Lead', Trigger.oldMap);       
      TriggerHelperD.checkCommit(LeadList);
    }       
          
    // Метод передает в DFG инфу по сохранению на вставку, отправляет commit
     if(Trigger.isAfter && Trigger.isInsert){   
      TriggerHelperD.checkCommit2(LeadList, 'Lead', null);     
    }      
    
    if(Trigger.isAfter && Trigger.isUpdate){   
      TriggerHelperD.checkCommit2(LeadList, 'Lead', Trigger.oldMap);     
    }   
  
  // конвертация
      if(Trigger.IsUpdate && Trigger.IsAfter){
        system.debug('str 21'); 
        TriggerHelperD.convertationForLead(LeadList, Trigger.oldMap);       

      }
  }  
}