@isTest(seeAllData=false)
public class B2C_PTP_Product_Test_TriggerHandler_Test{

    @isTest static void test_DeleteImageAttachment() {
        test.starttest();
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
        Product_Test__c proTestObj =  B2C_UtilityClass.getProductTestRecordforPTR(listProducts);
        proTestObj.Product_Business_Group_Code__c = '9042';
        proTestObj.Locale__c= localeObj.Id;
        insert proTestObj;
        proTestObj.Campaign_ID__c='12345';
        proTestObj.Product_Review_links_for_retailers__c='www.google.com';
        proTestObj.RecordTypeId = Schema.SObjectType.Product_Test__c.getRecordTypeInfosByName().get('Unknown Products').getRecordTypeId(); 
        List<Attachment> attachProdImageList = B2C_UtilityClass.createAttachmentWithSinglePtestRecord(proTestObj);
        insert attachProdImageList ; 
        List<Attachment> attachManualLinkList = B2C_UtilityClass.createAttachmentManualWithSinglePtestRecord(proTestObj); 
        insert attachManualLinkList ;      
        update proTestObj;
        delete proTestObj;
        test.stoptest();
    }
    
 @isTest static void test_DeleteImageAttachment_01() {
     List<Product_Test__c> prodTestLst = new List<Product_Test__c>();
        test.starttest(); 
     Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
     localeObj.PTP_Public_DA_Group_Name__c='PTP US DA Group';
     localeObj.PTP_Public_PH_Group_Name__c='PTP US PH Group';
     update localeObj;
     List<Product2> listProducts = new List<Product2>();
      Product2 prodObj = new Product2();
            prodObj.Name = 'Test Product DA';
            prodObj.ProductCode = 'Test CodeDA01';
            prodObj.Product_Country__c  = 'US' ;
            prodObj.Business_Group__c  = 'Domestic Appliances';
            prodObj.Business_Group_Code__c  = '9042' ;
            prodObj.Image__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';
            prodObj.LocaleId__c = localeObj.Id;
            listProducts.add(prodObj);
     insert listProducts;
       Product_Test__c proTestObj =  B2C_UtilityClass.getProductTestRecordforPTR(listProducts);
     proTestObj.Locale__c = localeObj.Id;
     proTestObj.Product_Business_Group_Code__c = '9042';
     prodTestLst.add(proTestObj);
      insert proTestObj;
     Product_Test__c proTestObj1 =  B2C_UtilityClass.getProductTestRecordforPTR(listProducts);
     proTestObj1.Locale__c = localeObj.Id;
     proTestObj1.Product_Business_Group_Code__c = '9050';
     proTestObj1.No_Philips_Review__c = true;
     prodTestLst.add(proTestObj1);
      insert proTestObj1;
     
    B2C_PTP_Product_Test_TriggerHandler.removeBVPreviewLink(prodTestLst);
    /* Product_Test__c proTestObj01 = new Product_Test__c();
        proTestObj01.Name = 'Product Test2';
        proTestObj01.Test_Description__c = 'Test Description 1';
        proTestObj01.RecordTypeId = Schema.SObjectType.Product_Test__c.getRecordTypeInfosByName().get('Known Products').getRecordTypeId();
        proTestObj01.Test_Start_Date__c = system.today();
        proTestObj01.Test_End_Date__c= system.today(); 
        //proTestObj.Product_Business_Group_Code__c = '9042';
        proTestObj01.Status__c='Draft';
        proTestObj01.Product__c = listProducts[1].Id;
        proTestObj01.Locale__c = listProducts[1].LocaleId__c;
        proTestObj01.Campaign_ID__c='323343';
        proTestObj01.Product_Review_links_for_retailers__c='www.philips.com';
        proTestObj01.Product_Review_link_for_online_shop__c = 'amazon.com';
      insert proTestObj01;*/
     test.stoptest();
     
 }
     @isTest static void test_DeleteImageAttachment_02() {
     List<Product_Test__c> prodTestLst = new List<Product_Test__c>();
        test.starttest(); 
     Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
     localeObj.PTP_Public_DA_Group_Name__c='PTP US DA Group';
     localeObj.PTP_Public_PH_Group_Name__c='PTP US PH Group';
     update localeObj;
     List<Product2> listProducts = new List<Product2>();
      Product2 prodObj = new Product2();
            prodObj.Name = 'Test Product DA';
            prodObj.ProductCode = 'Test CodeDA01';
            prodObj.Product_Country__c  = 'US' ;
            prodObj.Business_Group__c  = 'Domestic Appliances';
            prodObj.Business_Group_Code__c  = '9042' ;
            prodObj.Image__c = 'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';
            prodObj.LocaleId__c = localeObj.Id;
            listProducts.add(prodObj);
     insert listProducts;
       Product_Test__c proTestObj =  B2C_UtilityClass.getProductTestRecordforPTR(listProducts);
     proTestObj.Locale__c = localeObj.Id;
     proTestObj.Product_Business_Group_Code__c = '9042';
     prodTestLst.add(proTestObj);
      insert proTestObj;
          List<Attachment> attachProdImageList = B2C_UtilityClass.createAttachmentWithSinglePtestRecord(proTestObj);
        insert attachProdImageList ;
     Product_Test__c proTestObj1 =  B2C_UtilityClass.getProductTestRecordforPTR(listProducts);
     proTestObj1.Locale__c = localeObj.Id;
     proTestObj1.Product_Business_Group_Code__c = '9050';
     proTestObj1.No_Philips_Review__c = true;
     prodTestLst.add(proTestObj1);
      insert proTestObj1;
     Delete proTestObj;
    B2C_PTP_Product_Test_TriggerHandler.removeBVPreviewLink(prodTestLst);
   
     test.stoptest();
     
 }
}