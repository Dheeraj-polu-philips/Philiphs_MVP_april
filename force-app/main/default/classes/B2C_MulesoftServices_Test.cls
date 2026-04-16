/**
* @ClassName         : B2C_XC3Repairorder2shopsMmXc3Test 
* @Description       : This class is the test class which is covering the code of B2C_XC3Repairorder2shopsMmXc3Repairorder.
* @Author            : Subhrajyoti
*/
@isTest
public with sharing Class B2C_MulesoftServices_Test
{
    static B2C_XC3Repairorder2shopsMmXC3Repairorder.WorkOrderWrapperObject newWOInfo = new B2C_XC3Repairorder2shopsMmXC3Repairorder.WorkOrderWrapperObject();
    
    @isTest
    static void createWorkOrderInformation_Test()
    {    
    //woAccount.ShippingStreet = '';
        //update woAccount;
       // newWOInfo = B2C_TestDataUtility.getWOInfo(newWOInfo, null, null, null, null, null);
       Test.setMock(HttpCalloutMock.class, new B2C_MulesoftServicesMock(true));
        newWOInfo.ownerAddressDataContactPhone2 = '9867854620';
        newWOInfo.billingDataValue = '2367';
        newWOInfo.billingDataCurrency = 'EUR';
        newWOInfo.costDataTotalAmount = '8769';
        newWOInfo.mainDataSystemResultInfo = 'BR10|CE|CP';
        newWOInfo.ownerAddressDataSocialFiscalnumber = 'TX673421';
        newWOInfo.costDataCurrency = 'INR';
        newWOInfo.ownerAddressDataLanguage = 'BOS';
        newWOInfo.ownerAddressDataIdentificationNumber = '843289';
        newWOInfo.recipientLogAddressDataIdentificationNumber = '8432892';
        newWOInfo.mainDataBatchDocumenttype= 'ORD';
        newWOInfo.repairDataOriginCreationDate = null;
        newWOInfo.ownerAddressDataStreetNo = 'B12';
        newWOInfo.repairDataHandlingType = 'HPickup';
        newWOInfo.ownerAddressDataCustomerGroup = 'D';
        newWOInfo.repairDataConsumerDataConsent = 'Not Asked';
        newWOInfo.ownerAddressDataCountry = 'BR';
        newWOInfo.ownerAddressDataState = 'BR|RJ';
        newWOInfo.ownerAddressDataZipcode = '301201';
        test.startTest();
        //system.runAs(integrationAgent)
        //{	 
        	 B2C_MulesoftServices reqms = new B2C_MulesoftServices();
             boolean isSucess = reqMs.createWorkOrderInformation(newWOInfo);
            //B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
        //}
        test.stopTest();
    }
}