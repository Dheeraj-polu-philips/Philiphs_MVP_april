/**
* @Author  : Sameer Rath
* @Date : 30/11/2020
* @Project: Oral Health care
* @Description  : Helper class to transfer future tasks and events to new user.
@Test Class : BP_TransferActivitiesInTerritory_Test

* */
public without sharing class BP_TransferActivitiesInTerritory {
    @InvocableMethod(label='Transfer activities' description='Get all the present tasks and event of one user from specfic territory and assign to new user')
    public static list<boolean> transferActivities(List<BP_FlowInputs> inputList) {
        updateAccountRelatedInfo(inputList[0].territory,inputList[0].userId,inputList[0].newUserId);
        return new list<boolean>{true};
    }
    @future
    public static void updateAccountRelatedInfo(string tId, string uId, string uId2){
        List<sObject> sobjList = new List<sObject>();
        List<string> allAssociatedAccoutId = new List<string>();
        for(ObjectTerritory2Association ota :[SELECT ObjectId FROM ObjectTerritory2Association WHERE Territory2Id = :tId]){
            allAssociatedAccoutId.add(ota.ObjectId);
        }
        
        for(Task temp: [SELECT id, OwnerId FROM TASK WHERE ActivityDate >= TODAY and OwnerId =:uId and whatId in :allAssociatedAccoutId]){
            temp.OwnerId = uId2;
            sobjList.add(temp);
        }
        
        for(Event temp: [SELECT id, OwnerId FROM Event WHERE ActivityDate >= TODAY and OwnerId =:uId and whatId in :allAssociatedAccoutId]){
            temp.OwnerId = uId2;
            sobjList.add(temp);
        }
        
        if(sobjList.size() > 0){
            update sobjList;
        }
        
        if(allAssociatedAccoutId.size() > 0){
            updateOpportunityRelatedInfo(allAssociatedAccoutId,uId,uId2);
        }
    }
    public static void updateOpportunityRelatedInfo(list<string> accIdList, string uId, string uId2){
        List<sObject> sobjList = new List<sObject>();
        List<string> allAssociatedOppId = new List<string>();
        for(opportunity opt :[SELECT id FROM Opportunity WHERE accountId in :accIdList]){
            allAssociatedOppId.add(opt.id);
        }
        
        for(Task temp: [SELECT id, OwnerId FROM TASK WHERE ActivityDate >= TODAY and OwnerId =:uId and whatId in :allAssociatedOppId]){
            temp.OwnerId = uId2;
            sobjList.add(temp);
        }
        
        
        if(sobjList.size() > 0){
            update sobjList;
        }
        
    }
}