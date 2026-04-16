@isTest(seeAllData=false)
public class  B2C_AutoCompleteDemoExtTest
 {
   static TestMethod void B2C_AutoCompleteDemoExtTest()
   {
         List<SelectOption> OptionList= new List<SelectOption>(); 
         String[] OFTCodes= new String[]{};      
         OFTCodes.add('Region');
         OFTCodes.add('Postcode');
         OFTCodes.add('City');
         OFTCodes.add('Street');
         OFTCodes.add('DPS');
        
 
         //RecordType rt = [SELECT Name, SobjectType,IsPersonType FROM RecordType WHERE SobjectType='Account' AND IsPersonType=True];
         Test.startTest();
       	 Id rt = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
         Account accalias = new Account();
         accalias.FirstName= 'Dummy Account';
         accalias.LastName= 'Dummy Account';
         accalias.ShippingCountryCode ='BR';
         accalias.ShippingStateCode ='MG';
         accalias.ShippingCity='Los Angeles';
         accalias.ShippingPostalCode='90001';
         accalias.ShippingStreet='Boulevard Ave';
         accalias.RecordTypeId= rt;
         accalias.House_Number__c='13';
         accalias.Shipping_House_Number__c='13';
         accalias.Shipping_Complex_Facility_Number__pc='Complex';
         Insert accalias;
            
         ApexPages.currentPage().getParameters().put('Id',accalias.id);
         ApexPages.Standardcontroller sc = new ApexPages.Standardcontroller(accalias);
         
         B2C_AutoCompleteDemoExt controller = new B2C_AutoCompleteDemoExt(sc);
         controller.shippingaddress=True;
         controller.billingaddress=True;
         controller.homeaddress=True;
         controller.mailingaddress=True;
         controller.Streethouse=True;
         controller.Housestreet=True;
         controller.alternateaddress=True;
            
         accalias.ShippingCountryCode ='BR';
         accalias.ShippingStateCode ='MG';
         accalias.ShippingPostalCode='90001';
         accalias.House_Number__c='123';
         accalias.Shipping_Complex_Facility_Number__pc='Complex';
         
         update accalias;
         
            controller.autopopulate();
            controller.citypopulate = 'Pune';
            controller.streetpopulate = 'Hinjewadi';
            controller.listvalue = 'list';
            controller.listvaluestreet = '57';
            controller.listvaluepostcode = '490001';
            //controller.dosave();
            controller.getoptionlist();
            controller.getPostaloptionlist();
            controller.getoptionliststreet();
            controller.getoptionlistpostcode();
            controller.PostalRender();
            B2C_AutoCompleteDemoExt.PopulateAddress('90001','test','test1','IN',OFTCodes);                     

         Account acct = new Account();
         acct.FirstName= 'Dummy AccountA';
         acct.LastName= 'Dummy AccountA';
         acct.ShippingCountryCode ='BR';
         acct.ShippingStateCode ='MG';
         acct.ShippingCity='Los Angeles';       
         acct.RecordTypeId= rt;
         acct.House_Number__c ='13s';
         acct.Shipping_House_Number__c='13';
         acct.Shipping_Complex_Facility_Number__pc='Complex';
         Insert acct;
         
         ApexPages.currentPage().getParameters().put('Id',acct.id);
         ApexPages.Standardcontroller scAcc = new ApexPages.Standardcontroller(acct);
         
         B2C_AutoCompleteDemoExt controller1 = new B2C_AutoCompleteDemoExt(scAcc);
           controller1.shippingaddress=True;
           controller1.billingaddress=True;
           controller1.homeaddress=True;
           controller1.mailingaddress=True;
           controller1.alternateaddress=True;
           controller1.Streethouse=True;
           controller1.Housestreet=True;
         acct.ShippingCountryCode ='BR';
         acct.ShippingStateCode ='MG';
         acct.ShippingPostalCode='90001';
         acct.House_Number__c='123';
         acct.Shipping_Complex_Facility_Number__pc='Complex';        
         update acct;
          // controller1.dosave();
           controller1.PostalRender();
           B2C_AutoCompleteDemoExt.PopulateAddress('90001','test','test1','IN',OFTCodes);           
         acct.House_Number__c=null;   
       acct.ShippingStreet = null;
         update acct;
         controller1.dosave();

         B2C_AutoCompleteDemoExt.AddressWrapper aw= new B2C_AutoCompleteDemoExt.AddressWrapper('California','Los Angeles','90001','E 62ND ST','Los Angeles','Los', 'Angeles');          
         List<B2C_AutoCompleteDemoExt.AddressWrapper> lstofAddWrapper = new list<B2C_AutoCompleteDemoExt.AddressWrapper>();
         string userName = Label.B2C_Trillium_Password;
         string password = Label.B2C_Trillium_UserName;  
         Test.stopTest();  
   }  
         static TestMethod void B2C_AutoCompleteDemoExtTest2()
    {
        List<SelectOption> OptionList= new List<SelectOption>(); 
        String[] OFTCodes= new String[]{};      
            OFTCodes.add('Region');
        OFTCodes.add('Postcode');
        OFTCodes.add('City');
        OFTCodes.add('Street');
        OFTCodes.add('DPS');
        
        Test.startTest();
        //RecordType rt = [SELECT Name, SobjectType,IsPersonType FROM RecordType WHERE SobjectType='Account' AND IsPersonType=True];
        Id rt = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account accalias = new Account();
        accalias.FirstName= 'Dummy Account';
        accalias.LastName= 'Dummy Account';
        accalias.ShippingCountryCode ='KR';
       // accalias.ShippingStateCode ='PD';
        accalias.ShippingCity='Seoul';
        accalias.ShippingPostalCode='04533';
        accalias.ShippingStreet='Jung-gu';
        accalias.RecordTypeId= rt;
        accalias.House_Number__c='30';
        accalias.Shipping_House_Number__c='13';
        accalias.Shipping_Complex_Facility_Number__pc='Complex';
        Insert accalias;
        
        ApexPages.currentPage().getParameters().put('Id',accalias.id);
        ApexPages.Standardcontroller sc = new ApexPages.Standardcontroller(accalias);
        
        B2C_AutoCompleteDemoExt controller = new B2C_AutoCompleteDemoExt(sc);
        controller.shippingaddress=True;
        controller.billingaddress=True;
        controller.homeaddress=True;
        controller.mailingaddress=True;
        controller.Streethouse=True;
        controller.Housestreet=True;
        controller.alternateaddress=True;
        
        accalias.ShippingCountryCode ='KR';
       // accalias.ShippingStateCode ='PD';
        accalias.ShippingPostalCode='04533';
        accalias.ShippingCountry = 'Korea, Republic of';
        accalias.House_Number__c='30';
        accalias.Shipping_Complex_Facility_Number__pc='Complex';
        
        update accalias;
        
        controller.autopopulate();
        controller.citypopulate = 'Pune';
        controller.streetpopulate = 'Hinjewadi';
        controller.listvalue = 'list';
        controller.listvaluestreet = '57';
        controller.listvaluepostcode = '490001';
        //controller.dosave();
        controller.getoptionlist();
        controller.getPostaloptionlist();
        controller.getoptionliststreet();
        controller.getoptionlistpostcode();
        controller.PostalRender();
        
        B2C_AutoCompleteDemoExt.PopulateAddress('90001','test','test1','IN',OFTCodes);                     

        Account acct = new Account();
        acct.FirstName= 'Dummy AccountA';
        acct.LastName= 'Dummy AccountA';
        acct.ShippingCountryCode ='BR';
        acct.ShippingStateCode ='MG';
        acct.ShippingCity='Los Angeles';       
        acct.RecordTypeId= rt;
        acct.House_Number__c ='13s';
        acct.Shipping_House_Number__c='13';
        acct.Shipping_Complex_Facility_Number__pc='Complex';
        Insert acct;
        
        ApexPages.currentPage().getParameters().put('Id',acct.id);
        ApexPages.Standardcontroller scAcc = new ApexPages.Standardcontroller(acct);
        
        B2C_AutoCompleteDemoExt controller1 = new B2C_AutoCompleteDemoExt(scAcc);
        controller1.shippingaddress=True;
        controller1.billingaddress=True;
        controller1.homeaddress=True;
        controller1.mailingaddress=True;
        controller1.alternateaddress=True;
        controller1.Streethouse=True;
        controller1.Housestreet=True;
        acct.ShippingCountryCode ='BR';
        acct.ShippingStateCode ='MG';
        acct.ShippingPostalCode='90001';
        acct.House_Number__c='123';
        acct.Shipping_Complex_Facility_Number__pc='Complex';        
        update acct;
        //controller1.dosave();
        controller1.PostalRender();
        B2C_AutoCompleteDemoExt.PopulateAddress('90001','test','test1','IN',OFTCodes);           
        acct.House_Number__c=null;    
        update acct;
        controller1.dosave();
        
        B2C_AutoCompleteDemoExt.AddressWrapper aw= new B2C_AutoCompleteDemoExt.AddressWrapper('California','Los Angeles','90001','E 62ND ST','Los Angeles','Los', 'Angeles');          
        List<B2C_AutoCompleteDemoExt.AddressWrapper> lstofAddWrapper = new list<B2C_AutoCompleteDemoExt.AddressWrapper>();
        string userName = Label.B2C_Trillium_Password;
        string password = Label.B2C_Trillium_UserName;  
        Test.stopTest();
    }  
      
}