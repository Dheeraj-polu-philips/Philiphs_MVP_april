/**  ===================================================================================
* @Class :           WC_APILogging_Utility
* @Author :          Nancy Gopale
* @Version :         1.0
* @description :     This class is used to create API Error Logs.
* @Created Date :    15-Aug-2024
* @Iteration :       1
* @Date Modified             Modified By             Description of the update
________________________________________________________________________________
  15-Aug-2024               LTIMindtree             First version (MVP 1.0)
================================================================================== */

public without sharing class WC_APILogging_Utility {

    /**
      * @description : Method use to create API Error Logs records
      * @param : string reqbody,string resbody, id clid,string cltype,integer statcode, string sertype
      * @return : void
    */
    
    public static void apilog(string reqbody,string resbody, id clid,string cltype,integer statcode, string sertype, string ponum){
        if(sertype=='MSP'){
            WC_API_Logging__c apilog=new WC_API_Logging__c();
            apilog.WC_Response_Body__c=resbody;
            apilog.WC_Request_Body__c=reqbody;
            apilog.Status__c='Fail';
            apilog.WC_Service__c='MSP';
            insert apilog;
        }
        if(sertype=='SO'|| sertype=='SO-RIW'){
            WC_API_Logging__c apilog=new WC_API_Logging__c();
            apilog.WC_Request_Body__c=reqbody;
            apilog.WC_Response_Body__c=resbody;
            apilog.Status__c=statcode==200? 'Success':'Fail';
            if(cltype=='1'){
                apilog.WC_Service__c='SO-Credit';      
            }
            else if(cltype=='E'){
                apilog.WC_Service__c='SO-FOC';   
            }
            else{
                apilog.WC_Service__c='SO-RIW';
            }
            apilog.WC_Claims__c=clid;
            insert apilog;  
        }
        if(sertype=='Shipment'){
            WC_API_Logging__c apilog=new WC_API_Logging__c();
            if(resbody!=''){
                integer maxlen=131072;
                resbody=resbody.length()>maxlen? resbody.substring(0,maxlen):resbody;  
            }
            if(reqbody!=''){  
                apilog.WC_Request_Body__c=reqbody;                      
                apilog.WC_Response_Body__c=resbody;
                apilog.Status__c=statcode==200? 'Success':'Fail';
                apilog.WC_Claims__c=clid;
                apilog.WC_Service__c='Shipment';
            }
            insert apilog; 
        }
        if(sertype=='PO-Create'){
            WC_API_Logging__c apilog=new WC_API_Logging__c();
            apilog.WC_Response_Body__c=resbody;
            apilog.WC_Request_Body__c=reqbody;
            apilog.WC_PO_Number__c=ponum;
            apilog.Status__c=statcode==200? 'Success':'Fail';
            apilog.WC_Service__c='PO-Create';
            insert apilog;
        }
        // Added for the Story 3865746 Starts
        if(sertype=='JanrainForContractNo'){
            WC_API_Logging__c apilog=new WC_API_Logging__c();
            apilog.WC_Response_Body__c=resbody;
            apilog.WC_Request_Body__c=reqbody;
            apilog.Status__c=statcode==200? 'Success':'Fail';
            apilog.WC_Service__c='JanrainForContractNo';
            insert apilog;
        }
        // Added for the Story 3865746 Ends
    }
    
}