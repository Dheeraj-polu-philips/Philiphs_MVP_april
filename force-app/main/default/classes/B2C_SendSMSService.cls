/**
@Classname :       B2C_SendSMSService
@Description :     This class is written to Send SMS.
@Author:           Vishal
@Last Modified:    08/22/2014
**/

public with sharing class B2C_SendSMSService {
    /**
    @Description: This function send Http Request to SMS provider to send SMS
    @Param: Recipient number(String), Message(String)
    @Return: Map of Sting with Sting.
    **/ 
    public static Map<String,String> sendSMS(String recipientNo, string message) {
        string primaryURL = Label.B2C_RedOxygen_primary_URL;
        Map<String,String> result = new Map<String,String>();
        List<B2C_Send_SMS__c> urlParams = [Select Name, Parameter__c, Parameter_Sequence__c from B2C_Send_SMS__c order by Parameter_Sequence__c limit 100];
        HttpRequest req = new HttpRequest();
        Http http = new Http();
        HTTPResponse res;
        string requestURL = primaryURL;
        Integer loopCounter;
        String[] specialCharList;
        
        for(loopCounter = 0; loopCounter < urlParams.size(); loopCounter++) {
            requestURL = requestURL + urlParams[loopCounter].Name + '=' + urlParams[loopCounter].Parameter__c;
            if(loopCounter != (urlParams.size() - 1)) {
                requestURL += '&';
            }
        }
        specialCharList = Label.B2C_Send_SMS_Message_Special_Character.split(',');
        if(recipientNo != null) {
            for(string loopVar : specialCharList) {
                recipientNo = recipientNo.replace(loopVar,'');
            }
            recipientNo = recipientNo.replace(' ','');
        }
        requestURL = requestURL + Label.B2C_Send_SMS_Recipient_Param + (recipientNo!=null?recipientNo:'') + Label.B2C_Send_SMS_Message_Param + EncodingUtil.urlEncode(message, 'UTF-8');
        
        req.setEndpoint(requestURL);
        req.setMethod('GET');
        res = http.send(req);
        if(((string)res.getbody()).contains(Label.B2C_Send_SMS_Message_Success_Body)) {
            result.put('Result', 'Success');
        }
        return result;
    }
}