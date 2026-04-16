public class B2C_PTP_FAQTopichandler {

    public static void checkLocaleOfFAQTopic(List<FAQ_Topic__c> faqTopics)
    {    
        map<String,String> maplocaleidToLocaleId = new map<String,String>();
        String currentUserId = userinfo.getUserId();
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        if(profileName != 'CMS Super User' && profileName != 'System Administrator'){
        list<GroupMember> listGroupIdAndNames = [SELECT GroupId,Group.Name FROM GroupMember WHERE UserOrGroupId =: currentUserId ];
        system.debug('listGroupIdAndNames===='+listGroupIdAndNames);
        //country names
        Set<String> userCountrySet = new Set<String>();
        if(listGroupIdAndNames != null && !listGroupIdAndNames.isEmpty()){
            for(GroupMember grpObj : listGroupIdAndNames ){
            userCountrySet.add(grpObj.Group.Name);
            }
        } 
        system.debug('userCountrySet===='+userCountrySet);      
        List<Locale__c> listLocale =[SELECT Loacle_Id__c,Country_Code__c,SFDC_Language_ID__c,PTP_Public_Group_Name__c FROM Locale__c WHERE PTP_Public_Group_Name__c IN: userCountrySet];
        system.debug('listLocale==='+listLocale);
        if(listLocale != null && listLocale.size() >0){
        for(Locale__c localeObj : listLocale){
            if(localeObj.Country_Code__c != null && localeObj.Loacle_Id__c != null && !maplocaleidToLocaleId.containsKey(localeObj.Id))
                maplocaleidToLocaleId.put(String.ValueOf(localeObj.Id),String.ValueOf(localeObj.Id));
         }
        } 
       }
       Map<Id, FAQ__c> faqMap = new Map<Id, FAQ__c>([SELECT Id, Locale__c FROM FAQ__c]);
        for(FAQ_Topic__c faqtopic: faqTopics)
        {   
            FAQ__c faq = faqMap.get(faqtopic.FAQ__c);
            if(maplocaleidToLocaleId!= null && maplocaleidToLocaleId.size() > 0 && !maplocaleidToLocaleId.keySet().contains(faq.Locale__c)){
                faqtopic.addError('You are not allowed to Update FAQ Topic because of selected locale in FAQ');
            }
        }
    }
    
    public static void checkDeleteFAQTopic(List<FAQ_Topic__c> faqTopics)
    {    
        map<String,String> maplocaleidToLocaleId = new map<String,String>();
        String currentUserId = userinfo.getUserId();
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        if(profileName != 'CMS Super User' && profileName != 'System Administrator'){
        list<GroupMember> listGroupIdAndNames = [SELECT GroupId,Group.Name FROM GroupMember WHERE UserOrGroupId =: currentUserId ];
        system.debug('listGroupIdAndNames===='+listGroupIdAndNames);
        //country names
        Set<String> userCountrySet = new Set<String>();
        if(listGroupIdAndNames != null && !listGroupIdAndNames.isEmpty()){
            for(GroupMember grpObj : listGroupIdAndNames ){
            userCountrySet.add(grpObj.Group.Name);
            }
        } 
        system.debug('userCountrySet===='+userCountrySet);      
        List<Locale__c> listLocale =[SELECT Loacle_Id__c,Country_Code__c,SFDC_Language_ID__c,PTP_Public_Group_Name__c FROM Locale__c WHERE PTP_Public_Group_Name__c IN: userCountrySet];
        system.debug('listLocale==='+listLocale);
        if(listLocale != null && listLocale.size() >0){
        for(Locale__c localeObj : listLocale){
            if(localeObj.Country_Code__c != null && localeObj.Loacle_Id__c != null && !maplocaleidToLocaleId.containsKey(localeObj.Id))
                maplocaleidToLocaleId.put(String.ValueOf(localeObj.Id),String.ValueOf(localeObj.Id));
         }
        } 
       }        
       Map<Id, FAQ__c> faqMap = new Map<Id, FAQ__c>([SELECT Id, Locale__c FROM FAQ__c]);
        for(FAQ_Topic__c faqtopic: faqTopics)
        {   
            FAQ__c faq = faqMap.get(faqtopic.FAQ__c);
            if(maplocaleidToLocaleId!= null && maplocaleidToLocaleId.size() > 0 && !maplocaleidToLocaleId.keySet().contains(faq.Locale__c)){
            faqtopic.addError('You are not allowed to Delete the FAQ Topic of selected locale');
            }
        } 
    }
}