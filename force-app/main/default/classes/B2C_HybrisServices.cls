/**
@Classname :       B2C_HybrisServices
@Description :     This class is written to make callouts to Hybris and receive different responses based on endpoint.
@Author:           Anjali Shukla
@Last Modified:    14/09/2017
**/
public class B2C_HybrisServices{
    
     /**
    @Description: Method to autheticate with Hybris and get access token
    @Param :  -
    @return : String access token
    @Author : Anjali Shukla
    **/
    public B2C_HybrisServices(){
    }
    public static String authenticate(){
        HttpRequest req = new HttpRequest();
        //Added Code by Nithin Vemula to fix the Hybris authentication issue(US-4201674) 
		String baseUrl = 'https://' + Label.B2C_Hybris_HostPort + '/' + Label.B2C_Hybris_AuthWebroot + '/oauth/token';
        req.setEndpoint(baseUrl);
        req.setMethod('POST');
        req.setTimeout(120000);
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        List<String> pairs = new List<String>();
        pairs.add('grant_type=' + EncodingUtil.urlEncode('client_credentials' , 'UTF-8'));
        pairs.add('client_id=' + EncodingUtil.urlEncode(Label.B2C_Hybris_ClientId, 'UTF-8'));
        pairs.add('client_secret=' + EncodingUtil.urlEncode(Label.B2C_Hybris_ClientSecret, 'UTF-8'));
		req.setBody(String.join(pairs, '&'));
        //End of changes by Nithin Vemula
        
        Http http = new Http();
      //  req.setClientCertificateName('HybrisUATCertificateSelfSigned');
        try{
            HTTPResponse res = http.send(req);
            B2C_HybrisOAuthResponse  authResp = B2C_HybrisOAuthResponse.parse(res.getBody());
            String accessToken= authResp.access_token ;
            return accessToken;
        }
         catch(Exception e){
            Error_Log__c errLog = new Error_Log__c();
            //errLog.OwnerId = ownerId;
            //errLog.Internal_ID__c =  recordId;//internalId;
            errLog.Error_Description__c = 'Hybris Connectivity Issue';
            errLog.Error_Status__c =  'New';
            errLog.Message_Body__c =  e.getMessage();
            errLog.Direction__c = 'Outbound';
            errLog.External_System__c = 'Hybris';
            //String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + recordId;
            //errLog.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
             try{
            insert errLog;
            }
           Catch(DmlException ex){
               System.debug('An error occurs :- '+ ex.getMessage());
           }
            
            return null;
         }
    }
    
     /**
    @Description: Method to receive order overview from Hybris
    @Param :  String access, String emailEntered
    @return : B2C_HybrisOrderOverviewResponseHandler
    @Author : Anjali Shukla
    **/
     public B2C_HybrisOrderOverviewResponseHandler.B2C_HybrisOrderOverviewResponse getOrders(String access, String emailEntered){
              
       // emailEntered = 'roel.verheijen@philips.com';
        HttpRequest req = new HttpRequest();
        String endpointURL = 'https://'+Label.B2C_Hybris_HostPort+'/'+Label.B2C_Hybris_Webroot+'/v2/all/allusers/'+emailEntered+'/allorders?lang=en_US&pageSize='+Label.B2C_HybrisOverviewPageSize+'&currentPage=0&sort=byPlaced';
        req.setHeader('Authorization', 'Bearer ' + access);
        req.setEndpoint(endpointURL);
        req.setMethod('GET');
        req.setTimeout(120000);
        Http http = new Http();
        
        try{
        HTTPResponse res = http.send(req);
        
        B2C_HybrisOrderOverviewResponseHandler.B2C_HybrisOrderOverviewResponse  orderResp = B2C_HybrisOrderOverviewResponseHandler.parse(res.getBody());
         return orderResp;
       }catch(Exception e){
           
            Error_Log__c errLog = new Error_Log__c();
            //errLog.OwnerId = ownerId;
            //errLog.Internal_ID__c =  recordId;//internalId;
            errLog.Error_Description__c = 'Hybris Connectivity Issue';
            errLog.Error_Status__c =  'New';
            errLog.Message_Body__c =  e.getMessage();
            errLog.Direction__c = 'Outbound';
            errLog.External_System__c = 'Hybris';
            //String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + recordId;
            //errLog.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
             try{
            insert errLog;
            }
           Catch(DmlException ex){
               System.debug('An error occurs :- '+ ex.getMessage()); 
           }
            return null;
       }
        }
    
     /**
    @Description: Method to receive order details from Hybris
    @Param :  String access, String OrderNo
    @return : B2C_HybrisOrderDetailsRes
    @Author : Anjali Shukla
    **/
    public B2C_HybrisOrderDetailsRes.B2C_HybrisOrderDetails getOrderDetails(String access, String OrderNo){
        
      //    OrderNo = '14000004936';
        HttpRequest req = new HttpRequest();
        String endpointURL = 'https://'+Label.B2C_Hybris_HostPort+'/'+Label.B2C_Hybris_Webroot+'/v2/all/allorders/'+OrderNo;
        req.setHeader('Authorization', 'Bearer ' + access);
        req.setEndpoint(endpointURL);
        req.setMethod('GET');
        req.setTimeout(120000);
        Http http = new Http();

        try{
        HTTPResponse res = http.send(req);

         B2C_HybrisOrderDetailsRes.B2C_HybrisOrderDetails  orderResp = B2C_HybrisOrderDetailsRes.parse(res.getBody());

            return orderResp;
        }
        catch(Exception e){

            Error_Log__c errLog = new Error_Log__c();
            //errLog.OwnerId = ownerId;
            //errLog.Internal_ID__c =  recordId;//internalId;
            errLog.Error_Description__c = 'Hybris Connectivity Issue';
            errLog.Error_Status__c =  'New';
            errLog.Message_Body__c =  e.getMessage();
            errLog.Direction__c = 'Outbound';
            errLog.External_System__c = 'Hybris';
            //String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm() + '/' + recordId;
            //errLog.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
             try{
            insert errLog;
            }
           Catch(DmlException ex){
                System.debug('An error occurs :- '+ ex.getMessage());
           }
            return null;
        }
    
    }
}