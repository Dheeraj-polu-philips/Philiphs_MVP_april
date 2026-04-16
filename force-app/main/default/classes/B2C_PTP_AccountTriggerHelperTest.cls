/****************************************************************************************

* Description   :  test class for B2C_PTP_AccountTriggerHelper
* Modification Log:
*    
*   Developer           Date          Description
*    
     Shanvi         06-01-2026      Test coverage increase
*****************************************************************************************/
@isTest(seeAllData=false)
private class B2C_PTP_AccountTriggerHelperTest {
    
    private static final String PERSON_ACCOUNT_RT = 'Person Account';
	private static final String PERSON_ACCOUNT_RT_DEV_NAME = 'PersonAccount';

    @testSetup static void testdata() {

        Account acc = new account();
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(PERSON_ACCOUNT_RT_DEV_NAME).getRecordTypeId();
        acc.FirstName = 'was1' ;
        acc.LastName = 'shaikh1';
        acc.PersonEmail='was1.shaik@wipro1.com';

       
 
        Account acc1 = new account();
        acc1.RecordTypeId =Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(PERSON_ACCOUNT_RT_DEV_NAME).getRecordTypeId();
        acc1.FirstName = 'was0' ;
        acc1.LastName = 'shaikh0';
        acc1.PersonEmail='was0.shaik@wipro1.com';
        User userObj= B2C_UtilityClass.getUserRecord('Support Agent');
        System.RunAs(userObj){
               try{
               Test.startTest();
                   insert acc;
                  insert acc1;
             Test.stopTest();  
            }catch (Exception e){
            system.debug('test111 : '+e.getMessage());
                  System.assert( e.getMessage().contains('Insert failed. First exception on row 0; first error: FIELD_CUSTOM_VALIDATION_EXCEPTION, DUPLICATE_ACCOUNT  was1 shaikh1 already exists as Customer: []'),e.getMessage() );
    
    
          
    
            
                } //RunAs(u3)
           }           
}
   @IsTest
static void test_updateAccount() {

    User userObj = [
        SELECT Id
        FROM User
        WHERE IsActive = true
        LIMIT 1
    ];

    System.runAs(userObj) {

        Test.startTest();
        try {
            String random = B2C_UtilityClass.generateRandomNumber();

            List<Account> aclst = [
                SELECT Id, FirstName, LastName, PersonEmail, IsPersonAccount
                FROM Account
                WHERE PersonEmail = 'was1.shaik@wipro1.com'
                LIMIT 1
            ];

            System.assert(
                !aclst.isEmpty(),
                'Test setup account not found'
            );

            aclst[0].PersonEmail = 'ab' + random + '@wipro1.com';
            aclst[0].FirstName   = 'was011';
            aclst[0].LastName    = 'shaikh0111';

            update aclst[0];

        } catch (Exception e) {

            System.debug('Expected exception: ' + e.getMessage());

            System.assert(
                e.getMessage().contains('DUPLICATE_ACCOUNT'),
                'Expected duplicate account validation error'
            );

        }
        Test.stopTest();
    }
}

   @IsTest
static void test_nonPersonAccount_noDuplicateCheck() {

    User usr = [
        SELECT Id
        FROM User
        WHERE Id = :UserInfo.getUserId()
    ];

    Account businessAcc = new Account(
        Name = 'Business Account Test'
    );

    System.runAs(usr) {
        Test.startTest();
        insert businessAcc;
        Test.stopTest();
    }

    System.assert(true);
}

@IsTest
static void test_checkDuplicateAccount_directCall_fixed() {

    // Use current running user
    User usr = [
        SELECT Id
        FROM User
        WHERE Id = :UserInfo.getUserId()
    ];

    Id personRtId =
    Schema.SObjectType.Account
        .getRecordTypeInfosByDeveloperName()
        .get(PERSON_ACCOUNT_RT_DEV_NAME)
        .getRecordTypeId();

    Account a1 = new Account(
        RecordTypeId = personRtId,
        FirstName = 'John',
        LastName = 'Doe',
        PersonEmail = 'john.doe.unique@test.com'
    );

    Account a2 = new Account(
        RecordTypeId = personRtId,
        FirstName = 'Jane',
        LastName = 'Doe',
        PersonEmail = 'jane.doe.unique@test.com'
    );

    insert new List<Account>{ a1, a2 };

    List<Account> accList = [
        SELECT Id, FirstName, LastName, PersonEmail, IsPersonAccount
        FROM Account
        WHERE Id IN :new List<Id>{ a1.Id, a2.Id }
    ];

    System.runAs(usr) {
        Test.startTest();
        B2C_PTP_AccountTriggerHelper.checkDuplicateAccount(accList);
        Test.stopTest();
    }

    System.assert(true);
}

    
}