@isTest
public class B2C_testTranscriptInput
{
    @testsetup
    public static void test_setupmethod()
    {
        LiveChatVisitor visitor = new LiveChatVisitor();
        
        insert visitor;
        
        
        
        List<LiveChatTranscript> testlcts = new List<LiveChatTranscript>();
        for(Integer i=0;i<2;i++) {
            testlcts.add(new LiveChatTranscript(FirstName__c = 'Test Name'+i , LiveChatVisitorId = visitor.id));

           }

               insert testlcts;
        
    }
    @isTest
    static void test2()
    {
        List<LiveChatTranscript> testlcts = new List<LiveChatTranscript>();
        for(LiveChatTranscript obj: [Select id,FirstName__c from LiveChatTranscript where FirstName__c='Test Name0' Limit 1])
        {
        testlcts.add(obj);
        }
        System.assertEquals(testlcts[0].FirstName__c , 'Test Name0');
        
           Test.StartTest();
        B2C_GetTranscriptVariables controllerObj = new B2C_GetTranscriptVariables();
        
        List<B2C_GetTranscriptVariables.TranscriptInput> tranList = new List<B2C_GetTranscriptVariables.TranscriptInput>();
        //tranList[0].routableID = testlcts[0].id; 
        B2C_GetTranscriptVariables.TranscriptInput obj1 = new B2C_GetTranscriptVariables.TranscriptInput();
        obj1.routableID =testlcts[0].Id;
        tranList.add(obj1);
     
        B2C_GetTranscriptVariables.getUserName(tranList);
        Test.StopTest();
    }
    
    
}