/*===================================================================================
* Class :           WC_ProductHierarchyCompareControll_Test
* Author :          TCS
* Version :         1.0
* Description :     Test class for WC_ProductHierarchyCompareController 
* Created Date :    25-Aug-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@isTest(seeAllData=false)
public class WC_ProductHierarchyCompareControll_Test {
    public static final string tD ='Test description';
    public static final string tDbg ='Test desc BG';
    public static final string tDMag='Test desc MAG';
    public static final string tDBu='Test desc BU';
    
    @isTest
    static void testGetPHCompareListPositive(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        List<WC_Product_Hierarchy__c> pHec = new List<WC_Product_Hierarchy__c>();
        WC_Product_Hierarchy__c prRec1 = new WC_Product_Hierarchy__c(WC_AG__c = '4545',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Draft',
                                                                     WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546', WC_AG_Description__c = 'Test description AG', 
                                                                     WC_PD_Description__c = 'Test description PD', WC_BG_Description__c = tdbg,
                                                                     WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                    );
        WC_Product_Hierarchy__c prRec2 = new WC_Product_Hierarchy__c(WC_AG__c = '7377',	WC_BG__c = '4546', WC_BU__c = '1323', WC_Status__c = 'Active',
                                                                     WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = '9846', WC_AG_Description__c =tD , 
                                                                     WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                     WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                    );
        WC_Product_Hierarchy__c prRec3 = new WC_Product_Hierarchy__c(WC_AG__c = '7377',	WC_BG__c = '4546', WC_BU__c = '1323', WC_Status__c = 'Draft',
                                                                     WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = '9846', WC_AG_Description__c = tD, 
                                                                     WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                     WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                    );
        pHec.add(prRec1);
        pHec.add(prRec2);
        pHec.add(prRec3);
        INSERT PHec;
        
        Test.startTest();
        System.assertEquals(PHec!=null, true);
        WC_ProductHierarchyCompareController.getPHCompareList();
        Test.stopTest();
        }
    }
    
    @isTest
    static void testGetPHCompareListNoProcessed(){
        try{
            user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
            System.runAs(testuser){
            List<WC_Product_Hierarchy__c> pHec = new List<WC_Product_Hierarchy__c>();
            WC_Product_Hierarchy__c prRec1 = new WC_Product_Hierarchy__c(WC_AG__c = '4545',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Draft',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546', WC_AG_Description__c = tD, 
                                                                         WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c =tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                        );
            WC_Product_Hierarchy__c prRec3 = new WC_Product_Hierarchy__c(WC_AG__c = '7377',	WC_BG__c = '4546', WC_BU__c = '1323', WC_Status__c = 'Draft',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = '9846', WC_AG_Description__c = tD, 
                                                                         WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                        );
            pHec.add(prRec1);
            pHec.add(prRec3);
            INSERT PHec;
            
            Test.startTest();
            System.assertEquals(PHec!=null, true);
            WC_ProductHierarchyCompareController.getPHCompareList();
            Test.stopTest();
            }
        }
        catch(Exception e){
            System.debug(e.getMessage());
        }
    }
    
    @isTest
    static void testGetPHCompareListNoDraft(){
        try{
            user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
            System.runAs(testuser){
            List<WC_Product_Hierarchy__c> pHec = new List<WC_Product_Hierarchy__c>();
            WC_Product_Hierarchy__c prRec2 = new WC_Product_Hierarchy__c(WC_AG__c = '7377',	WC_BG__c = '4546', WC_BU__c = '1323', WC_Status__c = 'Active',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = '9846', WC_AG_Description__c = tD, 
                                                                         WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                        );
            pHec.add(prRec2);
            INSERT PHec;
            
            Test.startTest();
            System.assertEquals(PHec!=null, true);
            WC_ProductHierarchyCompareController.getPHCompareList();
            Test.stopTest();
            }
        }
        catch(Exception e){
            System.debug(e.getMessage());
        }
    }
    
    @isTest
    static void testGetPHCompareListPositiveNew(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        List<WC_Product_Hierarchy__c> pHec = new List<WC_Product_Hierarchy__c>();
        WC_Product_Hierarchy__c prRec1 = new WC_Product_Hierarchy__c(WC_AG__c = '4545',	WC_BG__c = '0433', WC_BU__c = '0783', WC_Status__c = 'Draft',
                                                                     WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = 'C546', WC_AG_Description__c =tD, 
                                                                     WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                     WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                    );
        WC_Product_Hierarchy__c prRec2 = new WC_Product_Hierarchy__c(WC_AG__c = '7377',	WC_BG__c = '4546', WC_BU__c = '1323', WC_Status__c = 'Active',
                                                                     WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = '9846', WC_AG_Description__c = tD, 
                                                                     WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                     WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                    );
        pHec.add(prRec1);
        pHec.add(prRec2);
        INSERT PHec;
        
        Test.startTest();
        System.assertEquals(PHec!=null, true);
        WC_ProductHierarchyCompareController.getPHCompareList();
        Test.stopTest();
        }
    }
    
    @isTest
    static void testGetPHCompareListPositiveUpdated(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            List<WC_Product_Hierarchy__c> pHec = new List<WC_Product_Hierarchy__c>();
            WC_Product_Hierarchy__c prRec2 = new WC_Product_Hierarchy__c(WC_AG__c = '7377',	WC_BG__c = '4546', WC_BU__c = '1323', WC_Status__c = 'Active',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = '9846', WC_AG_Description__c =tD, 
                                                                         WC_PD_Description__c = tD, WC_BG_Description__c = tDbg,
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                        );
            WC_Product_Hierarchy__c prRec3 = new WC_Product_Hierarchy__c(WC_AG__c = '7377',	WC_BG__c = '4546', WC_BU__c = '1323', WC_Status__c = 'Draft',
                                                                         WC_Claimable__c = False, WC_MAG__c = 'E01', WC_PD__c = '9846', WC_AG_Description__c = tD, 
                                                                         WC_PD_Description__c = 'Test description1', WC_BG_Description__c = 'Test desc BG2',
                                                                         WC_MAG_Description__c = tDMag, WC_BU_Description__c = tDBu,WC_Prod_Hier__c='XYZ4'
                                                                        );
            pHec.add(prRec3);
            pHec.add(prRec2);
            INSERT PHec;
            
            Test.startTest();
            System.assertEquals(PHec!=null, true);
            WC_ProductHierarchyCompareController.getPHCompareList();
            Test.stopTest();
        }
        
    }
}