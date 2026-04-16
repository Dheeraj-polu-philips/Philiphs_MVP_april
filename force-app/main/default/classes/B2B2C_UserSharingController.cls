/**
 * @Description : Process sharing rules logic
 * @User story : US261515, US262837
 **/ 
public class B2B2C_UserSharingController{

/**
 * @Description : Process sharing rules for newly created portal user
 * @User story : US261515 
 **/ 
 
public static void processRecordSharing(List<User> userList){
    //check the user is B2B2C portal user, logic should not be executed for other users
    List<User> userListToProcess = new List<User>();        
    map<Id,Id> mapAccountIdToUserId = new map<Id,Id>();
    
    for(User userObj : userList){
        
        if(userObj.UserType == B2B2C_Utility.portalUSerType){
            //'PowerCustomerSuccess' this is a type for B2B2C Portal users
            if(userObj.AccountId != null){
                userListToProcess.add(userObj);
                //user's business account Ids
                mapAccountIdToUserId.put(userObj.AccountId, userObj.Id);  
            }                     
        }        
    }
    //share Program records with user
    shareProgramRecords(mapAccountIdToUserId);
    
    //scenario one, find if any sibling(same hierarchy user's) present for the user
    map<Id,List<Id>> mapNewUserToSiblingUser;
    
    List<Id> allSiblingOrChildUsers = new List<Id>();
    if(mapAccountIdToUserId != null && !mapAccountIdToUserId.isEmpty()){
        mapNewUserToSiblingUser = getSameHierarchyUserIds(mapAccountIdToUserId, allSiblingOrChildUsers );        
    }        
            
    //mapNewUserToSiblingUser map gives the siblings per new user if exists
    //copy sharing rules from sibling and assign it to new user
    //Accountshare, ServiceContractshare, CaseShare, AssetShare, ContactShare
    
    if(mapNewUserToSiblingUser  != null && !mapNewUserToSiblingUser.isEmpty()){
        //Account Record Sharing
        map<Id, List<sObject>> mapNewUserToAccountShare = getShareRecords(mapNewUserToSiblingUser, B2B2C_Utility.strAccountShareObj, allSiblingOrChildUsers );
        
        cloneAndInsertSharingRecords(mapNewUserToAccountShare ,B2B2C_Utility.strAccountShareObj); 
        
        //Service Contract Record Sharing
        map<Id, List<sObject>> mapNewUserToServiceConShare = getShareRecords(mapNewUserToSiblingUser, B2B2C_Utility.strServiceConShareObj,allSiblingOrChildUsers  );
        
        cloneAndInsertSharingRecords(mapNewUserToServiceConShare ,B2B2C_Utility.strServiceConShareObj); 
        
        //Case Record Sharing
        map<Id, List<sObject>> mapNewUserToCaseShare = getShareRecords(mapNewUserToSiblingUser, B2B2C_Utility.strCaseShareObj, allSiblingOrChildUsers );
        
        cloneAndInsertSharingRecords(mapNewUserToCaseShare,B2B2C_Utility.strCaseShareObj);             
    }else{
        //Sibling not found
        //check user's account (mapAccountIdToUserId) is a ParentId,Parent.ParentId,Parent.Parent.ParentId for any other account
        allSiblingOrChildUsers = new List<Id>();
        map<Id, List<Id>> mapNewUserToChildUsers = getSharedAccountsBelowHierarchy(mapAccountIdToUserId, allSiblingOrChildUsers );
        if(mapNewUserToChildUsers != null && !mapNewUserToChildUsers.isEmpty()){
            
            //Account Record Sharing
            map<Id, List<sObject>> mapNewUserToAccountShare = getShareRecords(mapNewUserToChildUsers, B2B2C_Utility.strAccountShareObj, allSiblingOrChildUsers );
            
            cloneAndInsertSharingRecords(mapNewUserToAccountShare ,B2B2C_Utility.strAccountShareObj); 
            
            //Service Contract Record Sharing
            map<Id, List<sObject>> mapNewUserToServiceConShare = getShareRecords(mapNewUserToChildUsers, B2B2C_Utility.strServiceConShareObj,allSiblingOrChildUsers  );
            
            cloneAndInsertSharingRecords(mapNewUserToServiceConShare ,B2B2C_Utility.strServiceConShareObj); 
            
            //Case Record Sharing
            map<Id, List<sObject>> mapNewUserToCaseShare = getShareRecords(mapNewUserToChildUsers, B2B2C_Utility.strCaseShareObj, allSiblingOrChildUsers );
            
            cloneAndInsertSharingRecords(mapNewUserToCaseShare,B2B2C_Utility.strCaseShareObj);      
            
        }else{
            system.debug('***child not found');
        }        
    }
}

/**
 * @Description : fetch same hierarchy users (siblings)
 * @User story : US261515
 **/ 
 
public static map<Id,List<Id>> getSameHierarchyUserIds(map<Id,Id> mapAccountIdToUserId, List<Id> allSiblingOrChildUsers){        
    List<User> siblingUserList;
    map<Id,List<Id>> mapNewUserToSiblingUser = new map<Id,List<Id>>();
    if(mapAccountIdToUserId.keySet() != null && !mapAccountIdToUserId.keySet().isEmpty()){
        
        siblingUserList = [SELECT Id,AccountId  
                           FROM User WHERE AccountId IN : mapAccountIdToUserId.keySet() 
                           AND Id NOT IN : mapAccountIdToUserId.values()
                           AND UserType =: B2B2C_Utility.portalUSerType
                           AND isActive = true];
                           
        if(siblingUserList != null && !siblingUserList.isEmpty()){
            for(Id accountId : mapAccountIdToUserId.keySet()){
                for(User userObj : siblingUserList){
                    if(userObj.AccountId == accountId){
                        List<Id> siblingUSer = new List<Id>();
                        if(!mapNewUserToSiblingUser.containsKey(mapAccountIdToUserId.get(accountId))){
                            siblingUSer.add(userObj.Id);
                            allSiblingOrChildUsers.add(userObj.Id);
                            mapNewUserToSiblingUser.put(mapAccountIdToUserId.get(accountId), siblingUSer);
                        }                            
                    }
                }
            }                
        }
    }    
    return mapNewUserToSiblingUser;
}

/**
 * @Description : fetch the sharing records to be shared with new users
 * @User story : US261515
 **/ 
 
public static map<Id, List<sObject>> getShareRecords(map<Id,List<Id>> mapNewUserToSiblingUser, String sObjectShareName, List<Id> allSiblingOrChildUsers){    
    map<Id, List<sObject>> mapNewUserToShareRecords = new map<Id, List<sObject>>();
    List<sObject> recordShareList;
    
    if(sObjectShareName == B2B2C_Utility.strAccountShareObj){
    
        recordShareList = [SELECT AccountAccessLevel,AccountId,CaseAccessLevel,ContactAccessLevel,Id,
                                  IsDeleted,LastModifiedById,LastModifiedDate,OpportunityAccessLevel,
                                  RowCause,UserOrGroupId 
                           FROM AccountShare
                           WHERE UserOrGroupId IN: allSiblingOrChildUsers
                           AND IsDeleted = false];
                           
    }else if(sObjectShareName == B2B2C_Utility.strServiceConShareObj){     
       
        recordShareList = [SELECT AccessLevel,Id,IsDeleted,LastModifiedById,LastModifiedDate,
                                  ParentId,RowCause,UserOrGroupId 
                           FROM ServiceContractShare
                           WHERE UserOrGroupId IN: allSiblingOrChildUsers
                           AND IsDeleted = false];
                           
    }else if(sObjectShareName == B2B2C_Utility.strCaseShareObj){
    
        recordShareList = [SELECT CaseAccessLevel,CaseId,Id,IsDeleted,
                                  LastModifiedById,LastModifiedDate,RowCause,
                                  UserOrGroupId 
                           FROM CaseShare
                           WHERE UserOrGroupId IN: allSiblingOrChildUsers
                           AND IsDeleted = false];
                           
    }
    
    if(recordShareList != null && !recordShareList.isEmpty()){
        for(Id newUserId : mapNewUserToSiblingUser.keySet()){
           for(sObject sobjShare : recordShareList){                
                list<Id> siblingUserOrChilidUsers = mapNewUserToSiblingUser.get(newUserId);
                for(Id siblingOrChildUser : siblingUserOrChilidUsers){
                    if(siblingOrChildUser == sobjShare.get('UserOrGroupId')){
                        if(!mapNewUserToShareRecords.containsKey(newUserId)){
                            mapNewUserToShareRecords.put(newUserId, new List<sObject>());
                        }
                        mapNewUserToShareRecords.get(newUserId).add(sobjShare);
                    }
                }
            }
        }                                               
    }
    
    return mapNewUserToShareRecords;
}

/**
 * @Description : Clone the share records and insert
 * @User story : US261515
 */
 
 public static void cloneAndInsertSharingRecords(map<Id, List<sObject>> mapNewUserToObjectShare ,String sObjectShareName){
     list<sObject> listShareRecordsToInsert  = new list<sObject>();
     for(Id newUserId : mapNewUserToObjectShare.keySet()){
         list<sObject> shareRecordList = mapNewUserToObjectShare.get(newUserId);
         
         if(shareRecordList  != null && !shareRecordList.isEmpty()){
        
             for(sObject sobjShare : shareRecordList ){
                //sObject sObj = Schema.getGlobalDescribe().get(sObjectShareName).newSObject();
                //sObj = sobjShare.clone(preserveId, isDeepClone, preserveReadonlyTimestamps, preserveAutonumber)                    
                
                if(sObjectShareName == B2B2C_Utility.strAccountShareObj){
                
                   AccountShare accountShareObj = (AccountShare)sobjShare.clone(false, true, false, false);
                   accountShareObj.UserOrGroupId  = newUserId;
                   accountShareObj.RowCause = Schema.Accountshare.RowCause.Manual;
                   accountShareObj.AccountAccessLevel = B2B2C_Utility.strEditAccessLevel;
                   listShareRecordsToInsert.add(accountShareObj);
                   
                }else if(sObjectShareName == B2B2C_Utility.strServiceConShareObj){        
                
                   ServiceContractShare serviceConShareObj = (ServiceContractShare)sobjShare.clone(false, true, false, false);
                   serviceConShareObj.UserOrGroupId  = newUserId;
                   serviceConShareObj.RowCause = Schema.ServiceContractshare.RowCause.Manual;
                   serviceConShareObj.AccessLevel = B2B2C_Utility.strEditAccessLevel ;
                   listShareRecordsToInsert.add(serviceConShareObj);
                   
                }else if(sObjectShareName == B2B2C_Utility.strCaseShareObj){
                   Caseshare caseShareObj = (CaseShare)sobjShare.clone(false, true, false, false);
                   caseShareObj.UserOrGroupId  = newUserId;
                   caseShareObj.CaseAccessLevel= B2B2C_Utility.strEditAccessLevel ;
                   caseShareObj.RowCause = Schema.Caseshare.RowCause.Manual;
                   listShareRecordsToInsert.add(caseShareObj);
                   
                }   
             }
         }
     }
     
     if(listShareRecordsToInsert != null && !listShareRecordsToInsert.isEmpty()){
         try{
             if(sObjectShareName == B2B2C_Utility.strAccountShareObj){             
                 List<AccountShare> listAccountShare = (List<AccountShare>)listShareRecordsToInsert;
                 insert listAccountShare;                              
             }else if(sObjectShareName == B2B2C_Utility.strServiceConShareObj){             
                 List<ServiceContractShare> listServiceConShare = (List<ServiceContractShare>)listShareRecordsToInsert;
                 insert listServiceConShare;                 
             }else if(sObjectShareName == B2B2C_Utility.strCaseShareObj){             
                 List<CaseShare> listCaseShare= (List<CaseShare>)listShareRecordsToInsert;
                 insert listCaseShare;
             }
         }catch (DMLException exc){
            String exceptionMessage = exc.getDmlMessage(0);
            system.debug('Exception has occured...' + exceptionMessage);                
         }                          
     }
  }
  
/**
 * @Description : find the account id has any child account/user to copy the share records
 * @User story : US261515
 */
 
 public static map<Id, List<Id>> getSharedAccountsBelowHierarchy(map<Id,Id> mapAccountIdToUserId, List<Id> allSiblingOrChildUsers){
     
     map<Id, List<Id>> mapNewUserToChildUsers = new map<Id, List<Id>>();
     
     List<Account> hierarchyAccountList = [ SELECT Id,ParentId from Account WHERE ParentId != Null AND ParentId IN : mapAccountIdToUserId.keySet()];
     
     if(hierarchyAccountList != null && !hierarchyAccountList.isEmpty()){
         List<User> userList = [SELECT Id,AccountId FROM User WHERE AccountId IN: hierarchyAccountList AND isActive = true];
         for(Id userId : mapAccountIdToUserId.values()){
             for(Account accountObj : hierarchyAccountList){
                 for(User userObj : userList ){
                     if(accountObj.Id == userObj.AccountId){
                         if(!mapNewUserToChildUsers.containsKey(userId)){
                             mapNewUserToChildUsers.put(userId, new List<Id>());
                         }
                         mapNewUserToChildUsers.get(userId).add(userObj.Id); 
                         allSiblingOrChildUsers.add(userObj.Id);                    
                     }
                 }
             }                     
         } 
     } 
     return mapNewUserToChildUsers;
 }
 
 /**
  * @Description : Share the Program hierarchy records 
  * @User Story : US262837
  */
  public static void shareProgramRecords(map<Id,Id> mapAccountIdToUserId){
      List<AccountShare> accountShareList = new List<AccountShare>();
      //get hierarchy account records (its account and below hierarchy : type Program)
      //Business RecordType
      Map<Id, List<Id>> mapUserIdToHierarchyAccountIds = new map<Id, List<Id>>();
      
      String strRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get(B2B2C_Utility.strBusinessAccountRT).getRecordTypeId();
      List<Account> hierarchyAccountList = [SELECT Id, ParentId, Parent.ParentId, Parent.Parent.ParentId  
                                               FROM Account where Type = : B2B2C_Utility.strAccountTypeProgram 
                                               AND RecordTypeId =: strRecordTypeId
                                               AND (Id IN: mapAccountIdToUserId.keySet()
                                               OR ParentId IN: mapAccountIdToUserId.keySet()
                                               OR Parent.ParentId IN: mapAccountIdToUserId.keySet()
                                               OR Parent.Parent.ParentId IN: mapAccountIdToUserId.keySet())
                                           Limit 50000];
      if(hierarchyAccountList != null && !hierarchyAccountList.isEmpty()){          
          for(Id accountId : mapAccountIdToUserId.KeySet()){  
                 
              List<Id> hierarchyAccountIds = new List<Id>();
              
              for(Account accountObj: hierarchyAccountList){
                  if(accountId == accountObj.Id || accountId == accountObj.ParentId || 
                      accountId == accountObj.Parent.ParentId || accountId == accountObj.Parent.Parent.ParentId ){
                      
                      //new AccountShare
                      Accountshare shareObj = new Accountshare();
                      shareObj.AccountId= accountObj.Id;
                      shareObj.UserOrGroupId= mapAccountIdToUserId.get(accountId);
                      shareObj.AccountAccessLevel = B2B2C_Utility.strEditAccessLevel;
                      shareObj.OpportunityAccessLevel = 'None';                      
                      shareObj.RowCause = Schema.Accountshare.RowCause.Manual;
                      accountShareList.add(shareObj);
                  }
              }  
          }  
      }
      if(accountShareList != null && !accountShareList.isEmpty()){
          insert accountShareList;
      }
  } 
  
  /**
  * @Description : Share the Program hierarchy records 
  * @User Story : US262837
  */
  public static void shareProgramWithUpperHierarchy(List<Account> accountList){
      List<Account> programAccountList = new List<Account>();
      String strRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get(B2B2C_Utility.strBusinessAccountRT).getRecordTypeId();
      List<AccountShare> accountShareList = new List<AccountShare>();
      for(Account accountObj : accountList){
          if(accountObj.Type == B2B2C_Utility.strAccountTypeProgram){
              programAccountList.add(accountObj);
          }
      }
      if(programAccountList != null && !programAccountList.isEmpty()){
          //share the new program record with upper hierarchy, if user exists
          List<Account> programAccounts = [SELECT Id, ParentId, Parent.ParentId, Parent.Parent.ParentId  
                                                       FROM Account where Type = : B2B2C_Utility.strAccountTypeProgram 
                                                       AND RecordTypeId =: strRecordTypeId
                                                       AND Id IN: programAccountList                                              
                                                   Limit 50000];
          
          map<Id, List<Id>> mapOfAccountIdToHierarchyIds = new map<Id, List<Id>>();
          List<Id> hierarchyIds = new List<Id>();
          for(Account accountObj : programAccounts){
              if(!mapOfAccountIdToHierarchyIds.containsKey(accountObj.Id)){
                  mapOfAccountIdToHierarchyIds.put(accountObj.Id, new List<Id>());
              }
              if(accountObj.ParentId != null){
                  
                  if(accountObj.ParentId != null){                  
                      mapOfAccountIdToHierarchyIds.get(accountObj.Id).add(accountObj.ParentId);
                      hierarchyIds.add(accountObj.ParentId);
                  }                  
              }
              if(accountObj.Parent.ParentId != null){              
                  
                  if(accountObj.Parent.ParentId != null){
                      mapOfAccountIdToHierarchyIds.get(accountObj.Id).add(accountObj.Parent.ParentId);
                      hierarchyIds.add(accountObj.Parent.ParentId);
                  }                  
              }
              if(accountObj.Parent.Parent.ParentId != null){
                  
                  if(accountObj.Parent.Parent.ParentId != null){
                      mapOfAccountIdToHierarchyIds.get(accountObj.Id).add(accountObj.Parent.Parent.ParentId);
                      hierarchyIds.add(accountObj.Parent.Parent.ParentId);
                  }
              }              
          } 
          if(hierarchyIds != null && !hierarchyIds.isEmpty()){
              List<User> hierarchyUsersList = [SELECT Id, AccountId FROM User
                                               WHERE AccountId IN : hierarchyIds 
                                               AND isActive = true];
              map<Id,Id> mapAccountIdToUserId = new map<Id,Id>();
              if(hierarchyUsersList != null && !hierarchyUsersList.isEmpty()){
                  for(User userObj : hierarchyUsersList){
                      if(!mapAccountIdToUserId.containsKey(userObj.AccountId)){
                          mapAccountIdToUserId.put(userObj.AccountId, userObj.Id);
                      }
                  }
                  if(mapOfAccountIdToHierarchyIds != null && !mapOfAccountIdToHierarchyIds.isEmpty()){
                      for(Id accountId : mapOfAccountIdToHierarchyIds.keySet()){
                          List<Id> hierarchyAccountIds = mapOfAccountIdToHierarchyIds.get(accountId);
                          if(hierarchyAccountIds != null && !hierarchyAccountIds.isEmpty()){
                              for(Id hierachyAccId : hierarchyAccountIds){
                                  //new AccountShare
                                  if(mapAccountIdToUserId.containsKey(hierachyAccId)){
                                      Accountshare shareObj = new Accountshare();
                                      shareObj.AccountId= accountId;
                                      shareObj.UserOrGroupId= mapAccountIdToUserId.get(hierachyAccId);
                                      shareObj.AccountAccessLevel = B2B2C_Utility.strEditAccessLevel;
                                      shareObj.OpportunityAccessLevel = 'None';                      
                                      shareObj.RowCause = Schema.Accountshare.RowCause.Manual;
                                      accountShareList.add(shareObj);
                                  }
                              }
                          }
                      }
                  }
              }                                 
          }                                        
      }  
      if(accountShareList != null && !accountShareList.isEmpty()){
          insert accountShareList;
      }
  } 
  
  /**
  * @Description : Add Portal User to a B2B2C Portal Users Public Group
  * @User Story : US277307
  */
  public static void addPortalUserToPublicGroup(List<User> portalUserList){
      if(portalUserList != null && !portalUserList.isEmpty()){
          Id publicGroupId;
          set<Id> userIdSet = new set<Id>();
          List<Group> listGroups = [SELECT Id FROM Group WHERE Name =: System.Label.B2B2C_Portal_Users Limit 1];
          if(listGroups != null && !listGroups.isEmpty()){
              publicGroupId = listGroups[0].Id;
              for(User portalUserObj : portalUserList){
                  if(portalUserObj.UserType == B2B2C_Utility.portalUSerType){
                      userIdSet.add(portalUserObj.Id);                      
                  }
              }
              if(userIdSet != null && !userIdSet.isEmpty()){
                  inserGroupMembers(publicGroupId, userIdSet);
             }
          }
      }  
  }
  
  /**
  * @Description : Insert Public Group Memebrs
  * @User Story : US277307
  */
  @future
  public static void inserGroupMembers(Id publicGroupId, set<Id> userIdSet){
      try{
          List<GroupMember> listPublicGroupMembers = new List<GroupMember>();
          for(Id userId :userIdSet){
              GroupMember publicGroupMember = new GroupMember();
              publicGroupMember.GroupId = publicGroupId;
              publicGroupMember.UserOrGroupId = userId;
              listPublicGroupMembers.add(publicGroupMember);
          }              
          insert listPublicGroupMembers;
      }catch(Exception exc){
          system.debug('****454:'+exc.getMessage());
          String excMessage = exc.getMessage();
      }
  }
}