public class B2C_PTP_ResponseWrapper{
       
       public String code;
       public String error_description;
       public String error;
       public String stat; 
       public CaptureUser CaptureUser;   
       public invalid_fields invalid_fields;    
       
       public class CaptureUser{
           public String uuid;
       }   
       
       public class invalid_fields{
           public String[] traditionalRegistration_emailAddressBlank;
       }       
       
       public B2C_PTP_ResponseWrapper(String strCode,String strError_description, String StrError,
                                       String StrStat){
           this.code = strCode;
           this.error_description = strError_description;
           this.error = StrError;
       }
          
   }