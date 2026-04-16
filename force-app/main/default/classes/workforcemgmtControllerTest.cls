@isTest
public class workforcemgmtControllerTest {

    
    @isTest
    static void getQueueswrapTest()
    {
            
      
        User u = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
         LastName = 'last',
         Email = 'Pavan000@mail.com',
         Username = 'Pavan000@mail.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'alias',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US'
         );
        
        insert u;
        System.assertEquals(u.lastname,'last');
        Group g1;
        Group ocpg;
        QueuesObject q1;
       
            g1 = new Group(Name='OCPG_High_Priority_Cases', type= 'Queue');
            insert g1;
            q1 = new QueueSObject(QueueID = g1.id, SobjectType = 'LiveChatTranscript');
            insert q1;
            ocpg = new Group(Name='OCPG_High_Priority_Cases', type= 'Regular');
            insert ocpg;
            GroupMember gm= new GroupMember(); 
            gm.GroupId= ocpg.id;
            gm.UserOrGroupId = u.id;
            insert gm;
        LiveChatVisitor lcv;
        LiveChatTranscript lct1;
             System.runas(u){
             lcv = new LiveChatVisitor();
            insert lcv;
        
             lct1 = new LiveChatTranscript();
            lct1.LiveChatVisitorid = lcv.id;
            lct1.body = 'Hi How are You';
            lct1.OwnerId= g1.id;
            insert lct1;
            System.debug('**********'+lct1.status);
            
        LiveChatTranscript lctupdate = new LiveChatTranscript();
            lctupdate.id = lct1.id;
        lctupdate.Status = 'Waiting';
        update lctupdate;
             }
            workforcemgmtController.wraLiveTranscript wf = new workforcemgmtController.wraLiveTranscript();
            wf.createddate = lct1.CreatedDate;
            wf.LivechatName= lct1.Name;
            wf.LivechatStatus=lct1.Status;
            wf.timediff=20;
        
            List<Id> grpid = new List<Id>();
            grpid.add(ocpg.id);
        
            Test.startTest();
            workforcemgmtController.SelectOption WS = new workforcemgmtController.SelectOption(lcv.id, 'Name');
            workforcemgmtController.SelectOption WSS = new workforcemgmtController.SelectOption('Valeu', 'Name', True);
            workforcemgmtController.getQueueswrap(g1.id);
            workforcemgmtController.getAllQueues(u.id);
            workforcemgmtController.getAssignedQueues(u.id);
            workforcemgmtController.getQueues(u.id);
            Test.stopTest();
             workforcemgmtController.saveme(u.id,grpid,True,False);
    }
    @isTest
    static void getQueueswrap1Test()
    {
             User u = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
         LastName = 'last',
         Email = 'Pavan000@mail.com',
         Username = 'Pavan000@mail.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'alias',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US'
         );
        
        insert u;
        System.assertEquals(u.lastname,'last');
        
        Group ocpg;
        
            ocpg = new Group(Name='OCPG_High_Priority_Cases', type='Regular');
            insert ocpg;
           GroupMember gm= new GroupMember(); 
            gm.GroupId= ocpg.id;
            gm.UserOrGroupId = u.id;
            insert gm;
            List<Id> grpid = new List<Id>();
            grpid.add(ocpg.id);
            workforcemgmtController.saveme(u.id,grpid,False,True);
    }
    
    
}