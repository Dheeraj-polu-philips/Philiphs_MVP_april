/*Created Date: 22-06-2022
  Created By: Saheli Pal
  Description: Call in API for Sedgwick. XC receives request from Sedgwick via mulesoft to create case in Salesforce for OHC product(US Market).
*/

@RestResource(urlMapping='/v1/createOHCCase')
global class B2C_createOHCCase {
    private static final String apiName = 'SedgwickCallInAPI:: ';
    
    @httpPost
    global static void processPostReq() {
        final long startTime = System.currentTimeMillis();
        RestRequest restReq = RestContext.request;
        RestResponse restResp = RestContext.response;
        OHCWrapper wrapper;
        String reqJson;
        String targetCaseNumber;
        
        try {
            reqJson = restReq.requestBody.toString();
            System.debug(apiName+'reqJson='+reqJson);
            if(reqJson == null || reqJson == '') {
                throw new OHCException(400, new List<String>{'request payload cannot be blank/null'}, '');
            }
            wrapper = (OHCWrapper)JSON.deserialize(reqJson, OHCWrapper.class);
            validateInputPayload(wrapper);
            
            OHCModel ohcModel;
            if(wrapper.XC_Case.Operation == 'CREATE') {
                Account account = createAccount(wrapper);
                Asset asset = createAsset(wrapper, account);
                Id caseId = createCase(wrapper, account, asset);
                
                Map<String, Case> caseMap = new Map<String, Case>([select Id, CaseNumber from Case where Id =:caseId]);
                for(String cseId : caseMap.keySet()) {
                    targetCaseNumber = caseMap.get(cseId).CaseNumber;
                    break;
                }
                system.debug('Target case Number='+ targetCaseNumber);
                ohcmodel = new OHCModel(200, 'successfully processed the message', targetCaseNumber);
            }                   
            if(wrapper.XC_Case.Operation == 'UPDATE') {
                Account account = fetchAccount(wrapper.XC_Case.CaseNumber);
                Asset asset = fetchAsset(wrapper.XC_Case.CaseNumber);
                
                if(wrapper.XC_Case.Account.LastName != '') {
                    account = createAccount(wrapper);
                }
                else {
                    //account = updateAccount(wrapper, account);
                }
                
                if(wrapper.XC_Case.Asset.ProductCode != '') {
                    asset = createAsset(wrapper, account);
                }
                
                Case cse = updateCase(wrapper, account, asset);
                ohcmodel = new OHCModel(200, 'successfully processed the message', cse.CaseNumber);
            }
            restResp.statusCode = 200;
      	  	restResp.responseBody = blob.valueOf(JSON.serialize(ohcModel));
        }
        catch(OHCException ohcx) {
            System.debug(apiName+'Exception occurred while handling createOHCCase, errorMsg='+ohcx.getMessage()+', error='+ohcx.getStackTraceString());
            buildResponse(ohcx, restResp);
            logError(ohcx, wrapper, reqJson);
        }
        catch(Exception ex) {
            System.debug(apiName+'Exception occurred while handling createOHCCase, errorMsg='+ex.getMessage()+', error='+ex.getStackTraceString());
            buildResponse(ex, restResp);
            logError(ex, wrapper, reqJson);
        }
        finally {
            System.debug('API_NAME='+apiName+', TIME_TAKEN='+(System.currentTimeMillis()-startTime)+'ms'+', API_STATUS_CODE='+restResp.statusCode+', API_RESPONSE='+restResp.responseBody);
        }
    }
    
    private static Account createAccount(OHCWrapper wrapper) {
       List<Account> accList = new List<Account>();
        
       try {
            List<Account> existingAccounts = [select Id, lastName from Account where lastName =:wrapper.XC_Case.Account.LastName AND Is_Sedgwick_Account__c= true];
            if(existingAccounts.size() > 0) {
                System.debug('account exists in Salesforce');
            }
            else {
                RecordType personAccountRecordType = B2C_AccountDAO.getPersonAccountRecordType();
                Account acc = new Account();
                acc.LastName = wrapper.XC_Case.Account.LastName;
                acc.RecordTypeId = personAccountRecordType.Id;
               // acc.PersonOtherCountry = 'United States';
               system.debug('Homecountry from wrapper'+wrapper.XC_Case.Account.personOtherCountry);
               	acc.PersonOtherCountry = wrapper.XC_Case.Account.personOtherCountry;
                acc.Is_Sedgwick_Account__c = true;
                accList.add(acc);
                insert accList;
            }
            
            Account account = new Account();
            List<Account> targetAccountList = [select Id, lastName from Account where lastName =:wrapper.XC_Case.Account.LastName AND Is_Sedgwick_Account__c= true];
            account.Id = targetAccountList[0].Id;
            system.debug('target account id >>'+account.Id);
            return account;
        }
        catch(Exception ex) {
            System.debug(apiName+'Exception occurred while creating Acount, ex='+ex.getStackTraceString());
            throw new OHCException(500, new List<String>{'Exception occurred while creating Acount'}, ex.getStackTraceString());
		}
    }
	
    private static Asset createAsset(OHCWrapper wrapper, Account account) {
        List<Asset> assetList = new List<Asset>();
        Map<String, Product2> productMap;
        
        try {
            productMap = new Map<String, Product2>([select Id, Name, Product_Country__c, ProductCode from product2 where Name=: wrapper.XC_Case.Asset.ProductCode and Product_Country__c =: wrapper.XC_Case.Asset.PrdCountryCode]);
            system.debug('productMap>>'+productMap);
            String assetName;
            if (productMap.size() > 0) {
                Asset asset = new Asset();
                asset.AccountId = account.Id;
                asset.SerialNumber = wrapper.XC_Case.Asset.SerialNumber;
                for(String productId : productMap.keySet()) {
                    assetName = productMap.get(productId).Name;
                    asset.Product2Id = productMap.get(productId).Id;
                    break;
                }
                asset.Name = assetName+' ['+system.now().format()+']';
                assetList.add(asset);
                insert assetList;
            }
            Asset asset = new Asset();
            if(assetList.size() > 0) {
                asset.Id = assetList[0].Id;
                system.debug('Target asset id >>'+asset.Id);
            }
            return asset;
        }
        catch(exception ex) {
            System.debug(apiName+'Exception occurred while creating Asset, ex='+ex.getStackTraceString());
            throw new OHCException(500, new List<String>{'Exception occurred while creating Asset'}, ex.getStackTraceString());
        }
    }
    
    private static Id createCase(OHCWrapper wrapper, Account account, Asset asset) {
        List<Case> caseList = new List<Case>();
        Map<String,  Q_R_Symptom_Coding__c> symptomMap;
        
        try {
            RecordType caseRecordType = new RecordType();
            caseRecordType = [SELECT Id,Name,SobjectType FROM RecordType WHERE SobjectType = 'Case' AND Name = 'Products' limit 1];
            Id symptompId = [select Id, Name, Language__c from Q_R_Symptom_Coding__c where name =: wrapper.XC_Case.CaseSymptoms[0].QRSymptomCode AND Language__c ='en_US' AND IsActive__c = true].Id;
            
            Case cse = New Case();
            cse.RecordTypeId = caseRecordType.Id;
            cse.AccountId = account.Id;
            //cse.ContactId = ;
            cse.AssetId = asset.Id;
            cse.Origin = wrapper.XC_Case.CaseOrigin;
            cse.Case_Domain__c = wrapper.XC_Case.CaseDomain;
            if(wrapper.XC_Case.CaseType.Description != '') {
              	cse.Case_Type__c = wrapper.XC_Case.CaseType.Description;
            }
            if(wrapper.XC_Case.CaseReason.Description != '') {
                cse.Case_Reason__c = wrapper.XC_Case.CaseReason.Description;
            }
            cse.Symptom_code_required__c = wrapper.XC_Case.CaseSymptoms[0].IsSymptomCodeRequired;  
            /*if(wrapper.XC_Case.CaseSymptoms[0].CaseSymptonID != '') {
                cse.Q_R_Symptom_Coding__c = wrapper.XC_Case.CaseSymptoms[0].CaseSymptonID;
            }*/
            if(symptompId != null) {
                cse.Q_R_Symptom_Coding__c = symptompId;
            }
            if(wrapper.XC_Case.CaseSymptoms[0].QRSymptomCode != '') {
                cse.Symptom_Key__c = wrapper.XC_Case.CaseSymptoms[0].QRSymptomCode;
                symptomMap = new Map<String, Q_R_Symptom_Coding__c>([select id , name, Translation_Priority__c from  Q_R_Symptom_Coding__c where name=:wrapper.XC_Case.CaseSymptoms[0].QRSymptomCode]);
                for(String symptomId : symptomMap.keySet()) {
                    cse.TW_Translation_Priority__c = symptomMap.get(symptomId).Translation_Priority__c;
                }
            }
            if(wrapper.XC_Case.CaseSymptoms[0].SymptomCode != '') {
                cse.Symptom_Code_1__c = wrapper.XC_Case.CaseSymptoms[0].SymptomCode;
            }
            if(wrapper.XC_Case.CaseSymptoms[1].SymptomCode != '') {
                cse.Symptom_Code_2__c = wrapper.XC_Case.CaseSymptoms[1].SymptomCode;
            }
            if(wrapper.XC_Case.CaseSymptoms[2].SymptomCode != '') {
                cse.Symptom_Code_3__c = wrapper.XC_Case.CaseSymptoms[2].SymptomCode;
            }
            if(wrapper.XC_Case.TrackingNumber != '') {
                cse.Tracking_Number_US__c = wrapper.XC_Case.TrackingNumber;
            }
            if(wrapper.XC_Case.GoodFaithEffort == true) {
                cse.Additional_Information_MDR__c = true;
            }
            if(wrapper.XC_Case.CloseGoodFaithEffort == true) {
                cse.Close_Good_Faith_Effort__c = true;
            }
            //Sayali US 2413751 : START
             if(wrapper.XC_Case.Subject != '') {
                cse.Subject = wrapper.XC_Case.Subject;
            } if(wrapper.XC_Case.Description != '') {
                cse.Description = wrapper.XC_Case.Description;
            }  if(wrapper.XC_Case.AttachmentAvailableInSourceCode == true) {
                cse.Attachment_available_in_source_system__c = true;
            }
            //Sayali US 2413751 : END
            caseList.add(cse);
            insert caseList;
            
            Id caseId = caseList[0].Id;
            System.debug('target caseId >>'+caseId);
            List<CaseComment> commentList = new List<CaseComment>();
            system.debug('Commentsize'+wrapper.XC_Case.CaseComments.size());
            for(integer i=0 ; i<wrapper.XC_Case.CaseComments.size(); i++) {
                system.debug('Commentbody'+wrapper.XC_Case.CaseComments[i].CommentBody);
                if(wrapper.XC_Case.CaseComments[i].CommentBody != ''){
                    CaseComment comment = new CaseComment();
                    comment.ParentId = caseId;
                    comment.CommentBody = wrapper.XC_Case.CaseComments[i].CommentBody;
                    commentList.add(comment);
                }
            }
            insert commentList;
            return caseId;
        }
        catch(exception ex) {
            System.debug(apiName+'Exception occurred while creating Case, ex='+ex.getStackTraceString());
            throw new OHCException(500, new List<String>{'Exception occurred while creating Case'}, ex.getStackTraceString());
        } 
    }
    
    @TestVisible private static Account fetchAccount(String caseNumber) {
        try {
            List<Case> cseList = [select Id, accountId from Case where caseNumber=: caseNumber];
            Account account = new Account();
            account.Id = cseList[0].accountId;
            return account;
        }
        catch(Exception ex) {
            System.debug(apiName+'Exception occurred while fetching Acount details, ex='+ex.getStackTraceString());
            throw new OHCException(500, new List<String>{'Exception occurred while fetching Acount details'}, ex.getStackTraceString());
		}
    }
    
    @TestVisible private static Asset fetchAsset(String caseNumber) {
        try {
            List<Case> cseList = [select Id, assetId from Case where caseNumber=: caseNumber];
            Asset asset = new Asset();
            asset.Id = cseList[0].assetId;
            return asset;
        }
        catch(Exception ex) {
            System.debug(apiName+'Exception occurred while fetching Asset details, ex='+ex.getStackTraceString());
            throw new OHCException(500, new List<String>{'Exception occurred while fetching Asset details'}, ex.getStackTraceString());
		}
    }
    
    @TestVisible private static Account updateAccount(OHCWrapper wrapper, Account account) {
       /*  Account extAccount;
        try{
            extAccount = [select Id, lastName from Account where lastName =:account.LastName AND Is_Sedgwick_Account__c= true];
            
            System.debug('account exists in Salesforce');
            if(wrapper.XC_Case.Account.personOtherCountry != NUll){
                extAccount.personOtherCountry = wrapper.XC_Case.Account.personOtherCountry;
            }
            Update extAccount;
        }
        Catch(Exception exc){
              System.debug(apiName+'Exception occurred while updating Account details, exc='+exc.getStackTraceString());
        }
        return extAccount;*/
        return null;
    }
    
    @TestVisible private static Asset updateAsset(OHCWrapper wrapper, Asset asset) {
        try {
            Asset ast = [select Id, Name from Asset where Id =:asset.Id];
            if(wrapper.XC_Case.Asset.SerialNumber != '') {
                ast.SerialNumber = wrapper.XC_Case.Asset.SerialNumber;
            }
            update ast;
            return ast;
        }
        catch(Exception ex) {
            System.debug(apiName+'Exception occurred while updating Asset details, ex='+ex.getStackTraceString());
            throw new OHCException(500, new List<String>{'Exception occurred while updating Asset details'}, ex.getStackTraceString());  
        }
    }
    
    @TestVisible private static Case updateCase(OHCWrapper wrapper, Account account, Asset asset) {
        try {
            Map<String,  Q_R_Symptom_Coding__c> symptomMap;
            String caseNumber = wrapper.XC_Case.CaseNumber;
            Case cse = [select id, caseNumber, Priority, Close_Good_Faith_Effort__c, Additional_Information_MDR__c from Case where caseNumber =:caseNumber];
            
            
            if(wrapper.XC_Case.Account.LastName != '') {
                cse.AccountId = account.Id;
            }
            if(wrapper.XC_Case.Asset.ProductCode != '') {
                cse.AssetId = asset.Id;
            }
            if(wrapper.XC_Case.CasePriority != '') {
                cse.Priority = wrapper.XC_Case.CasePriority;
            }
            if(wrapper.XC_Case.CaseOrigin != '') {
                cse.Origin = wrapper.XC_Case.CaseOrigin;
            }
            if(wrapper.XC_Case.CaseDomain != '') {
                cse.Case_Domain__c = wrapper.XC_Case.CaseDomain;
            }
            if(wrapper.XC_Case.CaseStatus.Description != '') {
                cse.Status = wrapper.XC_Case.CaseStatus.Description;
            }
            if(wrapper.XC_Case.CaseReason.Description != '') {
                cse.Case_Reason__c = wrapper.XC_Case.CaseReason.Description;
            }
            if(wrapper.XC_Case.CaseType.Description != '') {
                cse.Case_Type__c = wrapper.XC_Case.CaseType.Description;
            }
			cse.Additional_Information_MDR__c = wrapper.XC_Case.GoodFaithEffort;
            cse.Close_Good_Faith_Effort__c = wrapper.XC_Case.CloseGoodFaithEffort;
            cse.Symptom_code_required__c = wrapper.XC_Case.CaseSymptoms[0].IsSymptomCodeRequired;
            /*if(wrapper.XC_Case.CaseSymptoms[0].CaseSymptonID != '') {
                cse.Q_R_Symptom_Coding__c = wrapper.XC_Case.CaseSymptoms[0].CaseSymptonID;
            }*/
            if(wrapper.XC_Case.CaseSymptoms[0].QRSymptomCode != '') {
                cse.Symptom_Key__c = wrapper.XC_Case.CaseSymptoms[0].QRSymptomCode;
                symptomMap = new Map<String, Q_R_Symptom_Coding__c>([select id , name, Translation_Priority__c from  Q_R_Symptom_Coding__c where name=:wrapper.XC_Case.CaseSymptoms[0].QRSymptomCode]);
                for(String symptomId : symptomMap.keySet()) {
                    cse.TW_Translation_Priority__c = symptomMap.get(symptomId).Translation_Priority__c;
                }
                Id symptompId = [select Id, Name, Language__c from Q_R_Symptom_Coding__c where name =: wrapper.XC_Case.CaseSymptoms[0].QRSymptomCode AND Language__c ='en_US' AND IsActive__c = true].Id;
                cse.Q_R_Symptom_Coding__c = symptompId;
            }
            if(wrapper.XC_Case.CaseSymptoms[0].SymptomCode != '') {
                cse.Symptom_Code_1__c = wrapper.XC_Case.CaseSymptoms[0].SymptomCode;
            }
            if(wrapper.XC_Case.CaseSymptoms[1].SymptomCode != '') {
                cse.Symptom_Code_2__c = wrapper.XC_Case.CaseSymptoms[1].SymptomCode;
            }
            if(wrapper.XC_Case.CaseSymptoms[2].SymptomCode != '') {
                cse.Symptom_Code_3__c = wrapper.XC_Case.CaseSymptoms[2].SymptomCode;
            }
            if(wrapper.XC_Case.TrackingNumber != '') {
                cse.Tracking_Number_US__c = wrapper.XC_Case.TrackingNumber;
            }//Sayali US 2413751 : START
             if(wrapper.XC_Case.Subject != '') {
                cse.Subject = wrapper.XC_Case.Subject;
            } if(wrapper.XC_Case.Description != '') {
                cse.Description = wrapper.XC_Case.Description;
            }  if(wrapper.XC_Case.AttachmentAvailableInSourceCode == true) {
                cse.Attachment_available_in_source_system__c = true;
            }
            //if(cse.Close_Good_Faith_Effort__c = true){
            List<Task> tskList = [Select id,subject,Product_Return_Expected__c,Type_of_Request__c,Method_of_Contact__c from Task where WhatId =: cse.id];
            system.debug('tskList----->'+tskList);
            if(tskList != null){
                List<Task> lstOftask = new List<Task>();
                for(Task tsk : tskList){
                    if(tsk.subject == wrapper.XC_Case.goodFaithEffortTask.ClosedTaskSubject){
                        Task tskrec = new Task();
                        tskrec.id = tsk.id;
                        tskrec.Product_Return_Expected__c = wrapper.XC_Case.goodFaithEffortTask.ProductReturnExpected;
                        tskrec.Method_of_Contact__c = wrapper.XC_Case.goodFaithEffortTask.MethodOfContact;
                        tskrec.status = 'Completed';
                        lstOftask.add(tskrec);
                    }
                }
                
                system.debug('lstOftask---->'+lstOftask);
                update  lstOftask;
            }
            //}
            //Sayali US 2413751 : END
            List<CaseComment> commentList = new List<CaseComment>();
            for(integer i=0 ; i<wrapper.XC_Case.CaseComments.size(); i++) {
                if(wrapper.XC_Case.CaseComments[i].CommentBody != ''){
                    CaseComment comment = new CaseComment();
                    comment.ParentId = cse.Id;
                    comment.CommentBody = wrapper.XC_Case.CaseComments[i].CommentBody;
                    commentList.add(comment);
                }
            }
            insert commentList;
            system.debug('cse--->'+cse.Close_Good_Faith_Effort__c);
            update cse;
            system.debug('cse--->'+cse.Close_Good_Faith_Effort__c);
            return cse;
        }
        Catch(Exception ex) {
            System.debug(apiName+'Exception occurred while updating Case details, ex='+ex.getStackTraceString());
            throw new OHCException(500, new List<String>{'Exception occurred while updating Case details'}, ex.getStackTraceString());
        }
    }
    
    /**
     * ---------------------------------
     * Utility Methods
     * ---------------------------------
     */
	 private static void validateInputPayload(OHCWrapper wrapper) {
        List<String> errorMessageList = new List<String>();
        boolean isSymtompCodeRequired = false;
        if(wrapper.XC_Case.Operation == 'CREATE') {
            if(wrapper.XC_Case.Account.LastName == null || wrapper.XC_Case.Account.LastName == '') {
                errorMessageList.add('LastName cannot be blank/null');  
            }
            if(wrapper.XC_Case.Asset.ProductCode == null || wrapper.XC_Case.Asset.ProductCode == '') {
                errorMessageList.add('ProductCode cannot be blank/null');
            }
            if(wrapper.XC_Case.Asset.SerialNumber == null || wrapper.XC_Case.Asset.SerialNumber == '') {
                errorMessageList.add('SerialNumber cannot be blank/null');
            }
            if(wrapper.XC_Case.CaseOrigin == null || wrapper.XC_Case.CaseOrigin == '') {
                errorMessageList.add('CaseOrigin cannot be blank/null');  
            }
            if(wrapper.XC_Case.CaseDomain == null || wrapper.XC_Case.CaseDomain == '') {
                errorMessageList.add('CaseDomain cannot be blank/null'); 
            }
            if(wrapper.XC_Case.CaseType.Description == null || wrapper.XC_Case.CaseType.Description == '') {
             	//errorMessageList.add('CaseType cannot be blank/null');
            }
            if(wrapper.XC_Case.CaseReason.Description == null || wrapper.XC_Case.CaseReason.Description == '') {
                //errorMessageList.add('CaseReason cannot be blank/null');
            }
            else {
                List<B2C_Case_Reason_QnR__c> reasonDetails = B2C_Case_Reason_QnR__c.getAll().values();
                if(reasonDetails != null && reasonDetails.size() > 0) {
                    for(B2C_Case_Reason_QnR__c reason : reasonDetails) {
                        if(reason.Case_Reason__c.contains(wrapper.XC_Case.CaseReason.Description)) {
                            isSymtompCodeRequired = true;
                            break;
                        }
                    }
                }
                if(isSymtompCodeRequired == true) {
                    /*if(wrapper.XC_Case.CaseSymptoms[0].CaseSymptonID == '' || wrapper.XC_Case.CaseSymptoms[0].CaseSymptonID == 'null') {
                        errorMessageList.add('CaseSymptonID cannot be blank/null');
                    }*/
                    if(wrapper.XC_Case.CaseSymptoms[0].QRSymptomCode == '' || wrapper.XC_Case.CaseSymptoms[0].QRSymptomCode == 'null') {
                        errorMessageList.add('QRSymptomCode cannot be blank/null');
                    }
                    if(wrapper.XC_Case.CaseSymptoms[0].SymptomCode == '' || wrapper.XC_Case.CaseSymptoms[0].SymptomCode == 'null') {
                        errorMessageList.add('SymptomCode1 cannot be blank/null');
                    }
                    if(wrapper.XC_Case.CaseSymptoms[1].SymptomCode == '' || wrapper.XC_Case.CaseSymptoms[1].SymptomCode == 'null') {
                        errorMessageList.add('SymptomCode2 cannot be blank/null');
                    }
                    /*if(wrapper.XC_Case.CaseSymptoms[2].SymptomCode == '' || wrapper.XC_Case.CaseSymptoms[2].SymptomCode == 'null') {
                        errorMessageList.add('SymptomCode3 cannot be blank/null');
                    }*/
                }
            }
            if(wrapper.XC_Case.CaseNumber != '') {
                errorMessageList.add('CaseNumber should be blank for CREATE request');
            }
            if(errorMessageList.size() > 0){
                throw new OHCException(400, errorMessageList, '');
            } 
        }
        else if(wrapper.XC_Case.Operation == 'UPDATE') {
            Case cse;
            if(wrapper.XC_Case.CaseNumber == null || wrapper.XC_Case.CaseNumber == '') {
               errorMessageList.add('CaseNumber cannot be blank/null');     
            }
            else {
                cse = [select id, caseNumber, Priority, Close_Good_Faith_Effort__c, Additional_Information_MDR__c from Case where caseNumber =:wrapper.XC_Case.CaseNumber];
                if(wrapper.XC_Case.CloseGoodFaithEffort == true && cse.Additional_Information_MDR__c == false && wrapper.XC_Case.GoodFaithEffort == false) {
                     errorMessageList.add('Cannot close good faith effort if good faith effort was not selected earlier');
                }
                if((wrapper.XC_Case.CaseStatus.Description != '') && (wrapper.XC_Case.CaseStatus.Description == 'Closed' || wrapper.XC_Case.CaseStatus.Description == 'CLOSED' ) && wrapper.XC_Case.GoodFaithEffort == true && wrapper.XC_Case.CloseGoodFaithEffort == false) {
                	errorMessageList.add('Cannot close the case before closing Good Faith Effort');
                }
                
            }
            if(errorMessageList.size() > 0) {
                throw new OHCException(400, errorMessageList, '');
            }
        }
        else {
            throw new OHCException(400, new List<String>{'Operation type should be Create or Update'}, '');
        }
    }
    
    private static void logError(Exception ex, OHCWrapper wrapper, String reqJson) {
        String stackTraceStr = '';
        if (ex instanceof OHCException)
            stackTraceStr = ((OHCException)ex).errorStackTrace;
        else
            stackTraceStr = ex.getStackTraceString();
        CustomError customError = buildCustomError(ex);
        Error_Log__c errorLog = new Error_Log__c();
        errorLog.Direction__c = 'Inbound';
        errorLog.Source__c = 'Sedgwick';
        errorLog.External_System__c = 'Sedgwick';
        errorLog.Operation_Type__c = wrapper.XC_Case.Operation;
        errorLog.Internal_ID__c = '';
        errorLog.Error_Description__c = String.join(customError.errorMsgList,',');
        errorLog.Message_Body__c = reqJson + '       :::STACK TRACE:::' + stackTraceStr;
        insert errorLog;
    }
        
    private static void buildResponse(Exception ex, RestResponse restResp) {
        CustomError customError = buildCustomError(ex);
        restResp.statusCode = customError.errorCode;
        restResp.responseBody = blob.valueOf(JSON.serialize(customError));
    }
    
    private static CustomError buildCustomError(Exception ex) {
        CustomError customError;
        if (ex instanceof OHCException) {
            OHCException ohcx = (OHCException)ex;
            customError = new CustomError(ohcx.errorCode, ohcx.errorMsg);
        }
        else {
            customError = new CustomError(500, new List<String>{'Something went wrong. Please try again after sometime'});
        }
        return customError;
    }
    
    
    /**
     * ---------------------------------
     * Nested Classes
     * ---------------------------------
     */
    class OHCException extends Exception {
        Integer errorCode;
        List<String> errorMsg;
        String errorStackTrace;
        public OHCException(Integer errorCode, List<String> errorMsg, String errorStackTrace) {
            this.errorCode = errorCode;
            this.errorMsg = errorMsg;
            this.errorStackTrace = errorStackTrace;
        }
    }
    
    class OHCModel {
        private Integer statusCode;
        private String description;
		private String caseNumber;
        public OHCModel(Integer statusCode, String description, String caseNumber) {
            this.statusCode = statusCode;
            this.description = description;
            this.caseNumber = caseNumber;
        }
    }
    
    class CustomError {
        private Integer errorCode;
        private List<String> errorMsgList;
        public CustomError(Integer errorCode, List<String> errorMsgList) {
            this.errorCode = errorCode;
            this.errorMsgList = errorMsgList;
        }
    }
    
}