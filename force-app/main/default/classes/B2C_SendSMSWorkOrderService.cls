/**
@Classname :       B2C_SendSMSWorkOrderService 
@Description :     US151435: This class is written to send Sms for updates on WorkOrders and Cases.
@Author:           Anurag Singh NS
@Last Modified:    08/14/2015
**/
public without sharing class B2C_SendSMSWorkOrderService  {

  
    
    /**
    @param:List of attachment(Trigger.new,Trigger.Old)
    @Description: US151435: method to check changed data of workorder status and status of case which 
                            calls class B2C_SendSMSOpenMarketServiceForWorkOrder to send SMS 
    @Return:Void.
    **/   
      public static void  processSMSCases (list<Case> newTriggerList,List<Case> oldTriggerList) {
      List<B2C_SMSConfigTable__c> customSettingList =B2C_SMSConfigTable__c.getall().values();
      List<B2C_SMSConfigTable__c> customSettingfilterdList = new  List<B2C_SMSConfigTable__c>();
      List<B2C_SMSConfigTable__c> customSettingPriorityList = new  List<B2C_SMSConfigTable__c>();
      B2C_SMSConfigTable__c finalSmsTemplate;  
      account smsAccount= new account();
      
      
          If(newTriggerList!=oldTriggerList) {
              If(newTriggerList[0].AccountId!=null && newTriggerList[0].recordtypeid == Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId()) {
                 smsAccount=B2C_AccountDAO.getSmsAccount(newTriggerList[0].AccountId);
                 //system.debug('Cust-----'+smsAccount.Language__C);
              }       
          }
          if(smsAccount.PersonMobilePhone!=null && smsAccount.recordtypeid == Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId()){
            if(smsAccount.PersonOtherCountryCode!=null && smsAccount.PersonOtherCountryCode!=''){ 
                if(smsAccount.Language__C!=null && smsAccount.Language__C!='') {
                    if(customSettingList!=null && !customSettingList.Isempty()) {
                        for(B2C_SMSConfigTable__c smsSetting:customSettingList) {
                            if(smsSetting.Language__c!=null && smsSetting.Country__c!=null && smsSetting.Language__c!='' && smsSetting.Country__c!='') {
                                if(smsAccount.PersonOtherCountryCode == smsSetting.Country__c && smsAccount.Language__c==smsSetting.Language__c &&  smsSetting.Language__c !='*' ) {
                                    customSettingfilterdList.add(smsSetting);
                                    system.debug('Cust---d--'+smsAccount.Language__C);
                                }
                            }
                        }
                        if(customSettingfilterdList.IsEmpty()) {
                            for(B2C_SMSConfigTable__c smsSetting:customSettingList){
                                if(smsSetting.Language__c!=null && smsSetting.Country__c!=null && smsSetting.Language__c!='' && smsSetting.Country__c!='') {
                                    if(smsAccount.PersonOtherCountryCode == smsSetting.Country__c &&  smsSetting.Language__c =='*' ) {
                                        customSettingfilterdList.add(smsSetting);
                                        system.debug('Cust---d--'+smsAccount.Language__C);
                                    }
                                }
                            }
                        }
                        
                    }
                }else {
                    if(customSettingList!=null && !customSettingList.Isempty()){
                        for(B2C_SMSConfigTable__c smsSetting:customSettingList){
                            if(smsSetting.Language__c!=null && smsSetting.Country__c!=null && smsSetting.Language__c!='' && smsSetting.Country__c!='') {
                                if(smsAccount.PersonOtherCountryCode == smsSetting.Country__c && smsSetting.Language__c == '*'){
                                    customSettingfilterdList.add(smsSetting);
                                     system.debug('Cust-q----'+smsAccount.Language__C);
                                }   
                            }
                        }
                    }
                }
            }
            system.debug('Cust--ssss---'+customSettingfilterdList);
            system.debug('Cust--111111---'+customSettingList);
            if(customSettingfilterdList!=null && !customSettingfilterdList.IsEmpty()) {           
              for(B2C_SMSConfigTable__c smsSettingVar:customSettingfilterdList) {
                 if(newTriggerList[0].get(smsSettingVar.Change_Field__c)!=null) {
                  system.debug('sss'+newTriggerList[0].get(smsSettingVar.Change_Field__c)+'qwert'+oldTriggerList[0].get(smsSettingVar.Change_Field__c));   
                    if (newTriggerList[0].get(smsSettingVar.Change_Field__c)!=oldTriggerList[0].get(smsSettingVar.Change_Field__c)){
                                      system.debug('******* calling smsSettingVar.Change_Value__c'+smsSettingVar.Change_Value__c);

                       If(newTriggerList[0].get(smsSettingVar.Change_Field__c)==smsSettingVar.Change_Value__c) {
                           customSettingPriorityList.add(smsSettingVar);
                        }
                     }  
                  }
              } 
              system.debug('PriorityList value is *****'+customSettingPriorityList);
             If(customSettingPriorityList!=null && !customSettingPriorityList.IsEmpty()) {
                 double  priority=customSettingPriorityList[0].priority__C;
                 finalSmsTemplate=customSettingPriorityList[0]; 
                 
                 for(integer i=0;I<customSettingPriorityList.size();i++) {
                     if(customSettingPriorityList[i].priority__c<priority) {
                        finalSmsTemplate=customSettingPriorityList[i];
                        priority=customSettingPriorityList[i].priority__c; 
                                            
                     }     
                 }
                  //Class call which sends SMS on change of status for workorder and Case
                  system.debug('******* calling b2csendsmsopenmarket'+smsAccount.PersonMobilePhone);
                  B2C_SendSMSOpenMarketServiceForWorkOrder.sendSMSCaseDetails(newTriggerList[0].id,finalSmsTemplate.Template__c,smsAccount.PersonMobilePhone,newTriggerList[0].ContactId);
             }
          }     
        }
    }
}