/**
@Classname :       B2C_AccountDAOTest
@Description :     This test class is written to cover getassetLst(). 
@Author:           Sandip Padekar
@Last Modified:    09/05/2014
**/

@isTest
public class B2C_AssetDAOTest{
    
    /**
    @Description: Covers getassetLst,insertAssetList methods.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void getAssetRecordTest() {
        List<Asset> assetList = new List<Asset>();
        List<Asset> newAssetList = new List <Asset>(); 
        Set<Id> assetId = new Set<Id>(); 
        List<Case> caseLst = new List <Case>(); 
        Set<Id> caseId = new Set<Id>();
        B2C_WorkOrderClass.WorkOrderWrapperObject workOrderInformation = new B2C_WorkOrderClass.WorkOrderWrapperObject(); 
        List<Account> accList = new List<Account>();
        accList = B2C_TestDataUtility.getPersonAccountData();
        Product2 getProduct = B2C_TestDataUtility.getProductjanRain();
        insert getProduct;
        insert accList;
        Asset asst =B2C_TestDataUtility.getAssetData(accList[0].id,getProduct.id);
        List<id> accIDList = new List<id>();
        for(Account acc: accList)
        {
            accIDList.add(acc.id);
        }
        workOrderInformation = B2C_TestDataUtility.workOrderInfo(workOrderInformation);
                
        test.startTest();
        asst.SerialNumber='123';
        assetList.add(asst);
        insert assetList;
        assetId.add(assetList[0].id);
        newAssetList =B2C_AssestDAO.getassetLst('123');
        System.assertEquals (newAssetList[0].id,assetList[0].id);
        B2C_AssestDAO.getassetLst('*****');
        B2C_AssestDAO.insertAssetList(workOrderInformation, assetList);
        newAssetList=B2C_AssestDAO.getassetLst(assetId);
        System.assertEquals (newAssetList[0].id,assetList[0].id);
        B2C_AssestDAO.getassetLst('');
        B2C_AssestDAO.getAccountAssetList(accIDList);
        System.assertEquals (newAssetList[0].id,assetList[0].id);
        List<id> listAccid = new list<id>();
         /*Aarti J : As per the clayton code review comments, commenting below hardcoded id,
        Ideally here account Id (test data) should be provided but here user id is passed*/
        //listAccid.add('500m0000001ynj2');
        B2C_AssestDAO.getAccountAssetList(listAccid);
        System.assertEquals (newAssetList[0].id,assetList[0].id);
        B2C_AssestDAO.getWorkOrderAssetInfo(newAssetList[0].id);
        System.assertEquals (newAssetList[0].id,assetList[0].id);
        B2C_AssestDAO.getWorkOrderAssetInfo(asst.serialNumber,getProduct.id,asst.AccountId);
        System.assertEquals (newAssetList[0].id,assetList[0].id);
        B2C_AssestDAO.getWorkOrderAssetInfoByProductname(asst.serialNumber,asst.Product2.Name,asst.AccountId);
        System.assertEquals (newAssetList[0].id,assetList[0].id);
        B2C_AssestDAO.getWorkOrderAssetInfoByOrder(asst.serialNumber,getProduct.id,asst.AccountId);
        System.assertEquals (newAssetList[0].id,assetList[0].id);
        B2C_AssestDAO.updateWOAsset(workOrderInformation, newAssetList[0]);
        B2C_AssestDAO.insertWOAsset(workOrderInformation, newAssetList[0]);
        System.assertEquals (newAssetList[0].id,assetList[0].id);
        test.stopTest();
       
    }
    
}