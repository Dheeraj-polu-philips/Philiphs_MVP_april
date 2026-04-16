/**
* @ClassName 	: 	B2C_AccountQuickActionController
* @Description 	: 	handle get opt in status action. To get the opt in status from jainrain and send DOI Confirmation Email.
                 
* @Author		:	Pushkar
* @date			:	26/March/2021
**/
public class B2C_AccountQuickActionController {
   
    
    /**
		@Method Name : updateOptInStatus
		@Description : get the opt in status from jainrain and update it on account field:Double_Opt_In_Status_Janrain__c
	**/
    @AuraEnabled
    public static Map<String, String> updateOptInStatus(Id recordIdJS){
        try{
            if(recordIdJS != null){
                Map<String, String> statusAndLastUpdateMap = new Map<String, String>(); 
        		Account currectAccount = [Select Id , PersonEmail  FROM Account WHERE ID=:recordIdJS LIMIT 1];
        		if(currectAccount != null){
            	if(currectAccount.PersonEmail != null){
                	String responseData = B2C_JanRainRestCallOut.getDataFromJanRain(currectAccount.PersonEmail );
                	B2C_SFMC_JanRainResponseParser prs;
                	if(!Test.isRunningTest()){
                    	prs = B2C_SFMC_JanRainResponseParser.parse(responseData);
                	} else if (Test.IsRunningTest()){
                        prs = B2C_SFMC_JanRainResponseParser.parse(
							'{"stat":"ok","result":{"consentRecords":[{"doubleOptInStatus":"CONFIRMED"}],"email":"testEmail@gmail.com","lastUpdated":"2024-10-01T12:00:00Z"}}'
							);
                    }
                	if(prs != null){
                		if(prs.stat == 'error'){
                    		statusAndLastUpdateMap.put('EmailExist','True');
                    		statusAndLastUpdateMap.put('error','Invalid Data.');
                			return statusAndLastUpdateMap;
                		}
	       				list<B2C_SFMC_JanRainResponseParser.ConsentRecords> cRec = prs.result.consentRecords;
	            		string lastUpdated = prs.result.lastUpdated;
            			if(cRec.size() > 0){
                  			currectAccount.Double_Opt_In_Status_Janrain__c = cRec[0].doubleOptInStatus;
            			}
                
            			try{
                			update currectAccount;
                			statusAndLastUpdateMap.put('DoptinStatus', cRec[0].doubleOptInStatus);
                			statusAndLastUpdateMap.put('lastUpdated', lastUpdated);
                    		statusAndLastUpdateMap.put('EmailExist','True');
                			//return cRec[0].doubleOptInStatus;
                			return statusAndLastUpdateMap;
            			}Catch(Exception e){
                			return null;
            			}
                   	}
            		}else{
                        statusAndLastUpdateMap.put('EmailExist','False');
                    	statusAndLastUpdateMap.put('error','Exception');
                    	return statusAndLastUpdateMap;
            		}
        		}
        		return null;
            }
            return null;
        }Catch(Exception ex){
            return null;
        }
        
    }
    
    /**
		@Method Name : sendConfirmationEmailApex
		@Description : get the opt in status and if status if the status is in waiting senf DOI confirmation email to jainrain.
	**/
    @AuraEnabled
    public static Boolean sendConfirmationEmailApex(Id recordIdJS){
        try{
            if(recordIdJS != null){
                Account currectAccount = [Select Id ,FirstName, LastName,Locale__c, PersonOtherCountry, PersonOtherStreet,
                                      PersonOtherCity, PersonOtherState, PersonOtherPostalCode, PersonOtherCountryCode
                                      , Permission_Granted__c, Gender__c, Language__c
                                      , PersonEmail  FROM Account WHERE ID=:recordIdJS LIMIT 1];
        		B2C_SFMC_ConsumerRegistrationCallout response= new B2C_SFMC_ConsumerRegistrationCallout();
                response.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(currectAccount);
            	return true;
            }
            return false;
        }Catch(Exception ex){
            return false;
        }
    }

}