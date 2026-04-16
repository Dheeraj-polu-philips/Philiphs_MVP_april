/**
 * @Author  : Sameer Rath
 * @Description : Utility class to run Enterprise Territory Management Assignment rules for 200 accountID in single transaction
 * @Date : 03/04/2020
 * 
   Updated By: Sameer Rath
   Description: Added invocable methods to handle DMLS for user territory assignment flow.
   Date : 08/10/2020  
 */
public without sharing class BP_RunTerritoryAssignmentRules implements Queueable, Database.AllowsCallouts  {
    public Set<String> accntIds = null;      
    public list<sObject> updateInfo;
    public string lId = '';
    public string inputInfo = '';
    String accountTag = '<urn:sObjects> '+
                            '<urn1:type>Account</urn1:type>  '+
                    '<urn1:Id>{ACCID}</urn1:Id>   '+
                        '</urn:sObjects> ' ;    
    String requestTemplate = '<soapenv:Envelope '+
                'xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/"'+
                ' xmlns:urn="urn:partner.soap.sforce.com"'+
                ' xmlns:urn1="urn:sobject.partner.soap.sforce.com">'+
                                '<soapenv:Header> '+
                                  '<urn:AssignmentRuleHeader> '+ 
                                     '<urn:useDefaultRule>true</urn:useDefaultRule> '+
                                     '<urn:assignmentRuleId></urn:assignmentRuleId> '+
                                  '</urn:AssignmentRuleHeader>  '+
                                  '<urn:SessionHeader> '+
                        '<urn:sessionId>{SESSID}</urn:sessionId> '+
                                  '</urn:SessionHeader> '+
                               '</soapenv:Header> '+
                               '<soapenv:Body> '+
                      '<urn:update> '+
                       ' {ACCLISTS}'+ 
                                  '</urn:update> '+
                               '</soapenv:Body> '+
                            '</soapenv:Envelope>';
    
    public BP_RunTerritoryAssignmentRules(){
        updateInfo = new list<sObject>();
    }
    
    //Description: Run the territory assignment for the related account data 
    public void execute(QueueableContext context) {
        string sessionId = userInfo.getSessionId();
        List<String> lstAccString = new List<String>();
        try{
            if(accntIds != null){
                for(String accId:accntIds){
                    lstAccString.add(accountTag.replace('{ACCID}', accId)); 
                }
                requestTemplate = requestTemplate.replace('{ACCLISTS}', String.join(lstAccString, ' ')) ;
                requestTemplate = requestTemplate.replace('{SESSID}', sessionId) ;        
                HttpRequest request = new HttpRequest();
                request.setEndpoint(System.URL.getOrgDomainUrl().toExternalForm()+
                        '/services/Soap/u/41.0/'+UserInfo.getOrganizationId());
                request.setMethod('POST');
                request.setHeader('Content-Type', 'text/xml;charset=UTF-8');
                request.setHeader('SOAPAction', '""');
                request.setBody(requestTemplate);
                String bodyDocument = String.valueOf(new Http().send(request).getBodyDocument());
                system.debug('bodyDocument--->'+bodyDocument);
                Database.executeBatch(new BP_UpdateOpportunityTerritoryBatch(accntIds,true,'ALL'), 100); 
            }
            else if(updateInfo.size() > 0){
                update updateInfo;
            }
        }
        catch(exception ex){
            system.debug(ex.getMessage()+' :'+ex.getLineNumber());    
        }
    }
    
    // Description: Split all the account IDs to chunk of 200 batch.
    public static void assignTerritoriesToAccount(list<id> allAccIds){
        if(allAccIds.size() <= 200){            
            sendForAssignTerritory(allAccIds);          
        }
        else{
            list<string> tempIds = new list<string>();
            for(integer i=allAccIds.size()-1;i>=0;i--){
                tempIds.add(allAccIds[i]);
                if(tempIds.size() == 200 && i != 0){
                    sendForAssignTerritory(tempIds);    
                    tempIds = new list<string>();
                }
                else if(i == 0 && tempIds.size()>0){
                    sendForAssignTerritory(tempIds);    
                }
            }   
        }
    }
    
    //Description: Run an asyn job to hit the soap callout to run assignmenr for accounts
    private static void sendForAssignTerritory(list<string> accountIDs){
        set<string> accTempIds = new set<string>();
        accTempIds.addAll(accountIDs);
        BP_RunTerritoryAssignmentRules job = new BP_RunTerritoryAssignmentRules() ;
        job.accntIds = accTempIds; 
        System.enqueueJob(job);
    }
    
    @InvocableMethod(label='DML SObject' description='Insert/update/delete record based on operation')
    public static list<boolean> getAccountNames(List<BP_FlowInputs> inputList) {
        string dmlOP = inputList[0].opeartion;
        
        try{
               switch on dmlOP{
                when 'Insert'{
                    system.debug('role: '+inputList[0].role);
                    UserTerritory2Association input = new UserTerritory2Association(RoleInTerritory2 = (string)inputList[0].role,
                                                        Territory2Id = inputList[0].territory, UserId = inputList[0].userId);
                    system.debug('input: '+input);
                    insert input;   
                }
                when 'Update'{
                     UserTerritory2Association input = new UserTerritory2Association(RoleInTerritory2 = inputList[0].role,
                                                        id = inputList[0].inputObj.Id);
                    update input;   
                }
                when 'Delete'{
                    delete inputList[0].inputObj;
                }
                when else{system.debug('continue');}
            }
            return new list<boolean>{true};
        }   
        catch(exception ex){
            system.debug(ex.getMessage()+' :'+ex.getLineNumber()); 
            return new list<boolean>{false};
        }
    }
}