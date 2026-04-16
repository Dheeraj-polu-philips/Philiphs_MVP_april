/***************************************************************************************************************************
Name: B2C_KM_DataCategoriesTest
Copyright © Philips
============================================================================================================================
Purpose: This is the Test class for B2C_KM_DataCategories
============================================================================================================================
Test Class:  B2C_AccountControllerTest
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula	     17/April/2025      This is the Test class for B2C_KM_DataCategories
 
***************************************************************************************************************************/

@isTest
public class B2C_KM_DataCategoriesTest {
    
    @isTest
    public static void getDatacategoriesTest(){
         
      B2C_Data_Category__c  dc1 = new B2C_Data_Category__c();
      	dc1.Name = 'Journey';
        dc1.B2C_KM_XML_Path__c = 'Journey/All';
        dc1.B2C_API_Name__c = 'Journey';
        dc1.B2C_Active__c = true;
      
      	insert dc1;
        
        B2C_Data_Category__c  dc2 = new B2C_Data_Category__c();
      	dc2.Name = 'Countries';
        dc2.B2C_KM_XML_Path__c = 'Countries/All';
        dc2.B2C_API_Name__c = 'Countries';
        dc2.B2C_Active__c = true;
      
     	INSERT dc2;
        
      Knowledge_Article__kav km = new Knowledge_Article__kav();
      km.Title = 'Test Class KM';
      km.UrlName = 'Test-Class-KM';
      km.Grant_Group__c = 'PHILIPS';
      km.Article_category__c = 'Frequently Asked Question';
      km.B2C_Data_Categories__c = dc2.Id+'; '+dc1.Id;
      System.runAs(new User(Id = UserInfo.getUserId())) {
        INSERT km;
      }
        
      test.startTest();
        B2C_KM_DataCategories.getSelectedCategories(km.Id);
      	B2C_KM_DataCategories.getArticleData(km.Id);
        B2C_KM_DataCategories.updateB2CDataCategories(km.Id, dc1.Id );
      test.stopTest();
     

    }
    
    @isTest
    public static void updateCategoryFieldTest(){
        
        //Added By Nithin
        B2C_Data_Category__c  dc1 = new B2C_Data_Category__c();
      	dc1.Name = 'Philips PH ';
        dc1.B2C_KM_XML_Path__c = 'Grant_Group/Philips_PH';
        dc1.B2C_API_Name__c = 'Philips_PH';
        dc1.B2C_Active__c = true;
      	insert dc1;
        
        B2C_Data_Category__c  dc2 = new B2C_Data_Category__c();
      	dc2.Name = 'Troubleshoot';
        dc2.B2C_KM_XML_Path__c = 'Article_Category/Troubleshoot';
        dc2.B2C_API_Name__c = 'Troubleshoot ';
        dc2.B2C_Active__c = true;
     	INSERT dc2;
        
		B2C_Data_Category__c  dc3 = new B2C_Data_Category__c();
      	dc3.Name = 'Irons';
        dc3.B2C_Parent_Data_Category__c = dc2.Id;
        dc3.B2C_KM_XML_Path__c = 'Product_Category/Irons';
        dc3.B2C_API_Name__c = 'Irons';
        dc3.B2C_Active__c = true;
     	INSERT dc3;        
        //
        MAG_Product_Category_Mapping__c abc = new MAG_Product_Category_Mapping__c();
        abc.Product_Group__c = 'Irons';
        abc.MAG_Code__c = 'CO2';
        System.runAs(new User(Id = UserInfo.getUserId())) {
          INSERT abc;
        }
        test.startTest();
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
        for(integer i=0;i<=10; i++){
            list <Knowledge_Article__kav> kaList = B2C_KM_TestDataUtility.KARecordList();
            kaRecordList.addAll(kaList);
        }
        Id recordTypeId = [Select Id from RecordType where Name = 'Support Article' AND sObjectType = 'Knowledge_Article__kav' limit 1].Id;
        for(Knowledge_Article__kav ka : kaRecordList){
            ka.RecordTypeId = recordTypeId;
            ka.UrlName = ka.UrlName+Integer.valueof((Math.random() * 100000));
            ka.Grant_Group__c = 'Philips';
            Ka.Article_category__c = 'Troubleshoot';
			      ka.Main_Article_Group_Code__c = 'CO2';
        }
        insert kaRecordList;
        test.stopTest();
    }

}