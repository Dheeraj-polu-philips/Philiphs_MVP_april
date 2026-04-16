/*
@ Date Modified             Modified By             Description of the update
23-Apr-2021             Abhinaba Poddar         Updated below methods to fix BUG-1302285
27-Feb-2025				Shrivatsa Sanjeev		SonarQube issue fixes
*/
public without sharing class B2B2C_SharingController{

 Public static void shareAccountdetails(List<ServiceContract> lstSrvcContrct)
    {
     Set<Id> setofProgram = new Set<Id>();
     Set<Id> setofsrvcaccountid = new Set<Id>();
     set<Id> setofaccountId = new set<Id>();
     set<Id> setofContactid = new set<Id>();
     List<ServiceContractshare> lstcontractshare = new List<ServiceContractshare >();
     List<Accountshare> lstaccountshare = new List<Accountshare>();
     Map<Id,Id> mapofProgramandServiceContract = new Map<Id,Id>();
     Map<Id,Id> mapofAccountandServiceContract = new Map<Id,Id>();
     Map<Id,Set<Id>> mapServiceConToAccountHierarchy = new Map<Id,Set<Id>>();
     for(ServiceContract con: lstSrvcContrct)
     {
       setofProgram.add(con.Program__c);
       setofsrvcaccountid.add(con.AccountId);
       mapofProgramandServiceContract.put(con.Id,con.Program__c);
       mapofAccountandServiceContract.put(con.Id,con.AccountId);
     }
     
     List<User> usertype = [Select Id,UserType from User where Id=: userinfo.getUserId() limit 1];
     List<Account> lstAccount = [Select Id,ParentId,Parent.ParentId,Parent.Parent.ParentId from Account where Id in: mapofProgramandServiceContract.values()];
     for(Id serviceConId : mapofProgramandServiceContract.keySet())
     {
         for(Account acc: lstAccount)
         {
           if(usertype[0].usertype != B2B2C_Utility.portalUSerType)
           {
           setofaccountId.add(acc.Id);
           }
           setofaccountId.add(acc.ParentId);
           setofaccountId.add(acc.Parent.ParentId);
           setofaccountId.add(acc.Parent.Parent.ParentId);
           if(mapofProgramandServiceContract.get(serviceConId) == acc.Id){
                                                if(!mapServiceConToAccountHierarchy.containsKey(serviceConId)){
                                                                mapServiceConToAccountHierarchy.put(serviceConId, new Set<Id>());
                                                }
                                                 if(usertype[0].usertype != B2B2C_Utility.portalUSerType)
                                                   {
                                                     mapServiceConToAccountHierarchy.get(serviceConId).add(acc.Id);
                                                   }
                                                mapServiceConToAccountHierarchy.get(serviceConId).add(acc.ParentId);
                                                mapServiceConToAccountHierarchy.get(serviceConId).add(acc.Parent.ParentId);
                                                mapServiceConToAccountHierarchy.get(serviceConId).add(acc.Parent.Parent.ParentId);
                                }
         }
     }
     
     List<Contact> lstContact = [Select Id from Contact where AccountId in:setofaccountId and AccountId != Null];
     for(Contact con : lstContact)
     {
       setofContactid.add(con.Id);
     }
     
     Map<Id,List<Id>> mapofAccountandUser = new Map<Id,List<Id>>();
     List<User> lstUser = [Select Id,AccountId from User where ContactId in: setofContactid and IsActive=:true];
     for(user ualias : lstUser)
     {
       List<Id> userlist = new List<Id>();
           if(mapofaccountanduser.containskey(ualias.AccountId))
           {
             userlist = mapofaccountanduser.get(ualias.AccountId);
             mapofaccountanduser.remove(ualias.AccountId);
             userlist.add(ualias.Id);
             mapofaccountanduser.put(ualias.AccountId,userlist );
           }
           else
           {
             userlist.add(ualias.Id);
             mapofaccountanduser.put(ualias.AccountId,userlist );
           }
     
     }
     
     for(Id con: mapServiceConToAccountHierarchy.keySet())
     {
       Set<Id> perserviceConAccounts = mapServiceConToAccountHierarchy.get(con);
       ID accountId = mapofAccountandServiceContract.get(con);
       if(perserviceConAccounts!= Null)
       {
           for(Id accid: perserviceConAccounts)
           {
             List<Id> lstUsers = mapofaccountanduser.get(accid);
               if(lstUsers != Null)
               {
                   for(Id ualias : lstUsers)
                   {
                       if(ualias != userinfo.getuserid())
                       {
                     ServiceContractshare share = new ServiceContractshare();
                     share.ParentId= con;
                     share.UserOrGroupId= ualias;
                     share.AccessLevel = 'Edit';
                     share.RowCause = Schema.ServiceContractshare.RowCause.Manual;
                     lstcontractshare.add(share);
                     
                     if(accountId != Null)
                     {
                         Accountshare share1 = new Accountshare();
                         share1.AccountId= accountId;
                         share1.UserOrGroupId= ualias;
                         share1.AccountAccessLevel = 'Edit';
                         share1.OpportunityAccessLevel = 'None';
                         share1.RowCause = Schema.Accountshare.RowCause.Manual;
                         lstaccountshare.add(share1);
                         
                     }
                     }
            
                   }
               }    
            }   
        }
     }
     //Insert lstaccountshare;
     //Insert lstcontractshare;
		//BUG-1302285 - Commented above 2 lines and added below code for bug fix:START
	    if(lstaccountshare.size()>0){ 
            try{
                  Insert lstaccountshare;
               }
            Catch(DmlException e){
              system.debug('Exception1 lstaccountshare->'+e.getMessage());
              }
        }
    
        if(lstcontractshare.size()>0){ 
            try{
                  Insert lstcontractshare;
               }
            Catch(DmlException e){
                 system.debug('Exception2 lstcontractshare->'+e.getMessage());
              }
        }
		//BUG-1302285 - Commented above 2 lines and added below code for bug fix:END
    }
    
    Public static void updateshareAccountdetails(List<ServiceContract> lstSrvcContrct)
    {
     Set<Id> setofProgram = new Set<Id>();
     set<Id> setofaccountId = new set<Id>();
     set<Id> setofContactid = new set<Id>();
     set<Id> setofsrvccontractid = new set<Id>();
     set<Id> setofUserid = new set<Id>();
     Set<Id> setofsrvcaccountid = new Set<Id>();
     Set<Id> setoffinaluserid = new Set<Id>();
     Set<Id> setofserviceroleacc = new Set<Id>();
     Set<Id> setofcase = new Set<Id>();
     List<ServiceContractshare> lstcontractshare = new List<ServiceContractshare >();
     List<Accountshare> lstaccountshare = new List<Accountshare>();
     List<AccountShare> lstsrvcroleaccountshare = new List<AccountShare>();
     List<CaseShare> lstCaseshare = new List<CaseShare>();
     
     for(ServiceContract con: lstSrvcContrct)
     {
       setofProgram.add(con.Program__c);
       setofsrvccontractid.add(con.Id);
       setofsrvcaccountid.add(con.AccountId);
     }
     List<Service_Role__c> lstsrvcrole = [Select Id,Person_Account__c,Service_Agreement__c from Service_Role__c where Service_Agreement__c In:setofsrvccontractid ];
     for(Service_role__c srvcrole: lstsrvcrole)
     {
      setofserviceroleacc.add(srvcrole.Person_Account__c);
       
     }
     List<ServiceContractShare> lstContrctshare = [Select UserorGroupId,ParentId from ServiceContractShare where ParentId IN: setofsrvccontractid];
     for(ServiceContractShare share : lstContrctshare )
     {
       setofUserid.add(share.UserorGroupId);
     }
     
     List<Case> casesharelist = [Select Id,CaseNumber,Program__c from Case where Service_Contract__c IN: setofsrvccontractid];
     for(Case casealias : casesharelist )
     {
       setofcase.add(casealias.Id);
     }
     
     List<Account> lstAccount = [Select Id,ParentId,Parent.ParentId,Parent.Parent.ParentId from Account where Id in: setofProgram];
     
     for(Account acc: lstAccount)
     {
       setofaccountId.add(acc.Id);
       setofaccountId.add(acc.ParentId);
       setofaccountId.add(acc.Parent.ParentId);
       setofaccountId.add(acc.Parent.Parent.ParentId);
     }
     
     List<Contact> lstContact = [Select Id from Contact where AccountId in:setofaccountId and AccountId != Null];
     for(Contact con : lstContact)
     {
       setofContactid.add(con.Id);
     }
     
     
     Set<Id> setnewuser = new Set<Id>();
     List<User> lstNewUser = [Select Id from User where ContactId in:setofContactid and IsActive=:true];
     for(User ualias : lstNewUser)
     {
       setnewuser.add(ualias.Id);
     }
     List<Id> lstFinalUser = new List<Id>();
     
     for(Id ualias : setnewuser )
       {
         
        if(!setofUserid.contains(ualias))
        {
          lstFinalUser.add(ualias);
        }
        if(setofUserid.contains(ualias))
        {
          setofUserid.remove(ualias);
        }
       }
     
     for(ServiceContract con: lstSrvcContrct)
     {
       for(Id ualias : lstFinalUser)
       {
           ServiceContractshare share = new ServiceContractshare();
           share.UserOrGroupId= ualias;
           share.ParentId=con.Id;
           share.AccessLevel = 'Edit';
           share.RowCause = Schema.ServiceContractshare.RowCause.Manual;
           lstcontractshare.add(share);
           
           setoffinaluserid.add(ualias);
        }   
       
       
     }
    //BUG-1302285 - Commented above line and added below code for bug fix:START
	    if(lstcontractshare.size()>0){ 
            try{
                  Insert lstcontractshare;
               }
            Catch(DmlException e){
              system.debug('Exception3 lstcontractshare->'+e.getMessage());
              }
        }
		//BUG-1302285 - Commented above line and added below code for bug fix:END
     
     List<ServiceContractShare> contrctShareDelete = [Select UserorGroupId,ParentId from ServiceContractShare
                                                       where ParentId IN: setofsrvccontractid and UserorGroupId IN: setofUserid AND RowCause = 'Manual'];
   //BUG-1302285 - Commented above line and added below code for bug fix:START
	if(contrctShareDelete.size()>0){ 
		try{
			  Delete contrctShareDelete;
		   }
		Catch(DmlException e){
      system.debug('Exception4 contrctShareDelete->'+e.getMessage());
		  }
	}
	//BUG-1302285 - Commented above line and added below code for bug fix:END
     for(Id accalias : setofsrvcaccountid )
     {
       for(Id ualias : lstFinalUser)
       {
         Accountshare share1 = new Accountshare();
         share1.AccountId= accalias;
         share1.UserOrGroupId= ualias;
         share1.AccountAccessLevel = 'Edit';
         share1.OpportunityAccessLevel = 'Read';
         share1.RowCause = Schema.Accountshare.RowCause.Manual;
         lstaccountshare.add(share1);

       }
     
     }
     //Insert lstaccountshare;
	 	//BUG-1302285 - Commented above line and added below code for bug fix:START
	    if(lstaccountshare.size()>0){ 
            try{
                  Insert lstaccountshare;
               }
            Catch(DmlException e){
              system.debug('Exception5 lstaccountshare->'+e.getMessage());
              }
        }
		//BUG-1302285 - Commented above line and added below code for bug fix:END	 
     
     for(Service_Role__c role : lstSrvcRole)
      {
       
        for(Id ualias : lstFinalUser)
       {
         Accountshare share1 = new Accountshare();
          share1.AccountId= role.Person_Account__c;
          share1.UserOrGroupId= ualias;
          share1.AccountAccessLevel = 'Edit';
          share1.OpportunityAccessLevel = 'None';
          share1.RowCause = Schema.Accountshare.RowCause.Manual;
          lstsrvcroleaccountshare.add(share1);
       
        }
      }
      
      //Insert lstsrvcroleaccountshare;
	  //BUG-1302285 - Commented above line and added below code for bug fix:START
	    if(lstsrvcroleaccountshare.size()>0){ 
            try{
                  Insert lstsrvcroleaccountshare;
               }
            Catch(DmlException e){
              system.debug('Exception6 lstsrvcroleaccountshare->'+e.getMessage());
              }
        }
		//BUG-1302285 - Commented above line and added below code for bug fix:END
	
        List<AccountShare> accountShareDelete = [Select UserorGroupId,AccountId from AccountShare where 
                                              (AccountId IN: setofsrvcaccountid OR AccountId IN: setofserviceroleacc)and 
                                              UserorGroupId IN:setofUserid AND RowCause = 'Manual'];
      //Delete accountShareDelete;
		//BUG-1302285 - Commented above line and added below code for bug fix:START
	    if(accountShareDelete.size()>0){ 
            try{
                  Delete accountShareDelete;
               }
            Catch(DmlException e){
              system.debug('Exception7 accountShareDelete->'+e.getMessage());
              }
        }
		//BUG-1302285 - Commented above line and added below code for bug fix:END    
       for(Case casealias : casesharelist )
         {
           for(Id ualias : lstFinalUser )
            {
              Caseshare sharealias = new Caseshare();
              sharealias.CaseId= casealias.Id;
              sharealias.CaseAccessLevel='Edit';
              sharealias.RowCause = Schema.Accountshare.RowCause.Manual;
              sharealias.UserOrGroupId=ualias;
              lstCaseshare.add(sharealias);
            }
         
         }
    //BUG-1302285 - Commented above line and added below code for bug fix:START
	    if(lstCaseshare.size()>0){ 
            try{
                  Insert lstCaseshare;
               }
            Catch(DmlException e){
              system.debug('Exception7 lstCaseshare->'+e.getMessage());
              }
        }
		//BUG-1302285 - Commented above line and added below code for bug fix:END 
	List<CaseShare> caseshare = [Select CaseId from CaseShare where CaseId in: setofcase and UserorGroupId IN:setofUserid AND RowCause = 'Manual'];
      //BUG-1302285 - Commented above line and added below code for bug fix:START
	    if(caseshare.size()>0){ 
            try{
                  Delete caseshare;
               }
            Catch(DmlException e){
              system.debug('Exception8 caseshare->'+e.getMessage());
              }
        }
		//BUG-1302285 - Commented above line and added below code for bug fix:END 	  
     
    }
   
    Public static void shareservicecontact(List<Service_Role__c> lstSrvcRole)
    {
      Set<Id> setofaccountId = new Set<Id>();
      Set<Id> servicecontractset = new Set<Id>();
      Set<Id> setofContactid = new Set<Id>();
      Set<Id> programset= new Set<Id>();
      Map<Id,Id> mapOfRoleAndAccount = new Map<Id,Id>();
      Map<Id,Id> mapofProgramandServiceContract = new Map<Id,Id>();
      Map<Id,Set<Id>> mapServiceConToAccountHierarchy = new Map<Id,Set<Id>>();
      Map<Id,Account> MapofIdandAccount = new Map<Id,Account>();
      List<Accountshare> lstaccountshare = new List<Accountshare>();
      
      for(Service_Role__c role : lstSrvcRole)
      {
       mapOfRoleAndAccount.put(role.Id,role.Person_Account__c);
       servicecontractset.add(role.Service_Agreement__c);
      }
      
      List<Account> acclist = [Select Id,OwnerId from Account where Id in: mapOfRoleAndAccount.values()];
      for(Account acc: acclist)
      {
        MapofIdandAccount.put(acc.Id,acc);
      }
      
      List<ServiceContract> lstSrvcContract = [Select Id,Program__c from ServiceContract where Id IN: servicecontractset];
      for(ServiceContract con : lstSrvcContract )
      {
        programset.add(con.Program__c);
        mapofProgramandServiceContract.put(con.Id,con.Program__c);
      }
      
      List<User> usertype = [Select Id,UserType from User where Id=: userinfo.getUserId() limit 1];
      List<Account> lstAccount = [Select Id,ParentId,Parent.ParentId,Parent.Parent.ParentId,OwnerId  from Account where Id in: mapofProgramandServiceContract.values()];
     
     for(Id serviceConId : mapofProgramandServiceContract.keySet())
     {
         for(Account acc: lstAccount)
         {
           
           if(usertype[0].UserType != B2B2C_Utility.portalUSerType)
           {
            setofaccountId.add(acc.Id);
           } 
           setofaccountId.add(acc.ParentId);
           setofaccountId.add(acc.Parent.ParentId);
           setofaccountId.add(acc.Parent.Parent.ParentId);
           if(mapofProgramandServiceContract.get(serviceConId) == acc.Id){
                                                if(!mapServiceConToAccountHierarchy.containsKey(serviceConId)){
                                                                mapServiceConToAccountHierarchy.put(serviceConId, new Set<Id>());
                                                }
                                                if(usertype[0].UserType != B2B2C_Utility.portalUSerType)
                                               {
                                                 mapServiceConToAccountHierarchy.get(serviceConId).add(acc.Id);

                                               } 
                                                mapServiceConToAccountHierarchy.get(serviceConId).add(acc.ParentId);
                                                mapServiceConToAccountHierarchy.get(serviceConId).add(acc.Parent.ParentId);
                                                mapServiceConToAccountHierarchy.get(serviceConId).add(acc.Parent.Parent.ParentId);
                                }
         }
         
     }
     
     List<Contact> lstContact = [Select Id from Contact where AccountId in:setofaccountId and AccountId != Null];
     for(Contact con : lstContact)
     {
       setofContactid.add(con.Id);
     }
     
     Map<Id,List<Id>> mapofAccountandUser = new Map<Id,List<Id>>();
     List<User> lstUser = [Select Id,AccountId from User where ContactId in:setofContactid and IsActive=:true];
     for(user ualias : lstUser)
     {
       List<Id> userlist = new List<Id>();
           if(mapofaccountanduser.containskey(ualias.AccountId))
           {
             userlist = mapofaccountanduser.get(ualias.AccountId);
             mapofaccountanduser.remove(ualias.AccountId);
             userlist.add(ualias.Id);
             mapofaccountanduser.put(ualias.AccountId,userlist );
           }
           else
           {
             userlist.add(ualias.Id);
             mapofaccountanduser.put(ualias.AccountId,userlist );
           }
     
     }
     
      for(Service_Role__c role : lstSrvcRole)
      {
       
       Set<Id> perserviceConAccounts = mapServiceConToAccountHierarchy.get(role.Service_Agreement__c);
       
       if(perserviceConAccounts!= Null)
       {
           for(Id accid: perserviceConAccounts)
           {
             List<Id> lstUsers = mapofaccountanduser.get(accid);
               if(lstUsers != Null)
               {
                   for(Id ualias : lstUsers)
                   {
                     Accountshare share1 = new Accountshare();
                     Id accountid= mapOfRoleAndAccount.get(role.Id);
                     if(accountid != Null)
                     {
                      Account acc = MapofIdandAccount.get(accountId);
                      if(acc.OwnerId != ualias)
                      {
                      share1.AccountId= accountid ;
                      share1.UserOrGroupId= ualias;
                      share1.AccountAccessLevel = 'Edit';
                      share1.OpportunityAccessLevel = 'None';
                      share1.RowCause = Schema.Accountshare.RowCause.Manual;
                      lstaccountshare.add(share1);
                      

                      }
                     }
                   }  
               }      
            }
        }
      }
      //BUG-1302285 - Commented above line and added below code for bug fix:START
	    if(lstaccountshare.size()>0){ 
            try{
                  Insert lstaccountshare;
               }
            Catch(DmlException e){
              system.debug('Exception9 lstaccountshare->'+e.getMessage()); 
              }
        }
		//BUG-1302285 - Commented above line and added below code for bug fix:END 
    }
    
    Public static void shareCase(List<Case> lstCase)
    {
      
      Set<Id> setofaccountId = new Set<Id>();
      Set<Id> setofContactid = new Set<Id>();
      Set<Id> programcode = new Set<Id>();
      List<CaseShare> lstCaseshare = new List<CaseShare>();
      Map<Id,List<Id>> mapofaccountanduser = new Map<Id,List<Id>>();
      Map<Id,Id> mapOfProgramandCase = new Map<Id,Id>();
      Map<Id,Id> mapofAccountandServiceContract = new Map<Id,Id>();
      Map<Id,Set<Id>> mapCaseToAccountHierarchy = new Map<Id,Set<Id>>();
      for(Case casealias : lstCase)
      {
        programcode.add(casealias.Program__c);
        mapOfProgramandCase.put(casealias.Id,casealias.Program__c);
      }
     
     List<User> usertype = [Select Id,UserType from User where Id=: userinfo.getUserId() limit 1];
     List<Account> lstAccount = [Select Id,ParentId,Parent.ParentId,Parent.Parent.ParentId,Program_Code__c from Account where Id in: mapOfProgramandCase.values()];
     
     
     for(Id caseid : mapOfProgramandCase.keySet())
     {
         for(Account acc: lstAccount)
         {
           if(usertype[0].UserType != B2B2C_Utility.portalUSerType)
           {
            setofaccountId.add(acc.Id);
           }
           setofaccountId.add(acc.ParentId);
           setofaccountId.add(acc.Parent.ParentId);
           setofaccountId.add(acc.Parent.Parent.ParentId);
           if(mapOfProgramandCase.get(caseid) == acc.Id){
                                                if(!mapCaseToAccountHierarchy.containsKey(caseid)){
                                                                mapCaseToAccountHierarchy.put(caseid, new Set<Id>());
                                                }
                                                if(usertype[0].UserType != B2B2C_Utility.portalUSerType)
                                               {
                                                 mapCaseToAccountHierarchy.get(caseid).add(acc.Id);
                                               }
                                                
                                                mapCaseToAccountHierarchy.get(caseid).add(acc.ParentId);
                                                mapCaseToAccountHierarchy.get(caseid).add(acc.Parent.ParentId);
                                                mapCaseToAccountHierarchy.get(caseid).add(acc.Parent.Parent.ParentId);
                                }
         }
     }
     
     List<Contact> lstContact = [Select Id,AccountId from Contact where AccountId in:setofaccountId and AccountId != Null];
     for(Contact con : lstContact)
     {
       setofContactid.add(con.Id);
     }
     
     List<User> lstUser = [Select Id,ContactId,AccountId from User where ContactId in:setofContactid and IsActive=:true];
     for( User ualias: lstUser)
     {
       List<Id> userlist = new List<Id>();
           if(mapofaccountanduser.containskey(ualias.AccountId))
           {
             userlist = mapofaccountanduser.get(ualias.AccountId);
             mapofaccountanduser.remove(ualias.AccountId);
             userlist.add(ualias.Id);
             mapofaccountanduser.put(ualias.AccountId,userlist );
           }
           else
           {
             userlist.add(ualias.Id);
             mapofaccountanduser.put(ualias.AccountId,userlist );
           }
     }
     
     
     for(Case casealias : lstCase)
      {
        Set<Id> perserviceConAccounts = mapCaseToAccountHierarchy.get(casealias.id);
        
       if(perserviceConAccounts!= Null)
       {
           for(Id accid: perserviceConAccounts)
           {
             List<Id> lstUsers = mapofaccountanduser.get(accid);
               if(lstUsers != Null)
               {
                   for(Id ualias : lstUsers)
                   {
                       if(ualias != userinfo.getuserid())
                       {
                      Caseshare sharealias = new Caseshare();
                      sharealias.CaseId= casealias.Id;
                      sharealias.CaseAccessLevel='Edit';
                      sharealias.RowCause = Schema.Accountshare.RowCause.Manual;
                      sharealias.UserOrGroupId=ualias;
                      lstCaseshare.add(sharealias);
                      
                      }
                   }  
                }
            }
        }
     }  
      if(lstCaseshare.size()>0){
      //BUG-1302285 - Commented above line and added below code for bug fix:START
		try{
			  Insert lstCaseshare;
		   }
		Catch(DmlException e){
      system.debug('Exception10 lstCaseshare->'+e.getMessage()); 
		  }
		//BUG-1302285 - Commented above line and added below code for bug fix:END
	  }
    }
     
}