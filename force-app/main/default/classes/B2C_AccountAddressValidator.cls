/*ClassName: B2C_AccountAddressValidator
Description:This is a class to validate the account addresses.
Author: Subhrajyoti
@Last Modified: 24/08/2015*

@ Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
6     05/24/2016  Yogesh Randive        Added dynamicFieldsForRMA() method in class, This mehtod will get call from 
B2C_AccountTrigger So that dynamic fields required for RMA link will store to 
RMA_DynamicFields__c field on Case object. 
7     11/2/2021  Anustup Biswal        Optimized for Apex CPU time limit error adding future call. 
8     25/02/2021  Prashant Chordia      Commented and removed RMA_DynamicFields__c before recreation of field so it impact is nowhere(Will remove comments once completed)
9	  24/08/2021  Abhinaba Poddar	US1520830:Updated the filter of: Service_Status__c != 'Cancel' to allow Address updates from Account to Service Contract
10   2/08/2022   Neha Wakchaware  US2153992: Added recordtypeid field in the query for caselist (line 112)
11	  14/08/2024	   Vedha S  		  US3312762	PIL: Increase the length of the field: RMA_DynamicFields__c of Case object
*/

public with sharing class B2C_AccountAddressValidator
{
    //US152428: Street name and House Number 
    public static void validateaddress()
    {
        for(Account acc:(List<Account>)Trigger.New)
        {
            /* 2809874 if(Trigger.IsInsert)
{
acc.TempHomeSplitCheck__c = false;
acc.TempBillingSplitCheck__c = false;
acc.TempMailingSplitCheck__c = false;
acc.TempShippingSplitCheck__c = false;
}*/
            if(Trigger.IsUpdate)
            {
                // Get the old Snapshot
                Account oldacc = (Account)Trigger.oldMap.get(acc.Id);
                //Home street and house number
                if(acc.TempHomeSplitCheck__c == false)
                {
                    if(acc.PersonOtherStreet != null && acc.PersonOtherStreet != oldacc.PersonOtherStreet)
                    {
                        acc.Home_Street__c = '';
                        acc.Home_House_Number__c = '';
                        acc.Validated_Home_Address__c = false;
                    }
                }
                acc.TempHomeSplitCheck__c = false;
                //Billing Street and House Number
                if(acc.TempBillingSplitCheck__c == false)
                {
                    if(acc.BillingStreet != null && acc.BillingStreet != oldacc.BillingStreet)
                    {
                        acc.Billing_Street__c = '';
                        acc.Billing_House_Number__c = '';
                        acc.Validated_Billing_Address__c = false;
                    }
                }
                acc.TempBillingSplitCheck__c = false;
                //Shipping Street and House Number
                if(acc.TempShippingSplitCheck__c == false)
                {
                    if(acc.ShippingStreet != null && acc.ShippingStreet != oldacc.ShippingStreet)
                    {
                        acc.Shipping_Street__c = '';
                        acc.Shipping_House_Number__c = '';
                        acc.Validated_Shipping_Address__c = false;
                    }
                }
                acc.TempShippingSplitCheck__c = false;
                //Mailing Street and House Number
                if(acc.TempMailingSplitCheck__c == false)
                {
                    if(acc.PersonMailingStreet != null && acc.PersonMailingStreet != oldacc.PersonMailingStreet)
                    {
                        acc.Mailing_Street__c = '';
                        acc.Mailing_House_Number__c = '';
                        acc.Validated_Mailing_Address__c = false;
                    }
                }
                acc.TempMailingSplitCheck__c = false;
            }
        }
    }
    
    //Start - Yogesh Randive - Rally Id: US135159 
    
    public static void dynamicFieldsForRMA (List<Account> newAccountList,Map<Id,Account> newMapAccountMap, Map<Id,Account> oldMapAccountMap )
    {    
        
        List<Account> accountList = new List<Account>();
        List <case> caseList =  new List<Case>();          
        for(Account a: newAccountList)
        {
            if (a.IsPersonAccount == true && (a.PersonOtherStreet != oldMapAccountMap.get(a.id).PersonOtherStreet ||
                                              a.PersonOtherCity != oldMapAccountMap.get(a.id).PersonOtherCity ||
                                              a.PersonOtherStateCode != oldMapAccountMap.get(a.id).PersonOtherStateCode ||
                                              a.PersonOtherPostalCode != oldMapAccountMap.get(a.id).PersonOtherPostalCode ||
                                              a.PersonOtherCountryCode != oldMapAccountMap.get(a.id).PersonOtherCountryCode ||
                                              a.PersonMobilePhone!= oldMapAccountMap.get(a.id).PersonMobilePhone||
                                              a.PersonEmail!= oldMapAccountMap.get(a.id).PersonEmail ||
                                              a.Email_Address__c!= oldMapAccountMap.get(a.id).Email_Address__c ||
                                              a.Home_Complex_Facility_Name__pc!= oldMapAccountMap.get(a.id).Home_Complex_Facility_Name__pc))
            {
                accountList.add(a);
            }   
            
        }
        /* Missing SR : Snehal Raut : Added query limit 50k in below query*/
        //status check added on query---Person Account Update bug--Anustup
        
        //US2153992: Added recordtypeid field in the query
        //      ADdd RecordType in the filter of SOQL 2809874
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        caseList = [SELECT Id, AccountId,  RecordtypeId,RMA_DynamicFields__c,Casenumber FROM Case 
                    WHERE  status!='Closed' AND AccountId IN :accountList 
                    AND RecordTypeId =: caseRecordTypeId limit 50000];
        
        Map<Id,List<Case>>accountCaseMap = new Map<Id,List<Case>>();
        for(Case c: caseList){
            if(accountCaseMap.containsKey(c.AccountId)) {
                accountCaseMap.get(c.AccountId).add(c);
            } else{
                accountCaseMap.put(c.AccountId,new List<Case>());
                accountCaseMap.get(c.AccountId).add(c);
            }
        }
        String jsonstring = json.serialize(accountCaseMap);
        String jsonnewMapAccountMap = json.serialize(newMapAccountMap);
        //Below code is moved to B2C_Future_Utility.futuredynamicFieldsForRMA(jsonstring,jsonnewMapAccountMap);
        if(System.isFuture() == false && System.isBatch() == false){
            B2C_Future_Utility.futuredynamicFieldsForRMA(jsonstring,jsonnewMapAccountMap);
            /**********Anustup---optimized for CPU time limit Exception 29/1/2021*/
        }
        else
        {
            List<Case> casesToUpdate = new List<Case>();
            for(Id aId : accountCaseMap.keySet()){
                Account acc= newMapAccountMap.get(aId);
                for(Case c: accountCaseMap.get(aId)){
                    // system.debug('case c+++++++'+c);
                    c.RMA_DynamicFields__c ='-';
                    //check added to run the code only for 'Product' record type as it is used for PH only - as confirmed by Dhruv Gupta //Bug-1200357
                    casesToUpdate.add(B2C_FraudComsumerAlertService.updateDynamicField(acc,c, true)); //US3312762                      
                    // casesToUpdate .add(c);                     
                }
            }
            if(casesToUpdate.size() > 0){
                try {
                    update casesToUpdate;
                } catch(Exception e){
					system.debug('exception'+e.getMessage());
                }
            }
        }
        /* end optimize*/
        
    }
    
    
    //End - Yogesh Randive - Rally Id: US135159 
    
    // Phone Information population on Service Contract
    
    // US227950 : To update only last 10 digits of phone number to Service Contract : Modified by Anjali
    
    //Subhro- Updated the address information from account to Service contract when the IS Active Address is checked
    
    public static void populatePhoneInfoOnSCs(List <Account> listNewAccounts, map<Id, Account> mapOldAcc)
    {
        list <Id> listAccountIds = new List<Id>();
        List<ServiceContract> listSCToUpdate = new List<ServiceContract>();
        Map<Id,Account> mapAccounts = new Map<Id,Account>();
        
        try{
            for(Account acc : listNewAccounts){
                if((acc.Home_Phone_Status__pc != mapOldAcc.get(acc.Id).Home_Phone_Status__pc)||(acc.Mobile_Phone_Status__pc != mapOldAcc.get(acc.Id).Mobile_Phone_Status__pc) ||
                   (acc.Other_Phone_Status__pc != mapOldAcc.get(acc.Id).Other_Phone_Status__pc)||(acc.PersonHomePhone != mapOldAcc.get(acc.Id).PersonHomePhone) ||
                   (acc.PersonMobilePhone != mapOldAcc.get(acc.Id).PersonMobilePhone)||(acc.PersonOtherPhone != mapOldAcc.get(acc.Id).PersonOtherPhone) ||
                   (acc.Phone_Type__pc != mapOldAcc.get(acc.Id).Phone_Type__pc)){
                       listAccountIds.add(acc.Id);
                       mapAccounts.put(acc.Id, acc);
                   }
                if(listAccountIds == null || listAccountIds.ISEmpty())
                {
                    if(acc.Is_Active_Home_Address__c && ((acc.Is_Active_Home_Address__c != mapOldAcc.get(acc.Id).Is_Active_Home_Address__c || acc.personothercity != mapOldAcc.get(acc.Id).personothercity) || (acc.personothercountry != mapOldAcc.get(acc.Id).personothercountry) || (acc.personotherstreet != mapOldAcc.get(acc.Id).personotherstreet) ||
                                                         (acc.personotherstatecode != mapOldAcc.get(acc.Id).personotherstatecode) || (acc.personotherpostalcode != mapOldAcc.get(acc.Id).personotherpostalcode) || (acc.Township_Borough_Municipality__c != mapOldAcc.get(acc.Id).Township_Borough_Municipality__c) ||
                                                         (acc.Home_Complex_Facility_Name__pc != mapOldAcc.get(acc.Id).Home_Complex_Facility_Name__pc) || (acc.County__c != mapOldAcc.get(acc.Id).County__c)))
                    {
                        listAccountIds.add(acc.Id);
                        mapAccounts.put(acc.Id, acc);
                    }
                    else if(acc.Is_Active_Shipping_Address__c && ((acc.Is_Active_Shipping_Address__c != mapOldAcc.get(acc.Id).Is_Active_Shipping_Address__c || acc.shippingcity != mapOldAcc.get(acc.Id).shippingcity) || (acc.shippingcountry != mapOldAcc.get(acc.Id).shippingcountry) || (acc.shippingstreet != mapOldAcc.get(acc.Id).shippingstreet) ||
                                                                  (acc.shippingstatecode != mapOldAcc.get(acc.Id).shippingstatecode) || (acc.shippingpostalcode != mapOldAcc.get(acc.Id).shippingpostalcode) || (acc.Shipping_Township_Borough_Municipality__c != mapOldAcc.get(acc.Id).Shipping_Township_Borough_Municipality__c ) ||
                                                                  (acc.Shipping_Complex_Facility_Number__pc != mapOldAcc.get(acc.Id).Shipping_Complex_Facility_Number__pc)))
                    {
                        listAccountIds.add(acc.Id);
                        mapAccounts.put(acc.Id, acc);
                    }
                    else if(acc.Is_Active_Alternate_Address__c && ((acc.Is_Active_Alternate_Address__c != mapOldAcc.get(acc.Id).Is_Active_Alternate_Address__c || acc.Alternate_City__c!= mapOldAcc.get(acc.Id).Alternate_City__c) || (acc.Alternate_Country__c != mapOldAcc.get(acc.Id).Alternate_Country__c) || (acc.Alternate_Street__c != mapOldAcc.get(acc.Id).Alternate_Street__c) ||
                                                                   (acc.Alternate_State__c != mapOldAcc.get(acc.Id).Alternate_State__c) || (acc.Alternate_Zip_Postal_Code__c != mapOldAcc.get(acc.Id).Alternate_Zip_Postal_Code__c) || (acc.Alternate_Township_Borough_Municipality__c != mapOldAcc.get(acc.Id).Alternate_Township_Borough_Municipality__c ) ||
                                                                   (acc.Alternate_Complex_Facility_Name__c != mapOldAcc.get(acc.Id).Alternate_Complex_Facility_Name__c) || (acc.Alternate_House_Number__c != mapOldAcc.get(acc.Id).Alternate_House_Number__c) || (acc.Alternate_County__c != mapOldAcc.get(acc.Id).Alternate_County__c)))
                    {
                        listAccountIds.add(acc.Id);
                        mapAccounts.put(acc.Id, acc);
                    }
                }
            }
            /* Missing SR : Snehal Raut : 04-12-19 : Added query limit 50k to below query */
            //List<ServiceContract> relatedServContracts = [SELECT Id, County_1__c, City_1__c, Complex_Facility_Name_1__c, Country_1__c, State_1__c, Street_1__c, Township_Borough_Municipality_1__c, Zip_1__c, AccountId, Additional_Phone_1__c,Additional_phone_status_1__c,Cellular_Phone_1__c,Cellular_Phone_status_1__c,Home_Phone_1__c,Home_Phone_status_1__c,Phone_Type_1__c FROM ServiceContract WHERE AccountId IN : listAccountIds AND Service_Status__c != 'Cancel' limit 50000];
            List<ServiceContract> relatedServContracts = [SELECT Id, County_1__c, City_1__c, Complex_Facility_Name_1__c, Country_1__c, State_1__c, Street_1__c, Township_Borough_Municipality_1__c, Zip_1__c, AccountId, Additional_Phone_1__c,Additional_phone_status_1__c,Cellular_Phone_1__c,Cellular_Phone_status_1__c,Home_Phone_1__c,Home_Phone_status_1__c,Phone_Type_1__c FROM ServiceContract WHERE AccountId IN : listAccountIds limit 50000];	//US1520830:Updated above SOQL to this SOQL
            Map<Id, List<ServiceContract>> mapAccSC = new Map <Id,List<ServiceContract>>();
            for(ServiceContract sc : relatedServContracts)
            {
                if(mapAccSC.containsKey(sc.AccountId)){
                    mapAccSC.get(sc.accountId).add(sc);
                }
                else{
                    mapAccSC.put(sc.accountId, new List<ServiceContract>());
                    mapAccSC.get(sc.accountId).add(sc);
                }
            }
            for(Id accId : listAccountIds){
                
                Account currAcc= mapAccounts.get(accId);
                
                if(mapAccSC.containsKey(accId)){
                    for(ServiceContract sc : mapAccSC.get(accId))
                    {
                        
                        //Mapping of Phone fields
                        sc.Home_Phone_status_1__c = currAcc.Home_Phone_Status__pc;
                        sc.Cellular_Phone_status_1__c = currAcc.Mobile_Phone_Status__pc;
                        sc.Additional_phone_status_1__c = currAcc.Other_Phone_Status__pc;
                        if(currAcc.PersonHomePhone != null)
                        {
                            String s = currAcc.PersonHomePhone.replaceAll('[^0-9]', '');
                            sc.Home_Phone_1__c = s.right(10);
                        }
                        if(currAcc.PersonMobilePhone != null)
                        {
                            String s = currAcc.PersonMobilePhone.replaceAll('[^0-9]', '');
                            sc.Cellular_Phone_1__c = s.right(10);
                        }
                        if(currAcc.PersonOtherPhone != null)
                        {
                            String s = currAcc.PersonOtherPhone.replaceAll('[^0-9]', '');
                            sc.Additional_Phone_1__c = s.right(10);
                        }
                        
                        sc.Phone_Type_1__c = currAcc.Phone_Type__pc;
                        
                        //mapping of address
                        if(currAcc.Is_Active_Home_Address__c)
                        { 
                            sc.City_1__c = currAcc.personothercity;
                            sc.Complex_Facility_Name_1__c = currAcc.Home_Complex_Facility_Name__pc;
                            sc.Country_1__c = currAcc.personothercountry; 
                            sc.State_1__c = currAcc.personotherstatecode; 
                            sc.Street_1__c = currAcc.personotherstreet; 
                            sc.Township_Borough_Municipality_1__c = currAcc.Township_Borough_Municipality__c;
                            sc.Zip_1__c = currAcc.personotherpostalcode;
                            sc.County_1__c= currAcc.County__c;
                        }
                        else if(currAcc.Is_Active_Shipping_Address__c)
                        { 
                            sc.City_1__c = currAcc.shippingcity;
                            sc.Complex_Facility_Name_1__c = currAcc.Shipping_Complex_Facility_Number__pc;
                            sc.Country_1__c = currAcc.shippingcountry; 
                            sc.State_1__c = currAcc.shippingstatecode; 
                            sc.Street_1__c = currAcc.shippingstreet; 
                            sc.Township_Borough_Municipality_1__c = currAcc.Shipping_Township_Borough_Municipality__c;
                            sc.Zip_1__c = currAcc.shippingpostalcode;
                            sc.County_1__c = '';
                        }      
                        else if(currAcc.Is_Active_Alternate_Address__c)
                        { 
                            sc.City_1__c = currAcc.Alternate_City__c;
                            sc.Complex_Facility_Name_1__c = currAcc.Alternate_Complex_Facility_Name__c;
                            sc.Country_1__c = currAcc.Alternate_Country__c; 
                            sc.State_1__c = currAcc.Alternate_State__c; 
                            sc.Street_1__c = currAcc.Alternate_House_Number__c+' '+currAcc.Alternate_Street__c; 
                            sc.Township_Borough_Municipality_1__c = currAcc.Alternate_Township_Borough_Municipality__c;
                            sc.Zip_1__c = currAcc.Alternate_Zip_Postal_Code__c;
                            sc.County_1__c = currAcc.Alternate_County__c;
                        }        
                        
                        listSCToUpdate.add(sc);
                    }
                }
            }
            if(listSCToUpdate.size()>0)
            {
                if (listSCToUpdate.size() + Limits.getDMLRows() > Limits.getLimitDMLRows()) {
                    System.debug('Need to stop processing to avoid hitting a governor limit. Too many related Service Contracts to update in this trigger');
                    System.debug('Trying to update ' + listSCToUpdate.size() + ' Serv ice Contracts but governor limits will only allow ' + Limits.getLimitDMLRows());
                    for (Account a : listNewAccounts) {
                        a.addError('You are attempting to update too many accounts at once. Please try again with fewer accounts.');
                    }
                }
                else
                    update listSCToUpdate;
            }
        }Catch(DmlException e){
            
            system.debug('DML operation on Service Contract failed' + e);
            
        }
    }
    
}