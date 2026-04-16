@isTest(seeAlldata=false)
public class B2C_DA_CaseMigrationBatchClassTest {
    @testSetup
	public static void testUpdate()
    {
        Product2 prod1 = B2C_DA_Utility.getsplitDA();
        Product2 prod2 = B2C_DA_Utility.getsplitDA1();
        Product2 prod3 = B2C_DA_Utility.getsplitDA2();
        insert prod1;insert prod2;insert prod3;
        Id caseRecTyp = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        List<case> totalcase = new List<Case>();
            for(integer i=0;i<3;i++)
            {
                case c = new case();
               	c.RecordTypeId=caseRecTyp;
                c.origin='Phone';
                if(i==0)
                {
                  c.Product__c=prod1.id;  
                }
                
                if(i==1)
                {
                  c.Product__c=prod2.id;  
                }
                
                if(i==2)
                {
                   c.Product__c=prod3.id; 
                }
                
                c.Business_Type__c='PH';
                totalcase.add(c);
                
            } 
        insert totalcase;
        System.debug('CaseTotal'+totalcase);
    }
    static testmethod void finaltest()
    {
        Test.startTest();
        B2C_DA_CaseMigrationBatchClass b =new B2C_DA_CaseMigrationBatchClass();
        id jobID = database.executeBatch(b);
        test.stopTest();
        integer cnt = [select count() from case where (Product__r.Group_Code__c='HOUSEHOLD_PRODUCTS_GR' or Product__r.Group_Code__c='KITCHEN_APPLIANCES_GR' or Product__r.Group_Code__c='SUA_COZINHA_GR')and Business_Type__c='DA'];
        //System.assertEquals(3,cnt);
    }
}