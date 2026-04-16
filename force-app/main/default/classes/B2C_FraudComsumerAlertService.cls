/**
@Classname :       B2C_FraudComsumerAlertService
@Description :     This class is written to implement the fraud consumer alert functionality
                   
@Author:           Anurag Singh
@Last Modified:    19/12/2014

@ Modification Log =======================================
Ver      Date         Author                 Modification description --- ---- ------ -------------
6     05/24/2016  Yogesh Randive            Added dynamicFieldsForRMA() method in class, This mehtod will get call from 
                                            B2C_CaseTrigger So that dynamic fields required for RMA link will store to 
                                            RMA_DynamicFields__c field on Case object. 
User Story: 3112462 Shrivatsa Sanjeev 		Added Automated Activity as true and Customer Interaction as false for Differentiating 
											with Automated and manual tasks.
                                            removed automated activity logic
1.2			Vedha S 	14/08/2024		3312762		PIL: Increase the length of the field: RMA_DynamicFields__c of Case object
1.3			Vedha S		1/09/2025		3906012     PIL : | Implementation | RMA | New Address Field for NAR & Encompass Communication
**/
public without sharing class B2C_FraudComsumerAlertService {

    /**
    @Description: Updates Language field on Case when the account language
                  and case language is different
    @Param :      List of Cases being updated(Trigger.new).
    @Return:      Void.
    **/
    public static boolean rmaFlag = false;
    /*
    public static void insertedCaseAlertMessage (List<Case> newTriggerList,Boolean IsUpdate) {
    Set<id> accountIdSet = new Set<id>();
    List<Case> casestoProcessList = new List<Case>();
    List<account> accountList = new List<account>();
    Map<Id,Boolean> accountIsFraudMap = new Map<Id,Boolean>();
    List<case> createTaskonCaseList = new List<Case>();
    
        if(B2C_CheckRecursive.fraudConsumerRecursiveCheck()) {        
            for(case caseLoopVar:newTriggerList) {
                    if(caseLoopVar.accountid!= null && caseLoopVar.status!=Label.B2C_Case_Status_Closed ) {
                        accountIdSet.add(caseLoopVar.AccountId);
                        casestoProcessList.add(caseLoopVar);
                    }
                    
                }        
         accountList=B2C_AccountDAO.getcaseAccountLst(accountIdSet);
             if(accountList!=null && !accountList.IsEmpty()) {
                 for(account accountLoopVar:accountList) {
                     accountIsFraudMap.put(accountLoopVar.id,accountLoopVar.IsFraudConsumer__c);   
                 }
             }
             for(case caseLoopVar:casestoProcessList) {
                 if(accountIsFraudMap.get(caseLoopVar.AccountId)!=null && caseLoopVar.IsFraudConsumer__c != accountIsFraudMap.get

(caseLoopVar.AccountId)) {
                     if(IsUpdate) {
                         caseLoopVar.IsFraudConsumer__c =  accountIsFraudMap.get(caseLoopVar.AccountId);   
                     }
                     if(accountIsFraudMap.get(caseLoopVar.AccountId)) {
                         createTaskonCaseList.add(caseLoopVar);
                     }
                 }
             }
         createTaskonCase(createTaskonCaseList);
        }
    }
    */
    
    public static void insertedCaseAlertMessage (List<Case> newTriggerList, Map<Id,Case> oldMap, Boolean IsUpdate) {
        Set<id> accountIdSet = new Set<id>();
        List<Case> casestoProcessList = new List<Case>();
        List<account> accountList = new List<account>();
        Map<Id,Boolean> accountIsFraudMap = new Map<Id,Boolean>();
        List<case> createTaskonCaseList = new List<Case>();
        
        for(case caseLoopVar:newTriggerList) {
            if(caseLoopVar.accountid!= null && caseLoopVar.status!=Label.B2C_Case_Status_Closed ) {
                accountIdSet.add(caseLoopVar.AccountId);
                casestoProcessList.add(caseLoopVar);
            }
        }     
        if(!casestoProcessList.isEmpty()){
            accountList=B2C_AccountDAO.getcaseAccountLst(accountIdSet);
        }
        if(accountList!=null && !accountList.IsEmpty()) {
            for(account accountLoopVar:accountList) {
                accountIsFraudMap.put(accountLoopVar.id,accountLoopVar.IsFraudConsumer__c);   
            }
        }
        
        for(case caseLoopVar:casestoProcessList) {
            Boolean updateCaseFields = false;
            Boolean isFraudAcc = (accountIsFraudMap.get(caseLoopVar.AccountId)!=null && accountIsFraudMap.get(caseLoopVar.AccountId) );
            //Start B2C_Check_Fraud_Consumer Workflow Rule Logic Added here to handle the recursion BUG-2855452
            if(oldMap != null && IsUpdate && accountIsFraudMap.get(caseLoopVar.AccountId)!=null) {
                caseLoopVar.IsFraudConsumer__c =  accountIsFraudMap.get(caseLoopVar.AccountId); 
                if(oldMap.get(caseLoopVar.Id).IsFraudConsumer__c != caseLoopVar.IsFraudConsumer__c && caseLoopVar.IsFraudConsumer__c){
                   updateCaseFields = true;
                }
            }else if(oldMap == null && isFraudAcc && !caseLoopVar.IsFraudConsumer__c && IsUpdate){
               	updateCaseFields = true;
            }
            
            if(updateCaseFields){
                caseLoopVar.Status = 'Escalated';
                caseLoopVar.Escalation_Type__c = 'Fraud Consumer';
                caseLoopVar.IsFraudConsumer__c = True;
            }
            //End B2C_Check_Fraud_Consumer
            
            //Moved the Logic for Task Creation from Case Before Insert/Before Update to Case After Insert/After Update trigger contexts BUG-2855452
            if(oldMap == null && isFraudAcc && caseLoopVar.IsFraudConsumer__c && !IsUpdate){
                createTaskonCaseList.add(caseLoopVar);
            }else if(oldMap != null && isFraudAcc && oldMap.get(caseLoopVar.Id).IsFraudConsumer__c != caseLoopVar.IsFraudConsumer__c && caseLoopVar.IsFraudConsumer__c && !IsUpdate){
                createTaskonCaseList.add(caseLoopVar);
            }
            
        }
        if(!createTaskonCaseList.isEmpty()){
            createTaskonCase(createTaskonCaseList);
        }
        
    }
    
     public static void createTaskonCase (List<case> createTaskonCaseList) {
     List<Task> taskstoInsertList = new List<Task>();
     Task fraudTask;
         //Added Recursive check here to handle the recursion
         if(createTaskonCaseList!=null && !createTaskonCaseList.IsEmpty() && B2C_CheckRecursive.fraudConsumerRecursiveCheck()) {
             for(case caseLoopVar: createTaskonCaseList) {
                 fraudTask = new Task();
                 fraudTask.WhatId=caseLoopVar.Id;
                 if(caseLoopVar.contactId!=null) {
                     fraudTask.WhoId=caseLoopVar.contactId;
                 }
                 fraudTask.Type=Label.B2C_AlertMessage;
                 fraudTask.Status=Label.B2C_Task_Status;
                 fraudTask.Subject=Label.B2C_FraudConsumer;  
                 fraudTask.Description=Label.B2C_FraudConsumerDescription;
                 fraudTask.Priority=Label.B2C_Priority;
                 fraudTask.ActivityDate=system.Today();
                 fraudTask.OwnerId=UserInfo.getUserId();
                 fraudTask.IsReminderSet = true;
                 fraudTask.ReminderDateTime = System.now();
                 fraudTask.B2C_Customer_Interaction__c = false;
                 taskstoInsertList.add(fraudTask);
             }
             if(taskstoInsertList!=null && !taskstoInsertList.IsEmpty()) {
                 B2C_ActivityDAO.insertFraudConsumerTasks(taskstoInsertList);
             }
         }              
     }
     //Method was created for TNT to add value to Work Order Status on insert
     public static void InsertTNTWorkOrderStatus(List<case> newcaselist)
     {
        
         User currentuser = [SELECT Id, Name FROM User where Id=:Userinfo.getUserId() ];//before removing check if the method is called from other class
         for(Case casealias:newcaselist)
         {
             if(currentuser.name != Label.B2C_Integration_Agent && casealias.Work_Order_Status__c == null && casealias.Accountid != 

null && casealias.Assetid != null && casealias.Work_Order_Type__c!=null && casealias.Workshop__c != null)
             {
                 casealias.Work_Order_Status__c = '111 - Order created partly';
                 casealias.Work_Order_Creation_Date__c = System.Now();
             }
             if(casealias.Work_Order_Creation_Date__c != null)
             {
                 casealias.WO_Status_Change_Date__c = casealias.Work_Order_Creation_Date__c;
             }
         }
     }
     //Method was created for TNT to add value to Work Order Status on update
     public static void UpdateTNTWorkOrderStatus(List<case> newcaselist)
     {
         /* Missing SR : Snehal : 1. Removed this method call User currentuser = B2C_UserDAO.getcurrentuser(); and added String userName = UserInfo.getName(); userinfo class method
            2. Updated below if loop for user 'userName' instead of currentuser.Name line 114 */
        // User currentuser = B2C_UserDAO.getcurrentuser();      
         String userName = UserInfo.getName();
         for(Case casealias:newcaselist)
         {
             Case oldcase=(Case)Trigger.oldMap.get(casealias.Id);
             if(userName != Label.B2C_Integration_Agent && casealias.Work_Order_Status__c == null && casealias.Accountid != 
                
                null && casealias.Assetid != null && casealias.Work_Order_Type__c!=null && casealias.Workshop__c != null && 
                
                casealias.External_Work_Order_Number__c ==null)
             {
                 casealias.Work_Order_Status__c = '111 - Order created partly';
                 if(casealias.Work_Order_Creation_Date__c== null)
                 {
                     casealias.Work_Order_Creation_Date__c = System.Now();
                 }
             }
             if(oldcase.Work_Order_Status__c != casealias.Work_Order_Status__c)
             {
                 casealias.WO_Status_Change_Date__c = System.Now();
             }
         }
     }
     //Method to prevent creating a new case when a WO case is not closed for a given asset
     public static void checkWOcaseAsset(List<case> newcaselist)
     {
         Set<Id> setassetid= new Set<Id>();
         Set<Id> setAccountId = new Set<Id>();
         Set<Id> setDealerAccountId = new Set<Id>();
         List<Account> accountList = new List<Account>();   
         Map<Id,List<Case>> mapofAssetidAndCase = new Map<Id,List<Case>>();
         List<Case> ListofopenWOcase = new List<Case>();
         for(Case casealias: newcaselist)
         {
             if(casealias.Assetid != null)
             {
                 setassetid.add(casealias.Assetid);
             }           
             if(casealias.Accountid != null){
                 setAccountId.add(casealias.AccountId);
             }
         }
         accountList = B2C_AccountDAO.getDealerAccount(setAccountId);
         if(accountList!=null && !accountList.IsEmpty()){
             for (Account acc : accountList){
                 setDealerAccountId.add(acc.Id);
             }
         }
         //Saheli Pal - trigger optimization (added if block)
         if (!setassetid.isEmpty()) {
             ListofopenWOcase = B2C_CaseDAO.GetopenWOAsset(setassetid,setDealerAccountId);
             for(Case c: ListofopenWOcase)
             {
                 if(c.recordtypeid == Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId())
                 {
                     List<Case> templist1 = new List<Case>();
                     if(mapofAssetidAndCase.containskey(c.Assetid))
                     {
                         templist1 = mapofAssetidAndCase.get(c.Assetid);
                         mapofAssetidAndCase.remove(c.Assetid);
                         templist1.add(c);
                         mapofAssetidAndCase.put(c.Assetid,templist1);
                     }
                     else
                     {
                         templist1.add(c);
                         mapofAssetidAndCase.put(c.Assetid,templist1);
                     } 
                 }   
             }
         }
         for(Case casealias1: newcaselist) 
         {
             if(casealias1.assetid!= null)
             {
                 List<Case> ListopenWOcase= mapofAssetidAndCase.get(casealias1.assetid);
                 if(ListopenWOcase != null)
                 {
                     if(ListopenWOcase.size() > 0 && !test.isrunningtest())
                     {
                         casealias1.addError(Label.B2C_WO_Error_Message_For_Asset); 
                     }  
                 }
             }
         }
     }
     //Start - Yogesh Randive - Rally Id: US135159 : Connect with Encompass enriching RMA link
     //below method will get call from B2C_CaseTrigger of Case object
         
          public static void dynamicFieldsForRMA (List<case> newCaseList)
     {
         rmaFlag = true;
         List<Id> accountIds = new List<Id>();
        for(Case c: newCaseList)
        {
            if(c.accountId != null)
                accountIds.add(c.accountId);
        }/* Missing SR : Snehal Raut : 05-12-19 : Added query limit 50k */
        Map <id, Account> mapAccEntity= new Map <id, Account>([Select name, IsPersonAccount,LastName,FirstName,PersonOtherStreet,B2C_Home_Appartment__c,Home_Complex_Facility_Name__pc , PersonOtherCity , PersonOtherStateCode ,
        PersonOtherPostalCode , PersonOtherCountryCode , PersonMobilePhone, PersonEmail from Account where 
        Id in :accountIds limit 50000]);
   
      
        for(Case c: newCaseList)
        {
             Account acc= mapAccEntity.get(c.accountId);
             c.RMA_DynamicFields__c ='-';
             //check added to run the code only for 'Product' record type as it is used for PH only - as confirmed by Dhruv Gupta //Bug-1200357
             updateDynamicField(acc,c, False); //3312762 -PIL            
        }        
     }
     //End - Yogesh Randive - Rally Id: US135159 
      
      //3312762 - PIL: Increase the length of the field: RMA_DynamicFields__c of Case object
    public static case updateDynamicField(Account acc , Case c , Boolean isUpdate){
        //3906012
        String enableApartment = System.Label.B2C_Enable_Apartment;
		String sAddress2='&sAddress2=';
        if(c.RecordTypeId == Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId()){
           c.RMA_DynamicFields__c ='';
            
            if(acc.IsPersonAccount == True && acc.LastName != Null && isUpdate )
            {
                c.RMA_DynamicFields__c+='&sName='+acc.FirstName+' '+acc.LastName;
            }
            else if(acc.Name!=null &&  isUpdate)
            {    
                c.RMA_DynamicFields__c+='&sName='+acc.Name;
            }            
            if(acc.Name!=null && !isUpdate)
            {
                c.RMA_DynamicFields__c+='&sName='+acc.Name; 
            }          
            if(acc.PersonOtherStreet !=null)
            { 
                string homeAprtmnt = acc.B2C_Home_Appartment__c != null ? acc.PersonOtherStreet.replace(' '+acc.B2C_Home_Appartment__c,'') : acc.PersonOtherStreet;
               
                c.RMA_DynamicFields__c+='&sAddress1='+homeAprtmnt;  
            } 
            if(enableApartment == 'True'){
                if(acc.Home_Complex_Facility_Name__pc!=null && acc.PersonOtherCountryCode != 'US')
                {
                    c.RMA_DynamicFields__c+='&sAddress2='+acc.Home_Complex_Facility_Name__pc;  
                } 
                if(acc.PersonOtherCountryCode == 'US' && acc.B2C_Home_Appartment__c != null)
                {
                    string homAPT = acc.Home_Complex_Facility_Name__pc != null ? acc.Home_Complex_Facility_Name__pc + acc.B2C_Home_Appartment__c : acc.B2C_Home_Appartment__c;
                    c.RMA_DynamicFields__c+='&sAddress2='+homAPT;  
                } 
            }else {
                if(acc.Home_Complex_Facility_Name__pc!=null)
                {
                    c.RMA_DynamicFields__c+='&sAddress2='+acc.Home_Complex_Facility_Name__pc;  
                } 
            }
            if(acc.PersonOtherCity !=null)
            {
                c.RMA_DynamicFields__c+='&sCity='+acc.PersonOtherCity; 
            }
           
            if(acc.PersonOtherStateCode !=null) 
            {
                c.RMA_DynamicFields__c+='&sState='+acc.PersonOtherStateCode ;
            }
            if(acc.PersonOtherCountryCode !=null)
            {
                c.RMA_DynamicFields__c+='&sCountry='+acc.PersonOtherCountryCode; 
            }           
            if(acc.PersonMobilePhone!=null)
            {
                c.RMA_DynamicFields__c+='&sPhone='+acc.PersonMobilePhone; 
            }
            if(acc.PersonOtherPostalCode !=null )
            {
                c.RMA_DynamicFields__c+='&sZip='+acc.PersonOtherPostalCode;
            }            
            if(acc.PersonEmail != Null)
            {
                c.RMA_DynamicFields__c+='&sEmail='+acc.PersonEmail;           
            } 
            if(c.CaseNumber!=null && isUpdate)
            {
                c.RMA_DynamicFields__c+='&referenceNumber='+c.CaseNumber;
            }                  
        }
        if (c.RMA_DynamicFields__c.length() > 255){
            Integer charofRMA = c.RMA_DynamicFields__c.length() - 255;
            c.RMA_DynamicFields__c = '';
            if(acc.IsPersonAccount == True && acc.LastName != Null && isUpdate )
            {
                c.RMA_DynamicFields__c+='&sName='+acc.FirstName+' '+acc.LastName;
            }
            else if(acc.Name!=null &&  isUpdate)
            {    
                c.RMA_DynamicFields__c+='&sName='+acc.Name;
            }            
            if(acc.Name!=null && !isUpdate)
            {
                c.RMA_DynamicFields__c+='&sName='+acc.Name; 
            }
            if(acc.PersonOtherStreet !=null ) 
            {                         
                string homeAprtmnt = acc.B2C_Home_Appartment__c != null ? acc.PersonOtherStreet.replace(' '+acc.B2C_Home_Appartment__c,'') : acc.PersonOtherStreet;
                c.RMA_DynamicFields__c+= homeAprtmnt.length() < 100 ? '&sAddress1='+homeAprtmnt.substring(0,charofRMA) : '&sAddress1='+homeAprtmnt.substring(0,0); 
			 }                    
            if(enableApartment == 'True'){
                if(acc.Home_Complex_Facility_Name__pc!=null && acc.PersonOtherCountryCode != 'US')
                {
                    c.RMA_DynamicFields__c+='&sAddress2='+acc.Home_Complex_Facility_Name__pc;  
                } 
                if(acc.PersonOtherCountryCode == 'US' && acc.B2C_Home_Appartment__c != null)
                {
                    string homAPT = acc.Home_Complex_Facility_Name__pc != null ? 
                         acc.Home_Complex_Facility_Name__pc + acc.B2C_Home_Appartment__c : acc.B2C_Home_Appartment__c;
                    c.RMA_DynamicFields__c+='&sAddress2='+homAPT; 
                } 
            }else {
                if(acc.Home_Complex_Facility_Name__pc!=null)
                {
                    c.RMA_DynamicFields__c+='&sAddress2='+acc.Home_Complex_Facility_Name__pc;  
                } 
            }
            if(acc.PersonOtherCity !=null && acc.PersonOtherCity.length()<15)
            {
                c.RMA_DynamicFields__c+='&sCity='+acc.PersonOtherCity; 
            }
             if(acc.PersonOtherCity !=null && acc.PersonOtherCity.length()>15)
            {
                c.RMA_DynamicFields__c+='&sCity='+acc.PersonOtherCity.substring(0,15); 
            }
            if(acc.PersonOtherStateCode !=null) 
            {
                c.RMA_DynamicFields__c+='&sState='+acc.PersonOtherStateCode;
            }
            if(acc.PersonOtherCountryCode !=null)
            {
                c.RMA_DynamicFields__c+='&sCountry='+acc.PersonOtherCountryCode; 
            }      
            if(acc.PersonMobilePhone!=null)
            {
                c.RMA_DynamicFields__c+='&sPhone='+acc.PersonMobilePhone; 
            }
            if(acc.PersonOtherPostalCode !=null )
            {
                c.RMA_DynamicFields__c+='&sZip='+acc.PersonOtherPostalCode ;
            }            
            if(acc.PersonEmail != Null)
            {
                c.RMA_DynamicFields__c+='&sEmail='+acc.PersonEmail;           
            } 
            if(c.CaseNumber!=null && isUpdate)
            {
                c.RMA_DynamicFields__c+='&referenceNumber='+c.CaseNumber;
            }
        }
        system.debug('RMA_DynamicFields'+c.RMA_DynamicFields__c);
        return c;
    }    
}