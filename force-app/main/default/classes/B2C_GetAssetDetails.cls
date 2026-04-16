/*===================================================================================
* Class :          	B2C_GetAssetDetails 
* Author :          Saheli Pal/Srijan Saurya
* Version :         1.0
* Description :     This is the controller for showAsset lightning component and also for addAsset component
* Created Date :    21-March-2022
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
public class B2C_GetAssetDetails {
    /*
* MethodName : getAssetList
* Return tyep: List<AssetListWrapper>
* Desccription : Used in showAsset lightning component to show Asset information
*/
    @AuraEnabled
    public static List<AssetListWrapper> getAssetList(Id recordId, string objectName) {
        String cseId;
        
        List<Asset> assetList = new List<Asset>();
        switch on objectName {
            when 'LiveChatTranscript' {
                List<LiveChatTranscript> lctList = new List<LiveChatTranscript>([select id, CaseId from LiveChatTranscript where id =: recordId]);
                cseId = (String)lctList[0].get('CaseId');
            }
            when 'Case' {
                cseId = recordId;
            }
            when 'MessagingSession' {
                cseId = [Select Id, CaseId From MessagingSession Where Id =: recordId].CaseId;
            }
        }
        
        List<Case> caseList = new List<Case>([select id, AccountId, AssetId from case where id =:cseId]);
        
        System.debug('caseList :: ' + caseList);
        
        String accountId = (String)caseList[0].get('AccountId');
        String assetsId = (String)caseList[0].get('AssetId');
        
        System.debug('accountId :: ' + accountId);
        System.debug('assetsId :: ' + assetsId);
        
        List<AssetListWrapper> wrapAassetList = new List<AssetListWrapper>();
        //Added Null Check by Nithin
        if(accountId!=null)
        assetList = [select id, Name, AccountId, SerialNumber, PurchaseDate, Product2Id, Product2.Name from Asset where AccountId =:accountId];
        
        System.debug('assetList :: ' + assetList);
        
        if(!assetList.isEmpty()){
            For(Asset ast : assetList){
                AssetListWrapper asstWrap = new AssetListWrapper();
                asstWrap.Id = ast.Id;
                asstWrap.Name = ast.Name;
                asstWrap.SerialNumber = ast.SerialNumber;
                asstWrap.PurchaseDate = ast.PurchaseDate;
                if(ast.Id == assetsId){
                    asstWrap.assetPresent = True;
                }
                wrapAassetList.add(asstWrap);
            }
        }
       
        System.debug('wrapAassetList :: ' + wrapAassetList);
        return wrapAassetList;
    }
    /*
* MethodName : AssetListWrapper
* Desccription : Wrapper class for getAssetList method
*/
    public class AssetListWrapper{
        @AuraEnabled
        public Boolean assetPresent = false;
        @AuraEnabled
        public String Id;
        @AuraEnabled
        public String Name;
        @AuraEnabled
        public String SerialNumber;
        @AuraEnabled
        public DateTime PurchaseDate;
    }
    /*
* MethodName : attachToCase
* Return tyep: String
* Desccription : Used in showAsset lightning component
*/
    @AuraEnabled
    public static String attachToCase(string assetNumber,Id recordId, string objectName) {
        system.debug('assetnumber=='+assetNumber);
        list<Asset> astList = new list<Asset>([select Id, name, Medical_Device__c from Asset where name=:assetNumber limit 10]);
        String assetId = (String)astList[0].get('Id');
        String caseId;
        switch on objectName {
            when 'LiveChatTranscript' {
                List<LiveChatTranscript> lctList = new List<LiveChatTranscript>([select id, CaseId from LiveChatTranscript where id =:recordId]);
                caseId = (String)lctList[0].get('CaseId');
            }
            when 'Case' {
                caseId = recordId;
            }
            when 'MessagingSession' {
                caseId = [Select Id, CaseId From MessagingSession Where Id =: recordId].CaseId;
            }
        }
        
        List<Case> caseList = new List<Case>([select id, MDReason__c from case where id=: caseId]);
        List<Case> caseListNew = new List<Case>();
        if(astList[0].Medical_Device__c == true && (caseList[0].MDReason__c == null || caseList[0].MDReason__c == '')) {
            system.debug('before throwing custom exception');
            throw new AuraHandledException('Please select medical device reason before you add any medical device');
        }
        for(Case cs : caseList) { 
            cs.AssetId = assetId;
            caseListNew.add(cs);
        }
        Update caseListNew;
        return null;
    }
    /*
* MethodName : getAccountInfo
* Return tyep: Account
* Desccription : Used in addAsset lightning component
*/
    @AuraEnabled
    public static Account getAccountInfo(String recordId, string objectName) {
        String cseId;
        List<Asset> assetList = new List<Asset>();
        switch on objectName {
            when 'LiveChatTranscript' {
                List<LiveChatTranscript> lctList = new List<LiveChatTranscript>([select id, CaseId from LiveChatTranscript where id =: recordId]);
                cseId = (String)lctList[0].get('CaseId');
            }
            when 'Case' {
                cseId = recordId;
            }
            when 'MessagingSession' {
                cseId = [Select Id, CaseId From MessagingSession Where Id =: recordId].CaseId;
            }
        }
        system.debug('caseId-'+cseId);
        List<Case> caseList = new List<Case>([select id, AccountId from case where id =:cseId]);
        system.debug(caseList);
        String accountId = (String)caseList[0].get('AccountId');
        
        return [Select Id, Name From Account Where Id =:accountId Limit 1];
    }
    
    /*
* MethodName : getProdInfo
* Return tyep: String
* Desccription : Used in addAsset lightning component
*/
    @AuraEnabled
    public static String getProdInfo(String prodId) {
        String prodName = [Select Id, Name from Product2 Where Id =:prodId Limit 1].Name;
        return prodName + ' ['+system.now().format()+']';
    }
    
    /*
* MethodName : updateCaseInfo
* Return tyep: Void
* Desccription : Used in addAsset lightning component
*/
    @AuraEnabled
    public static void updateCaseInfo(Id recordId, string objectName, string assetPaylodId) {
        String cseId;
        switch on objectName {
            when 'LiveChatTranscript' {
                List<LiveChatTranscript> lctList = new List<LiveChatTranscript>([select id, CaseId from LiveChatTranscript where id =: recordId]);
                cseId = (String)lctList[0].get('CaseId');
            }
            when 'Case' {
                cseId = recordId;
            }
            when 'MessagingSession' {
                cseId = [Select Id, CaseId From MessagingSession Where Id =: recordId].CaseId;
            }
        }
        
        Case csc = new Case();
        csc.Id = cseId;
        csc.AssetId = assetPaylodId;
        try{
            update csc;
        }Catch(Exception e){
            System.debug('Exception --' +e);
        }
    }
    
}