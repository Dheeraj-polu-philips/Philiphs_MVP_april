/**
 * Created by jevgenisa on 23.07.2021.
 */

public virtual class AuraPdController {

    class AuraPdControllerException extends Exception{}

    @AuraEnabled
    public static Connection getConnection(Id recordId, String sObjectType){
        return new AuraPdController().getConnectionImpl(recordId, sObjectType);
    }


    public Connection getConnectionImpl(Id recordId, String sObjType){
        try {
            String externalId = recordId!=null ? getExternalId(recordId) : null;
            return new Connection(getAccessToken(), getRemoteUrl(externalId, sObjType), externalId);
        }
        catch(Exception e){
            System.debug(e);
            throw new AuraHandledException(e.getMessage());
        }
    }

    protected virtual String getAccessToken(){
        return new PersonalDataService().getAccessToken();
    }

    private String getRemoteUrl(String externalId, String sObjType) {
        if (sObjType=='Account')
            return PersonalData__c.getOrgDefaults().Base_Url__c +'/api/accounts'+(externalId!=null ? '/'+externalId : '');
        throw new AuraPdControllerException('Object not supported');
    }

    @TestVisible
    class Connection{
        Connection(String token,String endpoint,String externalId){
            this.endpoint=endpoint;
            this.token=token;
            this.externalId=externalId;
        }
        @AuraEnabled
        public String endpoint;
        @AuraEnabled
        public String token;
        @AuraEnabled
        public String externalId;

    }

    private String getExternalId(Id recordId){
        if(recordId.getSobjectType()==Schema.Account.SObjectType)
            return [SELECT PDLocalId__c  FROM Account WHERE Id=:recordId LIMIT 1].PDLocalId__c ;
        throw new AuraPdControllerException('Object not supported');
    }

}