/**
@Classname     :   B2C_SendSMSOpenMarketService
@Description   :   US151435: This class is written to Send SMS through Open Market service provider.
@Author        :   Shirin Chhabriya       
@Created       :    08/13/2015
@Updated       :    Subhrajyoti 12/02/2016
**/

/***************************************************************************************************************************
Name: B2C_SendSMSOpenMarketService
Copyright © Philips
============================================================================================================================
Purpose: This class is written to Send SMS through Open Market service provider.
============================================================================================================================

History

VERSION     AUTHOR                  Modified DATE             DETAIL
1.0         Anshuman Pratap Singh   22/Feb/2024              Automated activity and Customer interaction has been set to true on Task
                                    11 June 2024             Automated activity logic removed
***************************************************************************************************************************/
Global inherited sharing class B2C_SendSMSOpenMarketServiceForWorkOrder{
    
    /**
@Description: US151435: This function gets case details for which SMS has to be sent
@Param: CaseId(ID),Recipient number(String), EmailTemplateName(String),ContactID(ID)
@Return: void
**/ 
    //US223952 - Resolve the issue of Single Email limit exceeded in sending automated SMS functionality
    //Updated the functionality to replace the merge field od email template with a custom settings(B2C_SmsMergeFields__c) and then send the SMS.
    public static void sendSMSCaseDetails(Id caseId,String emailTemplateName,String ReceipientNumber,Id conId){
        List<EmailTemplate> emailobjList = new List<EmailTemplate>();
        Map<String,B2C_SmsMergeFields__c> changemergefields= B2C_SmsMergeFields__c.getAll();
        Case casealias= [Select Work_Order_Status__c,Survey_Link__c,CaseNumber,External_Work_Order_Number__c,Exchange_By_Model__c,Exchange_By_Model__r.Name, Forwarder_Data__c,Tracking_Number__c,Assetid,Asset.SerialNumber,Contact.Firstname,Contact.Email,Contact.Name,ContactId,Product__c,Product__r.Name, Account.RecordTypeId,Workshop__c,Workshop__r.Name from case where id=: caseId];
        Id personAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        String smsBody;
        emailobjList=[select id,Body from EmailTemplate where DeveloperName=:emailTemplateName];
        //Added the line to check email list not empty US:3179832 
        if(!emailobjList.isEmpty()){
            smsBody = emailobjList[0]?.body;            
        }else{
            
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'B2C_SendSMSOpenMarketServiceForWorkOrder', Message_Body__c = 'For the case ' + caseId + ' the email template was received to send SMS is ' + emailTemplateName + ' not Available in the ORG so SMS not sent', Error_Status__c = 'New', Error_Description__c = 'Email Template not exist');
            insert errLogRec;
            return;            
        }
        String surveylink = Label.B2C_India_SMS_Survey_Link;
        String WOstatus = Label.B2C_WO_Status;
        if(casealias != null && casealias.Survey_Link__c != null){
            casealias.Survey_Link__c =  '' ;
        }
        for(B2C_SmsMergeFields__c alias : changemergefields.values()){
            if(smsBody.contains(alias.name) ){
                if(alias.Object_Name__c == 'Case' ){
                    if(alias.Field_Name__c == 'Survey_Link__c' && casealias.Work_Order_Status__c == system.label.B2C_WO_Status && personAccountRecordTypeId == casealias.Account.RecordTypeId){
                        casealias.Survey_Link__c =  surveylink ;
                        smsBody = smsBody.replace(alias.name,(String)casealias.get('Survey_Link__c')== '' ? ' ' : (String)casealias.get(alias.Field_Name__c));
                        }else{
                        smsBody = smsBody.replace(alias.name,(String)casealias.get(alias.Field_Name__c)==null?' ':(String)casealias.get(alias.Field_Name__c));
                        }  
                }
                else if(alias.Object_Name__c=='Contact' && casealias.contactid == null){
                    smsBody = smsBody.replace(alias.name,' ');
                }   
                else if(alias.Object_Name__c=='Contact' && casealias.contactid!= null){
                    smsBody = smsBody.replace(alias.name,(String)casealias.getSObject(alias.Object_Name__c).get(alias.Field_Name__c)==null?' ':(String)casealias.getSObject(alias.Object_Name__c).get(alias.Field_Name__c));
                } 
                else if(alias.Object_Name__c=='Asset' && casealias.Assetid == null){
                    smsBody = smsBody.replace(alias.name,' ');
                }   
                else if(alias.Object_Name__c=='Asset' && casealias.Assetid != null){
                    smsBody = smsBody.replace(alias.name,(String)casealias.getSObject(alias.Object_Name__c).get(alias.Field_Name__c)==null?' ':(String)casealias.getSObject(alias.Object_Name__c).get(alias.Field_Name__c));
                }
                else if(alias.Object_Name__c=='Exchange_By_Model__r' && casealias.Exchange_By_Model__c == null){
                    smsBody = smsBody.replace(alias.name,' ');
                }   
                else if(alias.Object_Name__c=='Exchange_By_Model__r' && casealias.Exchange_By_Model__c != null){
                    smsBody = smsBody.replace(alias.name,(String)casealias.getSObject(alias.Object_Name__c).get(alias.Field_Name__c)==null?' ':(String)casealias.getSObject(alias.Object_Name__c).get(alias.Field_Name__c));
                }
                else if(alias.Object_Name__c=='Product__r' && casealias.Product__c == null){
                    smsBody = smsBody.replace(alias.name,' ');
                }   
                else if(alias.Object_Name__c=='Product__r' && casealias.Product__c != null){
                    smsBody = smsBody.replace(alias.name,(String)casealias.getSObject(alias.Object_Name__c).get(alias.Field_Name__c)==null?' ':(String)casealias.getSObject(alias.Object_Name__c).get(alias.Field_Name__c));
                }
                //Added by Pranoti Patil
                else if(alias.Object_Name__c=='Workshop__r' && casealias.Workshop__c == null){
                    smsBody = smsBody.replace(alias.name,' ');
                }   
                else if(alias.Object_Name__c=='Workshop__r' && casealias.Workshop__c != null){
                    smsBody = smsBody.replace(alias.name,(String)casealias.getSObject(alias.Object_Name__c).get(alias.Field_Name__c)==null?' ':(String)casealias.getSObject(alias.Object_Name__c).get(alias.Field_Name__c));
                    System.debug('workshop name smsBody-->'+smsBody);
                }//End
            }
        }
        sendSMSWorkOrder(smsBody,receipientNumber,caseId,conId);
       }
    
    /**
@Description: This function sends HTTP request to send SMS
@Param: CaseId(ID),Recipient number(String), SMSText(String),ContactID(ID)
@Return: void
**/ 
    
    @future(callout=true)
    Global static void sendSMSWorkOrder(String smsBody,String receipientNumber,Id caseId,Id conId){
        String endPoint =   Label.B2C_OpenMarketEndpoint;
        String resConfirm = Label.B2C_ResponseConfirmation;
        String recNo ;
        
        if(receipientNumber.startsWith('+')){
            recNo = receipientNumber.substring(1);
        }
        else{
            recNo = receipientNumber;
        }
        
        //Variables
        HttpRequest req = new HttpRequest();
        HTTPResponse res = new HTTPResponse();
        Map<String,String> result = new Map<String,String>();
        String xmlRequest='';
        String xmlResponse='';
        String myBase64Creden = 'Basic '+EncodingUtil.base64Encode(Blob.valueof(Label.B2C_OpenMarket_Authentication));
        
        Http http = new Http();
        xmlRequest =  Label.B2C_XMLRequest_Protocol+(recNo!=null?recNo:'')+Label.B2C_XMLRequest_Message+smsBody+Label.B2C_XMLRequest_MessageClosure; 
        req.setEndpoint(endPoint); 
        req.setHeader('Content-Type', 'application/xml; charset=utf-8');
        req.setHeader('Authorization',myBase64Creden);
        req.setMethod('POST');   
        req.setTimeout(120000);//US 2585329: Technicle Debt Read time out 
        req.setBody(xmlRequest);
        if(!Test.isRunningTest()) {
            res = http.send(req);
            system.debug('res-----'+res.getbody());
        }else{
            res.setbody('Message received');
            res.setStatus(resConfirm);
        }
        
        //Creating task after message is received
        if(((string)res.getStatus()).contains(resConfirm)){
            Task taskObj= new Task();
            taskObj.subject='SMS Outbound';
            taskObj.Type='SMS Outbound';
            taskObj.Description=smsBody;
            taskObj.Priority='Low';
            taskObj.Status='Completed';
            taskObj.B2C_Customer_Interaction__c=true;
            if(caseId!=null) {
                taskObj.WhatId=caseId;
            }
            if(conId!=null) {
                taskObj.WhoId=conId;
            }
            B2C_ActivityDAO.insertTaskforSMSOpenMarket(taskObj); 
        }
        
    }
    
}