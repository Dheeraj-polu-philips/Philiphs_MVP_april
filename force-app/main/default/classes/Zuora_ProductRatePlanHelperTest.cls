/**
@Classname :       Zuora_ProductRatePlanHelper
@Description :     US652107:This test class covers Zuora_ProductRatePlanHelper class and Zuora_ProductRatePlanTrigger.
@Author:           Prasad Suravkar

**/

@isTest
public class Zuora_ProductRatePlanHelperTest
{
 static testMethod void TestUrl()
 {
    zqu__ZProduct__c prod=new zqu__ZProduct__c();
    prod.Name='Oneblade';
    insert prod;
    system.assert(prod.Id != null);
    zqu__ProductRatePlan__c prp =new zqu__ProductRatePlan__c();
    prp.Name='test';
    prp.CarrierURL__c='www.ups.com';
    prp.RatePlanSubscriptionLength__c='10';
    prp.zqu__ZProduct__c=prod.id;
    
    insert prp;
    system.assertEquals(prp.Name,'test','PRP name matched');
    Zuora__SubscriptionRatePlan__c srp= new Zuora__SubscriptionRatePlan__c();
    srp.Name='test';
    srp.Carrier_Url__c='www.msp.com';
    insert srp;
    system.assertEquals(srp.Name,'test','SRP name matched');
    prp.Name='test';
    prp.CarrierURL__c='www.dps.com';
    update prp;
        
 }
 
 static testMethod void TestUrl2()
 {
    zqu__ZProduct__c prod=new zqu__ZProduct__c();
    prod.Name='Oneblade';
    insert prod;
    system.assert(prod.Id != null);
    zqu__ProductRatePlan__c prp =new zqu__ProductRatePlan__c();
    prp.Name='testold';
    prp.CarrierURL__c='www.ups.com';
    prp.RatePlanSubscriptionLength__c='10';
    prp.zqu__ZProduct__c=prod.id;
    prp.zqu__ZuoraId__c='12345';
    insert prp;
    system.assertEquals(prp.zqu__ZuoraId__c,'12345','PRP id matched');
    Zuora__SubscriptionRatePlan__c srp= new Zuora__SubscriptionRatePlan__c();
    srp.Name='test';
    srp.Carrier_Url__c='www.msp.com';
    srp.Zuora__OriginalProductRatePlanId__c='12345';
    insert srp;
    system.assertEquals(srp.Zuora__OriginalProductRatePlanId__c,'12345','SRP id matched');
    prp.zqu__ZuoraId__c='12345';
    prp.CarrierURL__c='www.dps.com';
    update prp;
        
 }

}