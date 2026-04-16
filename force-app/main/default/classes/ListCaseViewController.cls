public  inherited sharing class ListCaseViewController {
        private ApexPages.StandardSetController standardSetController;
    
    public string caseIdStr{get;set;}
    
    public ListCaseViewController(ApexPages.StandardSetController standardSetController)
    {
        this.standardSetController =  standardSetController;
       caseIdStr='';
    }
 
    public PageReference doSomething()
    {
        // Apex code for handling records from a List View goes here
        List<Case> selectedListViewRecords =
            (List<Case>) standardSetController.getSelected();
            system.debug('@@@selectedListViewRecords ' +selectedListViewRecords);
        Boolean hasMore = standardSetController.getHasNext();
        if(selectedListViewRecords.size()>0){
            system.debug('@@@selectedListViewRecords ' +selectedListViewRecords);
            list<string> caseIds = new list<string>();
            for(Case caseRec : [select id from case WHERE Id IN: selectedListViewRecords]){
                 
                caseIds.add(caseRec.Id);
            }
            
            caseIdStr= caseIds.size()>0 ? String.join(caseIds, ',') : '';
        }
        
        
        
        system.debug('---selectedListViewRecords ---'+selectedListViewRecords.size() );
        return null;
    }
}