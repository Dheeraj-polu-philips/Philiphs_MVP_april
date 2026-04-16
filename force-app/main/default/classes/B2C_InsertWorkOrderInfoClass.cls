/**
@Classname :       B2C_InsertWorkOrderInfo
@Description :     This class receives the create request for a workOrder Case.
@Author:           Anurag Singh
@Last Modified:    03/03/2015
**/
public with sharing class B2C_InsertWorkOrderInfoClass
{
    /*****
    @Description:   This method receives a ORD request from workshop, which process the request according to
                    records available in salesforce.
    @Param :        ORD request coming from workshop.
    @Return:        Void
    @ModifiedBy:    Jairaj Jadhav
    @ModifiedDate:  17 July 2015
    *****/
    public static void InsertWorkOrderInfo(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation, string testSignal)
    {
        //Variable declaration
        Account existingAccount;
        Account newAccount;
        
        /*******
        Existing Product being queried.
        *******/
        Product2 existingProduct = B2C_Product2DAO.getWOProd(WorkOrderInformation.productDataProductTypeNumber,WorkOrderInformation.mainDataManufacturerCountryID,WorkOrderInformation.OwneraddressdataLanguage);
        
        /*******
        If it's a Dealer Account and exists in salesforce then update it.
        *******/
        if(WorkOrderInformation.ownerAddressDataCustomerGroup != null && WorkOrderInformation.ownerAddressDataCustomerGroup == 'D')
        {
            existingAccount = B2C_AccountDAO.getpersonAccountInfo(WorkOrderInformation.ownerAddressDataName,WorkOrderInformation.ownerAddressDataCountry,WorkOrderInformation.ownerAddressDataZipcode,False,WorkOrderInformation.ownerAddressDataContactPhone2,WorkOrderInformation.ownerAddressDataContactPhone);
            if(existingAccount != null)
            {
                B2C_UpdateWorkOrderInfo.updateExistingAccount(existingAccount, null, WorkOrderInformation, false);
            }
        }
        
        /*******
        If it's a Person Account and exists in salesforce then update it.
        US158676 : Added additional parameter to search on Person Home Phone 
        *******/
        else if(WorkOrderInformation.ownerAddressDataCustomerGroup != null && WorkOrderInformation.ownerAddressDataCustomerGroup == 'E') {
            //Saheli Pal - added getpersonAccountDuplicateCheck
            if (System.Label.customerRecognitionRequired =='true') {
                system.debug('### claimId '+WorkOrderInformation.claimId);
                existingAccount = B2C_AccountDAO.getpersonAccountDuplicateCheck(WorkOrderInformation.ownerAddressDataContactPhone2,WorkOrderInformation.ownerAddressDataContactEMail,WorkOrderInformation.ownerAddressDataFirstName,WorkOrderInformation.ownerAddressDataName,WorkOrderInformation.ownerAddressDataContactPhone);
            }
            else {
               existingAccount = B2C_AccountDAO.getpersonAccountInfo(WorkOrderInformation.ownerAddressDataFirstName,WorkOrderInformation.ownerAddressDataName, WorkOrderInformation.ownerAddressDataContactEMail, True,WorkOrderInformation.ownerAddressDataContactPhone2,WorkOrderInformation.ownerAddressDataContactPhone); 
            }
            if(existingAccount != null)
            {
                B2C_UpdateWorkOrderInfo.updateExistingAccount(existingAccount, null, WorkOrderInformation, true);
            }
        }
        
        /*******
        If Account exists in Salesforce, workOrderWithExistingAccount method is called to create workOrder
        with or without existing product or Asset.
        *******/
        if(existingAccount != null)
        {
            workOrderWithExistingAccount(WorkOrderInformation, existingProduct, existingAccount);
        }
        /*******
        If Account doesn't exists in Salesforce
        *******/
        else
        {
            /*******
            If Account doesn't exist in Salesforce and if it's a business account, workOrderWithNewAccount method
            is called to create workOrder and Account with or without existing product or Asset.
            *******/
            if(WorkOrderInformation.ownerAddressDataCustomerGroup != null && WorkOrderInformation.ownerAddressDataCustomerGroup == 'D')
            {
                workOrderWithNewAccount(WorkOrderInformation, existingProduct);
            }
            /*******
            If Account doesn't exist in Salesforce and if it's a Person account, it'll be searched in JanRain
            if ownerAddressDataContactEMail is not blank.
            *******/
            else if(WorkOrderInformation.ownerAddressDataCustomerGroup != null && WorkOrderInformation.ownerAddressDataCustomerGroup == 'E')
            {
                /*******
                If ownerAddressDataContactEMail is not blank, Account will be searched in JanRain.
                *******/
                if(WorkOrderInformation.ownerAddressDataContactEMail != null && WorkOrderInformation.ownerAddressDataContactEMail != '')
                {
                    String jainRainString;
                    Id accountId;
                    B2C_HttpCallout htp = new B2C_HttpCallout();
                    /*******
                    Result string is being populated with response from searchString360 method of B2C_JanRainData.
                    *******/
					//system.isBatch() Added by Vinod Beniwal - WCMS//
					String janrainresultString;
                    if(!system.isBatch()){
                        janrainresultString = B2C_JanRainData.searchString360(WorkOrderInformation.ownerAddressDataContactEMail);
                    }
                    //String janrainresultString = B2C_JanRainData.searchString360(WorkOrderInformation.ownerAddressDataContactEMail);
                    //END//
                    /*******
                    If it's not a test execution, capturing content from JanRain in jainRainString from
                    B2C_HttpCallout class.
                    *******/
                    if(!Test.IsRunningTest() && janrainresultString != null)
                    {
                       jainRainString = htp.getContent(janrainresultString);
                    }
                    else
                    {
                        jainRainString = '{"result_count":1,"results":[{"lastModifiedDate":null,"providerMergedLast":null,"preferredLanguage":"en","post_login_confirmation":[],"streamiumServicesTCAgreed":null,"birthday":"1990-04-14","consumerPoints":null,"batchId":null,"familyName":"Lall","friends":[],"weddingDate":null,"interestStreamiumSurveys":null,"interestAvent":null,"lastModifiedSource":"web","catalogLocaleItem":"en_GB_CONSUMER","receiveMarketingEmail":false,"familyId":null,"children":[],"consumerInterests":[],"profiles":[],"legacyID":null,"id":16148235,"deactivatedAccount":null,"avmTCAgreed":null,"interestCommunications":null,"campaigns":[],"badgeVillePlayerIDs":[],"nettvTCAgreed":true,"visitedMicroSites":[{"microSiteID":"81145","id":16148237,"timestamp":"2014-08-01 09:27:17 +0000"},{"microSiteID":"81145","id":16149126,"timestamp":"2014-08-01 11:09:28 +0000"},{"microSiteID":"81145","id":16149250,"timestamp":"2014-08-01 09:27:41 +0000"},{"microSiteID":"81145","id":16149252,"timestamp":"2014-08-01 09:27:43 +0000"}],"middleName":null,"familyRole":null,"emailVerified":"2014-08-01 09:27:28.647891 +0000","primaryAddress":{"company":null,"address2":"","zipPlus4":null,"city":"Eindhoven","state":"Nitherlands ","address1":"24 Jan ","houseNumber":"24 E ","phone":null,"dayTimePhoneNumber":null,"zip":"5656 EE","mobile":null,"country":"NL","address3":""},"gender":"male","lastUpdated":"2014-08-01 11:10:34.647416 +0000","password":{"value":"$2a$04$yuAZhY7jOIoHkzg/B3sqseTS8JSt.vKx03jQG2AHbY5pbk3KEkaam","type":"password-bcrypt"},"roles":[{"id":16148236,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:17 +0000","verifier":null},{"id":16149125,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 11:09:28 +0000","verifier":null},{"id":16149249,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:41 +0000","verifier":null},{"id":16149251,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:43 +0000","verifier":null}],"wishList":null,"photos":[],"email":"partner.abhik.lall@philips.com","givenName":"Abhik","nettvTermsAgreedDate":"2014-08-01 09:28:13 +0000","currentLocation":null,"lastLogin":"2014-08-01 11:09:28 +0000","interestPromotions":null,"ssn":null,"NRIC":null,"interestCampaigns":null,"interestSurveys":null,"avmTermsAgreedDate":null,"interestWULsounds":null,"interestCategories":null,"created":"2014-08-01 09:27:17.015277 +0000","interestStreamiumUpgrades":null,"nickName":null,"CPF":null,"displayName":null,"uuid":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","olderThanAgeLimit":null,"aboutMe":null,"salutation":null,"display":null,"statuses":[],"maritalStatus":null}],"stat":"ok"}';
                    }
                    if(testSignal == 'test1')
                    {
                    }
                    /*******
                    If it's not a test execution, creating Account in salesforce if Account exists in JanRain.
                    *******/
                    else
                    {
						// IF condition is added by Vinod Beniwal - WCMS//
                        if(!system.isBatch()){
                            newAccount = B2C_WorkOrderJanRainSerach.searchJanRain(jainRainString,WorkOrderInformation);
                        }
                    }
                    /*******
                    If Account exists in JanRain and is created as a Person account in salesforce with it's
                    Assets, workOrderWithExistingAccount method is called to create workOrder with or without
                    existing product or Asset.
                    *******/
                    if(newAccount != null)
                    {
                        workOrderWithExistingAccount(WorkOrderInformation, existingProduct, newAccount);
                    }
                    /*******
                    If Account doesn't exist in JanRain and couldn't get created in salesforce,
                    workOrderWithNewAccount method is called to create workOrder with or without existing
                    product or Asset.
                    *******/
                    else
                    {
                        workOrderWithNewAccount(WorkOrderInformation, existingProduct);
                    }
                }
                /*******
                If ownerAddressDataContactEMail is blank but workOrderWithNewAccount is not blank,
                workOrderWithNewAccount method is called to create workOrder with or without existing product
                or Asset.
                *******/
                else if((WorkOrderInformation.ownerAddressDataContactPhone2 != null && WorkOrderInformation.ownerAddressDataContactPhone2 != '')||(WorkOrderInformation.ownerAddressDataContactPhone != null && WorkOrderInformation.ownerAddressDataContactPhone != ''))
                {
                    workOrderWithNewAccount(WorkOrderInformation, existingProduct);
                }
            }
        }
    }
    
    /*****
    @Description:   This method receives request from workshop with existingProduct and existingAccount and
                    then create the workOrder according to records available in salesforce.
    @Param:         Information from workshop in the form of DSDF field values, existingProduct and
                    existingAccount.
    @Return:        Void
    @ModifiedBy:    Jairaj Jadhav
    @ModifiedDate:  17 July 2015
    *****/
    public static void workOrderWithExistingAccount(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation, product2 existingProduct, Account existingAccount)
    {
        Asset existingAsset;
        Asset newAsset;
        /*******
        If existingProduct exists in salesforce, then it checks for existing asset on the Account.
        *******/
        if(existingProduct != null)
        {
            existingAsset = B2C_AssestDAO.getWorkOrderAssetInfo(WorkOrderInformation.productDataSerialNumber,existingProduct.Id, existingAccount.Id);
            /*******
            If existingAsset exists in salesforce and it's a Dealer Account, then it updates the Asset
            with the new values from workshop and creates the workOrder case. If it's a Person Account
            it checks for the existing open workOrder on the Asset. If there is no open workOrder on asset
            then it updates the Asset and create a new workOrder case. If there is already an open workOrder
            on the asset, then it'll create a new Asset and a new workOrder case.
            *******/
            If(existingAsset != null)
            {
                if(WorkOrderInformation.ownerAddressDataCustomerGroup == 'D')
                {
                    //US169041 Start
                    Asset assetInfo;
                    assetInfo = B2C_AssestDAO.getWorkOrderAssetInfoByOrder(existingAsset.SerialNumber,existingAsset.Product2Id,existingAsset.AccountId);
                    if(assetInfo != Null)
                    {
                        newAsset = B2C_WorkOrderClassExt.mapAsset(WorkOrderInformation,existingProduct,existingAccount);
                        if(newAsset != Null)
                        {
                            B2C_WorkOrderClassExt.mapCase(newAsset,WorkOrderInformation,existingProduct,existingAccount);
                        }
                    }
                    //US169041 End
                    else
                    { 
                        B2C_UpdateWorkOrderInfo.updateAsset(WorkOrderInformation,existingAsset,null);
                        B2C_WorkOrderClassExt.mapCase(existingAsset,WorkOrderInformation,existingProduct,existingAccount);
                    }    
                }
                else if(WorkOrderInformation.ownerAddressDataCustomerGroup == 'E')
                {
                    //Added for US 152968 for Duplicate Asset Creation
                    Asset assetInfo;
                    assetInfo = B2C_AssestDAO.getWorkOrderAssetInfoByOrder(existingAsset.SerialNumber,existingAsset.Product2Id,existingAsset.AccountId);
                    if(assetInfo != Null)
                    {
                        newAsset = B2C_WorkOrderClassExt.mapAsset(WorkOrderInformation,existingProduct,existingAccount);
                        if(newAsset != Null)
                        {
                            B2C_WorkOrderClassExt.mapCase(newAsset,WorkOrderInformation,existingProduct,existingAccount);
                        }
                    }
                    else
                    {
                        B2C_UpdateWorkOrderInfo.updateAsset(WorkOrderInformation, existingAsset,null);
                        B2C_WorkOrderClassExt.mapCase(existingAsset,WorkOrderInformation,existingProduct,existingAccount);
                    }
                 //End of Code for US152968
                }
            }
            /*******
            If existingAsset doesn't exist in salesforce, a new Asset will be created and then a new
            workOrder case.
            *******/
            else
            {
                if(existingAccount != null)
                {
                    newAsset = B2C_WorkOrderClassExt.mapAsset(WorkOrderInformation,existingProduct,existingAccount);
                    if(newAsset != null)
                    {
                        B2C_WorkOrderClassExt.mapCase(newAsset,WorkOrderInformation,existingProduct,existingAccount);
                    }
                }
            }
        }
        /*******
        If existingProduct doesn't exist in salesforce, then it will create a new workOrder case without
        product and Asset and will check the Unknown Product checkbox.
        *******/
        else
        {
            B2C_WorkOrderClassExt.mapCase(null,WorkOrderInformation,null,existingAccount);
        }
    }
    
    /*****
    @Description:   This method receives request from workshop with existingProduct and
                    then create new Account with Asset and then create a new workOrder according to records available in salesforce.
    @Param:         Information from workshop in the form of DSDF field values and existingProduct.
    @Return:        Void
    @ModifiedBy:    Jairaj Jadhav
    @ModifiedDate:  17 July 2015
    *****/
    public static void workOrderWithNewAccount(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation, product2 existingProduct)
    {
        Asset newAsset;
        Account newAccount;
        if(WorkOrderInformation.ownerAddressDataCustomerGroup == 'D')
        {
            newAccount = B2C_WorkOrderClassExt.mapAccount(null, WorkOrderInformation, false);
        }
        else if(WorkOrderInformation.ownerAddressDataCustomerGroup == 'E')
        {
            newAccount = B2C_WorkOrderClassExt.mapAccount(null, WorkOrderInformation, true);
        }
        
        /*******
        If newAccount got created in salesforce, then it will check for existingProduct and then create
        a new Asset and then a new workOrder case.
        *******/
        if(newAccount != null)
        {
            if(existingProduct != null)
            {
                newAsset = B2C_WorkOrderClassExt.mapAsset(WorkOrderInformation,existingProduct,newAccount);
                if(newAsset != null)
                {
                    B2C_WorkOrderClassExt.mapCase(newAsset,WorkOrderInformation,existingProduct,newAccount);
                }
            }
            /*******
            If existingProduct doesn't exist in salesforce, then it will create a new workOrder case without
            product and Asset and will check the Unknown Product checkbox.
            *******/
            else
            {
                B2C_WorkOrderClassExt.mapCase(null,WorkOrderInformation,null,newAccount);
            }
        }
    }
}