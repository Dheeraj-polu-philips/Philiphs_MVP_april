/**
    @Createdby  : Vinoth
    @Modificaiton : Updated by Naresh to Populate OHC Terriotry, Disirct and region and to create records with same territories UserTerritory2Association 
	@Test Class : BP_LeadTriggerHandler_Test
    History
    
    VERSION     AUTHOR                  DATE             DETAIL 
    1.0		    Vinoth									 Initial
	1.1			Naresh									 Changes related to populate OHC Terriotry, Disirct and region and to create records with same territories 
														 UserTerritory2Association
    1.2         Hrishikesh Upadhye      06-Aug-2025      Changes related to error handling    
**/
public without sharing class BP_LeadTriggerHandler {
    static string flagLine = 'Line no: ';
    //on Lead insert
    public static void onLeadInsert(List<Lead> newLeadList) {
        List<Lead> updateLeadList = new List<Lead>();
        for(Lead leadRec : newLeadList) {
            if(isValidLeadForUpdate(leadRec)) {
                updateLeadList.add(leadRec);
                updateStateCode(leadRec);
            }            
        }
        if(!updateLeadList.isEmpty()) {
            BP_LeadTriggerHandler.updateLeadOwner(updateLeadList);
        }
    }
    
    //on lead update
    public static void onLeadupdate(List<Lead> newLeadList, Map<Id,Lead> oldLeadMap) {
        List<Lead> updateLeadList = new List<Lead>();
        for(Lead leadRec : newLeadList) {
            if(leadRec.PostalCode != NULL && leadRec.PostalCode != oldLeadMap.get(leadRec.Id).PostalCode
               && leadRec.BP_Is_OHC_Lead__c == true) {
                   updateLeadList.add(leadRec);
               }
        }
        if(!updateLeadList.isEmpty()) {
            BP_LeadTriggerHandler.updateLeadOwner(updateLeadList);
        }
    }
    private static Boolean isValidLeadForUpdate(Lead leadRec){
        return leadRec.PostalCode != NULL && leadRec.BP_Is_OHC_Lead__c == true;
    }
    
    private static void updateStateCode(Lead leadRec){
        if(leadRec.BP_StateCode__c != NULL && leadRec.CountryCode != NULL && leadRec.BP_Is_OHC_Lead__c == true) {
                leadRec.StateCode = leadRec.BP_StateCode__c.right(leadRec.BP_StateCode__c.length()-3);
    	}
    }
    //method to update lead onwer depends on the territory model rules
    public static void updateLeadOwner(List<Lead> updateLeadList) {
        try{
            Set<String> zipCodeSet = new Set<String>();
            Map<String,String> ohcMapping = new Map<String,String>();
            Map<String,String> ohcMappingMarket = new Map<String,String>();
            Map<String,List<BP_Territory__c>> ohcMappingRecords = new Map<String,List<BP_Territory__c>>();
            
            Map<String,Territory2> territoryNameMap = new Map<String,Territory2>();
            Map<Id,Territory2> territoryMap = new Map<Id,Territory2>();
            Map<Id,List<UserTerritory2Association>> userTerritoryAssociationMap = new Map<Id,List<UserTerritory2Association>>();
            List<Group> isrId =[SELECT Id, Type,Name FROM Group WHERE Type = 'Queue' AND Name =: System.Label.BP_NAM_Queue LIMIT 1];
            
            gatheringZipCodes(updateLeadList, zipCodeSet);
            gatheringTerritoryMappings(zipCodeSet, ohcMapping, ohcMappingMarket, ohcMappingRecords);
            populateLeadDetails(updateLeadList, ohcMappingMarket, ohcMappingRecords);
            populateTerritoryMappings(ohcMapping, territoryNameMap, territoryMap);
            assignLeadOwners(ohcMapping,updateLeadList, territoryNameMap, territoryMap, userTerritoryAssociationMap, isrId);
        }catch(Exception e){
            string errMsg = flagLine+e.getLineNumber()+' assign lead owner to Lead failed message:  '+' ' +e.getMessage();
            BP_Utility.captureErrorLog('BP_LeadTriggerHandler.updateLeadOwner',errMsg,'updateLeadOwner','','');
        }
        
	}
	//Method to get Zip Codes	
	private static void gatheringZipCodes(List<Lead> updateLeadList, Set<String> zipCodeSet){
		for(Lead leadRec : updateLeadList){
			if(leadRec.postalcode != null){
				zipCodeSet.add(leadRec.PostalCode);
			}
		}
	}
	//Method to get Territory Mappings
	private static void gatheringTerritoryMappings (Set<String> zipCodeSet, Map<String,String> ohcMapping,
			Map<String, String> ohcMappingMarket , Map<String, List<BP_Territory__c>> ohcMappingRecords) {
                if(!zipCodeSet.isEmpty()){
			for(BP_Territory__c ohcMapRec : [SELECT Id, BP_Zip_Code__c,BP_Territory__c,BP_Market__c,BP_Region__c,
                                             	BP_District__c,BP_Unique_Code__c,BP_country__c 
                                             	FROM BP_Territory__c WHERE BP_Zip_Code__c IN: zipCodeSet]){
			String zipCode = ohcMapRec.BP_Zip_Code__c+ ohcMapRec.BP_country__c;
                ohcMapping.put(zipCode, ohcMapRec.BP_Territory__c);
				ohcMappingMarket.put(zipCode, ohcMapRec.BP_Market__c);
				if(!ohcMappingRecords.containsKey(zipCode)){
					ohcMappingRecords.put(zipCode, new List<BP_Territory__c>{ohcMapRec});
				}else {
					ohcMappingRecords.get(zipCode).add(ohcMapRec);
				}
			}
		}
            }
	//Method to populate Lead details
	private static void populateLeadDetails(List<Lead> updateLeadList, Map<String, String> ohcMappingMarket, Map<String, List<BP_Territory__c>> ohcMappingRecords){
			for(Lead leadRec : updateLeadList) {
				String postalCode = leadRec.PostalCode + leadRec.CountryCode;
                if(ohcMappingMarket.containsKey(postalCode)) {   
                    for(BP_Territory__c ohcRec : ohcMappingRecords.get(leadRec.PostalCode+leadRec.CountryCode)) {
                        if(ohcRec.BP_country__c == leadRec.CountryCode){                        
                            leadRec.BP_OHC_Market__c = ohcRec.BP_Market__c;
                            leadRec.BP_Territory__c = ohcRec.BP_Territory__c;
                            leadRec.BP_District__c = ohcRec.BP_District__c;
                            leadRec.BP_Region__c = ohcRec.BP_Region__c;                                                        
                        }   
                    }
                }
            }
        }
    //Method to populate Territory Mappings
	private static void populateTerritoryMappings(Map<String, String> ohcMapping, Map<String, Territory2> territoryNameMap, Map<Id, Territory2> territoryMap){
		if (ohcMapping.isEmpty()) return;
		for(Territory2 terriRec : [SELECT Id, Name FROM Territory2 WHERE Name IN: ohcMapping.values()]) {
                    territoryMap.put(terriRec.Id,terriRec);
                    territoryNameMap.put(terriRec.Name,terriRec);
                }
            }
	//Method to Assign Lead Owners		
	private static void assignLeadOwners(Map<String, String> ohcMapping,List<Lead> updateLeadList,
                                         Map<String, Territory2> territoryNameMap, Map<Id, Territory2> territoryMap,
                                         Map<Id, List<UserTerritory2Association>> userTerritoryAssociationMap, List<Group> isrId){
		String ownerrole = System.Label.BP_Territory_Lead_Owner;
        if (territoryMap.isEmpty()) return;
			 for(UserTerritory2Association userTerriRec : [SELECT Id, Territory2Id, RoleInTerritory2, UserId  
                                                          FROM UserTerritory2Association 
                                                          WHERE Territory2Id IN: territoryMap.keySet() 
                                                          AND RoleInTerritory2 =: ownerrole
                                                          AND isActive = true]) {
				if(!userTerritoryAssociationMap.containsKey(userTerriRec.Territory2Id)) {
					userTerritoryAssociationMap.put(userTerriRec.Territory2Id,new List<UserTerritory2Association>{userTerriRec});
                }
                else {
                userTerritoryAssociationMap.get(userTerriRec.Territory2Id).add(userTerriRec);
                                                                  
                }
            } 
			for(Lead leadRec : updateLeadList) {
				String postalCode = leadRec.PostalCode + leadRec.CountryCode;
				if((ohcMapping.containsKey(postalCode)) && (territoryNameMap.containsKey(ohcMapping.get(postalCode)))) {
					Id territoryId = territoryNameMap.get(ohcMapping.get(postalCode)).Id;
					List<UserTerritory2Association> associations = userTerritoryAssociationMap.get(territoryId);
					
					if(associations == null || associations.isEmpty()){
						if(!isrId.isEmpty()){
						leadRec.OwnerId = isrId[0].id;
						}
					}else{
						leadRec.OwnerId = associations[0].UserId;
					}
				}else if (!isrId.isEmpty()){
					leadRec.OwnerId = isrId[0].Id;
				}
			}
	}
	
	// Added by Naresh for populating Ohc territory, distirct and region.
    public static void assignTerritoryToLead(List<Lead> updateLeadList) { 
        try{
            map<string,ObjectTerritory2Association> assignLeadsToTerritory = new map<string,ObjectTerritory2Association>();
            list <string> territoryName = new list<string>();
            map<string,Id> territoryNamewithLeadid = new map<string,Id>();
            map<string,string> territoryNameWithLead = new map<string,string>();        
            for(lead leadter : updateLeadList){
                if(string.isnotblank(leadter.BP_Territory__c)){
                    territoryName.add(leadter.BP_Territory__c);
                    territoryNamewithLeadid.put(leadter.BP_Territory__c+''+leadter.Id,leadter.Id);
                    territoryNameWithLead.put(leadter.BP_Territory__c+''+leadter.Id,leadter.BP_Territory__c);                
                }
                if(string.isnotblank(leadter.BP_District__c)){                
                    territoryName.add(leadter.BP_District__c);
                    territoryNamewithLeadid.put(leadter.BP_District__c+''+leadter.Id,leadter.Id);
                    territoryNameWithLead.put(leadter.BP_District__c+''+leadter.Id,leadter.BP_District__c);                   
                }
                if(string.isnotblank(leadter.BP_Region__c)){                
                    territoryName.add(leadter.BP_Region__c);
                    territoryNamewithLeadid.put(leadter.BP_Region__c+''+leadter.Id,leadter.Id);
                    territoryNameWithLead.put(leadter.BP_Region__c+''+leadter.Id,leadter.BP_Region__c);     
                }
    
            }
            
            
            for(Lead leads : updateLeadList){
                for(string territoryNames : territoryNamewithLeadid.keySet()){ 
                    ObjectTerritory2Association assignTerritorytoLead = new ObjectTerritory2Association();                
                    assignTerritorytoLead.AssociationCause = 'Territory2Manual';
                    assignTerritorytoLead.ObjectId = territoryNamewithLeadid.get(territoryNames); 
                    assignTerritorytoLead.Territory2Id  = getTerritoryId(territoryNameWithLead.get(territoryNames));   //added for US3119664     
                    assignLeadsToTerritory.put(territoryNames,assignTerritorytoLead);
                }           
            } 
            if(!assignLeadsToTerritory.isempty()){
                insert assignLeadsToTerritory.values(); 
            }
            
        }catch(Exception e){
            string errMsg = flagLine+e.getLineNumber()+' assign Territory To Lead failed message:  '+' ' +e.getMessage();
            BP_Utility.captureErrorLog('BP_LeadTriggerHandler.assignTerritoryToLead',errMsg,'assignTerritoryToLead','','');
        }
        
    } 
    
    private static Id getTerritoryId(string  terrName) {      
        return [select id from territory2 where name =: terrName limit 1].Id;
    }

//added by Saheli for populating Campaign Name on Lead US2403103
    public static void updateCampaignName(List<Lead> leadList) {
        try{
            List<Lead> listLead = new List<Lead>();
            List<CampaignMember> cmpList = new List<CampaignMember>();
            
            for(lead leadRec : [select id,BP_Campaign_Id__c, BP_Is_OHC_Lead__c, CampaignName__c from Lead where Id in:leadList FOR UPDATE]) {
                if(leadRec.BP_Campaign_Id__c != NUll && leadRec.BP_Is_OHC_Lead__c == true) {
                    leadRec.CampaignName__c = leadRec.BP_Campaign_Id__c;
                    listLead.add(leadRec);
                    
                    CampaignMember cm = new CampaignMember();
                    cm.LeadId = leadRec.Id;
                    cm.CampaignId = leadRec.BP_Campaign_Id__c;
                    cmpList.add(cm);
                }
            }
            update listLead;
            insert cmpList;
        }catch(Exception e){
            string errMsg = flagLine+e.getLineNumber()+' update Campaign Name failed message:  '+' ' +e.getMessage();
            BP_Utility.captureErrorLog('BP_LeadTriggerHandler.updateCampaignName',errMsg,'updateCampaignName','','');
        }
        
    }
}