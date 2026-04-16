/*
 * Class Name:		B2C_KM_RequestIntake
 * Description:		This class is written to share Request Intake records using apex.
 * Author: 			Piyush Sharma
 * Created on:		08 Aug 2022
 * Modified Log ******************
 * Modified:		Piyush Sharma - 19 Sept 2022. Modify Record type implementation
 * Modified:		Piyush Sharma - 02 Nov 2022. return message change - Click on save, before submitting the form.
 * Modified:        Nithin Vemula - 24 Jan 2025. updated if condition to exclude sharing for inactive users.
*/
public class B2C_KM_RequestIntake {
	@AuraEnabled
    public static String CheckFilesAvailability(String recordId) {
        List<B2C_KM_Request_Intake__c> RIforms = [SELECT Id, Assigned_Products__c, B2C_KM_Request_Type__c,
                                                  B2C_KM_Modification_details__c, B2C_KM_Article_Number_1__c,
                                                  B2C_KM_Translation_Article_Number_1__c, B2C_KM_Translation_Language_1__c,
                                                  B2C_KM_Add_CTNs_1__c, B2C_KM_Remove_CTNs_1__c,
                                                  B2C_KM_Status__c, RecordType.DeveloperName, CreatedById
                                                  FROM B2C_KM_Request_Intake__c
                                                  WHERE Id =:recordId
                                                  LIMIT 1];
        
        if(!RIforms.isEmpty() && RIforms[0].RecordType.DeveloperName == 'B2C_KM_Modify_Article_Request') {
            if(RIforms[0].B2C_KM_Request_Type__c == 'Content Modification' && (RIforms[0].B2C_KM_Article_Number_1__c == null || RIforms[0].B2C_KM_Article_Number_1__c == '' || RIforms[0].B2C_KM_Modification_details__c == null || RIforms[0].B2C_KM_Modification_details__c == '')) {
                return 'Click on save, before submitting the form.';
            }
            if(RIforms[0].B2C_KM_Request_Type__c == 'Request Translations' && (RIforms[0].B2C_KM_Translation_Article_Number_1__c == null || RIforms[0].B2C_KM_Translation_Article_Number_1__c == '' || RIforms[0].B2C_KM_Translation_Language_1__c == null || RIforms[0].B2C_KM_Translation_Language_1__c == '')) {
                return 'Click on save, before submitting the form.';    
            }
            if(RIforms[0].B2C_KM_Request_Type__c == 'Add or Remove CTNs') {
                Boolean isCTNsAvailable = false;
                if(RIforms[0].B2C_KM_Add_CTNs_1__c != null && RIforms[0].B2C_KM_Add_CTNs_1__c != '') {
                    isCTNsAvailable = true;
                }
                if(RIforms[0].B2C_KM_Remove_CTNs_1__c != null && RIforms[0].B2C_KM_Remove_CTNs_1__c != '') {
                    isCTNsAvailable = true;
                }
                if(!isCTNsAvailable || RIforms[0].B2C_KM_Article_Number_1__c == null || RIforms[0].B2C_KM_Article_Number_1__c == '') {
                    return 'Click on save, before submitting the form.';
                }
                    
            }
        }
        
        if(!RIforms.isEmpty() && (RIforms[0].B2C_KM_Status__c == 'Rejected' || RIforms[0].B2C_KM_Status__c == 'Closed')){
            return 'You are not allowed to submit this as status is ' + RIforms[0].B2C_KM_Status__c + '.';
        }
        
        if(!RIforms.isEmpty() && (RIforms[0].B2C_KM_Status__c != 'Draft' && RIforms[0].CreatedById != userinfo.getuserid())){
            return 'You do not have permission to perform this action!';
        }
        
        if(!RIforms.isEmpty() && (RIforms[0].B2C_KM_Status__c != 'Draft')){
            return 'This record has been already submitted.';
        }
        
        if(!RIforms.isEmpty() && RIforms[0].Assigned_Products__c == null && RIforms[0].RecordType.DeveloperName == 'B2C_KM_New_Article_Request'){
            return 'Please assign the products using the "Assign Product" button.';
        }
        
        List<ContentDocumentLink> cdlList = [SELECT ContentDocumentId, Id, LinkedEntityId
                                             FROM ContentDocumentLink
                                             WHERE LinkedEntityId = :recordId
                                             LIMIT 1000
                                            ];
        
        if(cdlList.isEmpty() && RIforms[0].RecordType.DeveloperName == 'B2C_KM_New_Article_Request' ){
            return 'Always upload all documents, images, and videos necessary for writing or updating the content. Your request will not be picked up when essential files are missing.';
        } else {
            String message = CallSharingQueue(recordId);
            if(message == 'Your request has been submitted successfully!') {
                RIforms[0].B2C_KM_Status__c = 'New';
                update RIforms;
            }
            return message;
        }
    }
    
    public static String CallSharingQueue(String recordId) {
        // Create a set of User Id for already having record access.
        List<B2C_KM_Request_Intake__Share> sharedRIs = [SELECT Id, ParentId, UserOrGroupId FROM B2C_KM_Request_Intake__Share WHERE ParentId = :recordId];
        Map<id, B2C_KM_Request_Intake__Share> ShareRIByUserId = new Map<id, B2C_KM_Request_Intake__Share>();
        if(!sharedRIs.isEmpty()) {
            for(B2C_KM_Request_Intake__Share shareRI : sharedRIs) {
                ShareRIByUserId.put(shareRI.UserOrGroupId, shareRI);
            }
        }
        // Share record manual - code starts
        List<Group> queueRIQueue = [SELECT Name, Id, DeveloperName FROM Group WHERE DeveloperName = 'B2C_KM_Content_Intake_Queue' LIMIT 1];
        List<GroupMember> queueRIQueueMember = new List<GroupMember>();
        
        if(queueRIQueue.isEmpty()) {
            return 'It seems "Content Intake Queue" not available.';
        } else {
            queueRIQueueMember = [SELECT Id, GroupId, UserOrGroupId,UserOrGroup.IsActive  FROM GroupMember Where GroupId = :queueRIQueue[0].Id];
        }
        
        if(queueRIQueueMember.isEmpty()) {
            return 'Please add users in "Content Intake Queue" and try again.';
        }
        
        Set<Id> queueMemberId = new Set<Id>();
        
        for(GroupMember queueMember : queueRIQueueMember) {
            
            //Updated if condition by Nithin Vemula to exclude inactive users (US-3544278)
            if( ( !ShareRIByUserId.containsKey(queueMember.UserOrGroupId)) && ( ( queueMember.UserOrGroupId.getSObjectType() == User.SObjectType && queueMember.UserOrGroup.IsActive) 
                || (queueMember.UserOrGroupId.getSObjectType() != User.SObjectType) ) ){
                queueMemberId.add(queueMember.UserOrGroupId);
            }
        }
        
        if(queueMemberId.isEmpty()) {
            return 'Your request has already been submitted.';
        }
        
        List<B2C_KM_Request_Intake__Share> RIShareList = new List<B2C_KM_Request_Intake__Share>();
        
        for(String uId : queueMemberId) {
            B2C_KM_Request_Intake__Share RIShare = new B2C_KM_Request_Intake__Share();
            RIShare.AccessLevel = 'Edit';
            RIShare.ParentId = recordId;
            RIShare.RowCause = 'Manual';
            RIShare.UserOrGroupId = uId;
            
            RIShareList.add(RIShare);
                
        }
        
        if(RIShareList.isEmpty() && queueRIQueueMember.isEmpty()) {
            return 'This record has not been shared with any one.';
        }
        
        insert RIShareList;
        
        return 'Your request has been submitted successfully!';
    }
    
    @AuraEnabled
    public static String GetRecordTypeName(String recordId) {
        List<Knowledge_Article__kav> kavs = [SELECT RecordType.DeveloperName FROM Knowledge_Article__kav WHERE Id=:recordId LIMIT 1];
        if(!kavs.isEmpty()) {
            String recordTypeName = kavs[0].RecordType.DeveloperName;
            return recordTypeName;
        }
        return '';
    }
    
    @AuraEnabled
    public static String UpdateRequestIntake(B2C_KM_Request_Intake__c recordDetails) {
        try {
            update recordDetails;
            return 'success';
        } catch (Exception e) {
            System.debug('Error-- '+ e.getMessage());
            return e.getMessage();
        }
    }
    
    @AuraEnabled
    public static B2C_KM_Request_Intake__c GetRequestIntake(String recordId) {
        List<B2C_KM_Request_Intake__c> requestIntakes = [SELECT Id, B2C_KM_Modification_details__c, B2C_KM_Remove_CTN__c,
                                                         B2C_KM_Add_CTNs_1__c, B2C_KM_Add_CTNs_2__c, B2C_KM_Add_CTNs_3__c,
                                                         B2C_KM_Add_CTNs_4__c, B2C_KM_Add_CTNs_5__c, B2C_KM_Add_CTNs_6__c,
                                                         B2C_KM_Add_CTNs_7__c, B2C_KM_Add_CTNs_8__c, B2C_KM_Add_CTNs_9__c,
                                                         B2C_KM_Add_CTNs_10__c, B2C_KM_Add_CTNs_11__c, B2C_KM_Add_CTNs_12__c,
                                                         B2C_KM_Add_CTNs_13__c, B2C_KM_Add_CTNs_14__c, B2C_KM_Add_CTNs_15__c,
                                                         B2C_KM_Add_CTNs_16__c, B2C_KM_Add_CTNs_17__c, B2C_KM_Add_CTNs_18__c,
                                                         B2C_KM_Add_CTNs_19__c, B2C_KM_Add_CTNs_20__c, B2C_KM_Status__c,
                                                         B2C_KM_Article_Number_1__c, B2C_KM_Article_Number_2__c, B2C_KM_Article_Number_3__c,
                                                         B2C_KM_Article_Number_4__c, B2C_KM_Article_Number_5__c, B2C_KM_Article_Number_6__c,
                                                         B2C_KM_Article_Number_7__c, B2C_KM_Article_Number_8__c, B2C_KM_Article_Number_9__c,
                                                         B2C_KM_Article_Number_10__c, B2C_KM_Article_Number_11__c, B2C_KM_Article_Number_12__c,
                                                         B2C_KM_Article_Number_13__c, B2C_KM_Article_Number_14__c, B2C_KM_Article_Number_15__c,
                                                         B2C_KM_Article_Number_16__c, B2C_KM_Article_Number_17__c, B2C_KM_Article_Number_18__c,
                                                         B2C_KM_Article_Number_19__c, B2C_KM_Article_Number_20__c,
                                                         B2C_KM_Remove_CTNs_1__c, B2C_KM_Remove_CTNs_2__c, B2C_KM_Remove_CTNs_3__c,
                                                         B2C_KM_Remove_CTNs_4__c, B2C_KM_Remove_CTNs_5__c, B2C_KM_Remove_CTNs_6__c,
                                                         B2C_KM_Remove_CTNs_7__c, B2C_KM_Remove_CTNs_8__c, B2C_KM_Remove_CTNs_9__c,
                                                         B2C_KM_Remove_CTNs_10__c, B2C_KM_Remove_CTNs_11__c, B2C_KM_Remove_CTNs_12__c,
                                                         B2C_KM_Remove_CTNs_13__c, B2C_KM_Remove_CTNs_14__c, B2C_KM_Remove_CTNs_15__c,
                                                         B2C_KM_Remove_CTNs_16__c, B2C_KM_Remove_CTNs_17__c, B2C_KM_Remove_CTNs_18__c,
                                                         B2C_KM_Remove_CTNs_19__c, B2C_KM_Remove_CTNs_20__c,
                                                         B2C_KM_Translation_Article_Number_1__c, B2C_KM_Translation_Article_Number_10__c, 
                                                         B2C_KM_Translation_Article_Number_11__c, B2C_KM_Translation_Article_Number_12__c, 
                                                         B2C_KM_Translation_Article_Number_13__c, B2C_KM_Translation_Article_Number_14__c, 
                                                         B2C_KM_Translation_Article_Number_15__c, B2C_KM_Translation_Article_Number_16__c, 
                                                         B2C_KM_Translation_Article_Number_17__c, B2C_KM_Translation_Article_Number_18__c, 
                                                         B2C_KM_Translation_Article_Number_19__c, B2C_KM_Translation_Article_Number_2__c, 
                                                         B2C_KM_Translation_Article_Number_20__c, B2C_KM_Translation_Article_Number_3__c, 
                                                         B2C_KM_Translation_Article_Number_4__c, B2C_KM_Translation_Article_Number_5__c, 
                                                         B2C_KM_Translation_Article_Number_6__c, B2C_KM_Translation_Article_Number_7__c, 
                                                         B2C_KM_Translation_Article_Number_8__c, B2C_KM_Translation_Article_Number_9__c, 
                                                         B2C_KM_Translation_Language_1__c, B2C_KM_Translation_Language_10__c, 
                                                         B2C_KM_Translation_Language_11__c, B2C_KM_Translation_Language_12__c, 
                                                         B2C_KM_Translation_Language_13__c, B2C_KM_Translation_Language_14__c, 
                                                         B2C_KM_Translation_Language_15__c, B2C_KM_Translation_Language_16__c, 
                                                         B2C_KM_Translation_Language_17__c, B2C_KM_Translation_Language_18__c, 
                                                         B2C_KM_Translation_Language_19__c, B2C_KM_Translation_Language_2__c, 
                                                         B2C_KM_Translation_Language_20__c, B2C_KM_Translation_Language_3__c, 
                                                         B2C_KM_Translation_Language_4__c, B2C_KM_Translation_Language_5__c, 
                                                         B2C_KM_Translation_Language_6__c, B2C_KM_Translation_Language_7__c, 
                                                         B2C_KM_Translation_Language_8__c, B2C_KM_Translation_Language_9__c,
                                                         B2C_KM_Assigned_CTNs_1__c, B2C_KM_Assigned_CTNs_10__c,
                                                         B2C_KM_Assigned_CTNs_11__c, B2C_KM_Assigned_CTNs_12__c,
                                                         B2C_KM_Assigned_CTNs_13__c, B2C_KM_Assigned_CTNs_14__c,
                                                         B2C_KM_Assigned_CTNs_15__c, B2C_KM_Assigned_CTNs_16__c,
                                                         B2C_KM_Assigned_CTNs_17__c, B2C_KM_Assigned_CTNs_18__c,
                                                         B2C_KM_Assigned_CTNs_19__c, B2C_KM_Assigned_CTNs_2__c,
                                                         B2C_KM_Assigned_CTNs_20__c, B2C_KM_Assigned_CTNs_3__c,
                                                         B2C_KM_Assigned_CTNs_4__c, B2C_KM_Assigned_CTNs_5__c,
                                                         B2C_KM_Assigned_CTNs_6__c, B2C_KM_Assigned_CTNs_7__c,
                                                         B2C_KM_Assigned_CTNs_8__c, B2C_KM_Assigned_CTNs_9__c,
                                                         B2C_KM_Available_Translations_1__c, B2C_KM_Available_Translations_10__c,
                                                         B2C_KM_Available_Translations_11__c, B2C_KM_Available_Translations_12__c,
                                                         B2C_KM_Available_Translations_13__c, B2C_KM_Available_Translations_14__c,
                                                         B2C_KM_Available_Translations_15__c, B2C_KM_Available_Translations_16__c,
                                                         B2C_KM_Available_Translations_17__c, B2C_KM_Available_Translations_18__c,
                                                         B2C_KM_Available_Translations_19__c, B2C_KM_Available_Translations_2__c,
                                                         B2C_KM_Available_Translations_20__c, B2C_KM_Available_Translations_3__c,
                                                         B2C_KM_Available_Translations_4__c, B2C_KM_Available_Translations_5__c,
                                                         B2C_KM_Available_Translations_6__c, B2C_KM_Available_Translations_7__c,
                                                         B2C_KM_Available_Translations_8__c, B2C_KM_Available_Translations_9__c,
                                                         B2C_KM_Translations_Needed__c, B2C_KM_Select_the_Languages__c,
                                                         B2C_KM_Request_Type__c, B2C_KM_Knowledge_Article_Id__c
                                                         FROM B2C_KM_Request_Intake__c
                                                         WHERE Id=:recordId LIMIT 1
                                                        ];
        if(!requestIntakes.isEmpty()) {
            return requestIntakes[0];
        }
        return null;
    }
    
    @AuraEnabled
    public static Knowledge_Article__kav GetArticleDetails(String kavId) {
        List<Knowledge_Article__kav> kavList= [SELECT Id, ArticleNumber, Title, RecordType.DeveloperName,
                                               Language, PublishStatus, All_CTN_Information__c
                                               FROM Knowledge_Article__kav
                                               WHERE Id = :kavId
                                              ];
        if(!kavList.isEmpty()) {
            return kavList[0];
        }
        return null;
    }
    
    @AuraEnabled
    public static List<Knowledge_Article__kav> GetArticleTranslations(String recordId) {
        List<Knowledge_Article__kav> kavs = [SELECT ArticleNumber FROM Knowledge_Article__kav WHERE Id=:recordId LIMIT 1];
        Map<string, String> mapOfLang = new Map<String, String>();
        if(!kavs.isEmpty()) {
            List<Knowledge_Article__kav> kavTranslations = [SELECT ToLabel(Language), PublishStatus FROM Knowledge_Article__kav WHERE ArticleNumber =:kavs[0].ArticleNumber AND IsMasterLanguage = false];
			if(!kavTranslations.isEmpty()) {
                return kavTranslations;
            }
        }
        return null;
    }
    
    @AuraEnabled
    public static List<sObject> fetchLookUpValues(String searchKeyWord, String ObjectName, List<sObject> ExcludeitemsList) {
        String searchKey = '%' + searchKeyWord + '%';
        List <sObject> returnList = new List <sObject>();
        String sQuery =  'SELECT Business_Group_Code__c,Business_Group_Name__c,Business_Unit_Code__c,Business_Unit_Name__c,Id,Main_Article_Group_Code__c,Main_Article_Group_Name__c,Name,Product_Name__c FROM Master_Product__c WHERE Name LIKE: searchKey order by Name ASC limit 100';
        
        List <sObject> lstOfRecords = Database.query(sQuery);
        for (sObject obj: lstOfRecords) {
            returnList.add(obj);
        }
        
        return returnList;
    }
    
    @AuraEnabled
    public static List <String> getPiklistValues() {
        List<String> plValues = new List<String>();
        //Get the object type from object name. Here I've used custom object Book.
		Schema.SObjectType objType = B2C_KM_Request_Intake__c.sObjectType;
        
        //Describe the sObject using its object type.
        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
        
        //Get the specific field information from field name. Here I've used custom field Genre__c of Book object.
        Schema.DescribeFieldResult objFieldInfo = objDescribe.fields.getMap().get('B2C_KM_Select_the_Languages__c').getDescribe();
        
        //Get the picklist field values.
        List<Schema.PicklistEntry> picklistvalues = objFieldInfo.getPicklistValues();
        
        //Add the picklist values to list.
        for(Schema.PicklistEntry plv: picklistvalues) {
            plValues.add(plv.getValue());
        }
        plValues.sort();
        return plValues;
    }
}