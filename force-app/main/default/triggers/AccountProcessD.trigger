/**  AccountProcessD - триггер для Account / trigger for Account
*    1. Отвечает за сообщение об ошибке / inform about Error
*    2. Отвечает за подтверждение сохранения / implements Commit after save for local base
*    3. By passing the trigger if Accounts are processing for OHC application.  Developer: Sameer Rath Modified: 15/05/2020
*/
/*
* @Description: PTP Team Changes:773877- Enhancement on the code base to handle data migration activities
* @auther: Nishant
* 
*/

trigger AccountProcessD on Account (after insert, after update, before insert, 
before update) {

   B2B2C_ByPassClass b= new B2B2C_ByPassClass();
   B2C_PTP_ByPassSetting__c bp=b.checkBypass();

    if(!bp.Trigger_Bypass__c){
    System.Debug('++++Inside Trigger Logic');
  
  if (ObjectSettings__c.getValues('Account') != null && ObjectSettings__c.getValues('Account').Active__c == true && BP_AccountTriggerHelper.OHCAccountCheck(trigger.New)){
    
    List<Account> AccountList = new List<Account>();
    system.debug('str 11 accountProcessD');
     /* Missing SR Number : add PH work order check and account list is empty checks and limit the methods to be invoked
    touch this class in the last phase */
    for(Account acc: Trigger.new){
        system.debug('in DFG152 AccountProcessD trigger');
        try{
            if (acc.get('IsPersonAccount') != null && acc.get('IsPersonAccount') == true){    
                AccountList.add(acc);
                system.debug('acc = ' + acc);
            }
        }catch(Exception ex){system.debug('!!!exception!!! ' + ex);}
    } 
       
    // проверка на вставку/обновление контакта
    if(Trigger.isBefore && Trigger.isInsert ){         
      TriggerHelperD.checkToken(AccountList, 'Account', null);       
      TriggerHelperD.checkCommit(AccountList);
    }

    if(Trigger.isBefore &&  Trigger.isUpdate ){         
      TriggerHelperD.checkToken(AccountList, 'Account', Trigger.oldMap);       
      TriggerHelperD.checkCommit(AccountList);
    }         
          
    // Метод передает в DFG инфу по сохранению на вставку, отправляет commit
    if(Trigger.isAfter && Trigger.isInsert){   
      TriggerHelperD.checkCommit2(AccountList, 'Account', null);     
    }      
    
    if(Trigger.isAfter && Trigger.isUpdate){   
      TriggerHelperD.checkCommit2(AccountList, 'Account', Trigger.oldMap);     
    }       
  } 
  
  } 
    else{
    
    System.debug('+++Inside Bypass Logic');
    }  
}