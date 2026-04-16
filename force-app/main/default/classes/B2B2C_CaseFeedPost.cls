/**Author: Riddhi
Created Date:   09/07/2017
Description: US261080: Notifications to portal users via mentions.
**/  

Public inherited sharing class B2B2C_CaseFeedPost{
    Public static void fetchPortalUserCase(Map<Id,Id> caseProgIdMap){
        try {  
            Map<Id,Id> caseUserIdMap = new Map<Id,Id>();
            String caseNotificationMsg = Label.B2B2C_CaseNotificationMessage;
            if (caseProgIdMap != null &&  ! caseProgIdMap.isEmpty()) { 
                if (!caseProgIdMap.containsKey(null)) {
                    Map<Id,Contact> relatedConMap = new Map<Id,Contact>([SELECT Id, AccountId FROM Contact WHERE AccountId IN: caseProgIdMap.keyset() LIMIT 50000]); 
                    
                    //US279806 : Added the label for two admin profiles and used same for query 
                    string HcProfiles= Label.B2B2C_PartnerAdminProfile ;
                    list<string> HcProfileList = new list<string>();
                    HcProfileList = HcProfiles.split(',');
                    
                    if (relatedConMap != null &&  ! relatedConMap.isEmpty()) {
                        List<User> partnerAdminUserList = [SELECT Id, contactId, AccountId FROM User WHERE ContactID IN: relatedConMap.keyset() AND isActive = True AND Profile.Name in :HcProfileList LIMIT 50000];
                        //US279806 :changes ends
                        if (partnerAdminUserList != null && partnerAdminUserList.size() > 0) {
                            for (User partnerUser : partnerAdminUserList) {
                                if (relatedConMap.containsKey(partnerUser.contactId)) {
                                    contact con = relatedConMap.get(partnerUser.contactId);                                    
                                    if (caseProgIdMap.containsKey(partnerUser.AccountId)) {                                        
                                        caseUserIdMap.put(partnerUser.id,caseProgIdMap.get(con.AccountId));                                        
                                    }
                                } 
                            }
                        }
                    }
                    List<ConnectApi.BatchInput> batchInputs = new List<ConnectApi.BatchInput>();
                    
                    for (id userIdKey : caseUserIdMap.keyset()) {
                        ConnectApi.FeedItemInput feedItemInput = new ConnectApi.FeedItemInput();
                        ConnectApi.MentionSegmentInput mentionSegmentInput = new ConnectApi.MentionSegmentInput();
                        ConnectApi.MessageBodyInput messageBodyInput = new ConnectApi.MessageBodyInput();
                        ConnectApi.TextSegmentInput textSegmentInput = new ConnectApi.TextSegmentInput();
                        
                        messageBodyInput.messageSegments = new List<ConnectApi.MessageSegmentInput>();
                        mentionSegmentInput.id = userIdKey;
                  
                        messageBodyInput.messageSegments.add(mentionSegmentInput);
                        feedItemInput.visibility = ConnectApi.FeedItemVisibilityType.AllUsers;
                        
                        textSegmentInput.text = '\n'+ caseNotificationMsg;
                        messageBodyInput.messageSegments.add(textSegmentInput);
                        
                        feedItemInput.body = messageBodyInput;
                        feedItemInput.feedElementType = ConnectApi.FeedElementType.FeedItem;
                        feedItemInput.subjectId =   caseUserIdMap.get(userIdKey);
                        
                        ConnectApi.BatchInput batchInput = new ConnectApi.BatchInput(feedItemInput);
                        batchInputs.add(batchInput);                        
                    }
                    if (!Test.IsRunningTest()) {
                        ConnectApi.ChatterFeeds.postFeedElementBatch(Network.getNetworkId(), batchinputs);
                    }
                }
            }
        }
        Catch(Exception e) {
            System.debug('An Error occurs'+e.getLineNumber()+':-'+ e.getMessage() );
        }
    }    
}