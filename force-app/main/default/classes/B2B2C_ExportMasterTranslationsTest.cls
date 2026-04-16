@isTest(seeAllData=false)
public class B2B2C_ExportMasterTranslationsTest
{
    
    @TestSetup
    static void setup()
    {
        B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
        janrainSettingObj.Name = 'JanRainSetting';
        janrainSettingObj.B2C_PTP_PatchIntegrationUserName__c = 'integration.agent@philips.com.b2cdev' ;                
        janrainSettingObj.B2C_PTP_PatchIntegrationUserPwd__c= 'integration!1239NjbM6KKbbSuF4PFk1QvYDZnO';
        insert janrainSettingObj ;   
        
         
         
    }
        
    @isTest
    static void test1() {
        Test.startTest();
        
        //Assign Role To Parent Group
        
        Id grpId =  [SELECT Id FROM Group WHERE DeveloperName='PTP_Admin'].Id;
        Id profileId =  [SELECT Id FROM Profile WHERE Name='CMS Super User'].Id;
        User userObj = B2C_UtilityClass.createUserRecord(profileId);
        
        
        GroupMember grpMem2 = new GroupMember();
        grpMem2.UserOrGroupId =  userObj.Id;
        grpMem2.GroupId =  grpId;
        Insert grpMem2; 
        Test.stopTest(); 
        
       
        System.runAs(userObj){
           
                    List<B2C_PTP_CustomLabel__c> lstLabel = new List<B2C_PTP_CustomLabel__c>();       
        B2C_PTP_CustomLabel__c l= new B2C_PTP_CustomLabel__c(
            Name='B2C_PTP_3rdParty',shortDescription__c='B2C_PTP_3rdParty',value__c='3rd party fulfillment parties. We have to share your personal data with the fulfillment parties to ensure that the product is delivered to the right address for testing.',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-1',Filter__c='Hellow',WhereUsed__c='Hello');
        lstLabel.add(l);
        
        B2C_PTP_CustomLabel__c l1= new B2C_PTP_CustomLabel__c(
            Name='B2C_PTP_404_Page_Not_Found',shortDescription__c='B2C_PTP_404_Page_Not_Found',value__c='404 - Page not found',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-2',Filter__c='',WhereUsed__c='Hello');   
        lstLabel.add(l1);
        
        B2C_PTP_CustomLabel__c l2= new B2C_PTP_CustomLabel__c(    
            Name='TestLabel1',shortDescription__c='TestLabel1',value__c='Ok Lets Check1',categories__c='PTP Technical',Label_ID__c='TEST-LBL-3',Filter__c='Hellow',WhereUsed__c='');
        lstLabel.add(l2);    
        
        insert lstLabel;
            PageReference pageRef = Page.B2B2C_ExportMasterTranslations;
            Test.setCurrentPage(pageRef);
            pageRef.getParameters().put('lang','da');         
            B2B2C_ExportMasterTranslationsController b2 = new B2B2C_ExportMasterTranslationsController();
        }
    }
    
    @isTest
    static void test2() {
                    

          
                     List<B2C_PTP_CustomLabel__c> lstLabel = new List<B2C_PTP_CustomLabel__c>();       
        B2C_PTP_CustomLabel__c l= new B2C_PTP_CustomLabel__c(
            Name='B2C_PTP_3rdParty',shortDescription__c='B2C_PTP_3rdParty',value__c='3rd party fulfillment parties. We have to share your personal data with the fulfillment parties to ensure that the product is delivered to the right address for testing.',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-1',Filter__c='Hellow',WhereUsed__c='Hello');
        lstLabel.add(l);
        
        B2C_PTP_CustomLabel__c l1= new B2C_PTP_CustomLabel__c(
            Name='B2C_PTP_404_Page_Not_Found',shortDescription__c='B2C_PTP_404_Page_Not_Found',value__c='404 - Page not found',categories__c='PTP Non-Technical',Label_ID__c='TEST-LBL-2',Filter__c='',WhereUsed__c='Hello');   
        lstLabel.add(l1);
        
        B2C_PTP_CustomLabel__c l2= new B2C_PTP_CustomLabel__c(    
            Name='TestLabel1',shortDescription__c='TestLabel1',value__c='Ok Lets Check1',categories__c='PTP Technical',Label_ID__c='TEST-LBL-3',Filter__c='Hellow',WhereUsed__c='');
        lstLabel.add(l2);    
        
        insert lstLabel;
        Test.startTest();        
            PageReference pageRef = Page.B2B2C_ExportMasterTranslations;
            Test.setCurrentPage(pageRef);
            pageRef.getParameters().put('lang','da');
            B2B2C_ExportMasterTranslationsController b2 = new B2B2C_ExportMasterTranslationsController();
           
               Test.stopTest();        
    }
    
       
}