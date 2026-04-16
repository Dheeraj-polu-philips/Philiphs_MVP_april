/**
* @description  : This Class is responsible to create the URL for BacktoApp button for UDI version 2 
*                
* @return       : Returns the URL which will redirect the user back to PTP home page .
* @Created date : Created on 01-March-2021, #US1055078.
*/


/*This method returns the URL for BacktoApp functionality */
	public with sharing class B2C_PTP_UDI_BacktoAppController {
    @AuraEnabled
    public static string getredirectURL() {
        
        //  String locale; "TBD"
        
        List<B2C_PTP_CustomAuthProvider__mdt> redirectUrl = [Select auth_url__c, client_id__c,scope__c,claims__c,uilocale__c from B2C_PTP_CustomAuthProvider__mdt LIMIT 1];
        system.debug('redirectUrl:' +redirectUrl); 
        
        
        String authurl = redirectUrl[0].auth_url__c;
        string key = redirectUrl[0].client_id__c;
        string scope = redirectUrl[0].scope__c;
        string claims = redirectUrl[0].claims__c;
        string uilocale = redirectUrl[0].uilocale__c;
        string udiURL = label.B2C_PTP_UDI_BacktoAppUrl;
        string state = generateState();
        system.debug('ststststsate:::' +state);
        
        //Added prompt = none for session check
        string url = authurl + '?client_id='+ key + '&scope='+ scope + '&response_type=code&prompt=none&redirect_uri=' + udiURL + '&state=' + state + '&ui_locales='+ uilocale +'&claims='+ claims;
        system.debug('woohoo:' +url);
        return url; 
    }
    
    
    /*This method returns a random string and assigns it to the state variable for the getredirectURL() method */
    public static string generateState()
    {
        final String chars = '1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
        String state = '';
        while (state.length() < 20) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            state += chars.substring(idx, idx+1);
        }
        return state;
    }
    
    
}