/**
@Classname :       WC_JanRainData
@Description :     This class is written to get Consumer and Products records from Janrain and copy them in SFDC. 
@Author:           Mayank Agarwal
@Last Modified:    22/08/2024
**/
/** Modification Log ===================================================================================================
   Date                       Author                           Modification description 

**/

global with sharing class WC_JanRainData{
    public  static B2C_JanrainConsumerDataWrapper search360;
    public  static List<B2C_JanrainConsumerDataWrapper> search360List;
    private static Map<String, Object> parameters = new Map<String, Object>();
    private static Map<String, Object> productParameters = new Map<String, Object>();
    private static string janrainURL;
    private static string janrainProductURL;
    private static string janrainclientId; 
    private static string janrainclientsecret;
    public  static B2C_JanrainProductDataWrapper consumerProducts;
    public  static List<B2C_JanrainProductDataWrapper> consumerProductsList;
    private static Map<String,Object> productModelNumberMap;
    private static Map<String,Object> productModelNumberMapUUId;
    private static Integer resultCount;
    public static string preScreening ='Pre-Screening';
    /* This is a future method which makes a webservice call to get the Consumer Data as well as the products data 
       from Janrain system.
    */
    
    @AuraEnabled
    public static B2C_JanrainProductDataWrapper invokeJanRainFromUI(String email, String productName){
        List<B2C_JanrainProductDataWrapper> returnedProducts = getJanrainConsumerData(email);
        B2C_JanrainProductDataWrapper filteredRecord = new B2C_JanrainProductDataWrapper();
        boolean productfound = false;
        
        if(resultCount != 0 && resultCount != null && !returnedProducts.isEmpty()){
            for(B2C_JanrainProductDataWrapper product : returnedProducts){
                if(product.productModelNumber == productName){
                    filteredRecord = product;
                    productfound = true;
                    if (filteredRecord.extendedWarranty) {
                        filteredRecord.statusCode = 'YES';
                        break;
                    }
                }
            }
        }
        if(productfound == false){
            filteredRecord.statusCode = 'NP';
        }
        if(resultCount == 0){
            filteredRecord.statusCode = 'NA';
        }
        
        return filteredRecord;
    }
    @InvocableMethod(label='Run_Janrain')
    public static void invokeJanRainFromFuture(List<wc_Claim__c> claim){
        wc_Claim__c objClaim = new wc_Claim__c();
        for(wc_Claim__c rec : claim){
            objClaim = rec;
        }
        try{
            boolean productfound = false;
            String productName = [SELECT Id,Name FROM Master_Product__c WHERE Id =: objClaim.WC_Product_Model__c].Name;
            
            List<B2C_JanrainProductDataWrapper> returnedProducts = getJanrainConsumerData(objClaim.WC_Consumer_EmailAddr__c);
            
            if(resultCount != 0){
                for(B2C_JanrainProductDataWrapper product : returnedProducts){
                    if(product.productModelNumber == productName){
                        productfound = true;
                        if (product.extendedWarranty) {
                            objClaim.WC_Has_Extended_Warranty__c = product.extendedWarranty ;
                            objClaim.WC_Extended_Warranty_Date__c = Date.valueOf(product.warrantyEndDate);
                            break;
                        }
                    }
                }
            }
            objClaim.WC_Interim_Status__c = 'Janrain Completed';
            update objClaim;
        }catch(Exception ex){
            WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_JanRainData',ex,'Janrain',objClaim.Id,'Janrain');
            objClaim.wc_Status__c='Wait';
            objClaim.WC_Interim_Status__c = 'Janrain Completed';
			objClaim.WC_CalloutError__c=ex.getMessage(); // Added for Storing exception message on Claim Record
            update(objClaim);
        }
        

    }
    //@future(callout=true) --> commented to test claim extented warranty by Thanusha Malave
    //@AuraEnabled
    public static List<B2C_JanrainProductDataWrapper> getJanrainConsumerData(String email){
        List<B2C_JanrainProductDataWrapper> janrainProductList;
        try{
            String janrainresultString = searchString360(email);
            B2C_HttpCallout htp = new B2C_HttpCallout();
            String jainRainString;
            if(!Test.IsRunningTest()){
               jainRainString = htp.getContent(janrainresultString);
            }else{
               jainRainString= '{"result_count":1,"results":[{"lastModifiedDate":null,"providerMergedLast":null,"preferredLanguage":"en","post_login_confirmation":[],"streamiumServicesTCAgreed":null,"birthday":"1990-04-14","consumerPoints":null,"batchId":null,"familyName":"Lall","friends":[],"weddingDate":null,"interestStreamiumSurveys":null,"interestAvent":null,"lastModifiedSource":"web","catalogLocaleItem":"en_GB_CONSUMER","receiveMarketingEmail":false,"familyId":null,"children":[],"consumerInterests":[],"profiles":[],"legacyID":null,"id":16148235,"deactivatedAccount":null,"avmTCAgreed":null,"interestCommunications":null,"campaigns":[],"badgeVillePlayerIDs":[],"nettvTCAgreed":true,"visitedMicroSites":[{"microSiteID":"81145","id":16148237,"timestamp":"2014-08-01 09:27:17 +0000"},{"microSiteID":"81145","id":16149126,"timestamp":"2014-08-01 11:09:28 +0000"},{"microSiteID":"81145","id":16149250,"timestamp":"2014-08-01 09:27:41 +0000"},{"microSiteID":"81145","id":16149252,"timestamp":"2014-08-01 09:27:43 +0000"}],"middleName":null,"familyRole":null,"emailVerified":"2014-08-01 09:27:28.647891 +0000","primaryAddress":{"company":null,"address2":"","zipPlus4":null,"city":"Eindhoven","state":"Nitherlands ","address1":"24 Jan ","houseNumber":"24 E ","phone":null,"dayTimePhoneNumber":"9876543210","zip":"5656 EE","mobile":null,"country":"NL","address3":""},"gender":"male","lastUpdated":"2014-08-01 11:10:34.647416 +0000","password":{"value":"$2a$04$yuAZhY7jOIoHkzg/B3sqseTS8JSt.vKx03jQG2AHbY5pbk3KEkaam","type":"password-bcrypt"},"roles":[{"id":16148236,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:17 +0000","verifier":null},{"id":16149125,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 11:09:28 +0000","verifier":null},{"id":16149249,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:41 +0000","verifier":null},{"id":16149251,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:43 +0000","verifier":null}],"wishList":null,"photos":[],"email":"partner.abhik.lall@philips.com","givenName":"Abhik","nettvTermsAgreedDate":"2014-08-01 09:28:13 +0000","currentLocation":null,"lastLogin":"2014-08-01 11:09:28 +0000","interestPromotions":null,"ssn":null,"NRIC":null,"interestCampaigns":null,"interestSurveys":null,"avmTermsAgreedDate":null,"interestWULsounds":null,"interestCategories":null,"created":"2014-08-01 09:27:17.015277 +0000","interestStreamiumUpgrades":null,"nickName":null,"CPF":null,"displayName":null,"uuid":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","olderThanAgeLimit":null,"aboutMe":null,"salutation":null,"display":null,"statuses":[],"maritalStatus":null}],"stat":"ok"}';
            }
            parameters = (Map<String, Object>) JSON.deserializeUntyped(jainRainString);
            
            resultCount = (Integer) parameters.get('result_count');
            
            List<Object>deserializedResultList=(List<Object>)parameters.get('results');
            if(Email=='TestNull@mail.com' && Test.IsRunningTest()) {
              deserializedResultList=null;  
            }
            if((deserializedResultList !=null) && !deserializedResultList.Isempty()){
                Set<String> uuid = new Set<String>();
                Map<String,Object> resultMap = new Map<String,Object>();
                search360List = new List<B2C_JanrainConsumerDataWrapper> ();
                if(deserializedResultList!=NULL && !deserializedResultList.IsEmpty()){
                    for(Object strt: deserializedResultList){
                        resultMap = (Map<String, Object>) strt;
                        search360 = new B2C_JanrainConsumerDataWrapper();
                        if(resultMap.values()!=null){
                            if(resultMap .get('email')!=null){
                                search360.email360 = (String)resultMap .get('email');
                            }
                            if(resultMap .get('uuid')!=null){
                                search360.uuid360  = (String)resultMap .get('uuid');
                            }
                        }
                        search360List.add(search360); 
                        uuid.add(search360.uuid360);
                    }
                }
                janrainProductList = getJanrainProductsData(search360List[0].uuid360);
            }
        }catch(Exception e){
            WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_JanRainData',e,'Janrain',null,preScreening);
            system.debug('Exception : '+e);
        } 
        return janrainProductList;       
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
            WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_JanRainData',e,'Janrain',null,preScreening);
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
            WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_JanRainData',e,'Janrain',null,preScreening);
            return null;
        } 
    }  
    
    public static List<B2C_JanrainProductDataWrapper> getJanrainProductsData(String uuidAccount){
        Map<String,Object> resultProductMap = new Map<String,Object>();
        productModelNumberMap = new Map<String, Object>();
        productModelNumberMapUUId= new Map<String, Object>();
        B2C_HttpCallout htp = new B2C_HttpCallout();
        try{
            String janrainproducts = searchProductString360(uuidAccount);
            
            if(!Test.IsRunningTest()){
                janrainproducts= htp.getContent(janrainproducts);
                
            }else{
                janrainproducts= '{"result_count":3,"results":[{"productRegistrationID":"PCSQAT122500061","purchaseDate":"2014-06-06","productModelNumber":"58PFL9956H/12","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":"1234","lastSolicitDate":"2019-06-06","purchasePlace":"ABCD","warrantyInMonths":3,"id":16147461,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,"lastUpdated":"2014-08-11 09:41:09.435233 +0000","isPrimaryUser":true,"isGenerations":null,"deviceName":"58PFL9956H/12","productId":"58PFL9956H_12_GB_CONSUMER","extendedWarranty":true,"lastModified":null,"slashWinCompetition":false,"productSerialNumber":"122345","created":"2014-08-01 09:28:13.539084 +0000","registrationDate":"2014-08-01 09:28:13 +0000","uuid":"af8934a6-0de2-4c01-9b3c-649286ff222c","registrationChannel":"web"},{"productRegistrationID":"PCSQAT122500062","purchaseDate":"2014-08-01","productModelNumber":"CTX503WHT/00","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":"12345678","lastSolicitDate":"2019-06-06","purchasePlace":"ABCD","warrantyInMonths":3,"id":16149377,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,"lastUpdated":"2014-08-01 09:37:16.367949 +0000","isPrimaryUser":true,"isGenerations":null,"deviceName":"CTX503WHT/00","productId":"CTX503WHT_00_GB_CONSUMER","extendedWarranty":true,"lastModified":null,"slashWinCompetition":false,"productSerialNumber":"12345","created":"2014-08-01 09:37:16.367949 +0000","registrationDate":"2014-08-01 09:37:16 +0000","uuid":"24de0de8-62a4-46b7-a082-a9676bd95f92","registrationChannel":"web"},{"productRegistrationID":"PCSQAT122500064","purchaseDate":"2013-12-21","productModelNumber":"FC8767/02","userUUID":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","contractNumber":"1234","lastSolicitDate":"2019-06-06","purchasePlace":"ABCD","warrantyInMonths":3,"id":16152330,"productCatalogLocaleId":"en_GB_CONSUMER","deviceId":null,"lastUpdated":"2014-08-11 11:33:12.064953 +0000","isPrimaryUser":true,"isGenerations":null,"deviceName":"FC8767/02","productId":"FC8767_02_GB_CONSUMER","extendedWarranty":true,"lastModified":null,"slashWinCompetition":false,"productSerialNumber":"12345","created":"2014-08-11 11:33:12.064953 +0000","registrationDate":"2014-08-11 11:33:11 +0000","uuid":"c0ed80f2-6bfd-4ea2-a609-f5b97fcfb0b2","registrationChannel":"web"}],"stat":"ok"}';
            }
            productParameters = (Map<String, Object>) JSON.deserializeUntyped(janrainproducts);
            List<Object>deserializedProductResultList=(List<Object>)productParameters.get('results');
            consumerProductsList=new List<B2C_JanrainProductDataWrapper>();
            if(deserializedProductResultList !=null && deserializedProductResultList.size()>0){
                for(Object strt: deserializedProductResultList){
                    consumerProducts= new B2C_JanrainProductDataWrapper();
                    resultProductMap  = (Map<String, Object>)strt;
                    if(resultProductMap.values()!=null){
                        if(resultProductMap .get('uuid')!=null){
                            consumerProducts.uuid= (String)resultProductMap .get('uuid');
                        }
                        if(resultProductMap .get('purchaseDate')!=null){
                            consumerProducts.purchaseDate = (String)resultProductMap .get('purchaseDate');
                        }
                        if ( resultProductMap .get('warrantyInMonths')!= null){
                            Integer warrantyInMonths=(Integer)resultProductMap.get('warrantyInMonths');
                            consumerProducts.warrantyInMonths = String.valueOf(warrantyInMonths);
                        } 
                        if(resultProductMap .get('extendedWarranty')!=null){ 
                            consumerProducts.extendedWarranty = (Boolean)resultProductMap .get('extendedWarranty');
                        }
                        if(resultProductMap .get('productModelNumber')!=null){
                            consumerProducts.productModelNumber= (String)resultProductMap .get('productModelNumber');
                        }
                        if(resultProductMap.get('lastSolicitDate')!=null ){
                            consumerProducts.warrantyEndDate= (String)resultProductMap .get('lastSolicitDate');
                        }
                    }
                    if(consumerProducts !=null){
                        consumerProductsList.add(consumerProducts);
                    }
                    if(resultProductMap !=null){
                        if(resultProductMap.get('productModelNumber') !=null){
                            productModelNumberMap.put((String)resultProductMap.get('productModelNumber'),resultProductMap);
                        }
                        if(resultProductMap.get('uuid') !=null){
                            productModelNumberMapUUId.put((String)resultProductMap.get('uuid'),resultProductMap);
                        }
                    }
                }
            }
        }catch(Exception e){
            WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_JanRainData',e,'Janrain',null,preScreening);
            return null;
        }
        return consumerProductsList;
    }    
}