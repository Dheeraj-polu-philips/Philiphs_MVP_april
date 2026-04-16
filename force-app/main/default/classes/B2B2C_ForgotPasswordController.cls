/*User Stories: US253336 & US255293
 * Author: Shwetha
 * Description: Used to as controller for B2B2C_ChangePassword VF page and B2B2C_ForgotPassword Lightning Component
 *Last Modified: 7/5/2017
 */
global class B2B2C_ForgotPasswordController {
    public String newPassword {get; set;}
    public String verifyNewPassword {get; set;}
    public String oldPassword {get; set;}
    public B2B2C_ForgotPasswordController(){}
 @AuraEnabled
    public static String B2B2C_forgotPassword(String username, String checkEmailUrl) {
        try {            
            Set<user> userSet = new set<user>([SELECT id,Username from User where IsActive=:true AND Username=:username]);  
            ApexPages.PageReference checkEmailRef = new PageReference(checkEmailUrl);
            if(!Site.isValidUsername(username) || userset.isEmpty()) {
                return Label.Site.invalid_email;
            }
            else{
                Site.forgotPassword(username);                
            }
            aura.redirect(checkEmailRef);
                return null; 
            
        }
        catch (Exception ex) {
            return ex.getMessage();
        }
    }
     public PageReference changePassword() {        
         return Site.changePassword(newPassword, verifyNewPassword, oldpassword); 
    }   

}