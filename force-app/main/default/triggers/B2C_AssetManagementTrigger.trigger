/**
@Triggername :   B2C_AssetManagementTrigger
@Description :   This trigger fires when Event Code is sent by Maintainence Alarm on Asset which results in creation or updation of Case and Service Contract.
@Legend      :    
@History     : Updated for US276954- Create Case Creation Workflows Based on Asset Status on 14 Feb 2018 by Preeti
             : Delinking service contract from Asset - as per 251979
**/
/** Modification Log ===================================================================================================
   Date             Author                           Modification description 
24 Sept 2019      Ravi Kant     Userstory US431333: update product UUID if ProductUUID__c is empty and asset has Benelux account and product.  
09 Feb 2021   Abhinaba Poddar   BUG 1116617: Added the bypass trigger check at line number 15.
25 Feb 2021   Abhinaba Poddar   Userstory US1003537: Added logic to update Assets from Pending Swap to Pending Return whenever a new asset belonging to the same product family and account has been activated. 
**/
trigger B2C_AssetManagementTrigger on Asset (before insert,after insert,before update,after update) {
    
    if(System.Label.B2C_ByPassAssetTrigger == 'false' && System.IsBatch() == false && System.isFuture() == false){
        // Declaration of variables start here.
        //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
        /*List<Asset> listUpdateAsset = trigger.new;
        Map<Id,String> mapUpdatedAssets = new Map<Id,String>();
        Set<Id> setOfAssetStatus= new Set<Id>(); 
        Set<Id> setofActiveAssetStatus= new Set<Id>(); 
        Set<Id> setofDeActiveAssetStatus= new Set<Id>(); 
        Set<String> setAssetModelType= new Set<String>();
        List<Id> listofassetid= new List<Id>();
        List<Asset> assetsListForCase = new List<Asset>();
        // Decalaration of variables end here.
        
        // Update event for Maintainenance Alarms and Calculation of Service Contract : Status starts here.
        if(trigger.isInsert){
            system.debug('Asset Insert'+listUpdateAsset);
            for(Asset asst:listUpdateAsset){
                if(asst.Model_Type__c !=''){
                    setAssetModelType.add(asst.Model_Type__c);
                } 
                if(asst.Auxillary_Status__c!=null)
                {
                    listofassetid.add(asst.id);
                } 
            }
            
            //Call DM when Auxilary status is changed
            /* Missing SR : Snehal Raut :  Method PopulateProductOnAssets from ACG getting called in workorder creation  */
            
            /*if(listofassetid!=null && listofassetid.size() > 0)
                B2C_DeviceMasterServiceClass.DMAssetcallout(listofassetid);
            if(setAssetModelType !=null && setAssetModelType.size() >0){
                B2C_AssetManagement insrtAsset = new B2C_AssetManagement ();
                insrtAsset.PopulateProductOnAssets(listUpdateAsset,setAssetModelType);
            }              
        }
        else if(trigger.isBefore && trigger.isUpdate){
            //@Shirin US166429 LastModified on 08/10/1015 To Clear Auxillary Status when status changes.
            B2C_AssetManagement.UpdateAuxStatusNone(trigger.new,trigger.oldMap);
            for(Asset asst:listUpdateAsset){
                if(asst.Model_Type__c !=null){
                    setAssetModelType.add(asst.Model_Type__c);            
                }
                if(asst.Status !='Active' && asst.Status !=trigger.oldMap.get(asst.id).Status && asst.Shared_Asset__c==true){
                    asst.Shared_Asset__c=false;
                }
                
            }
            if(setAssetModelType !=null && setAssetModelType.size() >0){
                B2C_AssetManagement updteAsset = new B2C_AssetManagement ();
                updteAsset.PopulateProductOnAssets(listUpdateAsset,setAssetModelType);
            }
        }else if(trigger.isAfter && trigger.isUpdate){  
           
             //Requirement as per US:279529
             Set<Id> assetList = new Set<Id>();
            List<Asset> asstlist = new List<Asset>();
            for(Asset asst: trigger.new){
                if(asst.SerialNumber != NULL && Trigger.oldMap.get(asst.id).SerialNumber == NULL)
                {
                        assetList.add(asst.Id);
                        asstlist.add(asst);
                        
                }
            }
            if(assetList !=null && !assetList.isEmpty())
            {
                B2C_UpdateCaseSerial.updateSerial(assetList);
            }
            
            for(Asset asst:listUpdateAsset){
               
                // Capturing change in account of Assets to used in calculation of decoupling the contractlineitem.
                if(asst.accountid !=null && asst.accountid !=trigger.oldMap.get(asst.id).accountid){
                    setofDeActiveAssetStatus.add(asst.id);
                } 
                // Capturing change in status of Assets to used in calculation of status of Service contract.
                if(asst.Status !=null && asst.Status !=trigger.oldMap.get(asst.id).Status){
                    setOfAssetStatus.add(asst.id); 
                    if(asst.Status =='Deactive'){
                        setofDeActiveAssetStatus.add(asst.id);
                    } 
                }
                // Capturing Maintainence Alarms on Asset to be calculate Case creation / updation.
                if(asst.Event_Code__c !=null && asst.Reporting_Model_Type__c !=null){
                    mapUpdatedAssets.put(asst.id,asst.Event_Code__c+''+asst.Model_Type__c+''+asst.Reporting_Model_Type__c);
                }
                Asset oldAsset = Trigger.oldMap.get(asst.Id);  
                if(oldAsset.Auxillary_Status__c!= asst.Auxillary_Status__c && asst.Auxillary_Status__c!=null)
                {
                    listofassetid.add(asst.id);
                } 
                //added for US276954- Create Case Creation Workflows Based on Asset Status
                if((asst.Status== B2B2C_Utility.strAssetStatus_PendingReturn && Trigger.oldMap.get(asst.ID).Status != B2B2C_Utility.strAssetStatus_PendingReturn) || (asst.Status == B2B2C_Utility.strAssetStatus_Deactive && Trigger.oldMap.get(asst.ID).Status != B2B2C_Utility.strAssetStatus_Deactive))
                    assetsListForCase.add(asst);
                
                //US-1003537:START:This code will store the Activated Asset Ids
                if(asst.status == 'Active'){ 
                    setofActiveAssetStatus.add(asst.id);
                 }
                //US-1003537:END:This code will store the Activated Asset Ids
            }
            
            //call Case Creation logic for Asset :US276954
            if(!assetsListForCase.isEmpty())
                B2B2C_AssetTriggerHelper.createUpdateCase(assetsListForCase);
            
            //Call DM when Auxilary status is changed
            if(listofassetid!=null && listofassetid.size() > 0){
                B2C_DeviceMasterServiceClass.DMAssetcallout(listofassetid); 
            }
            
         
            if(setofActiveAssetStatus!=null && setofActiveAssetStatus.size() > 0){
                B2C_AssetManagement updteAsset = new B2C_AssetManagement ();
                updteAsset.UpdateAuxStatusPendingReturn(setofActiveAssetStatus);
            }      
            
            // Calling method to capture Maintainence Alarm and logic to create / update Case based on entries in Config Table.
            if(mapUpdatedAssets !=null && mapUpdatedAssets.size() > 0){
                Map<Id,Asset> mapIdOfAsset = new Map<Id,Asset>([Select id,Product2Id,Product_Model_Number__c,Status,AccountId,product_Family__c,Event_Code__c,Model_Type__c,Reporting_Model_Type__c from Asset where id in:listUpdateAsset]);
                B2C_AssetManagement updteAsset = new B2C_AssetManagement ();
                updteAsset.UpdateorCreateMaintainenaceCase(mapUpdatedAssets,mapIdOfAsset);
            }
           
            //Calling ContractlineMethod for deactive asset
            if(setofDeActiveAssetStatus.size() > 0){
                B2C_AssetManagement.changeContractLineItemAssociation(setofDeActiveAssetStatus);
            }
        }   
        // Update event for Maintainenance Alarms ends here.*/
        //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
        /** update the Product UUID if country belongs to BENELUX**/
        if(!System.isFuture() && trigger.new.size()>0 && String.isEmpty(trigger.new[0].Product_UUID__c)
          && trigger.new[0].AccountId !=null && trigger.new[0].Product2Id !=null){
            System.debug('Entered Insert11'+B2C_SFMC_ConsumerRegistration.isSFMCConsRegCalled);
            if(trigger.isAfter && (trigger.isUpdate || trigger.isInsert) && B2C_SFMC_ProductRegistration.isProductRegistrationCalled == false){
                if(B2C_SFMC_ConsumerRegistration.isSFMCConsRegCalled==false){
                    System.debug('Entered Insert1'+B2C_SFMC_ConsumerRegistration.isSFMCConsRegCalled);
                   B2C_SFMC_ProductRegistration.updateProductUUIDonAsset(trigger.new[0].ID);
                    System.debug('Entered Insert2');
                   B2C_SFMC_ProductRegistration.isProductRegistrationCalled = true;
                }
            }
            if(trigger.isBefore && (trigger.IsInsert)){
                if(B2C_SFMC_ConsumerRegistration.isSFMCConsRegCalled==true)
                for(Asset a : Trigger.New){
                    a.Set_SFMC_Prod_Reg_Retry__c = True;
                }
            }
        }
    }        
}