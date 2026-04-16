global class B2C_SymptomCode_Subject_Batch implements Database.Batchable<sObject> {

    global Database.QueryLocator start(Database.BatchableContext Bc)
    {
        String query = 'select id,Product__r.name,subject from case where Symptom_code_required__c =true and status!='+'\''+'Closed'+'\''+ ' and (Subject=null or Subject ='+'\''+'\''+') and Product__c !=null';
        system.debug(query+' :-Query executed ');
    
        return Database.getQueryLocator(query);

    }
    global void execute(Database.BatchableContext Bc,List<Case> caseList)
    {
        system.debug(caseList +':-List inside execute method');
        
        List<Case> updateCase = new List<Case>();
        
       for(Case c : caseList)
       {
           if(c.Subject==null || c.subject=='')
           {
               c.subject=c.Product__r.name;
               updateCase.add(c);
           }
       }
        update updateCase;
    }
    global void finish(Database.BatchableContext Bc)
    {
        
    }
}