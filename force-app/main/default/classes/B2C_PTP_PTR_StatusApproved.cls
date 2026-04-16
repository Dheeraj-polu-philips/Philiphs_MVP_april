global class B2C_PTP_PTR_StatusApproved {
    
    //Custom exception class to throw exceptions
    Global class errorClassException extends Exception{}
    
    //US210687
    //Method to check if the PTR record is Approved, if yes create a Community user with regards to the relavant
    //person account if and only if there is no other existing community user for that personal account.
    //Modified by Mehaboob Arshiya - 08-Aug-2025 - US3776763 - ApexGuruFix - soql_without_where_clause_or_limit_statement line 41
    
    public  static void statusApproved(List<Product_Test_Registration__c> productTestRegList){
        System.debug('==statusApproved=='+UserInfo.getFirstName());
        Set<ID> PtestRegIds = new Set<ID>();
        Set<ID> PtestAccIds = new Set<ID>();
        User userObj;
        List<User> UserList = new List<User>();
        List<Account> PtestAccList = new List<Account>();
        Map<String,String> MapofLanguageLocale = new Map<String,String>();
        Map<Id, List<Product_Test_Registration__c>> ptrRecordToPtrListMap = new Map<Id, List<Product_Test_Registration__c>>();
        try{ 
            for (Product_Test_Registration__c ptestreg : productTestRegList) {
                Product_Test_Registration__c oldptestreg = (Product_Test_Registration__c)Trigger.oldMap.get(ptestreg.Id);
                if (oldptestreg.Status__c <> ptestreg.Status__c) {
                    if (ptestreg.Status__c== 'Approved' && ptestreg.Person_Account__c!= null) {
                        PtestRegIds.add(ptestreg.ID);
                        PtestAccIds.add(ptestreg.Person_Account__c);
                    }
                }
            }
            List<Locale__c> LstLocale = [Select Id,Loacle_ID__c,SFDC_Language_Id__c from Locale__c];
            for(Locale__c loc: LstLocale)
            {
                MapofLanguageLocale.put(loc.Loacle_ID__c,loc.SFDC_Language_Id__c );
            }
            System.debug('==PtestAccIds1=='+PtestAccIds);
            if (PtestAccIds!= null){
                System.debug('==PtestAccIds2=='+PtestAccIds);
                
                
                Id profileId =  [SELECT Id FROM Profile WHERE Name='Customer Community Login Profile'].Id; 
                List<Account> accUsrList=[select id,PersonContactId,PersonEmail,FirstName,PTP_Approved_User__c,LastName,UUID__c,Locale__c,Language__c,
                                          (select id,AccountID,IsActive from Users WHERE IsActive = True) 
                                          from Account where Id IN: PtestAccIds];
                system.debug ('----AccountList' + accUsrList);
                List<Account> AccUpdate= new List<Account>();
                for(Account perAcc  :accUsrList){
                    if(!perAcc.PTP_Approved_User__c)
                    {
                        Account a = new Account(Id=perAcc.Id,PTP_Approved_User__c=true);
                        AccUpdate.add(a);
                    }
                    if(perAcc.users !=null && perAcc.users.size() > 0 )
                    {
                        // Goes into if to user inactive or active if inactive make it active @ Rahul Sharma
                        if(perAcc.users[0].IsActive== false)
                        {
                            System.debug('==IsActive=false');
                            updateSFUser(perAcc.users[0].Id);
                        }
                        else
                        {
                            system.debug ('----Do nothing' + perAcc.users);
                        }
                    }
                    else{
                        //  Id profileId =  [SELECT Id FROM Profile WHERE Name='Customer Community Login Profile'].Id;
                        // PtestAccList = [select id,PersonContactId,PersonEmail,FirstName,LastName,UUID__c,Locale__c,Language__c from Account where Id in:PtestAccIds];
                        // for (Account perAcc  : PtestAccList{
                        System.debug('==in else');
                        String language;
                        userObj = new User();
                        userObj.ContactId=perAcc.PersonContactId; 
                        userObj.username=perAcc.PersonEmail+'.community'; 
                        userObj.firstname=perAcc.FirstName; 
                        userObj.lastname=perAcc.LastName; 
                        userObj.email=perAcc.PersonEmail; 
                        if(perAcc.FirstName != null && perAcc.LastName != null && perAcc.FirstName !='FirstNameUnavailable' && perAcc.LastName!='LastNameUnavailable'){
                            userObj.communityNickname = perAcc.FirstName+'.'+perAcc.LastName + '.'+System.now();
                            if(userObj.communityNickname.length() > 39){
                                userObj.communityNickname =  userObj.communityNickname.left(39);
                            }
                        }
                        else{
                            userObj.communityNickname = perAcc.LastName + '.'+System.now();
                            if(userObj.communityNickname.length() > 39){
                                userObj.communityNickname =  userObj.communityNickname.left(39);
                            }
                        }
                        if(perAcc.FirstName != null && perAcc.FirstName.length() > 2 && perAcc.LastName.length() > 2 && perAcc.LastName != null){
                            userObj.alias = string.valueof(perAcc.FirstName.substring(0,2) + perAcc.LastName.substring(0,2));
                        } 
                        
                        else if(perAcc.LastName != null && perAcc.LastName.length() > 2){
                            userObj.alias = string.valueof(perAcc.LastName.substring(0,2));
                        }
                        else {
                            userObj.alias = perAcc.LastName;
                        }
                        userObj.Isactive=true;
                        userObj.FederationIdentifier=perAcc.UUID__c;
                        userObj.emailencodingkey='UTF-8';
                        userObj.profileid =profileId;
                        userObj.timezonesidkey='America/Los_Angeles';
                        if(perAcc.Locale__c== NULL || perAcc.Locale__c == ''){
                            userObj.languagelocalekey='en_US';
                            userObj.localesidkey='en_US';
                        }
                        /* # - 
20-Feb-2018, by Sahil Gupta
Description - This block of code is added to support community User creation when PTR(belongs on en_SA) status changes to APPROVED.
*/  
                        //Changing user creation of en_SA locale to have language code as cy from ar_SA @Rahul Sharma US292967
                        else if(perAcc.Locale__c== 'en_SA'){
                            userObj.languagelocalekey='cy';      
                            userObj.localesidkey='cy_GB'; 
                            userObj.Locale__c = perAcc.Locale__c;   
                        }
                        //Changing user langauge code to redirect to correct URL 
                        else if(perAcc.Locale__c== 'es_CL'){
                            userObj.languagelocalekey='es_CL';      
                            userObj.localesidkey=perAcc.Locale__c;    
                        }
                        //Changing user langauge code to redirect to correct URL US47843 @Rahul Sharma
                        else if(perAcc.Locale__c == 'ar_RW'){
                            userObj.languagelocalekey='ar_SA';      
                            userObj.localesidkey='ar_SA';  
                            userObj.Locale__c = perAcc.Locale__c;  
                        }
                        else if(perAcc.Locale__c == 'en_AE'){
                            userObj.languagelocalekey='cy';      
                            userObj.localesidkey='cy_GB'; 
                            userObj.Locale__c = perAcc.Locale__c;  
                        }
                        else if(perAcc.Locale__c == 'id_ID'){
                            userObj.languagelocalekey='in';      
                            userObj.localesidkey='in_ID'; 
                            userObj.Locale__c = perAcc.Locale__c;  
                        } 
                        //Change starts US630336
                        
                        // Egypt
                        else if(perAcc.Locale__c == 'en_EG'){
                            userObj.languagelocalekey='en_US';      
                            userObj.localesidkey='xh_ZA'; 
                            userObj.Locale__c = perAcc.Locale__c;  
                        }
                        //Kenya
                        else if(perAcc.Locale__c == 'en_KE'){
                            userObj.languagelocalekey='en_US';      
                            userObj.localesidkey='en_KE'; 
                            userObj.Locale__c = perAcc.Locale__c;  
                        }
                        //Change ends US630336
                        else{
                            
                            language = MapofLanguageLocale.get(perAcc.Locale__c);
                            userObj.languagelocalekey=language;
                            userObj.localesidkey=perAcc.Locale__c;
                        }
                        System.debug('==userObj');
                        UserList.add(userObj); 
                        
                    }
                    
                    system.debug ('----finallist1' + UserList);
                }
                system.debug ('----finallist2' + UserList);
                if(UserList!=null && UserList.size() > 0) {   
                    insert UserList;
                }
                
                if(AccUpdate!=null && AccUpdate.size() > 0) 
                {   
                    update AccUpdate;
                }
            }
            
        } 
        Catch(dmlException de){
            system.debug('-----dmlException'+de);
            if(de.getDmlType(0)==StatusCode.LICENSE_LIMIT_EXCEEDED){
                Throw new errorClassException('Community User based licenses have run out!!.Please contact System Administrator to purchase new licenses');
            }
        }
    }
    /* Description : Upadte sf user when it is in inactive state
US:US291290
Author: Rahul Sharma
*/ 
    @future
    public  static void UpdateSfUser(Id userId){
        
        User usrObj=[Select Id,AccountID,IsActive from User where Id =: userId];
        if(usrObj.IsActive == false)
        {
            usrObj.IsActive = true;
            
            try{
                update usrObj;
            }
            Catch(Exception e){system.debug(e);}
        }
    }
    
    // End od change done as per US291290
    
}   //class ends