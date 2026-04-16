/**
@Classname :       B2C_CrossObjectReferenceService
@Description :     This class is written to update fields where cross object refrences are required
                   due to breach of formula field limit on case object.
@Author:           Anurag Singh
@Last Modified:    04/12/2014
**/
public with sharing class B2C_CrossObjectReferenceService {

    /**
    @Description: Updates Language field on Case when the account language
                  and case language is different
    @Param :      List of Cases being updated(Trigger.new).
    @Return:      Void.
    **/
    public static void updateLanguageOnCase(List<Case> newTriggerList) {
    set<id> accountIdSet = new set<id>();
    List<account> accountList = new list<account>();
    Map<Id,String> caseIdLanguageMap = new Map<Id,String>();
    Map<Id,String> accountIdLanguageMap = new Map<Id,String>();
       
        for(case caseLoopVar:newTriggerList) {
            if(caseLoopVar.accountid!= null && caseLoopVar.status!=Label.B2C_Case_Status_Closed ) {
                accountIdSet.add(caseLoopVar.AccountId);
                caseIdLanguageMap.put(caseLoopVar.Id,caseLoopVar.Language__c);
            }
        }
        
        accountList=B2C_AccountDAO.getcaseAccountLst(accountIdSet);
     
        If(!accountList.IsEmpty() && accountList!=null) {
            for(Account accountLoopVar : accountList) {
                accountIdLanguageMap.put(accountLoopVar.Id,accountLoopVar.Language__c); 
            }
        }
        
        for(case caseLoopVar:newTriggerList) { 
            if(caseLoopVar.accountid!= null && accountIdLanguageMap.get(caseLoopVar.accountid)!= null) {
                if(caseLoopVar.Language__c!=null && accountIdLanguageMap.get(caseLoopVar.accountid)!=caseLoopVar.Language__c ) {
                    caseLoopVar.Language__c = accountIdLanguageMap.get(caseLoopVar.accountid);
                } else if(caseLoopVar.Language__c == null && accountIdLanguageMap.get(caseLoopVar.accountid)!= null) {
                    caseLoopVar.Language__c = accountIdLanguageMap.get(caseLoopVar.accountid);                     
                }
            } 
        }  
    }
    /**
    @Description: B2C R3.1 US145019: This is service class method of Case B2C_CaseTrigger which updtaes the 'Ship To Address' fields with the Address
                    of its associated account.
    @Param :      List of Cases being updated(Trigger.new).
    @Return:      Void.
    **/
    public static void putAccountAddressInCase(List<Case> caseList){
        map<ID, Account> accountIdMap = new map<ID, Account>();
        List<id> accountIdList = new List<id>();
        List<Account> accountList = new List<Account>();
        List<Case> case1List = new List<Case>();
        
        if(caseList != null && !caseList.isEmpty())
        for(Case currCaseRec : caseList)
        {
            if(currCaseRec.Ship_To_Consumer__c == true && currCaseRec.AccountId != null){
                accountIdList.add(currCaseRec.AccountID);
                case1List.add(currCaseRec);
            }
        }   
        if(accountIdList != null && !accountIdList.isEmpty()){
            accountList = B2C_AccountDAO.getAccountForCase(accountIdList);
            for(account acc: accountList){
                accountIdMap.put(acc.id, acc);
            }
        }
        for(Case cases: case1List){
            if (accountIdMap.get(cases.AccountID)!=null)

            {
                    Account acc = accountIdMap.get(cases.AccountID);
                    cases.Street_Address__c = acc.PersonOtherStreet;
                    if(acc.PersonOtherStreet != null && acc.PersonOtherStreet!= '')
                    {
                    cases.Street_Address__c = acc.PersonOtherStreet;
                    }
                    if(acc.PersonOtherCity!= null && acc.PersonOtherCity!= '')
                    {
                    cases.City__c = acc.PersonOtherCity;
                    }
                    if(acc.PersonOtherCountryCode!= null && acc.PersonOtherCountryCode!= '')
                    {
                    cases.Ship_To_Country__c = acc.PersonOtherCountry;
                    }
                    if(acc.PersonOtherStateCode!= null && acc.PersonOtherStateCode!= '')
                    {
                    cases.State__c = acc.PersonOtherState;
                    }
                    if(acc.PersonOtherPostalCode!= null && acc.PersonOtherPostalCode!= '')
                    {
                    cases.Zip_Code__c = acc.PersonOtherPostalCode;
                    }
                    //cases.Ship_To_Consumer__c = false;
                    
                }
            }
        }
        
  /**
    @Description: Updates currency  field on Case based on the country field
    @Param :      List of Cases being updated(Trigger.new).
    @Return:      Void.
    **/
    public static void updateCurrency(List<Case> csList){
        map<string,B2C_CountrySettings__c> countryCurrencyMap = B2C_CountrySettings__c.getall();
        set<id> accountidset = new set<id>();
        
        for(case cs: cslist){
            if(cs.Workshop__c != null){
                accountidset.add(cs.Workshop__c);               
            }
        }
        /* Missing SR : Snehal Raut : 05-12-19 : Added query limit 50k */
        map<id,account> accountMap = new map<id,Account>([select id,billingcountrycode from account where id in: accountidset limit 50000]);
        for(case cs:csList){
            if(cs.Workshop__c != null && accountMap.containskey(cs.Workshop__c) &&  accountmap.get(cs.Workshop__c).billingcountrycode != null){
                string billingcountrycode = accountmap.get(cs.Workshop__c).billingcountrycode;
                if(countryCurrencyMap.containskey(billingcountrycode)){
                    cs.Currency_Code__c = countryCurrencyMap.get(billingcountrycode).Default_Currency__c;
                    cs.Standard_Exchange__c = countryCurrencyMap.get(billingcountrycode).Automated_Repl_Order__c;
                }
            }
        } 
        
    }

/**
    @Description: Copies the address from Service Contract to Case
    @Return:      Void. 
    @Author:      Kunal Mannan
    @LastModified: 23/9/2015
**/
    /* Missing SR Number : Aarti Jagtap : copyAddressfromSrvCon
        1.for the argument lstCase, now Managed Service record type filtered case list will be passed
        2.Removing / commenting debug statement which in for line : 157
        2.Commenting schema describe calls(line 170) as we are already passing Managed Service record type filtered case list
        3.Removeing/commenting recordType if, line 173, 201       
    */
    /*public static void copyAddressfromSrvCon(List<Case> lstCase){
    
        map<ID, ServiceContract> SerConIdMap = new map<ID, ServiceContract>();
        Set<id> ServiceContractIdList = new Set<id>();
        List<ServiceContract> ServiceContractLst= new List<ServiceContract>();
        List<Case> caseList = new List<Case>();
        
        if(lstCase != null && !lstCase.isEmpty())
        for(Case currCaseRec : lstCase)
        {
        if(currCaseRec.Service_Contract__c != null){
                ServiceContractIdList.add(currCaseRec.Service_Contract__c);
                //system.debug('ServiceContractIdList' + ServiceContractIdList);
                caseList.add(currCaseRec);
            }
         }
        if(ServiceContractIdList != null && !ServiceContractIdList.isEmpty()){
            ServiceContractLst = B2C_ServiceContractDAO.getServiceContract(ServiceContractIdList);
            for(ServiceContract srvCon: ServiceContractLst){
            if(SerConIdMap != null || !SerConIdMap.isEmpty()){
                SerConIdMap.put(srvCon.id, srvCon);
                }
            } 
        }
        
        //Id strRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(Label.Case_RecordType).getRecordTypeId();
        
        for(Case cases : caseList){
        //if(cases.RecordTypeId  == strRecordTypeId ){
        if (SerConIdMap.get(cases.Service_Contract__c)!=null)
            {
            if(SerConIdMap.get(cases.Service_Contract__c).Address_status_1__c == Label.Picklist_Active && SerConIdMap.get(cases.Service_Contract__c).Address_status_2__c != Label.Picklist_Active)
                   {
                    cases.SFM_City__c = SerConIdMap.get(cases.Service_Contract__c).City_1__c;
                    cases.SFM_Facility_Name__c = SerConIdMap.get(cases.Service_Contract__c).Complex_Facility_Name_1__c;
                    cases.SFM_Township__c = SerConIdMap.get(cases.Service_Contract__c).Township_Borough_Municipality_1__c;
                    cases.SFM_Street__c = SerConIdMap.get(cases.Service_Contract__c).Street_1__c;
                    cases.SFM_Country__c = SerConIdMap.get(cases.Service_Contract__c).Country_1__c;
                    cases.SFM_State__c= SerConIdMap.get(cases.Service_Contract__c).State_1__c;
                    cases.SFM_Zip__c = SerConIdMap.get(cases.Service_Contract__c).Zip_1__c;
                    cases.Program__c = SerConIdMap.get(cases.Service_Contract__c).Program__c;                  
                    cases.Home_Phone__c = SerConIdMap.get(cases.Service_Contract__c).Home_Phone_1__c;
                    }
            else
                    {
                    cases.SFM_City__c = SerConIdMap.get(cases.Service_Contract__c).City_2__c;
                    cases.SFM_Facility_Name__c = SerConIdMap.get(cases.Service_Contract__c).Complex_Facility_Name_2__c;
                    cases.SFM_Township__c = SerConIdMap.get(cases.Service_Contract__c).Township_Borough_Municipality_2__c;
                    cases.SFM_Street__c = SerConIdMap.get(cases.Service_Contract__c).Street_2__c;
                    cases.SFM_Country__c = SerConIdMap.get(cases.Service_Contract__c).Country_2__c;
                    cases.SFM_State__c= SerConIdMap.get(cases.Service_Contract__c).State_2__c;
                    cases.SFM_Zip__c = SerConIdMap.get(cases.Service_Contract__c).Zip_2__c;
                    cases.Program__c = SerConIdMap.get(cases.Service_Contract__c).Program__c;                 
                    cases.Home_Phone__c = SerConIdMap.get(cases.Service_Contract__c).Home_Phone_2__c;
                    }
            }
          //}
        }
      
    }*/
}