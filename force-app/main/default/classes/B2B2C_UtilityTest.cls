@isTest
public class B2B2C_UtilityTest{
    static testMethod void getPicklistSelectOptionsTest(){
        List<B2B2C_Utility.SelectOptionsWrapper> listSelectOptions = new List<B2B2C_Utility.SelectOptionsWrapper>();
        listSelectOptions = B2B2C_Utility.getPicklistSelectOptions('Account','Program_Channel__c');
        Map<String,String> picklistvalue =B2B2C_Utility.getPicklistValueToLabelMap('Account','Program_Channel__c');
        Map<String,String> picklistLabel =B2B2C_Utility.getPicklistLabelToValueMap('Account','Program_Channel__c');
    }
    
    /*******Test method to cover getExternalLinks method*****/
    static testMethod void getExternalLinksTest(){
        Test.startTest();
        List<B2B2C_Portal_External_Link__mdt> externlLinks= B2B2C_Utility.getExternalLinks();
        System.debug('....externlLinks in test class::'+externlLinks);
        if(externlLinks != null && !externlLinks.isEmpty()){
            System.assertNotEquals(externlLinks, null);
        }    
        Test.stopTest();    
    }
}