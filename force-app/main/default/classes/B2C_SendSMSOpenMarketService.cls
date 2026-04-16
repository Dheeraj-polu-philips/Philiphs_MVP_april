/**
@Classname     :   B2C_SendSMSOpenMarketService
@Description   :   This class is written to Send SMS through Open Market service provider.
@Author        :   Shirin Chhabriya       
@Created       :    07/31/2015
@Updated       : July 10th 2016 to use new api version of OpenMarket V4 global SMS api
@Author        : Sunitha Naik T
**/


public with sharing class B2C_SendSMSOpenMarketService{

  /**
    @Description: This function send Http Request to SMS provider i.e. Open Market to send SMS
    @Param: Recipient number(String), Message(String)
    @Return: Map of Sting with Sting.
    **/ 

 public  static Map<String,String>  sendSMSOpenMarket(String recipientNo, string message){
 
     String endPoint =   Label.B2C_OpenMarketEndpoint;
     String resConfirm = Label.B2C_ResponseConfirmation;
     
     // Api Version 4 does not support prefixed + in the recipenumber hence removing the + before sending the sms 
     
     String recNo ;
     
     if(recipientNo.startsWith('+'))
     {
     recNo = recipientNo.substring(1);
     }
     else{
     recNo = recipientNo;
     }
     
    //Variables
        HttpRequest req = new HttpRequest();
        HTTPResponse res = new HTTPResponse();
        Map<String,String> result = new Map<String,String>();
        String xmlRequest='';
        String xmlResponse='';
        String myBase64Creden = 'Basic '+EncodingUtil.base64Encode(Blob.valueof(Label.B2C_OpenMarket_Authentication));

        Http http = new Http();
       
             //Prepare http req
            
             req.setEndpoint(endPoint); 
             req.setHeader('Content-Type', 'application/xml; charset=utf-8');
            //req.setHeader('Authorization','Basic MDAwLTAwMC0xMTItMTgwOTI6T3Blbk1hcmtldDgq');
             req.setHeader('Authorization',myBase64Creden);
             
             
             req.setMethod('POST');
         
   //Request for Open Market service provider                                          
 
  //xmlRequest =  Label.B2C_XMLRequest_Protocol+Label.B2C_OpenMarketAccountID+Label.B2C_XMLPassword+Label.B2C_OpenMarketAccountPassword+Label.B2C_XMLSource_Destination+(recipientNo!=null?recipientNo:'')+Label.B2C_XMLRequest_Message+message+Label.B2C_XMLRequest_MessageClosure;       
  
  xmlRequest =  Label.B2C_XMLRequest_Protocol+(recNo!=null?recNo:'')+Label.B2C_XMLRequest_Message+message+Label.B2C_XMLRequest_MessageClosure;       
        
         
        req.setBody(xmlRequest);
        res = http.send(req); 
  
   
    /*** for global api V4  the response header has Accepted as the Status and
    *** StatusCode=202 for success message hence ResConfirm is changed 
       accordingly by Sunitha 2016 July 10th 
    **/
    
       if(((string)res.getStatus()).contains(resConfirm)) {
            result.put('Result', 'Success');
        }
         
        return result;     
    }
  
}