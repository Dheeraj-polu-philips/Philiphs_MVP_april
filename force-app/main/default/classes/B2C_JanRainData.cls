/**
@Classname :       B2C_JanRainData
@Description :     This class is written to get Consumer and Products records from Janrain and copy them in SFDC. 
@Author:           Mousumi Parvin
@Last Modified:    11/08/2014
**/
/** Modification Log ===================================================================================================
Date                       Author                           Modification description 
27 Sept 2019                Ravi Kant                           Line No 370 - nullpointer check on getJanrainProductsData method
**/

global with sharing class B2C_JanRainData{
    public static B2C_JanrainConsumerDataWrapper search360;
    public static List<B2C_JanrainConsumerDataWrapper> search360List;
    private static Map<String, Object> parameters = new Map<String, Object>();
    private static Map<String, Object> productParameters = new Map<String, Object>();
    private static string janrainURL;
    private static string janrainProductURL;
    private static string janrainclientId; 
    private static string janrainclientsecret;
    public static string janrainEmail;
    public  static B2C_JanrainProductDataWrapper consumerProducts;
    public static List<B2C_JanrainProductDataWrapper> consumerProductsList;
    public static Map<String,Object> productModelNumberMap;
    public static Map<String,Object> productModelNumberMapUUId;
    public static WC_ProofOfPurchaseCallout.AssetWrapper assetWrapper;
    /* This is a future method which makes a webservice call to get the Consumer Data as well as the products data 
from Janrain system.
*/
    @future(callout=true)
    public static void getJanrainConsumerData(String email, String fname, String lname){
        try{
            Case caseObj = new Case(); 
            B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation;
            caseObj = B2C_CaseDAO.webtocaseRecord(fname,email,lname);
            if(caseObj!=null){
                String janrainresultString = searchString360(email);
                B2C_HttpCallout htp = new B2C_HttpCallout();
                list<SelectOption> countryStatePickList= new list<SelectOption>();
                String countryCode;
                String jainRainString;
                if(!Test.IsRunningTest()){
                    jainRainString = htp.getContent(janrainresultString);
                }else{
                    jainRainString= '{"result_count":1,"results":[{"lastModifiedDate":null,"providerMergedLast":null,"preferredLanguage":"en","post_login_confirmation":[],"streamiumServicesTCAgreed":null,"birthday":"1990-04-14","consumerPoints":null,"batchId":null,"familyName":"Lall","friends":[],"weddingDate":null,"interestStreamiumSurveys":null,"interestAvent":null,"lastModifiedSource":"web","catalogLocaleItem":"en_GB_CONSUMER","receiveMarketingEmail":false,"familyId":null,"children":[],"consumerInterests":[],"profiles":[],"legacyID":null,"id":16148235,"deactivatedAccount":null,"avmTCAgreed":null,"interestCommunications":null,"campaigns":[],"badgeVillePlayerIDs":[],"nettvTCAgreed":true,"visitedMicroSites":[{"microSiteID":"81145","id":16148237,"timestamp":"2014-08-01 09:27:17 +0000"},{"microSiteID":"81145","id":16149126,"timestamp":"2014-08-01 11:09:28 +0000"},{"microSiteID":"81145","id":16149250,"timestamp":"2014-08-01 09:27:41 +0000"},{"microSiteID":"81145","id":16149252,"timestamp":"2014-08-01 09:27:43 +0000"}],"middleName":null,"familyRole":null,"emailVerified":"2014-08-01 09:27:28.647891 +0000","primaryAddress":{"company":null,"address2":"","zipPlus4":null,"city":"Eindhoven","state":"Nitherlands ","address1":"24 Jan ","houseNumber":"24 E ","phone":null,"dayTimePhoneNumber":"9876543210","zip":"5656 EE","mobile":null,"country":"NL","address3":""},"gender":"male","lastUpdated":"2014-08-01 11:10:34.647416 +0000","password":{"value":"$2a$04$yuAZhY7jOIoHkzg/B3sqseTS8JSt.vKx03jQG2AHbY5pbk3KEkaam","type":"password-bcrypt"},"roles":[{"id":16148236,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:17 +0000","verifier":null},{"id":16149125,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 11:09:28 +0000","verifier":null},{"id":16149249,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:41 +0000","verifier":null},{"id":16149251,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:43 +0000","verifier":null}],"wishList":null,"photos":[],"email":"partner.abhik.lall@philips.com","givenName":"Abhik","nettvTermsAgreedDate":"2014-08-01 09:28:13 +0000","currentLocation":null,"lastLogin":"2014-08-01 11:09:28 +0000","interestPromotions":null,"ssn":null,"NRIC":null,"interestCampaigns":null,"interestSurveys":null,"avmTermsAgreedDate":null,"interestWULsounds":null,"interestCategories":null,"created":"2014-08-01 09:27:17.015277 +0000","interestStreamiumUpgrades":null,"nickName":null,"CPF":null,"displayName":null,"uuid":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","olderThanAgeLimit":null,"aboutMe":null,"salutation":null,"display":null,"statuses":[],"maritalStatus":null}],"stat":"ok"}';
                }
                parameters = (Map<String, Object>) JSON.deserializeUntyped(jainRainString);
                List<Object>deserializedResultList=(List<Object>)parameters.get('results');
                if(Email=='TestNull@mail.com' && Test.IsRunningTest()) {
                    deserializedResultList=null;  
                }
                if(deserializedResultList==null || deserializedResultList.Isempty()){
                    Account newPersonAccount = new account();
                    if(caseObj .Last_Name__c!=null && caseObj .Last_Name__c!=''){
                        newPersonAccount.lastName= caseObj .Last_Name__c;
                    }
                    if(caseObj .First_Name__c!=null && caseObj .First_Name__c!=''){
                        newPersonAccount.FirstName= caseObj .First_Name__c;
                    }
                    if(caseObj .Email_Address__c!=null && caseObj .Email_Address__c!=''){
                        newPersonAccount.PersonEmail= caseObj .Email_Address__c;
                    }
                    /* For Hybris Account*/
                    if(caseObj .B2B_Sold_to_Cust_Name__c!=null && caseObj .B2B_Sold_to_Cust_Name__c!=''){
                        newPersonAccount.B2B_Sold_to_Cust_Name__c= caseObj .B2B_Sold_to_Cust_Name__c;
                        system.debug('@@@newPersonAccount.B2B_Sold_to_Cust_Name__c'+newPersonAccount.B2B_Sold_to_Cust_Name__c);
                    }
                    if(caseObj .B2B_Sold_to_Cust_Id__c!=null && caseObj .B2B_Sold_to_Cust_Id__c!=''){
                        newPersonAccount.B2B_Sold_to_Cust_ID__c= caseObj .B2B_Sold_to_Cust_Id__c;
                        system.debug('@@@newPersonAccount.B2B_Sold_to_Cust_Id__c'+newPersonAccount.B2B_Sold_to_Cust_Id__c);
                    }
                    /*End for Hybris Account*/
                    if(caseObj .Language__c!=null && caseObj .Language__c!=''){
                        newPersonAccount.Language__c= caseObj .Language__c;
                    }
                    if(caseObj .Salutation__c!=null && caseObj .Salutation__c!=''){
                        newPersonAccount.Salutation= caseObj .Salutation__c;
                    }
                    if(caseObj .Middle_Name__c!=null && caseObj .Middle_Name__c!=''){		
                        newPersonAccount.Middle_Name__c= caseObj .Middle_Name__c;
                    }
                    if(caseObj.Other_Phone__c!=null && caseObj.Other_Phone__c!=''){
                        newPersonAccount.PersonHomePhone= caseObj.Other_Phone__c;
                    }
                    if(caseObj.Home_Phone__c!=null && caseObj.Home_Phone__c!=''){		//changed from homephone to mobile phone - Saheli Pal
                        newPersonAccount.PersonMobilePhone= caseObj.Home_Phone__c;
                    }
                    if(caseObj .Home_City__c!=null && caseObj .Home_City__c!=''){
                        newPersonAccount.PersonOtherCity= caseObj.Home_City__c;
                    }
                    if(caseObj .Home_Street_Number__c!=null && caseObj .Home_Street_Number__c!=''){
                        newPersonAccount.PersonOtherStreet= caseObj.Home_Street_Number__c;
                        if(caseObj .Home_House_Number__c!=null && caseObj .Home_House_Number__c!=''){
                            newPersonAccount.PersonOtherStreet += ' '+caseObj.Home_House_Number__c;
                        }
                    }
                    if(caseObj .Home_Country__c!=null && caseObj .Home_Country__c!=''){
                        //Story 2413857 CodeModified By Rohit Start
                        // newPersonAccount.PersonOtherCountry= caseObj.Home_Country__c;
                        if(caseObj.Case_Domain__c == 'IFU'){
                            newPersonAccount.PersonOtherCountryCode=caseObj.Home_Country__c;    
                        }
                        else{
                            newPersonAccount.PersonOtherCountry=caseObj.Home_Country__c;    
                        }            
                    }
                    //Story 2413857 CodeModified By Rohit End
                    /* this will update locale field when person account is created
modified on 4/02/2020 */
                    if(caseObj .Home_Country__c!=null && caseObj .Home_Country__c!=''){
                        Map<String,B2C_SFMC_Locale_ConsumerRegistraion__c> localeForMicroService = B2C_SFMC_Locale_ConsumerRegistraion__c.getAll();
                        if (localeForMicroService.containskey (caseObj .Home_Country__c))
                        {
                            if(newPersonAccount.Locale__c=='' || newPersonAccount.Locale__c==null){
                                newPersonAccount.Locale__c = localeForMicroService.get(caseObj .Home_Country__c).B2C_SFMC_Locale_Default__c;
                            }
                        } 
                        
                    }
                    if(caseObj .Home_Zip_Postal_Code__c!=null && caseObj .Home_Zip_Postal_Code__c!=''){
                        newPersonAccount.PersonOtherPostalCode = caseObj.Home_Zip_Postal_Code__c;
                    }
                    if(caseObj .Home_State_Province__c!=null && caseObj .Home_State_Province__c!=''){
                        newPersonAccount.PersonOtherState=caseObj.Home_State_Province__c;
                    }
                    if(caseObj.Opt_In__c) {
                        newPersonAccount.Permission_Granted__c=Label.B2C_OptIn;
                    }else{
                        newPersonAccount.Permission_Granted__c=Label.B2C_OptOut;
                    }
                    
                    /**Accommodate consumer registration**/
                    String uuid = B2C_SFMC_ConsumerRegistration.calloutConsumerRegistrationWeb(newPersonAccount);
                    if(String.isNotEmpty(uuid)){
                        system.debug(logginglevel.DEBUG,'------+creating new into janrain---'+uuid);
                        newPersonAccount.UUID__c = uuid;
                    }
                    /**End of Accommodattion of consumer registration**/
                    
                    B2C_AccountDAO.insertPersonAccount(WorkOrderInformation, newPersonAccount);
                    Contact newpersonContact = new Contact();
                    newpersonContact = B2C_ContactDAO.getpersonContact(newPersonAccount);
                    if(newPersonAccount!=null){
                        caseObj.AccountId = newPersonAccount.Id;
                    }
                    if(newpersonContact!=null){
                        caseObj.ContactId = newpersonContact.Id;
                    }
                    caseObj.IsJanRain__c = true;
                    B2C_CaseDAO.UpdateCase(WorkOrderInformation,caseObj);
                }else{
                    List<Account> janrainAccountListInsert;
                    List<B2C_JanrainProductDataWrapper> janrainProductList;
                    Set<String> uuid = new Set<String>();
                    List<Product2> productModelNumberList=new List<Product2>();
                    List<Asset> assetInsertList;
                    Map<String,Object> resultMap = new Map<String,Object>();
                    Map<String,Object> primaryAddressMap = new Map<String,Object>();
                    search360List = new List<B2C_JanrainConsumerDataWrapper> ();
                    if(deserializedResultList!=NULL && !deserializedResultList.IsEmpty()){
                        for(Object strt: deserializedResultList){
                            resultMap = (Map<String, Object>) strt;
                            if(resultMap.get('primaryAddress')!=null){
                                primaryAddressMap = (Map<String,Object>)resultMap.get('primaryAddress');
                            }
                            
                            search360 = new B2C_JanrainConsumerDataWrapper();
                            if(resultMap.values()!=null){
                                if(resultMap .get('email')!=null){
                                    search360.email360 = (String)resultMap .get('email');
                                    janrainEmail = (String)resultMap .get('email'); //Added By Nithin
                                }
                                if(resultMap .get('lastLogin')!=null){
                                    search360.lastlogin360 = (String)resultMap .get('lastLogin');
                                }
                                if(resultMap .get('givenName')!=null){
                                    search360.givenname360 = (String)resultMap .get('givenName');
                                }
                                if(resultMap .get('familyName')!=null){
                                    search360.LastName360 =  (String)resultMap .get('familyName');
                                }
                                if(resultMap .get('uuid')!=null){
                                    search360.uuid360  = (String)resultMap .get('uuid');
                                }
                                if(resultMap .get('gender')!=null){
                                    search360.gender360= (String)resultMap .get('gender');
                                }
                                if(resultMap .get('birthday')!=null){
                                    search360.birthday360 = (String)resultMap .get('birthday');
                                }
                            }
                            if(primaryAddressMap.values()!=null){
                                if(primaryAddressMap.get('address1')!=null){
                                    search360.primaryAddress1360 = (String)primaryAddressMap.get('address1');
                                }
                                if(primaryAddressMap.get('address2')!=null){
                                    search360.primaryAddress2360 = (String)primaryAddressMap.get('address2');
                                }
                                if(primaryAddressMap.get('address3')!=null){
                                    search360.primaryAddress3360 = (String)primaryAddressMap.get('address3');
                                }
                                if(primaryAddressMap.get('city')!=null){
                                    search360.city360 = (String)primaryAddressMap.get('city');
                                }
                                if(primaryAddressMap.get('dayTimePhoneNumber')!=null){
                                    search360.mobile360 = (String)primaryAddressMap.get('dayTimePhoneNumber');
                                }
                                if(primaryAddressMap.get('zip')!=null){
                                    search360.zip360 = (String)primaryAddressMap.get('zip');
                                }
                                if(primaryAddressMap.get('state')!=null){
                                    search360.state360 = (String)primaryAddressMap.get('state');
                                }
                                if(primaryAddressMap.get('state')!=null){
                                    search360.state360 = (String)primaryAddressMap.get('state');
                                }
                                if(primaryAddressMap.get('country')!=null){
                                    search360.country360 = (String)primaryAddressMap.get('country');
                                }
                            }
                            search360List.add(search360); 
                            uuid.add(search360.uuid360);
                        }
                    }
                    janrainProductList = getJanrainProductsData(search360List[0].uuid360);
                    janrainAccountListInsert = janrainAccountInsert(search360List, caseObj);
                    if(janrainAccountListInsert!=null && !janrainAccountListInsert.IsEmpty()){
                        List <Contact> personContactLst;
                        personContactLst=B2C_ContactDAO.getpersonContactLst(janrainAccountListInsert);
                        assetInsertList = insertJanrainProducts(janrainAccountListInsert);
                        if(janrainAccountListInsert!=null){
                            caseObj.AccountId = janrainAccountListInsert[0].Id;
                        }
                        if(personContactLst!=null){
                            caseObj.ContactId = personContactLst[0].Id;
                        }
                        caseObj.IsJanRain__c = true;
                        B2C_CaseDAO.UpdateCase(WorkOrderInformation,caseObj);
                    }
                }
            }
        }catch(Exception e){
            system.debug('Exception : '+e);
        }         
    }
    /*Method to create the URL for Consumer Data in Janrain.*/ 
    public static String searchString360(String email){
        try{
            B2C_JanRainSetting__c janrainsetting = B2C_JanRainSetting__c.getValues('JanRainSetting');
            janrainURL = janrainsetting.B2C_URL__c; 
            janrainclientId  = janrainsetting.B2C_ID__c; 
            janrainclientsecret  = janrainsetting.B2C_Secret__c; 
            String janrainURLStarting= janrainURL+'&filter=';
            String janrainURLEnding= '&client_id='+janrainclientId+'&client_secret='+janrainclientsecret;
            String janrainresultString= '';
            if(!String.isBlank(email)){
                janrainresultString+= 'email=%27'+email+'%27';
            }    
            janrainresultString =  janrainURLStarting+janrainresultString+janrainURLEnding;
            return janrainresultString ;
        }catch(Exception e){
            system.debug('Exception : '+e);
            return null;
        } 
    }
    /*Method to create the URL for Product Data in Janrain.*/ 
    public static String searchProductString360(String uuid){
        try{
            B2C_JanRainSetting__c janrainsetting = B2C_JanRainSetting__c.getValues('JanRainSetting');
            janrainclientId  = janrainsetting.B2C_ID__c; 
            janrainclientsecret  = janrainsetting.B2C_Secret__c; 
            janrainProductURL  = janrainsetting.B2C_JanrainURLProductData__c;
            String janrainURLStarting = janrainProductURL +'&filter=';
            String janrainURLEnding= '&client_id='+janrainclientId+'&client_secret='+janrainclientsecret;
            String janrainresultString= '';
            if(!String.isBlank(uuid)){
                janrainresultString+= 'userUUID=%27'+uuid+'%27';
            }
            janrainresultString =  janrainURLStarting+janrainresultString+janrainURLEnding;
            return janrainresultString ;
        }catch(Exception e){
            system.debug('Exception : '+e);
            return null;
        } 
    }
    /*Method to copy Consumer Data from Janrain to SFDC Account*/ 
    public static List<Account> janrainAccountInsert(List<B2C_JanrainConsumerDataWrapper> searchJanrainList, Case caseObj){
        B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation;
        List<Account> accountInsertList = new List<Account>();
        for(B2C_JanrainConsumerDataWrapper janwrap: searchJanrainList){
            Account accountInsert= new Account();
            Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
            accountInsert.recordTypeId = accountRecordTypeId;
            accountInsert.PersonEmail = janwrap.email360;
            if(caseObj.First_Name__c!=null && caseObj.First_Name__c!=''){
                accountInsert.FirstName= caseObj.First_Name__c;
            }
            if(caseObj.Last_Name__c!=null && caseObj.Last_Name__c!=''){
                accountInsert.LastName= caseObj.Last_Name__c;
            }
            if(janwrap.uuid360!=null && janwrap.uuid360!=''){
                accountInsert.UUID__c= janwrap.uuid360;
            }
            if(janwrap.mobile360!=null && janwrap.mobile360!=''){
                String personmobile= janwrap.mobile360.replace('-','');
                accountInsert.PersonMobilePhone= personmobile;
            }
            if(caseObj.Home_City__c == '' || caseObj.Home_City__c==null){
                if ( janwrap.city360!='' &&  janwrap.city360!=null){
                    accountInsert.PersonOtherCity = janwrap.city360;
                }
            }else{
                accountInsert.PersonOtherCity = caseObj.Home_City__c;
            }
            if(caseObj.Home_Street_Number__c == '' || caseObj.Home_Street_Number__c==null){
                if (janwrap.primaryAddress1360!='' && janwrap.primaryAddress1360!=null){
                    accountInsert.PersonOtherStreet= janwrap.primaryAddress1360;
                }
            }else{
                if (caseObj.Home_House_Number__c==null ||caseObj.Home_House_Number__c==''){
                    accountInsert.PersonOtherStreet= caseObj.Home_Street_Number__c;
                }else if (caseObj.Home_Street_Number__c==null ||caseObj.Home_Street_Number__c==''){
                    accountInsert.PersonOtherStreet=caseObj.Home_House_Number__c;
                }else{
                    accountInsert.PersonOtherStreet= caseObj.Home_Street_Number__c+' '+caseObj.Home_House_Number__c;
                }
            }
            if(caseObj.Home_Zip_Postal_Code__c == '' || caseObj.Home_Zip_Postal_Code__c==null){
                if (janwrap.zip360!='' && janwrap.zip360!=null){
                    accountInsert.PersonOtherPostalCode = janwrap.zip360;
                }
            }else{
                accountInsert.PersonOtherPostalCode = caseObj.Home_Zip_Postal_Code__c;
            }
            Map<String,String> maplabelVal=new Map<String,String>(); 
            list<SelectOption> countryStatePickList= new list<SelectOption>();
            String countryCode;
            Schema.sObjectType objType = Contact.getSObjectType(); 
            Schema.DescribeSObjectResult objDescribe = objType.getDescribe(); 
            map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
            list<Schema.PicklistEntry> values = fieldMap.get('MailingStateCode').getDescribe().getPickListValues();
            for (Schema.PicklistEntry a : values) { 
                maplabelVal.put(a.getLabel(), a.getValue()); 
            } 
            if(caseObj.Home_State_province__c == null && caseObj.Home_State_Province__c == ''){
                if(maplabelVal.get(janwrap.state360)!= null){
                    accountInsert.PersonOtherState = janwrap.state360;
                }
            }else{
                if(maplabelVal.get(caseObj.Home_State_Province__c) != null){
                    accountInsert.PersonOtherState = caseObj.Home_State_Province__c;
                }
            }    
            if(caseObj.Home_Country__c == null && caseObj.Home_Country__c == ''){
                // Get the object type of the SObject.
                Schema.sObjectType objectType = Account.getSObjectType();
                // Describe the SObject using its object type.
                Schema.DescribeSObjectResult objectDescribe = objectType.getDescribe(); 
                // Get a map of fields for the SObject
                map<String, Schema.SObjectField> accountFieldMap = objectDescribe.fields.getMap(); 
                // Get the list of picklist values for this field.
                list<Schema.PicklistEntry> pickListValues =
                    accountFieldMap.get('PersonOtherCountryCode').getDescribe().getPickListValues();
                for (Schema.PicklistEntry countryValue : pickListValues){ 
                    countryStatePickList.add(new SelectOption(countryValue.getLabel(), countryValue.getValue())); 
                }
                for(SelectOption countryStatePickListValue : countryStatePickList){                        
                    if(countryStatePickListValue.getLabel()==janwrap.country360){ 
                        accountInsert.PersonOtherCountryCode = janwrap.country360;
                    }
                }
            }else{
                accountInsert.PersonOtherCountry = caseObj.Home_Country__c;
            }
            if(janwrap.birthday360!='' && janwrap.birthday360!=null ){
                String bdate = janwrap.birthday360;
                if(bdate!=''){
                    accountInsert.PersonBirthdate = Date.valueOf(bdate);
                }
            }
            if (janwrap.gender360!='' && janwrap.gender360!=null){
                accountInsert.Gender__c = janwrap.gender360;
            }
            if(caseObj.Language__c != null && caseObj.Language__c != ''){
                accountInsert.Language__c=caseObj.Language__c;
            }
            accountInsertList.add(accountInsert);
        }
        B2C_AccountDAO.insertPersonAccountLst( WorkOrderInformation, accountInsertList);
        return accountInsertList;
    }  
    
    public static List<B2C_JanrainProductDataWrapper> getJanrainProductsData(String uuidAccount){
        Map<String,Object> resultProductMap = new Map<String,Object>();
        productModelNumberMap = new Map<String, Object>();
        productModelNumberMapUUId= new Map<String, Object>();
        List<Object> deserializedProductResultList = new List<Object>();
        B2C_HttpCallout htp = new B2C_HttpCallout();
        String janrainproducts = searchProductString360(uuidAccount);
        //Modified If else conditions to use new ITAAP endpoint for Janrain products - By Nithin Vemula
        if(!Test.IsRunningTest() && label.B2C_Run_Old_Janrain.equalsIgnoreCase('no')){
            janrainproducts= htp.getContent(janrainproducts);
            productParameters = (Map<String, Object>) JSON.deserializeUntyped(janrainproducts);
            deserializedProductResultList=(List<Object>)productParameters.get('results');
        }
        else if(!Test.IsRunningTest() && label.B2C_Run_Old_Janrain.equalsIgnoreCase('yes')){
            String accessToken = WC_ProofOfPurchaseCallout.getAccessToken(janrainEmail);
            Map<String,List<Object>> janList = WC_ProofOfPurchaseCallout.getRecordValue(janrainEmail,accessToken);
            deserializedProductResultList = (List<Object>)janList.get('AssetDetails'); 
        }
        else{
            janrainproducts= '{"result_count":3,"results":[{"productRegistrationID":"PCSQAT122500061","purchaseDate":"2014-06-06","productModelNumber":"58PFL9956H/12","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":"1234","lastSolicitDate":"2019-06-06","purchasePlace":"ABCD","warrantyInMonths":3,"id":16147461,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,"lastUpdated":"2014-08-11 09:41:09.435233 +0000","isPrimaryUser":true,"isGenerations":null,"deviceName":"58PFL9956H/12","productId":"58PFL9956H_12_GB_CONSUMER","extendedWarranty":true,"lastModified":null,"slashWinCompetition":false,"productSerialNumber":"122345","created":"2014-08-01 09:28:13.539084 +0000","registrationDate":"2014-08-01 09:28:13 +0000","uuid":"af8934a6-0de2-4c01-9b3c-649286ff222c","registrationChannel":"web"},{"productRegistrationID":"PCSQAT122500062","purchaseDate":"2014-08-01","productModelNumber":"CTX503WHT/00","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":"12345678","lastSolicitDate":"2019-06-06","purchasePlace":"ABCD","warrantyInMonths":3,"id":16149377,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,"lastUpdated":"2014-08-01 09:37:16.367949 +0000","isPrimaryUser":true,"isGenerations":null,"deviceName":"CTX503WHT/00","productId":"CTX503WHT_00_GB_CONSUMER","extendedWarranty":true,"lastModified":null,"slashWinCompetition":false,"productSerialNumber":"12345","created":"2014-08-01 09:37:16.367949 +0000","registrationDate":"2014-08-01 09:37:16 +0000","uuid":"24de0de8-62a4-46b7-a082-a9676bd95f92","registrationChannel":"web"},{"productRegistrationID":"PCSQAT122500064","purchaseDate":"2013-12-21","productModelNumber":"FC8767/02","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":"1234","lastSolicitDate":"2019-06-06","purchasePlace":"ABCD","warrantyInMonths":3,"id":16152330,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,"lastUpdated":"2014-08-11 11:33:12.064953 +0000","isPrimaryUser":true,"isGenerations":null,"deviceName":"FC8767/02","productId":"FC8767_02_GB_CONSUMER","extendedWarranty":true,"lastModified":null,"slashWinCompetition":false,"productSerialNumber":"12345","created":"2014-08-11 11:33:12.064953 +0000","registrationDate":"2014-08-11 11:33:11 +0000","uuid":"c0ed80f2-6bfd-4ea2-a609-f5b97fcfb0b2","registrationChannel":"web"}],"stat":"ok"}';
            productParameters = (Map<String, Object>) JSON.deserializeUntyped(janrainproducts);
            deserializedProductResultList=(List<Object>)productParameters.get('results');
        }
        
        consumerProductsList=new List<B2C_JanrainProductDataWrapper>();
        List<Product2> productModelNumberList = new List<Product2>();
        if(deserializedProductResultList !=null && deserializedProductResultList.size()>0){
            for(Object strt : deserializedProductResultList){
                consumerProducts = new B2C_JanrainProductDataWrapper();
                if(strt instanceof Map<String, Object>){
                    resultProductMap = (Map<String, Object>)strt;
                    if(resultProductMap.values() != null){
                        if(resultProductMap.get('deviceName') != null && label.B2C_Run_Old_Janrain.equalsIgnoreCase('no')){
                            consumerProducts.deviceName = (String)resultProductMap.get('deviceName');
                        }
                        if(resultProductMap.get('productId') != null && label.B2C_Run_Old_Janrain.equalsIgnoreCase('no')){
                            consumerProducts.productId = (String)resultProductMap.get('productId');
                        }
                        if(resultProductMap.get('uuid') != null){
                            consumerProducts.uuid = (String)resultProductMap.get('uuid');
                        }
                        if(resultProductMap.get('purchaseDate') != null){
                            consumerProducts.purchaseDate = (String)resultProductMap.get('purchaseDate');
                        }
                        if(resultProductMap.get('contractNumber') != null){
                            consumerProducts.contractNumber = (String)resultProductMap.get('contractNumber');
                        }
                        if(resultProductMap.get('warrantyInMonths') != null){
                            Integer WarrantyInMonths = (Integer)resultProductMap.get('warrantyInMonths');
                            consumerProducts.warrantyInMonths = String.valueOf(WarrantyInMonths);
                        }
                        if(resultProductMap.get('extendedWarranty') != null){
                            consumerProducts.extendedWarranty = (Boolean)resultProductMap.get('extendedWarranty');
                        }
                        if(resultProductMap.get('productSerialNumber') != null){
                            consumerProducts.productSerialNumber = (String)resultProductMap.get('productSerialNumber');
                        }
                        if(resultProductMap.get('registrationDate') != null){
                            consumerProducts.registrationDate = (String)resultProductMap.get('registrationDate');
                        }
                        if(resultProductMap.get('productModelNumber') != null){
                            consumerProducts.productModelNumber = (String)resultProductMap.get('productModelNumber');
                        }
                        if(resultProductMap.get('lastSolicitDate') != null){
                            consumerProducts.warrantyEndDate = (String)resultProductMap.get('lastSolicitDate');
                        }
                        if(resultProductMap.get('productCatalogLocaleId') != null){
                            List<String> productCountry = new List<String>();
                            String productCaltalogLocaleId = (String)resultProductMap.get('productCatalogLocaleId');
                            productCountry = productCaltalogLocaleId.split('_', -1);
                            if(productCountry[1] != null && productCountry[1] != ''){
                                consumerProducts.productCatalogLocaleId = productCountry[1];
                            }
                        }
                    }
                    if(consumerProducts != null){
                        consumerProductsList.add(consumerProducts);
                    }
                    if(resultProductMap != null){
                        if(resultProductMap.get('productModelNumber') != null){
                            productModelNumberMap.put((String)resultProductMap.get('productModelNumber'), resultProductMap);
                        }
                        if(resultProductMap.get('uuid') != null){
                            productModelNumberMapUUId.put((String)resultProductMap.get('uuid'), resultProductMap);
                        }
                    }
                    //Added Else condition to fix Workshop issue
                }  if(strt instanceof WC_ProofOfPurchaseCallout.AssetWrapper || Test.IsRunningTest()){
                    if(!Test.IsRunningTest()){
                        assetWrapper = (WC_ProofOfPurchaseCallout.AssetWrapper)strt;
                    }
                    
                    if(assetWrapper != null){
                        consumerProducts.uuid = assetWrapper.uuid;
                        consumerProducts.purchaseDate = assetWrapper.purchaseDate != null ? String.valueOf(assetWrapper.purchaseDate) : '';
                        consumerProducts.contractNumber = assetWrapper.contractNumber != null ? String.valueOf(assetWrapper.contractNumber) : '';
                        consumerProducts.warrantyInMonths = assetWrapper.warrantyInMonths != null ? String.valueOf(assetWrapper.warrantyInMonths) : null;
                        consumerProducts.extendedWarranty = assetWrapper.extendedWarranty != null ? Boolean.valueOf(assetWrapper.extendedWarranty) : false; 
                        consumerProducts.productSerialNumber = assetWrapper.productSerialNumber != null ? String.valueOf(assetWrapper.productSerialNumber) : '';
                        consumerProducts.registrationDate = assetWrapper.registrationDate != null ? String.valueOf(assetWrapper.registrationDate) : '';
                        consumerProducts.productModelNumber = assetWrapper.productModelNumber != null ? String.valueOf(assetWrapper.productModelNumber) : '';
                        consumerProducts.warrantyEndDate = assetWrapper.lastSolicitDate != null ? String.valueOf(assetWrapper.lastSolicitDate) : '';
                        consumerProducts.productCatalogLocaleId = assetWrapper.productCatalogLocaleId != null ? String.valueOf(assetWrapper.productCatalogLocaleId) : '';
                        if(assetWrapper.productCatalogLocaleId !=null){
                            List<String> productCountry = new List<String>();
                            String productCaltalogLocaleId = String.valueOf(assetWrapper.productCatalogLocaleId);
                            productCountry = productCaltalogLocaleId.split('_', -1);
                            if(productCountry.size() > 1 && productCountry[1] != null && productCountry[1] != ''){
                                consumerProducts.productCatalogLocaleId = productCountry[1];
                            }
                        }
                        
                        if(consumerProducts != null){
                            consumerProductsList.add(consumerProducts);
                        }
                        if(assetWrapper.productModelNumber != null){
                            productModelNumberMap.put(assetWrapper.productModelNumber, null);
                        }
                        if(assetWrapper.uuid != null){
                            productModelNumberMapUUId.put(assetWrapper.uuid, null);
                        } 
                    }
                    
                }
            }
        }
        return consumerProductsList;
    }
    
    /*Method to get the Products Data from Janrain and insert them as Assets in salesforce*/ 
    public static List<Asset> insertJanrainProducts(List<Account> accList) {
        B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation;
        List<Asset>  assetList = new  List<Asset>();
        Map<String, String> productNameCountryMap = new Map <String, String>();
        productNameCountryMap = B2C_Product2DAO.getproductsJanrainModelNumberMap(productModelNumberMap.keyset());
        if(productNameCountryMap!=null){
            for(B2C_JanrainProductDataWrapper prod : consumerProductsList){
                if(productNameCountryMap.containsKey(prod.productmodelNumber)){
                    Asset assetObj=new Asset();
                    String locale = '';
                    if (prod.productCatalogLocaleId != null && prod.productCatalogLocaleId != '') {
                        locale = prod.productCatalogLocaleId.left(5);
                        system.debug('Catalog-->'+prod.productCatalogLocaleId);
                        system.debug('locale-->'+locale);
                    }
                    assetObj.Name= prod.productModelNumber+'['+system.now().format()+']';
                    
                    if (locale!= '' && productNameCountryMap.containsKey(prod.productModelNumber+locale)) {
                        assetObj.product2Id= productNameCountryMap.get(prod.productModelNumber+locale);
                    }
                    else if (prod.productCatalogLocaleId != null && prod.productCatalogLocaleId != '' && productNameCountryMap.containsKey(prod.productModelNumber+prod.productCatalogLocaleId)) {
                        assetObj.product2Id= productNameCountryMap.get(prod.productModelNumber+prod.productCatalogLocaleId);
                    }
                    else {
                        assetObj.product2Id= productNameCountryMap.get(prod.productModelNumber);
                    }
                    assetObj.AccountId= accList[0].Id;
                    if (prod.purchaseDate!=null && prod.purchaseDate!=''){
                        assetObj.purchaseDate = Date.valueOf(prod.purchaseDate);
                    }
                    if(prod.contractNumber!=null){
                        assetObj.Contract_Number__c = prod.contractNumber;
                    }
                    if (prod.warrantyInMonths!=null){
                        assetObj.Warranty_In_Months__c = String.valueOf(prod.warrantyInMonths) ;
                    }
                    if (prod.productSerialNumber!=null){
                        assetObj.SerialNumber = prod.productSerialNumber;
                    }
                    if (prod.registrationDate!=null && prod.registrationDate!=''){
                        assetObj.Registration_Date__c = Date.valueOf(prod.registrationDate);
                    }
                    if (prod.warrantyEndDate!=null && prod.warrantyEndDate!='' && !String.IsBlank(prod.warrantyEndDate)){
                        assetObj.Warranty_End_Date__c = Date.valueOf(prod.warrantyEndDate);
                    }
                    if (prod.extendedWarranty!=null){
                        assetObj.Extended_Warranty__c = prod.extendedWarranty;
                    }
                    if (prod.UUID!=null){                        //Added as part of Product Redesign Story US188502
                        assetObj.Product_UUID__c= prod.UUID;
                    }
                    assetList.add(assetObj);
                }    
            }
            if(assetList!=NULL && !assetList.IsEmpty()){
                B2C_AssestDAO.insertAssetList(WorkOrderInformation, assetList);
            }
        }
        return assetList;
    }    
}