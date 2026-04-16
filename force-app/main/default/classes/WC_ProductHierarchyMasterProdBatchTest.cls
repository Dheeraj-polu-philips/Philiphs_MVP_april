/*===================================================================================
* Class :           WC_ProductHierarchyMasterProdBatchTest
* Author :			Vaibhav Khodankar 
* Version :         1.0
* Description :     Test class for WC_ProductHierarchyMasterProductBatch
* Created Date :    2025-April-28
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@isTest(seeAllData=false)
public class WC_ProductHierarchyMasterProdBatchTest {
    public static final string TEST_STRING = '%Test%';
    public static final string TD = 'Test description';
    public static final string TDBG = 'Test desc BG';
    public static final string TDMAG = 'Test desc MAG';
    public static final string TDBU = 'Test desc BU';
    public static final string TDAG = 'Test description AG';
    public static final string TDPD = 'Test description PD';
    
    @isTest
    static void productHierarchyMPBatchTestPositive(){
        User testUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserID()];
        System.runAs(testUser){
		
            // Set up Product Hierarchy records.
            List<WC_Product_Hierarchy__c> phRecs = new List<WC_Product_Hierarchy__c>();
            WC_Product_Hierarchy__c phRec1 = new WC_Product_Hierarchy__c(WC_AG__c = '4545',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Active',
                                                                         WC_Reporting_Organization__c = 'PH',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546',
                                                                         WC_AG_Description__c = TDAG, 
                                                                         WC_PD_Description__c = TDPD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu, WC_Prod_Hier__c='04330783E014545',
																		 WC_Update_Master_Products__c = TRUE);
																		 
            WC_Product_Hierarchy__c phRec2 = new WC_Product_Hierarchy__c(WC_AG__c = '4546',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Active',
                                                                         WC_Reporting_Organization__c = 'PH',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546',
                                                                         WC_AG_Description__c = TDAG, 
                                                                         WC_PD_Description__c = TDPD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu, WC_Prod_Hier__c='04330783E014546');
																		 
            
            phRecs.add(phRec1);
            phRecs.add(phRec2);            
            INSERT phRecs;
			
			// Set up Master Product records.
            List<Master_Product__c> mpRecs = new List<Master_Product__c>();
            Master_Product__c mpRec1 = new Master_Product__c(Name = 'Test Product1', ProductIdPFS__c = 'TEST_PRODUCT1', WC_Product_Hierarchy__c ='04330783E014545');
																		 
            Master_Product__c mpRec2 = new Master_Product__c(Name = 'Test Product2', ProductIdPFS__c = 'TEST_PRODUCT2', WC_Product_Hierarchy__c ='04330783E014546');
			 
            mpRecs.add(mpRec1);
            mpRecs.add(mpRec2);            
            INSERT mpRecs;
            
            WC_Product_Hierarchy__c phRec3 = new WC_Product_Hierarchy__c(WC_AG__c = '4546',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Inactive',
                                                                         WC_Reporting_Organization__c = 'PH',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546',
                                                                         WC_AG_Description__c = TDAG, 
                                                                         WC_PD_Description__c = TDPD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu, WC_Prod_Hier__c='04330783E014546',
																		 WC_Update_Master_Products__c = TRUE);
            INSERT phRec3;
            
            // Process Product Hierarchy
            Test.startTest();
            WC_ProductHierarchyMasterProductBatch nextBatch = new WC_ProductHierarchyMasterProductBatch();
			Database.executeBatch(nextBatch, 200);
            
            String cronExp = '0 0 0 15 3 ? *';
    		System.schedule('PH Master Product Update Batch Test', cronExp, nextBatch);
            Test.stopTest();
            
            // Assert Results
            List<Master_Product__c> mpActiveResultList = [SELECT ID, WC_Prod_Hier_Lookup__c, Article_Group_Name__c FROM Master_Product__c WHERE WC_Product_Hierarchy__c = '04330783E014545'];
            if(mpActiveResultList.size() > 0){
                System.assertEquals('Test description AG', mpActiveResultList[0].Article_Group_Name__c);
            }
			
			List<Master_Product__c> mpInactiveResultList = [SELECT ID, WC_Prod_Hier_Lookup__c, Article_Group_Name__c FROM Master_Product__c WHERE WC_Product_Hierarchy__c = '04330783E014546'];
            if(mpInactiveResultList.size() > 0){
                System.assertEquals(null, mpInactiveResultList[0].WC_Prod_Hier_Lookup__c);
            }
        }
    }
}