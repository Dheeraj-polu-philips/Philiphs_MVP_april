/*===================================================================================
* Class :           WC_OTPGenerator
* Author :          Vaibhav Khodankar
* Version :         1.0
* Description :     User Story 3512307: Two-Factor Authentication while logging in
* Created Date :    28-Jan-2025
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/

/* This class used as utility to generate the OTP for two factor authentication login */
public class WC_OTPGenerator
{    
    @InvocableMethod(label = 'generateRandomOTPCode')
    public static List<OTPResult> generate()
    {   
        List<OTPResult> result = new List<OTPResult>();  
        Integer rand = Math.round(Math.random()*100000);  
        OTPResult objRes = new OTPResult();
        objRes.OTPCode = string.valueOf(rand);
        result.add(objRes);
        return result;
    }
    
    public class OTPResult {
        @InvocableVariable(label='OTP Code')
        public String OTPCode;
    }
}