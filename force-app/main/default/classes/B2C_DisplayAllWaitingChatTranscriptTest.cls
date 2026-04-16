@isTest
public class B2C_DisplayAllWaitingChatTranscriptTest {
    
    @testSetup static void testSetupQue() {
        List<Group> grp = new List<Group>();
        List<GroupMember> grpMembrLst = new List<GroupMember>();
        grp = [select id,type,developername from group where developername = 'Care_Albania_General' or developername = 'OCPG_Care_Albania_General'];
        for(Group gp : grp){
            GroupMember gm = new GroupMember();
            gm.UserOrGroupId = UserInfo.getUserId();
            gm.GroupId = gp.Id;
            grpMembrLst.add(gm);
        }
        if(!grpMembrLst.isEmpty()){
            insert grpMembrLst;
        }
    }
    
    @isTest
    public static void testMethod1()
    {
        Test.startTest();
        LiveChatVisitor lcv = new LiveChatVisitor ();
        insert lcv;
        LiveChatButton lcb = [SELECT ID FROM LiveChatButton WHERE DeveloperName = 'Care_Albania_General'];
        LiveChatDeployment lcd = [SELECT ID FROM LiveChatDeployment LIMIT 1];
        Account ac = new Account();
        ac.Name = 'test LiveChatAcc';
        insert ac;
        Case cs = new Case(); 
        cs.Subject = 'LiveDemo Chat';
        cs.accountId = ac.ID;
        insert cs;
        LiveChatTranscript lct = new LiveChatTranscript();
        lct.LiveChatButtonID = lcb.Id;
        lct.CaseId = cs.Id;
        //lct.Status = 'Waiting';
        lct.LiveChatDeploymentID = lcd.Id;
        lct.LiveChatVisitorId = lcv.Id;
        lct.RequestTime = System.now();
        insert lct;
        B2C_DisplayAllWaitingChatTranscript.getLiveChatTranscriptData();
        B2C_DisplayAllWaitingChatTranscript.waitingChatWrap wrapData = new B2C_DisplayAllWaitingChatTranscript.waitingChatWrap(lct.Id,null,null,lct.RequestTime,null); 
        Test.stopTest(); 
    }
    
}