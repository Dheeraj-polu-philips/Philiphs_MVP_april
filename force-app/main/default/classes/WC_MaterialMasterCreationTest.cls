@isTest
public class WC_MaterialMasterCreationTest {

    public static WC_Product_Hierarchy__c objProdHier;
    public static String strURL = 'services/apexrest/createMaterialMaster/v1';

    public static void setupTestData() {
        objProdHier = WC_TestDataFactory.createProductHierarchy(true,1)[0];
    }
    
    @isTest
    static void processPostReqTestMethod(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            // Set up a test request
            RestRequest req = new RestRequest();
            req.requestUri = strURL;
            req.httpMethod = 'POST';
            RestContext.request = req;
            
            // Set up a test response
            RestResponse res = new RestResponse();
            res.statusCode =200;
            RestContext.response= res;
            
            Test.startTest();
                WC_MaterialMasterCreation.processPostReq();
            Test.stopTest();
        }
    }
    
    @isTest
    static void validateInputPayloadTestMethod() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            setupTestData();
            List<WC_Product_Hierarchy__c> lstPH = [Select id, WC_Load_As_FG__c,WC_Load_As_Spare__c from WC_Product_Hierarchy__c limit 1];
            if(lstPH.size()>0){
                lstPH[0].WC_Load_As_FG__c=True;
                update lstPH;
            }
            
            WC_MaterialMasterRequestWrapper.Material mat = new WC_MaterialMasterRequestWrapper.Material();
            mat.MaterialNo = 'Test1';
            mat.Product = 'Product A';
            mat.ProdHier = objProdHier != null && objProdHier.WC_Prod_Hier__c != null ? objProdHier.WC_Prod_Hier__c : '';
            mat.ModelDesc = 'Model X';
            mat.RelHaz = 'No';
            mat.MaterialGrp = 'Group1';
            mat.DelFlag = 'N';
            mat.EanNum = 'EAN123';
            mat.EanInd = 'I1';
            mat.EanCat = 'C1';
            mat.HazMatNo = 'HZ001';
            mat.UniquePSANo = 'PSA123';
            mat.SalesOrg = 'IN16';
            mat.DChannel = '04';
            mat.Division = 'PH';
            mat.DChainStatusDt = '2025-04-30';
            mat.DChainStatus = 'Active';
            mat.SalesUnit = 'Each';
            mat.PA1 = 'P1';
            mat.PA2 = 'P2';
            mat.PA3 = 'P3';
            mat.PA4 = 'P4';
            mat.PA5 = 'P5';
            mat.PA6 = 'P6';
            mat.PA7 = 'P7';
            mat.PA8 = 'P8';
            mat.PA9 = 'P9';
            mat.PA10 = 'P10';
            mat.Claimable = 'Yes';
            mat.MaterialDesc = 'Test Material';
            mat.DelFlagDChain = 'N';
            mat.MatType = 'TypeA';

            WC_MaterialMasterRequestWrapper wrapper = new WC_MaterialMasterRequestWrapper();
            wrapper.Material = new List<WC_MaterialMasterRequestWrapper.Material>{ mat };
            
            // Set up a test request
            RestRequest req = new RestRequest();
            req.requestUri = strURL;
            req.httpMethod = 'POST';
            req.requestBody = Blob.valueOf(JSON.serializePretty(wrapper));
            RestContext.request = req;
            
            // Set up a test response
            RestResponse res = new RestResponse();
            res.statusCode =200;
            RestContext.response= res;

            Test.startTest();
                WC_MaterialMasterCreation.processPostReq();
                WC_MaterialMasterCreation.validateInputPayload(wrapper);
            Test.stopTest();
        }
    }
    
    @isTest
    static void validateInputPayloadTestMethodNew() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            setupTestData();
            List<WC_Product_Hierarchy__c> lstPH = [Select id, WC_Load_As_FG__c,WC_Load_As_Spare__c from WC_Product_Hierarchy__c limit 1];
            if(lstPH.size()>0){
                lstPH[0].WC_Load_As_Spare__c=True;
                update lstPH;
            }
            
            WC_MaterialMasterRequestWrapper.Material mat = new WC_MaterialMasterRequestWrapper.Material();
            mat.MaterialNo = 'Test1';
            mat.Product = 'Product A';
            mat.ProdHier = objProdHier != null && objProdHier.WC_Prod_Hier__c != null ? objProdHier.WC_Prod_Hier__c : '';
            mat.ModelDesc = 'Model X';
            mat.RelHaz = 'No';
            mat.MaterialGrp = 'Group1';
            mat.DelFlag = 'N';
            mat.EanNum = 'EAN123';
            mat.EanInd = 'I1';
            mat.EanCat = 'C1';
            mat.HazMatNo = 'HZ001';
            mat.UniquePSANo = 'PSA123';
            mat.SalesOrg = 'IN16';
            mat.DChannel = '04';
            mat.Division = 'PH';
            mat.DChainStatusDt = '2025-04-30';
            mat.DChainStatus = 'Active';
            mat.SalesUnit = 'Each';
            mat.PA1 = 'P1';
            mat.PA2 = 'P2';
            mat.PA3 = 'P3';
            mat.PA4 = 'P4';
            mat.PA5 = 'P5';
            mat.PA6 = 'P6';
            mat.PA7 = 'P7';
            mat.PA8 = 'P8';
            mat.PA9 = 'P9';
            mat.PA10 = 'P10';
            mat.Claimable = 'Yes';
            mat.MaterialDesc = 'Test Material';
            mat.DelFlagDChain = 'N';
            mat.MatType = 'TypeA';

            WC_MaterialMasterRequestWrapper wrapper = new WC_MaterialMasterRequestWrapper();
            wrapper.Material = new List<WC_MaterialMasterRequestWrapper.Material>{ mat };
            
            // Set up a test request
            RestRequest req = new RestRequest();
            req.requestUri = strURL;
            req.httpMethod = 'POST';
            req.requestBody = Blob.valueOf(JSON.serializePretty(wrapper));
            RestContext.request = req;
            
            // Set up a test response
            RestResponse res = new RestResponse();
            res.statusCode =200;
            RestContext.response= res;

            Test.startTest();
                WC_MaterialMasterCreation.processPostReq();
            Test.stopTest();
        }
    }
}