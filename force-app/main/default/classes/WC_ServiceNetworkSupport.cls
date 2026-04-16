/*===================================================================================
* Class :           WC_ServiceNetworkSupport 
* Author :          Sanjay jangid
* Version :         1.0
* Description :     This class used in P4S Encoding.
* Created Date :    20-December-2024
* Iteration :       
* Date Modified             Modified By             Description of the update
==================================================================================*/

public without sharing class WC_ServiceNetworkSupport {
	 // Method returning MD5 hash Key 
    @AuraEnabled 
    public static string getMD5Hash(){
        string currentDate = String.valueOf(Date.today()).removeEnd(' 00:00:00').replaceAll('-','');
        String myString = 'www.atyourservice.philips.com+This_Phrase_IS=At_Your_Service_Cookie_to_make_it_more_ensure+philips@networkn_ays'+currentDate;
        Blob myBlob = Blob.valueOf(myString);
        Blob md5hash = Crypto.generateDigest('MD5', myBlob);
        return EncodingUtil.convertToHex(md5hash);
    }
    @AuraEnabled
    public static boolean getProfileName(){
        boolean showTechProfile = true;
        List<User> lstUser = [Select Id,Profile.Name from User Where Id =: UserInfo.getUserId()];
        if(lstUser[0].Profile.Name == 'WC TechnicianDirectWorkshop'){
        	showTechProfile = false;    
        }
        return showTechProfile; 
    }
}