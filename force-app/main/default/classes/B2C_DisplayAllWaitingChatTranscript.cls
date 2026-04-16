public without sharing class B2C_DisplayAllWaitingChatTranscript {
    public class waitingChatWrap{
        @AuraEnabled
        public Id chatTranscriptId{get; set;}
        @AuraEnabled
        public string chatTranscriptName{get; set;}
        @AuraEnabled
        public string chatButtonName{get; set;}
        @AuraEnabled
        public String requestTime{get; set;}
        @AuraEnabled
        public Decimal rangeWaitingTime{get; set;}        
        
        public waitingChatWrap(Id chatTranscriptId, string chatTranscriptName,string chatButtonName,DateTime requestTime,Decimal rangeWaitingTime){
            this.chatTranscriptId = chatTranscriptId;  
            this.chatTranscriptName = chatTranscriptName;
            this.chatButtonName = chatButtonName;
            this.rangeWaitingTime = rangeWaitingTime;
            if(requestTime!= NULL){
                this.requestTime = requestTime.format();
            }else{
                this.requestTime = NULL;
            } 
        }
    }
    @AuraEnabled
    public static List<waitingChatWrap> getLiveChatTranscriptData(){
        Set<Id> GroupIdSet = new Set<Id>();
        Set<Id> QueueIdSet = new Set<Id>();
        Set<Id> LiveChatButtonIdSet = new Set<Id>();
        List<LiveChatTranscript> chatTransList = new  List<LiveChatTranscript>();
        List<waitingChatWrap> wrapList = new List<waitingChatWrap>();
        
        // Find the logged in User belonging queue
        for(GroupMember member : [Select GroupId, Group.Type from GroupMember where UserOrGroupId =: UserInfo.getUserId() and (Group.Type = 'Regular' or Group.Type = 'Queue')]){
            if(member.Group.Type == 'Regular'){
                GroupIdSet.add(member.GroupId);
            } else{
                QueueIdSet.add(member.GroupId);
            }
        }
        //If Public Group Found
        if(!GroupIdSet.isEmpty()){
            for(GroupMember Qmember : [Select GroupId, Group.Type from GroupMember where UserOrGroupId IN: GroupIdSet and Group.Type = 'Queue']){
                QueueIdSet.add(Qmember.GroupId);
            }
        }
        //Find chat button Id associated with Queue
        if(!QueueIdSet.isEmpty()){
            for(LiveChatButton chatBut : [SELECT Id,QueueId,DeveloperName,MasterLabel,RoutingConfigurationId,Type from LiveChatButton where QueueId IN: QueueIdSet]){
                LiveChatButtonIdSet.add(chatBut.Id);
            }
        }
        //Find the waiting chat transcripts for those chat buttons
        if(!LiveChatButtonIdSet.isEmpty()){
            chatTransList = [SELECT Id, Name, Status, Range_Waiting_Time__c, RequestTime, LiveChatButtonId, LiveChatButton.DeveloperName FROM LiveChatTranscript Where Status='Waiting' and LiveChatButtonId IN: LiveChatButtonIdSet];
        }
        
        for(LiveChatTranscript chatTrans : chatTransList){
            wrapList.add(new waitingChatWrap(chatTrans.Id,chatTrans.Name,chatTrans.LiveChatButton.DeveloperName,chatTrans.RequestTime,chatTrans.Range_Waiting_Time__c));
        }
        
        return wrapList;
    }
    
}