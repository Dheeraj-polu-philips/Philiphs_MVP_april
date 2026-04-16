/**
@Classname :       B2C_CaseManagement
@Description :     This  is service class for Case trigger for Home Monitoring.
@Author:           
@Last Modified:    
	Dheeraj Singh   14/07/2022   US2102687: added method updateShipToCase to auto-populated ship to field
@Last Modified:  Nandan S on 2023 Nov Release, US-2718628 Moved the code of the Method CountCampaignIdonCase(List<Task>) to the 
                 B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper to fix too many SOQL queries. 
**/
//Removed with sharing for US-2352477 Governor Limits related issues in PROD
//public with sharing class B2C_CaseManagement {

public without sharing class B2C_CaseManagement {
    
    /**
    @Description: Method to update the manager email on the case.
    @Param :      List of ID's of Case.    
    **/  
    public static String usrProfileid{get;set;} 
    public static string HCB2BManager = 'HC B2B Manager';
    public static string HCB2BSupport = 'HC B2B Support';
    public static string HCConsumerExperienceManager = 'HC Consumer Experience Manager';
    public static string HCReportingManager= 'HC Reporting Manager';
    public static string HCSupportAgent= 'HC Support Agent';
    public static string HCConsumerExperienceAdmin= 'HC Consumer Experience Admin';
    public static string PHMReadOnly= 'PHM Read Only';
    public static string IntegrationAgent= 'Integration Agent';
    public static string HMSPIntegrationAgent= 'HMSP Integration Agent';
    public static string SRCConsumerAdministrator= 'SRC Consumer Administrator';
    public static string SRCConsumerExperienceManager= 'SRC Consumer Experience Manager';
    public static string SRCConsumerSalesAgent= 'SRC Consumer Sales Agent';
    public static string HCPartnerAdminLoginBased= 'HC Partner Admin Login Based';
    public static string HCPartnerAgentLoginBased= 'HC Partner Agent Login Based';
    public static string HCPartnerAdmin= 'HC Partner Admin';
    public static string HCPartnerAgent= 'HC Partner Agent';
    public static string MarketWithdrawal = '3G/4G Market Withdrawal';
    public static string Outreach = '3G/4G Outreach';
    public static string ManagedServices = 'Managed Services';
    public static string Closed = 'Closed'; 
    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
   /*public static void updateManagerName(List<case> newCaseList)
   {   
     map<Id,Case> owneridCaseMap = new map<Id,Case>();
     for(case newcase:newCaseList){
         owneridCaseMap.put(newcase.ownerid,newcase);      
      }  
     map<id,user>userMap= new map<id,user>();
     usermap = B2C_HM_UserDAO.getuserownerid(owneridCaseMap.keyset());
     //Logic to populate the owners email on case field
     for(Case cs:owneridCaseMap.values()){             
            if(userMap.containskey(cs.ownerid)){
                cs.Manager_Email__c= userMap.get(cs.ownerid).manager.email;               
            }
        }   
   }*/
   //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
    /***
        US 123073: Device Master
        @Description  : Below lines of code is written for populating the value of Model number from product for Device Master Integration        
        ***/
        /*  Missing SR Number : Aarti Jagtap :  newCaseList in for loop, will contain only Managed Services cases now instead of trigger.new*/
    
    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
    /*public static void populateModelnumber(List<case> newCaseList){
      Set<Id> productidoncase= new Set<Id>();
       for(case newcase:newCaseList){    
         if(newcase.Requested_Product_1__c!=null)
             productidoncase.add(newcase.Requested_Product_1__c);
         if(newcase.Requested_Product_2__c!=null)
             productidoncase.add(newcase.Requested_Product_2__c);
         if(newcase.Requested_Product_3__c!=null)
             productidoncase.add(newcase.Requested_Product_3__c);                       
         
       }
      Map<Id,Product2> dmProductonCase= B2C_HM_Product2DAO.queryproductonCase(productidoncase);
        for(Case newcase:newCaseList){    
            //Auto Populate Product
            Product2 dmProduct1= dmProductonCase.get(newcase.Requested_Product_1__c);
            if(dmProduct1!=null)
                newcase.Model_Type1__c= dmProduct1.Model_Number__c;
            Product2 dmProduct2= dmProductonCase.get(newcase.Requested_Product_2__c);
            if(dmProduct2!=null)
                newcase.Model_Type2__c= dmProduct2.Model_Number__c;
            Product2 dmProduct3= dmProductonCase.get(newcase.Requested_Product_3__c);
            if(dmProduct3!=null)
                newcase.Model_Type3__c= dmProduct3.Model_Number__c;           
        }        
            
   }*/
   //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
   
   /**
    @Description: Method to run the assignment rule when installtion case is created from Onyx.
    @Param :      List of ID's of Case.    
    **/     
   
   //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
    /*public static void assignRule(List<Case> caselist){    
        List<Case> updatecase= new List<Case>();
        set<id> caseidset = new set<id>();
        
        AssignmentRule ar = new AssignmentRule();
        //Getting the assignment rule
        ar = B2C_HM_HelperObjectsDAO.getAssingmentRuleid();
        //Filtering the case list
        for (Case c : caselist) 
        {
            if(c.Home_Monitoring__c==true)
                caseidset.add(c.id);
        }
       updatecase = B2C_HM_CaseDAO.getCaseListforassignRule(caseidset);
       //Setting the DML option for the update
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.assignmentRuleId= ar.id;
        if(updatecase.size() >0)
           Database.update(updatecase, dmo);
   }*/
   //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
   
   /***
    @Description  : SP8.US113709: This is service class method of Case B2C_CaseHomeMonitoringTrigger trigger which updtaes the 'Ship To Address' fields with the Address
                    of its associated account specified in Name__c field of Case.  
    @Author       : Bindesh Kushwaha
    @Param        : List of Case
    @Last Modified: 11-Nov-2014
    ***/
    /*Missing SR Number : Aarti Jagtap
    instead of Caselist = trigger.new, now Caselist = caseListManaged from B2C_CaseTrigger
    */
    
    /*public static void putValueInCase(List<Case> caseList)
    {
        map<ID, Account> mapOfAccountIdToAccount = new map<ID, Account>();
        map<ID, Case> mapOfCaseIdToCase = new map<ID, Case>();
        List<id> accountIdList = new List<id>();
        List<Account> accountList = new List<Account>();
        
        
        if(caseList != null && !caseList.isEmpty())
        {
            for(Case CurrCaseRec: caseList)
            {
                mapOfCaseIdToCase.put(CurrCaseRec.id, CurrCaseRec);               
                accountIdList.add(CurrCaseRec.Name__c);
            }
            
            if(accountIdList != null && !accountIdList.isEmpty())
            {
                accountList = B2C_HM_AccountDAO.getAccountForCase(accountIdList);
                for(account acc: accountList)
                {
                    mapOfAccountIdToAccount.put(acc.id, acc);
                }
            }
            for(Case C: caseList)
            {                
              if(!(C.Ship_To_Party_Address__c == 'Same as Home Address' 
                && C.Ship_To_Party_Address__c == 'Same as Billing Address' 
                && C.Ship_To_Party_Address__c == 'Same as Mailing Address' 
                && C.Ship_To_Party_Address__c== 'Same as Shipping Address') 
                && c.Status != 'Closed'){
                  // US619838 An Update on the Person account does not update the details on closed cases
                
                if(C.Ship_To_Party_Address__c == 'Same as Home Address' && C.Name__c!=null)
                {
                    Case caseRec = mapOfCaseIdToCase.get(C.id);
                    Account acc = mapOfAccountIdToAccount.get(C.Name__c);
                    
                    caseRec.Complex_Facility_Name__c = acc.Home_Complex_Facility_Name__pc;
                    caseRec.Township_Borough_Municipality__c = acc.Township_Borough_Municipality__c;
                    caseRec.Street_Address__c = acc.PersonOtherStreet;
                    caseRec.City__c = acc.PersonOtherCity;
                    caseRec.Ship_To_Country__c = acc.PersonOtherCountryCode;
                    caseRec.State__c = acc.PersonOtherStateCode;
                    caseRec.Zip_Code__c = acc.PersonOtherPostalCode;
                    
                }
               
                if(C.Ship_To_Party_Address__c == 'Same as Mailing Address' && C.Name__c!=null)
                {
                    Case caseRec = mapOfCaseIdToCase.get(C.id);
                    Account acc = mapOfAccountIdToAccount.get(C.Name__c);
                    
                    caseRec.Complex_Facility_Name__c = acc.Mailing_Complex_Facility_Number__pc;
                    caseRec.Township_Borough_Municipality__c = acc.Township_Borough_Municipality__c;
                    caseRec.Street_Address__c = acc.PersonMailingStreet;
                    caseRec.City__c = acc.PersonMailingCity;
                    caseRec.Ship_To_Country__c = acc.PersonMailingCountryCode;
                    caseRec.State__c = acc.PersonMailingStateCode;
                    caseRec.Zip_Code__c = acc.PersonMailingPostalCode;
                   
                }
                
                // US210014: Adding Billing and shipping address in the logic
                if(C.Ship_To_Party_Address__c == 'Same as Billing Address' && C.Name__c!=null)
                {
                    Case caseRec = mapOfCaseIdToCase.get(C.id);
                    Account acc = mapOfAccountIdToAccount.get(C.Name__c);
                    
                    caseRec.Complex_Facility_Name__c = acc.Billing_Complex_Facility_Number__pc;
                    caseRec.Township_Borough_Municipality__c = acc.Billing_Township_Borough_Municipality__c;
                    caseRec.Street_Address__c = acc.BillingStreet;
                    caseRec.City__c = acc.BillingCity;
                    caseRec.Ship_To_Country__c = acc.BillingCountryCode;
                    caseRec.State__c = acc.BillingStateCode;
                    caseRec.Zip_Code__c = acc.BillingPostalCode;
                    
                }
                if(C.Ship_To_Party_Address__c == 'Same as Shipping Address' && C.Name__c!=null)
                {
                    Case caseRec = mapOfCaseIdToCase.get(C.id);
                    Account acc = mapOfAccountIdToAccount.get(C.Name__c);
                    
                    caseRec.Complex_Facility_Name__c = acc.Shipping_Complex_Facility_Number__pc;
                    caseRec.Township_Borough_Municipality__c = acc.Shipping_Township_Borough_Municipality__c;
                    caseRec.Street_Address__c = acc.ShippingStreet;
                    caseRec.City__c = acc.ShippingCity;
                    caseRec.Ship_To_Country__c = acc.ShippingCountryCode;
                    caseRec.State__c = acc.ShippingStateCode;
                    caseRec.Zip_Code__c = acc.ShippingPostalCode;
                    
                }
              }  
            }
        }
        /***
        @Description  : Below lines of code is written for populating the value of Program Code field of Account to Program Code field of case, which is associated to Service Contract of case.
        @Author       : Jairaj Jadhav
        @Last Modified: 05-Dec-2014
        ***/
        /***Code starts here for Program Code***/
        /*map<ID, string> mapOfSCIdToProgCode = new map<ID, string>();
        map<ID, string> mapOfAccIdToAccName = new map<ID, string>();
        Set<id> setSCid = new Set<id>();
        set<id> setAccountID = new set<id>();
        List<case> caseListForProgC = new List<case>();
        List<ServiceContract> lstSC = new List<ServiceContract>();
        List<Account> accList = new List<Account>();
        
        if(caseList != null && !caseList.isEmpty())
        {
            caseListForProgC = new List<case>();
            for(Case caseRec: caseList)
            {
                if(caseRec.Name__c != null)
                {
                    setAccountID.add(caseRec.Name__c);
                }
                else
                {
                    caseRec.Account_Name__c = '';
                }
                if(caseRec.Service_Contract__c != null)
                {
                    caseListForProgC.add(caseRec);
                    setSCid.add(caseRec.Service_Contract__c);
                }
                else
                {
                    caseRec.Program_Code__c = '';
                }
            }
            
            if(setAccountID != null && !setAccountID.isEmpty())
            {
                accList = B2C_HM_AccountDAO.getAcc(setAccountID);
            }
            
            for(Account acc: accList)
            {
                mapOfAccIdToAccName.put(acc.id, acc.name);
            }
            
            for(case cas: caseList)
            {
                if(cas.Name__c != null)
                {
                    cas.Account_Name__c = mapOfAccIdToAccName.get(cas.Name__c).replaceall('\\s+', ':');
                }
            }
            
            if(setSCid != null && !setSCid.isEmpty())
            {
                lstSC = B2C_HM_ServiceContractDAO.getSC(setSCid);
                if(lstSC != null && !lstSC.isEmpty())
                {
                    for(ServiceContract sc: lstSC)
                    {

                        if(sc.Program_Code__c != null)
                        {
                            mapOfSCIdToProgCode.put(sc.id, sc.Program_Code__c);
                        }
                    }
                }
            }           
            
            if(caseListForProgC != null && !caseListForProgC.isEmpty())
            {
                for (case caseRecord: caseListForProgC)
                {
                    if(caseRecord.Service_Contract__c != null)
                    {
                        caseRecord.Program_Code__c = mapOfSCIdToProgCode.get(caseRecord.Service_Contract__c);
                    }
                }
            }
        }
        /***Code ends here for Program Code***/
        
    //}*/
    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
    
     /**
    US254996 : SLA Tracking Changes
    @Description: Method to update First Outbound Activity Status field on cases.
    @Namrata Bhatt :      List of ID's of task.    
    **/   
    public static void updateFirstOutboundActivityStatus(List<Task> taskList){
       
       
       Set<Id> caseId = new Set<Id>();
       List<Case> lstofCasestoUpdate = new List<Case>();
      
       for(Task taskalias: taskList)
       {
           //checked type under code optimization US :2543078
         if(taskalias.WhatId!=null && taskalias.What.Type == 'Case') {
             caseId.add(taskalias.WhatId);
             }
       }
        // Added below size check under code optimization US :2543078 
        if(caseId.size() > 0){
            usrProfileid = userInfo.getProfileId();
            string b2cProfile = B2C_UserDAO.getintegrationagentprofileid();
            if(usrProfileid != b2cProfile && UserInfo.getUserId() != B2C_UserDAO.getCurrentUserId()) {
                
                
                Map<id,Case> relatedCaseMap = new Map<id,Case>([Select Id,First_Outbound_Activity_Status__c from case where id In: caseId]);
                
                for(Task Taskalias1: taskList)
                {
                    if((taskalias1.Type== 'Call Outbound'||taskalias1.Type=='Email Outbound'
                        ||taskalias1.Type=='Social Outbound'||taskalias1.Type=='White Mail Outbound') 
                        && relatedCaseMap.containsKey(Taskalias1.WhatId)&& relatedCaseMap.get(Taskalias1.WhatId).First_Outbound_Activity_Status__c == Null)
                    {
                        // removed below nested if and added th condition in if 
                       // if(relatedCaseMap.get(Taskalias1.WhatId).First_Outbound_Activity_Status__c == Null){
                            relatedCaseMap.get(Taskalias1.WhatId).First_Outbound_Activity_Status__c = system.now();
                            lstofCasestoUpdate.add(relatedCaseMap.get(Taskalias1.WhatId));
                        //}
                    }
                }
                
            }      
        }
       if(lstofCasestoUpdate.size()>0)
       {
         Update lstofCasestoUpdate;
       } 
    
    }
    
    /**
    @Description: Method to check if Account address is validated.
    @Param :      List of ID's of task.    
    **/
    /*Missing SR number : Aarti Jagtap : instead of trigger.new, now CaseList = caseListManaged*/
     //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START     
     /*public static void validateAccountAddressonCase(List<Case> caseList)
     {
            
            Set<Id> setofCases= new Set<Id>();
            Map<Id,Boolean> mapofCaseandBoolean = new Map<Id,Boolean>();
            /*Missing SR number : Aarti Jagtap : instead of a query in B2C_UserDAO.getcurrentuser, userIfo Class can be used
              1. Commented User currentuser = B2C_UserDAO.getcurrentuser();  and used String currentUserName = UserInfo.getName();
              2. Updated if loop condition line 423,428
              3. Added query limit on line 419
            */

            /*String currentUserName = UserInfo.getName(); 
            for(Case casealias : caseList)
           {
             setofCases.add(casealias.Id);
           }
           List<Case> lstCase = [Select Id,Owner.alias,Workshop__c,Account.RecordType.DeveloperName,Account.Validated_Home_Address__c,Account.Validated_Billing_Address__c,
                                 Workshop__r.Requires_Combined_Address__c from Case where Id in:setofCases limit 50000];
           for(Case casealias : lstCase )
           {
             if(casealias.Account.RecordType.DeveloperName=='PersonAccount' 
             && casealias.Account.Validated_Home_Address__c==False 
             && casealias.Workshop__r.Requires_Combined_Address__c==False 
             && casealias.Workshop__c != Null 
             && currentUserName != Label.B2C_Integration_Agent)//currentuser.name != Label.B2C_Integration_Agent )
             {           
               mapofCaseandBoolean.put(casealias.Id,True);
             }
             if(casealias.Account.RecordType.DeveloperName=='Business_Account' 
             && casealias.Account.Validated_Billing_Address__c==False 
             && casealias.Workshop__r.Requires_Combined_Address__c==False 
             && casealias.Workshop__c != Null 
             && currentUserName != Label.B2C_Integration_Agent)//currentuser.name != Label.B2C_Integration_Agent)
             {           
               mapofCaseandBoolean.put(casealias.Id,True);
             }
           } 
           for(Case c : caseList)
           {
             Boolean check=false;
             check= mapofCaseandBoolean.get(c.Id);
             if(check!= Null && check ==True)
             {
              c.AddError(System.Label.CaseManagement_Error);
             } 
           }
       
          
    
     }*/
    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END

         //US - 881982
    public static boolean acgCaseCheck(list<Case> caseList){
        boolean acgchkFlag = true;
                for(Case cc : caseList){ 
                    if(( cc.RecordType.Name == ManagedServices  
                        && cc.Origin == Outreach 
                        && cc.Case_Type__c == MarketWithdrawal  
                        && cc.Status == Closed ) 
                        && (( cc.IsClosedCaseFirstTime_Soundbite__c == False && cc.Case_Reason__c == '3G/4G Soundbite' )
                     ||( cc.IsClosedFirstTimeOutboundtoLetter__c == False && cc.Case_Reason__c == '3G/4G Outbound' )
                     ||( cc.IsCaseClosedFirstTimeLettertoFinal__c == False && cc.Case_Reason__c == '3G/4G Letter' )))
                    {
                        acgchkFlag = false;
                        break;
                    }
            
        }
        return acgchkFlag;
    }
    
    //US1397514: Start
    public static string getAssetStatus(id assetId)
    {
        Asset assetRecord = [select Status from Asset where id = :assetId LIMIT 1];
    	String assetStatus = assetRecord.Status;
        return assetStatus;
    }
	//US1397514:END
	
	//US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
	//US2102687 : START Case Field: Ship To - Auto Population 
      /*public static void updateShipToCase(List<Case> caselist){
        Map<Id,List<Service_Role__c>> mapContractIdServiceRole = new Map<Id,List<Service_Role__c>>();
        List<Id> agreementIds = new List<Id>();
        for (Case shipToCase : caselist){
            if(shipToCase.Service_Contract__c != null){
            	agreementIds.add(shipToCase.Service_Contract__c);
            }
        }
       for(Service_Role__c sRole : [Select id,Status__c,Person_Account__c,Related_to_Service_Address__c,Service_Agreement__c  from Service_Role__c 
                                    where Service_Agreement__c in:agreementIds and Status__c ='Active' and RecordType.Name ='Ship To' order by createdDate desc]){
           
           if(!mapContractIdServiceRole.containsKey(sRole.Service_Agreement__c)){
               mapContractIdServiceRole.put(sRole.Service_Agreement__c,new List<Service_Role__c>{sRole});
           }
            List<Service_Role__c> roleList = mapContractIdServiceRole.get(sRole.Service_Agreement__c); 
            roleList.add(sRole);
            mapContractIdServiceRole.put(sRole.Service_Agreement__c,roleList);
       } 
         for (Case shipToCase : caselist){
             if(shipToCase.Name__c == null){
             if(mapContractIdServiceRole.containsKey(shipToCase.Service_Contract__c)){
                 shipToCase.Name__c = mapContractIdServiceRole.get(shipToCase.Service_Contract__c)[0].Person_Account__c;
             }
             else{
                 shipToCase.Name__c = shipToCase.AccountId;
             }     
             }

            }

        }*/
    //US2102687 : END Case Field: Ship To - Auto Population
    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
      //Added By Saheli Pal (Li-on)
    public static String getWorkshopName(id workshopId) {
        Account workshopData = [select name from Account where id=:workshopId limit 1];
        String workshopName = workshopData.name;
        return workshopName;
    }
    //END
    //Added by Sayali : Li-ion Start US :2417761
    public static void updateApplicableForLionCheck(List<Case> newCaseList,List<Case> oldCaseList, Map<Id,Case> oldCaseMap){
        String workshopNames = Label.Account_Workshop;
        List<String> lstWorkShopNames = workshopNames.split(',');
        System.debug(lstWorkShopNames);
        
        Map<Id,String> mapofWorkshopIdAndName = new Map<Id,String>();
        Set<ID> workShopIdSet = new set<ID>();
        

        Set<ID> recordTypeIdSet = new set<ID>();
        
        for(Case c  : newCaseList){
            if(c.Workshop__c != NUll){
                workShopIdSet.add(c.Workshop__c);
                recordTypeIdSet.add(c.recordTypeId);
            }
        }
       
        if(!test.isRunningTest() && trigger.IsUpdate){       		
            for(Case c  : oldCaseList){
                if(c.Workshop__c != NUll){
                    workShopIdSet.add(c.Workshop__c);
                }
            }	
        }
        
        List<Account> wrkShopAccount = [Select id,Name from Account where id In :workShopIdSet];
        if(wrkShopAccount != null){
            for(Account acWrkShop : wrkShopAccount){
                mapofWorkshopIdAndName.put(acWrkShop.id, acWrkShop.Name);
            }
        } 
        
        for(Case c  : newCaseList){
                for(String WrkShop :lstWorkShopNames){
                    if(!test.isRunningTest()){
                    if(trigger.IsInsert && mapofWorkshopIdAndName.get(c.Workshop__c) == WrkShop){
                            c.Applicable_For_Li_ion_Check__c = true;
                    } 
                    if(trigger.IsUpdate 
                        && ((mapofWorkshopIdAndName.get(oldCaseMap.get(c.id).Workshop__c) != mapofWorkshopIdAndName.get(c.Workshop__c) )
                        && mapofWorkshopIdAndName.get(c.Workshop__c) == WrkShop)){
                            c.Applicable_For_Li_ion_Check__c = true;
                        }
                    }
                
                }
                }
        }  
    
    //Added by Sayali : Li-ion END US :2417761
}