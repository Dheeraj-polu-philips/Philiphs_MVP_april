/*===================================================================================
* Class :           WC_ProductHierarchyProduct2BatchTest
* Author :			Vaibhav Khodankar 
* Version :         1.0
* Description :     Test class for WC_ProductHierarchyProduct2Batch
* Created Date :    2025-April-28
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@isTest(seeAllData=false)
private class WC_ProductHierarchyProduct2BatchTest {
    public static final string TEST_STRING ='%Test%';
    public static final string TD ='Test description';
    public static final string TDBG = 'Test desc BG';
    public static final string TDMAG='Test desc MAG';
    public static final string TDBU='Test desc BU';
    public static final string TDAG = 'Test description AG';
    public static final string TDPD = 'Test description PD';
    
    @isTest
    static void productHierarchyMPBatchTestPositive(){
        User testUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserID()];
        System.runAs(testUser){
            
            // Set up Master Product records.
            List<Product2> mpRecs = new List<Product2>();
            Product2 mpRec1 = new Product2(Name = 'Test SparePart1', Business_Group_Code__c = '0433', Business_Unit_Code__c = '0783',
            Main_Article_Group_Code__c = 'E01', Article_Group_Code__c = '4545', Business_Group__c = tDbg, Business_Unit__c = tDBu, Main_Article_Group__c = tDMag);
            
            Product2 mpRec2 = new Product2(Name = 'Test SparePart1', Business_Group_Code__c = '0433', Business_Unit_Code__c = '0783',
            Main_Article_Group_Code__c = 'E01', Article_Group_Code__c = '4546');
            
            mpRecs.add(mpRec1);
            mpRecs.add(mpRec2);            
            INSERT mpRecs;
            
            // Set up Product Hierarchy records.
            List<WC_Product_Hierarchy__c> phRecs = new List<WC_Product_Hierarchy__c>();
            WC_Product_Hierarchy__c phRec1 = new WC_Product_Hierarchy__c(WC_AG__c = '4545',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Active',
                                                                         WC_Reporting_Organization__c = 'PH',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546',
                                                                         WC_AG_Description__c = TDAG, 
                                                                         WC_PD_Description__c = TDPD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu, WC_Prod_Hier__c='04330783E014545',
                                                                         WC_Update_Product2__c = TRUE);
            
            WC_Product_Hierarchy__c phRec2 = new WC_Product_Hierarchy__c(WC_AG__c = '4546',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Inactive',
                                                                         WC_Reporting_Organization__c = 'PH',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546',
                                                                         WC_AG_Description__c = TDAG, 
                                                                         WC_PD_Description__c = TDPD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu, WC_Prod_Hier__c='04330783E014546',
                                                                         WC_Update_Product2__c = TRUE);
            
            
            phRecs.add(phRec1);
            phRecs.add(phRec2);            
            INSERT phRecs;
            
            // Process Product Hierarchy
            Test.startTest();
            WC_ProductHierarchyProduct2Batch nextBatch = new WC_ProductHierarchyProduct2Batch();
            Database.executeBatch(nextBatch, 200);
            
            String cronExp = '0 0 0 15 3 ? *';
            System.schedule('PH Product2 Update Batch Test', cronExp, nextBatch);
            Test.stopTest();
            
            // Assert Results
            List<Product2> mpActiveResultList = [SELECT ID, Business_Group__c, WC_Product_Hier_Formula__c FROM Product2 WHERE Article_Group__c = '4545'];
            if(mpActiveResultList.size() > 0){
                System.assertEquals(tDbg, mpActiveResultList[0].Business_Group__c);
            }
            
            List<Product2> mpInactiveResultList = [SELECT ID, Business_Group__c, WC_Product_Hier_Formula__c FROM Product2 WHERE Article_Group__c = '4546'];
            if(mpInactiveResultList.size() > 0){ 
                System.assertEquals('', mpInactiveResultList[0].Business_Group__c);
            }
        }
    }
}