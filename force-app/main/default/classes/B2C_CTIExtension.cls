global without sharing class B2C_CTIExtension implements purecloud.CTIExtension.ScreenPop {
    public String onScreenPop(String data) {
        String vfPageName = 'B2C_CreateCasePage';
        String vfPageUrl = '/'+'apex'+'/'+vfPageName;
        Map<String, Object> screenPopData = (Map<String, Object>) JSON.deserializeUntyped(data);
        Map<String, Object> dataToReturn = new Map<String, Object>();
        String searchParam = (String) screenPopData.get('searchValue');
        Map<String, Object> interactionData = (Map<String, Object>) screenPopData.get('interaction');
        if (String.isNotBlank(searchParam)) {
            List<Account> accountLst = new List<Account> ();
            String queueNameVal;
            accountLst = [SELECT Id,Name,PersonHomePhone,PersonOtherPhone,PersonMobilePhone,IsDeleted FROM Account WHERE  PersonOtherPhone=:searchParam OR PersonHomePhone=: searchParam OR  PersonMobilePhone =: searchParam order by LastModifiedDate desc LIMIT 1];
            if (!accountLst.isEmpty()) {
                dataToReturn.put('url', accountLst[0].Id);
                return JSON.serialize(dataToReturn);
            }
            if(interactionData != NULL && interactionData.get('queueName') != NULL){
                queueNameVal = (String) interactionData.get('queueName');
            }
            vfPageUrl += '?phKey='+EncodingUtil.urlEncode(searchParam , 'UTF-8');
            if(String.isNotBlank(queueNameVal)){
                vfPageUrl += '&domKey='+EncodingUtil.urlEncode(queueNameVal , 'UTF-8');
            }
            dataToReturn.put('url',vfPageUrl);
            return JSON.serialize(dataToReturn);
        }
        dataToReturn.put('url', vfPageUrl);
        return JSON.serialize(dataToReturn);
    }
}