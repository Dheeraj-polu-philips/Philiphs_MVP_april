public class B2C_PTP_FAQhandler {
     private static final String ERR_DUPLICATE_FAQ_LOCALE =
    'You can not create new FAQ as FAQ with same locale already exist.';
     
    public static void checkLocaleOfUser(List<FAQ__c> faqs)
    {        
        map<String,String> maplocaleidToLocaleId = new map<String,String>();
        String currentUserId = userinfo.getUserId();
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        System.debug('profileName>>>>'+profileName);
        if(profileName != 'CMS Super User' && profileName != 'System Administrator'){
        list<GroupMember> listGroupIdAndNames = [SELECT GroupId,Group.Name FROM GroupMember WHERE UserOrGroupId =: currentUserId ];
        system.debug('listGroupIdAndNames===='+listGroupIdAndNames);
        //country names
        Set<String> userCountrySet = new Set<String>();
        if(listGroupIdAndNames != null && !listGroupIdAndNames.isEmpty()){
            for(GroupMember grpObj : listGroupIdAndNames ){
            userCountrySet.add(grpObj.Group.Name);
                System.debug('userCountrySet>>>>>?????'+userCountrySet);
            }
        } 
        system.debug('userCountrySet===='+userCountrySet);      
        List<Locale__c> listLocale =[SELECT Loacle_Id__c,Country_Code__c,SFDC_Language_ID__c,PTP_Public_Group_Name__c FROM Locale__c WHERE PTP_Public_Group_Name__c IN: userCountrySet OR PTP_Public_DA_Group_Name__c IN: userCountrySet OR PTP_Public_PH_Group_Name__c IN: userCountrySet];
        system.debug('listLocale==='+listLocale);
        if(listLocale != null && listLocale.size() >0){
        for(Locale__c localeObj : listLocale){
        System.debug('maplocaleidToLocaleId>>>>>'+maplocaleidToLocaleId);
            System.debug('localeObj>>>????'+localeObj);
            if(localeObj.Country_Code__c != null && localeObj.Loacle_Id__c != null && !maplocaleidToLocaleId.containsKey(localeObj.Id))
                maplocaleidToLocaleId.put(String.ValueOf(localeObj.Id),String.ValueOf(localeObj.Id));
            }
        }  
       }      
           for(FAQ__c faq: faqs)
            {
                System.debug('maplocaleidToLocaleId>>>>>'+maplocaleidToLocaleId);
           // System.debug('localeObj>>>????'+localeObj);
                if(maplocaleidToLocaleId!= null && maplocaleidToLocaleId.size() > 0 && !maplocaleidToLocaleId.keySet().contains(faq.Locale__c)){
                faq.addError('You are not allowed to Create/Update in the selected locale');
                }
            }
      }
    public static void checkDeleteFAQ(List<FAQ__c> faqs)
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
       for(FAQ__c faq: faqs)
            {
                if(maplocaleidToLocaleId!= null && maplocaleidToLocaleId.size() > 0 && !maplocaleidToLocaleId.keySet().contains(faq.Locale__c)){
                faq.addError('You are not allowed to Delete the FAQ of selected locale');
                }
            }
    }
    public static void checkDuplicateFAQperlocale(List<FAQ__c> faqs)
    {
        Id profileId = UserInfo.getProfileId();
        String profileName = [
            SELECT Name FROM Profile WHERE Id = :profileId
        ].Name;
        
        if (profileName != 'System Administrator') {
            
            // 🔹 Collect Locale IDs
            Set<Id> localeIds = new Set<Id>();
            for (FAQ__c faq : faqs) {
                if (faq.Locale__c != null) {
                    localeIds.add(faq.Locale__c);
                }
            }
            
            // 🔹 Query once (outside loop)
            Set<Id> existingLocaleIds = new Set<Id>();
            if (!localeIds.isEmpty()) {
                for (FAQ__c f : [
                    SELECT Locale__c
                    FROM FAQ__c
                    WHERE Locale__c IN :localeIds
                ]) {
                    existingLocaleIds.add(f.Locale__c);
                }
            }
            
            // 🔹 Same validation logic
            for (FAQ__c faq : faqs) {
                if (faq.Locale__c != null &&
                    existingLocaleIds.contains(faq.Locale__c)) {
                        
                        faq.addError(
                            ERR_DUPLICATE_FAQ_LOCALE
                        );
                    }
            }
        }
    }

    public static void checkFAQLocaleChanged(List<FAQ__c> faqs)
    {
      Id profileId=userinfo.getProfileId();
      String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
      if(profileName != 'System Administrator'){
          for(FAQ__c faq: faqs)
          {
             FAQ__c oldfaq = (FAQ__c)Trigger.oldMap.get(faq.Id);
             if(oldfaq.Locale__c != faq.Locale__c)
             faq.addError('You can not update FAQ Locale');
          }
        }
    }
}