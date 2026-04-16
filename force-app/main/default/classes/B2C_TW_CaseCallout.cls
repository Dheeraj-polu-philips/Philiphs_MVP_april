/*===================================================================================
* Class :           B2C_TW_CaseCallout 
* Author :          Srijan Saurya / Deepanshu Soni 
* Version :         1.0
* Description :     Callout to Dell Boomi's web service, sending TW cases
* Created Date :    04-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
* 05-4-2021                 Srijan Saurya           #US 1168205 - Added Order By Clause with Created Date to get Case Comments in Order
* 26-4-2021                 Saheli Pal              Added Related Task (Good Faith Effort) details during Callout to Dell Boomi
* 28-1-2026               Mehaboob Arshiya          US4107868:XCARE Simplification:Trackwise Tech|INC4860230| 
													Handle Special Characters in Case Description to Prevent TW Job Failure
==================================================================================*/

public class B2C_TW_CaseCallout { 
    public static String jsonData;
    /*
*param:None
*Description: caseJSONForCallout Method create cases data in JSON and sends to Boomi
*Return:Void.
*/

	//To remove unsupported ASCII(0-31) control characters for Trackwise
	private static String removeCharacters(String input) {
    if (input == null) 
    return null;
    String specialCharacter = input.replace('\t', ' ')
                                    .replace('\n', ' ')
                                    .replace('\r', ' ');
    specialCharacter = specialCharacter.replaceAll('[\u0000-\u0008\u000B-\u000C\u000E-\u001F]', '');
    return specialCharacter;
	}

    public static void caseJSONForCallout(){
        
        //TW_Extraction_Detail__c Time Stamp
        Datetime twOldTimeStamp = [SELECT Id, Boomi_Last_Extracted_Timestamp__c FROM TW_Extraction_Detail__c LIMIT 1].Boomi_Last_Extracted_Timestamp__c;
        
        //Query for latest 100 cases based on TW_Specific_Case_Modification_timestamp__c field
        String noOfCaseRecords = System.Label.TW_No_Of_Cases;
        List<Case> caseList = new List<Case>();
        String query = 'SELECT Id, Symptom_code_required__c, Symptom_Code_1__c, AssetId, AccountId, OwnerId, Q_R_Symptom_Coding__c, Product__c, CaseNumber, Status, Origin, Subject, Description, ClosedDate, CreatedDate, Case_Reason__c, Case_Type__c, Country__c, Escalation_Type__c, Follow_up_Answers__c, Symptom_Key__c, Customer_Response_Requested__c, Attachment_available_in_source_system__c, Medical_attention_Sought__c, Product_Return_Expected__c, Medical_Intervention_Details__c, TW_Translation_Priority__c, TW_Transaction_ID__c, TW_Specific_Case_Modification_timestamp__c,Product__r.Name FROM CASE Where TW_Specific_Case_Modification_timestamp__c >: twOldTimeStamp ORDER BY TW_Specific_Case_Modification_timestamp__c ASC LIMIT '+noOfCaseRecords;    
        //List Of Case
        caseList = Database.query(query);
        
        //JSON will only send to Boomi when there is valid case
        if(twOldTimeStamp!=null && Integer.valueOf(noOfCaseRecords) > 0 && caseList.size()>0){
            
            //last case record time stamp of case
            Datetime caseLastTimeStamp;
            
            //creating new record for case details for every bathch of records when callout
            TW_CaseDetails__c newTWCaseDetails = new TW_CaseDetails__c();
            Integer caseIndex;
            caseIndex = caseList.size() - 1;
            caseLastTimeStamp = caseList[caseIndex].TW_Specific_Case_Modification_timestamp__c;
            newTWCaseDetails.Boomi_Last_Extracted_CaseTimestamp__c = caseLastTimeStamp;
            String tempCaseNumber = '';
            //populating current bacth casenumber in Tw_Details Records;
            For(Case csc : caseList){
                tempCaseNumber = tempCaseNumber + ' , ' + csc.CaseNumber; 
            }
            newTWCaseDetails.Current_Batch_Cases__c = tempCaseNumber.removeStart(' , ');
            
            insert newTWCaseDetails;
            
            //Fetching the TW_CaseDetails__c that is created for Batch Id
            TW_CaseDetails__c twCaseRecord = [SELECT ID, Status__c, Name FROM TW_CaseDetails__c WHERE Id =: newTWCaseDetails.Id Limit 1];
            String batchId, twId;
            if(twCaseRecord !=null){
                batchId = twCaseRecord.Name;
                twId = twCaseRecord.Id;
            }
            
            //Set of Ids for related object
            Set<Id> caseId = new Set<Id>();
            Set<Id> accId = new Set<Id>();
            Set<Id> assetId = new Set<Id>();
            Set<Id> userId = new Set<Id>();
            Set<Id> prodId = new Set<Id>();
            Set<Id> qrsymcodId = new Set<Id>();
            
            //Fetching all Ids of related objects
            For(Case csc : caseList){
                caseId.add(csc.Id);
                accId.add(csc.AccountId);
                assetId.add(csc.AssetId);
                userId.add(csc.OwnerId);
                prodId.add(csc.Product__c);
                qrsymcodId.add(csc.Q_R_Symptom_Coding__c);
            }
            
            //Map of related object that is attached to cases
            Map<Id, List<CaseComment>> caseCmntMap = new Map<Id, List<CaseComment>>();
            
            //#US 1168205 - Added Order By Clause with Created Date to get Case Comments in Order
            //Added by Srijan Saurya on 05-4-2021   
            For(CaseComment varCM : [Select Id, ParentId, CommentBody, CreatedDate From CaseComment Where ParentId In:caseId  Order By CreatedDate DESC Limit 50000]){
                if(!caseCmntMap.containsKey(varCM.ParentId)){
                    caseCmntMap.put(varCM.ParentId, new List<CaseComment>{varCM});
                }else{
                    caseCmntMap.get(varCM.ParentId).add(varCM);
                }
            }
            
            //Added by Saheli Pal on 26-4-21 (Good Faith Effort)
            Map<Id, List<Task>> taskMap = new Map<Id, List<Task>>();
            For(Task varTM : [Select Id, WhatId, Consumer_Name__c, Type_of_Request__c, Request_Date__c, Method_of_Contact__c, Product_Return_Expected__c From Task Where (WhatId In:caseId AND subject like 'Good Faith Attempt Week%' AND Request_Date__c!= null)]){
                if(!taskMap.containsKey(varTM.WhatId)){
                    taskMap.put(varTM.WhatId, new List<Task>{varTM});
                }else{
                    taskMap.get(varTM.WhatId).add(varTM);
                }
            }
                              
            Map<Id,Account> accMap = new Map<Id,Account>([Select id, LastName, FirstName, Salutation, PersonOtherStreet, PersonOtherCity,
                                                          PersonOtherState, PersonOtherPostalCode, PersonOtherCountry, PersonOtherCountryCode,
                                                          PersonOtherPhone, PersonEmail
                                                          From Account Where Id In:accId Limit 50000]);
            Map<Id,Asset> assetMap = new Map<Id,Asset>([Select Id, SerialNumber from Asset Where ID In:assetId Limit 50000]);
            Map<Id,User> userMap = new Map<Id,User>([Select Id, Name from User Where ID In:userId Limit 50000]);
            Map<Id,Product2> prodMap = new Map<Id,Product2>([Select Id, Name, ProductCode from Product2 Where ID In:prodId Limit 50000]);
            Map<Id,Q_R_Symptom_Coding__c> qrsymcodMap = new Map<Id,Q_R_Symptom_Coding__c>([Select Id, Patient_User_Harmed__c,
                                                                                           Potential_Safety_Event_PSE__c, Security__c, 
                                                                                           Privacy__c, Context_Source_Code_L1__c, 
                                                                                           Context_Source_Code_L2__c, Context_Source_Code_L3__c, 
                                                                                           Function_Source_Code_L1__c, Function_Source_Code_L2__c, 
                                                                                           Function_Source_Code_L3__c, Device_Problem_Source_Code_L1__c, 
                                                                                           Device_Problem_Source_Code_L2__c, Device_Problem_Source_Code_L3__c,
                                                                                           Patient_Outcome_Source_Code_L1__c, Patient_Outcome_Source_Code_L2__c, 
                                                                                           Patient_Outcome_Source_Code_L3__c 
                                                                                           from Q_R_Symptom_Coding__c Where ID In:qrsymcodId Limit 50000]);
            
            //JSON Creation Start
            JSONGenerator jsonGen = JSON.createGenerator(true);
            //Start Of External CASE JSON Object
            jsonGen.writeStartObject();
            //Batch Id
            jsonGen.writeStringField('BatchId',batchId);
            jsonGen.writeFieldName('Case');
            //Start Of CASE JSON Array
            jsonGen.writeStartArray();
            For(Case csc : caselist){
                //For all related case comments
                List<CaseComment> cscmtList = caseCmntMap.get(csc.Id);
                //Start Of Internal CASE JSON Object
                jsonGen.writeStartObject();
                jsonGen.writeStringField('Id',csc.Id);
                jsonGen.writeStringField('CaseNumber',csc.CaseNumber);
                if(csc.Status == null) {
                    jsonGen.writeNullField('Status');
                }else{
                    jsonGen.writeStringField('Status',csc.Status);
                }
                if(csc.Origin == null) {
                    jsonGen.writeNullField('Origin');
                }else{
                    jsonGen.writeStringField('Origin',csc.Origin);
                }
                if(csc.Subject == null) {
                    //jsonGen.writeNullField('Subject');
                    if (csc.Product__r.Name != null && csc.Product__r.Name != '')
                        jsonGen.writeStringField('Subject', csc.Product__r.Name);
                    else if (taskMap!= null)
                        jsonGen.writeStringField('Subject', 'Good Faith Attempt');
                }else{
                    jsonGen.writeStringField('Subject',removeCharacters(csc.Subject));
                }
                if(csc.Description == null) {
                    jsonGen.writeNullField('Description');
                }else{
                    jsonGen.writeStringField('Description',removeCharacters(csc.Description));
                }
                if(csc.ClosedDate == null) {
                    jsonGen.writeNullField('ClosedDate');
                }else{
                    jsonGen.writeDateTimeField('ClosedDate',csc.ClosedDate);
                }
                if(csc.CreatedDate == null) {
                    jsonGen.writeNullField('CreatedDate');
                }else{
                    jsonGen.writeDateTimeField('CreatedDate',csc.CreatedDate);
                }
                if(csc.Case_Reason__c == null) {
                    jsonGen.writeNullField('Case_Reason__c');
                }else{
                    //Added if,else/if condition to send the proper data to TW as per new case categorisation
                    if(csc.Case_Reason__c == 'Recall execution'){
                        jsonGen.writeStringField('Case_Reason__c','RECALL');
                    }
                    else if(csc.Case_Reason__c == 'KB Troubleshooting'){
                        jsonGen.writeStringField('Case_Reason__c','Product Issue');
                    }//End
                    else{
                        jsonGen.writeStringField('Case_Reason__c',csc.Case_Reason__c);
                    }
                    
                }
                if(csc.Case_Type__c == null) {
                    jsonGen.writeNullField('Case_Type__c');
                }else{
                    //Added if condition to send the proper data to TW as per new case categorisation
                    if(csc.Case_Type__c == 'Product issue/ technical failure'){
                        jsonGen.writeStringField('Case_Type__c','Product related');
                    }
                    else{
                        jsonGen.writeStringField('Case_Type__c',csc.Case_Type__c);
                    }
                    
                }
                if(csc.Country__c == null) {
                    jsonGen.writeNullField('Country__c');
                }else{
                    jsonGen.writeStringField('Country__c',csc.Country__c);
                }
                if(csc.Escalation_Type__c == null) {
                    jsonGen.writeNullField('Escalation_Type__c');
                }else{
                    jsonGen.writeStringField('Escalation_Type__c',csc.Escalation_Type__c);
                }
                if(csc.Follow_up_Answers__c == null) {
                    jsonGen.writeNullField('Follow_up_Answers__c');
                }else{
                    jsonGen.writeStringField('Follow_up_Answers__c',csc.Follow_up_Answers__c);
                }
                if(csc.Symptom_Key__c == null) {
                    jsonGen.writeNullField('Symptom_Key__c');
                }else{
                    jsonGen.writeStringField('Symptom_Key__c',csc.Symptom_Key__c);
                }
                if(csc.Customer_Response_Requested__c == null) {
                    jsonGen.writeNullField('Customer_Response_Requested__c');
                }else{
                    jsonGen.writeBooleanField('Customer_Response_Requested__c',csc.Customer_Response_Requested__c);
                }
                if(csc.Attachment_available_in_source_system__c == null) {
                    jsonGen.writeNullField('Attachment_available_in_source_system__c');
                }else{
                    jsonGen.writeBooleanField('Attachment_available_in_source_system__c',csc.Attachment_available_in_source_system__c);
                }
                if(csc.Medical_attention_Sought__c == null) {
                    jsonGen.writeNullField('Medical_attention_Sought__c');
                }else{
                    jsonGen.writeBooleanField('Medical_attention_Sought__c',csc.Medical_attention_Sought__c);
                }
                if(csc.Product_Return_Expected__c == null) {
                    jsonGen.writeNullField('Product_Return_Expected__c');
                }else{
                    jsonGen.writeBooleanField('Product_Return_Expected__c',csc.Product_Return_Expected__c);
                }
                if(csc.Medical_Intervention_Details__c == null) {
                    jsonGen.writeNullField('Medical_Intervention_Details__c');
                }else{
                    jsonGen.writeStringField('Medical_Intervention_Details__c',csc.Medical_Intervention_Details__c);
                }
                if(csc.TW_Translation_Priority__c == null) {
                    jsonGen.writeNullField('TW_Translation_Priority__c');
                }else{
                    jsonGen.writeStringField('TW_Translation_Priority__c',csc.TW_Translation_Priority__c);
                }
                if(csc.TW_Transaction_ID__c == null) {
                    jsonGen.writeNullField('TW_Transaction_ID__c');
                }else{
                    jsonGen.writeStringField('TW_Transaction_ID__c',csc.TW_Transaction_ID__c);
                }
                
                //Start Of Case Comment JSON
                jsonGen.writeFieldName('CaseComments');
                jsonGen.writeStartObject();
                jsonGen.writeFieldName('CaseComment');
                jsonGen.writeStartArray();
                if(cscmtList != null){
                    
                    For(integer i =0; i < cscmtList.size(); i++){
                        jsonGen.writeStartObject();
                        if(cscmtList[i].CommentBody == null) {
                            jsonGen.writeNullField('CommentBody');
                        }else{
                            jsonGen.writeStringField ('CommentBody',cscmtList[i].CommentBody);
                        }
                        
                        jsonGen.writeDateTimeField ('CreatedDate',cscmtList[i].CreatedDate);
                        jsonGen.writeEndObject();
                    }
                }
                jsonGen.writeEndArray();
                jsonGen.writeEndObject();
                //End Of Case Comment JSON
                try{
                //Added by Saheli Pal on 26-4-21 (Good Faith Effort)
                //Start Of Task GoodFaithEffort JSON
                jsonGen.writeFieldName('TaskGoodFaithEfforts');
                jsonGen.writeStartObject();
                jsonGen.writeFieldName('TaskGoodFaithEffort');
                jsonGen.writeStartArray();
                String TW_ProductReturnExpected;
                if(taskMap.get(csc.Id) != null && csc.Symptom_code_required__c == true && csc.Q_R_Symptom_Coding__c !=null && csc.Symptom_Code_1__c != '08-Quality issue'){
                    For(Task tm : taskMap.get(csc.Id)){
                        if(tm.Product_Return_Expected__c == 'Consumer confirmed product return'){
                            TW_ProductReturnExpected = 'Yes';  
                        }
                        else if(tm.Product_Return_Expected__c == 'Consumer confirmed product will not be returned'){
                            TW_ProductReturnExpected = 'No';
                        }
                        else{
                            TW_ProductReturnExpected = 'Not Answered';
                        }
                        jsonGen.writeStartObject();
                        if(tm.Consumer_Name__c == null) {
                            jsonGen.writeNullField('Consumer_Name__c');
                        }else{
                            jsonGen.writeStringField('Consumer_Name__c',tm.Consumer_Name__c);
                        }
                        if(tm.Type_of_Request__c == null) {
                            jsonGen.writeNullField('Type_of_Request__c');
                        }else{
                            jsonGen.writeStringField('Type_of_Request__c',tm.Type_of_Request__c);
                        }
                        if(tm.Request_Date__c == null) {
                            jsonGen.writeNullField('Request_Date__c');
                        }else{
                            jsonGen.writeDateTimeField('Request_Date__c',tm.Request_Date__c);
                        }
                        //jsonGen.writeDateTimeField ('Request_Date__c',tm.Request_Date__c);
                        if(tm.Method_of_Contact__c == null) {
                            jsonGen.writeNullField('Method_of_Contact__c');
                        }else{
                            jsonGen.writeStringField('Method_of_Contact__c',tm.Method_of_Contact__c);
                        }   
                        if(tm.Product_Return_Expected__c == null) {
                            jsonGen.writeNullField('Product_Return_Expected__c');
                        }else{
                            jsonGen.writeStringField('Product_Return_Expected__c', TW_ProductReturnExpected);
                        }           
                        jsonGen.writeEndObject();
                    }
                }
                jsonGen.writeEndArray();
                jsonGen.writeEndObject();
            }
                catch(Exception ex){
                    system.debug(ex.getMessage()+ex.getLineNumber());
                }
                //End Of Task GoodFaithEffort JSON
                
                //Start of Account JSON
                If(accMap.get(csc.AccountId) != null){
                    jsonGen.writeFieldName('Account');
                    jsonGen.writeStartObject();
                    if(accMap.get(csc.AccountId).LastName == null) {
                        jsonGen.writeNullField('LastName');
                    }else{
                        jsonGen.writeStringField('LastName',accMap.get(csc.AccountId).LastName);
                    }
                    
                    if(accMap.get(csc.AccountId).FirstName == null) {
                        jsonGen.writeNullField('FirstName');
                    }else{
                        jsonGen.writeStringField('FirstName',accMap.get(csc.AccountId).FirstName);
                    }
                    
                    if(accMap.get(csc.AccountId).Salutation == null) {
                        jsonGen.writeNullField('Salutation');
                    }else{
                        jsonGen.writeStringField('Salutation',accMap.get(csc.AccountId).Salutation);
                    }
                    if(accMap.get(csc.AccountId).PersonOtherStreet == null) {
                        jsonGen.writeNullField('PersonOtherStreet');
                    }else{
                        jsonGen.writeStringField('PersonOtherStreet',accMap.get(csc.AccountId).PersonOtherStreet);
                    }
                    if(accMap.get(csc.AccountId).PersonOtherCity == null) {
                        jsonGen.writeNullField('PersonOtherCity');
                    }else{
                        jsonGen.writeStringField('PersonOtherCity',accMap.get(csc.AccountId).PersonOtherCity);
                    }
                    if(accMap.get(csc.AccountId).PersonOtherState == null) {
                        jsonGen.writeNullField('PersonOtherState');
                    }else{
                        jsonGen.writeStringField('PersonOtherState',accMap.get(csc.AccountId).PersonOtherState);
                    }
                    if(accMap.get(csc.AccountId).PersonOtherPostalCode == null) {
                        jsonGen.writeNullField('PersonOtherPostalCode');
                    }else{
                        jsonGen.writeStringField('PersonOtherPostalCode',accMap.get(csc.AccountId).PersonOtherPostalCode);
                    }
                    if(accMap.get(csc.AccountId).PersonOtherCountry == null) {
                        jsonGen.writeNullField('PersonOtherCountry');
                    }else{
                        jsonGen.writeStringField('PersonOtherCountry',accMap.get(csc.AccountId).PersonOtherCountry);
                    }
                    if(accMap.get(csc.AccountId).PersonOtherCountryCode == null) {
                        jsonGen.writeNullField('PersonOtherCountryCode');
                    }else{
                        jsonGen.writeStringField('PersonOtherCountryCode',accMap.get(csc.AccountId).PersonOtherCountryCode);
                    }
                    if(accMap.get(csc.AccountId).PersonOtherPhone == null) {
                        jsonGen.writeNullField('PersonOtherPhone');
                    }else{
                        jsonGen.writeStringField('PersonOtherPhone',accMap.get(csc.AccountId).PersonOtherPhone);
                    }
                    if(accMap.get(csc.AccountId).PersonEmail == null) {
                        jsonGen.writeNullField('PersonEmail');
                    }else{
                        jsonGen.writeStringField('PersonEmail',accMap.get(csc.AccountId).PersonEmail);
                    }
                    jsonGen.writeEndObject();
                }    
                //End of Account JSON
                
                //Start of Asset JSON
                If(assetMap.get(csc.AssetId) != null){
                    jsonGen.writeFieldName('Asset');
                    jsonGen.writeStartObject();
                    if(assetMap.get(csc.AssetId).SerialNumber == null) {
                        jsonGen.writeNullField('SerialNumber');
                    }else{
                        jsonGen.writeStringField('SerialNumber',assetMap.get(csc.AssetId).SerialNumber);
                    }
                    
                    jsonGen.writeEndObject(); 
                }    
                //End of Asset JSON
                
                //Start of Owner JSON
                If(userMap.get(csc.OwnerId) != null){
                    jsonGen.writeFieldName('Owner');
                    jsonGen.writeStartObject();
                    if(userMap.get(csc.OwnerId).Name == null) {
                        jsonGen.writeNullField('Name');
                    }else{
                        jsonGen.writeStringField('Name',userMap.get(csc.OwnerId).Name);
                    }
                    
                    jsonGen.writeEndObject();
                }    
                //End of Owner JSON
                
                //Start of Product JSON
                If(prodMap.get(csc.Product__c) != null){ 
                    jsonGen.writeFieldName('Product__r');
                    jsonGen.writeStartObject();
                    if(prodMap.get(csc.Product__c).Name == null) {
                        jsonGen.writeNullField('Name');
                    }else{
                        jsonGen.writeStringField('Name',prodMap.get(csc.Product__c).Name);
                    }
                    if(prodMap.get(csc.Product__c).ProductCode == null) {
                        jsonGen.writeNullField('ProductCode');
                    }else{
                        jsonGen.writeStringField('ProductCode',prodMap.get(csc.Product__c).ProductCode);
                    }
                    
                    jsonGen.writeEndObject();
                }    
                //End of Product JSON
                
                //Start of Q R symtom coding JSON
                If(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c) != null){
                    jsonGen.writeFieldName('Q_R_Symptom_Coding__r');
                    jsonGen.writeStartObject();
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Patient_User_Harmed__c == null) {
                        jsonGen.writeNullField('Patient_User_Harmed__c');
                    }else{
                        jsonGen.writeBooleanField('Patient_User_Harmed__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Patient_User_Harmed__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Potential_Safety_Event_PSE__c == null) {
                        jsonGen.writeNullField('Potential_Safety_Event_PSE__c');
                    }else{
                        jsonGen.writeBooleanField('Potential_Safety_Event_PSE__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Potential_Safety_Event_PSE__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Security__c == null) {
                        jsonGen.writeNullField('Security__c');
                    }else{
                        jsonGen.writeBooleanField('Security__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Security__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Privacy__c == null) {
                        jsonGen.writeNullField('Privacy__c');
                    }else{
                        jsonGen.writeBooleanField('Privacy__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Privacy__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Context_Source_Code_L1__c == null) {
                        jsonGen.writeNullField('Context_Source_Code_L1__c');
                    }else{
                        jsonGen.writeStringField('Context_Source_Code_L1__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Context_Source_Code_L1__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Context_Source_Code_L2__c == null) {
                        jsonGen.writeNullField('Context_Source_Code_L2__c');
                    }else{
                        jsonGen.writeStringField('Context_Source_Code_L2__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Context_Source_Code_L2__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Context_Source_Code_L3__c == null) {
                        jsonGen.writeNullField('Context_Source_Code_L3__c');
                    }else{
                        jsonGen.writeStringField('Context_Source_Code_L3__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Context_Source_Code_L3__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Function_Source_Code_L1__c == null) {
                        jsonGen.writeNullField('Function_Source_Code_L1__c');
                    }else{
                        jsonGen.writeStringField('Function_Source_Code_L1__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Function_Source_Code_L1__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Function_Source_Code_L2__c == null) {
                        jsonGen.writeNullField('Function_Source_Code_L2__c');
                    }else{
                        jsonGen.writeStringField('Function_Source_Code_L2__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Function_Source_Code_L2__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Function_Source_Code_L3__c == null) {
                        jsonGen.writeNullField('Function_Source_Code_L3__c');
                    }else{
                        jsonGen.writeStringField('Function_Source_Code_L3__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Function_Source_Code_L3__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Device_Problem_Source_Code_L1__c == null) {
                        jsonGen.writeNullField('Device_Problem_Source_Code_L1__c');
                    }else{
                        jsonGen.writeStringField('Device_Problem_Source_Code_L1__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Device_Problem_Source_Code_L1__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Device_Problem_Source_Code_L2__c == null) {
                        jsonGen.writeNullField('Device_Problem_Source_Code_L2__c');
                    }else{
                        jsonGen.writeStringField('Device_Problem_Source_Code_L2__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Device_Problem_Source_Code_L2__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Device_Problem_Source_Code_L3__c == null) {
                        jsonGen.writeNullField('Device_Problem_Source_Code_L3__c');
                    }else{
                        jsonGen.writeStringField('Device_Problem_Source_Code_L3__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Device_Problem_Source_Code_L3__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Patient_Outcome_Source_Code_L1__c == null) {
                        jsonGen.writeNullField('Patient_Outcome_Source_Code_L1__c');
                    }else{
                        jsonGen.writeStringField('Patient_Outcome_Source_Code_L1__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Patient_Outcome_Source_Code_L1__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Patient_Outcome_Source_Code_L2__c == null) {
                        jsonGen.writeNullField('Patient_Outcome_Source_Code_L2__c');
                    }else{
                        jsonGen.writeStringField('Patient_Outcome_Source_Code_L2__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Patient_Outcome_Source_Code_L2__c);
                    }
                    if(qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Patient_Outcome_Source_Code_L3__c == null) {
                        jsonGen.writeNullField('Patient_Outcome_Source_Code_L3__c');
                    }else{
                        jsonGen.writeStringField('Patient_Outcome_Source_Code_L3__c',qrsymcodMap.get(csc.Q_R_Symptom_Coding__c).Patient_Outcome_Source_Code_L3__c);
                    }
                    
                    jsonGen.writeEndObject();
                }    
                //End of Q R symptom coding JSON
                
                //End Of Internal CASE JSON Object
                jsonGen.writeEndObject();
            }
            jsonGen.writeEndArray();
            //End Of CASE JSON Array
            jsonGen.writeEndObject();
            //End Of External CASE JSON Object
            //JSON Creation END
            jsonData = jsonGen.getAsString();
            System.debug('Json Data - ' + jsonData);
            //Calling caseCallout
            caseCalloutToBoomi(jsonData, twId);
        }
    }
    
    /*
*param:JSON from caseJSONForCallout TW_CaseDetails__c Id
*Description: caseCalloutToBoomi Method is a future callout method create connection to Boomi and sends the data
*Return:Void.
*/ 
    @future(callout=true)
    public static void caseCalloutToBoomi(String jsonData, String twId){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:TW_Boomi');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        system.debug(request.getEndpoint());
        
        request.setMethod('POST');
        request.setTimeout(120000);
        request.setBody(jsonData);
        
        HttpResponse response = new HttpResponse();
        if(!Test.isRunningTest()){
            response = http.send(request);
        }else{
            response.setHeader('Content-Type', 'application/json');
            response.setBody('{ "BatchId":"TW-0000069", "Case":[ { "Id":"5001w000005My6bAAC", "CaseNumber":"60-0014885686", "Status":"New", "Origin":"Chat", "Subject":"XC Case Creation Automation", "Description":"XC Case Creation Automation", "ClosedDate":"2020-08-10T05:04:38.000Z", "CreatedDate":"2020-08-10T05:04:38.000Z", "Case_Reason__c":"Body harm/Injury", "Case_Type__c":"SAFETY ISSUE", "Country__c":"JP", "Escalation_Type__c":">24 Hours", "Follow_up_Answers__c":"XC Case Creation Automation", "Symptom_Key__c":"GRO-010101", "Customer_Response_Requested__c":"false", "Attachment_available_in_source_system__c":"false", "Medical_attention_Sought__c":"false", "Product_Return_Expected__c":"false", "Medical_Intervention_Details__c":"", "TW_Translation_Priority__c":"High", "TW_Transaction_ID__c":"60-0014885686_2020-08-10 05:05:21Z", "CaseComments":{ "CaseComment":[ { "CommentBody":"XC Case Creation Automation", "CreatedDate":"2020-08-10T05:04:38.000Z" }, { "CommentBody":"XC Case Creation Automation", "CreatedDate":"2020-08-10T05:04:38.000Z" } ] }, "Account":{ "LastName":"Russia update", "FirstName":"Automation update", "Salutation":"Ms.", "PersonOtherStreet":"test12345", "PersonOtherCity":"Ontarioupdate", "PersonOtherState":"Tokyo", "PersonOtherPostalCode":"70098", "PersonOtherCountry":"Japan", "PersonOtherCountryCode":"JP", "PersonOtherPhone":"7890123456", "PersonEmail":"partner.akhila.a_1@philips.com" }, "Asset":{ "SerialNumber":"" }, "Owner":{ "Name":"Akhila a" }, "Product__r":{ "Name":"SCF332/01", "ProductCode":"AVENT Comfort single electric breast pump" }, "Q_R_Symptom_Coding__r":{ "Patient_User_Harmed__c":"false", "Potential_Safety_Event_PSE__c":"true", "Security__c":"false", "Privacy__c":"false", "Context_Source_Code_L1__c":"", "Context_Source_Code_L2__c":"", "Context_Source_Code_L3__c":"", "Function_Source_Code_L1__c":"FUN-PHC-01", "Function_Source_Code_L2__c":"FUN-PHC-01-02", "Function_Source_Code_L3__c":"FUN-PHC-01-02-01", "Device_Problem_Source_Code_L1__c":"DPR-PHC-01", "Device_Problem_Source_Code_L2__c":"DPR-PHC-01-01", "Device_Problem_Source_Code_L3__c":"DPR-PHC-01-01-01", "Patient_Outcome_Source_Code_L1__c":"", "Patient_Outcome_Source_Code_L2__c":"", "Patient_Outcome_Source_Code_L3__c":"" } }, { "Id":"5001w000005My6bAAC", "CaseNumber":"60-0014885686", "Status":"New", "Origin":"Chat", "Subject":"XC Case Creation Automation", "Description":"XC Case Creation Automation", "ClosedDate":"2020-08-10T05:04:38.000Z", "CreatedDate":"2020-08-10T05:04:38.000Z", "Case_Reason__c":"Body harm/Injury", "Case_Type__c":"SAFETY ISSUE", "Country__c":"JP", "Escalation_Type__c":">24 Hours", "Follow_up_Answers__c":"XC Case Creation Automation", "Symptom_Key__c":"GRO-010101", "Customer_Response_Requested__c":"false", "Attachment_available_in_source_system__c":"false", "Medical_attention_Sought__c":"false", "Product_Return_Expected__c":"false", "Medical_Intervention_Details__c":"", "TW_Translation_Priority__c":"High", "TW_Transaction_ID__c":"60-0014885686_2020-08-10 05:05:21Z", "CaseComments":{ "CaseComment":[ { "CommentBody":"XC Case Creation Automation", "CreatedDate":"2020-08-10T05:04:38.000Z" }, { "CommentBody":"XC Case Creation Automation", "CreatedDate":"2020-08-10T05:04:38.000Z" } ] }, "Account":{ "LastName":"Russia update", "FirstName":"Automation update", "Salutation":"Ms.", "PersonOtherStreet":"test12345", "PersonOtherCity":"Ontarioupdate", "PersonOtherState":"Tokyo", "PersonOtherPostalCode":"70098", "PersonOtherCountry":"Japan", "PersonOtherCountryCode":"JP", "PersonOtherPhone":"7890123456", "PersonEmail":"partner.akhila.a_1@philips.com" }, "Asset":{ "SerialNumber":"" }, "Owner":{ "Name":"Akhila a" }, "Product__r":{ "Name":"SCF332/01", "ProductCode":"AVENT Comfort single electric breast pump" }, "Q_R_Symptom_Coding__r":{ "Patient_User_Harmed__c":"false", "Potential_Safety_Event_PSE__c":"true", "Security__c":"false", "Privacy__c":"false", "Context_Source_Code_L1__c":"", "Context_Source_Code_L2__c":"", "Context_Source_Code_L3__c":"", "Function_Source_Code_L1__c":"FUN-PHC-01", "Function_Source_Code_L2__c":"FUN-PHC-01-02", "Function_Source_Code_L3__c":"FUN-PHC-01-02-01", "Device_Problem_Source_Code_L1__c":"DPR-PHC-01", "Device_Problem_Source_Code_L2__c":"DPR-PHC-01-01", "Device_Problem_Source_Code_L3__c":"DPR-PHC-01-01-01", "Patient_Outcome_Source_Code_L1__c":"", "Patient_Outcome_Source_Code_L2__c":"", "Patient_Outcome_Source_Code_L3__c":"" } } ] }');
            response.setStatusCode(200);   
        }
        
        //Fetch same record that created while sending JSON
        TW_CaseDetails__c twCaseRecord = [SELECT ID, Status__c FROM TW_CaseDetails__c WHERE Id =: twId Limit 1];
        if (response.getStatusCode() == 200) {
            twCaseRecord.Status__c ='Received by Boomi';
        } else {
            twCaseRecord.Status__c ='Error from Boomi';
        }
        try{
            update twCaseRecord;
        }catch(Exception e){
            system.debug('Exception -->' +e.getMessage());
        }
        
    }
}