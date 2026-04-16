@isTest(SeeAllData=false)
private class B2C_SFMC_LocaleGenerator_Test {
	@isTest
    static void testLocalGenerators(){
        B2C_SFMC_Locale_Settings__c ls = new B2C_SFMC_Locale_Settings__c();
        ls.Name = 'TestLS';
        ls.B2C_SFMC_Language__c = 'TestLanguage';
        ls.B2C_SFMC_Locale_Default__c = 'ld_ld';
        ls.B2C_SFMC_Locale_LanguageDependent__c = 'ls_ld';
        insert ls;
        
        B2C_SFMC_Locale_ConsumerRegistraion__c lc = new B2C_SFMC_Locale_ConsumerRegistraion__c();
        lc.Name = 'TestLC';
        lc.B2C_SFMC_Language__c = 'TestLanguageLC';
        lc.B2C_SFMC_Locale_Default__c = 'cr-ld';
        lc.B2C_SFMC_Locale_LanguageDependent__c = 'lc-ld';
        insert lc;
        
        Test.startTest();
        B2C_SFMC_LocaleGenerator.getLocale('TestLS','TestLanguage');
        B2C_SFMC_LocaleGenerator.getLocale('TestLS','');
        B2C_SFMC_LocaleGenerator.getLocaleForConsumerRegistration('TestLC', 'TestLanguageLC');
        B2C_SFMC_LocaleGenerator.getLocaleForConsumerRegistration('TestLC', '');
        Test.stopTest();
    }
}