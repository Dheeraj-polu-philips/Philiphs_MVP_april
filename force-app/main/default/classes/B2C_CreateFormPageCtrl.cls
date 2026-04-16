public without sharing class B2C_CreateFormPageCtrl {
    
    public Boolean isNewApp {get; set;}
    public String keyVal {get; set;}
    public String recId {get; set;}
    public String domainVal {get; set;}

    ApexPages.StandardSetController mycon; 
    public B2C_CreateFormPageCtrl(ApexPages.StandardSetController controller) {
        mycon = controller;
        string curRecId = ApexPages.CurrentPage().getparameters().get('id');
        string curKey = ApexPages.CurrentPage().getparameters().get('phKey');
        string domVal = ApexPages.CurrentPage().getparameters().get('domKey');
        recId  = curRecId != NULL ? curRecId : NULL ;
        keyVal = curKey != NULL ? curKey : NULL ;
        domainVal = domVal != NULL ? domVal : NULL;
    }
    public PageReference appNameMethod() {
        List<UserAppInfo> userAppInfo = new List<UserAppInfo>();
        userAppInfo = [SELECT Id, AppDefinitionId FROM UserAppInfo WHERE UserId = :UserInfo.getUserId() LIMIT 1];
        if(!userAppInfo.isEmpty() && userAppInfo[0].AppDefinitionId != NULL && !Test.isRunningTest()){
            List<AppDefinition> appDefinition = new List<AppDefinition>();
            appDefinition = [SELECT Id,DeveloperName,DurableId, Label FROM AppDefinition Where DurableId = :userAppInfo[0].AppDefinitionId LIMIT 1];
            if(!appDefinition.isEmpty() && appDefinition[0].DeveloperName == 'B2C_Salesforce_RSE'){
                isNewApp = true;
            }
        }
        
        if(isNewApp != NULL && isNewApp){
            String cmpUrl = '/lightning/cmp/c__b2cCreateFormComp';
            PageReference pageRef1 = new PageReference(cmpUrl);
            if(keyVal != NULL){
                pageRef1.getParameters().put('c__phKey',keyVal);
            } else if(recId != NULL){
                pageRef1.getParameters().put('c__recId',recId);
            }
            if(domainVal != NULL){
                pageRef1.getParameters().put('c__domKey',domainVal);
            }
            return pageRef1;
        }else{
            String url = '/lightning/o/Case/new?useRecordTypeCheck=1';
            if(recId != NULL){
                Id recdId = Id.valueOf(recId);
                String objName = recdId.getSObjectType().getDescribe().getName();
                if(objName == 'Asset'){
                    url =  url + '&defaultFieldValues=AssetId='+recdId;
                    List<Asset> astLst = [SELECT Id,AccountId FROM Asset Where Id =: recdId];
                    if(astLst != NULL && astLst.size()>0){
                        url =  url + ',AccountId='+astLst[0].AccountId;
                    }
                }else if(objName == 'Account'){
                    url =  url + '&defaultFieldValues=AccountId='+recdId;
                }
            }
            PageReference pageRef2 = new PageReference(url);
            
            return pageRef2;
        }
    }
    
}