/*===================================================================================
    * @Class         :   WC_MSPCalloutClass 
    * @Author        :   Mayank Agarwal
    * @Version       :   1.0
    * @description   :   3289521 - Callout class for Check Material Price & Availability
    * @Created Date  :   28-August-2024
    * @Iteration     :   1 
    * Date Modified             Modified By             Description of the update
==================================================================================*/

public without sharing class WC_MSPCalloutClass {
    
    public static string encodingScheme='UTF-8';
    public static Id idAcc;
    public static Decimal decConCur;
    public static Decimal decConCurEur; // Added for the Story 3949777
    public static Id idDealer;
    public static Id idDealer_Account;
    public static Id idProd;
    public static Map<Id,Account> mapAcc;
    public static Map<String,String> mapCT;
    public static string strCD;
    public static String strCur;
    public static string strED;
    public static string strRD;
    public static string strRTD;
    public static string strMSPResponse;
    public static string strInterStatus = 'MSP Completed';
    public static string strMaterialMsg = 'Exchange By Product is not known';
    
    /**
      * @description : Method to invoke MSP from UI
      * @param : Id accountId,Id dealerId,Id productId,String strClaimKind,String strConsCtry,Boolean bolIsReturn
      * @return : List<WC_Claim__c>
    */
    
    @AuraEnabled
    public static List<WC_Claim__c> invokeMSPFromUI(Id accountId,Id dealerId,Id productId,String strClaimKind,String strConsCtry,Boolean bolIsReturn){
        List<WC_Claim__c> lstClaim = new List<WC_Claim__c>();
        try{
            lstClaim=getMSP(accountId,dealerId,productId,strClaimKind,strConsCtry,bolIsReturn);
        }catch(Exception ex){
            WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_MSPCalloutClass',ex,'iTAAP',null,'MSP');
        }
        return lstClaim;
    }
    
    /**
      * @description : Method to invoke MSP from Future
      * @param : Id accountId,Id dealerId,Id productId,String strClaimKind,String strConsCtry,Boolean bolIsReturn,Id claimId
      * @return : Void
    */
    
    public static void invokeMSPFromFuture(Id accountId,Id dealerId,Id productId,String strClaimKind,String strConsCtry,Boolean bolIsReturn,Id claimId){
        WC_Claim__c claim = [SELECT Id,wc_Status__c,WC_Interim_Status__c,WC_MSP_Response__c,WC_Production_number__c,WC_12_CN_Number__c,WC_Return_Domain__c,WC_Credit_Domain__c,
                             WC_Product_Net_Price__c,WC_FCP_Plus_Price__c,WC_Availability_Date__c,WC_Availability_Quantity__c,WC_ClaimType__c,WC_CoNQ_Margin_Correction_EUR__c,WC_Purchase_Date__c
                             FROM WC_Claim__c WHERE Id =: claimId];
        try{
            String jsonResponse;
            if(claim.WC_Production_number__c != null && claim.WC_Purchase_Date__c == null){
                try{
                    jsonResponse = WC_Utilities.getProductKey(claim.WC_Production_number__c);
                }catch(Exception ex){
                    System.debug('Bypass Serial Number Exception');
                }
            }
            if (!String.isEmpty(jsonResponse)) {
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
                if (responseMap.containsKey('prodDate')) {
                    String prodDateString = (String) responseMap.get('prodDate');
                    claim.WC_Production_Date__c = Date.valueOf(prodDateString); 
                }
                if (responseMap.containsKey('serialNo')) {
                    String serialNoString = (String) responseMap.get('serialNo');
                    claim.WC_SR_Eval_Key__c = serialNoString; 
                }
            }
            if((claim.WC_ClaimType__c =='E' || claim.WC_ClaimType__c =='1' || claim.WC_ClaimType__c =='A') && dealerId !=null && productId!= null){
                List<WC_Claim__c> lstClaim=getMSP(accountId,dealerId,productId,strClaimKind,strConsCtry,bolIsReturn);
                if(lstClaim.size()>0){
                    for(WC_Claim__c rec: lstClaim){
                        claim.WC_12_CN_Number__c = rec.WC_12_CN_Number__c;
                        claim.WC_Return_Domain__c = rec.WC_Return_Domain__c;
                        claim.WC_Credit_Domain__c = rec.WC_Credit_Domain__c;
                        claim.WC_Product_Net_Price__c = rec.WC_Product_Net_Price__c;
                        claim.WC_FCP_Plus_Price__c = rec.WC_FCP_Plus_Price__c;
                        claim.WC_Availability_Date__c = rec.WC_Availability_Date__c;
                        claim.WC_Availability_Quantity__c = rec.WC_Availability_Quantity__c;
                        claim.WC_MSP_Response__c = strMSPResponse;
                        claim.WC_Interim_Status__c = strInterStatus;
                        claim.WC_CoNQ_Margin_Correction_EUR__c = rec.WC_CoNQ_Margin_Correction_EUR__c;
                        if(rec.wc_Status__c == 'Wait' || rec.wc_Status__c =='Refused'){ // Added rec.wc_Status__c =='Refused' for the Story 3968076
                            claim.wc_Status__c = rec.wc_Status__c;
                            claim.WC_CalloutError__c=rec.WC_CalloutError__c; // Added for Storing exception message on Claim Record
                            // Added for the Story 3968076 Starts
                            if(rec.wc_Status__c =='Refused'){
                                claim.WC_Claim_Rejection_reason__c = rec.WC_Claim_Rejection_reason__c;
                            }
                            // Added for the Story 3968076 Ends
                        }
                    }
                    update claim;
                }
            }else if(claim.WC_ClaimType__c !='E' && claim.WC_ClaimType__c !='1' && claim.WC_ClaimType__c !='A'){
                claim.WC_Interim_Status__c = strInterStatus;
                update claim;
            }else{
                WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_MSPCalloutClass',null,'iTAAP',claim.Id,'Value of Product Or Dealer is blank');
                claim.wc_Status__c='Wait';
                claim.WC_Interim_Status__c = strInterStatus;
                claim.WC_MSP_Response__c = strMSPResponse;
                claim.WC_CalloutError__c='Value of Product Or Dealer is blank'; // Added for Storing exception message on Claim Record
                update(claim);
            }
        }catch(Exception ex){
            WC_ErrorLoggerClass.createErrorLog('WCMS','Outbound','WC_MSPCalloutClass',ex,'iTAAP',claim.Id,'MSP');
            claim.wc_Status__c='Wait';
            claim.WC_Interim_Status__c = strInterStatus;
            claim.WC_MSP_Response__c = strMSPResponse;
            claim.WC_CalloutError__c=ex.getMessage(); // Added for Storing exception message on Claim Record
            update(claim);
        }
    }
    
    /**
      * @description : Method to get the Response from Material Price Stock System
      * @param : Id accountId,Id dealerId,Id productId,String strClaimKind,String strConsCtry,Boolean bolIsReturn
      * @return : List<WC_Claim__c>
    */
    
    public static List<WC_Claim__c> getMSP(Id accountId,Id dealerId,Id productId,String strClaimKind,String strConsCtry,Boolean bolIsReturn){
        String resMSP='';
        strCur='';
        decConCur=1.0;
        decConCurEur = 1.0; // Added for the Story 3949777
        List<WC_Claim__c> lstClaim=new List<WC_Claim__c>();
        mapCT=new Map<String,String>();
        Set<Id> setAccIds=new Set<Id>();
        mapAcc=new Map<Id,Account>();
        Decimal decYCIPAmount = 0.0; // Added for the Story 3949777
        Decimal decKW00Amount = 0.0; // Added for the Story 3949777
        Decimal decYLLPAmount = 0.0;
        if(dealerId!=null){
            setAccIds.add(dealerId);
            idDealer=dealerId;
        }
        if(accountId !=null){
            setAccIds.add(accountId);
            idAcc=accountId;
        }
        if(setAccIds.size()>0){
            idProd=productId;
            for(Account objAcc : [Select Id,Name,WC_Customer__r.WC_SAP_Identification__c,WC_Customer_Name__r.WC_SAP_Identification__c,CurrencyIsoCode,WC_Claimer_Class__c,
                                  WC_Home_Address__CountryCode__s,
                                  WC_Sales_Area__c,WC_Sales_Area__r.WC_Sales_Organization__c,WC_Sales_Area__r.WC_Distribution_Channel__c,WC_Sales_Area__r.WC_Division__c,
                                  WC_Sales_Area__r.WC_Company_Code__c,WC_Ship_To_Partner__c,WC_Ship_To_Partner__r.WC_SAP_Identification__c,
                                  WC_Ship_To_Partner__r.CurrencyIsoCode,WC_Ship_To_Partner__r.WC_Claimer_Class__c,
                                  WC_Ship_To_Partner__r.WC_Home_Address__CountryCode__s,
                                  WC_Ship_To_Partner__r.WC_Sales_Area__c,WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Sales_Organization__c,
                                  WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Distribution_Channel__c,WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Division__c,
                                  WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Company_Code__c,WC_Cla_Cur__c
                                  from Account where id IN :setAccIds]){
                mapAcc.put(objAcc.id,objAcc);
            }
            if(mapAcc.size()>0){
                WC_Claim__c objClaim=new WC_Claim__c();
                objClaim.WC_CalloutError__c='';                                
                WC_CalloutConfigurations__c mspAPIDetailsForToken=WC_CalloutConfigurations__c.getInstance('MaterialPriceStockToken');
                String getAccessTokenForMPS=getAccessToken(mspAPIDetailsForToken,AccountId);
                String strErrorDetails='';
                if(getAccessTokenForMPS !=null && ProductId !=null){
                    // Added 'Main_Article_Group_Code__c' for the Story 3949777
                    Master_Product__c objMP=[Select id,Name,WC_Product_Group__c,Main_Article_Group_Code__c from Master_Product__c where id =:ProductId];
                    WC_Domain_Classification__mdt mdtDC=new WC_Domain_Classification__mdt();
                    String strHACC='';
                    String strSACC='';
                    String strCC='';
                    String strSASO='';
                    String strSADC='';
                    String strSADD='';
                    if(idDealer !=null){
                        idDealer_Account=idDealer;
                        strHACC=(mapAcc.containsKey(idDealer_Account)) ? mapAcc.get(idDealer_Account).WC_Home_Address__CountryCode__s : '';
                        strSACC=(mapAcc.containsKey(idDealer_Account) && mapAcc.get(idDealer_Account).WC_Sales_Area__c !=null) 
                            ? mapAcc.get(idDealer_Account).WC_Sales_Area__r.WC_Company_Code__c : '';
                        strCC=(strConsCtry !='' ? strConsCtry :'');
                        strSASO=(mapAcc.containsKey(idDealer_Account) && mapAcc.get(idDealer_Account).WC_Sales_Area__c !=null) 
                            ? mapAcc.get(idDealer_Account).WC_Sales_Area__r.WC_Sales_Organization__c : '';
                        strSADC=(mapAcc.containsKey(idDealer_Account) && mapAcc.get(idDealer_Account).WC_Sales_Area__c !=null) 
                            ? mapAcc.get(idDealer_Account).WC_Sales_Area__r.WC_Distribution_Channel__c : '';
                        strSADD=(mapAcc.containsKey(idDealer_Account) && mapAcc.get(idDealer_Account).WC_Sales_Area__c !=null) 
                            ? mapAcc.get(idDealer_Account).WC_Sales_Area__r.WC_Division__c : '';
                    }
                    else if(idDealer ==null && idAcc != null){
                        idDealer_Account=idAcc;
                        strHACC=(mapAcc.containsKey(idDealer_Account)) ? mapAcc.get(idDealer_Account).WC_Home_Address__CountryCode__s : '';
                        strSACC=(mapAcc.containsKey(idDealer_Account) && mapAcc.get(idDealer_Account).WC_Ship_To_Partner__r.WC_Sales_Area__c !=null) 
                            ? mapAcc.get(idDealer_Account).WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Company_Code__c : '';
                        strCC=(strConsCtry !='' ? strConsCtry :'');
                        strSASO=(mapAcc.containsKey(idDealer_Account) && mapAcc.get(idDealer_Account).WC_Ship_To_Partner__r.WC_Sales_Area__c !=null) 
                            ? mapAcc.get(idDealer_Account).WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Sales_Organization__c : '';
                        strSADC=(mapAcc.containsKey(idDealer_Account) && mapAcc.get(idDealer_Account).WC_Ship_To_Partner__r.WC_Sales_Area__c !=null) 
                            ? mapAcc.get(idDealer_Account).WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Distribution_Channel__c : '';
                        strSADD=(mapAcc.containsKey(idDealer_Account) && mapAcc.get(idDealer_Account).WC_Ship_To_Partner__r.WC_Sales_Area__c !=null) 
                            ? mapAcc.get(idDealer_Account).WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Division__c : '';
                    }
                    Set<String> stHCC=new Set<String>();
                    if(strHACC != '' && strHACC != Null){
                        stHCC.add(strHACC);
                    }
                    if(strCC !='' && strCC !=null && strHACC != strCC){
                        stHCC.add(strCC);            
                    }
                    Set<String> stCCs=new Set<String>();
                    if(strSACC !='' && strSACC !=null){
                        stCCs.add(strSACC);            
                    }
                    for(WC_Domain_Classification__mdt objmtdDC:getDomainClassification(stHCC,stCCs,strSASO,strSADC,strSADD)){
                        if(objmtdDC.WC_Country_Region__c !=null && objmtdDC.WC_Country_Region__r.WC_Country_ISO_Code__c==strCC){
                            if(bolIsReturn){
                                strRD=objmtdDC.DeveloperName;
                                objClaim.WC_Return_Domain__c=objmtdDC.DeveloperName;   
                            }
                            else{
                                strED=objmtdDC.DeveloperName;
                                objClaim.WC_Exchange_Domain__c=objmtdDC.DeveloperName;
                            }
                            mdtDC=objmtdDC;
                        }
                        else if(objmtdDC.WC_Country_Region__c !=null && objmtdDC.WC_Country_Region__r.WC_Country_ISO_Code__c==strHACC){
                            strCD=objmtdDC.DeveloperName;
                            objClaim.WC_Credit_Domain__c=objmtdDC.DeveloperName;
                            if((strED == null || strED=='') && !bolIsReturn){
                                strED=objmtdDC.DeveloperName;
                                objClaim.WC_Exchange_Domain__c=objmtdDC.DeveloperName;
                            }
                            if((strRD == null || strRD=='') && bolIsReturn){
                                strRD=objmtdDC.DeveloperName;
                                objClaim.WC_Return_Domain__c=objmtdDC.DeveloperName;
                            }
                            mdtDC=objmtdDC;
                        }
                    }
                    if(mapAcc.containsKey(idAcc) && mapAcc.get(idAcc).WC_Cla_Cur__c != null){
                        strCur=mapAcc.get(idAcc).WC_Cla_Cur__c;
                    }
                    if(mdtDC!=null && objMP!=null){
                        WC_CalloutConfigurations__c mpsAPIDetails=WC_CalloutConfigurations__c.getInstance('MaterialPriceStockDigital');
                        String basedURLForPriceStoke=mpsAPIDetails.Base_URL__c;
                        String endPointForPriceStoke=mpsAPIDetails.End_Point_URL__c;
                        String endPointURLForPriceStoke=basedURLForPriceStoke+endPointForPriceStoke;
                        String requestBodyForPriceStoke=prepareRequestBodyForMPS(mapAcc.get(idDealer_Account),objMP.Name,strClaimKind,mdtDC,bolIsReturn);
                        // Added for the Story 3968076 Starts
                        WC_materialPriceStockRequestWrapper objMSP = (WC_materialPriceStockRequestWrapper)JSON.deserialize(requestBodyForPriceStoke, WC_materialPriceStockRequestWrapper.class);
                        String requestBodyForPriceStokeNew = objMSP.MaterialInfo.BasicMaterialNumber;
                        objClaim.WC_12_CN_Number__c = objMSP.MaterialInfo.BasicMaterialNumber; // Moved up for the Story 3968076 
                        if(requestBodyForPriceStokeNew == ''){
                            strMSPResponse=strMaterialMsg;
                            objClaim.WC_Status__c='Refused';
                            objClaim.WC_Claim_Rejection_reason__c = strMaterialMsg;
                            objClaim.WC_CalloutError__c=strMaterialMsg;
                            lstClaim.add(objClaim);    
                        }
                        else{
                        // Added for the Story 3968076 Ends
                            HttpResponse resForPriceStoke=new HttpResponse();
                            String strcorrelationId=idDealer_Account+' - '+idProd+' - '+System.Now();
                            resForPriceStoke=httpCalloutMethod(requestBodyForPriceStoke,'POST',endPointURLForPriceStoke,mpsAPIDetails.Header_Content__c,strcorrelationId,
                                                               getAccessTokenForMPS);
                            objClaim.WC_MSP_Response__c=saveMSPResponseOnClaim(resForPriceStoke.getBody()); // Added for the Story 3486279
                            strMSPResponse = objClaim.WC_MSP_Response__c;
                            if(resForPriceStoke.getStatusCode()==200){
                                //Updating Claim CurrencyISOCode
                                
                                resMSP=resForPriceStoke.getBody().replaceAll('Currency','PriceCurrency');
                                WC_materialPriceStockResponseWrapper responseWrap=(WC_materialPriceStockResponseWrapper)JSON.deserialize(resMSP,WC_materialPriceStockResponseWrapper.class);
                                try{
                                    if(responseWrap !=null){
                                        WC_Product_Group_Country__c objPGCNew = new WC_Product_Group_Country__c();
                                        for(WC_Product_Group_Country__c objPGC : [Select id,WC_Cost_of_Non_Quality__c,WC_Stock_Check_Limit__c from WC_Product_Group_Country__c 
                                                                                  where WC_Product_Group__c = :objMP.WC_Product_Group__c 
                                                                                  AND WC_Country__c=:mapAcc.get(idDealer_Account).WC_Home_Address__CountryCode__s limit 1]){
                                            objPGCNew=objPGC;    
                                        }
                                        String strClaimerClass='';
                                        if(idDealer !=null){
                                            strClaimerClass=mapAcc.get(idDealer_Account).WC_Claimer_Class__c;    
                                        }
                                        else if(idDealer==null && idAcc !=null){
                                            strClaimerClass=mapAcc.get(idDealer_Account).WC_Ship_To_Partner__r.WC_Claimer_Class__c;    
                                        }
                                        List<WC_Associated_Product_Group__c> objAPGNew=new List<WC_Associated_Product_Group__c>();
                                        for(WC_Associated_Product_Group__c objAPG:[Select Id,Name,WC_Claimer_Account__c,WC_Claimer_Class__r.Name,WC_Credit_Percent_for_Exchange__c,
                                                                                   WC_Claimer_Class__r.WC_Claimer_Class_Code__c from WC_Associated_Product_Group__c 
                                                                                   where WC_Product_Group_Country__r.WC_Country__c =:mapAcc.get(idDealer_Account).WC_Home_Address__CountryCode__s 
                                                                                   AND WC_Product_Group_Country__r.WC_Product_Group__c=:objMP.WC_Product_Group__c
                                                                                   AND (WC_Claimer_Account__c=:mapAcc.get(idDealer_Account).Id 
                                                                                       OR WC_Claimer_Class__r.WC_Claimer_Class_Code__c=:strClaimerClass)]){
                                            objAPGNew.add(objAPG);
                                        }
                                        for(WC_materialPriceStockResponseWrapper.priceResponseWrapper objpriceResponseWrapper : responseWrap.Price){
                                            Decimal decAmount = Decimal.valueOf(objpriceResponseWrapper.AmountValue);
                                            // Updated for the Story 3949777
                                            decConCur=1.0;
                                            decConCurEur = 1.0; // Added for the Story 3949777
                                            if(!String.isBlank(strCur)){
                                                // Added for the Story 3949777 Starts
                                                String srtAccCur = mapAcc.get(idDealer_Account).CurrencyIsoCode;
                                                String strPriceCur=(!String.isBlank(objpriceResponseWrapper.PriceCurrency)) ? String.ValueOf(objpriceResponseWrapper.PriceCurrency) : srtAccCur;
                                                // Added for the Story 3949777 Ends
                                                if(strPriceCur !='EUR'){
                                                     decConCur=checkAndConvertPrice(strPriceCur,'EUR');
                                                     decConCurEur=checkAndConvertPrice(strPriceCur,'EUR'); // Added for the Story 3949777
                                                } 
                                                if(strCur!='EUR'){
                                                    decConCur=decConCur*(checkAndConvertPrice('EUR',strCur));
                                                }
                                            }
                                            if(mapCT.containsKey('NetPrice') && objpriceResponseWrapper.ConditionType == mapCT.get('NetPrice')){
                                                objClaim.WC_Product_Net_Price__c=decAmount*decConCur;   
                                            }
                                            if(mapCT.containsKey('ListPrice') && objpriceResponseWrapper.ConditionType == mapCT.get('ListPrice')){
                                                decYLLPAmount=decAmount*decConCur;
                                            }
                                            if(mapCT.containsKey('FactoryCostPrice') 
                                                && objpriceResponseWrapper.ConditionType == mapCT.get('FactoryCostPrice')){
                                                objClaim.WC_FCP_Plus_Price__c=decAmount*decConCur;
                                                decKW00Amount = decAmount*decConCurEur; // Added for the Story 3949777
                                            }
                                            else if(mapCT.containsKey('InterCompanyPrice') 
                                                    && objpriceResponseWrapper.ConditionType == mapCT.get('InterCompanyPrice')){
                                                decYCIPAmount = decAmount*decConCurEur; // Added for the Story 3949777
                                                if(objPGCNew!=null){
                                                        objClaim.WC_FCP_Plus_Price__c=(decAmount*(objPGCNew.WC_Cost_of_Non_Quality__c/100)*decConCur);
                                                }
                                            }
                                        }
                                        for(WC_Associated_Product_Group__c objAPG:objAPGNew){
                                            if(objAPG.WC_Claimer_Account__c==mapAcc.get(idDealer_Account).Id && objClaim.WC_Product_Net_Price__c != null){
                                                objClaim.WC_Total_Credit_Amount_Cur__c=((objClaim.WC_Product_Net_Price__c)*(objAPG.WC_Credit_Percent_for_Exchange__c/100)*decConCur);
                                                objClaim.WC_Associated_Product_Group_id__c=objAPG.id;
                                                break;
                                            }
                                            else if(objClaim.WC_Total_Credit_Amount_Cur__c ==null &&  objAPG.WC_Claimer_Class__r.WC_Claimer_Class_Code__c ==strClaimerClass 
                                                    && objClaim.WC_Product_Net_Price__c != null){
                                                objClaim.WC_Total_Credit_Amount_Cur__c=((objClaim.WC_Product_Net_Price__c)*(objAPG.WC_Credit_Percent_for_Exchange__c/100)*decConCur);
                                                objClaim.WC_Associated_Product_Group_id__c=objAPG.id;
                                            }                                       
                                        }
                                         
                                        if(responseWrap.Stock.AvailabilityDate != '0000-00-00'){ // Added for the Story 3952356
                                            objClaim.WC_Availability_Date__c=Date.ValueOf(responseWrap.Stock.AvailabilityDate);
                                        }
                                        if(objPGCNew!=null && objPGCNew.WC_Stock_Check_Limit__c<Integer.ValueOf(responseWrap.Stock.AvailabilityQuantity)){
                                            objClaim.WC_Availability_Quantity__c=Integer.ValueOf(responseWrap.Stock.AvailabilityQuantity);
                                        }
                                        else
                                            objClaim.WC_Availability_Quantity__c=0;
                                        // Added for the Story 3949777 Starts
                                        if(decYLLPAmount <= 0 && decYCIPAmount == 0.00 && decKW00Amount == 0.00){
                                            objClaim.WC_CalloutError__c = 'Factory Cost Price and Inter Company Price is Blank in MSP Callout';
                                            objClaim.WC_Status__c = 'Wait';
                                        }
                                        else{
                                            objClaim.WC_CoNQ_Margin_Correction_EUR__c = calculateCoNQMarginCorrection(decYCIPAmount, decKW00Amount, objMP.Main_Article_Group_Code__c,
                                                                                                                      objPGCNew.WC_Cost_of_Non_Quality__c);        
                                        }
                                        // Added for the Story 3949777 Ends
                                        lstClaim.add(objClaim);
                                    }
                                }
                                catch(exception ex){
                                    objclaim.WC_MSP_Response__c = resMSP;
                                    objclaim.WC_CalloutError__c = 'ServerError';
                                    lstClaim.add(objClaim);
                                }
                            }else{
                                resMSP=resForPriceStoke.getBody();
                                WC_ErrorLoggerClass.ErrorLog log=new WC_ErrorLoggerClass.ErrorLog();
                                log.appName='WCMS';
                                log.direction='Outbound';
                                log.errorDescription='Error in WC_MSPCalloutClass - ' + resMSP;
                                log.errorStatus='New';
                                log.externalSystem='MSP -'+endPointURLForPriceStoke;
                                log.messageBody=String.valueOf(resForPriceStoke.getStatusCode())+' - '+requestBodyForPriceStoke;
                                log.opType='MSP';
                                WC_ErrorLoggerClass.addErrorLog(log);
                                strErrorDetails=resMSP;
                                String responseBodyString = resForPriceStoke.getBody();
                                Map<String, Object> responseBody = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                                String errordesc = (string)responseBody.get('errorDesc');
                                String correlationId = (string)responseBody.get('correlationId');
                                Decimal errorCode = (decimal)responseBody.get('errorCode');
                                objClaim.WC_CalloutError__c=errordesc+' '+errorCode+' '+correlationId+' Date/Time : '+System.Now();
                                objClaim.WC_Status__c='Wait';
                                lstClaim.add(objClaim);
                            }
                        }
                    }
                }
                else{
                    objClaim.WC_CalloutError__c='Connection Refused';
                    objClaim.WC_Status__c='Wait';
                    lstClaim.add(objClaim);    
                }
            }
        }
        return lstClaim;
    }
    
    /**
      * @description : Method to get the Access Token from Material Price Stock System
      * @param : WC_CalloutConfigurations__c mspAPIDetailsForToken,String accId
      * @return : String
    */
    
    public static string getAccessToken(WC_CalloutConfigurations__c mspAPIDetailsForToken,String accId){
        String token='';
        String basedURLForToken=mspAPIDetailsForToken.Base_URL__c;
        String endPointForToken=mspAPIDetailsForToken.End_Point_URL__c;
        String endPointURLForToken=basedURLForToken+endPointForToken;
        String responseBody;
        HttpResponse resForToken=new HttpResponse();
        String client_Id=mspAPIDetailsForToken.Client_Id__c;
        String client_secret=mspAPIDetailsForToken.Client_Secret__c;
        String scope=mspAPIDetailsForToken.Scope__c;
        String grant_type=mspAPIDetailsForToken.Grant_Type__c;
        String requestBodyForToken=
            'client_Id='+EncodingUtil.urlEncode(client_Id,encodingScheme)+
            '&client_secret='+EncodingUtil.urlEncode(client_secret,encodingScheme)+
            '&scope='+EncodingUtil.urlEncode(scope,encodingScheme)+
            '&grant_type='+EncodingUtil.urlEncode(grant_type,encodingScheme);
        resForToken=httpCalloutMethod(requestBodyForToken,'GET',endPointURLForToken,mspAPIDetailsForToken.Header_Content__c,'','');
        if(resForToken.getStatusCode()==200){
            responseBody=resForToken.getBody();
            Map<String,String> responseMapForToken=new Map<String,String>();
            JSONParser parserForToken=JSON.createParser(responseBody);
            while(parserForToken.nextToken() !=null){
                if((parserForToken.getCurrentToken() ==JSONToken.FIELD_NAME)){
                    String fieldName=parserForToken.getText();
                    parserForToken.nextToken();
                    responseMapForToken.put(fieldName,parserForToken.getText());
                }
            }
            if(responseMapForToken != null && responseMapForToken.get('access_token') != null){
                token=responseMapForToken.get('access_token');
            }
        }else if(resForToken.getStatusCode() !=200){
            responseBody=resForToken.getBody();  
            WC_ErrorLoggerClass.ErrorLog log=new WC_ErrorLoggerClass.ErrorLog();
            log.appName='WCMS';
            log.direction='Outbound';
            log.errorDescription='Error in WC_MSPCalloutClass - ' + responseBody;
            log.errorStatus='New';
            log.externalSystem='MSP -'+endPointURLForToken;
            log.messageBody=String.valueOf(resForToken.getStatusCode())+' - '+requestBodyForToken;
            log.opType='MSP';
            WC_ErrorLoggerClass.addErrorLog(log);
        }
        return token;
    }
    
    /**
      * @description : Generic Callout method
      * @param : String requestBody, String requestMethod, String endPointURL, String headerContent, String correlation_Id, String accessToken
      * @return : HttpResponse
    */
    
    public static HttpResponse httpCalloutMethod(String requestBody, String requestMethod, String endPointURL, String headerContent, String correlation_Id, String accessToken){
        Http http=new Http();
        HttpRequest req=new HttpRequest();
        HttpResponse res=new HttpResponse();
        req.setEndpoint(endPointURL);
        req.setMethod(requestMethod);
        req.setTimeout(120000);
        req.setHeader('Content-Type', headerContent);
        if(correlation_Id != null || correlation_Id != ''){
            req.setHeader('X-Correlation-ID',correlation_Id);
        }
        if(accessToken != null || accessToken != ''){
            req.setHeader('Authorization','Bearer '+accessToken+'');
        }
        req.setBody(requestBody);
        
        res = http.send(req);
        if(res.getStatusCode() !=200){
            String responseBody=res.getBody();  
            WC_APILogging_Utility.apilog(requestBody,responseBody,null,'',res.getStatusCode(),'MSP',''); 
        }
        return res;
    }
    
    /**
     * 
      * @description : Method to Prepare Request Body
      * @param : Account objAcc, String strProductName,String strClaimType,WC_Domain_Classification__mdt objDC,Boolean bolIsReturn
      * @return : String
    */
    
    public static string prepareRequestBodyForMPS(Account objAcc, String strProductName,String strClaimType,WC_Domain_Classification__mdt objDC,Boolean bolIsReturn){
        String requestBody='';
        WC_materialPriceStockRequestWrapper  materialReqWapper= new WC_materialPriceStockRequestWrapper();
        WC_materialPriceStockRequestWrapper.apiHeaderRequestWrapper apiReqWrapper=new WC_materialPriceStockRequestWrapper.apiHeaderRequestWrapper();
        WC_materialPriceStockRequestWrapper.materialInfoRequestWrapper materialInfoReqWrapper=new WC_materialPriceStockRequestWrapper.materialInfoRequestWrapper();
        WC_materialPriceStockRequestWrapper.conditionTypeRequestWrapper conditionReqWrapper=new WC_materialPriceStockRequestWrapper.conditionTypeRequestWrapper();
        
        apiReqWrapper.correlationId=idDealer_Account+' - '+idProd+' - '+System.Now();
        apiReqWrapper.recordName=objAcc.Name;
        apiReqWrapper.recordId=idDealer_Account;
        apiReqWrapper.consumer='SFMFC';
        apiReqWrapper.provider='SAP PO';
        apiReqWrapper.consumerTimestamp=String.ValueOf(System.Now());
        apiReqWrapper.testMode=System.Label.Test_Mode;
        apiReqWrapper.info1='';
        apiReqWrapper.info2='';
        apiReqWrapper.info3='';
        if(objDC!=null){
            conditionReqWrapper.NetPriceConditionType=objDC.WC_Condition_Net_Price__c;
            mapCT.put('NetPrice',objDC.WC_Condition_Net_Price__c);
            conditionReqWrapper.ListPriceConditionType=objDC.WC_Condition_List_Price__c;
            mapCT.put('ListPrice',objDC.WC_Condition_List_Price__c);
            conditionReqWrapper.InterCompanyCostConditions=objDC.WC_Condition_Inter_Company_Price__c;
            mapCT.put('InterCompanyPrice',objDC.WC_Condition_Inter_Company_Price__c);
            conditionReqWrapper.FactoryCostPriceConditions=objDC.WC_Condition_Factory_Cost_Price__c;
            mapCT.put('FactoryCostPrice',objDC.WC_Condition_Factory_Cost_Price__c);
            conditionReqWrapper.ConsumerAdvicePriceCostConditions=objDC.WC_Customer_Advice_Price__c;
            mapCT.put('CustomerAdvicePrice',objDC.WC_Customer_Advice_Price__c);
            materialInfoReqWrapper.StorageLocation=(objDC.WC_Storage_Location__c == '' || objDC.WC_Storage_Location__c == null ) ? 'MAIN' : objDC.WC_Storage_Location__c ;
            materialInfoReqWrapper.Plant=objDC.WC_Plant_Free_Of_Charge_Order__c;
            materialInfoReqWrapper.OrderType=objDC.WC_Price_Order_Type__c;
        }
        if(objAcc!=null){
            // Updated for Bug : 3662243 Starts
            if(objAcc.WC_Customer_Name__r.WC_SAP_Identification__c != null){
                materialInfoReqWrapper.CustomerNumber=WC_Utilities.validateSAPCustomerNumber(objAcc.WC_Customer_Name__r.WC_SAP_Identification__c);
            }
            else if(objAcc.WC_Customer__r.WC_SAP_Identification__c != null){
                materialInfoReqWrapper.CustomerNumber=WC_Utilities.validateSAPCustomerNumber(objAcc.WC_Customer__r.WC_SAP_Identification__c);
            }
            // Updated for Bug : 3662243 Ends  
            materialInfoReqWrapper.SalesOrganisation=objAcc.WC_Sales_Area__r.WC_Sales_Organization__c;
            materialInfoReqWrapper.DistributionChannel=objAcc.WC_Sales_Area__r.WC_Distribution_Channel__c;
            materialInfoReqWrapper.Division=objAcc.WC_Sales_Area__r.WC_Division__c;
            materialInfoReqWrapper.CurrencyValue=soldtoconvCurrency(objAcc.id);
            materialInfoReqWrapper.ConditionType=conditionReqWrapper;
            materialReqWapper.APIHeader=apiReqWrapper;
            materialReqWapper.MaterialInfo=materialInfoReqWrapper;
        }
        if(strProductName !=''){
            materialInfoReqWrapper.BasicMaterialNumber=get12NC(objAcc.WC_Sales_Area__r.WC_Division__c,objAcc.WC_Sales_Area__r.WC_Sales_Organization__c,
                                                                objAcc.WC_Sales_Area__r.WC_Distribution_Channel__c,strProductName,strClaimType); // Added for the Story 3968076
        }
        requestBody=JSON.serialize(materialReqWapper);
        return requestBody;
    }
    
    /**
      * @description : Method to get Domain Classification Details
      * @param : Set<String> strHCC,Set<String> strCCs,String strSASO,String strSADC,String strSADD
      * @return : List<WC_Domain_Classification__mdt>
    */
    
    public static List<WC_Domain_Classification__mdt> getDomainClassification(Set<String> strHCC,Set<String> strCCs,String strSASO,String strSADC,String strSADD){
        List<WC_Domain_Classification__mdt> mdtDC = new List<WC_Domain_Classification__mdt>([Select id,DeveloperName,WC_Company_Code__c,WC_Country_Region__r.WC_Country_ISO_Code__c,
                                                                                             WC_Distribution_Channel__c,WC_Division__c,WC_Purchase_Organization__c,
                                                                                             WC_Sales_Org__c,WC_Condition_Factory_Cost_Price__c,WC_Condition_Inter_Company_Price__c,
                                                                                             WC_Condition_List_Price__c,WC_Condition_Net_Price__c,WC_Customer_Advice_Price__c,WC_Storage_Location__c,
                                                                                             WC_Order_Type_Credit__c,WC_Order_Type_FOC__c,WC_Order_Type_RIW__c,WC_Plant_Credit_Order__c,
                                                                                             WC_Plant_Free_Of_Charge_Order__c,WC_Plant_Return_Order__c,WC_Price_Order_Type__c
                                                                                             from WC_Domain_Classification__mdt where
                                                                                             WC_Country_Region__c in (Select Id from WC_Country_Config__mdt where WC_Country_ISO_Code__c IN :strHCC) 
                                                                                             AND WC_Company_Code__c IN :strCCs AND WC_Sales_Org__c =:strSASO AND WC_Distribution_Channel__c =:strSADC
                                                                                             AND WC_Division__c =:strSADD]);
        return mdtDC;
    }
    
    /**
      * @description : Method to get Currency Conversion Details
      * @param : String strFromCurr, String strToCurr
      * @return : Decimal
    */
    
    public static Decimal checkAndConvertPrice(String strFromCurr, String strToCurr){
        Decimal cRate=0;
        WC_Currency_Conversion_Rates__mdt curcon = [SELECT WC_Currency_Rate__c,WC_From_Currency__c,WC_To_Currency__c,WC_Quotation_Qer__c  FROM WC_Currency_Conversion_Rates__mdt 
                                                    WHERE WC_From_Currency__c = :strFromCurr and WC_To_Currency__c=:strToCurr]??null;
        if (curcon<> null) {
            cRate = curcon.WC_Currency_Rate__c / curcon.WC_Quotation_Qer__c ;
        }
        return cRate;    
    }
    
    // Added for the Story 3486279 Starts
    
    /**
      * @description : Method to save MSP Response on Claim
      * @param : String strMSPResponse
      * @return : String
    */
    
    public static String saveMSPResponseOnClaim(String strMSPResponse){
        String msgBody = strMSPResponse;
        if((msgBody.contains('<') || msgBody.contains('>')) &&( !msgBody.contains('CDATA'))){
            msgBody.replace('<','&lt;');
            msgBody.replace('>','&gt;');
            msgBody='<![CDATA['+msgBody+']]>';
        }
        return msgBody;
    }
    
    // Added for the Story 3486279 Ends    
    
    /**
      * @description : Method to invoke File Upload and get the MSP Response
      * @param : List<WC_Claim__c> inputVarList
      * @return : Void
    */
    
    @InvocableMethod(label='Run_fileupload')
    public static void invokefileupload(List<WC_Claim__c> inputVarList) {
        WC_Claim__c objClaim = new WC_Claim__c();
        for(WC_Claim__c rec: inputVarList){
            objClaim = rec;
        }
        if(WC_ClaimPreScreeningUtilityCtrl.validateClaim(objClaim)){
            return;
        }
        invokeMSPFromFuture(objClaim.Account__c, objClaim.WC_Dealer_Ship_To_Identification__c,
                            objClaim.WC_Exchange_by_Product__c,objClaim.WC_ClaimType__c,'',objClaim.wc_With_Return__c,objClaim.Id);
    }
    
    // Added for the Story 3949777 Starts
    
    /*
    * @description : Calcualtes and returns the value of CoNQ Margin Correction.
    * @param : Decimal amtYCIP, Decimal amtKW00, String prodMAG, Decimal pgcCoNQ
    * @return : The value of CoNQ Margin Correction
    */
    
    public static decimal calculateCoNQMarginCorrection(Decimal amtYCIP, Decimal amtKW00, String prodMAG, Decimal pgcCoNQ){
        Decimal decCoNQMarginCorrection = 0.0;
        Decimal decCoNQ = 0.0;
        if(amtYCIP > 0.00 && amtKW00 > 0.00){
            decCoNQMarginCorrection = (amtYCIP - amtKW00);
        }
        else{ 
            if(prodMAG != null && prodMAG != ''){
                for(WC_Margin_Setting__c objMS : [Select id, WC_Cost_of_Non_Quality__c from WC_Margin_Setting__c where WC_MAG__c = :prodMAG limit 1]){
                    decCoNQ = (objMS.WC_Cost_of_Non_Quality__c/100);    
                }
            }
            if(decCoNQ == 0.0) {
                decCoNQ = ((pgcCoNQ != null) ? (pgcCoNQ/100) : 0.0);    
            }
            if((amtKW00 > 0.0) && (amtYCIP == 0.0) && decCoNQ != 0.0){
                decCoNQMarginCorrection = ((amtKW00/decCoNQ) - amtKW00);
            }
            else if((amtKW00 == 0.0) && (amtYCIP > 0.0)){
                decCoNQMarginCorrection = (amtYCIP - (decCoNQ*amtYCIP));
            }
        }
        return decCoNQMarginCorrection;
    }
    
    // Added for the Story 3949777 Ends
    
    // Added for the Story 3968076 Starts
    
    /*
    * @description : Query and share the applicable value of 12NC
    * @param : String strDiv,String strSO,String strDC,String strExProd,String strClaimType
    * @return : String
    */
    
    public static String get12NC(String strDiv,String strSO,String strDC,String strExProd,String strClaimType){
        String str12NC = '';
        String strLeadingZeros = '000000';
        List<WC_Price_Sales_Area__c> listObjPSA = new List<WC_Price_Sales_Area__c>();
        listObjPSA = [SELECT Id, WC_DChain_Specification_Status__c, WC_Material_Name__c, WC_Material_Name__r.Name from WC_Price_Sales_Area__c where WC_Division__c =:strDiv
                                            AND WC_Sales_Organization__c =:strSO AND WC_Distribution_Channel__c =:strDC AND WC_Type__c = 'Product Sales Area' AND WC_Material_Name__r.WC_Model_Number__r.Name =:strExProd
                                            AND WC_DChain_Specification_Status__c IN ('30','50','70','AA','AB','AC') ORDER BY WC_DChain_Specification_Status__c ASC, LastModifiedDate DESC];                                

        if(listObjPSA.isEmpty()) {
            listObjPSA = [SELECT Id, WC_DChain_Specification_Status__c, WC_Material_Name__c, WC_Material_Name__r.Name from WC_Price_Sales_Area__c WHERE WC_Division__c =:strDiv
                                            AND WC_Sales_Organization__c =:strSO AND WC_Type__c = 'Product Sales Area' AND WC_Material_Name__r.WC_Model_Number__r.Name =:strExProd
                                            AND WC_DChain_Specification_Status__c IN ('30','50','70','AA','AB','AC') ORDER BY WC_DChain_Specification_Status__c ASC, LastModifiedDate DESC];
        }
        for(WC_Price_Sales_Area__c objPSA : listObjPSA){
            // Added for the Story 4029866 Starts
            switch on objPSA.WC_DChain_Specification_Status__c {
                when '30' {
                    str12NC = strLeadingZeros+objPSA.WC_Material_Name__r.Name;
                    break;
                }
                when '50' {
                    str12NC = strLeadingZeros+objPSA.WC_Material_Name__r.Name;
                    break;
                }
                when '70' {
                     if(strClaimType == '1' || strClaimType == 'A'){
                        str12NC = strLeadingZeros+objPSA.WC_Material_Name__r.Name;
                        break;
                     }
                }
                when 'AA' {
                    str12NC = strLeadingZeros+objPSA.WC_Material_Name__r.Name;
                    break;
                }
                when 'AB' {
                    str12NC = strLeadingZeros+objPSA.WC_Material_Name__r.Name;
                    break;
                }
                when 'AC' {
                    str12NC = strLeadingZeros+objPSA.WC_Material_Name__r.Name;
                    break;
                }
                when else {
                    str12NC = '';
                }
            }
            // Added for the Story 4029866 Ends
        }
        return str12NC;
    }
    
    // Added for the Story 3968076 Ends
    /*
    * @description : Get sold to currency 
    * @param : delaer id
    * @return : String
    */
   public static string soldtoconvCurrency( id dealerid) {
        string soldtoCur;    
        Account acct=[SELECT id, WC_Customer_Name__r.WC_Sales_Area__r.name,
                      WC_Customer_Name__r.CurrencyIsoCode, WC_Customer_Name__r.id ,WC_Customer_Name__r.WC_Language__c,
                      WC_Ship_To_Partner__r.WC_Sales_Area__r.name ,WC_Customer_Name__r.WC_Country__c
                      FROM account WHERE WC_Ship_To_Partner__c=:dealerid
                      and RecordType.name='Claimer' and WC_Status__c ='Active'  LIMIT 1]??null;
        if (acct!=null){
            soldtoCur=acct!=null? acct.WC_Customer_Name__r.CurrencyIsoCode:null;
        }
        return soldtoCur;  
    }   
}