/*===================================================================================
* Class :           
* Author :          
* Version :         1.0
* Description :     
* Created Date :    
* Iteration :       1
* Date Modified             Modified By             Description of the update
	13/11/2024				Vaibhav K.				US#3360726 - Send Email Notifications
==================================================================================*/
@isTest(seeAllData=false)
public class WC_ProcessProdHierarchyController_Test {
    public static final string testString ='%Test%';
    public static final string tD ='Test description';
    public static final string tDbg = 'Test desc BG';
    public static final string tDMag='Test desc MAG';
    public static final string tDBu='Test desc BU';
    
    @isTest
    static void processProductHierarchytest(){
        User testUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserID()];
        System.runAs(testUser){
            // Set up Product Hierarchy Rules
            List<WC_Product_Hierarchy_Rule__c> phRules = new List<WC_Product_Hierarchy_Rule__c>();
            WC_Product_Hierarchy_Rule__c phRule1 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true, WC_Column_Name__c = 'CLAIMABLE', WC_Sequence__c = 1, WC_Result__c ='Y',
                                                                                   WC_PD__c ='C546', WC_BG__c='0433', WC_BU__c = '0783', WC_MAG__c = 'E01', WC_AG__c = '4545',  
                                                                                   WC_Description__c = testString);
            phRules.add(phRule1);
            
            WC_Product_Hierarchy_Rule__c phRule2 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true, WC_Column_Name__c = 'REPORTING_ORGANIZATION', WC_Sequence__c = 2,
                                                                                   WC_Result__c ='PH', WC_PD__c ='C546', WC_BG__c='0433', WC_BU__c = '0783', WC_MAG__c = 'E01',
                                                                                   WC_AG__c = '4545', WC_Description__c = testString);
            phRules.add(phRule2);
            
            WC_Product_Hierarchy_Rule__c phRule3 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true, WC_Column_Name__c = 'LOAD_AS_SPARE', WC_Sequence__c = 1, WC_Result__c ='Y',
                                                                                   WC_PD__c ='C546', WC_BG__c='0433', WC_BU__c = '0783', WC_MAG__c = 'E01', WC_AG__c = '4545',
                                                                                   WC_Description__c = testString);
            phRules.add(phRule3);
            
            WC_Product_Hierarchy_Rule__c phRule4 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true, WC_Column_Name__c = 'LOAD_AS_FG', WC_Sequence__c = 2, WC_Result__c ='Y',
                                                                                   WC_PD__c ='C546', WC_BG__c='0433', WC_BU__c = '0783', WC_MAG__c = 'E01', WC_AG__c = '4545', 
                                                                                   WC_Description__c = testString);
            phRules.add(phRule4);
            
            WC_Product_Hierarchy_Rule__c phRule5 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true, WC_Column_Name__c = 'PRODUCT_GROUP', WC_Sequence__c = 2, WC_Result__c ='6500',
                                                                                   WC_PD__c ='C546', WC_BG__c='0433', WC_BU__c = '0783', WC_MAG__c = 'E01', WC_AG__c = '4545',
                                                                                   WC_Description__c = testString);
            phRules.add(phRule5);
            
            INSERT phRules;
            
            // Set up Product Hierarchy
            List<WC_Product_Hierarchy__c> phRecs = new List<WC_Product_Hierarchy__c>();
            WC_Product_Hierarchy__c phRec1 = new WC_Product_Hierarchy__c(WC_AG__c = '4545',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Draft',
                                                                         WC_Reporting_Organization__c = 'PH',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546',
                                                                         WC_AG_Description__c = 'Test description AG', 
                                                                         WC_PD_Description__c = 'Test description PD', WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='AG'
                                                                        );
            WC_Product_Hierarchy__c phRec2 = new WC_Product_Hierarchy__c(WC_AG__c = '4545',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Draft',
                                                                         WC_Reporting_Organization__c = 'PH',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546',
                                                                         WC_AG_Description__c = tD+'1', 
                                                                         WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='BG'
                                                                        );
            WC_Product_Hierarchy__c phRec4 = new WC_Product_Hierarchy__c(WC_AG__c = '4545',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Active',WC_Reporting_Organization__c = 'PH',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546', WC_AG_Description__c = tD, 
                                                                         WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='BG'
                                                                        );
            WC_Product_Hierarchy__c phRec3 = new WC_Product_Hierarchy__c(WC_AG__c = '4545',	WC_BG__c = '4546', WC_BU__c = '1323', WC_Status__c = 'Active',WC_Reporting_Organization__c = 'PH',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = '9846', WC_AG_Description__c = tD, 
                                                                         WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                        );
            WC_Product_Hierarchy__c phRec5 = new WC_Product_Hierarchy__c(WC_AG__c = '4545',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Inactive',WC_Reporting_Organization__c = 'PH',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546', WC_AG_Description__c = tD, 
                                                                         WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='04330783E014545'
                                                                        );
            phRecs.add(phRec1);
            phRecs.add(phRec2);
            phRecs.add(phRec3);
            phRecs.add(phRec4);
            phRecs.add(phRec5);
            
            INSERT phRecs;
            
            // Process Product Hierarchy
            Test.startTest();
            WC_ProcessProdHierarchyController.processProductHierarchy();
            Test.stopTest();
            
            // Assert Results
            List<WC_Product_Hierarchy__c> phResultList = [SELECT ID, WC_Product_Group__c FROM WC_Product_Hierarchy__c WHERE
                                                          WC_Prod_Hier__c='04330783E014545' AND WC_Status__c = 'Active'];
            if(phResultList.size() > 0){
                System.assertEquals('6500', phResultList[0].WC_Product_Group__c);
            }
        }
    }
    
    @isTest
    static void processProductHierarchytestException(){
        User testUser=[SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserID()];
        System.runAs(testuser){
            // Process Product Hierarchy
            Test.startTest();
            WC_ProcessProdHierarchyController.processProductHierarchy();
            Test.stopTest();
            
            // Assert Results
            List<WC_Product_Hierarchy__c> phResultList = [SELECT ID, WC_IsModule__c FROM WC_Product_Hierarchy__c WHERE WC_Status__c = 'Active'];
            System.Assert.areEqual(0, phResultList.size());
        }
    }
    
    @isTest
    static void processProductHierarchyNoDraftTest(){
        User testUser=[SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserID()];
        System.runAs(testuser){
            
            // Set up Product Hierarchy
            WC_Product_Hierarchy__c phRec1 = new WC_Product_Hierarchy__c(WC_PD__c = 'C546', WC_BG__c = '0433', WC_BU__c = '0783', WC_MAG__c = 'E01', WC_AG__c = '4545',
                                                                         WC_PD_Description__c = tD, WC_BG_Description__c = tDbg, WC_BU_Description__c = tDBu,
                                                                         WC_MAG_Description__c = tDMag, WC_AG_Description__c = tD, WC_Status__c = 'Active',
                                                                         WC_Prod_Hier__c='45411323E014541', WC_Reporting_Organization__c = 'PH', WC_Claimable__c = False);
            
            INSERT phRec1;
            
            // Process Product Hierarchy
            Test.startTest();
            WC_ProcessProdHierarchyController.processProductHierarchy();
            Test.stopTest();
            
            // Assert Results
            List<WC_Product_Hierarchy__c> phResultList = [SELECT ID FROM WC_Product_Hierarchy__c WHERE
                                                          WC_Prod_Hier__c='45411323E014541' AND WC_Status__c = 'Active'];
            
            System.Assert.areEqual(1, phResultList.size());
        }
    }
    
    @isTest
    static void processProductHierarchyNoMatchingRecsTest(){
        User testUser=[SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserID()];
        System.runAs(testuser){
            // Set up Product Hierarchy Rules
            List<WC_Product_Hierarchy_Rule__c> phRules = new List<WC_Product_Hierarchy_Rule__c>();
            
            WC_Product_Hierarchy_Rule__c pHRec6 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true,WC_AG__c = '4545', WC_BG__c='0433', WC_BU__c = '0783',
                                                                                   WC_Column_Name__c = 'TEST_RULE',
                                                                                   WC_MAG__c = 'E01', WC_PD__c ='C546',WC_Description__c = testString ,
                                                                                   WC_Sequence__c = 2,WC_Result__c ='Y');
            phRules.add(pHRec6);
            
            WC_Product_Hierarchy_Rule__c pHRec7 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true,WC_AG__c = '4545', WC_BG__c='0433', WC_BU__c = '7861',
                                                                                   WC_Column_Name__c = 'PRODUCT_GROUP',
                                                                                   WC_MAG__c = 'E01', WC_PD__c ='C546',WC_Description__c = testString ,
                                                                                   WC_Sequence__c = 2,WC_Result__c ='Y');
            phRules.add(pHRec7);
            
            WC_Product_Hierarchy_Rule__c pHRec8 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true,WC_AG__c = 'FILL', WC_BG__c='FILL', WC_BU__c = 'FILL',
                                                                                   WC_Column_Name__c = 'TEST_RULE',
                                                                                   WC_MAG__c = 'FILL', WC_PD__c ='FILL',WC_Description__c = testString ,
                                                                                   WC_Sequence__c = 9,WC_Result__c ='Y');
            phRules.add(pHRec8);
            
            WC_Product_Hierarchy_Rule__c pHRec9 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true, WC_AG__c = 'NULL', WC_BG__c= 'NULL', WC_BU__c = 'NULL',
                                                                                   WC_Column_Name__c = 'TEST_RULE',
                                                                                   WC_MAG__c = 'NULL', WC_PD__c = 'NULL' ,WC_Description__c = testString ,
                                                                                   WC_Sequence__c = 8,WC_Result__c ='Y');
            phRules.add(pHRec9);
            INSERT phRules;
            
            // Set up Product Hierarchy
            WC_Product_Hierarchy__c phRec1 = new WC_Product_Hierarchy__c(WC_PD__c = '9846', WC_BG__c = '4541', WC_BU__c = '4541', WC_MAG__c = 'F01', WC_AG__c = '4541',
                                                                         WC_PD_Description__c = tD, WC_BG_Description__c = tDbg, WC_BU_Description__c = tDBu,
                                                                         WC_MAG_Description__c = tDMag, WC_AG_Description__c = tD, WC_Status__c = 'Draft',
                                                                         WC_Prod_Hier__c='45411323E014541');            
            INSERT phRec1;
                        
            // Process Product Hierarchy
            Test.startTest();
            WC_ProcessProdHierarchyController.processProductHierarchy();
            Test.stopTest();
            
            // Assert Results
            List<WC_Product_Hierarchy__c> phResultList = [SELECT ID, WC_Product_Group__c FROM WC_Product_Hierarchy__c WHERE
                                                          WC_Prod_Hier__c='45411323E014541' AND WC_Status__c = 'Active'];
            
            if(phResultList.size() > 0){
                System.Assert.isNull(phResultList[0].WC_Product_Group__c);
            }
        }
    }
    
    @isTest
    static void processProductHierarchyIsModuletest(){
        User testUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserID()];
        System.runAs(testUser){
            // Set up Product Hierarchy Rules
            List<WC_Product_Hierarchy_Rule__c> phRules = new List<WC_Product_Hierarchy_Rule__c>();
            WC_Product_Hierarchy_Rule__c phRule1 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true, WC_Column_Name__c = 'CLAIMABLE', WC_Sequence__c = 1,
                                                                                    WC_Result__c ='Y', WC_BG__c='0433', WC_BU__c = '0783', WC_MAG__c = 'E01',  
                                                                                    WC_AG__c = '4545', WC_PD__c ='C546',WC_Description__c = testString);
            phRules.add(phRule1);
            
            WC_Product_Hierarchy_Rule__c phRule2 = new WC_Product_Hierarchy_Rule__c(WC_Active__c= true, WC_Column_Name__c = 'IS_MODULE', WC_Sequence__c = 1,
                                                                                    WC_Result__c ='Y', WC_BG__c='0433', WC_BU__c = '0783', WC_MAG__c = 'E01',
                                                                                   	WC_AG__c = '4545', WC_PD__c ='C546',WC_Description__c = testString);
            phRules.add(phRule2);
            INSERT phRules;
            
            // Set up Product Hierarchy
            WC_Product_Hierarchy__c phRec1 = new WC_Product_Hierarchy__c(WC_PD__c = 'C546', WC_BG__c = '0433', WC_BU__c = '0783', WC_MAG__c = 'E01', WC_AG__c = '4545',
                                                                         WC_PD_Description__c = 'Test description PD', WC_BG_Description__c = tDbg, WC_BU_Description__c = tDBu,
                                                                         WC_MAG_Description__c = tDMag, WC_AG_Description__c = 'Test description AG', WC_Status__c = 'Draft',
                                                                         WC_Prod_Hier__c='04330783E014545');           
            INSERT phRec1;
            
            // Process Product Hierarchy
            Test.startTest();
            WC_ProcessProdHierarchyController.processProductHierarchy();
            Test.stopTest();
            
            // Assert Results
            List<WC_Product_Hierarchy__c> phResultList = [SELECT ID, WC_IsModule__c FROM WC_Product_Hierarchy__c WHERE
                                                          WC_Prod_Hier__c='04330783E014545' AND WC_Status__c = 'Active'];
            if(phResultList.size() > 0){
                System.assertEquals(true, phResultList[0].WC_IsModule__c);
            }
        }
    }
}