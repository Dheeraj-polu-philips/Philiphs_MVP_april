global with sharing class B2C_OneContactJanRainSearch {
    public static B2C_JanrainConsumerDataWrapper search360;
    public static List<B2C_JanrainConsumerDataWrapper> search360List;
    private static Map<String, Object> parameters = new Map<String, Object>();
    private static Map<String, Object> productParameters = new Map<String, Object>();
    private static string janrainURL;
    private static string janrainProductURL;
    private static string janrainclientId; 
    private static string janrainclientsecret;
    public  static B2C_JanrainProductDataWrapper consumerProducts;
    public static List<B2C_JanrainProductDataWrapper> consumerProductsList;
    private static Map<String,Object> productModelNumberMap;
    Public static Map<String,Object> resultMap = new Map<String,Object>();
    
    
      public static list<account> searchJanrain(string chatEmailId) {
      search360List= new List<B2C_JanrainConsumerDataWrapper>();
      Map<String,Object> primaryAddressMap = new Map<String,Object>();
      Set<String> uuid = new Set<String>();
                String janrainresultString = B2C_JanRainData.searchString360(chatEmailId);
                B2C_HttpCallout htp = new B2C_HttpCallout();
                String jainRainString;
                if(!Test.IsRunningTest()) {
                   jainRainString = htp.getContent(janrainresultString);
                }else {
                   jainRainString= '{"result_count":1,"results":[{"lastModifiedDate":null,"providerMergedLast":null,"preferredLanguage":"en","post_login_confirmation":[],"streamiumServicesTCAgreed":null,"birthday":"1990-04-14","consumerPoints":null,"batchId":null,"familyName":"Lall","friends":[],"weddingDate":null,"interestStreamiumSurveys":null,"interestAvent":null,"lastModifiedSource":"web","catalogLocaleItem":"en_GB_CONSUMER","receiveMarketingEmail":false,"familyId":null,"children":[],"consumerInterests":[],"profiles":[],"legacyID":null,"id":16148235,"deactivatedAccount":null,"avmTCAgreed":null,"interestCommunications":null,"campaigns":[],"badgeVillePlayerIDs":[],"nettvTCAgreed":true,"visitedMicroSites":[{"microSiteID":"81145","id":16148237,"timestamp":"2014-08-01 09:27:17 +0000"},{"microSiteID":"81145","id":16149126,"timestamp":"2014-08-01 11:09:28 +0000"},{"microSiteID":"81145","id":16149250,"timestamp":"2014-08-01 09:27:41 +0000"},{"microSiteID":"81145","id":16149252,"timestamp":"2014-08-01 09:27:43 +0000"}],"middleName":null,"familyRole":null,"emailVerified":"2014-08-01 09:27:28.647891 +0000","primaryAddress":{"company":null,"address2":"","zipPlus4":null,"city":"Bangalore","state":"Karnataka","address1":"24 Jan ","houseNumber":"24 E ","phone":null,"dayTimePhoneNumber":null,"zip":"5656 EE","mobile":null,"country":"India","address3":""},"gender":"male","lastUpdated":"2014-08-01 11:10:34.647416 +0000","password":{"value":"$2a$04$yuAZhY7jOIoHkzg/B3sqseTS8JSt.vKx03jQG2AHbY5pbk3KEkaam","type":"password-bcrypt"},"roles":[{"id":16148236,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:17 +0000","verifier":null},{"id":16149125,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 11:09:28 +0000","verifier":null},{"id":16149249,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:41 +0000","verifier":null},{"id":16149251,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:43 +0000","verifier":null}],"wishList":null,"photos":[],"email":"partner.abhik.lall@philips.com","givenName":"Abhik","nettvTermsAgreedDate":"2014-08-01 09:28:13 +0000","currentLocation":null,"lastLogin":"2014-08-01 11:09:28 +0000","interestPromotions":null,"ssn":null,"NRIC":null,"interestCampaigns":null,"interestSurveys":null,"avmTermsAgreedDate":null,"interestWULsounds":null,"interestCategories":null,"created":"2014-08-01 09:27:17.015277 +0000","interestStreamiumUpgrades":null,"nickName":null,"CPF":null,"displayName":null,"uuid":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","olderThanAgeLimit":null,"aboutMe":null,"salutation":null,"display":null,"statuses":[],"maritalStatus":null}],"stat":"ok"}';
               }
                parameters = (Map<String, Object>) JSON.deserializeUntyped(jainRainString);
                List<Object>deserializedResultList=(List<Object>)parameters.get('results');
                if(deserializedResultList!=null && !deserializedResultList.Isempty()){
                 for(Object strt: deserializedResultList){
                            resultMap = (Map<String, Object>) strt;
                            if(resultMap.get('primaryAddress')!=null){
                                primaryAddressMap = (Map<String,Object>)resultMap.get('primaryAddress');
                            }
                          
                            search360 = new B2C_JanrainConsumerDataWrapper();
                            if(resultMap .get('email')!=null){
                                search360.email360 = (String)resultMap .get('email');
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
                            search360List.add(search360); 
                            uuid.add(search360.uuid360);
                        }
                return janrainAccountInsert(search360List);
                }else {
                return null;
                }
        }
        
        /*Method to copy Consumer Data from Janrain to SFDC Account*/ 
    public static List<Account> janrainAccountInsert(List<B2C_JanrainConsumerDataWrapper> searchJanrainList){
        List<Account> accountInsertList = new List<Account>();
        Map<String,String> stateCodeCheck=new Map<String,String>(); 
        Map<String,String> countryCodeCheck= new Map<String,String>();
        Schema.sObjectType objType = Account.getSObjectType(); 
        Schema.DescribeSObjectResult objDescribe = objType.getDescribe(); 
        map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
        list<Schema.PicklistEntry> values = fieldMap.get('PersonOtherstateCode').getDescribe().getPickListValues();
        list<Schema.PicklistEntry> pickListValues = fieldMap.get('PersonOtherCountryCode').getDescribe().getPickListValues();
                for (Schema.PicklistEntry countryValue : pickListValues){ 
                        countryCodeCheck.put(countryValue.getLabel(), countryValue.getValue()); 
                }
             
             for (Schema.PicklistEntry a : values) { 
                  stateCodeCheck.put(a.getLabel(), a.getValue()); 
             } 
        
        for(B2C_JanrainConsumerDataWrapper janwrap: searchJanrainList) {
            Account accountInsert= new Account();
            accountInsert.PersonEmail = janwrap.email360;
            if(janwrap.givenname360!=null && janwrap.givenname360!='') {
                accountInsert.FirstName= janwrap.givenname360;
            }
            if(janwrap.LastName360!=null && janwrap.LastName360!='') {
                accountInsert.LastName = janwrap.LastName360;
            }
            if(janwrap.uuid360!=null && janwrap.uuid360!='') {
                accountInsert.UUID__c= janwrap.uuid360;
            }
            if(janwrap.mobile360!=null && janwrap.mobile360!='') {
                String personmobile= janwrap.mobile360.replace('-',null);
                accountInsert.PersonMobilePhone= personmobile;
            }
            if(janwrap.city360 != null && janwrap.city360!=''){
                accountInsert.PersonOtherCity = janwrap.city360;
            }
            if(janwrap.primaryAddress1360!= null && janwrap.primaryAddress1360!=''){
                accountInsert.PersonOtherStreet= janwrap.primaryAddress1360;
            }
            if(janwrap.zip360 != null && janwrap.zip360!=''){
                accountInsert.PersonOtherPostalCode = janwrap.zip360;
            }
            if(janwrap.state360 != null && janwrap.state360 != ''){
                if(stateCodeCheck.get(janwrap.state360)!= null) {
                    accountInsert.PersonOtherState = janwrap.state360;
                }
            }
            if(janwrap.country360 != null && janwrap.country360 != ''){
                if(countryCodeCheck.get(janwrap.country360)!= null) {
                    accountInsert.PersonOtherState = janwrap.country360;
                }
            }
            if(janwrap.birthday360!=null && janwrap.birthday360!=''){
                String bdate = janwrap.birthday360;
                if(bdate!=null){
                    accountInsert.PersonBirthdate = Date.valueOf(bdate);
                }
            }
            if(janwrap.gender360!=null && janwrap.gender360!=''){
                accountInsert.Gender__c = janwrap.gender360;
            }
            accountInsertList.add(accountInsert);  
            }
        	B2C_JanRainData.janrainEmail = accountInsertList[0].PersonEmail; //Added By Nithin for ITAAP
            B2C_JanRainData.getJanrainProductsData(accountInsertList[0].UUID__c);           
             accountInsertList=B2C_OneContact_AccountDAO.insertPersonAccountList(accountInsertList);
             B2C_JanRainData.insertJanrainProducts(accountInsertList);
             return accountInsertList;
            }
}