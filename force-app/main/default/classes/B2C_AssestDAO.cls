/**
@Classname :       B2C_AssetDAO
@Description :     This class is written to perform query/DML operation on Asset Object.
@Author:           Anurag Singh
@Last Modified:    05/28/2014
**/
/** Modification Log ===================================================================================================
   Date                       Author                           Modification description 
04 July 2019        Rahul Gupta			 US-295738 - SR Number Issue/Adding Null check	
**/
public with sharing class B2C_AssestDAO {
    
    /**
    @Description: Queries the  Asset where serial Number Matches on the Asset Object
    @Return:      List of Asset 
    **/
    public static List<Asset> getassetLst(String SerialNumber) {
        List<Asset> assetLst= new List<Asset>();
        try {
				/* Missing SR : Snehal Raut : 04-12-19 : Added query limit 50k*/															
            assetLst = [SELECT Id,Product2Id,SerialNumber,AccountID FROM Asset WHERE SerialNumber =:serialNumber limit 50000];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return assetLst;
    }
    
    /**
    @Description: Queries the  Assest where asset Id Matches on the Assest set
    @Return:      List of Assest 
    Author:       Neha Garg
    **/
    public static List<Asset> getassetLst(Set<Id> assetSet) {
        List<Asset> assetLst= new List<Asset>();
        try {
            assetLst = [Select id,Product2Id  from Asset where asset.id in: assetSet];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return assetLst;
    }
    
    /**
    @Description: Inserts a List of Asset
    @Return:      List of Assest 
    Author:       Mousumi Parvin
    **/
    public static List<Asset> insertAssetList(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation,List<Asset> assetList) {
         List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();
        try {
            insert assetList;
        }catch(Exception ex) {
            system.debug('DML Exception occurs ' + ex);
            WorkOrderClassList.add(WorkOrderInformation);
            system.debug('List is-->'+WorkOrderClassList);
            B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf(ex));
        }
        return assetList;
    }
     /**
    @Description: Get Asset List base on accounts 
    @Return:      List of Assest 
    Author:       Abhik Lall
    **/
    public static List<Asset> getAccountAssetList(List<id> accountIdList) {
       
        List<Asset> assetLst= new List<Asset>();
        try {
            assetLst = [Select id,name,Product_UUID__c,SerialNumber,Product2.name,Product2Id from Asset where accountID in: accountIdList];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return assetLst;
    }
    /**
     @Description: Get Asset List base on accounts 
    @Return:      List of Assest 
    Author:       Abhik Lall
    **/
    public static Asset getWorkOrderAssetInfo(Id assetId) {
       
        Asset workOrderAsset= new Asset();
        try {
            workOrderAsset= [select id, Contract_Number__c, PurchaseDate,Extended_Warranty__c, CreatedDate,product2.ProductCode,Product2Id from Asset where Id=:assetId limit 1];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return workOrderAsset;
    }
    /**
     @Description: Get Asset List base on accounts 
    @Return:      List of Assest 
    Author:       Abhik Lall
    **/
    public static Asset getWorkOrderAssetInfo(string serialNumber,id ProductId,Id AccountId) {
        system.debug('serialnumber'+serialNumber);
        system.debug('prod id'+ProductId);
        system.debug('acc id'+AccountId);
        Asset workOrderAsset;
        List<Case> ListofOpenWO = new List<Case>();
        try {
            //US-295738 - SR Number Issue/Adding Null check
            if(serialNumber != null && ProductId != null && AccountId != null)
                workOrderAsset= [select CreatedDate,Product2.name, id,Name,PurchaseDate,Product2Id,SerialNumber,AccountId, Contract_Number__c, Extended_Warranty__c from Asset where serialNumber=:serialNumber and  Product2id=:ProductId and AccountId=:AccountId limit 1];
            if(workorderAsset != Null){
                return workOrderAsset;
            }
           
        
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return null;
    }
    /**
     @Description: Get Asset List base on accounts 
    @Return:      List of Assest 
    Author:       Abhik Lall
    **/
    public static Asset getWorkOrderAssetInfoByOrder(string serialNumber,id ProductId,Id AccountId) {
        system.debug('serialnumber'+serialNumber);
        system.debug('prod id'+ProductId);
        system.debug('acc id'+AccountId);
        Asset workOrderAsset;
        List<Case> ListofOpenWO = new List<Case>();
        try {
            workOrderAsset= [select CreatedDate,Product2.name, id,Name,Product2Id,SerialNumber,AccountId, Contract_Number__c, Extended_Warranty__c from Asset where serialNumber=:serialNumber and  Product2id=:ProductId and AccountId=:AccountId limit 1];
            if(workorderAsset != Null)
            {
              ListofOpenWO = [Select Id from Case where Status !=:'Closed' AND AccountId != Null AND Work_Order_Type__c != Null AND Workshop__c != Null AND AssetId=:workOrderAsset.Id ];
              if(ListofOpenWO.size()>0)
              {
                return workOrderAsset;
                //system.debug('Duplicate Asset Created');
              }
              else
              {
                return Null;
                
              }
            } 
        
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return workOrderAsset;
    }
    
    /**
     @Description: Get Asset List base on accounts 
    @Return:      List of Assest 
    Author:       Abhik Lall
    **/
    public static Asset getWorkOrderAssetInfoByProductname(string serialNumber,string productname,Id AccountId) {
       
        Asset workOrderAsset;
        try {
            workOrderAsset= [select CreatedDate,Product2.name, id,Name,Product2Id,SerialNumber,AccountId, Contract_Number__c, Extended_Warranty__c from Asset where serialNumber=:serialNumber and  Product2.name=:productname and AccountId=:AccountId limit 1];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return workOrderAsset;
    }
    
    public static Asset updateWOAsset(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation, Asset asst)
    {
        List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();
        try
        {
            database.update(asst);
        }
        catch (Exception ex)
        {
            system.debug('Update Failed: '+ex);
            WorkOrderClassList.add(WorkOrderInformation);
            system.debug('List is-->'+WorkOrderClassList);
            B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf(ex));
        }
        return asst;
    }
    
    public static Asset insertWOAsset(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation,Asset asst)
    {
        List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();
        try
        {
            database.insert(asst);
        }
        catch (Exception ex)
        {
            system.debug('Insert Failed: '+ex);
            WorkOrderClassList.add(WorkOrderInformation);
            system.debug('List is-->'+WorkOrderClassList);
            B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf(ex));
        }
        system.debug('Asset Detail: ' + asst);   
        return asst;
    }
}