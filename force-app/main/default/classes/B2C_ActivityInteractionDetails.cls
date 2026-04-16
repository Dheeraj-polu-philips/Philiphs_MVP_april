/*===================================================================================
* Class :          	B2C_ActivityInteractionDetails 
* Author :          Srijan Saurya 
* Version :         1.0
* Description :     US1409956 - Conversion and insert/update of fields coming form Genesys in interation details on Task
* Created Date :    17-June-2021
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
public class B2C_ActivityInteractionDetails {
    /*
* Description:Conversion and insert of fields coming form Genesys in interation details on Task
* Parameter: List<Task> coming from Task trigger
* Return: void
* US: #1356088 PIL : CTI : Call Logs Mapping
*/
    public static void insertInterationDetail(List<Task> tskListParam){
        
        List<string> srtList = new List<String>();
        
        //List<Task> taskList = new List<Task>();
        If(tskListParam.size() >0){
            For(Task tsk : tskListParam){
                srtList = new List<String>(); // US 2543078: Technical Debt : Too Many SOQL Queries - B2C TaskTrigger
                //System.debug('Disconnect Time 1-->'+tsk.CTI_Disconnect_Time__c );
                if(tsk.CTI_Start_Time__c != null){
                    String startTime = tsk.CTI_Start_Time__c;
                    
                    srtList.add(startTime.substring(4,7));
                    srtList.add(startTime.substring(8,10));
                    srtList.add(startTime.substring(11,15));
                    srtList.add(startTime.substring(16,24));
                    srtList.add(startTime.substring(28,29));
                    srtList.add(startTime.substring(29,31));
                    srtList.add(startTime.substring(31,33));
                    
                    
                    String monthVal;
                    switch on srtList[0] {
                        when 'Jan' {
                            monthVal = '01';
                        }
                        when 'Feb' {
                            monthVal = '02';
                        }
                        when 'Mar' {
                            monthVal = '03';
                        }
                        when 'Apr' {
                            monthVal = '04';
                        }
                        when 'May' {
                            monthVal = '05';
                        }
                        when 'Jun' {
                            monthVal = '06';
                        }
                        when 'Jul' {
                            monthVal = '07';
                        }
                        when 'Aug' {
                            monthVal = '08';
                        }
                        when 'Sep' {
                            monthVal = '09';
                        }
                        when 'Oct' {
                            monthVal = '10';
                        }
                        when 'Nov' {
                            monthVal = '11';
                        }
                        
                        when else {
                            monthVal = '12';
                        }
                    }
                    
                    
                    String tempsttime = srtList[2] +'-'+ monthVal +'-'+ srtList[1] +' '+ srtList[3];
                    
                    String sgn = srtList[4];
                    Double hh = Double.valueOf(srtList[5]);
                    Double mm = Double.valueOf(srtList[6]);    
                    double d1 = 24;
                    double d2 = 1440;
                    
                    if(sgn == '+'){
                      tsk.Start_Time__c = Datetime.valueOfGMT(tempsttime) - hh/d1 - mm/d2;
                    }else{
                       tsk.Start_Time__c = Datetime.valueOfGMT(tempsttime) + hh/d1 + mm/d2; 
                    }
                    
                }
                
                
            }
        }
    }
    
    /*
* Description:Conversion and update of fields coming form Genesys in interation details on Task
* Parameter: List<Task> coming from Task trigger
* Return: void
* US: #1356088 PIL : CTI : Call Logs Mapping
*/
    public static void updateInterationDetail(List<Task> tskListParam){
        
        List<string> discList = new List<String>();
        List<Task> taskList = new List<Task>();
        if(B2C_CheckRecursive.isActivityFirstTime){
            B2C_CheckRecursive.isActivityFirstTime = False;
            For(Task tsk : tskListParam){
                discList = new List<String>(); // US 2543078: Technical Debt : Too Many SOQL Queries - B2C TaskTrigger
                if(tsk.CTI_Disconnect_Time__c != null){
                    Task tt = new Task();
                    tt.Id = tsk.Id;
                    System.debug('Disconnect Time 2-->'+tsk.CTI_Disconnect_Time__c );
                    String disconnectTime = tsk.CTI_Disconnect_Time__c;
                    discList.add(disconnectTime.substring(4,7));
                    discList.add(disconnectTime.substring(8,10));
                    discList.add(disconnectTime.substring(11,15));
                    discList.add(disconnectTime.substring(16,24));
                    discList.add(disconnectTime.substring(28,29));
                    discList.add(disconnectTime.substring(29,31));
                    discList.add(disconnectTime.substring(31,33));
                    
                    String monthVal1;
                    switch on discList[0] {
                        when 'Jan' {
                            monthVal1 = '01';
                        }
                        when 'Feb' {
                            monthVal1 = '02';
                        }
                        when 'Mar' {
                            monthVal1 = '03';
                        }
                        when 'Apr' {
                            monthVal1 = '04';
                        }
                        when 'May' {
                            monthVal1 = '05';
                        }
                        when 'Jun' {
                            monthVal1 = '06';
                        }
                        when 'Jul' {
                            monthVal1 = '07';
                        }
                        when 'Aug' {
                            monthVal1 = '08';
                        }
                        when 'Sep' {
                            monthVal1 = '09';
                        }
                        when 'Oct' {
                            monthVal1 = '10';
                        }
                        when 'Nov' {
                            monthVal1 = '11';
                        }
                        
                        when else {
                            monthVal1 = '12';
                        }
                    }
                    String tempdttime = discList[2] +'-'+ monthVal1 +'-'+discList[1] +' '+ discList[3];
                   
                    
                    String sgn = discList[4];
                    Double hh = Double.valueOf(discList[5]);
                    Double mm = Double.valueOf(discList[6]);    
                    double d1 = 24;
                    double d2 = 1440;
                    
                    if(sgn == '+'){
                      tt.Disconnect_time__c = Datetime.valueOfGMT(tempdttime) - hh/d1 - mm/d2;
                    }else{
                       tt.Disconnect_time__c = Datetime.valueOfGMT(tempdttime) + hh/d1 + mm/d2; 
                    }
                    
                    taskList.add(tt);
                }
                
            }
            if(taskList != null){
                 update taskList;
            }
           
        }
    }
    
}