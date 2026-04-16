/**
* @Class Name        : B2C_AccountFutureClassTest
* @Description       : This class is the test class which is covering the code of B2C_AccountFutureClass.
* @Author            : Dipali Vijapure
* @Last Modified     : 03/14/2015
*@Discussionpoints  : No Info
*/

    @isTest(SeeAllData=true)
    private class B2C_AccountFutureClassTest {
    public static string acctinfo;
        @isTest static void test_updateAccountInformation(){
            // Declaration of Variables.
            List<Account>dupAccountList = new List<Account>();
            set<string> accountidset = new set<string>();
            Profile profileName = B2C_UtilityClass.getHomeMonitoringProfileId();
            User userRecordTest=B2C_UtilityClass.getUserRecord(profileName); 
            insert userRecordTest;
            system.runAs(userRecordTest) {
                test.startTest();  // Start of Test Exeution
                dupAccountList = B2C_UtilityClass.getAccountRecordForDupCheckFuture();
                insert dupAccountList;
                string dob = '';
                for(Account acc: dupAccountList){
                dob = string.valueof(acc.PersonBirthdate);
                acctinfo= acc.Id+':'+acc.personhomePhone+':'+ acc.Home_Phone_Ext__pc+':'+
                               acc.PersonMobilePhone+':'+acc.personOtherphone+
                               ':'+acc.Phone_Type__pc +':'+ acc.Other_Phone_Ext__pc +':'
                             +acc.personemail+':'+acc.Home_Complex_Facility_Name__pc+':'+
                             +acc.PersonOtherStreet+':'+acc.PersonOtherCity + ':'+
                             acc.PersonOtherState +':'+acc.PersonOtherCountry+':'+
                             acc.PersonOtherPostalCode+':'+acc.Language__c +':'+
                             dob+':'+acc.Gender__c;  
                accountidset.add(acctinfo);
                B2C_AccountFutureClass.updateAccountInformation(accountidset);
                }
                test.stopTest(); //End of test Execution
                 ///system.assertNotEquals(acc.Birthdate_Encrypted__pc, 'GXCLRYflEWdOk1kirI95wuI1bMs5xUjLaZGZuqMGWFw=');
             }
       }
                
     }