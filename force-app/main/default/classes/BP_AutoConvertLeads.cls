/*******************************************************************************
* @Project: Oral Health care
* @Description  : This class will mark the lead converted and tag to account.
***************************************************************************************/
public without sharing class BP_AutoConvertLeads {
    
    @InvocableMethod
    public static void assignLeads(List<Id> leadIds){
        
        Lead leadRec =[SELECT Id,BP_Account__c FROM Lead WHERE Id IN:leadIds LIMIT 1];
        LeadStatus cLeadStatus=[SELECT Id,MasterLabel FROM LeadStatus WHERE MasterLabel = 'Converted' LIMIT 1];
        
        system.debug('leadRec>>'+leadRec);
        List<Database.LeadConvert> massLeadConvert=new List<Database.LeadConvert>();
        
        Database.LeadConvert leadConvert=new Database.LeadConvert();
        
        leadConvert.setLeadId(leadRec.Id);
        
        leadConvert.setConvertedStatus(cLeadStatus.MasterLabel);
        
        leadConvert.setDoNotCreateOpportunity(true);
        leadConvert.setAccountId(leadRec.BP_Account__c);
        
        massLeadConvert.add(leadConvert);
        
        
        if(!massLeadConvert.isEmpty()){
            try {
                List<Database.LeadConvertResult> lcr=Database.convertLead(massLeadConvert);
                system.debug('lcr:: '+lcr);
                
            }
            catch(Exception ex){
                system.debug('lead conversion exception:: '+ex);
                //Added this to create the OHC erro log for any exception US 3427142
             	string errMsg = 'Line no: '+ex.getLineNumber()+'Bp_AutoConvertLeads Exception: '+' ' +ex.getMessage();
              	 BP_OrderitemTriggerHelper.captureErrorLog('Bp_AutoConvertLeads',errMsg,'Bp_AutoConvertLeads Exception');
                
            }
            
        }
        
    }
    
}