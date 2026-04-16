public without sharing class B2C_SFMC_ProductRegistration {
    public static Boolean accountUpdateNeeded = false;
    public static Boolean isProductRegistrationCalled = false;
    @future(callout=true)
    public static void updateProductUUIDonAsset(String assetId){
        
        Asset a = assetRecord(assetId);
        if(a !=null && (a.Account.UUID__c!= null && a.Account.UUID__c !='')){
           prodcutRegistration(a);
        }
        //added to fix sfmc issue when account uuid is not available
        if(String.isNotEmpty(a.Account.PersonOtherCountry) && 
           B2C_SFMC_ConsumerRegistration.validateCounrty(a.Account.PersonOtherCountry)){
            if(a != null && (a.Account.UUID__c == null || a.Account.UUID__c == '')){
                B2C_SFMC_JanRainResponseParser janrainData =B2C_SFMC_ConsumerRegistration.janrainCallout(a.Account.PersonEmail);
                if(janrainData !=null && (janrainData.result != null && janrainData.stat=='ok')){
                    a.Account.UUID__c = janRainData.result.uuid;
                    //added janRainData.result.consentRecords.size() > 0 by Nithin Vemula on 28/05/2024 as part of US-3179814 
                    if(janRainData.result.consentRecords !=null  && janRainData.result.consentRecords.size() > 0 && janRainData.result.consentRecords[0].doubleOptInStatus != null)// US 2596079
                    {        
                        a.Account.Double_Opt_In_Status_Janrain__c = janRainData.result.consentRecords[0].doubleOptInStatus;
                    }
                    if((a.Account.Locale__c == null || a.Account.Locale__c =='') && (janRainData.result.locale != null || janRainData.result.locale !=''))
                    {
                        a.Account.Locale__c = janRainData.result.locale;
                    }
                    accountUpdateNeeded =true;
                }
                else{
                    if(a.Account.PersonEmail!='' && a.Account.PersonEmail!=Null ){
                        a.Account.UUID__c = B2C_SFMC_ConsumerRegistration.calloutConsumerRegistrationWeb(a.Account); 
                        if(a.Account.Locale__c == null || a.Account.Locale__c =='')
                        {
                            a.Account.Locale__c = B2C_SFMC_LocaleGenerator.getLocaleForConsumerRegistration(a.Account.PersonOtherCountry,a.Account.Language__c);
                        }
                        accountUpdateNeeded = true;
                    }
                }
            }
            if(a.Account.UUID__c!= null && a.Account.UUID__c !='' && a != null){
                prodcutRegistration(a);
            }
        }
    }
    public static void prodcutRegistration(Asset a){
        if(String.isNotEmpty(a.Account.PersonOtherCountry) && 
           B2C_SFMC_ConsumerRegistration.validateCounrty(a.Account.PersonOtherCountry)){
            calloutNewProductRegistration(a);
        }
    }
    public static void calloutNewProductRegistration(Asset a){
        try{
            B2C_SFMC_ProductRegistrationCallout response = new B2C_SFMC_ProductRegistrationCallout();
            response.newRegistration = B2C_SFMC_ProductRegistrationCallout.newRegistration(a);
            if(response.newRegistration !=null && response.newRegistration.productUuid !=null){
                system.debug('new asset'+response.newRegistration);
                system.debug('productUuid'+response.newRegistration.productUuid); // US 2596079 :
                a.Product_UUID__c = response.newRegistration.productUuid;
                update a;
                }
                if(accountUpdateNeeded == true){
                    update a.Account;
                }
        }catch(CalloutException e){}
        
    }
    public static Asset assetRecord(String assetId){
        Asset a;
        try{
            a = [Select id,Account.UUID__c,Account.PersonOtherCountry,Account.Locale__c,
                 Account.PersonOtherCountryCode,Account.Language__c,Account.FirstName, Account.LastName, Account.Permission_Granted__c,
                 Account.PersonOtherStreet,Account.PersonOtherCity,Account.PersonOtherState,Account.PersonOtherPostalCode,
                 Account.Gender__c,Account.PersonContactId,Account.Id,Account.PersonEmail,
                 Product2.Name,Product2.Category__c,Product2.LocaleId__r.Name,Product2.Sector__c,
                 PurchaseDate,SerialNumber,Product_UUID__c
                 from Asset where id=:assetId limit 1];
        }catch(DMLException e){}
        return a;
    }
}