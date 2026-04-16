/*===================================================================================
* Class :          	B2C_OneContactAccountSearch 
* Version :         1.0
* Description :     Webservice class for i3 pure-connect and Genesys call center. 
* Iteration :       1
* Date Modified             Modified By             Description of the update
* 01-06-2021				Deepanshu/Srijan		Modified condition for the new Genesys implementation which requires an email id instead of Code1 - Deepanshu Soni
Modified this class as a part of US 2585336 : PIL : Technical Debt - List has no rows-- added  empty check whereever needed and changed  Case latestOpenCase & Case ambassadorAgent to List<Case> and List<User>
==================================================================================*/
global class B2C_OneContactAccountSearch {
    
    global class OneContactWrapperObject {
        WebService String IsAccountExistingSFDC;
        WebService String IsAccountExistingJanRain;
        WebService String janRainAccountName;
        WebService String IsCaseOpen;
        WebService String caseId;
        WebService String caseNumber;
        WebService String IsAmbassadorAgent;
        WebService String ambassadorAgentCode1Id;
        WebService String IsProductInfo;
        WebService String ambassadorSkills;
        WebService String webChatSkills;
        WebService String caseRecordTypeID;
        Webservice String janRainAccountId;
        
        
        public OneContactWrapperObject() {
            IsAccountExistingSFDC='0';
            IsAccountExistingJanRain='0';
            janRainAccountName=null;
            IsCaseOpen='0';
            caseId=null;
            caseNumber=null;
            IsAmbassadorAgent='0';
            ambassadorAgentCode1Id=Null;
            IsProductInfo='0';
            ambassadorSkills='NULL';
            webChatSkills='NULL';
            caseRecordTypeID=Null;
            janRainAccountId=Null;
        }
        
    }
    
    WebService Static OneContactWrapperObject getAccountSearch(String InteractionType,String searchParam,String webChatProductCategory) {
        OneContactWrapperObject  sfdcAccount= new OneContactWrapperObject();
        List<Account> Accounts= new List<Account>();
        
        If(Schema.SObjectType.Case.getRecordTypeInfosByName().get(Label.B2C_OC_Product).getRecordTypeId()!=null) {
            sfdcAccount.caseRecordTypeID =Schema.SObjectType.Case.getRecordTypeInfosByName().get(Label.B2C_OC_Product).getRecordTypeId(); 
        }
        
		// US 2585336 : PIL : Technical Debt - List has no rows (Added InteractionType != '',searchParam != '' , webChatProductCategory!= ''  checks)
        //If(InteractionType!=null && searchParam!=null) {
        If(InteractionType!=null && InteractionType != '' && searchParam!=null && searchParam != '' ) {
            Accounts=B2C_OneContact_AccountDAO.getAccountI3serach(InteractionType,searchParam);
            If(InteractionType!=null && searchParam!=null && InteractionType=='chat' && webChatProductCategory!=null && webChatProductCategory!='NULL' && webChatProductCategory!= '') {
              //  Map<string,string> productSkillsMap=new Map<string,string>();
                
                for (B2C_OC_I3Skills__c productSkillList : B2C_OC_I3Skills__c.getAll().values()) {
                  //  productSkillsMap.put(productSkillList.Name,productSkillList.I3Skills__c);
                    if(productSkillList.Name == webChatProductCategory){
                        sfdcAccount.webChatSkills= productSkillList.I3Skills__c;
                        break;
                    }
                }
             
                  /*  If(productSkillsMap.get(webChatProductCategory)!=null) {
                        sfdcAccount.webChatSkills=productSkillsMap.get(webChatProductCategory);
                    }  */
                
                    
            }
        }
        if(Accounts!=null && !Accounts.IsEmpty()) { 
               //if(Accounts.size()==1) {
                   sfdcAccount.IsAccountExistingSFDC='1';
                   sfdcAccount=openCaseProductInfoCheck(sfdcAccount,Accounts);
               //}
               /* 
               else If(Accounts.size()>1) {
                   sfdcAccount.IsAccountExistingSFDC='N';
               }*/
               
        }Else {
            sfdcAccount.IsAccountExistingSFDC='0';
           // If(InteractionType!=null && searchParam!=null && InteractionType=='chat'  && !searchParam.Contains(' ')) { // US 2585336 : PIL : Technical Debt - List has no rows
            If(InteractionType!=null && InteractionType != '' && searchParam!=null && searchParam != '' && InteractionType=='chat'  && !searchParam.Contains(' ')){
                Accounts=B2C_OneContactJanRainSearch.searchJanRain(searchParam);
            }
            if(Accounts!=null && !Accounts.IsEmpty()) {
                    sfdcAccount.IsAccountExistingJanRain='1';
                    if(Accounts[0].id!=null) {
                        sfdcAccount.janRainAccountId=Accounts[0].id;
                        
                    }
                    if(Accounts[0].LastName!=null && Accounts[0].LastName!='') {
                        sfdcAccount.janRainAccountName=Accounts[0].LastName;
                    }
                    if(Accounts[0].FirstName!=null && Accounts[0].FirstName!='') {
                        sfdcAccount.janRainAccountName=sfdcAccount.janRainAccountName+' '+Accounts[0].FirstName;
                    }
                
            }
            
        }
        
        return sfdcAccount;
    }
    
    public static  OneContactWrapperObject openCaseProductInfoCheck(OneContactWrapperObject openCaseProductInfoCheck,List<Account> uniqueExistingAccount) {
       // changed the type of latestOpenCase from Case to List<Case> and For ambassadorAgent from USer to List<User> as a part of US 2585336 : PIL : Technical Debt - List has no rows
        List<Case> latestOpenCase = new List<Case>();
         List<user> ambassadorAgent = new List<user>();
        If(openCaseProductInfoCheck!=null && !uniqueExistingAccount.IsEmpty()) {
            If(uniqueExistingAccount[0].Id!=null) {
                latestOpenCase=B2C_OneContact_CaseDAO.getLastOpenCaseInfo(uniqueExistingAccount[0].Id);
                if(latestOpenCase!=null && !latestOpenCase.isEmpty()) { // added empty check
                    openCaseProductInfoCheck.IsCaseOpen='1';
                    openCaseProductInfoCheck.caseId=latestOpenCase[0].ID;
                    openCaseProductInfoCheck.caseNumber=latestOpenCase[0].CaseNumber;
                    If(latestOpenCase[0].ambassador__c!=null) {
                        openCaseProductInfoCheck.IsAmbassadorAgent='1';
                        ambassadorAgent=B2C_OneContact_CaseDAO.getambassadorAgentInfo(latestOpenCase[0].ambassador__c);
                        if(ambassadorAgent!=null && !ambassadorAgent.isEmpty()) {
                            openCaseProductInfoCheck.IsAmbassadorAgent='1';
                            /*Code Modified for the new Genesys implementation which required an email id instead of Code1 starts - Deepanshu Soni*/
                            List<CallCenter> callcenterCTI = new List<CallCenter>();
                            callcenterCTI = [Select Id, name FROM CallCenter WHERE Id=:ambassadorAgent[0].CallCenterId ];
                            ////code modified- assigned ambassadorAgentCode1Id to UPN_Number__c from email
                            if( !callcenterCTI.isEmpty() && callcenterCTI[0].name.contains('Genesys')){
                                openCaseProductInfoCheck.ambassadorAgentCode1Id=ambassadorAgent[0].UPN_Number__c;    
                            }
                            else{
                                openCaseProductInfoCheck.ambassadorAgentCode1Id=ambassadorAgent[0].FederationIdentifier;
                            }
                            /*Code Modified for the new Genesys implementation which required an email id instead of Code1 ends - Deepanshu Soni*/
                        }
                        
                    }
                    If(latestOpenCase[0].Product__r.Id!=null){
                        openCaseProductInfoCheck.IsProductInfo='1';
                        If(latestOpenCase[0].Product__r.Name!=null) {
                          //  Map<string,string> productSkillsMap=new Map<string,string>();
                            for (B2C_OC_I3Skills__c productSkillList : B2C_OC_I3Skills__c.getAll().values()) {
                              //  productSkillsMap.put(productSkillList.Name,productSkillList.I3Skills__c);
                                if(productSkillList.Name == latestOpenCase[0].Product__r.Category__c ){
                                    openCaseProductInfoCheck.ambassadorSkills= productSkillList.I3Skills__c;
                                    break;
                                }
                            }
                            
                            
                        }
                    }
                }
            }
            
        }
        return openCaseProductInfoCheck;
    }
}