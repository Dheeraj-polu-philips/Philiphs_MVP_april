/**
* @description       : This is test class for B2C_KM_KnowledgeDetailCustomController
* @author            : Piyush Sharma
* @last modified on  : 22 June 2022
**/
@isTest
public with sharing class B2C_KM_KnowledgeDetailCustomTest {
    public static testMethod void testKnowledgeAryicle(){
        Knowledge_Article__kav knowArt = new Knowledge_Article__kav();
        knowArt.Title = 'test Article';
        knowArt.UrlName = 'test-Article';
        knowArt.Article_category__c= 'Frequently Asked Question';
        knowArt.Main_Article_Group_Code__c = 'BQ7';
        insert knowArt;
        
        Master_Product__c masterpro = new Master_Product__c();
        masterpro.ProductId__c='test product';
        masterpro.Name = 'test product';
        masterpro.Main_Article_Group_Code__c = 'BQ7';
        masterpro.Main_Article_Group_Name__c = 'Coffee Machine';
        insert masterpro;
        
        test.startTest();
        B2C_KM_KnowledgeDetailCustomController.getCodeName(knowArt.Id);
        B2C_KM_KnowledgeDetailCustomController.getCodeNameonSoftRefresh(knowArt.Id);
        for(Integer i=1; i<3; i++) {
            B2C_KM_KnowledgeDetailCustomController.swapSection(i, i+1, knowArt.Id);
        }
        for(Integer i=4; i<=7; i++) {
            B2C_KM_KnowledgeDetailCustomController.swapSection(i, i+1, knowArt.Id);
        }
        test.stopTest();
    }
    
    public static testMethod void testKASixTo13(){
        Knowledge_Article__kav knowArt = new Knowledge_Article__kav();
        knowArt.Title = 'test Article';
        knowArt.UrlName = 'test-Article';
        knowArt.Article_category__c= 'Frequently Asked Question';
        knowArt.Main_Article_Group_Code__c = 'BQ7';
        insert knowArt;
        
        Master_Product__c masterpro = new Master_Product__c();
        masterpro.ProductId__c='test product';
        masterpro.Name = 'test product';
        masterpro.Main_Article_Group_Code__c = 'BQ7';
        masterpro.Main_Article_Group_Name__c = 'Coffee Machine';
        insert masterpro;
        
        test.startTest();
        B2C_KM_KnowledgeDetailCustomController.GetValidCheck(knowArt.Id);
        for(Integer i=8; i<=13; i++) {
            B2C_KM_KnowledgeDetailCustomController.swapSection(i, i+1, knowArt.Id);
        }
        
        test.stopTest();
    }
    
    public static testMethod void testKAFourteenTo20(){
        Knowledge_Article__kav knowArt = new Knowledge_Article__kav();
        knowArt.Title = 'test Article';
        knowArt.UrlName = 'test-Article';
        knowArt.Article_category__c= 'Frequently Asked Question';
        knowArt.Main_Article_Group_Code__c = 'BQ7';
        insert knowArt;
        
        Master_Product__c masterpro = new Master_Product__c();
        masterpro.ProductId__c='test product';
        masterpro.Name = 'test product';
        masterpro.Main_Article_Group_Code__c = 'BQ7';
        masterpro.Main_Article_Group_Name__c = 'Coffee Machine';
        insert masterpro;
        
        test.startTest();
        B2C_KM_KnowledgeDetailCustomController.GetRecordTypeName(knowArt.Id);
        for(Integer i=14; i<=19; i++) {
            B2C_KM_KnowledgeDetailCustomController.swapSection(i, i+1, knowArt.Id);
        }
        
        test.stopTest();
    }
}