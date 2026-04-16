@isTest(seealldata=False)
public class B2C_SymptomCode_Subject_BatchTest {
    
    @isTest
    public static void CreateData(){
        Product2 Prod2 = new Product2();
        Prod2.name = 'Test1';
        Prod2.ProductCode = 'Test1';
        Prod2.IsActive = true;
        Prod2.For_Calculation__c = true;
        Prod2.Group__c = 'Home Communicator';
        Prod2.Brand__c='Nike';
        Prod2.Price__c=20;          
        insert Prod2;
        List<Case> caseList = new List<Case>();
        Case c1= new Case();
        c1.Product__c=Prod2.Id;
        c1.Status='In Progress';
        c1.Symptom_code_required__c=true;
        caseList.add(c1);
        insert caseList;
        Case cUpdated = [Select id,Subject from Case where id =:c1.id];
        cUpdated.Subject = '';
        update cUpdated;
        
        test.startTest();
        B2C_SymptomCode_Subject_Batch B1= new B2C_SymptomCode_Subject_Batch();
        Database.executeBatch(B1);
        //Id batchId = Database.executeBatch(B1);
        //Id jobid= Database.executeBatch(B1,5);
        Database.QueryLocator ql = B1.start(null);
        B1.execute(null,caseList);
        B1.Finish(null);
       
        test.stopTest();
        
    }
}