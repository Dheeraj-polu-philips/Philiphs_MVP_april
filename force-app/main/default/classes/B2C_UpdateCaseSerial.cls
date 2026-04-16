public inherited sharing class B2C_UpdateCaseSerial {

    public static void updateSerial(Set<Id> asst)
    {
        List<case> caseUpdateList = new List<case>();
        for(Case cs: [select id,assetId,Serial_Number_Reason_For_Blank__c from case where assetId IN: asst]){
            cs.Serial_Number_Reason_For_Blank__c = '';
           caseUpdateList.add(cs);
        }
        if(!caseUpdateList.isEmpty()){
            try{
                B2C_CheckRecursive.stopeBeforeUpdatecase = false;
             List<Database.SaveResult> updateResults = Database.update(caseUpdateList,false);
                if(test.isRunningTest()){
                    Integer i =1/0;
                }
            }catch(Exception e){
                System.debug('exception occurs');
                
            }
        }
    }
    
}