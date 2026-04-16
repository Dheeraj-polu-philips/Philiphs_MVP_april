@isTest
public class ScheduleBazaarvoiceSyncPhilipsTest {
    private testMethod static  void ScheduleBazaarvoiceSyncPhilipsTest() {
        BV2__Bazaarvoice_Setting__c bs = new BV2__Bazaarvoice_Setting__c(BV2__Auto_Create_Case_Record_Type__c='test',
        BV2__Hostname_new__c = 'Production',
        BV2__Allow_Case_Creation__c=true,
        BV2__Heroku_Hostname__c='https://dev-bv-sfdc-crypto.herokuapp.com',
        BV2__Hostname__c='http://api.bazaarvoice.com', 
        BV2__PassKey__c='test123', 
        BV2__Email_Shared_Key__c='test',
        BV2__Client_Response_Passkey__c='test',
        BV2__Hubname__c='test',
        BV2__Shared_Key_User_Auth__c = 'test',
        BV2__LMDT_Review_mS__c = Double.Valueof('44444444'),
        BV2__Rating__c = 'test',
        BV2__Moderation_Status__c='Approved, Rejected, Submitted and RemovedByClient',
        Name = 'philips prod',
        BV2__Locale_Filter_Data_Import__c = 'en_CA (Canada - English)');
        insert bs;

        ScheduleBazaarvoiceSyncPhilips sb = new ScheduleBazaarvoiceSyncPhilips();
        String CORN_EXPRESSION = '0 0 * * * ?';
        String jobId = SYstem.schedule('ScheduleBazaarvoiceSyncPhilips', CORN_EXPRESSION, sb);
        CronTrigger ct = [select Id, CronExpression, TimesTriggered from CronTrigger where Id =:jobId limit 1];
        System.assertEquals(CORN_EXPRESSION, ct.CronExpression);
    }
}