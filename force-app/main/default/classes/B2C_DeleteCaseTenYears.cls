global class B2C_DeleteCaseTenYears implements Database.Batchable<sObject>,Database.stateful{

    	 global Database.QueryLocator start(Database.BatchableContext bc){
       
       Integer years = Integer.valueOf(Label.YearsCaseDeletion) ;
       String query = 'SELECT Id from case where ClosedDate < LAST_N_DAYS:'+years;
      
       return Database.getQueryLocator(query);
   }

   global void execute(Database.BatchableContext bc, List<Case> scope){
            // Commented lines of code were removed  

         }

   global void finish(Database.BatchableContext bc){
              // Commented lines of code were removed  

        }
}