@isTest
public class B2C_TimeTrackerControllerTest {
    
    @isTest
    static void tabDataWrapMet1() {
        Profile profileName = B2C_UtilityClass.getHomeMonitoringProfileId();
        User userRecordTest=B2C_UtilityClass.getUserRecord(profileName); 
        insert userRecordTest;
        System.RunAs(userRecordTest) {
            Test.startTest();
            Id personAccRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
            Account testAccount = new Account(FirstName='MyZom', LastName ='ZombioStud11', PersonOtherPhone ='+918787777777', RecordTypeId = personAccRecTypeId);
            insert testAccount;
            System.assertNotEquals(null, testAccount.Id);
            List<Case> csLst = new List<Case>();
            for(Integer i=0; i<=1; i++){
                Case cs1 = new Case();
                cs1.subject = 'TestTimeTracker1'+i;
                cs1.status = 'New';
                csLst.add(cs1);
            }
            insert csLst;
            System.assertNotEquals(true, csLst.isEmpty());
            Case cs = csLst[0];
            System.assertNotEquals(null, cs.Id);
            B2C_TimeTrackerController.getTimeNew(cs.Id);
            String testData1 = '{"tabId":"'+cs.Id+'","subTab":'+true+',"parentTabName":"Case","parentTabId":"';
            String testData2 =  testData1+cs.Id+'","tabName":"Case","timeFocused":"'+120+'","caseNumber":"001122","secCaseId":"'+cs.Id+'"}';
            B2C_TimeTrackerController.saveTimeNew(testData2);
            B2C_TimeTrackerController.saveTimeNew(testData2);
            B2C_TimeTrackerController.tabDataWrap tabCWra = new B2C_TimeTrackerController.tabDataWrap();
            tabCWra.tabId = cs.Id;
            tabCWra.subTab = false;
            tabCWra.parentTabName = cs.Id;
            tabCWra.parentTabId = cs.Id;
            tabCWra.tabName='Case';
            tabCWra.timeFocused = 120;
            tabCWra.caseNumber ='001122';
            tabCWra.secCaseId =cs.Id;
            B2C_TimeTrackerController.linkSecondaryCaseRecord(cs.Id,'Case',cs.Id);
            B2C_TimeTrackerController.getTimeNew(cs.Id);
            B2C_TimeTrackerController.getExistingTimeRec(cs.Id, NULL);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testCreateAssetMethod() {
        Profile profileName = B2C_UtilityClass.getHomeMonitoringProfileId();
        User userRecordTest=B2C_UtilityClass.getUserRecord(profileName); 
        insert userRecordTest;
        System.RunAs(userRecordTest) {
            Test.startTest();
            Id personAccRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
            Account testAccount = new Account(FirstName='TestDemo', LastName ='Demo2Usr', PersonOtherPhone ='+910000111129', RecordTypeId = personAccRecTypeId);
            insert testAccount;
            System.assertNotEquals(null, testAccount.Id);
            String nulVal = NULL;
            B2C_TimeTrackerController.getTimeNew(testAccount.Id);
            String testData3 = '{"tabId":"'+testAccount.Id+'","subTab":'+true+',"parentTabName":"Account","parentTabId":"';
            String testData4 =  testData3 +testAccount.Id+'","tabName":"Account","timeFocused":"'+120+'","caseNumber":"001122","secCaseId":"'+nulVal+'"}';
            B2C_TimeTrackerController.saveTimeNew(testData4);
            B2C_TimeTrackerController.getTimeNew(testAccount.Id);
            Test.stopTest();
        }            
    }
}