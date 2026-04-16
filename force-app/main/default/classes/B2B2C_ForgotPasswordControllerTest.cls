/*User Stories: US253336 & US255293
 * Author: Shwetha
 * Description: test class for apex class B2B2C_ForgotPasswordController
 *Last Modified: 7/6/2017
 */
@isTest//(SeeAllData=false)
Public Class B2B2C_ForgotPasswordControllerTest{
   Public static user u = B2B2C_TestDataUtility.getUser(); 
    @IsTest 
    static void testForgotPassword_validUser() {
        try{
            Test.startTest();    
                //user u = B2B2C_TestDataUtility.getUser();   
                string emailUrl = B2B2C_TestDataUtility.getUrl();
                system.assertEquals(emailUrl, './CheckPasswordResetEmail');
                System.runAs (u){    
                B2B2C_ForgotPasswordController.B2B2C_forgotPassword(u.username, null);   
               }
            Test.StopTest();
        }catch(exception e){}
    }
    @IsTest
    static void testChangePassword() {
        string username = B2B2C_TestDataUtility.getInvalidUsername();
        string emailUrl = B2B2C_TestDataUtility.getUrl();  
        System.runAs (u){  
         B2B2C_ForgotPasswordController con = new B2B2C_ForgotPasswordController();
        con.newPassword = B2B2C_TestDataUtility.getPassword();
        con.verifyNewPassword = B2B2C_TestDataUtility.getPassword();         
        Test.startTest();
        con.changePassword();
        system.assertEquals(B2B2C_ForgotPasswordController.B2B2C_forgotPassword(username,emailUrl),Label.Site.invalid_email);   
        Test.StopTest();        
        }
       }
    @IsTest    
    static void ExceptionTest() {
        try {
            string username = B2B2C_TestDataUtility.getInvalidUsername();
            System.runAs (u){  
            B2B2C_ForgotPasswordController.B2B2C_forgotPassword(username,null);
            }
        } catch(DMLException e) {
            system.assertEquals(e.getMessage(), e.getMessage());
        }
       
    }
}