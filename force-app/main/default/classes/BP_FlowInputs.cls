/*****************************************************************************************************************************
* @Project: Oral Health care
* @Description  : This class used for flow inputs. 
* @Class : BP_FlowInputs
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    						01-Jul-2024		 Initial

*****************************************************************************************************************************/
public without sharing class BP_FlowInputs{
    @AuraEnabled @InvocableVariable
    public UserTerritory2Association inputObj; // Input Record 
    
    @AuraEnabled @InvocableVariable
    public String opeartion; // Mention DML Operation (Insert, Update or Delete)
    
    @AuraEnabled @InvocableVariable
    public String role;
    
    @AuraEnabled @InvocableVariable
    public String territory;
    
    @AuraEnabled @InvocableVariable
    public String userId;
    
    @AuraEnabled @InvocableVariable
    public String newUserId;
    
    public BP_FlowInputs(){
        
    }
}