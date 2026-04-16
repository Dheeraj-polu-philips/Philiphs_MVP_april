/**
@Classname :      B2C_WorkOrderClass_Mulesoft
@Description :    This class is written to receive requests related to Work Order and Replacement Order from Workshops, GCS
                    and SAP FIL systems via ESB system.
                  THis class (REST format) is Wrapper for B2C_WorkOrderClass(SOAP format)   
@Author:           Anup Kulkarni
@Modified by:      Anup Kulkarni
@modified on:    29-Nov-@021
**/

@RestResource(urlMapping = '/Workorder_MS/*')
global with sharing class B2C_WorkOrderClass_Mulesoft {
    public static string Short_Description;
    public static String MandatoryDaTa = '\n';
    public static String CaseExistFlag;
    public static Boolean ValidateEmail;
    public static String ValidationMessage;
    public static String XCorrelationID;
    //Response Wrapper Class

    global class ResponseWrapper {
        public String StatusCode;
        public String StatusMessage;
    }

    @HttpPost
    global static ResponseWrapper upsertWorkOrderInformation() {
        Case existingCase;
        B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft WorkOrderInformation_MS; // = new B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft();
        B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation; //=  new B2C_WorkOrderClass.WorkOrderWrapperObject();        
        ResponseWrapper resp = new ResponseWrapper();
        String requestBody;

        //try {
        requestBody = RestContext.request.requestBody.toString();
        //replaceReserveKeywords
        String StrBody = B2C_Map_DSDF_CDM_Mulesoft.replaceReserveKeywordsInJSON(requestBody, false);
        // cast string Body recieved to WorkOrderWrapperObject_mulesoft      
        WorkOrderInformation_MS = (B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft) JSON.deserializestrict(strbody, B2C_XC3Repairorder2shops_Mulesoft.WorkOrderWrapperObject_mulesoft.class);
        //Map CDM TO DSDF model
        
        if (WorkOrderInformation_MS != null) {
            XCorrelationID = WorkOrderInformation_MS.Header.XCorrelationID;
            WorkOrderInformation = B2C_Map_DSDF_CDM_Mulesoft.ConvertCDMtoDSDF(WorkOrderInformation_MS);
        }
        if (WorkOrderInformation != null) {

            If(WorkOrderInformation.mainDataBatchDocumenttype != null && WorkOrderInformation.mainDataBatchDocumenttype == 'ORU') {
                If((WorkOrderInformation.mainDataIncidentNumberCall != null && WorkOrderInformation.mainDataIncidentNumberCall != '') || (WorkOrderInformation.mainDataIncidentNumberWorkshop != null && WorkOrderInformation.mainDataIncidentNumberWorkshop != '')) {
                    //Sequencing of records based on statusDataTimeStamp (Last updated time coming from WrokShops)
                     If(WorkOrderInformation.mainDataIncidentNumberCall != null && WorkOrderInformation.mainDataIncidentNumberCall != '')
                      {
                          existingCase = B2C_CaseDAO.getWorkOrderexistingCaseInfo(WorkOrderInformation.mainDataIncidentNumberCall);
                      }
                      else if (WorkOrderInformation.mainDataIncidentNumberWorkshop != null && WorkOrderInformation.mainDataIncidentNumberWorkshop != '')
                      {
                          existingCase = B2C_CaseDAO.getWOCaseByExtWONo(WorkOrderInformation.mainDataIncidentNumberWorkshop);
                      }

                    if (existingCase != null && ((WorkOrderInformation.statusDataTimeStamp != null && WorkOrderInformation.statusDataTimeStamp != '' && DateTime.ValueOfGMT(WorkOrderInformation.statusDataTimeStamp) >= existingCase.WO_Last_Update_Date__c) || existingCase.WO_Last_Update_Date__c == null)) {
                        
                        Account existingAccount;
                        //B2C_UpdateWorkOrderInfo.updateCaseWorkShopInfo(WorkOrderInformation);      
                    } else {
                        //Capture the DSDF message in the ERROR LOG object
                        //WorkOrderClassList.add(WorkOrderInformation);
                        //B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf('New Sequential Error Captured'));
                         //-------------Validation of data before insertion for ORU------------//
                         MandatoryDaTa = MandatoryDaTa +
                        'WorkOrderInformation.mainDataIncidentNumberCall : ' + WorkOrderInformation.mainDataIncidentNumberCall + (existingCase != null ? '--Case Exist' : '--Case NOT Exist') + '\n' +
                        'WorkOrderInformation.statusDataDescription : ' + WorkOrderInformation.statusDataDescription +  
                        (String.isBlank(WorkOrderInformation.statusDataDescription ) ? '--statusDataDescription NOT Proivded' : '') + '\n' +
                        'WorkOrderInformation.statusDataTimeStamp : ' + WorkOrderInformation.statusDataTimeStamp +
                        (String.isBlank(WorkOrderInformation.statusDataTimeStamp) ? '--statusDataTimeStamp CANNOT be NULL' : '')  + '\n' +
                        'existingCase.WO_Last_Update_Date__c           : ' + (existingCase != null ? String.valueOf(existingCase.WO_Last_Update_Date__c) : '') + '\n' + //'existingCase.WO_Last_Update_Date__c : '           + existingCase.RO_Last_Update__c + '\n' +
                        'WorkOrderInformation.statusDataTimeStamp (should be greater) >= existingCase.WO_Last_Update_Date__c' + '\n' +
                        'OR existingCase.WO_Last_Update_Date__c should NOT be NULL';
                        
                    //IF Validation message is pouplated,then it will throw https  Status code : 500 to external system   
                    ValidationMessage =
                    (String.isBlank(WorkOrderInformation.statusDataTimeStamp) == TRUE ? 'statusDataTimeStamp CANNOT be NULL' : '') +
                    (String.isBlank(WorkOrderInformation.statusDataDescription) ? '' : '..statusDataDescription CANNOT be NULL ') ;
                    
                        ErrorLog('New Sequential Error Captured Mulesoft ORU : ' + MandatoryDaTa  , XCorrelationID, requestBody, WorkOrderInformation);
                    }
                    //End        
                }
            } //CHeck for Incoming Sap Payload
            else If(WorkOrderInformation.mainDataBatchDocumenttype != null && WorkOrderInformation.mainDataBatchDocumenttype == 'PAU') {
                If(WorkOrderInformation.mainDataIncidentNumberCall != null && WorkOrderInformation.mainDataIncidentNumberCall != '') {
                    existingCase = B2C_CaseDAO.getWorkOrderexistingCaseInfo(WorkOrderInformation.mainDataIncidentNumberCall);
                }

                if (existingCase != null && ((WorkOrderInformation.statusDataTimeStamp != null && WorkOrderInformation.statusDataTimeStamp != '' && DateTime.ValueOfGMT(WorkOrderInformation.statusDataTimeStamp) >= existingCase.RO_Last_Update__c) || existingCase.RO_Last_Update__c == null)) {             
                    //B2C_ReplacementOrderSAP.updateReplacementOrderStatus(WorkOrderInformation);
                } else {
                    //-------------Validation of data  PAU------------//                    
                    //Capture the CDM message in the ERROR LOG object
                    //WorkOrderClassList.add(WorkOrderInformation);
                    MandatoryDaTa = MandatoryDaTa +
                        'WorkOrderInformation.mainDataIncidentNumberCall : ' + WorkOrderInformation.mainDataIncidentNumberCall + (existingCase != null ? '--Case Exist' : '--Case NOT Exist') + '\n' +
                        'WorkOrderInformation.statusDataDescription : ' + WorkOrderInformation.statusDataDescription +  
                        (String.isBlank(WorkOrderInformation.statusDataDescription ) ? '--statusDataDescription NOT Proivded' : '') + '\n' +
                        'WorkOrderInformation.statusDataTimeStamp : ' + WorkOrderInformation.statusDataTimeStamp + 
                        (String.isBlank(WorkOrderInformation.statusDataTimeStamp) ? '--statusDataTimeStamp CANNOT be NULL' : '')  + '\n' +
                        'existingCase.RO_Last_Update__c           : ' + (existingCase != null ? String.valueOf(existingCase.RO_Last_Update__c) : '') + '\n' + //'existingCase.RO_Last_Update__c : '           + existingCase.RO_Last_Update__c + '\n' +
                        'WorkOrderInformation.statusDataTimeStamp (should be greater) >= existingCase.RO_Last_Update__c' + '\n' +
                        'OR existingCase.RO_Last_Update__c should NOT be NULL';
                        
                    ValidationMessage =
                    (String.isBlank(WorkOrderInformation.statusDataTimeStamp)  ? 'statusDataTimeStamp CANNOT be NULL' : '') +
                    (String.isBlank(WorkOrderInformation.statusDataDescription) ? '..statusDataDescription CANNOT be NULL' : '') ;
                    
                    ErrorLog('New Sequential Error Captured Mulesoft PAU:' + MandatoryDaTa, XCorrelationID, requestBody, WorkOrderInformation);
                    //B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf('New Sequential Error Captured'));

                }

            }
            else If(WorkOrderInformation.mainDataBatchDocumenttype != null && WorkOrderInformation.mainDataBatchDocumenttype == 'ORD') {
                //-------------Validation of data before insertion for ORD------------//
                //check if workshop exist
                Account workshop;
                If(WorkOrderInformation.workshopAddressDataIdentificationNumber != null && WorkOrderInformation.workshopAddressDataIdentificationNumber != '') {
                    workshop = B2C_AccountDAO.getWorkShopAccountInfo(WorkOrderInformation.workshopAddressDataIdentificationNumber);
                }
                //check if Email is valid
                String strEmail = WorkOrderInformation.ownerAddressDataContactEMail;
                //ValidateEmail = Pattern.matches('[a-zA-Z0-9._-]+@[a-zA-Z]+.[a-zA-Z]{2,20}[.]{0,1}[a-zA-Z]{0,2}', strEmail.trim());
                ValidateEmail = TRUE;
                
                //generate to stirng to be sent to error log
                //if(((!String.isBlank(WorkOrderInformation.ownerAddressDataContactPhone)) || (!String.isBlank(WorkOrderInformation.ownerAddressDataContactPhone2))) || !ValidateEmail || String.isBlank(WorkOrderInformation.ownerAddressDataName) || ( workshop == null ) ) {
                if(((String.isNotBlank(WorkOrderInformation.ownerAddressDataContactPhone)) || (String.isNotBlank(WorkOrderInformation.ownerAddressDataContactPhone2))) && ValidateEmail && String.isNotBlank(WorkOrderInformation.ownerAddressDataName) && (workshop != null) ) {                
                //BUG-2602848:Abhinaba Poddar:Added Email check to fix this issue
                //if(((String.isNotBlank(WorkOrderInformation.ownerAddressDataContactPhone)) || (String.isNotBlank(WorkOrderInformation.ownerAddressDataContactPhone2))) && String.isNotBlank(strEmail) && String.isNotBlank(WorkOrderInformation.ownerAddressDataName) && (workshop != null) ) {
                    
                }
                else {
                   MandatoryDaTa = '\n' + 'WorkOrderInformation.ownerAddressDataContactPhone : ' + WorkOrderInformation.ownerAddressDataContactPhone + '\n' +
                    'WorkOrderInformation.ownerAddressDataContactPhone2 : ' + WorkOrderInformation.ownerAddressDataContactPhone2 + '\n' +
                    'WorkOrderInformation.ownerAddressDataContactEMail : ' + WorkOrderInformation.ownerAddressDataContactEMail +
                    //(ValidateEmail == TRUE ? '--EmailID is Valid' : '--EmailID is NOT Valid'+strEmail) + '\n' +
                    //BUG-2602848:Abhinaba Poddar:Added Email check to fix this issue
                    (String.isNotBlank(strEmail) == TRUE ? '--EmailID is Valid' : '--EmailID is NOT Valid'+strEmail) + '\n' +
                    'WorkOrderInformation.ownerAddressDataCustomerGroup : ' + WorkOrderInformation.ownerAddressDataCustomerGroup + '\n' +
                    'WorkOrderInformation.ownerAddressDataName : ' + WorkOrderInformation.ownerAddressDataName +
                    (WorkOrderInformation.ownerAddressDataName != null ? '' : '--LastName NOT Proivded ') + '\n' +
                    'WorkOrderInformation.workshopAddressDataIdentificationNumber : ' + WorkOrderInformation.workshopAddressDataIdentificationNumber +
                    (workshop != null ? '--Workshop Exist in SF' : '--Workshop DOES NOT Exist in SF') +  '\n' +
                    'WorkOrderInformation.statusDataDescription : ' + WorkOrderInformation.statusDataDescription +  
                     (String.isBlank(WorkOrderInformation.statusDataDescription ) ? '--statusDataDescription NOT Proivded' : '') + '\n' ;
                    
                    //BUG-2602848:Abhinaba Poddar:Added Email and Phone fields check to fix this issue
                    ValidationMessage =
                    //(ValidateEmail != TRUE ? 'ownerAddressDataContactEMail i.e EmailID is NOT Valid' : '') + 
                    (String.isBlank(strEmail) == TRUE ? 'ownerAddressDataContactEMail i.e EmailID is NOT Valid' : '') +
                    (String.isBlank(WorkOrderInformation.ownerAddressDataContactPhone) == TRUE ? 'ownerAddressDataContactPhone i.e Phone is NOT Valid' : '') +
                    (String.isBlank(WorkOrderInformation.ownerAddressDataContactPhone2) == TRUE ? 'ownerAddressDataContactPhone2 i.e Phone2 is NOT Valid' : '') +
                    (String.isBlank(WorkOrderInformation.ownerAddressDataName) ? '..ownerAddressDataName i.eLastName is Manadatory' : '') +
                    (String.isBlank(WorkOrderInformation.statusDataDescription)  ? '..statusDataDescription CANNOT be NULL' : ' ') ;
                
                ErrorLog('Below Mandatory Fields should NOT be empty for ORD' + MandatoryDaTa, XCorrelationID, requestBody, WorkOrderInformation);
                }
                //-------------Validation END----//
            }
            else If(WorkOrderInformation.mainDataBatchDocumenttype != null && (WorkOrderInformation.mainDataBatchDocumenttype == 'CLS' || WorkOrderInformation.mainDataBatchDocumenttype == 'CLR'))
             {  Case existingROCase;
                 //system.debug('Inside GCS');
                 //B2C_ReplacementOrderGCS.gcsReplacementOrder(WorkOrderInformation);
                  //gcsROInformation.mainDataIncidentNumberCall
                 If(WorkOrderInformation.mainDataIncidentNumberCall != null && WorkOrderInformation.mainDataIncidentNumberCall != '')
                {
                 existingROCase = B2C_CaseDAO.getWorkOrderexistingCaseInfo(WorkOrderInformation.mainDataIncidentNumberCall);
                }
                //-------------Validation of data from GCS for CLR/CLS------------//
                 if(String.isBlank(WorkOrderInformation.statusDataDescription) || String.isBlank(WorkOrderInformation.statusDataTimeStamp)|| existingROCase ==null ){
                 MandatoryDaTa = MandatoryDaTa +
                        'WorkOrderInformation.mainDataBatchDocumenttype : ' + WorkOrderInformation.mainDataBatchDocumenttype +  '\n' +
                        'WorkOrderInformation.mainDataIncidentNumberCall : ' + WorkOrderInformation.mainDataIncidentNumberCall + (existingROCase != null ? '--Case Exist' : '--Case NOT Exist') + '\n' +
                        'WorkOrderInformation.statusDataDescription : ' + WorkOrderInformation.statusDataDescription +  
                        (String.isBlank(WorkOrderInformation.statusDataDescription ) ? '--statusDataDescription NOT Proivded' : '') + '\n' +
                        'WorkOrderInformation.statusDataTimeStamp : ' + WorkOrderInformation.statusDataTimeStamp + '\n' ;
                        //'existingCase.RO_Last_Update__c           : ' + (existingROCase != null ? String.valueOf(existingROCase.RO_Last_Update__c) : '') + '\n' + //'existingCase.RO_Last_Update__c : '           + existingCase.RO_Last_Update__c + '\n' +
                        //'WorkOrderInformation.statusDataTimeStamp (should be greater) >= existingCase.RO_Last_Update__c' + '\n' +
                       // 'OR existingCase.RO_Last_Update__c should NOT be NULL';
                
                //BUG-2602848:Abhinaba Poddar:Added statusDataDescription and statusDataTimeStamp check to fix this issue
                ValidationMessage =
                //(ValidateEmail != TRUE ? 'ownerAddressDataContactEMail i.e EmailID is NOT Valid' : '') + 
                (String.isBlank(WorkOrderInformation.statusDataDescription ) ? '--statusDataDescription NOT Proivded' : '') + '\n' +
                (String.isBlank(WorkOrderInformation.statusDataTimeStamp)  ? '--statusDataTimeStamp NOT Proivded' : ' ') ;
                       
                   ErrorLog('New Sequential Error Captured Mulesoft CLR/CLS :' + MandatoryDaTa, XCorrelationID, requestBody, WorkOrderInformation);  
                 }
             }
            //Call upsertWorkOrderInformation webservice used for DSDF.by deafult Run below
            
            
            //BUG-2602848:Abhinaba Poddar:Added the if-check to fix this issue
            if(String.isBlank(ValidationMessage)){
               	B2C_WorkOrderClass.upsertWorkOrderInformation(WorkOrderInformation);
                //ID jobID = System.enqueueJob(new B2C_WorkOrderClassNew(workOrderInformation));
            }
        }
        
        if(String.isNOTblank(ValidationMessage)){
            RestResponse res = RestContext.response;
            res.statusCode = integer.valueOf(B2C_Mulesoft_Setting__mdt.getInstance('validation_http_status_code').value__C);//500 -fail,200 - sucess.Set custom response in case mandatory fields are present.
            resp.statusCode = 'Done';
            resp.statusMessage =  ValidationMessage ;    
        }else{
            resp.statusCode = 'Done';
            resp.statusMessage = 'Test success message';
        }
        return resp;
    }
    
    public static void ErrorLog(String Error_Description, String Short_Description, string requestBody, B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation) {


        Error_Log__c errorLog = new Error_Log__c();
        errorLog.Direction__c = 'Inbound';
        errorLog.Error_Description__c = Error_Description;
        errorLog.Short_Description__c = Short_Description;
        errorLog.Message_Body__c = requestBody;
        if (WorkOrderInformation != null) {
            errorLog.External_ID__c = WorkOrderInformation.mainDataIncidentNumberWorkshop;
            errorLog.Internal_ID__c = WorkOrderInformation.mainDataIncidentNumberCall;
            errorLog.Operation_Type__c = WorkOrderInformation.mainDataBatchDocumenttype;
        }
        errorLog.External_System__c = 'MULESOFT';
        if (errorLog.Internal_ID__c != Null && errorLog.Internal_ID__c != '') {
            List < Case > CaseList = [Select Id, AccountId, AssetId from
                case where CaseNumber = :
                    errorLog.Internal_ID__c
            ];
            if (caselist.size() > 0) {
                //erroralias.Related_Record_Id__c=CaseList[0].Id;
                String fullRecordURL = URL.getOrgDomainUrl().toExternalForm() + '/' + CaseList[0].id;
                errorLog.Link__c = '<a href="' + fullRecordURL + '">Click Here</a>';
            }
        }
        insert errorLog;
        //SendEmail(errorLog);
    }

   

}