/**
@Classname :       B2C_SendSMSController
@Description :     This class is written to Send SMS.
@Author:           Yogesh Assudani
@LastModifiedBy :  Shirin Chhabriya
@Last Modified:    05/08/2015
**/

global with sharing class B2C_SendSMSController implements Process.Plugin{
     
    /**
    @Description: Queries the  PersonAccount Recordtype on the account Object
    @Param: Process.PluginRequest
    @Return: Process.PluginResult
    **/
    global Process.PluginResult invoke(Process.PluginRequest request) {    
		
       
        
        // Get all the inputs from the Flow
        String accountPhoneNumber = (String) request.inputParameters.get('AccountPhoneNumber');
        String message = (String) request.inputParameters.get('Message');
        Id caseId = (Id) request.inputParameters.get('CaseId');//  US 2353803
       
        
        Map<String,Object> result = new Map<String,Object>();
    
        //sayali START : US 2353803
      	Case  cs = [Select id,Country__c,Account.BillingCountryCode from Case where id =: caseId];
        
        if(cs.Country__c!= null && cs.Country__c == 'RU'){
        String reslt = B2C_sendSMSForRussiaController.sendSMSGateway(accountPhoneNumber,message);
           result.put('Result', reslt);
           
        }//US 2353803 : END
        else {   
            String encodedAmpMessage = message.replace('&','&amp;').replace('<', '&lt;').replace('>', '&gt;');
            System.debug('@@Encoded message' +encodedAmpMessage);
            
            result = B2C_SendSMSOpenMarketService.sendSMSOpenMarket(AccountPhoneNumber, encodedAmpMessage);
          //	 return new Process.PluginResult(result); 
            
        }
         return new Process.PluginResult(result);
         
      
        //Method call to send SMS
        
        //result = B2C_SendSMSService.sendSMS(AccountPhoneNumber, message);
        //Open market SMS service changes to call class 
        
      // Code added by Bindesh on 03-Jan 2017 for #CHG0030696
      

    }

    /**
    @Description: This is the method the Cloud Flow Designer calls to show the Apex Plug-ins to the flow author
    The implementation of this method drives how author of the flow interacts in the the Cloud Flow Designer
    @Param: Process.PluginRequest
    @Return: Process.PluginResult
    **/ 
    global Process.PluginDescribeResult describe() {
    
    Process.PluginDescribeResult result = new Process.PluginDescribeResult();
        //Shows the description visible in the Palette tab of the Cloud Flow Designer.
        result.description = 'The Send SMS Flow Plug-in sends the SMS using Open Market as a service provider.';
        
        //Setting the 'tag' give the Apex Plug-in as its own section on the Cloud Flow Designer Palette tab.
        // Use this attribute to group related Apex Plug-ins together in the Cloud Flow Designer.
        result.tag = 'Send SMS';
        
        //All the Inputs needed, their data type and the requiredness
        result.inputParameters = new List<Process.PluginDescribeResult.InputParameter>{
            new Process.PluginDescribeResult.InputParameter('AccountPhoneNumber', 
                Process.PluginDescribeResult.ParameterType.STRING, true),
            new Process.PluginDescribeResult.InputParameter('Message', 
                Process.PluginDescribeResult.ParameterType.STRING, true),
            new Process.PluginDescribeResult.InputParameter('CaseId', 
                Process.PluginDescribeResult.ParameterType.STRING, true)
                };
        //All the Outputs and their data type
        result.outputParameters = new List<Process.PluginDescribeResult.OutputParameter>{
            new Process.PluginDescribeResult.OutputParameter('Result', 
                Process.PluginDescribeResult.ParameterType.STRING)                
                };
        return result;
    }
}