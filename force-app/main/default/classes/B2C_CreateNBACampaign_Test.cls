@isTest
public class B2C_CreateNBACampaign_Test{

@testsetup
static void test_insertCampaignforNBA_Dup()
{
     list<Recommendation> recList = B2C_TestDatafactoryClass.createRecommendation(true);
  
}
static TestMethod void test_insertCampaignforNBA_New()
    {
        String prodName ='';
        List<Recommendation> rec = new List<Recommendation>();
        List<Recommendation> rec1 = new List<Recommendation>();
        Product2 product = new Product2();

        rec= [Select Id,Name,Campaign_Category__c,Category__c,Description,Country_Code__c,VoucherPercentage__c,Valid_From__c,Valid_Till__c,AcceptanceLabel,ActionReference,RejectionLabel,Product_Category__c,Product_CTN__c,Product_Sub_Category__c from Recommendation where Name ='My Test Class Campaign'];
        prodName=[Select Name from Product2 where Name = '7178830P0Test' LIMIT 1].Name;
        for(Recommendation rc :rec) {
        rc.Product_CTN__c = prodName;
        rc.Product_Sub_Category__c = '';
        rec1.add(rc);
    }
    update rec1;
     test.StartTest();
            B2C_CreateNBACampaign.insertCampaignforNBA(rec1[0].Name,rec1[0].Country_Code__c,'Percentage Voucher',rec1[0].Product_Category__c,rec1[0].Product_Sub_Category__c,rec1[0].Product_CTN__c,rec1[0].VoucherPercentage__c,rec1[0].Valid_From__c,rec1[0].Valid_Till__c,rec1[0].Description);
              B2C_CreateNBACampaign.fetchVoucherCode('GB',system.today(),system.today() +1);
               B2C_CreateNBACampaign.fetchPicklistOptions('Account','BillingCountryCode');
                B2C_CreateNBACampaign.fetchPicklistOptions('Recommendation','Campaign_Category__c');
                B2C_CreateNBACampaign.SObJectResult.getResults('Product2','Name','7883','GB','ProductCTN');
                    B2C_CreateNBACampaign.SObJectResult.getResults('Product2','SubCategory__c','kid','GB','ProductSubCategory');
      test.StopTest();        
    }

static TestMethod void test_insertCampaignforNBA_New1()
    {
        String prodName ='';
        List<Recommendation> rec = new List<Recommendation>();
        List<Recommendation> rec1 = new List<Recommendation>();
        Product2 product = new Product2();

        rec1= [Select Id,Name,Campaign_Category__c,Category__c,Description,Country_Code__c,VoucherPercentage__c,Valid_From__c,Valid_Till__c,AcceptanceLabel,ActionReference,RejectionLabel,Product_Category__c,Product_CTN__c,Product_Sub_Category__c from Recommendation where Name ='My Test Class Campaign1'];
        prodName=[Select Name from Product2 where Name = '7178830P0Test' LIMIT 1].Name;
       
  
     test.StartTest();
            B2C_CreateNBACampaign.insertCampaignforNBA(rec1[0].Name,rec1[0].Country_Code__c,'Percentage Voucher',rec1[0].Product_Category__c,rec1[0].Product_Sub_Category__c,rec1[0].Product_CTN__c,rec1[0].VoucherPercentage__c,rec1[0].Valid_From__c,rec1[0].Valid_Till__c,rec1[0].Description);
              B2C_CreateNBACampaign.fetchVoucherCode('GB',system.today(),system.today() +1);
               B2C_CreateNBACampaign.fetchPicklistOptions('Account','BillingCountryCode');
                B2C_CreateNBACampaign.fetchPicklistOptions('Recommendation','Campaign_Category__c');
                B2C_CreateNBACampaign.SObJectResult.getResults('Product2','Name','7883','GB','ProductCTN');
                    B2C_CreateNBACampaign.SObJectResult.getResults('Product2','SubCategory__c','kid','GB','ProductSubCategory');
      test.StopTest();        
    }

static TestMethod void test_insertCampaignforNBA_New2()
    {
        String prodName ='';
        List<Recommendation> rec = new List<Recommendation>();
        List<Recommendation> rec1 = new List<Recommendation>();
        Product2 product = new Product2();

        rec1= [Select Id,Name,Campaign_Category__c,Category__c,Description,Country_Code__c,VoucherPercentage__c,Valid_From__c,Valid_Till__c,AcceptanceLabel,ActionReference,RejectionLabel,Product_Category__c,Product_CTN__c,Product_Sub_Category__c from Recommendation where Name ='My Test Class Campaign2'];
        prodName=[Select Name from Product2 where Name = '7178830P0Test' LIMIT 1].Name;
       
  
     test.StartTest();
            B2C_CreateNBACampaign.insertCampaignforNBA(rec1[0].Name,rec1[0].Country_Code__c,'',rec1[0].Product_Category__c,rec1[0].Product_Sub_Category__c,rec1[0].Product_CTN__c,rec1[0].VoucherPercentage__c,rec1[0].Valid_From__c,rec1[0].Valid_Till__c,rec1[0].Description);
              B2C_CreateNBACampaign.fetchVoucherCode('GB',system.today(),system.today() +1);
               B2C_CreateNBACampaign.fetchPicklistOptions('Account','BillingCountryCode');
                B2C_CreateNBACampaign.fetchPicklistOptions('Recommendation','Campaign_Category__c');
                B2C_CreateNBACampaign.SObJectResult.getResults('Product2','Name','7883','GB','ProductCTN');
                    B2C_CreateNBACampaign.SObJectResult.getResults('Product2','SubCategory__c','kid','GB','ProductSubCategory');
      test.StopTest();        
    }

}