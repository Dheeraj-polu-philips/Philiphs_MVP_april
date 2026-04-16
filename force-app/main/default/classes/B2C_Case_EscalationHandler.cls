public class B2C_Case_EscalationHandler {
    
    public static void checkCaseDetails(List<Case_Escalation__c> caseescList)
    {
        
        Set<id> caseID = new Set<id>();
        for(Case_Escalation__c c : caseescList)
        {
            caseID.add(c.Service_Request_Number__c);
        }
        List<Case_Escalation__c> caseList = [Select id,Service_Request_Number__c from Case_Escalation__c where Service_Request_Number__c in :caseID ]; 
         Map<id,set<Case_Escalation__c>> caseMap = new Map<id,set<Case_Escalation__c>>();
        
        for(Case_Escalation__c c : caseList)
        {    
            if(caseMap.keyset().contains(c.Service_Request_Number__c))
            {
                Set<Case_Escalation__c> ids = new set<Case_Escalation__c>();
                ids = caseMap.get(c.Service_Request_Number__c);
                ids.add(c);
                caseMap.put(c.Service_Request_Number__c,ids);
                System.debug('casemap if +'+caseMap);
            }
            else{
                Set<Case_Escalation__c> ids = new set<Case_Escalation__c>();
                ids.add(c);
                caseMap.put(c.Service_Request_Number__c,ids);
                System.debug('casemap else +'+caseMap);
            }
        }
        system.debug('casemap-->'+caseMap);
        System.debug('CaseList'+caseescList);
        for(Case_Escalation__c c : caseescList)
        {   
            if(c.Case_Status__c=='Closed')
            {
               c.addError('Cannot Create Escalation on a Closed Case'); 
            }
            System.debug('Case Workshop==>'+c.Service_Request_Number__r.Workshop__c);
            set<Case_Escalation__c> totID = caseMap.get(c.Service_Request_Number__c);
            //System.debug('totID'+totID.size());
            if(totID!=null)
            {
                c.addError('Cannot create more than one Escalation on a single Case');
            }
        }
       
    }
    
   public static void updateCaseEsc(List<Case_Escalation__c> caseescList)
   {
       Set<id> idset = new set<id>();
       for(Case_Escalation__c c:caseescList)
       {
           idset.add(c.Service_Request_Number__c);   
       }
       List<case> caseList = [select id,Workshop__r.name from case where id in:idset ];
       Map<id,String> mapName = new Map<id,string>();
       for(case c : caseList)
       {
           if(c.Workshop__c!=null || c.Workshop__c!='')
           {
               mapName.put(c.id,c.Workshop__r.Name);
           }
           
       }
       
       for(Case_Escalation__c c:caseescList)
       {
           
           System.debug('ASC Name'+c.ASC_Name__c);
           String workshopName;
           if(mapname.size()>0)
           {
               workshopName = mapname.get(c.Service_Request_Number__c);
           }
           
           if(workshopName!=null)
           {
               System.debug('asc workshop'+workshopName);
                B2C_ASC_List__c ascrec = B2C_ASC_List__c.getInstance(workshopName);
               c.ASC_Branch__c = ascrec.Branch__c;
               c.ASC_Region__c = ascrec.Region__c;
               
               System.debug('ASC Branch'+c.ASC_Branch__c);System.debug('ASC Region'+c.ASC_Region__c);
               
           }
          
       }
   }

}