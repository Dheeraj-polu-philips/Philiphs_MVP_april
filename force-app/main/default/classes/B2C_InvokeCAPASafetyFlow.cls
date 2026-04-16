/************************************************************************************************
Name: B2C_InvokeCAPASafetyFlow
Copyright © Philips
=================================================================================================
Purpose: To execute enhanced subflows for auto reminder messages.
=================================================================================================

Test Class:B2C_InvokeCAPASafetyFlowTest
History 
VERSION     AUTHOR                   ModifiedDATE    DETAIL					
1.0		   Nithin Vemula	 		 31/Aug/2025	 Initial Creation US-3887720 

************************************************************************************************/
public class B2C_InvokeCAPASafetyFlow {
	//Invocable variable
    public class Flowinput{
        @InvocableVariable(label='Case Id')
        public Id CaseId;
    }
    @InvocableMethod(label='Invoke CAPA Safety Cases Email Handler')
    public static void invokeSafetyEmailSubflow(List<Flowinput>params){
        try{
            Map<String,Object> flowInputs=new Map<String,Object>();
            for(Flowinput pa:params){
                flowInputs.put('recordId',pa.CaseId);                
            }
            
            Flow.Interview enhancedSubFlow= Flow.Interview.createInterview('CAPA_Safety_Cases_Email_Handler',flowInputs);
            enhancedSubFlow.start();
            
        }
        catch(Exception e){
            System.debug('Error executing subflow:' +e.getMessage());
        }
    }
}