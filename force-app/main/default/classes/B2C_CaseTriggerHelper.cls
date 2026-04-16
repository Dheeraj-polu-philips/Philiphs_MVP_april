/**
@ApexClass 	  : B2C_CaseTriggerHelper
@Description  : This is a helper class for a B2C_CaseTriggerHandler which is called from B2C_CaseTrigger.
@LASTMODIFIED : MODIFIED BY     	: USER STORY
16/05/2024    : Nandan S     	  	: US 3165768 : XCARE Simplification: Optimize the "B2C_CaseTrigger" Case Trigger code.
**/
public class B2C_CaseTriggerHelper {
    
    public static Boolean verifyNpsCases(List<Case> newList, Map<Id,Case> oldMap, Boolean isBeforeUpdate){
        //US 3094872 , 3129601 : Added the Logic to calculate NPS score.
        set<id> aSet = new set<Id>();
        set<Id> accountIdSet = new set<Id>();
        for(Case cs : newList){
            if(oldMap.get(cs.Id).B2C_NPS_Score__c != cs.B2C_NPS_Score__c && cs.B2C_Survey_Agent_Owner__c != null ){
                aSet.add(cs.B2C_Survey_Agent_Owner__c);
                if(isBeforeUpdate){
                    return true;            
                }
            }
            if(oldMap.get(cs.Id).B2C_NPS_Score__c != cs.B2C_NPS_Score__c && cs.AccountId != null) {
                accountIdSet.add(cs.AccountId);
                if(isBeforeUpdate){
                    return true;            
                }
            }
        }
        if( (aSet.size() > 0 || accountIdSet.size() > 0) && !isBeforeUpdate){
            B2C_CheckOpenActivityOnCaseService.updateNPSSCore(aSet, accountIdSet);				
            return true;
        }
        return false;
    }
    
    public static void ownerForOhcCases(List<Case> newList){
        String usrProfile; 
        list<profile> pName = new list<profile>();
        pName = [select id,Name from profile where id =:UserInfo.getProfileId() limit 1];
        if (pName.size() > 0) {
            usrProfile = pName[0].name;
        }
        if(usrProfile == 'BP Support Agent') {
            for(Case cs : newList) {
                if(cs.WC_Claims__c == null){
                	cs.IsDentalCase__c = true;
                	cs.OwnerId = userInfo.getUserId();
                }
            }
        }
    }
    
    public static void updateDA_Cases(List<Case> caseListProduct){
        //--Updated by Anustup for DA-PH Split
        List<Case> caseLst = new List<Case>();
        for(case cid : caseListProduct) {
            if(cid.Product__c != null ) {
                caseLst.add(cid);
            }
        }
        if(!caseLst.isEmpty())
            DA_PH_SplitClass.splitDA(caseLst);
    }
    
    public static void checkForBlank(List<Case> caseListProduct){
        List<case> caseList = new List<case>();
        for(case cs: caseListProduct) {
            if (cs.Serial_Number_Reason_For_Blank__c == NULL) {
                caseList.add(cs);
            }
        }
        if(!caseList.isEmpty()) 
            B2C_CaseAssetSerial.checkForBlank(caseList);
    }
    
    public static void email2CaseHandler(List<Case> newList){
        List<case> emailList = new List<case>();
        for(case emailcase : newList) {
            if(!emailCase.IshomeMonitoring__C && emailCase.Case_Domain__C!='AL/DL')
                emailList.add(emailCase);
        }
        if(!emailList.isEmpty()) 
            B2C_Email2CaseService.Email2CaseHandler(emailList);
    }
    
    public static void sendGcsOrWorkOrderRequest(List<Case> caseListProduct, Map<Id,Case> oldMap, Boolean isInsert){
        //TNT webservice logic call
        Map<id,Boolean> insertoperation= new Map<id,Boolean>();
        Map<id,Boolean> insertoperationGCS= new Map<id,Boolean>();
        Set<Id> caseid= new Set<Id>();
        Set<Id> CaseGCS= new Set<Id>();
        String userName = UserInfo.getName();
        for(Case c:caseListProduct) {
            if(isInsert && (c.Work_Order_Type__c!=null && c.Workshop__c != null)) {
                if(c.External_Work_Order_Number__c != null) {
                    //This is to respond to Workshops with a status of 117 - order is created.
                    caseid.add(c.id);
                    insertoperation.put(c.id,True);
                }
                else {
                    if(c.Assetid != null && c.Accountid != null) {
                        // This is a create from Salesforce where additionally Asset is required.
                        caseid.add(c.id);
                        insertoperation.put(c.id,True);   
                    }
                }
            } 
            if(!isInsert) {
                //TNT Light Code
                Case oldcase = oldMap.get(c.Id);
                if(userName != Label.B2C_Integration_Agent && c.Work_Order_Status__c != null && ((oldcase.Work_Order_Status__c != c.Work_Order_Status__c && (c.Work_Order_Status__c == 'C35 - Notification' || c.Work_Order_Status__c.contains('EC') || c.Work_Order_Status__c.contains('111'))) || (oldcase.Work_Order_Status__c == c.Work_Order_Status__c && (c.Work_Order_Status__c == 'C35 - Notification' || c.Work_Order_Status__c.contains('EC')) && (oldcase.External_Comments__c!= c.External_Comments__c || oldcase.Internal_Comments__c!=c.Internal_Comments__c))) && c.Work_Order_Status__c != 'I12 – General System Error') {
                    caseid.add(c.id);
                    insertoperation.put(c.id,False);
                }
                //US220660 - This field is used to send the case number back to workshops if it failed to send it on an insert.
                if(userName == Label.B2C_Integration_Agent && c.Send_Case_Number_TNT_Update__c == True && oldcase.Send_Case_Number_TNT_Update__c != c.Send_Case_Number_TNT_Update__c ) {
                    caseid.add(c.id);
                    insertoperation.put(c.id,False);
                }
                //GCS Code
                if(userName == Label.B2C_Integration_Agent && c.Replacement_Order_Status__c != null && oldcase.Replacement_Order_Status__c != c.Replacement_Order_Status__c && c.Replacement_Order_Status__c.contains('R55') && c.Work_Order_Status__c != 'I12 – General System Error') {
                    CaseGCS.add(c.id);
                    insertoperationGCS.put(c.id,False);
                    caseid.add(c.id);
                    insertoperation.put(c.id,False);
                }
                if(userName != Label.B2C_Integration_Agent && c.Work_Order_Status__c != null && oldcase.Work_Order_Status__c != c.Work_Order_Status__c && c.Work_Order_Status__c.contains('R57') && c.Work_Order_Status__c != 'I12 – General System Error') {
                    caseid.add(c.id);
                    insertoperation.put(c.id,False);
                    if (c.Claim_ID__c !=null) {
                        CaseGCS.add(c.id);
                        insertoperationGCS.put(c.id,False);
                    }
                }
                //SAP Code
                if(userName == Label.B2C_Integration_Agent && c.Work_Order_Status__c != null && oldcase.Work_Order_Status__c != c.Work_Order_Status__c && c.Work_Order_Status__c.contains('431') && c.Standard_Exchange__c == 'Y' && c.Replacement_Order_Status__c != null && oldcase.Replacement_Order_Status__c != c.Replacement_Order_Status__c && c.Replacement_Order_Status__c.contains('111')) {
                    if ((c.Business_Type__c== 'DA') && Label.B2C_Send_IN_RO_via_DB == 'TRUE') {
                        B2C_CaseDAO.call_DA_ReplacementOrderService(c.id);
                    }else {
                        B2C_ReplacementOrderInvokeService.sendReplacementOrderRequest(c.id);    
                    }
                }
                //added by Saheli Pal (Li-on)// removed B2C_CaseManagement.getWorkshopName(c.Workshop__c).contains(Label.Account_Workshop) from below and added Applicable for lion check  by Sayali
                if(c.Workshop__c!= null) {
                    if(c.Li_ion_battery_Issue__c != oldMap.get(c.id).Li_ion_battery_Issue__c && c.Applicable_For_Li_ion_Check__c == true &&!(system.isBatch() && B2C_WorkorderInvokeService.isB2C_ReprocessOutboundErrrorLogsBatchRunning)) {
                        caseid.add(c.id);
                        insertoperation.put(c.id,False);
                        B2C_WorkorderInvokeService.sendWorkOrderRequest(caseid, insertoperation);
                        insertoperation.remove(c.id);
                    }
                }
            }     
        } 
        B2C_CheckRecursive.TNTexecuteonce = false;
        if(insertoperation != null && !insertoperation.isEmpty()) {
            //Workshop callout
            if (!(system.isBatch() && B2C_WorkorderInvokeService.isB2C_ReprocessOutboundErrrorLogsBatchRunning)) {
                B2C_WorkorderInvokeService.sendWorkOrderRequest(caseid,insertoperation);
            }   
        } 
        if(insertoperationGCS !=null && !insertoperationGCS.isEmpty()) {
            if (!(system.isBatch() && B2C_WorkorderInvokeService.isB2C_ReprocessOutboundErrrorLogsBatchRunning)) {
                //GCS callout
                B2C_WorkorderInvokeServiceGCS.sendGCSRequest(CaseGCS,insertoperationGCS);
            } 
        } 
    }
    
    public static void updateReplacementOrderStatus(List<Case> newList, Map<Id,Case> oldMap){
        //Code for US151665 Interface to SAP FIL (SFDC Workflows)
        List<Case> caseToBeUpdatedList = new List<Case>();
        for(case cs: newList) {
            if (cs.Replacement_Order_Status__c != oldMap.get(cs.id).Replacement_Order_Status__c && cs.Replacement_Order_Status__c != null &&
                cs.Replacement_Order_Status__c.startswith('R55')) {   
                    caseToBeUpdatedList.add(cs);
                }
        }
        if(caseToBeUpdatedList.size() > 0) {
            B2C_CaseOrderServiceClass.updateReplacementOrderStatus(caseToBeUpdatedList);
        }
    }
    
    public static void dynamicFieldsForRMA(List<Case> newList, Map<Id,Case> oldMap, Boolean isInsert){
        //Rally Id: US135159 : Connect with Encompass enriching RMA link
        List<Case> caseList = new List<case>();
        for(Case cs : newList) {
            if(isInsert && cs.Accountid != Null){
                caseList.add(cs);
            }else if( !isInsert && cs.Accountid != oldMap.get(cs.id).accountId) {
                if(cs.AccountId != Null){
                    caseList.add(cs);
                }else{
                    cs.RMA_DynamicFields__c = ''; 
                }
            }
        }
        if(caseList.size() > 0 && B2C_FraudComsumerAlertService.rmaFlag == false) {
            B2C_FraudComsumerAlertService.dynamicFieldsForRMA(caseList);
        }
    }
    
    public static void timeTrackerSummaryCalc(List<Case> newList, Map<Id,Case> oldMap){
        //US-US-3133671 Capture Time Spent per status
        Map<Id, Case> csMap = new Map<Id,Case>();
        for(Case cs : newList) {
            if (cs.Status!=NULL && cs.Status != oldMap.get(cs.id).Status && cs.Status.contains('Closed')) {
                csMap.put(cs.Id, cs);
            }
        }
        if(!csMap.isEmpty())
            B2C_CreateFormController.timeTrackerSummaryCalc(csMap); 
    }
    
    /***@Description :   US261080:Added logic for Implementing notifications via mentions.
@Author:        Riddhi
@Last Modified:  09/08/2017***/
    public static void webToCaseServiceD2B(List<Case> newList){
        List<Case> attachBusCasList = new List<Case>();
        List<Case> attachOHCBusCasList = new List<Case>();
        for (Case caseRec: newList) {
            //Start Of D2B Web To Case Logic
            //Added by Srijan Saurya on 10 Nov 2021 for US#1654133, This is to call handler 
            if (caseRec.isD2BCase__c == 'Yes' && B2C_WorkOrderClass.bypassTriggerMethod == false && caseRec.isConsumerLifestyle__c == false && caseRec.Case_Domain__c == 'B2B Online Shop' && caseRec.IsDentalCase__c == false) {  
                attachBusCasList.add(caseRec);                
            }
            if (caseRec.isD2BCase__c == 'Yes' && B2C_WorkOrderClass.bypassTriggerMethod == false && caseRec.isConsumerLifestyle__c == false && caseRec.Case_Domain__c == 'B2B Online Shop' && caseRec.IsDentalCase__c == true) {
                attachOHCBusCasList.add(caseRec);                
            }
        }
        if (attachBusCasList.size() > 0) {
            D2B_WebToCaseService.attachBusinessAccountNew(attachBusCasList);           
        }
        if (attachOHCBusCasList.size() > 0) {
            D2B_WebToCaseService.attachOHCBusinessAccount(attachOHCBusCasList);   
        }
    }
    
    public static void populateProdWarehouse(List<Case> newList){
        //R:13 -Code to populate product1 for warehouse
        for (Case cs : newList) {
            if(cs.Product_1_Warehouse__c  == null && cs.Product__c != null)
                cs.Product_1_Warehouse__c  = cs.Product__c ;
            if(cs.AccountId != null || cs.ContactId != null){
                cs.No_Info_Account__c = false;
            }    
        }
    }
    
}