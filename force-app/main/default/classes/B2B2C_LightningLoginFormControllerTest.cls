@IsTest(SeeAllData = false)
public with sharing class B2B2C_LightningLoginFormControllerTest {
 
 @IsTest
    public static void runTestMethod(){
   user usr = B2B2C_TestDataUtility.createPortalUser1();
   insert usr;
        System.assertEquals(usr.Alias, 'test123','The user name is incorrect');
   System.runAs (usr){
     testLoginWithInvalidCredentials();
     LightningLoginFormControllerInstantiation();
     testIsUsernamePasswordEnabled();
     testIsSelfRegistrationEnabled();
     testGetSelfRegistrationURL();
     testAuthConfig();
     //testAuthForgotPassword();   
   }  
 }
 @IsTest
 static void testLoginWithInvalidCredentials() {
  System.assertEquals(null, B2B2C_LightningLoginFormController.login('testUser', 'fakepwd', null));
 }

 @IsTest
 static void LightningLoginFormControllerInstantiation() {
  B2B2C_LightningLoginFormController controller = new B2B2C_LightningLoginFormController();
  System.assertNotEquals(controller, null);
 }

 @IsTest
 static void testIsUsernamePasswordEnabled() {
  //System.assertEquals(true, B2B2C_LightningLoginFormController.getIsUsernamePasswordEnabled());
  Boolean enableFlg = B2B2C_LightningLoginFormController.getIsUsernamePasswordEnabled();
 }

 @IsTest
 static void testIsSelfRegistrationEnabled() {
  System.assertEquals(false, B2B2C_LightningLoginFormController.getIsSelfRegistrationEnabled());
 }

 @IsTest
 static void testGetSelfRegistrationURL() {
  System.assertEquals(null, B2B2C_LightningLoginFormController.getSelfRegistrationUrl());
 }

 @IsTest
 static void testAuthConfig() {
  Auth.AuthConfiguration authConfig = B2B2C_LightningLoginFormController.getAuthConfig();
  System.assertNotEquals(null, authConfig);
 }
  /*  @IsTest
 static void testAuthForgotPassword() {
  string pass= B2B2C_LightningLoginFormController.getForgotPasswordUrl();
  System.assertEquals(pass, pass); 
 }*/
}