/**
@name        :   Zuora_UpdateBillToAddressTest 
@Description :   This is a test class for Zuora_UpdateBillToAddress
@Author      :   Prasad Suravkar
**/

@isTest(SeeAllData=true)
public with sharing class Zuora_UpdateBillToAddressTest {
   
    public static List<Zuora.zApi.SaveResult> mockSaveResult{
        get{
            if(mockSaveResult == null){
                mockSaveResult = mockSaveResultSuccess;
                mockSaveResult.addAll(mockSaveResultFailure);
            }
            return mockSaveResult;
        }
        set;
    }
    public static List<Zuora.zApi.SaveResult> mockSaveResultSuccess{
        get{
            if(mockSaveResultSuccess == null){
                mockSaveResultSuccess = new List<Zuora.zApi.SaveResult>();
                Zuora.zApi.SaveResult sr = new Zuora.zApi.SaveResult();
                sr.success = true;
                sr.id = '123';
                mockSaveResultSuccess.add(sr);
            }
            return mockSaveResultSuccess;
        }
        set;
    }
   
    public static List<Zuora.zApi.SaveResult> mockSaveResultFailure{
        get{
            if(mockSaveResultFailure == null){
                mockSaveResultFailure = new List<Zuora.zApi.SaveResult>();
                Zuora.zApi.SaveResult errorSr = new Zuora.zApi.SaveResult();
                errorSr.success = false;
                errorSr.id = '123';
                List<Zuora.zObject> errorList = new List<Zuora.zObject>();
                Zuora.zObject error = new Zuora.zObject('Error');
                error.setValue('Code', '23');
                error.setValue('Message', 'Unknown Error');
                errorList.add(error);
                errorSr.errors = errorList;
                mockSaveResultFailure.add(errorSr);
            }
            return mockSaveResultFailure;
        }
        set;
    }
    public static Zuora.zApi.LoginResult mockLoginResult{
        get{
            if(mockLoginResult == null){
                mockLoginResult = new Zuora.zApi.LoginResult();
                mockLoginResult.serverUrl = 'funurl';
                mockLoginResult.session = '123abcFake';
            }
            return mockLoginResult;
        }
        set;
    }
    public static List<Zuora.zObject> mockSubscriptionList{
        get{
            if(mockSubscriptionList == null){
                mockSubscriptionList = new List<Zuora.zObject>();
                Zuora.zObject sub = new Zuora.zObject('Contact');
                sub.setValue('Id','123' ); //an existing account
               sub.setValue('FirstName','fName');
               sub.setValue('LastName','lName');
               sub.setValue('Address1','addr1');
               sub.setValue('Address2','addr1');
               sub.setValue('City','Mumbai');
               sub.setValue('State','Maharashtra');
               sub.setValue('PostalCode','400001');
               sub.setValue('Country','India');
               sub.setValue('WorkPhone','020478987');
               //sub.setValue('WorkEmail','test@gmail.com');
               sub.setValue('Fax','020478987');
        
      
                mockSubscriptionList.add(sub);
            }
            return mockSubscriptionList;
        }
        set;
    }
     public static List<Zuora.zObject> mockSubscriptionListFake{
        get{
            if(mockSubscriptionList == null){
                mockSubscriptionList = new List<Zuora.zObject>();
                Zuora.zObject sub = new Zuora.zObject('Contact');
                sub.setValue('Id','123' ); //an existing account
               sub.setValue('FirstName','fName');
               sub.setValue('LastName','lName');
               sub.setValue('Address1','addr1');
               sub.setValue('Address2','addr1');
               sub.setValue('CityFake','Mumbai');
               sub.setValue('State','Maharashtra');
               sub.setValue('PostalCode','400001');
               sub.setValue('Country','India');
               sub.setValue('WorkPhone','020478987');
               //sub.setValue('WorkEmail','test@gmail.com');
               sub.setValue('Fax','020478987');
        
      
                mockSubscriptionList.add(sub);
            }
            return mockSubscriptionList;
        }
        set;
    }
    public static Zuora.zApi.AmendResult mockAmendResult{
        get{
            if(mockAmendResult == null){
                mockAmendResult = mockAmendResultSuccess;
            }
            return mockAmendResult;
        }
        set;
    }
    public static Zuora.zApi.AmendResult mockAmendResultSuccess{
        get{
            if(mockAmendResultSuccess == null){
                mockAmendResultSuccess = new Zuora.zApi.AmendResult();
                mockAmendResultSuccess.success = true;
        mockAmendResultSuccess.amendmentIds = new String[]{'123'};
        List<Zuora.zObject> errorList = new List<Zuora.zObject>();
        Zuora.zObject error = new Zuora.zObject('Error');
        error.setValue('Code', '23');
        error.setValue('Message', 'Unknown Error');
        errorList.add(error);
        mockAmendResultSuccess.errors = errorList;
      }
            return mockAmendResultSuccess;
        }
        set;
    }

    public static Zuora.zApi.AmendResult mockAmendResultFailure{
        get{
            if(mockAmendResultFailure == null){
                mockAmendResultFailure = new Zuora.zApi.AmendResult();
                mockAmendResultFailure.success = false;
        mockAmendResultFailure.amendmentIds = new String[]{'123'};
        List<Zuora.zObject> errorList = new List<Zuora.zObject>();
        Zuora.zObject error = new Zuora.zObject('Error');
        error.setValue('Code', '23');
        error.setValue('Message', 'Unknown Error');
        errorList.add(error);
        mockAmendResultFailure.errors = errorList;
      }
            return mockAmendResultFailure;
        }
        set;
    }
    public static List<Zuora.zObject> mockUsageResult{
        get{
            if(mockUsageResult == null){
                mockUsageResult = new List<Zuora.zObject>();
                Zuora.zObject sub = new Zuora.zObject('Usage');
                sub.setValue('Id', '123');
                sub.setValue('AccountId', 'Test Account');
                sub.setValue('SubscriptionNumber', 'Test name');
                sub.setValue('UOM', ':Prebill Consumed:');
                mockUsageResult.add(sub);
            }
            return mockUsageResult;
        }
        set;
    }
  public static List<String> mockRatePlanChargeIds{
    get{
      if(mockRatePlanChargeIds == null){
        mockRatePlanChargeIds = new List<String>();
        mockRatePlanChargeIds.add('111');
      }
      return mockRatePlanChargeIds;
    }
    set;
      
  }
    public static void setup() {
         
       
 }
  static testMethod void testApiHelperUpdate(){
        Account a = new Account();
         a.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
         a.FirstName ='Test';
         a.LastName ='last';
         insert a;
        
    Zuora__CustomerAccount__c c = new Zuora__CustomerAccount__c();
    c.Zuora__BillToId__c ='123343546'; 
    c.Zuora__BillToAddress1__c ='addr1';  
    c.Zuora__BillToAddress2__c = 'addr1';
    c.Zuora__BillToCity__c ='Mumbai';
    c.Zuora__BillToState__c ='Maharashtra';
    c.Zuora__BillToPostalCode__c ='400001';
    c.Zuora__BillToCountry__c ='India';
    c.Zuora__BillToWorkPhone__c ='020478987';
   // c.Zuora__BillToWorkEmail__c ='test@gmail.com';
    c.Zuora__BillToFax__c ='020478987';
    c.Zuora__BillToName__c ='fName lName';
    c.Zuora__Account__c=a.id;
        insert c;
        
     
     Zuora.zObject sub = new Zuora.zObject('Contact');
               sub.setValue('Id','123' ); //an existing account
               sub.setValue('FirstName','fName');
               sub.setValue('LastName','lName');
               sub.setValue('Address1','addr1');
               sub.setValue('Address2','addr1');
               sub.setValue('City','Mumbai');
               sub.setValue('State','Maharashtra');
               sub.setValue('PostalCode','400001');
               sub.setValue('Country','India');
               sub.setValue('WorkPhone','020478987');
               //sub.setValue('WorkEmail','test@gmail.com');
               sub.setValue('Fax','020478987');  
     
      
    
      Test.startTest();
            Zuora_UpdateBillToAddress.updateBillTo('addr1','123343546','addr1','Mumbai','Maharashtra','400001','India','020478987','020478987');
           
      Test.stopTest();
   
  }
    
     static testMethod void testApiHelperUpdate2(){
        Account a = new Account();
         a.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
         a.FirstName ='Test';
         a.LastName ='last';
         insert a;
   
     
     Zuora.zObject sub = new Zuora.zObject('Contact');
               sub.setValue('Id','123' ); //an existing account
               sub.setValue('FirstName','fName');
               sub.setValue('LastName','lName');
               sub.setValue('Address1','addr1');
               sub.setValue('Address2','addr1');
               sub.setValue('City','MumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbai');
               sub.setValue('State','Maharashtra');
               sub.setValue('PostalCode','400001');
               sub.setValue('Country','India');
               sub.setValue('WorkPhone','020478987');
              // sub.setValue('WorkEmail','test@gmail.com');
               sub.setValue('Fax','020478987');  
     
      
    
      Test.startTest();
            Zuora_UpdateBillToAddress.updateBillTo('addr1','123343546','addr1','MumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbaiMumbai','Maharashtra','400001','India','020478987','020478987');
       Test.stopTest();
    }   
    @isTest
    public static void testUpdateBillTo(){
        Account a = new Account();
        a.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        a.FirstName ='TestAccount';
        a.LastName ='lastAccount';
        insert a;
        Zuora__CustomerAccount__c zc = new Zuora__CustomerAccount__c();
        zc.Zuora__Account__c = a.Id;
        zc.Zuora__BillToId__c = '123343546';
        zc.Zuora__BillToName__c = 'Testcypressen testus';
        zc.Zuora__BillToAddress1__c = 'Testwanghai road';
        zc.Zuora__BillToAddress2__c ='TestAddress2';
        zc.Zuora__BillToCity__c = 'TestCovina';
        zc.Zuora__BillToState__c = 'California';
        zc.Zuora__BillToPostalCode__c = '1141EK';
        zc.Zuora__BillToCountry__c = 'United States';
        zc.Zuora__BillToWorkPhone__c = '+12345678901';
        zc.Zuora__BillToFax__c = '+12902';
        insert zc;
        Test.startTest();
			Zuora_UpdateBillToAddress.updateBillTo('Testwanghai road','123343546','TestAddress2','TestCovina','California','1141EK','United States','+12345678901','+12902');
		Test.stopTest();
    }
}