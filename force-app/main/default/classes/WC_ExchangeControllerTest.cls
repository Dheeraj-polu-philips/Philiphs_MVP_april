/* ************************************************************************************************************************* */
/**
@Classname      :   WC_ExchangeControllerTest 
@Description    :   US3504858: This class is used to cover WC_ExchangeController class
@Author         :   Nehil Gupta
@Last Modified  :   04/01/2025
/* ************************************************************************************************************************* */
@isTest
public class WC_ExchangeControllerTest {
    @TestSetup
    static void setupTestData(){
        Account portalAccount = new Account(name = 'Test');
        insert portalAccount;
        Contact portalContact = new contact(FirstName = 'FirstName', LastName = 'Second Name', Email = 'xyz+123@gmail.com', AccountId = portalAccount.Id);
        insert portalContact;
        // create claim record
        List<WC_Claim__c> claimList= WC_TestDataFactory.createClaim(false,1);
        claimList[0].WC_Claim_Country__c='IN';
        claimList[0].WC_Repair_Completed_date__c = date.newInstance(2024,8,15);
        claimList[0].WC_Voucher_Identification__c = 'CNMEXS3445';
        claimList[0].wc_status__c = 'Valorised';
        claimList[0].WC_Dealer_Ship_To_Identification__c=null;
        claimList[0].WC_Consumer_Name__c=null;
        claimList[0].WC_Claim_Type__c ='CT90'; 
        claimList[0].wc_claimtype__c ='E'; 
        claimList[0].WC_FOC_Actual_Delivery_Date__c =date.today(); 
        claimList[0].wc_With_Return__c=true;
        claimList[0].WC_Eligible_for_RIW__c=true;
        claimList[0].WC_RIW_Order_Status__c='40';
        claimList[0].WC_Shipment_Actual_Delivery_Date__c = date.today();
        claimList[0].WC_Internal_Claimer_Acc__c = portalAccount.Id; 
        insert claimList; 
    }     
    
    @isTest
    public static void testMethod1(){
        User testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            map<String,String> mapString = new map<String,String>(); 
            mapString.put('WC_ClaimType__c','E');
            mapString.put('POSTARTD',string.valueOf(system.today()-100));
            mapString.put('POENDD',string.valueOf(system.today()));
            test.startTest();
            List<WC_Claim__c> lstClaim = WC_ExchangeController.getClaims(mapString);
            Map<String,Object> mapStrObj = WC_ExchangeController.getFieldLabel(); 
            system.assert(!mapStrObj.isEmpty());
            test.stopTest();
        }
    }
}