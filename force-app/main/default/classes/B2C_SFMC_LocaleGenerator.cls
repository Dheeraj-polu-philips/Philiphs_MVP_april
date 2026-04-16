public class B2C_SFMC_LocaleGenerator {
    public static String getLocale(String country, String language){
        String locale = '';
        if(String.isNotEmpty(country)){
            Map<String,B2C_SFMC_Locale_Settings__c> localeForMicroService = new Map<String,B2C_SFMC_Locale_Settings__c>();
            List<B2C_SFMC_Locale_Settings__c>lstLocales = B2C_SFMC_Locale_Settings__c.getAll().values();
            if(!lstLocales.isEmpty() && lstLocales.size()>0){
            	for(B2C_SFMC_Locale_Settings__c l : lstLocales){
                    localeForMicroService.put(l.Name.toUpperCase(),l);
                }
            }
            if(localeForMicroService !=null && localeForMicroService.size()>0){
                B2C_SFMC_Locale_Settings__c setlocale = localeForMicroService.get(country.toUpperCase());
                if(setlocale !=null){
                    if(String.isNotEmpty(language) 
                       && String.isNotEmpty(setlocale.B2C_SFMC_Language__c) 
                       && String.isNotEmpty(setlocale.B2C_SFMC_Locale_LanguageDependent__c) 
                       && (language.equalsIgnoreCase(setlocale.B2C_SFMC_Language__c))){
                        locale = setlocale.B2C_SFMC_Locale_LanguageDependent__c;
                       }else{
                           locale = setlocale.B2C_SFMC_Locale_Default__c;
                       }
                }
            }
        }
        return locale;
    }
    
    public static String getLocaleForConsumerRegistration(String country, String language){
        String locale = '';
        if(String.isNotEmpty(country)){
            Map<String,B2C_SFMC_Locale_ConsumerRegistraion__c> localeForMicroService = new Map<String,B2C_SFMC_Locale_ConsumerRegistraion__c>();
            List<B2C_SFMC_Locale_ConsumerRegistraion__c>lstLocales = B2C_SFMC_Locale_ConsumerRegistraion__c.getAll().values();
            if(!lstLocales.isEmpty() && lstLocales.size()>0){
            	for(B2C_SFMC_Locale_ConsumerRegistraion__c l : lstLocales){
                    localeForMicroService.put(l.Name.toUpperCase(),l);
                }
            }
            if(localeForMicroService !=null && localeForMicroService.size()>0){
                B2C_SFMC_Locale_ConsumerRegistraion__c setlocale = localeForMicroService.get(country.toUpperCase());
                if(setlocale !=null){
                    if(String.isNotEmpty(language) 
                       && String.isNotEmpty(setlocale.B2C_SFMC_Language__c) 
                       && String.isNotEmpty(setlocale.B2C_SFMC_Locale_LanguageDependent__c) 
                       && (language.equalsIgnoreCase(setlocale.B2C_SFMC_Language__c))){
                        locale = setlocale.B2C_SFMC_Locale_LanguageDependent__c;
                       }else{
                           locale = setlocale.B2C_SFMC_Locale_Default__c;
                       }
                }
            }
        }
        return locale;
    }
}