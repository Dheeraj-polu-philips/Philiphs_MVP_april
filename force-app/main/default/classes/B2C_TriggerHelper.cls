public class B2C_TriggerHelper{
    private static Boolean CaseFieldUpdates = false;
    public static boolean isCaseFieldUpdatesExecuted(){
        return CaseFieldUpdates;
    }
    public static void CaseFieldUpdatesExecuted(){
        CaseFieldUpdates = True;
    } 

    private static Boolean TaskFieldUpdates = false;
    public static boolean isTaskFieldUpdatesExecuted(){
        return TaskFieldUpdates;
    }
    public static void TaskFieldUpdatesExecuted(){
        TaskFieldUpdates = True;
    }  
    private static Boolean ServiceContractInserts = false;
    public static Boolean isServiceContractInsertExecuted(){
        return ServiceContractInserts;
    }
    
    public static void ServiceContractInsertExecuted(){
        ServiceContractInserts = True;
    }  
}