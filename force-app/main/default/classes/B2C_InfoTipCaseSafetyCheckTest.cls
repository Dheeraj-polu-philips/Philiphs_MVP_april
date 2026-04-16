@IsTest
public class B2C_InfoTipCaseSafetyCheckTest {

    @isTest(SeeAllData=false)
    static void sendTestMethod(){
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            String accRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
            Account acc = new Account();
            acc.LastName = 'Test';
            acc.FirstName = 'Account';
            acc.PersonMobilePhone = '908908909';
            acc.PersonOtherCountry = 'India';
            acc.PersonEmail = 'Test123@gmail.com';
            acc.RecordTypeId = accRecordTypeID;
            insert acc;         
            
            case cs = new case();
            cs.status='New';
            cs.AccountId=acc.id;
            cs.Origin='Email';
            cs.subject = 'cut';
            cs.Description = 'test';
            insert cs;
            
            Safety_Word_By_Language__c safetyL = new Safety_Word_By_Language__c();
            safetyL.Name = 'EN';
            safetyL.Word_Set_1__c = 'cut,bleed';
            insert safetyL;
            
            List<B2C_InfoTipCaseSafetyCheck.SafetyCheckInput> cbiList = new  List<B2C_InfoTipCaseSafetyCheck.SafetyCheckInput>();
            B2C_InfoTipCaseSafetyCheck.SafetyCheckInput cbi = new  B2C_InfoTipCaseSafetyCheck.SafetyCheckInput();
            cbi.country = 'US';
            cbi.description = cs.Description;
            cbi.subject = cs.Subject;
            cbiList.add(cbi);
            Test.startTest();
            B2C_InfoTipCaseSafetyCheck.verifySafetyCheck(cbiList);
            Test.stopTest();   
        }
    }
}