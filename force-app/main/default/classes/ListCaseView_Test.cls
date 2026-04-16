@isTest(seealldata = true)
public class ListCaseView_Test
{
@isTest
static void testListView()
{
   Account acc=new Account(name='Test Account');
    insert acc;
   List<Case> caseList  = new List<case>();
            Case cs     = new Case();
            cs.Accountid=acc.id;
            cs.Status   ='New';
            cs.Subject  ='TEst Case';
            insert cs;
   Case cs1=[Select id,Status from Case where Id=:cs.id];
        system.assertEquals(cs1.Status,'New','Case matched');
        caseList.add(cs);
  

Test.startTest();
List <case> csList = [SELECT ID FROM Case Limit 20];
System.assertEquals(20,csList.size());
    PageReference pageRef = Page.caseListView;
    Test.setCurrentPage(pageRef);
    pageRef.getParameters().put('id',cs.id);
    ApexPages.StandardSetController stdSetController1 = new ApexPages.StandardSetController(csList);
    stdSetController1.setSelected(csList); 
     ListCaseViewController ext = new ListCaseViewController(stdSetController1);
//  ext.autoRun();

 
    //pageRef.ApexPages.currentPage().getParameters().put('id',cs.id);

Test.setCurrentPage(pageRef);

ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(csList);
stdSetController.setSelected(csList);
ListCaseViewController con = new ListCaseViewController(stdSetController);

PageReference S = ext.doSomething();

Test.stopTest();
}
    
}