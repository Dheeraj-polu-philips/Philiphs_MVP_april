/***
@ApexClass 	 : B2C_CaseTriggerHandler
@Description : This is a handler class of a Case Trigger (B2C_CaseTrigger).
@LASTMODIFIED : MODIFIED BY	    :  USER STORY
08/04/2014	: Rupsa Hore		: Added logic to capture Web to case, US90489, Home_Monitoring.
25/02/2016  : Yogesh Randive    : Added logic to RMA_DynamicFields__c field on Case object B2C_FraudComsumerAlertService.dynamicFieldsForRMA(). 
25/02/2021  : Prashant Chordia  : Commented and removed RMA_DynamicFields__c before recreation of field so it impact is nowhere(Will remove comments once completed).
25/03/2021  : Anustup Biswal    : Added logic to update the Business Type field for cases getting updated  from GCS.
19/04/2021  : Anustup Biswal    : Custom label B2C_Send_IN_RO_via_DB Added to implement the India Market Fall back , India RO's will flow via DellBoomi when Label value is only TRUE.
20/07/2021  : Anustup Biswal    : DA-PH Split logic updated.
07/09/2021  : Abhinaba Poddar   : US1545412:Added code to fix New Installation Case creation issue.
10/11/2021  : Srijan Saurya     : US#1654133 : Added D2B Web to Case logic for attaching the Business Account and Send Email.
11/01/2022  : Shivam Kumar      : US-1758688: Added logic to default Transaction Type to NEW ORDER for New Installation Cases.
14/07/2022  : Shivam Kumar      : US2102687 : Added logic for Case Field: Ship To - Auto Population.
10/03/2024	: Vedha S			: US3023153 : PIL : Resolve Prod issues from Feb Release- Task Trigger. 
30/04/2024  : Naresh C          : US 3094872 : Added the Logic to caluculate NPS score.
16/05/2024  : Nandan S          : US 3133671 : Added the Logic to summarise totalTimeSpent.
16/05/2024  : Nandan S     	  	: US 3165768 : XCARE Simplification: Optimize the "B2C_CaseTrigger" Case Trigger code.
***/

public class B2C_CaseTriggerHandler {
    public static Boolean acGCaseVal = true;
    public static B2C_PTP_ByPassSetting__c byPass;
    public static Id caseKMRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('KM_Feedback').getRecordTypeId();
    public static Id caseProdRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
    public static Id caseB2BPartnerRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('B2B_Partners').getRecordTypeId();
    public static Boolean runTestCode = false;
    /**
@Description  : BEFORE TRIGGER CONTEXT METHOD Called from B2C_CaseTrigger on Case object.
@Author       : Nandan S
@Param        : new List<Case>,old List<case>, new Map<Id,Case>, Old Map<Id,Case>.
**/
    public static void beforeTrigger(List<Case> newList, List<Case> oldList, Map<Id,Case> newMap, Map<Id,Case> oldMap){
        acGCaseVal = B2C_CaseManagement.ACGCaseCheck(newList);
        B2B2C_ByPassClass byPassClass = new B2B2C_ByPassClass();
        byPass = byPassClass.checkBypass();
        List<Case> caseListKM = new List<Case>();
        List<Case> caseListProduct = new List<Case>();
        List<Case> caseListB2BPartner = new List<Case>();
        List<Case> newInstallCaseList = new List<Case>(); //US1545412
        
        /*****TRIGGER BYPASS*****/
        if(byPass.Trigger_Bypass__c || !acGCaseVal){
            return;
        }
        
        //RecordType Distribution Lists
        for(Case cas : newList) {
            if(cas.RecordTypeID == caseKMRecordTypeId)
                caseListKM.add(cas);
            if(cas.RecordTypeID == caseProdRecordTypeId)
                caseListProduct.add(cas);
            if(cas.RecordTypeId== caseB2BPartnerRecordTypeId)
                caseListB2BPartner.add(cas);
            /*if(cas.Origin == 'Order Intake' && (cas.Case_Type__c == 'New installation' || cas.Case_Type__c == 'New Installation') && cas.Case_Domain__c == 'Medical Alert Service') {
                List<String> acg_onyx_Users = System.Label.ACG_Onyx_Users.Split(',');
                for (integer i =0; i<acg_onyx_Users.size(); i++) {
                    acg_onyx_Users[i] = acg_onyx_Users[i].trim();    
                }
                if (acg_onyx_Users.contains(UserInfo.getName()))
                    newInstallCaseList.add(cas);
            }*/
        }
        
        B2C_CaseTriggerHelper.ownerForOhcCases(newList);
        
        /*****BEFORE INSERT TRIGGER START*****/ 
        if(trigger.isInsert) {
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:START
            /*if(newInstallCaseList!=null && newInstallCaseList.size()>0) { //US1545412
                B2C_CrossObjectReferenceService.copyAddressfromSrvCon(newInstallCaseList);
                //US2102687 : Added below line for Case Field: Ship To - Auto Population 
                B2C_CaseManagement.updateShipToCase(newInstallCaseList);
                B2C_CaseManagement.putValueInCase(newInstallCaseList);
                //Added below code for US2050106                
                B2C_ServicePlanAndMaterialNumber.caseproductupdate(newInstallCaseList);
                return;
            }*/
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:END
            B2C_CaseTriggerHelper.checkForBlank(caseListProduct);
            if (!caseListKM.isEmpty()) {
                B2C_KM_Case_Populate.PopulateCaseData(caseListKM, null); //Code for US175206 
            }
            B2C_CaseTriggerHelper.email2CaseHandler(newList);
            if (!caseListProduct.isEmpty()) {
                B2C_QnRValidation.showQnRError(caseListProduct);
            }
            B2C_FraudComsumerAlertService.InsertTNTWorkOrderStatus(newList); //For adding default value to Work Order Status on Case for TNT
            B2C_FraudComsumerAlertService.checkWOcaseAsset(newList); //Prevent creating a new case when a WO case is not closed for a given asset.
            B2C_ProductNameOnCase.productNameOnCaseFromAsset(newList);
            B2C_UpdateCaseAlertMessageService.insertCaseAlertMessage(newList,NULL,True,False);
            if (B2C_WorkOrderClass.bypassTriggerMethod==false) { //If statement to bypass method when Trigger called from RMS Integration. Added by PH Team. US: 1000856 PIL :: CPU time limit exception in RMS/Infotip integration with Salesforce.
                B2C_Web2CaseService.WebToCase(newList);
                B2C_DLWeb2CaseService.WebToCase(newList);
            }
            B2C_CrossObjectReferenceService.updateLanguageOnCase(newList);
            B2C_SetAmbassadorOnCaseService.setAmbassadoronCase(newList);
            B2C_CrossObjectReferenceService.updateCurrency(newList);
            B2C_TriggerHelper.CaseFieldUpdatesExecuted();
            B2C_CaseTriggerHelper.dynamicFieldsForRMA(newList,NULL,True);  //Rally Id: US135159 : Connect with Encompass enriching RMA link.
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:START
            /*if(caseListB2BPartner != null && !caseListB2BPartner.isEmpty()) { //US262340 Logic to Update Program on Case for Service Contract.
                B2B2C_Utility.populateprogram(caseListB2BPartner);  
            }*/
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:END
            B2C_CaseTriggerHelper.populateProdWarehouse(newList); //R:13 -Code to populate product1 for warehouse
            if(B2C_WorkOrderClass.bypassTriggerMethod==false) {  //If statement to bypass method when Trigger called from RMS Integration. Added by PH Team. US: 1000856 PIL :: CPU time limit exception in RMS/Infotip integration with Salesforce.
                B2C_FraudComsumerAlertService.insertedCaseAlertMessage(newList,NULL,True); 
            }
        }
        /*****BEFORE INSERT TRIGGER END*****/ 
        
        /*****BEFORE UPDATE TRIGGER START*****/ 
        if(trigger.isUpdate) {
            if(B2C_CaseTriggerHelper.verifyNpsCases(newList,oldMap,true)){  //US 3094872 , 3129601 : Calculate NPS score.
                return;
            }
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:START
            /*if(newInstallCaseList!=null && newInstallCaseList.size()>0) { //US1545412
                return;
            }*/
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:END
            if(B2C_CheckRecursive.caseTriggerRecursiveCheck()){
                B2C_CalculateFirstTimeResolutionService.calculateFTR(newList);
                B2C_ProductNameOnCase.productNameOnCaseFromAsset(newList);
                B2C_UpdateCaseAlertMessageService.insertCaseAlertMessage(newList,oldList,False,False); 
                B2C_CheckOpenActivityOnCaseService.checkOpenActivity(newList,oldList,newMap);
                B2C_CaseTriggerHelper.updateDA_Cases(caseListProduct);
                if (!caseListKM.isEmpty()) {
                    B2C_KM_Case_Populate.PopulateCaseData(caseListKM,oldMap); //US175206 
                }
                if (!caseListProduct.isEmpty()) {
                    B2C_QnRValidation.showQnRError(caseListProduct); // US252473-For validating QnR coding for a case 01/06/2017.
                }
                if (!B2C_WorkOrderClass.bypassTriggerMethod) { //If statement to bypass method when Trigger called from RMS Integration. Added by PH Team. US: 1000856 PIL :: CPU time limit exception in RMS/Infotip integration with Salesforce.
                    B2C_FraudComsumerAlertService.insertedCaseAlertMessage(newList,oldMap,True);
                }
                B2C_CrossObjectReferenceService.updateLanguageOnCase(newList);
                B2C_FraudComsumerAlertService.UpdateTNTWorkOrderStatus(newList); //This is for adding default value to Work Order Status on Case for TNT on update.
                B2C_CrossObjectReferenceService.updateCurrency(newList);
            }
            B2C_TriggerHelper.CaseFieldUpdatesExecuted();
            B2C_CaseTriggerHelper.updateReplacementOrderStatus(newList,oldMap); //US151665 Interface to SAP FIL (SFDC Workflows).
            B2C_CaseTriggerHelper.dynamicFieldsForRMA(newList,oldMap,false);
            B2C_CaseTriggerHelper.timeTrackerSummaryCalc(newList,oldMap);
            B2C_CaseTriggerHelper.populateProdWarehouse(newList); //R:13 -Code to populate product1 for warehouse
        }
        /*****BEFORE UPDATE TRIGGER END*****/
        
        /*****BEFORE INSERT OR UPDATE TRIGGER*****/ 
        if(caseListProduct != Null && !caseListProduct.isEmpty()) { //Sayali : Li-Ion battery US 2417761
            B2C_CaseManagement.updateApplicableForLionCheck(caseListProduct,oldList,oldMap);
        }
        
    }
    
    /**
@Description  : AFTER TRIGGER CONTEXT METHOD Called from B2C_CaseTrigger on Case object.
@Author       : Nandan S
@Param        : new List<Case>,old List<case>, new Map<Id,Case>, Old Map<Id,Case>.
**/
    public static void afterTrigger(List<Case> newList, List<Case> oldList, Map<Id,Case> newMap, Map<Id,Case> oldMap){
        List<Case> caseListProduct = new List<Case>();
        List<Case> newInstallCaseList = new List<Case>(); //US1545412
        
        /*****TRIGGER BYPASS*****/
        if(byPass.Trigger_Bypass__c || !acGCaseVal){
            return;
        }
        
        //RecordType Distribution Lists
        for(Case cas : newList) {
            if(cas.RecordTypeID == caseProdRecordTypeId)
                caseListProduct.add(cas);
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:START
            /*if(cas.Origin == 'Order Intake' && (cas.Case_Type__c == 'New installation' || cas.Case_Type__c == 'New Installation') && cas.Case_Domain__c == 'Medical Alert Service') {
                List<String> acg_onyx_Users = System.Label.ACG_Onyx_Users.Split(',');
                for (integer i =0; i<acg_onyx_Users.size(); i++) {
                    acg_onyx_Users[i] = acg_onyx_Users[i].trim();    
                }
                if (acg_onyx_Users.contains(UserInfo.getName()))
                    newInstallCaseList.add(cas);
            }*/
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:END
        }
        
        /*****AFTER INSERT TRIGGER START*****/ 
        if(trigger.isInsert) {
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:START
            /*if(newInstallCaseList!=null && newInstallCaseList.size()>0) { //US1545412
                B2C_CaseManagement.assignRule(newInstallCaseList);
                return;
            }*/
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:END
            if(B2C_WorkOrderClass.bypassTriggerMethod==false) { //If statement to bypass method when Trigger called from RMS Integration. Added by PH Team. US: 1000856 PIL :: CPU time limit exception in RMS/Infotip integration with Salesforce.
                //Commented code - Hrishikesh 21-11-2025
                //B2C_CheckDuplicateCaseInsertCommLog.insertCaseCommentsCommLog(); //US164359 To insert Case Comment in case of Duplicate case insert based on Case Origin, Case Type, Case Reason. 
                B2C_SendEmailService.sendEmailWebCases(newList,null,true,true);
                B2C_FraudComsumerAlertService.insertedCaseAlertMessage(newList,null,False);
            }
            B2C_UpdateCaseAlertMessageService.insertCaseAlertMessage(newList,oldList,True,True);
            B2C_TriggerHelper.CaseFieldUpdatesExecuted();
            if (B2C_CheckRecursive.TNTexecuteonce) {
                B2C_CaseTriggerHelper.sendGcsOrWorkOrderRequest(caseListProduct,oldMap,true);
            }
            B2C_CaseTriggerHelper.webToCaseServiceD2B(newList);
        }
        /*****AFTER INSERT TRIGGER END*****/
        
        /*****AFTER UPDATE TRIGGER START*****/ 
        if(trigger.isUpdate) {
            if(B2C_CaseTriggerHelper.verifyNpsCases(newList,oldMap,false)){  //US 3094872 , 3129601 : Calculate NPS score.
                return;
            }
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:START
            /*if(newInstallCaseList.size()>0 && newInstallCaseList!=null) { //US1545412
                return;
            }*/
            //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code:END
            if(B2C_CheckRecursive.sendSMSOpenMarketRecursiveCheck()){
                B2C_SendSMSWorkOrderService.processSMSCases(newList,oldList); //SMS Open Market
            }
            B2C_TriggerHelper.CaseFieldUpdatesExecuted();
            if (B2C_CheckRecursive.TNTexecuteonce) {
                B2C_CaseTriggerHelper.sendGcsOrWorkOrderRequest(caseListProduct,oldMap,false);
            }
            B2C_UpdateCaseAlertMessageService.insertCaseAlertMessage(newList,oldList,False,True); 
            if (B2C_WorkOrderClass.bypassTriggerMethod==false) { //Story 2413857 CodeModified By Rohit Start
                if (caseListProduct != Null && !caseListProduct.isEmpty()) {
                    B2C_SendEmailService.sendEmailWebCases(caseListProduct,oldMap,false,true);
                } else {
                    B2C_SendEmailService.sendEmailWebCases(newList,oldMap,false,true);
                }
                B2C_FraudComsumerAlertService.insertedCaseAlertMessage(newList,oldMap,False);
            }
            
        }
        /*****AFTER UPDATE TRIGGER STOP*****/
        
    }
    
}