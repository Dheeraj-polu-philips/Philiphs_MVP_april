/**
@Classname :       B2C_ErrorLogUtility
@Description :     US183068: Logging of errors for Remote Call In type  interfaces  and specifically Event Publisher errors
@Author:           Sujit Nirkhe
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
5.5     04/07/2016  Bijesh Kumar        Added error logging for PSAP interface(US183811)
6.5     05/11/2016  Sujit Nirkhe        Added error logging for SAP interface(US183455)
6.5     25/11/2016  Sujit Nirkhe        Added error assessment method(US183455)
6.5     06/06/2016  Bijesh Kumar        Added null check for error status fetched from custom settings object 'B2C Error Assessment'(US183455)
6.5     14/07/2016  Sujit Nirkhe        Added error logging for MSODB interface(US183455)
**/
public inherited sharing class B2C_ErrorLogUtility {
    public static void AssignInterfaceFields(List < Error_Log__c > newErrorLogs) {
        
        for (Error_Log__c err: newErrorLogs) {
            
            if (err.External_System__c == 'Event Publisher') {
                err.Error_Status__c= 'New';
                if(err.Message_Body__c==null)
                    continue;
                string xmlMessageBody = err.Message_Body__c;
                System.debug('msgBody : '+xmlMessageBody );
                xmlMessageBody = xmlMessageBody.unescapeHtml4();
                try{
                    Dom.Document doc = new Dom.Document();
                    doc.load(xmlMessageBody);
                    
                    //Retrieve the root element for this document.
                    Dom.XMLNode rootNode = doc.getRootElement();
                    System.debug('rootNode.getName()'+rootNode.getName());
                    if(rootNode.getName()=='Asset'){
                        for (dom.XmlNode innerNode: rootNode.getchildElements()) {
                            if (innerNode.getname() == 'AccountId') {
                                err.Internal_ID__c = innerNode.gettext();
                            }
                            
                            if (innerNode.getname() == 'Asset_External_Id__c') {
                                err.External_ID__c = innerNode.gettext();
                            }
                            if (innerNode.getname() == 'Event_Code__c') {
                                err.Interface_Field_1__c = innerNode.gettext();
                            }
                        }
                    }
                    else if(rootNode.getName() =='ContractLineItem'){
                        for (dom.XmlNode innerNode: rootNode.getchildElements()) {
                            if (innerNode.getname() == 'ServiceContractId') {
                                err.Internal_ID__c = innerNode.gettext();
                            }
                            if (innerNode.getname() == 'Event_Code__c') {
                                err.Interface_Field_1__c = innerNode.gettext();
                            }
                            
                            if (innerNode.getname() == 'Contract_Line_External_Id__c') {
                                err.External_ID__c = innerNode.gettext();
                            }
                            
                        }
                    }
                }catch(Exception e)
                {
                    System.debug(e);
                }
                if(err.Internal_ID__c !=null && err.Internal_ID__c!= ''){
                    String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + err.Internal_ID__c;
                    err.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
                }
                // Start-Bijesh Kumar-Added error logging for PSAP interface(US183811)
            }else if (err.External_System__c == 'PSAP') {
                err.Error_Status__c= 'New';
                if(err.Message_Body__c==null)
                    continue;
                string xmlMessageBody = err.Message_Body__c;
                System.debug('msgBody : '+xmlMessageBody );
                xmlMessageBody = xmlMessageBody.unescapeHtml4();
                try{
                    Dom.Document doc = new Dom.Document();
                    doc.load(xmlMessageBody);
                    
                    //Retrieve the root element for this document.
                    Dom.XMLNode rootNode = doc.getRootElement();
                    System.debug('rootNode.getName()'+rootNode.getName());
                    for (dom.XmlNode innerNode: rootNode.getchildElements()) {
                        System.debug('inner node value ::::: '+innerNode.getname());
                        if (innerNode.getname() == 'Id') {
                            err.Internal_ID__c = innerNode.gettext();
                        }                    
                    }
                }catch(Exception e)
                {
                    System.debug(e);
                }
                if(err.Internal_ID__c !=null && err.Internal_ID__c!= ''){
                    String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + err.Internal_ID__c;
                    err.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
                }
            }
            // End-Bijesh Kumar-Added error logging for PSAP interface(US183811)
            // Start-Sujit Nirkhe-Added error logging for SAP interface(US183455)
            else if (err.External_System__c == 'SAP') {
                err.Error_Status__c= 'New';
                if(err.Message_Body__c==null)
                    continue;
                string xmlMessageBody = err.Message_Body__c;
                xmlMessageBody = xmlMessageBody.unescapeHtml4();
                try{
                    Dom.Document doc = new Dom.Document();
                    doc.load(xmlMessageBody);
                    
                    //Retrieve the root element for this document.
                    Dom.XMLNode rootNode = doc.getRootElement();
                    for (dom.XmlNode innerNode: rootNode.getchildElements()) {
                        //For current implementation purpose only, caseId field is referred. Later on it needs to be replaced and tested as per actual request from SAP
                        if (innerNode.getname() == 'Id') {
                            err.Internal_ID__c = innerNode.gettext();
                        }
                    }
                }catch(Exception e)
                {
                    System.debug(e);
                }
                if(err.Internal_ID__c !=null && err.Internal_ID__c!= ''){
                    String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + err.Internal_ID__c;
                    err.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
                }
            } // End-Sujit Nirkhe-Added error logging for SAP interface(US183455)
            // Start-Sujit Nirkhe-Added error logging for MSODB interface(US207408)
            else if (err.External_System__c == 'MSODB') {
                err.Error_Status__c= 'New';
                if(err.Message_Body__c==null)
                    continue;
                string xmlMessageBody = err.Message_Body__c;
                xmlMessageBody = xmlMessageBody.unescapeHtml4();
                try{
                    Dom.Document doc = new Dom.Document();
                    doc.load(xmlMessageBody);
                    
                    //Retrieve the root element for this document.
                    Dom.XMLNode rootNode = doc.getRootElement();
                    for (dom.XmlNode innerNode: rootNode.getchildElements()) {
                        //For current implementation purpose only, caseId field is referred. Later on it needs to be replaced and tested as per actual request from SAP
                        
                        System.debug('Inner Node -' + innerNode.getname());
                        if (innerNode.getname() == 'i_sfdcid') {
                            err.Internal_ID__c = innerNode.gettext();
                        }
                        /*for (dom.XmlNode innerNode1: innerNode.getchildElements()) {
System.debug('Inner Depth2 Node -' + innerNode1.getname());
for (dom.XmlNode innerNode2: innerNode1.getchildElements()) {
System.debug('Inner Depth3 Node -' + innerNode2.getname());
if (innerNode2.getname() == 'i_sfdcid') {
err.Internal_ID__c = innerNode2.gettext();
}
}
}*/
                    }
                }catch(Exception e)
                {
                    System.debug(e);
                }
                if(err.Internal_ID__c !=null && err.Internal_ID__c!= ''){
                    String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + err.Internal_ID__c;
                    err.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
                }
            } // End-Sujit Nirkhe-Added error logging for MSODB interface(US207408)
            else if (err.External_System__c != null && err.External_System__c.startsWith('Enrollment')) {
                err.Error_Status__c= 'New';
            }//US266167 End Aarti Jagtap : BUILD and TEST - Create Error Handling for Enrollment Process
        }
    }
    // Start-Sujit Nirkhe-Added error assessment(US183069)
    public static void assessErrors(List<Error_Log__c> lstErrorLogs)
    {
        List<Group> errorLogsQueues = B2C_ErrorLogTriggerDAO.getErrorLogQueues();
        List<B2C_Error_Assessment__c> lstAssessmentCriteria = B2C_Error_Assessment__c.getAll().values();
        Map<String, Map<String,B2C_Error_Assessment__c>> errAssessInterfaceMap = new Map<String, Map<String,B2C_Error_Assessment__c>>();
        Map<String, B2C_Error_Assessment__c> errAssessGenericMap = new Map<String, B2C_Error_Assessment__c>(); 
        Map<String, Id> queueMap = new Map<String,Id>();
        Id sfdcQueue;
        Id businessQueue;
        set<String> emailIds = new set<String>();
        Map<String, User> userMap = new Map<String,User>();
        For(Group erQueue : errorLogsQueues)
        {
            queueMap.put(erQueue.Name,erQueue.Id);
        }
        for(B2C_Error_Assessment__c errAssessRec : lstAssessmentCriteria)
        {
            if(errAssessRec.Interface__c != null)
            {
                if(errAssessInterfaceMap.containsKey(errAssessRec.Possible_Error_String__c))
                {
                    errAssessInterfaceMap.get(errAssessRec.Possible_Error_String__c).put(errAssessRec.Interface__c , errAssessRec);
                }
                else{
                    errAssessInterfaceMap.put(errAssessRec.Possible_Error_String__c, new Map<String,B2C_Error_Assessment__c>());
                    errAssessInterfaceMap.get(errAssessRec.Possible_Error_String__c).put(errAssessRec.Interface__c , errAssessRec);
                }
            }
            else
            {
                if(errAssessGenericmap.containsKey(errAssessRec.Possible_Error_String__c))
                {
                    //errAssessGenericmap.put(errAssessRec.Possible_Error_String__c, errAssessRec);
                }
                else
                {
                    errAssessGenericmap.put(errAssessRec.Possible_Error_String__c, errAssessRec);
                }
            }
            emailIds.add(errAssessRec.Owner_Queue_Name_User_Email__c);
        }
        userMap = B2C_ErrorLogTriggerDAO.getUsersByEmail(emailIds);
        for(Error_Log__c errLog : lstErrorLogs)
        {
            Boolean relaterErrAssessFound = false;
            B2C_Error_Assessment__c relatedErrorAssess;
            if(errLog.Error_Description__c !=null && errLog.Error_Description__c !='')
            {
                for(String errStr:errAssessInterfaceMap.keySet()){
                    if(errLog.Error_Description__c.contains(errStr))
                    {
                        if(errAssessInterfaceMap.get(errStr).containsKey(errLog.External_System__c))
                        {
                            relatedErrorAssess = errAssessInterfaceMap.get(errStr).get(errLog.External_System__c);
                            relaterErrAssessFound = true;  
                            break;
                        }
                        else
                        {   
                            relaterErrAssessFound = false;
                        }
                    }
                }
                if(relaterErrAssessFound == false)
                {
                    for(String errStr:errAssessGenericmap.keySet())
                    {
                        if(errLog.Error_Description__c.contains(errStr))
                        {
                            relatedErrorAssess = errAssessGenericmap.get(errStr);
                            relaterErrAssessFound = true;
                        }
                    }
                }
                
            }
            if(relaterErrAssessFound == true)
            {
                errLog.Error_Qualification__c = relatedErrorAssess.Error_Qualification__c;
                errLog.Type_of_Error__c = relatedErrorAssess.Type_of_Error__c;
                if(relatedErrorAssess.Error_Status__c != null && relatedErrorAssess.Error_Status__c !=''){
                    errLog.Error_Status__c = relatedErrorAssess.Error_Status__c;
                }
                if(relatedErrorAssess.Owner_Queue_Name_User_Email__c!=null && relatedErrorAssess.Owner_Queue_Name_User_Email__c!='')
                {
                    if(queueMap.containsKey(relatedErrorAssess.Owner_Queue_Name_User_Email__c)){
                        errLog.OwnerId = queueMap.get(relatedErrorAssess.Owner_Queue_Name_User_Email__c);
                    }
                    else if(userMap.containsKey(relatedErrorAssess.Owner_Queue_Name_User_Email__c))
                    {
                        errLog.OwnerId = userMap.get(relatedErrorAssess.Owner_Queue_Name_User_Email__c).Id;
                    }
                }
            }
        }
    }
    
    // End-Sujit Nirkhe-Added error assessment(US183069)
    // US243160 - KM Error Logging & Alerting
    public static void KMXMLerrors(List<Knowledge_Article__kav> XMLArticle, String error)
    {
        if(XMLArticle != null && !XMLArticle.isEmpty())
        {
            Error_Log__c errLog = new Error_Log__c();
            //errLog.OwnerId = ownerId;
            errLog.Internal_ID__c =  XMLArticle[0].id;//internalId;
            errLog.Error_Description__c = 'KM XML generation error';
            errLog.Error_Status__c = 'New';
            errLog.Message_Body__c = error;
            errLog.Direction__c = 'Outbound';
            errLog.External_System__c = 'CQ5';
            String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + XMLArticle[0].id;
            errLog.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
            errLog.Interface_Field_1__c = XMLArticle[0].ArticleNumber;
            errLog.Interface_Field_2__c = String.valueOf(XMLArticle[0].VersionNumber);
            errLog.Interface_Field_3__c = XMLArticle[0].Language;
            errLog.Interface_Field_4__c = XMLArticle[0].PublishStatus;
            try{
                insert errLog;
            }catch(Exception e)
            {
                system.debug('Exception on errorLog insert' +e.getMessage());
            }
        }
    }
    //End of US243160.
    
    // Start-Srijan Saurya - Added TWCaseResponseErrorCheck
    //Serching for Error log from Boomi and Trackwise
    //This method called by B2C_ErrorLogTrigger
    public static void TWCaseResponseErrorCheck(List < Error_Log__c > newErrorLogs) {
        
        TW_CaseDetails__c twCaseDetails;// = new TW_CaseDetails__c();//User Story 1633505: commented as not able to give null check
        TW_Extraction_Detail__c twExtDetOldTimeStamp ;//= new TW_Extraction_Detail__c();//User Story 1633505: commented as not able to give null check
        For(Error_Log__c err : newErrorLogs){
            if(err.Source__c == 'XcellentCare' && err.External_System__c == 'Trackwise'){
                //Fetching TW_CaseDetails__c From Erro Log
                If(err.Interface_Field_2__c!=null){
                    twCaseDetails = [Select Id,Status__c,Name,Description__c, Boomi_Last_Extracted_CaseTimestamp__c From TW_CaseDetails__c Where Name =:err.Interface_Field_2__c ];
                }
                
                //Fetching Old Time stamp from TW_Extraction_Detail__c and updating with new if Success
                twExtDetOldTimeStamp = [SELECT Id, Boomi_Last_Extracted_Timestamp__c FROM TW_Extraction_Detail__c LIMIT 1];
                If(err.External_Status__c == 'true'){
                    twCaseDetails.Status__c = 'Received by Trackwise';
                    twExtDetOldTimeStamp.Boomi_Last_Extracted_Timestamp__c = twCaseDetails.Boomi_Last_Extracted_CaseTimestamp__c;
                }else if(err.External_Status__c == 'false'){
                    twCaseDetails.Status__c = 'Error from Trackwise';
                    twCaseDetails.Description__c = err.Error_Description__c;
                }
            }
            
        }
        try{
            if(twCaseDetails !=null){//User Story 1633505: 
            Update twCaseDetails;
                }
            if(twCaseDetails !=null){//User Story 1633505: 
            update twExtDetOldTimeStamp;
            }
        }catch(Exception e){
            system.debug('Exception -->' +e.getMessage());
        }
        
    }
    // End-Srijan Saurya - Added TWCaseResponseErrorCheck
}