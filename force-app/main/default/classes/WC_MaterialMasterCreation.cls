/**===================================================================================
* @Class :           WC_MaterialMasterCreation 
* @Author :          Mayank Agarwal
* @Version :         1.0
* @description :     3569345 - Request Class for Material Master Creation
* @Created Date :    29-Jan-2025
* @Iteration :       1
* @Date Modified             Modified By             Description of the update
  29-Jan-2025                Mayank Agarwal          Class to create Master Product, SAP Product Reference, Spare Part and Price Sales Area records
==================================================================================*/

@RestResource(urlMapping='/createMaterialMaster/v1')
global class WC_MaterialMasterCreation{

    /**
      * @description : Exposed Method to create Master Product, SAP Product Reference, Spare Part and Price Sales Area records
      * @param : N/A
      * @return : void
    */
    
    @httpPost
    global static void processPostReq(){
        final long startTime=System.currentTimeMillis();
        RestRequest restReq=RestContext.request;
        RestResponse restResp=RestContext.response;
        WC_MaterialMasterRequestWrapper wrapper;
        String reqJson;
        Set<String> setPHId=new Set<String>();
        Map<String,List<Boolean>> mapPHToMP_SP=new Map<String,List<Boolean>>();
        Set<String> setCCId= new Set<String>();
        Map<String,String> mapSOToCC=new Map<String,String>();
        Map<String,List<String>> mapDCToCC=new Map<String,List<String>>();
        List<WC_Domain_Classification__mdt> lstDC=new List<WC_Domain_Classification__mdt>();
        List<WC_Country_Config__mdt> lstCC=new List<WC_Country_Config__mdt>();
        Map<String,Id> mapPHToID=new Map<String,Id>();
        List<WC_Product_Hierarchy__c> lstPH=new List<WC_Product_Hierarchy__c>();
        List<WC_MaterialMasterRequestWrapper.Material> lstMM_MP = new List<WC_MaterialMasterRequestWrapper.Material>();
        List<WC_MaterialMasterRequestWrapper.Material> lstMM_SP = new List<WC_MaterialMasterRequestWrapper.Material>();
        try{
            reqJson=restReq.requestBody.toString();
            if(reqJson == null || reqJson == ''){
                throw new MMException(400,new List<String>{'request payload cannot be blank/null'},'');
            }
            wrapper=(WC_MaterialMasterRequestWrapper)JSON.deserialize(reqJson,WC_MaterialMasterRequestWrapper.class);
            MMModel mm_Model;
            lstDC=fetchDC();
            mapSOToCC=mapSOToCR(lstDC);
            setCCId=fetchCCIDFromDC(lstDC);
            lstCC=fetchCC(setCCId);
            mapDCToCC=fetchCC(lstCC);
            setPHId=fetchPHId(wrapper);
            lstPH=fetchPHRec(setPHId);
            mapPHToMP_SP=preparePHToMP(lstPH);
            mapPHToID=preparePHToID(lstPH);
            for(WC_MaterialMasterRequestWrapper.Material wrapperMaterialNew : wrapper.Material){
                Boolean bolMP=True;
                if(wrapperMaterialNew.ProdHier != '' && wrapperMaterialNew.ProdHier != null && 
                    mapPHToMP_SP.containsKey(wrapperMaterialNew.ProdHier) && mapPHToMP_SP.get(wrapperMaterialNew.ProdHier) != null){
                    for(Boolean bolMP_SP : mapPHToMP_SP.get(wrapperMaterialNew.ProdHier)){
                        if(bolMP_SP && bolMP){
                            lstMM_MP.add(wrapperMaterialNew);
                        }
                        else if(bolMP_SP && !bolMP){
                            lstMM_SP.add(wrapperMaterialNew);
                        }
                        if(bolMP){
                            bolMP=False;
                        }
                        else{
                            bolMP=True;    
                        }
                    }
                }
            }
            if(lstMM_MP.size()> 0 && mapPHToMP_SP.size()>0 && mapPHToID.size()>0){
                createMP(lstMM_MP,mapPHToMP_SP,mapPHToID,mapSOToCC,mapDCToCC);
            }
            if(lstMM_SP.size()> 0 && mapPHToMP_SP.size()>0 && mapPHToID.size()>0){
                createSP(lstMM_SP,mapPHToMP_SP,mapPHToID,mapSOToCC,mapDCToCC);
            }
            mm_Model=new MMModel(200,'successfully processed the message','');
            restResp.statusCode = 200;
            restResp.responseBody = blob.valueOf(JSON.serialize(mm_Model));
        }
        catch(MMException mmex) {
            buildResponse(mmex,restResp);
            logError(mmex,wrapper,reqJson);
        }
        catch(Exception ex) {
            buildResponse(ex,restResp);
            logError(ex,wrapper,reqJson);
        }
        finally {
            System.debug('TIME_TAKEN='+(System.currentTimeMillis()-startTime)+'ms'+', API_STATUS_CODE='+restResp.statusCode+', API_RESPONSE='+restResp.responseBody);
        }
    }
    
    /**
      * @description : Method to fetch Domain Classifications records
      * @param : N/A
      * @return : List<WC_Domain_Classification__mdt>
    */
    
    public static List<WC_Domain_Classification__mdt> fetchDC(){
        List<WC_Domain_Classification__mdt> lstDC=new List<WC_Domain_Classification__mdt>();
        for(WC_Domain_Classification__mdt objDC :[Select id,WC_Sales_Org__c,WC_Country_Region__c from WC_Domain_Classification__mdt]){
            lstDC.add(objDC);    
        }
        return lstDC;
    }
    
    /**
      * @description : Method to create map of Domain Classifications records
      * @param : List<WC_Domain_Classification__mdt> lstDC
      * @return : Map<String,String>
    */
    
    public static Map<String,String> mapSOToCR(List<WC_Domain_Classification__mdt> lstDC){
        Map<String,String> mapDCToCR=new Map<String,String>();
        for(WC_Domain_Classification__mdt objDC:lstDC){
            mapDCToCR.put(objDC.WC_Sales_Org__c,objDC.WC_Country_Region__c);
        }
        return mapDCToCR;    
    }
    
    /**
      * @description : Method to create Set of Domain Classifications records
      * @param : List<WC_Domain_Classification__mdt> lstDC
      * @return : Set<String>
    */
    
    public static Set<String> fetchCCIDFromDC(List<WC_Domain_Classification__mdt> lstDC){
        Set<String> setCCIds=new Set<String>();
        for(WC_Domain_Classification__mdt objDC :lstDC){
            if(objDC.WC_Country_Region__c != null){
                setCCIds.add(objDC.WC_Country_Region__c);    
            }
        }
        return setCCIds;
    }
    
    /**
      * @description : Method to fetch Country Config records
      * @param : Set<String> setCCIds
      * @return : List<WC_Country_Config__mdt>
    */
    
    public static List<WC_Country_Config__mdt> fetchCC(Set<String> setCCIds){
        List<WC_Country_Config__mdt> lstCC=new List<WC_Country_Config__mdt>();
        for(WC_Country_Config__mdt objCC :[Select id,WC_Country_ISO_Code__c,WC_Currency__c from WC_Country_Config__mdt where id in:setCCIds]){
            lstCC.add(objCC);    
        }
        return lstCC;
    }
    
    /**
      * @description : Method to create map of Country Config records
      * @param : List<WC_Country_Config__mdt> lstCC
      * @return : Map<String,List<String>>
    */

    
    public static Map<String,List<String>> fetchCC(List<WC_Country_Config__mdt> lstCC){
        Map<String,List<String>> mapCCIdsToCC=new Map<String,List<String>>();
        for(WC_Country_Config__mdt objCC:lstCC){
            List<String> lstCountry_Currency = new List<String>();
            lstCountry_Currency.add(objCC.WC_Country_ISO_Code__c);
            lstCountry_Currency.add(objCC.WC_Currency__c);
            mapCCIdsToCC.put(objCC.id,lstCountry_Currency);
        }
        return mapCCIdsToCC;
    }
    
    /**
      * @description : Method to fetch Product Hierarchy Id from Material Master Request
      * @param : WC_MaterialMasterRequestWrapper wrapper
      * @return : Set<String>
    */
    
    public static Set<String> fetchPHId(WC_MaterialMasterRequestWrapper wrapper){
        Set<String> setPHIds=new Set<String>();
        for(WC_MaterialMasterRequestWrapper.Material wrapperMaterialNew : wrapper.Material){
            if(wrapperMaterialNew.ProdHier != '' && wrapperMaterialNew.ProdHier != null){
                setPHIds.add(wrapperMaterialNew.ProdHier);    
            }
        }
        return setPHIds;
    }
    
    /**
      * @description : Method to fetch Product Hierarchy records
      * @param : Set<String> setPHIds
      * @return : List<WC_Product_Hierarchy__c>
    */
    
    public static List<WC_Product_Hierarchy__c> fetchPHRec(Set<String> setPHIds){
        return ([Select id,WC_Prod_Hier__c,WC_Load_As_FG__c,WC_Load_As_Spare__c from WC_Product_Hierarchy__c where WC_Prod_Hier__c In :setPHIds and WC_Status__c='Active']);
    }
    
    /**
      * @description : Method to create Map from Product Hierarchy records
      * @param : List<WC_Product_Hierarchy__c> lstPHRecs
      * @return : Map<String,List<Boolean>>
    */
    
    public static Map<String,List<Boolean>> preparePHToMP(List<WC_Product_Hierarchy__c> lstPHRecs){
        Map<String,List<Boolean>> mapPHIdsToFGSP=new Map<String,List<Boolean>>();
        for(WC_Product_Hierarchy__c lstPH:lstPHRecs){
            List<Boolean> lstFG_SP = new List<Boolean>();
            lstFG_SP.add(lstPH.WC_Load_As_FG__c);
            lstFG_SP.add(lstPH.WC_Load_As_Spare__c);
            mapPHIdsToFGSP.put(lstPH.WC_Prod_Hier__c,lstFG_SP);
        }
        return mapPHIdsToFGSP;
    }
    
    /**
      * @description : Method to create Map from Product Hierarchy records
      * @param : List<WC_Product_Hierarchy__c> lstPHRecs
      * @return : Map<String,ID>
    */
    
    public static Map<String,ID> preparePHToID(List<WC_Product_Hierarchy__c> lstPHRecs){
        Map<String,Id> mapPHToID=new Map<String,Id>();
        for(WC_Product_Hierarchy__c lstPH:lstPHRecs){
            mapPHToID.put(lstPH.WC_Prod_Hier__c,lstPH.Id);
        }
        return mapPHToID;
    }
    
    /**
      * @description : Method to create Master Product, SAP Product Reference and related Price Sales Area Records
      * @param : List<WC_MaterialMasterRequestWrapper.Material> wrapperNew,Map<String,List<Boolean>> mapPHToFG_SP,
                 Map<String,ID> mapPHToID,Map<String,String> mapSOToCC,Map<String,List<String>> mapDCToCC
      * @return : void
    */
    
    public static void createMP(List<WC_MaterialMasterRequestWrapper.Material> wrapperNew,Map<String,List<Boolean>> mapPHToFG_SP,Map<String,ID> mapPHToID,
                                Map<String,String> mapSOToCC,Map<String,List<String>> mapDCToCC){
        List<Master_Product__c> lstMP=new List<Master_Product__c>();
        List<WC_SAP_Product_Reference__c> lstSAPPR=new List<WC_SAP_Product_Reference__c>();
        List<WC_Price_Sales_Area__c> lstPSA=new List<WC_Price_Sales_Area__c>();
        List<sObject> lstSobject = new List<sObject>();
        Map<String,Master_Product__c> mapMP=new Map<String,Master_Product__c>();
        Map<String,WC_SAP_Product_Reference__c> mapSAPPR=new Map<String,WC_SAP_Product_Reference__c>();
        
        for(WC_MaterialMasterRequestWrapper.Material wrapper : wrapperNew){
            String s2=wrapper.Product;
            WC_Price_Sales_Area__c objPSA=new WC_Price_Sales_Area__c();
            objPSA.WC_Unique_Identification__c='MP_'+wrapper.MaterialNo+'_'+wrapper.SalesOrg+'_'+wrapper.DChannel+'_'+wrapper.Division; // Updated for 3673151
            objPSA.WC_Sales_Organization__c=wrapper.SalesOrg;
            objPSA.WC_Distribution_Channel__c=wrapper.DChannel;
            objPSA.WC_Division__c=wrapper.Division;
            objPSA.WC_Status_Date__c=Date.ValueOf(wrapper.DChainStatusDt);
            objPSA.WC_DChain_Specification_Status__c=wrapper.DChainStatus;
            objPSA.WC_Sales_Unit__c=wrapper.SalesUnit;
            objPSA.WC_ID_for_product_attribute_1__c=wrapper.PA1;
            objPSA.WC_ID_for_product_attribute_2__c=wrapper.PA2;
            objPSA.WC_ID_for_product_attribute_3__c=wrapper.PA3;
            objPSA.WC_ID_for_product_attribute_4__c=wrapper.PA4;
            objPSA.WC_ID_for_product_attribute_5__c=wrapper.PA5;
            objPSA.WC_ID_for_product_attribute_6__c=wrapper.PA6;
            objPSA.WC_ID_for_product_attribute_7__c=wrapper.PA7;
            objPSA.WC_ID_for_product_attribute_8__c=wrapper.PA8;
            objPSA.WC_ID_for_product_attribute_9__c=wrapper.PA9;
            objPSA.WC_ID_for_product_attribute_10__c=wrapper.PA10;
            objPSA.WC_Description__c=wrapper.MaterialDesc;
            objPSA.WC_Type__c='Product Sales Area';
            objPSA.WC_Origin__c='ADL';
            
            WC_SAP_Product_Reference__c objSAPPRRef=new WC_SAP_Product_Reference__c();
            objSAPPRRef.WC_Material_Number__c=wrapper.MaterialNo;
                       
            objPSA.WC_Material_Name__r=objSAPPRRef;
            lstPSA.add(objPSA);
            
            WC_SAP_Product_Reference__c objSAPPR=new WC_SAP_Product_Reference__c();
            objSAPPR.WC_Material_Number__c=wrapper.MaterialNo;                
            objSAPPR.Name=wrapper.MaterialNo;
            objSAPPR.WC_Model_Description__c=wrapper.ModelDesc;
            objSAPPR.WC_Relevant_for_Hazardous_Substances__c=Boolean.ValueOf(wrapper.RelHaz);
            objSAPPR.WC_Material_Group__c=wrapper.MaterialGrp;
            objSAPPR.WC_Main_EAN__c=String.ValueOf(wrapper.EanInd);
            objSAPPR.WC_EAN_UPC__c=wrapper.EanNum;
            objSAPPR.WC_Category_of_International_Article_Num__c=wrapper.EanCat;
            objSAPPR.WC_Hazardous_Material_Number__c=wrapper.HazMatNo;
            objSAPPR.WC_Material_Type__c=wrapper.MatType;
        
            Master_Product__c objMPRef=new Master_Product__c();
            objMPRef.ProductIdPFS__c=s2.replace('/','_')+'_en_QQ';
            
            objSAPPR.WC_Model_Number__r=objMPRef;
            mapSAPPR.put(objSAPPR.WC_Material_Number__c,objSAPPR);
            
            Master_Product__c objMP=new Master_Product__c();
            objMP.Name=wrapper.Product;
            objMP.WC_Prod_Hier_Lookup__c=mapPHToID.get(wrapper.ProdHier);
            objMP.WC_Product_Hierarchy__c=wrapper.ProdHier;
            objMP.ProductIdPFS__c=s2.replace('/','_')+'_en_QQ';
            lstSobject.add(objMP);
            lstSobject.add(objSAPPR);
            lstSobject.add(objPSA);
            mapMP.put(objMP.ProductIdPFS__c,objMP);
        }
        for(Master_Product__c wrapperMP: mapMP.values()) {
            lstMP.add(wrapperMP);
        }
        for(WC_SAP_Product_Reference__c wrapperSAPPR: mapSAPPR.values()) {
            lstSAPPR.add(wrapperSAPPR);
        }
        
        Database.upsertResult[] saveMPToUpdateList=Database.upsert(lstMP,Master_Product__c.ProductIdPFS__c,false);
        if(!saveMPToUpdateList.isEmpty())
            insertFailedRecords(saveMPToUpdateList, lstMP);
        
        Database.upsertResult[] saveSAPPRToUpdateList=Database.upsert(lstSAPPR,WC_SAP_Product_Reference__c.WC_Material_Number__c,false);
        if(!saveSAPPRToUpdateList.isEmpty())
            insertFailedRecords(saveSAPPRToUpdateList, lstSAPPR);
        
        Database.upsertResult[] savePSAToUpdateList=Database.upsert(lstPSA,WC_Price_Sales_Area__c.WC_Unique_Identification__c,false);
        if(!savePSAToUpdateList.isEmpty())
            insertFailedRecords(savePSAToUpdateList, lstPSA);
    }
    
    /**
      * @description : Method to create Spare Part and related Price Sales Area Records
      * @param : List<WC_MaterialMasterRequestWrapper.Material> wrapperNew,Map<String,List<Boolean>> mapPHToFG_SP,
                 Map<String,ID> mapPHToID,Map<String,String> mapSOToCC,Map<String,List<String>> mapDCToCC
      * @return : void
    */

    
    public static void createSP(List<WC_MaterialMasterRequestWrapper.Material> wrapperNew,Map<String,List<Boolean>> mapPHToFG_SP,Map<String,ID> mapPHToID,
                                Map<String,String> mapSOToCC,Map<String,List<String>> mapDCToCC){
        List<WC_Spare_Part__c> lstSP=new List<WC_Spare_Part__c>();
        List<WC_Price_Sales_Area__c> lstPSA=new List<WC_Price_Sales_Area__c>();
        List<sObject> lstSobject = new List<sObject>();
        Map<String,WC_Spare_Part__c> mapSP=new Map<String,WC_Spare_Part__c>();
        
        for(WC_MaterialMasterRequestWrapper.Material wrapper : wrapperNew){
            WC_Price_Sales_Area__c objPSA=new WC_Price_Sales_Area__c();
            
            objPSA.WC_Sales_Organization__c=wrapper.SalesOrg;
            objPSA.WC_Distribution_Channel__c=wrapper.DChannel;
            objPSA.WC_Division__c=wrapper.Division;
            objPSA.WC_Status_Date__c=Date.ValueOf(wrapper.DChainStatusDt);
            objPSA.WC_DChain_Specification_Status__c=wrapper.DChainStatus;
            objPSA.WC_Sales_Unit__c=wrapper.SalesUnit;
            objPSA.WC_ID_for_product_attribute_1__c=wrapper.PA1;
            objPSA.WC_ID_for_product_attribute_2__c=wrapper.PA2;
            objPSA.WC_ID_for_product_attribute_3__c=wrapper.PA3;
            objPSA.WC_ID_for_product_attribute_4__c=wrapper.PA4;
            objPSA.WC_ID_for_product_attribute_5__c=wrapper.PA5;
            objPSA.WC_ID_for_product_attribute_6__c=wrapper.PA6;
            objPSA.WC_ID_for_product_attribute_7__c=wrapper.PA7;
            objPSA.WC_ID_for_product_attribute_8__c=wrapper.PA8;
            objPSA.WC_ID_for_product_attribute_9__c=wrapper.PA9;
            objPSA.WC_ID_for_product_attribute_10__c=wrapper.PA10;
            objPSA.WC_Claimable__c=Boolean.ValueOf(wrapper.Claimable);
            objPSA.WC_Description__c=wrapper.MaterialDesc;
            objPSA.WC_Deletion_Indicator__c=Boolean.ValueOf(wrapper.DelFlagDChain);
            objPSA.WC_Type__c='Spare Part Sales Area';
            objPSA.WC_Origin__c='ADL';
            
            Boolean bolIsCountry=True;
            
            if(wrapper.SalesOrg != '' && wrapper.SalesOrg != null
                && mapSOToCC.containsKey(wrapper.SalesOrg)
                && mapSOToCC.get(wrapper.SalesOrg) != '' && mapSOToCC.get(wrapper.SalesOrg) != null){
                // Added for the Story 3859883 Starts
                if(wrapper.SalesOrg == 'IN16'){
                    objPSA.WC_Country__c='IN';
                    objPSA.CurrencyIsoCode='INR';    
                }
                else{ // Added for the Story 3859883 Ends
                    for(String strCountry_Currency : mapDCToCC.get(mapSOToCC.get(wrapper.SalesOrg))){
                        if(bolIsCountry){
                            objPSA.WC_Country__c=strCountry_Currency;
                            bolIsCountry=False;
                        }
                        else{
                            objPSA.CurrencyIsoCode=strCountry_Currency;
                            bolIsCountry=True;
                        }
                    }
                } // Added for the Story 3859883
            }
            objPSA.WC_Unique_Identification__c='SP_'+wrapper.MaterialNo+'_'+wrapper.SalesOrg+'_'+wrapper.DChannel+'_'+wrapper.Division+'_'+objPSA.WC_Country__c; // Updated for 3673151
            
            WC_Spare_Part__c objSPRef=new WC_Spare_Part__c();
            objSPRef.WC_Unique_Identification__c=wrapper.MaterialNo;                
            objPSA.WC_Spare_Part__r=objSPRef;
            lstPSA.add(objPSA);
            
            WC_Spare_Part__c objSP=new WC_Spare_Part__c();
            objSP.Name=wrapper.MaterialNo;
            objSP.WC_Basic_Material_Name__c=wrapper.Product;
            objSP.WC_Delete_Indicator__c=Boolean.ValueOf(wrapper.DelFlag);
            objSP.WC_EAN_UPC__c=wrapper.EanNum;
            objSP.WC_Unique_Identification__c=wrapper.MaterialNo;
            objSP.WC_Product_Hierarchy__c=wrapper.ProdHier;
            lstSobject.add(objSP);
            lstSobject.add(objPSA);
            mapSP.put(objSP.WC_Unique_Identification__c,objSP);
        }
        for(WC_Spare_Part__c wrapperSP: mapSP.values()) {
            lstSP.add(wrapperSP);
        }

        Database.upsertResult[] saveSPToUpdateList=Database.upsert(lstSP,WC_Spare_Part__c.WC_Unique_Identification__c,false);
        if(!saveSPToUpdateList.isEmpty())
            insertFailedRecords(saveSPToUpdateList, lstSP);
        
        Database.upsertResult[] savePSAToUpdateList=Database.upsert(lstPSA,WC_Price_Sales_Area__c.WC_Unique_Identification__c,false);
        if(!savePSAToUpdateList.isEmpty())
            insertFailedRecords(savePSAToUpdateList, lstPSA); 
    }
    
    /**
      * @description : Method to validate the Request Wrapper
      * @param : WC_MaterialMasterRequestWrapper wrapper
      * @return : void
    */
    
    public static void validateInputPayload(WC_MaterialMasterRequestWrapper wrapper) {
        List<String> errorMessageList = new List<String>();
        for(WC_MaterialMasterRequestWrapper.Material wrapperMaterialNew : wrapper.Material){
        if(wrapperMaterialNew.MaterialNo == null || wrapperMaterialNew.MaterialNo == '') {
            errorMessageList.add('MaterialNo cannot be blank/null');  
        }
        if(wrapperMaterialNew.Product == null || wrapperMaterialNew.Product == '') {
            errorMessageList.add('Product cannot be blank/null');  
        }
        if(wrapperMaterialNew.ProdHier == null || wrapperMaterialNew.ProdHier == '') {
            errorMessageList.add('ProdHier cannot be blank/null');  
        }
        if(wrapperMaterialNew.ModelDesc == null || wrapperMaterialNew.ModelDesc == '') {
            errorMessageList.add('ModelDesc cannot be blank/null');  
        }
        if(wrapperMaterialNew.RelHaz == null || wrapperMaterialNew.RelHaz == '') {
            errorMessageList.add('RelHaz cannot be blank/null');  
        }
        if(wrapperMaterialNew.MaterialGrp == null || wrapperMaterialNew.MaterialGrp == '') {
            errorMessageList.add('MaterialGrp cannot be blank/null');  
        }
        if(wrapperMaterialNew.DelFlag == null || wrapperMaterialNew.DelFlag == '') {
            errorMessageList.add('DelFlag cannot be blank/null');  
        }
        if(wrapperMaterialNew.EanNum == null || wrapperMaterialNew.EanNum == '') {
            errorMessageList.add('EanNum cannot be blank/null');  
        }
        if(wrapperMaterialNew.EanInd == null || wrapperMaterialNew.EanInd == '') {
            errorMessageList.add('EanInd cannot be blank/null');  
        }
        if(wrapperMaterialNew.EanCat == null || wrapperMaterialNew.EanCat == '') {
            errorMessageList.add('EanCat cannot be blank/null');  
        }
        if(wrapperMaterialNew.HazMatNo == null || wrapperMaterialNew.HazMatNo == '') {
            errorMessageList.add('HazMatNo cannot be blank/null');  
        }
        if(wrapperMaterialNew.UniquePSANo == null || wrapperMaterialNew.UniquePSANo == '') {
            errorMessageList.add('UniquePSANo cannot be blank/null');  
        }
        if(wrapperMaterialNew.SalesOrg == null || wrapperMaterialNew.SalesOrg == '') {
            errorMessageList.add('SalesOrg cannot be blank/null');  
        }
        if(wrapperMaterialNew.DChannel == null || wrapperMaterialNew.DChannel == '') {
            errorMessageList.add('DChannel cannot be blank/null');  
        }
        if(wrapperMaterialNew.Division == null || wrapperMaterialNew.Division == '') {
            errorMessageList.add('Division cannot be blank/null');  
        }
        if(wrapperMaterialNew.DChainStatusDt == null || wrapperMaterialNew.DChainStatusDt == '') {
            errorMessageList.add('DChainStatusDt cannot be blank/null');  
        }
        if(wrapperMaterialNew.DChainStatus == null || wrapperMaterialNew.DChainStatus == '') {
            errorMessageList.add('DChainStatus cannot be blank/null');  
        }
        if(wrapperMaterialNew.SalesUnit == null || wrapperMaterialNew.SalesUnit == '') {
            errorMessageList.add('SalesUnit cannot be blank/null');  
        }
        if(wrapperMaterialNew.PA1 == null || wrapperMaterialNew.PA1 == '') {
            errorMessageList.add('PA1 cannot be blank/null');  
        }
        if(wrapperMaterialNew.PA2 == null || wrapperMaterialNew.PA2 == '') {
            errorMessageList.add('PA2 cannot be blank/null');  
        }
        if(wrapperMaterialNew.PA3 == null || wrapperMaterialNew.PA3 == '') {
            errorMessageList.add('PA3 cannot be blank/null');  
        }
        if(wrapperMaterialNew.PA4 == null || wrapperMaterialNew.PA4 == '') {
            errorMessageList.add('PA4 cannot be blank/null');  
        }
        if(wrapperMaterialNew.PA5 == null || wrapperMaterialNew.PA5 == '') {
            errorMessageList.add('PA5 cannot be blank/null');  
        }
        if(wrapperMaterialNew.PA6 == null || wrapperMaterialNew.PA6 == '') {
            errorMessageList.add('PA6 cannot be blank/null');  
        }
        if(wrapperMaterialNew.PA7 == null || wrapperMaterialNew.PA7 == '') {
            errorMessageList.add('PA7 cannot be blank/null');  
        }
        if(wrapperMaterialNew.PA8 == null || wrapperMaterialNew.PA8 == '') {
            errorMessageList.add('PA8 cannot be blank/null');  
        }
        if(wrapperMaterialNew.PA9 == null || wrapperMaterialNew.PA9 == '') {
            errorMessageList.add('PA9 cannot be blank/null');  
        }
        if(wrapperMaterialNew.PA10 == null || wrapperMaterialNew.PA10 == '') {
            errorMessageList.add('PA10 cannot be blank/null');  
        }
        if(wrapperMaterialNew.Claimable == null || wrapperMaterialNew.Claimable == '') {
            errorMessageList.add('Claimable cannot be blank/null');  
        }
        if(wrapperMaterialNew.MaterialDesc == null || wrapperMaterialNew.MaterialDesc == '') {
            errorMessageList.add('MaterialDesc cannot be blank/null');  
        }
        if(wrapperMaterialNew.DelFlagDChain == null || wrapperMaterialNew.DelFlagDChain == '') {
            errorMessageList.add('DelFlagDChain cannot be blank/null');  
        }
        if(wrapperMaterialNew.MatType == null || wrapperMaterialNew.MatType == '') {
            errorMessageList.add('MatType cannot be blank/null');  
        }
        }
        if(errorMessageList.size() > 0){
            throw new MMException(400,errorMessageList,'');
        }
    }
    
    /**
      * @description : Method to create Error from Exceptions
      * @param : Exception ex,WC_MaterialMasterRequestWrapper wrapper,String reqJson
      * @return : void
    */
    
    public static void logError(Exception ex,WC_MaterialMasterRequestWrapper wrapper,String reqJson){
        String stackTraceStr='';
        if(ex instanceof MMException)
            stackTraceStr=((MMException)ex).errorStackTrace;
        else
            stackTraceStr=ex.getStackTraceString();
        CustomError customError=buildCustomError(ex);
        WC_Error_Log__c errorLog=new WC_Error_Log__c();
        errorLog.WC_Direction__c='Inbound';
        errorLog.WC_Source__c='ADL';
        errorLog.WC_External_System__c='ADL';
        errorLog.WC_Internal_ID__c='';
        errorLog.WC_Error_Description__c=String.join(customError.errorMsgList,',');
        errorLog.WC_Message_Body__c=wrapper+ '<br/><br/>       STACK TRACE :::'+stackTraceStr;
        insert errorLog;
    }
    
    /**
      * @description : Method to create Response
      * @param : Exception ex,RestResponse restResp
      * @return : void
    */
        
    public static void buildResponse(Exception ex,RestResponse restResp){
        CustomError customError=buildCustomError(ex);
        restResp.statusCode=customError.errorCode;
        restResp.responseBody=blob.valueOf(JSON.serialize(customError));
    }
    
    /**
      * @description : Method to create Custom Errors
      * @param : Exception ex
      * @return : CustomError
    */
    
    public static CustomError buildCustomError(Exception ex){
        CustomError customError;
        if(ex instanceof MMException){
            MMException mmex=(MMException)ex;
            customError=new CustomError(mmex.errorCode,mmex.errorMsg);
        }
        else {
            customError=new CustomError(500,new List<String>{'The following exception has occurred: ' +ex.getMessage()+'  Strack Trace :::  '+ex.getStackTraceString()});
        }
        return customError;
    }
    
    /**
      * @description : Inner Wrapper Class to Store Exception Details
    */
    
    class MMException extends Exception {
        Integer errorCode;
        List<String> errorMsg;
        String errorStackTrace;
        public MMException(Integer errorCode,List<String> errorMsg,String errorStackTrace){
            this.errorCode=errorCode;
            this.errorMsg=errorMsg;
            this.errorStackTrace=errorStackTrace;
        }
    }
    
    /**
      * @description : Inner Wrapper Class to Store Error Model Details
    */
    
    class MMModel {
        private Integer statusCode;
        private String description;
        private String caseNumber;
        public MMModel(Integer statusCode,String description,String caseNumber){
            this.statusCode=statusCode;
            this.description=description;
            this.caseNumber=caseNumber;
        }
    }
    
    /**
      * @description : Inner Wrapper Class to Store Error Code Details
    */
    
    class CustomError {
        private Integer errorCode;
        private List<String> errorMsgList;
        public CustomError(Integer errorCode,List<String> errorMsgList){
            this.errorCode=errorCode;
            this.errorMsgList=errorMsgList;
        }
    }
    
    /**
     * @description : Method to insert error logs for failed records
     * @param : List<Database.SaveResult> saveResultList
     * @return : void
    */
    
    public static void insertFailedRecords(List<Database.UpsertResult> saveResultList, List<SObject> listRecords){
        List<WC_Error_Log__c> lstErrorLog = new List<WC_Error_Log__c>();
        for(Integer i=0;i<saveResultList.size();i++){
            if (!saveResultList.get(i).isSuccess()){
                // DML operation failed
                Database.Error error = saveResultList.get(i).getErrors().get(0);
                WC_Error_Log__c errorLog=new WC_Error_Log__c();
                errorLog.WC_Application_Name__c='WCMS';
                errorLog.WC_Direction__c='Inbound';
                errorLog.WC_Error_Description__c='The following error has occurred ===>>  '+error.getMessage() ;
                errorLog.WC_External_System__c='ADL';
                errorLog.WC_Internal_ID__c='';
                errorLog.WC_Message_Body__c='Error Status Code===>> '+error.getStatusCode()+', Fields that affected this error ===>> '+error.getFields()+' Record Details ===>> '+listRecords.get(i);
                errorLog.WC_Operation_Type__c='Upserting Material Master';
                errorLog.WC_Source__c='ADL';
                lstErrorLog.add(errorLog);
             }     
        }   
        if(lstErrorLog.size()>0){
            database.insert(lstErrorLog);
        }
    }
}