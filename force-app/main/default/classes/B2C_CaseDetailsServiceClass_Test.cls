@isTest
public class B2C_CaseDetailsServiceClass_Test {

    @isTest
    static void testGetCaseFieldApiNames() {     
        B2C_CaseDetailsServiceClass.getCaseFieldApiNames('Case', 'Details');            
        B2C_CaseDetailsServiceClass.getCaseFieldApiNames('Case', 'Hybris');     
        B2C_CaseDetailsServiceClass.getCaseFieldApiNames('Case', 'Product');        
        B2C_CaseDetailsServiceClass.getCaseFieldApiNames('Case', 'WO');      
        B2C_CaseDetailsServiceClass.getCaseFieldApiNames('Case', 'WrapUp');     
    }
}