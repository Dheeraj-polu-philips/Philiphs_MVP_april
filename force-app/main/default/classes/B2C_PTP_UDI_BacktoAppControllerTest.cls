@isTest
public class B2C_PTP_UDI_BacktoAppControllerTest {

     @isTest static void test_getredirectURL() {        
        List<B2C_PTP_CustomAuthProvider__mdt> redirectUrl = [Select auth_url__c, client_id__c,scope__c,claims__c,uilocale__c from B2C_PTP_CustomAuthProvider__mdt LIMIT 1];
         if(redirectUrl.size()>0){
               B2C_PTP_UDI_BacktoAppController.getredirectURL() ;
         }else {
             system.debug('No metadata Records');
         }
         
     }
    
}