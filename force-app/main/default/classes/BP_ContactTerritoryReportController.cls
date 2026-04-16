/*******************************************************************************************************
*Name: BP_ContactTerritoryReportController	
@Test Class : BP_ContactTerritoryReportControllerTest																  		      *
*Copyright © Philips																			      *
*=====================================================================================================*
*Purpose: This is the controller related to bpContactTerritoryReport lightning web component 
          which is used to display the Contact Territory report               *
*=====================================================================================================*
*=====================================================================================================*
*History															    							  *
*															    									  *
*VERSION        AUTHOR                  DATE      		DESCRIPTION         						  *
*1.1            Hrishikesh Upadhye		02-JAN-2026	    Changes related US4141704 to display the Contact Territory report *
*******************************************************************************************************/ 
public with sharing class BP_ContactTerritoryReportController {

    /**
     * Row Data Transfer Object for UI consumption
     */
    public class RowDTO {
        @AuraEnabled public Id contactId;
        @AuraEnabled public String contactName;
        @AuraEnabled public Boolean marketingOptIn;
        @AuraEnabled public Date optInDate;
        @AuraEnabled public Date subRequestDate;
        @AuraEnabled public Id accountId;
        @AuraEnabled public String accountName;

        @AuraEnabled public Id territory2Id;
        @AuraEnabled public String territoryName;

        @AuraEnabled public Id territoryUserId;
        @AuraEnabled public String territoryUserName;
        @AuraEnabled public String territoryUserRole;
    }

    
    public class Filters {
        @AuraEnabled public Id accountId;     // optional: constrain to a single Account
        @AuraEnabled public String territoryName; // optional: filter by Territory2.Name or Account.BP_Territory__c
        @AuraEnabled public Integer limitSize;    // page size (default 50)
        @AuraEnabled public Integer offsetSize;   // offset for pagination
    }

    // Build Territory2Id -> List of (User Id, Name, Role)
        public class TUser {
            public Id userId;
            public String userName;
            public String roleName;
            public TUser(Id u, String n, String r) { 
                userId = u; 
                userName = n; 
                roleName = r; 
            }
        }

    @AuraEnabled(cacheable=true)
   public static List<RowDTO> getRows(Integer limitSize, Integer offsetSize) {
   
        Integer pageSize = (limitSize == null || limitSize <= 0) ? 50 : Math.min(limitSize, 200);
        Integer pageOffset = (offsetSize == null || offsetSize < 0) ? 0 : offsetSize;
        System.debug('UserId: ' + UserInfo.getUserId());

        Set<Id> parentTerritoryIdList = new Set<Id>();
        Set<Id> territoryIdList = new Set<Id>();

        List<UserTerritory2Association> ut2AssocationList = [SELECT Id, Territory2Id,Territory2.Name, UserId, User.Name, 
                RoleInTerritory2,Territory2.ForecastUserId
                FROM UserTerritory2Association
                WHERE  UserId = :UserInfo.getUserId() 
                and Territory2.DeveloperName like '%NAM%'
                and (Territory2.ForecastUserId = :UserInfo.getUserId()
                OR (RoleInTerritory2 = 'Regional Manager') OR (RoleInTerritory2 = 'District Manager')
                OR (RoleInTerritory2 = 'Inside Sales Rep') or (RoleInTerritory2 = 'Field Sales Rep'))
            ];
            for(UserTerritory2Association ut2 : ut2AssocationList){
                //If user is ForecastUser OR Inside Sales Rep or Field Sales Rep
                if( (ut2.Territory2.ForecastUserId == UserInfo.getUserId()) ||
                ((ut2.RoleInTerritory2 == 'Inside Sales Rep' 
                    || ut2.RoleInTerritory2 == 'Field Sales Rep') 
                    && ut2.UserId == UserInfo.getUserId()) ){
                    System.debug('Insde FM: ' + ut2.Territory2.Name);
                    territoryIdList.add(ut2.Territory2Id);
                }
                //If user is Regional Manager or District Manager
                if(ut2.RoleInTerritory2 == 'Regional Manager' || ut2.RoleInTerritory2 == 'District Manager'){
                    System.debug('Insde RM: ' + ut2.Territory2.Name);
                    
                    parentTerritoryIdList.add(ut2.Territory2Id);
                }
            }

        System.debug('parentTerritoryIdList: ' + parentTerritoryIdList);
        System.debug('territoryIdList : ' + territoryIdList);

        if(!parentTerritoryIdList.isEmpty()){
            Set<ID> idSet = getChildTerritory2IDs(parentTerritoryIdList);
            system.debug('getChildTerritory2IDs: ' + idSet);
            territoryIdList.addAll(idSet);
        }
        System.debug('territoryIdList after adding: ' + territoryIdList);
                    
        // Get map of Territory2Id -> List<TUser> for each Territory2Id 
        Map<Id, List<TUser>> t2IdToUsers = new Map<Id, List<TUser>>();
        Set<Id> t2Ids = new Set<Id>();
           for(UserTerritory2Association uta : [SELECT Id, Territory2Id,Territory2.Name, UserId, User.Name, 
                RoleInTerritory2,Territory2.ForecastUserId
                FROM UserTerritory2Association
                WHERE RoleInTerritory2 != null 
                and Territory2Id IN :territoryIdList
                and (RoleInTerritory2 = 'Inside Sales Rep' or RoleInTerritory2 = 'Field Sales Rep')
            ]){
                
                t2Ids.add(uta.Territory2Id);
                if (!t2IdToUsers.containsKey(uta.Territory2Id)) {
                    t2IdToUsers.put(uta.Territory2Id, new List<TUser>());
                }
                if(  parentTerritoryIdList.isEmpty() && (uta.UserId == UserInfo.getUserId() 
                                || (uta.Territory2.ForecastUserId == UserInfo.getUserId())) ){
                    System.debug('Territory2.Name: ' + uta.Territory2.Name+ ' ID: '+uta.Territory2Id);
                    t2IdToUsers.get(uta.Territory2Id).add(new TUser(uta.UserId, (uta.User != null ? uta.User.Name : null), uta.RoleInTerritory2));
                }else if(!parentTerritoryIdList.isEmpty()){
                    t2IdToUsers.get(uta.Territory2Id).add(new TUser(uta.UserId, (uta.User != null ? uta.User.Name : null), uta.RoleInTerritory2));
                }
                
            }
            System.debug('t2IdToUsers: ' + t2IdToUsers);
            System.debug('t2Ids: ' + t2Ids);

            //Return empty
            if (t2Ids.isEmpty()) {
                return new List<RowDTO>();
            }   

            Map<String, Id> territoryNameToId = new Map<String, Id>();
            Map<Id, String> territoryIdToName = new Map<Id, String>();
            if(!t2Ids.isEmpty()){
            //Get territory related to NAM market only
            for(Territory2 territory: [Select id,DeveloperName,Name,Territory2Type.DeveloperName 
                                          from Territory2 
                                          where Id in :t2Ids and DeveloperName like '%NAM%' 
                                          and Territory2Type.DeveloperName = 'Territory']){
                 territoryNameToId.put(territory.Name, territory.Id);
                 territoryIdToName.put(territory.Id, territory.Name);                        
               }
            }
       system.debug('territoryNameToId--- '+territoryNameToId);
       system.debug('territoryIdToName--- '+territoryIdToName);

            List<Contact> contacts = new List<Contact>();
            contacts = [
                SELECT Id, Name, Email, Phone,BP_MarketingOptin__c,BP_MarketingOptindate__c,
                       AccountId, Account.Name, Account.BP_Territory__c,BP_SubscriptionRequestedDate__c
                FROM Contact 
                WHERE Account.BP_is_OHC_Account__c = true and Account.BP_Market__c = 'NAM'
                and Account.BP_Territory__c IN :territoryNameToId.keySet() 
                and BP_MarketingOptin__c=true
                ORDER BY Name
                LIMIT :pageSize OFFSET :pageOffset];
        
		system.debug('contacts---'+contacts);
        if (contacts.isEmpty()) {
            return new List<RowDTO>();
        }

        List<RowDTO> rows = new List<RowDTO>();
        if(!t2IdToUsers.isEmpty()){
            for(Contact c : contacts) {
                system.debug('territoryNameToId: ID : '+territoryNameToId.get(c.Account.BP_Territory__c));
                t2IdToUsers.get(territoryNameToId.get(c.Account.BP_Territory__c));
                System.debug('t2IdToUsers: ' + t2IdToUsers.get(territoryNameToId.get(c.Account.BP_Territory__c)));

                List<Id> listIds = new List<Id>(t2Ids);
                if(!listIds.isEmpty()){
                    
                    for(TUser u : t2IdToUsers.get(territoryNameToId.get(c.Account.BP_Territory__c)) ){
                            RowDTO r = new RowDTO();
                            r.contactId = c.Id;
                            r.contactName = c.Name;
                            r.marketingOptIn = c.BP_MarketingOptin__c;
                            r.optInDate = c.BP_MarketingOptindate__c;
                        	r.subRequestDate = c.BP_SubscriptionRequestedDate__c;
                            r.accountId = c.AccountId;
                            r.accountName = (c.Account != null ? c.Account.Name : null);
                            r.territory2Id = territoryNameToId.get(c.Account.BP_Territory__c);
                            r.territoryName = c.Account.BP_Territory__c;
                            r.territoryUserId = u.userId;
                            r.territoryUserName = u.userName;
                            r.territoryUserRole = u.roleName;
                            rows.add(r);                        
                    } 

                }
            }
        }

        // Build rows: each Contact expanded by each Territory User; if none, do not create row

        System.debug('Rows: ' + rows);
        return rows;
    }

    //Method used to get child territory ids
    public static Set<Id> getChildTerritory2IDs(Set<Id> territoryIdList){
        Set<Id> allChildTerritory2Ids = new Set<Id>();
        if(territoryIdList.isEmpty()){
            return allChildTerritory2Ids;
        }
        
        for(UserTerritory2Association uta : [SELECT Id, Territory2Id,Territory2.Name, UserId, User.Name, RoleInTerritory2,Territory2.ParentTerritory2Id
            FROM UserTerritory2Association
            WHERE Territory2.ParentTerritory2Id IN :territoryIdList 
            and Territory2.DeveloperName like '%NAM%']){
            allChildTerritory2Ids.add(uta.Territory2Id);
        }
            
        System.debug('All Child Territory2 Ids: ' + allChildTerritory2Ids);
        if(!allChildTerritory2Ids.isEmpty()){
            allChildTerritory2Ids.addAll(getChildTerritory2IDs(allChildTerritory2Ids));
        }
        
        System.debug('Territory2 Ids: ' + allChildTerritory2Ids);
        
        return allChildTerritory2Ids;

    }
}