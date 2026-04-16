/*
 Class Created by Snehal Raut for Campaign for NBA lightning component
 Creation Date = 18-09-19
 Project - PIL Sustain
 Reference component name - B2C_CreateCampaignForm
*/

public class B2C_CreateNBACampaign{
    //var name CampaignName small
    // Label hardcoded text
    @AuraEnabled
    public static String insertCampaignforNBA(String CampaignName,String countryCode, String campaignCategory, String productCategory, String productSubCategory, String productCTN, String voucherPercent, Date validFrom, Date validTill, String description)
    {
        
        String strMessage;
        List<Recommendation> listExistingRecommendations = new List<Recommendation>();
        
        if(productCTN!='' && productCTN!=null && campaignCategory==System.Label.B2C_Camapaign_Category)
        {
            listExistingRecommendations = [SELECT Id,Name from Recommendation 
                                           WHERE Campaign_Category__c =: campaignCategory 
                                           AND Country_Code__c =:countryCode 
                                           AND VoucherPercentage__c =: voucherPercent 
                                           AND Valid_From__c =: validFrom 
                                           AND Valid_Till__c =: validTill 
                                           AND Product_Category__c =: productCategory 
                                           AND Product_CTN__c =: productCTN limit 1];
        }
        else if((productCTN=='' || productCTN==null) && (productSubCategory!='' || productSubCategory!=null) && (campaignCategory==System.Label.B2C_Camapaign_Category))
        {
            listExistingRecommendations = [SELECT Id,Name from Recommendation 
                                           WHERE Campaign_Category__c =: campaignCategory
                                           AND Country_Code__c =:countryCode    
                                           AND VoucherPercentage__c =: voucherPercent 
                                           AND Valid_From__c =: validFrom 
                                           AND Valid_Till__c =: validTill 
                                           AND Product_Sub_Category__c  =: productSubCategory limit 1]; 
            
        }else if(productCTN!='' && productCTN!=null && campaignCategory!=System.Label.B2C_Camapaign_Category)
        {
            listExistingRecommendations = [SELECT Id,Name from Recommendation 
                                           WHERE Campaign_Category__c =: campaignCategory 
                                           AND Country_Code__c =:countryCode 
                                           AND VoucherPercentage__c =: voucherPercent 
                                           AND Product_Category__c =: productCategory 
                                           AND Product_CTN__c =: productCTN limit 1];
        }else if((productCTN=='' || productCTN==null) && (productSubCategory!='' || productSubCategory!=null) && (campaignCategory!=System.Label.B2C_Camapaign_Category))
        {
            listExistingRecommendations = [SELECT Id,Name from Recommendation 
                                           WHERE Campaign_Category__c =: campaignCategory
                                           AND Country_Code__c =:countryCode    
                                           AND VoucherPercentage__c =: voucherPercent 
                                           AND Product_Sub_Category__c  =: productSubCategory limit 1]; 
            
        }
        if(listExistingRecommendations != null && !listExistingRecommendations.isEmpty() && listExistingRecommendations.size() > 0)
        {
            system.debug('Recommendation-->'+listExistingRecommendations.size());
            string.format(Label.B2C_Campaign_Exists_Msg, new List<String>{listExistingRecommendations[0].Name});
            //don't insert any record and show an message on the screen, this campaign is already present with Name as //listExistingRecommendations[0].Name, Please refer the same.
            strMessage = string.format(System.Label.B2C_Campaign_Exists_Msg, new List<String>{listExistingRecommendations[0].Name});
             
        }else{
            try{
                    if(campaignCategory==System.Label.B2C_Camapaign_Category)
                    {
                    Recommendation recObj = new Recommendation();
                    recObj.Name = CampaignName;
                    recObj.Campaign_Category__c = campaignCategory;
                    recObj.Category__c = System.Label.B2C_Campaign;
                    recObj.Description = description;
                    recObj.Country_Code__c = countryCode;
                    recObj.VoucherPercentage__c = voucherPercent;
                    recObj.Valid_From__c = validFrom;
                    recObj.Valid_Till__c = validTill;
                    recObj.AcceptanceLabel = System.Label.B2C_Campaign_Accept;
                    recObj.ActionReference= System.Label.B2C_Apply_Voucher;
                    recObj.RejectionLabel= System.Label.B2C_Campaign_Reject;
                    recObj.Product_Category__c = productCategory;
                    recObj.Product_CTN__c = productCTN;
                    recObj.Product_Sub_Category__c = productSubCategory;
                    insert recObj;
                    strMessage = System.Label.B2C_Campaign_Success;
                    }else if(campaignCategory!=System.Label.B2C_Camapaign_Category)
                    {
                        Recommendation recObj = new Recommendation();
                        recObj.Name = CampaignName;
                        recObj.Campaign_Category__c = campaignCategory;
                        recObj.Category__c = System.Label.B2C_Campaign;
                        recObj.Description = description;
                        recObj.Country_Code__c = countryCode;
                        recObj.VoucherPercentage__c = voucherPercent;
                        recObj.Valid_From__c = validFrom;
                        recObj.Valid_Till__c = validTill;
                        recObj.AcceptanceLabel = System.Label.B2C_Campaign_Accept;
                        recObj.ActionReference= System.Label.B2C_Apply_Non_Percentage_Voucher;
                        recObj.RejectionLabel= System.Label.B2C_Campaign_Reject;
                        recObj.Product_Category__c = productCategory;
                        recObj.Product_CTN__c = productCTN;
                        recObj.Product_Sub_Category__c = productSubCategory;
                        insert recObj;
                        strMessage = System.Label.B2C_Campaign_Success;
                    }
                return strMessage;
            }catch(DMLException exc){
                //show exception message on the screen
                strMessage = exc.getMessage();
                //return strMessage;
            }
        }
        return strMessage;
    }
    
    //-- Method to fetch vouchers based on Slected Country
    // -- List return type with aggrigate query select count(Id), Subtype_of_voucher__c from Voucher__c where Country_Code__c='GB' AND Type_of_voucher__c='Percentage' AND Status__c='Not Shared' AND Start_Date__c <= Today AND End_Date__c >= Today group by Subtype_of_voucher__c 
    @AuraEnabled
    public static List<String> fetchVoucherCode(String selectedCountry, Date voucherFrom, Date voucherTill)
    {
        system.debug('-->1');
        List<String> voucherList = new List<String>();
        List<AggregateResult> result  =[select count(Id), Subtype_of_voucher__c from Voucher__c where (Country_Code__c=:selectedCountry AND Type_of_voucher__c='Percentage' AND Status__c='Not Shared' AND (Start_Date__c <=: voucherFrom AND End_Date__c >=: voucherTill )) GROUP BY Subtype_of_voucher__c];
        if(result!=null && (!result.isEmpty()))
        {
            for (AggregateResult ar : result )  
            {
                voucherList.add((String) ar.get('Subtype_of_voucher__c'));
            }
        }
        return voucherList;
    } 
    
    
    // -- Method to fetch Country List
    @AuraEnabled
    public static Map<String, String> fetchPicklistOptions(String objectName, String fieldName){
        Map<String, String> options = new Map<String, String>();
        // Get the describe for the object
        DescribeSObjectResult objResult = Schema.getGlobalDescribe()
                                    .get(objectName).getDescribe();
        // Get the field dynamically
        DescribeFieldResult fieldResult = objResult.fields.getMap()
                                          .get(fieldName).getDescribe();
        //get Account Industry Picklist Values
        List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
        if(pList!=null && (!pList.isEmpty()))
        {
            for (Schema.PicklistEntry p: pList) {
                //Put Picklist Value & Label in Map
                options.put(p.getValue(), p.getLabel());
            }
        }
        return options;
    }
    
    
    
    //-- Method to search CTN 
    // -- Generic fro CTN and Subcategory and fetch category/sub cate with two additional param in same method
    @AuraEnabled
    public static List<SObJectResult> getResults(String ObjectName, String fieldName, String value, String selectedCountry, String searchedFor) {
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        String Country =String.escapeSingleQuotes(selectedCountry);
        system.debug('@@Country  '+Country);
        if(searchedFor=='ProductCTN')
        {
            //system.debug('Select Id,Category__c,SubCategory__c,'+fieldName+' FROM '+ObjectName+' WHERE '+fieldName+' LIKE \'%' + string.escapeSingleQuotes(value)+ '%\' AND Product_Country__c =:string.escapeSingleQuotes(Country)');
            //system.debug('*** error query' + (Select Id,Category__c,SubCategory__c,'+fieldName+' FROM '+ObjectName+' WHERE '+fieldName+' LIKE \'%' + string.escapeSingleQuotes(value)+ '%\' AND Product_Country__c =:string.escapeSingleQuotes(Country)'));
//            for(sObject so : Database.Query('Select Id,Category__c,SubCategory__c,'+fieldName+' FROM '+ObjectName+' WHERE '+fieldName+' LIKE \'%' + value + '%\' AND Product_Country__c =:Country')) {
            for(sObject so : Database.Query('Select Id,Category__c,SubCategory__c,'+fieldName+' FROM '+ObjectName+' WHERE '+fieldName+' LIKE \'%' + string.escapeSingleQuotes(value)+ + '%\' AND Product_Country__c =:Country')) {
                String fieldvalue = (String)so.get(fieldName);
                String getCategoryValue = (String)so.get('Category__c');
                String geSubCategoryValue = (String)so.get('SubCategory__c');
                sObjectResultList.add(new SObjectResult(fieldvalue, so.Id, getCategoryValue, geSubCategoryValue));
            }
        }
        else if(searchedFor=='ProductSubCategory')
        {
            //for(sObject so : Database.Query('Select count(Id),count(Category__c),'+fieldName+' FROM '+ObjectName+' WHERE '+fieldName+' LIKE \'%' + value + '%\' AND Product_Country__c =:Country GROUP BY '+fieldName)) {
                for(sObject so : Database.Query('Select count(Id),count(Category__c),'+fieldName+' FROM '+ObjectName+' WHERE '+fieldName+' LIKE \'%' + string.escapeSingleQuotes(value) + '%\' AND Product_Country__c =:Country GROUP BY '+string.escapeSingleQuotes(fieldName))) {
                String fieldvalue = (String)so.get(fieldName);
                String getCategoryValue1 = '';
                String geSubCategoryValue1 = '';
                sObjectResultList.add(new SObjectResult(fieldvalue, so.Id,getCategoryValue1, geSubCategoryValue1));
            }
        }
        return sObjectResultList;
    }
    
    public class SObJectResult {
        @AuraEnabled
        public String recName;
        @AuraEnabled
        public Id recId;
        @AuraEnabled
        public String ctnCategory;
        @AuraEnabled
        public String ctnSubCategory;
        
        public SObJectResult(String recNameTemp, Id recIdTemp, String ctnCategoryTemp, String ctnSubCategoryTemp) {
            recName = recNameTemp;
            recId = recIdTemp;
            ctnCategory=ctnCategoryTemp;
            ctnSubCategory =ctnSubCategoryTemp;           
        }
    }
    
}