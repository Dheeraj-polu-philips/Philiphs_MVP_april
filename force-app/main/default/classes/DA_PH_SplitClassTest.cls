/*===================================================================================================================
*Class			  :  DA_PH_SplitClassTest
*Author           :  Anustup Biswal
*Version		  :	 1.0
*Description      :  Test class for DA_PH_SplitClass
*Created Date     :  15-Jul-2021
*Date Modified             Modified By             Description of the update

=====================================================================================================================*/
@isTest(seeAllData=false)
public class DA_PH_SplitClassTest {
@isTest
    public static void checkBusinessType()
    {
        Product2 Prods = B2C_DA_Utility.getsplitDA();
        insert Prods;
        Id caseRecTyp = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        Case case1=new case();
        case1.RecordTypeId=caseRecTyp;
        case1.Product__c=Prods.Id;
        insert case1;
        List<Case> caseList= new List<Case>();
        caseList.add(case1);
        Test.startTest();
        System.debug('caselist'+caseList);
        DA_PH_SplitClass.splitDA(caseList);
        
        Test.stopTest();
        System.assertEquals('DA',caseList[0].Business_Type__c);
    }
}