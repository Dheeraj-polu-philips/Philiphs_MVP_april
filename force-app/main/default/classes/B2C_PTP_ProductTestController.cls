/**
* @description : This class is used to query records 
* to display on a coomunity page where product Test records are displayed
**@Last Modified By : Anshuman Pratap Singh ((US3361046) ST Issues Implementation)
						Shanvi             (US4045098) ATHR Apex issues
*/
public without sharing class B2C_PTP_ProductTestController
{     
    
    /**
* @description : This method is responsible to get the Product Test Records based on the input parameters.
* @param       : Integer defaultRecords      : Default number of records to return
* @return      : Returns the list of Product Test Records.
*/
    public static OnLoadWrapper wrapper;
    
 
   public static PageReference getLoginOrRegisterURLVF() {         
        String strLocale; 
        system.debug('***user:'+UserInfo.getUserId());
        system.debug('***locale:'+strLocale);
        List<User> listUser = [SELECT Id,B2C_PTP_PageName__c,B2C_PTP_ProductTestId__c,languagelocalekey,LocaleSidKey,Locale__c FROM User WHERE Id =: UserInfo.getUserId()
                               AND IsActive = true AND B2C_PTP_PageName__c != null AND B2C_PTP_ProductTestId__c != null AND UserType = 'CspLitePortal' Limit 1];
       if(!listUser.isEmpty())
            strLocale =listUser[0].LocaleSidKey;
        
        List<User> listUser1 = [SELECT Id,B2C_PTP_PageName__c,B2C_PTP_ProductTestId__c,LocaleSidKey,languagelocalekey,Locale__c FROM User WHERE Id =: UserInfo.getUserId()
                                AND IsActive = true AND UserType = 'CspLitePortal' Limit 1];
       if(!listUser1.isEmpty()){
        if(listUser1[0].B2C_PTP_ProductTestId__c!= null)
        {
            Product_Test__c pro = [Select Locale__r.Loacle_ID__c from Product_Test__c where id =: listUser1[0].B2C_PTP_ProductTestId__c];
            strLocale = pro.Locale__r.Loacle_ID__c;
        }    
        else
         strLocale =listUser1[0].LocaleSidKey;
       }
        if (strLocale == null) {
            
            
            strLocale = 'en_US';
        }
        else if(strLocale == 'in_ID')
        {
            strLocale = 'id_ID';
        }
        
        List<Locale__c> listLocale = [SELECT Country_Code__c,
                                      Loacle_ID__c,
                                      PTP_Enabled__c, SFDC_Language_ID__c,PTP_Unique_Langauge_ID__c
                                      FROM Locale__c
                                      WHERE PTP_Enabled__c = true
                                      AND Loacle_ID__c = : strLocale Limit 1];
        
        String strURL;
        //get the base url
        B2C_PTP_Community_URL__c commurl = B2C_PTP_Community_URL__c.getInstance();
        String strBaseURL = commurl.B2C_PTP_Community_URL_Address__c + '?language=';
        
        if (strLocale == 'cy_GB' && listUser1[0].Locale__c  == 'en_AE')
        {
            strURL = strBaseURL + 'cy' + '&locale=' + 'en_AE';
        }
        //Change starts US630336
        else if (strLocale == 'xh_ZA' && listUser1[0].languagelocalekey  == 'en_US')
        {
            strURL = strBaseURL + 'xh' + '&locale=' + 'en_EG';
        }
        //Change ends US630336
        else if (strLocale == 'cy_GB' && listUser1[0].languagelocalekey  == 'cy')
        {
            strURL = strBaseURL + 'cy' + '&locale=' + 'en_SA';
        }
        else if(strLocale == 'ar_SA' && listUser1[0].languagelocalekey  == 'ar_SA')
        {
            strURL = strBaseURL + 'ar_SA' + '&locale=' + 'ar_RW';
        }
        else if(strLocale == 'in_ID' && listUser1[0].languagelocalekey  == 'in')
        {
            strURL = strBaseURL + 'in' + '&locale=' + 'id_ID';
        }
        else {
            
            if (listLocale.size() > 0) {
                if(listLocale[0].PTP_Unique_Langauge_ID__c != null)
                {
                    strURL = strBaseURL + listLocale[0].PTP_Unique_Langauge_ID__c+ '&locale=' + listLocale[0].Loacle_ID__c;
                }
                else
                {                
                    strURL = strBaseURL + listLocale[0].SFDC_Language_ID__c + '&locale=' + listLocale[0].Loacle_ID__c;
                }
            } else {
                strLocale = 'en_US';
                listLocale = [SELECT Country_Code__c,
                              Language__c, Loacle_ID__c, SFDC_Language_ID__c,
                              PTP_Enabled__c
                              FROM Locale__c
                              WHERE PTP_Enabled__c = true
                              AND Loacle_ID__c = : strLocale Limit 1];
                if (listLocale != null && listLocale.size() > 0)
                    strURL = strBaseURL + listLocale[0].SFDC_Language_ID__c + '&locale=' + listLocale[0].Loacle_ID__c;
            }
        }
        if(listUser  != null && !listUser.isEmpty()){
            strURL = strURL + '&page='+listUser[0].B2C_PTP_PageName__c+'&id='+listUser[0].B2C_PTP_ProductTestId__c  ;
        }
      //  clearPageRedirectionInfo();
        system.debug('***strURL'+strURL);
        PageReference pageRef = new PageReference(strURL);
        pageRef.setRedirect(true);
        
        return pageRef;
    }  
    
    
    @AuraEnabled
    public static B2C_PTP_LoginWrapper getUserWrapper(String WrapStr) {
        B2C_PTP_LoginWrapper lWrapObj;
        System.debug('WrapStr==='+WrapStr);
        B2C_PTP_AkamaiRegistrationHandler.B2C_PTP_LoginDataWrapper WrapObj=(B2C_PTP_AkamaiRegistrationHandler.B2C_PTP_LoginDataWrapper)JSON.deserialize(WrapStr, B2C_PTP_AkamaiRegistrationHandler.B2C_PTP_LoginDataWrapper.class);   
        System.Debug('&&&&&WrapObj '+WrapObj);
        if(WrapObj.isInsert)
        {
            System.Debug('&&&&& Insert '+WrapObj.accObj);
            WrapObj.accObj.Permission_Granted__c=WrapObj.accObj.Permission_Granted__c.replace('+',' ');
            insert WrapObj.accObj;
        }
        else
        {
            System.Debug('&&&&& Update '+WrapObj.accObj);
            WrapObj.accObj.Permission_Granted__c=WrapObj.accObj.Permission_Granted__c.replace('+',' ');
            update WrapObj.accObj;
        }
        
        lWrapObj= UnAuthdata(WrapObj.udata,WrapObj.strlocale);
        System.debug('lWrapObj---'+lWrapObj);
        
        return lWrapObj;
    }
    
    @AuraEnabled
    public static OnLoadWrapper getLoginOrRegisterURL(String locale) { 
        OnLoadWrapper wrap;  
        
        List<Locale__c> localeDetails=[SELECT Id, Name, PTP_Enabled__c,PTP_UDI_Reg_SSO__c,
                                       PTP_UDI_Login_SSO__c,PTP_Old_Login__c FROM Locale__c 
                                       where PTP_Enabled__c = true and Name =:locale LIMIT 1];
        System.debug('localeDetails='+localeDetails);
        if(localeDetails.size()>0){
            
            wrap= new OnLoadWrapper(localeDetails[0].PTP_UDI_Reg_SSO__c,localeDetails[0].PTP_UDI_Login_SSO__c,localeDetails[0].PTP_Old_Login__c);    
            
        }
        
        return  wrap; 
    }
  //Changes for US230542: changed parameter from email to uuid  
    @AuraEnabled
    public static List<ProductTestEnlistedWrapper> getProductTestsRecords(Integer defaultRecords, String strLocale, String userUUID) { 
        
        List<ProductTestEnlistedWrapper> listProductTestEnlistedWrapper = new List<ProductTestEnlistedWrapper>();
        try{   
            String strCountryCode;
            String strStatusDraft = 'Draft';
            String strStatusEnlistOpen = 'Enlistment Open';
            String strUserType = UserInfo.getUserType();
            if(strLocale != null){
                strCountryCode = strLocale.substringAfter('_');
            } 
            
            String strQuery = 'SELECT Id, Name,Product_Imge_URL__c,Locale__r.name,Disable_for_other_locale__c, Product__r.Name ,Product_Image__c,Test_Description__c FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c!= Null ';
            strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
            strQuery += ' AND Status__c = \''+strStatusEnlistOpen+'\'';
            strQuery +=' AND (Locale__r.name = \''+String.escapeSingleQuotes(strLocale)+'\'' +' or Disable_for_other_locale__c = false)';
            strQuery += ' ORDER BY Test_Start_Date__c desc,Id DESC ';
            if(defaultRecords != null && Integer.valueOf(defaultRecords) >0){
                strQuery += 'Limit '+Integer.valueOf(defaultRecords);
            }
            strQuery += ' OFFSET 1';
            List<Product_Test__c> productTestsList = new List<Product_Test__c> ();
            system.debug('query'+strQuery);
            List<Product_Test__c> ProductTestListData = Database.query(strQuery);
            for(Product_Test__c PT : ProductTestListData){
                if(PT.Disable_for_other_locale__c){
                    if(PT.Locale__r.name == strLocale){
                        productTestsList.add(PT);
                    }
                }
                else{
                    productTestsList.add(PT); 
                }
            }
            system.debug('***productTestsList'+productTestsList);
            listProductTestEnlistedWrapper = fetchEnlistmentForUser(productTestsList, userUUID);
            return listProductTestEnlistedWrapper;
        }catch(Exception exc){ String exceptionMessage = exc.getMessage(); 
                              //catch any exception which prevents save action            
                              return null;    
                             }
    }
    /**
* @description : This method is responsible to get all Product Test Records so that 
*                it could be used to display the latest record and size of list to control disabling of "Load More" button
* @return      : Returns the result/list of Product Test Records.
*/
    //Changes for US230542: changed parameter from email to uuid
    
    @AuraEnabled
    public static List<ProductTestEnlistedWrapper> getLatestProductTest(String strLocale, String userUUID) {
        
        List<ProductTestEnlistedWrapper> listProductTestEnlistedWrapper = new List<ProductTestEnlistedWrapper>();
        try{
            String strCountryCode;
            String strUserType = UserInfo.getUserType();
            if(strLocale != null){
                strCountryCode = strLocale.substringAfter('_');
            }
            
            List<Product_Test__c> allProductTestList = new   List<Product_Test__c> ();
            List<Product_Test__c> allProductTestListData = [SELECT Id, Name,
                                                            Product_Imge_URL__c,
                                                            Product_Image__c,Locale__r.name,Disable_for_other_locale__c,                                                         
                                                            Test_Description__c,Product_Detail_Page__c,Product__r.Name
                                                            FROM Product_Test__c 
                                                            WHERE Name != Null
                                                            AND Product_Imge_URL__c != Null 
                                                            AND Product_Country__c =:strCountryCode
                                                            AND Status__c = 'Enlistment Open'
                                                            ORDER BY Test_Start_Date__c DESC,Id DESC];
            
            for(Product_Test__c PT : allProductTestListData){
                if(PT.Disable_for_other_locale__c){
                    if(PT.Locale__r.name == strLocale){
                        allProductTestList.add(PT);
                    }
                }
                else{
                    allProductTestList.add(PT); 
                }
            }
            listProductTestEnlistedWrapper = fetchEnlistmentForUser(allProductTestList, userUUID);
            return listProductTestEnlistedWrapper;              
        }catch(Exception exc){String exceptionMessage = exc.getMessage(); 
                              //catch any exception which prevents save action             
                              return null;   
                             }
    }
    //Changes for US230541 end
    
    public class ProductTestEnlistedWrapper{
        @AuraEnabled
        public Product_Test__c productTestObj;
        
        @AuraEnabled
        public boolean isEnlisted;
        
        public ProductTestEnlistedWrapper(Product_Test__c productTestObj, boolean isEnlisted){
            this.productTestObj = productTestObj;
            this.isEnlisted = isEnlisted;
        }
        
    }
    //Changes for US230542: changed parameter from email to uuid
    public static List<ProductTestEnlistedWrapper> fetchEnlistmentForUser(List<Product_Test__c> productTestRecordList,String userUUID){
        system.debug('&&&userUUID:'+userUUID);
        System.debug('productTestRecordList=='+productTestRecordList);
        List<ProductTestEnlistedWrapper> listProductTestEnlistedWrapper = new List<ProductTestEnlistedWrapper>();
        if(productTestRecordList != null && !productTestRecordList.isEmpty()){
            List<Product_Test_Registration__c> enlistmentList = new List<Product_Test_Registration__c>();
            
            if(userUUID != null){
                enlistmentList = [SELECT Id,Person_Account__c,Product_Test__c 
                                  FROM Product_Test_Registration__c
                                  WHERE Product_Test__c IN:productTestRecordList
                                  AND Person_Account__r.UUID__c =:userUUID] ;
            }
            System.debug('enlistmentList=='+enlistmentList);
            set<Id> productTestIds = new set<Id>();
            if(enlistmentList != null && !enlistmentList.isEmpty()){                       
                for(Product_Test_Registration__c enlistObj : enlistmentList){
                    productTestIds.add(enlistObj.Product_Test__c);
                }
            }
            for(Product_Test__c productTestObj : productTestRecordList){
                if(productTestIds != null && productTestIds.contains(productTestObj.Id)){
                    listProductTestEnlistedWrapper.add(new ProductTestEnlistedWrapper(productTestObj,true));
                }else{
                    listProductTestEnlistedWrapper.add(new ProductTestEnlistedWrapper(productTestObj,false));
                }
            }
        }
        System.debug('listProductTestEnlistedWrapper=='+listProductTestEnlistedWrapper);
        return listProductTestEnlistedWrapper;
        
    }
    /**
* @description : This method is responsible to form the community url with locale and language.
* @param       : String strCountryCode      : Country Code
* @return      : Returns the Community URL with locale and language parameters.
*/
    
    @AuraEnabled
    public static String getLocaleWrapperInfo(String strCountryCode) {
        if(strCountryCode == null){
            strCountryCode = 'US';
        }
        System.debug('@@strCountryCode'+strCountryCode);
        List<Locale__c> listLocale = [SELECT Country_Code__c,
                                      Loacle_ID__c,
                                      PTP_Enabled__c,SFDC_Language_ID__c,PTP_Unique_Langauge_ID__c 
                                      FROM Locale__c 
                                      WHERE PTP_Enabled__c = true 
                                      AND Country_Code__c =: strCountryCode Limit 1];
        String strURL;
        System.debug('@@listLocale '+listLocale );       
        //get the base url
        B2C_PTP_Community_URL__c commurl =B2C_PTP_Community_URL__c.getInstance();
        String strBaseURL= commurl.B2C_PTP_Community_URL_Address__c+'?language=';
        
        
        if(listLocale != null){
            if(listLocale.size() > 0)
            {
                //Changes done to redirect user to below urls if locale is en_SA
                if(listLocale[0].PTP_Unique_Langauge_ID__c != null)
                {
                    strURL = strBaseURL+listLocale[0].PTP_Unique_Langauge_ID__c+'&locale='+listLocale[0].Loacle_ID__c;
                }
                else
                {
                    strURL = strBaseURL+listLocale[0].SFDC_Language_ID__c+'&locale='+listLocale[0].Loacle_ID__c;
                }
            }
            else{
                //Changes for US300930 : Redirect Middle east users to Saudi Arabian PTP URL
                //Changes for redirection to arabic content US47843 @ Rahul Sharma
                if(strCountryCode == 'QA' ||strCountryCode == 'KW' || strCountryCode == 'BH' ||strCountryCode == 'OM' ||strCountryCode == 'LB' ||strCountryCode == 'JO' ||strCountryCode == 'IQ'){
                    strURL = strBaseURL + 'ar_SA' + '&locale=' + 'ar_RW';    
                }else{
                    strCountryCode = 'US';
                    listLocale = [SELECT Country_Code__c,
                                  Language__c,Loacle_ID__c,SFDC_Language_ID__c,
                                  PTP_Enabled__c 
                                  FROM Locale__c 
                                  WHERE PTP_Enabled__c = true 
                                  AND Country_Code__c =: strCountryCode Limit 1];
                    if(listLocale != null && listLocale.size() > 0)
                        strURL = strBaseURL+listLocale[0].SFDC_Language_ID__c+'&locale='+listLocale[0].Loacle_ID__c;
                    system.debug('---strURL  in if - else'+strURL );
                }     
            }
        }
        system.debug('strURL**** '+strURL);
        return strURL;
    }
    
    /**
* @description : This method is responsible to form the community url with locale and language on refresh when the user is logged in.
* @param       : String strLocale      : Locale of Logged in User
* @return      : Returns the Community URL with locale and language parameters.
*/
    
    /* Changes made as per US210705 - Logged In User - Locale determined by profile
Creation of URL for logged in user which includes parameters as locale  and language*/
    // Changes made as per US292967 @Rahul Sharma to have correct SSO url for en_SA user
    @AuraEnabled
    public static String getUserCommunityURL(String strLocale) {
        system.debug('***user:'+UserInfo.getUserId());
        system.debug('***locale:'+strLocale);
        List<User> listUser = [SELECT Id,B2C_PTP_PageName__c,B2C_PTP_ProductTestId__c,languagelocalekey,Locale__c FROM User WHERE Id =: UserInfo.getUserId()
                               AND IsActive = true AND B2C_PTP_PageName__c != null AND B2C_PTP_ProductTestId__c != null AND (UserType = 'CspLitePortal' OR UserType = 'GUEST') Limit 1];
        
        List<User> listUser1 = [SELECT Id,B2C_PTP_PageName__c,B2C_PTP_ProductTestId__c,languagelocalekey,Locale__c FROM User WHERE Id =: UserInfo.getUserId()
                                AND IsActive = true AND (UserType = 'CspLitePortal' OR UserType = 'GUEST') Limit 1];
       
        if(!listUser1.isEmpty()) {
            if(listUser1[0].B2C_PTP_ProductTestId__c!= null)
            {
                Product_Test__c pro = [Select Locale__r.Loacle_ID__c from Product_Test__c where id =: listUser1[0].B2C_PTP_ProductTestId__c];
                strLocale = pro.Locale__r.Loacle_ID__c;
            } 
        }
        if (strLocale == null) 
        {
            strLocale = 'en_US';
        }
        else if(strLocale == 'in_ID')
        {
            strLocale = 'id_ID';
        }
        
        List<Locale__c> listLocale = [SELECT Country_Code__c,
                                      Loacle_ID__c,
                                      PTP_Enabled__c, SFDC_Language_ID__c,PTP_Unique_Langauge_ID__c
                                      FROM Locale__c
                                      WHERE PTP_Enabled__c = true
                                      AND Loacle_ID__c = : strLocale Limit 1];
        
        String strURL;
        //get the base url
        B2C_PTP_Community_URL__c commurl = B2C_PTP_Community_URL__c.getInstance();
        String strBaseURL = commurl.B2C_PTP_Community_URL_Address__c + '?language=';
        
        if (strLocale == 'cy_GB' && listUser1[0].Locale__c  == 'en_AE')
        {
            strURL = strBaseURL + 'cy' + '&locale=' + 'en_AE';
        }
        //Change starts US630336
        else if (strLocale == 'xh_ZA' && listUser1[0].languagelocalekey  == 'en_US')
        {
            strURL = strBaseURL + 'xh' + '&locale=' + 'en_EG';
        }
        //Change ends US630336
        else if (strLocale == 'cy_GB' && listUser1[0].languagelocalekey  == 'cy')
        {
            strURL = strBaseURL + 'cy' + '&locale=' + 'en_SA';
        }
        else if(strLocale == 'ar_SA' && listUser1[0].languagelocalekey  == 'ar_SA')
        {
            strURL = strBaseURL + 'ar_SA' + '&locale=' + 'ar_RW';
        }
        else if(strLocale == 'in_ID' && listUser1[0].languagelocalekey  == 'in')
        {
            strURL = strBaseURL + 'in' + '&locale=' + 'id_ID';
        }
        else {
            
            if (listLocale.size() > 0) {
                if(listLocale[0].PTP_Unique_Langauge_ID__c != null)
                {
                    strURL = strBaseURL + listLocale[0].PTP_Unique_Langauge_ID__c+ '&locale=' + listLocale[0].Loacle_ID__c;
                }
                else
                {                
                    strURL = strBaseURL + listLocale[0].SFDC_Language_ID__c + '&locale=' + listLocale[0].Loacle_ID__c;
                }
            } else {
                strLocale = 'en_US';
                listLocale = [SELECT Country_Code__c,
                              Language__c, Loacle_ID__c, SFDC_Language_ID__c,
                              PTP_Enabled__c
                              FROM Locale__c
                              WHERE PTP_Enabled__c = true
                              AND Loacle_ID__c = : strLocale Limit 1];
                if (listLocale != null && listLocale.size() > 0)
                    strURL = strBaseURL + listLocale[0].SFDC_Language_ID__c + '&locale=' + listLocale[0].Loacle_ID__c;
            }
        }
        if(listUser  != null && !listUser.isEmpty()){
            strURL = strURL + '&page='+listUser[0].B2C_PTP_PageName__c+'&id='+listUser[0].B2C_PTP_ProductTestId__c  ;
        }
        clearPageRedirectionInfo();
        system.debug('***strURL'+strURL);
        return strURL;
    }
    
    
    /**
* @description : This method is responsible to get the Product Test Records based on the input parameters and with closed status.
* @param       : Integer defaultRecords      : Default number of records to return
*                String strLocale : Display of records based on Locale.
* @return      : Returns the list of Product Test Records.
*/
    
    @AuraEnabled
    public static List<Product_Test__c> getProductTestsClosedRecords(Integer defaultRecords, String strLocale, String sortType, String searchText) {  
        try{
            String strCountryCode;
            String strStatus = 'Closed - Published';
            
            if(strLocale != null){
                strCountryCode = strLocale.substringAfter('_');
            }   
            if(searchText == null)
            {
                searchText=''; 
            }
            if(searchText != '')
            {        
                if(sortType == 'A to Z')
                {
                    String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
                    strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
                    strQuery += ' AND Name like  \'%'+String.escapeSingleQuotes(searchText)+'%\'';
                    strQuery += ' AND Status__c = \''+strStatus+'\'';
                    strQuery += ' ORDER BY Name asc ';
                    List<Product_Test__c> productTestsList = Database.query(strQuery);
                    return productTestsList ;
                }
                else if(sortType == 'Z to A')
                {
                    String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
                    strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
                    strQuery += ' AND Name like  \'%'+String.escapeSingleQuotes(searchText)+'%\'';
                    strQuery += ' AND Status__c = \''+strStatus+'\'';
                    strQuery += ' ORDER BY Name desc ';
                    List<Product_Test__c> productTestsList = Database.query(strQuery);
                    return productTestsList ;
                }
                else if(sortType == 'Latest')
                {
                    String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c,LastModifiedDate FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
                    strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
                    strQuery += ' AND Name like  \'%'+String.escapeSingleQuotes(searchText)+'%\'';
                    strQuery += ' AND Status__c = \''+strStatus+'\'';
                    strQuery += ' ORDER BY LastModifiedDate desc ';
                    List<Product_Test__c> productTestsList = Database.query(strQuery);
                    return productTestsList ;
                }
                else if(sortType == 'Oldest')
                {
                    String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c,LastModifiedDate FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
                    strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
                    strQuery += ' AND Name like  \'%'+String.escapeSingleQuotes(searchText)+'%\'';
                    strQuery += ' AND Status__c = \''+strStatus+'\'';
                    strQuery += ' ORDER BY LastModifiedDate asc ';
                    List<Product_Test__c> productTestsList = Database.query(strQuery);
                    return productTestsList ;
                }
                else
                {
                    String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
                    strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
                    strQuery += ' AND Name like  \'%'+String.escapeSingleQuotes(searchText)+'%\'';
                    strQuery += ' AND Status__c = \''+strStatus+'\'';
                    strQuery += ' ORDER BY Test_Start_Date__c desc ';
                    List<Product_Test__c> productTestsList = Database.query(strQuery);
                    return productTestsList ;
                }
                
            }
            else
            {     
                if(sortType == 'A to Z')
                {
                    String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
                    strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
                    strQuery += ' AND Status__c = \''+strStatus+'\'';
                    strQuery += ' ORDER BY Name asc ';
                    if(defaultRecords != null && Integer.valueOf(defaultRecords) >0){
                        strQuery += 'Limit '+Integer.valueOf(defaultRecords);
                    } 
                    List<Product_Test__c> productTestsList = Database.query(strQuery);
                    return productTestsList ;
                }
                else if(sortType == 'Z to A')
                {
                    String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
                    strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
                    strQuery += ' AND Status__c = \''+strStatus+'\'';
                    strQuery += ' ORDER BY Name desc ';
                    if(defaultRecords != null && Integer.valueOf(defaultRecords) >0){
                        strQuery += 'Limit '+Integer.valueOf(defaultRecords);
                    } 
                    List<Product_Test__c> productTestsList = Database.query(strQuery);
                    return productTestsList ;
                }
                if(sortType == 'Latest')
                {
                    String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c,LastModifiedDate FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
                    strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
                    strQuery += ' AND Status__c = \''+strStatus+'\'';
                    strQuery += ' ORDER BY LastModifiedDate desc ';
                    if(defaultRecords != null && Integer.valueOf(defaultRecords) >0){
                        strQuery += 'Limit '+Integer.valueOf(defaultRecords);
                    } 
                    List<Product_Test__c> productTestsList = Database.query(strQuery);
                    return productTestsList ;
                }
                else if(sortType == 'Oldest')
                {
                    String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c,LastModifiedDate FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
                    strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
                    strQuery += ' AND Status__c = \''+strStatus+'\'';
                    strQuery += ' ORDER BY LastModifiedDate asc ';
                    if(defaultRecords != null && Integer.valueOf(defaultRecords) >0){
                        strQuery += 'Limit '+Integer.valueOf(defaultRecords);
                    } 
                    List<Product_Test__c> productTestsList = Database.query(strQuery);
                    return productTestsList ;
                }
                else
                {    
                    String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
                    strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
                    strQuery += ' AND Status__c = \''+strStatus+'\'';
                    strQuery += ' ORDER BY Test_Start_Date__c desc ';
                    if(defaultRecords != null && Integer.valueOf(defaultRecords) >0){
                        strQuery += 'Limit '+Integer.valueOf(defaultRecords);
                    } 
                    List<Product_Test__c> productTestsList = Database.query(strQuery);
                    return productTestsList ;
                }
                
            }
        } 
        //catch any exception which prevents save action
        catch(Exception exc){String exceptionMessage = exc.getMessage();           
                            }
        return null;
    }
    
    /**
* @description : This method is responsible to get the Product Test Records based on the input parameters and with closed status.
* @param       : String strLocale     : Display of records based on Locale.
* @return      : Returns the list of Product Test Records.
*/
    @AuraEnabled
    public static List<Product_Test__c> getTotalTestsClosedRecords(String strLocale) { 
        try{
            String strCountryCode;
            String strStatus = 'Closed - Published';
            if(strLocale != null){
                strCountryCode = strLocale.substringAfter('_');
            }   
            String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null';
            strQuery += ' AND Product_Country__c = \''+String.escapeSingleQuotes(strCountryCode)+'\'';
            strQuery += ' AND Status__c = \''+strStatus+'\'';
            strQuery += ' ORDER BY Test_Start_Date__c desc ';
            List<Product_Test__c> productTestsList = Database.query(strQuery);
            return productTestsList ;
        } 
        //catch any exception which prevents save action
        catch(Exception exc){String exceptionMessage = exc.getMessage();                           
                            }
        return null;
    }
    
    /**
* @description : This method is responsible to get the Product Test Record
* @param       : Id productTestRecId
* @return      : Returns the list of Product Test Records.
*/
    @AuraEnabled
    public static Product_Test__c getSelectedPTRecord(String productTestRecId, Integer prdtIndex) { 
        try{
            List<User> UserAccID =   [Select contact.AccountId from user where id =: Userinfo.getUserid() Limit 1 ];
            String userObj;
            if(UserAccID != null && !UserAccID.isEmpty()){
                userObj = UserAccID[0].contact.AccountId;
            }
            
            Product_Test__c selectedProductTest;
            List<Product_Test__c> listProductTest = new List<Product_Test__c>();
            listProductTest = [SELECT Id, Name, Test_Description__c,Status__c,
                               Product_Name__c, Product_Description__c,RecordType.name, 
                               Product_Imge_URL__c,Product_Image__c,
                               Tester_Profile_Specification__c,Product_Detail_Page__c,
                               Test_Process__c,Test_Summary__c,Product__r.Name,Product__r.ProductCode,Campaign_ID__c,
                               Answering_Options1__c,Answering_Options2__c,
                               Answering_Options3__c,Answering_Options4__c,
                               Answering_Options5__c,Answering_Options6__c,Enlistment_Question_1__c,
                               Enlistment_Question_2__c,Enlistment_Question_3__c,
                               Enlistment_Question_4__c,Enlistment_Question_5__c,Enlistment_Question_6__c,
                               Enlistment_Question_7__c,Type_of_Question7__c,Answering_Options7__c,
                               Enlistment_Question_8__c,Type_of_Question8__c,Answering_Options8__c,
                               Enlistment_Question_9__c,Type_of_Question9__c,Answering_Options9__c,
                               Enlistment_Question_10__c,Type_of_Question10__c,Answering_Options10__c,Product_TermsConditions_URL__c,
                               Unknwon_PDLM_Product_CTN__c,Unknwon_PDLM_Product_CTN_1__c,Unknwon_PDLM_Product_CTN_2__c,Unknwon_PDLM_Product_CTN_3__c,Unknwon_PDLM_Product_CTN_4__c,Product2__r.Name,Product3__r.Name,Product4__r.Name,Product5__r.Name,
                               Product_Description_1__c,Product_Description_2__c,Product_Description_3__c,Product_Description_4__c,Product_Detail_Page_1__c,Product_Detail_Page_2__c,
                               Product_Detail_Page_3__c,Product_Detail_Page_4__c,Product_Name_1__c,Product_Name_2__c,Product_Name_3__c,Product_Name_4__c,
                               Type_of_Question1__c,Type_of_Question2__c,Type_of_Question3__c,Type_of_Question4__c,Type_of_Question5__c,Type_of_Question6__c,
                               Instruction__c,Number_of_Reviews_Completed__c,Locale__r.Name,Terms_of_participation__c,
                               (SELECT Product_Image_URL_Assigned__c FROM Product_Test_Registrations__r where Person_Account__c = :userObj)
                               FROM Product_Test__c
                               WHERE Id =:productTestRecId OR Product_Test_Number__c =:productTestRecId
                               LIMIT 1];
            
            if(listProductTest != null && listProductTest.size() == 1){
                selectedProductTest = listProductTest[0];
                
            }
            
            return selectedProductTest;
        }
        //catch any exception which prevents save action
        catch(Exception exc){ String exceptionMessage = exc.getMessage();                         
                            }
        return null;
    }
    
    /**
* @description : This is the WrapperClass for the Review Platform and its links

**/
    public class ReviewLinkWrapper{
        @AuraEnabled
        public String PlatformName;
        
        @AuraEnabled
        public String PlatformURL;
        
        @AuraEnabled
        public Integer Linknumber;
        
        @AuraEnabled
        public List<ReviewLinkWrapper> ReviewLinkWrapperList;
        
        @AuraEnabled
        public Boolean Disablebutton;
        
         @AuraEnabled
        public String RedirectionPlatformURL;
        
        
        public ReviewLinkWrapper(String PlatformName,String PlatformURL,Integer Linknumber,Boolean Disablebutton){
            this.PlatformName= PlatformName;
            this.PlatformURL= PlatformURL;
            this.Linknumber=linknumber;
            this.Disablebutton=Disablebutton;
        }
       
    }
    /**
* @description : This is the Method which generates and returns the WrapperList for Review Platform Name and Link.

**/
    @AuraEnabled
    public static List<ReviewLinkWrapper> getReviewLinks(Id ProductTestId, string mode){
        
        String ProductAssign;
        map<id,String> mapofPTRIdandProductAssign = new map<id,String>();
        
        List<ReviewLinkWrapper> lstReviewLink = new List<ReviewLinkWrapper>();
        List<Product_Test__c> listProductTest = [SELECT Id, Name, Platform_Name_1__c,Platform_Name_2__c,Platform_Name_3__c,Platform_Name_4__c,Platform_Name_5__c,
                                                 Platform_Name_6__c,Platform_Name_7__c,Platform_Name_8__c,Platform_Name_9__c,Platform_Name_10__c,
                                                 Product_Review_links_for_retailers__c,Retailer_Review_Link_2__c,Retailer_Review_Link_3__c,
                                                 Retailer_Review_Link_4__c,Retailer_Review_Link_5__c,Retailer_Review_Link_6__c,Retailer_Review_Link_7__c,
                                                 Retailer_Review_Link_8__c,Retailer_Review_Link_9__c,Retailer_Review_Link_10__c,
                                                 Retailer_Review_Link_2_1__c,Retailer_Review_Link_2_2__c,Retailer_Review_Link_2_3__c,Retailer_Review_Link_2_4__c,
                                                 Retailer_Review_Link_3_1__c,Retailer_Review_Link_3_2__c,Retailer_Review_Link_3_3__c,Retailer_Review_Link_3_4__c,
                                                 Retailer_Review_Link_4_1__c,Retailer_Review_Link_4_2__c,Retailer_Review_Link_4_3__c,Retailer_Review_Link_4_4__c,
                                                 Retailer_Review_Link_5_1__c,Retailer_Review_Link_5_2__c,Retailer_Review_Link_5_3__c,Retailer_Review_Link_5_4__c,
                                                 Retailer_Review_Link_6_1__c,Retailer_Review_Link_6_2__c,Retailer_Review_Link_6_3__c,Retailer_Review_Link_6_4__c,
                                                 Retailer_Review_Link_7_1__c,Retailer_Review_Link_7_2__c,Retailer_Review_Link_7_3__c,Retailer_Review_Link_7_4__c,
                                                 Retailer_Review_Link_8_1__c,Retailer_Review_Link_8_2__c,Retailer_Review_Link_8_3__c,Retailer_Review_Link_8_4__c,
                                                 Retailer_Review_Link_9_1__c,Retailer_Review_Link_9_2__c,Retailer_Review_Link_9_3__c,Retailer_Review_Link_9_4__c,
                                                 Retailer_Review_Link_10_1__c,Retailer_Review_Link_10_2__c,Retailer_Review_Link_10_3__c,Retailer_Review_Link_10_4__c,
                                                 Product__c,Product2__r.name,Product3__r.name,Product4__r.name,Product5__r.name,
                                                 Unknwon_PDLM_Product_CTN__c, Unknwon_PDLM_Product_CTN_1__c,Unknwon_PDLM_Product_CTN_2__c,
                                                 Unknwon_PDLM_Product_CTN_3__c,Unknwon_PDLM_Product_CTN_4__c 
                                                 FROM Product_Test__c
                                                 WHERE Id =:ProductTestId];
        system.debug('####'+ProductTestId);  
        system.debug('####'+mode);  
        Id personAccountId;
        Map<Id,Product_Test_Registration__c> MapofPTR = new Map<Id,Product_Test_Registration__c>();
        
        if(mode != 'Preview'){
            List<User> listUser = [SELECT Email,FirstName,LastName,Name,ContactId FROM User WHERE UserType = 'CspLitePortal' AND Id=: UserInfo.getUserId() Limit 1];
            
            if(listUser != null && !listUser.isEmpty())
            {
                List<Account> listAccount = [SELECT PTP_Blacklisted__c,Id FROM Account WHERE PersonContactId =: listUser[0].ContactId ];
                if(listAccount != null && !listAccount.isEmpty()){
                    personAccountId = listAccount[0].Id;
                }
            }
            
            List<Product_Test_Registration__c> LstProdReg = [Select Id,Temporary_Philips_Review_Submitted__c,Review_2_Submitted__c,
                                                             Product_Assigned__c,Product_Test__c,Review_1__c, Philips_Review_Submitted__c,
                                                             Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,
                                                             Review_8__c,Review_9__c,Review_10__c,BV_Review_Link_Assigned__c,
                                                             Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,
                                                             Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c
                                                             from Product_Test_Registration__c 
                                                             where Product_Test__c=:ProductTestId and Person_Account__c =: personAccountId];
            for(Product_Test_Registration__c regalias : LstProdReg)
            {
                MapofPTR.put(regalias.Product_Test__c ,regalias);
                if(!mapofPTRIdandProductAssign.containsKey(regalias.id)){
                    mapofPTRIdandProductAssign.put(regalias.id,regalias.Product_Assigned__c);
                }
                system.debug('mapofPTRIdandProductAssign--inside'+mapofPTRIdandProductAssign);
            } 
             system.debug('mapofPTRIdandProductAssign--outside'+mapofPTRIdandProductAssign);
        }
        
        for(Product_Test__c alias : listProductTest )
        {
            
            Product_Test_Registration__c regalias = new Product_Test_Registration__c();
            regalias = MapofPTR.get(alias.Id);
            system.debug('regalias---'+regalias);
            system.debug('alias---'+alias);
            if (alias.Platform_Name_1__c != Null && alias.Product_Review_links_for_retailers__c != Null) {
                if (regalias != Null || mode == 'Preview' ) {
                    if(mode == 'Preview'){
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_1__c, alias.Product_Review_links_for_retailers__c , 1, True));
                    }
                    //US625379
                    else if (regalias.Philips_Review_Submitted__c== true) {
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_1__c, alias.Product_Review_links_for_retailers__c , 1, True));
                    } 
                    else if (regalias.Review_1__c == Null && regalias.BV_Review_Link_Assigned__c != null) {
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_1__c, regalias.BV_Review_Link_Assigned__c , 1, false));
                    } 
                    else if (regalias.Review_1__c == Null && regalias.BV_Review_Link_Assigned__c == null) {
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_1__c, alias.Product_Review_links_for_retailers__c , 1, false));
                    }
                    else if (regalias.Temporary_Philips_Review_Submitted__c== true) {
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_1__c, alias.Product_Review_links_for_retailers__c , 1, false));
                    } 
                    else {
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_1__c, alias.Product_Review_links_for_retailers__c , 1, True));
                    }
                }
                
            }
            
            if(alias.Platform_Name_2__c!=Null && alias.Retailer_Review_Link_2__c!=Null)
            {
                if(regalias!= Null || mode == 'Preview')
                {
                    if(mode == 'Preview'&& alias.Retailer_Review_Link_2__c!=Null){
                        System.debug(' recently added condition 1');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_2__c,alias.Retailer_Review_Link_2__c,2,True));
                    }
                    else if(regalias!= Null && regalias.Review_2__c == Null && (regalias.Product_Assigned__c == alias.Product2__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_1__c) && alias.Retailer_Review_Link_2_1__c != null){
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_2__c, alias.Retailer_Review_Link_2_1__c , 2, false));
                    }else if(regalias!= Null && regalias.Review_2__c == Null && (regalias.Product_Assigned__c == alias.Product3__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_2__c) && alias.Retailer_Review_Link_2_2__c != null){
                       
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_2__c, alias.Retailer_Review_Link_2_2__c , 2, false));  
                    }else if(regalias!= Null && regalias.Review_2__c == Null && (regalias.Product_Assigned__c == alias.Product4__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_3__c) && alias.Retailer_Review_Link_2_3__c != null){
                       
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_2__c, alias.Retailer_Review_Link_2_3__c , 2, false));  
                    }else if(regalias!= Null && regalias.Review_2__c == Null && (regalias.Product_Assigned__c == alias.Product5__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_4__c) && alias.Retailer_Review_Link_2_4__c != null){
                       
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_2__c, alias.Retailer_Review_Link_2_4__c , 2, false)); 
                    }else if(regalias!= Null && regalias.Review_2_Submitted__c == true){
                       
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_2__c,alias.Retailer_Review_Link_2__c,2,true));
                    }else{
                       
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_2__c,alias.Retailer_Review_Link_2__c,2,False));
                    }
                    
                }
                
            }
            
            if(alias.Platform_Name_3__c!=Null && alias.Retailer_Review_Link_3__c!=Null) //&& alias.Retailer_Review_Link_3_1__c != Null
            {
                
                if(regalias!= Null || mode == 'Preview')
                {
                    if(mode == 'Preview'&& alias.Retailer_Review_Link_3__c!=Null){
                       // System.debug(' recently added condition 1');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_3__c,alias.Retailer_Review_Link_3__c,3,True));
                    }
                    else if(regalias!= Null && regalias.Review_3__c == Null && (regalias.Product_Assigned__c == alias.Product2__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_1__c) && alias.Retailer_Review_Link_3_1__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_3__c, alias.Retailer_Review_Link_3_1__c , 3, false));
                    }else if(regalias!= Null && regalias.Review_3__c == Null && (regalias.Product_Assigned__c == alias.Product3__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_2__c) && alias.Retailer_Review_Link_3_2__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_3__c, alias.Retailer_Review_Link_3_2__c , 3, false));  
                    }else if(regalias!= Null && regalias.Review_3__c == Null && (regalias.Product_Assigned__c == alias.Product4__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_3__c) && alias.Retailer_Review_Link_3_3__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_3__c, alias.Retailer_Review_Link_3_3__c , 3, false));  
                    }else if(regalias!= Null && regalias.Review_3__c == Null && (regalias.Product_Assigned__c == alias.Product5__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_4__c) && alias.Retailer_Review_Link_3_4__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_3__c, alias.Retailer_Review_Link_3_4__c , 3, false)); 
                    }else if(regalias!= Null && regalias.Review_3_Submitted__c == true){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_3__c,alias.Retailer_Review_Link_3__c,3,true));
                    }else{
                        System.debug(' recently added condition else ');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_3__c,alias.Retailer_Review_Link_3__c,3,False));
                    }
                    
                }
            }
            if(alias.Platform_Name_4__c!=Null && alias.Retailer_Review_Link_4__c!=Null)
            {
               
                if(regalias!= Null || mode == 'Preview')
                {
                    if(mode == 'Preview'&& alias.Retailer_Review_Link_4__c!=Null){
                        // System.debug(' recently added condition 1');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_4__c,alias.Retailer_Review_Link_4__c,4,True));
                    }
                    else if(regalias!= Null && regalias.Review_4__c == Null && (regalias.Product_Assigned__c == alias.Product2__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_1__c) && alias.Retailer_Review_Link_4_1__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_4__c, alias.Retailer_Review_Link_4_1__c , 4, false));
                    }else if(regalias!= Null && regalias.Review_4__c == Null && (regalias.Product_Assigned__c == alias.Product3__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_2__c) && alias.Retailer_Review_Link_4_2__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_4__c, alias.Retailer_Review_Link_4_2__c , 4, false));  
                    }else if(regalias!= Null && regalias.Review_4__c == Null && (regalias.Product_Assigned__c == alias.Product4__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_3__c) && alias.Retailer_Review_Link_4_3__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_4__c, alias.Retailer_Review_Link_4_3__c , 4, false));  
                    }else if(regalias!= Null && regalias.Review_4__c == Null && (regalias.Product_Assigned__c == alias.Product5__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_4__c) && alias.Retailer_Review_Link_4_4__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_4__c, alias.Retailer_Review_Link_4_4__c , 4, false)); 
                    }else if(regalias!= Null && regalias.Review_4_Submitted__c == true){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_4__c,alias.Retailer_Review_Link_4__c,4,true));
                    }else{
                        System.debug(' recently added condition else ');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_4__c,alias.Retailer_Review_Link_4__c,4,False));
                    }
                    
                }
            }
            system.debug('5----'+alias.Retailer_Review_Link_5__c);
            if(alias.Platform_Name_5__c!=Null && alias.Retailer_Review_Link_5__c!=Null)
            {
                system.debug('5----inside'+regalias);
            
                 if(regalias!= Null || mode == 'Preview')
                {
                    if(mode == 'Preview'&& alias.Retailer_Review_Link_5__c!=Null){
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_5__c,alias.Retailer_Review_Link_5__c,5,True));
                    }
                    else if(regalias!= Null && regalias.Review_5__c == Null && (regalias.Product_Assigned__c == alias.Product2__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_1__c) && alias.Retailer_Review_Link_5_1__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_5__c, alias.Retailer_Review_Link_5_1__c , 5, false));
                    }else if(regalias!= Null && regalias.Review_5__c == Null && (regalias.Product_Assigned__c == alias.Product3__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_2__c) && alias.Retailer_Review_Link_5_2__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_5__c, alias.Retailer_Review_Link_5_2__c , 5, false));  
                    }else if(regalias!= Null && regalias.Review_5__c == Null && (regalias.Product_Assigned__c == alias.Product4__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_3__c) && alias.Retailer_Review_Link_5_3__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_5__c, alias.Retailer_Review_Link_5_3__c , 5, false));  
                    }else if(regalias!= Null && regalias.Review_5__c == Null && (regalias.Product_Assigned__c == alias.Product5__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_4__c) && alias.Retailer_Review_Link_5_4__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_5__c, alias.Retailer_Review_Link_5_4__c , 5, false)); 
                    }else if(regalias!= Null && regalias.Review_5_Submitted__c == true){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_5__c,alias.Retailer_Review_Link_5__c,5,true));
                    }else{
                        System.debug(' recently added condition else ');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_5__c,alias.Retailer_Review_Link_5__c,5,False));
                    }
                    
                }
            }
            system.debug('6----'+alias.Retailer_Review_Link_6__c);
            if(alias.Platform_Name_6__c!=Null && alias.Retailer_Review_Link_6__c!=Null)
            {
                system.debug('6----inside'+regalias);
               if(regalias!= Null || mode == 'Preview')
                {
                    if(mode == 'Preview'&& alias.Retailer_Review_Link_6__c!=Null){
                        // System.debug(' recently added condition 1');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_6__c,alias.Retailer_Review_Link_6__c,6,True));
                    }
                    else if(regalias!= Null && regalias.Review_6__c == Null && (regalias.Product_Assigned__c == alias.Product2__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_1__c) && alias.Retailer_Review_Link_6_1__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_6__c, alias.Retailer_Review_Link_6_1__c , 6, false));
                    }else if(regalias!= Null && regalias.Review_6__c == Null && (regalias.Product_Assigned__c == alias.Product3__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_2__c) && alias.Retailer_Review_Link_6_2__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_6__c, alias.Retailer_Review_Link_6_2__c , 6, false));  
                    }else if(regalias!= Null && regalias.Review_6__c == Null && (regalias.Product_Assigned__c == alias.Product4__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_3__c) && alias.Retailer_Review_Link_6_3__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_6__c, alias.Retailer_Review_Link_6_3__c , 6, false));  
                    }else if(regalias!= Null && regalias.Review_6__c == Null && (regalias.Product_Assigned__c == alias.Product5__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_4__c) && alias.Retailer_Review_Link_6_4__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_6__c, alias.Retailer_Review_Link_6_4__c , 6, false)); 
                    }else if(regalias!= Null && regalias.Review_6_Submitted__c == true){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_6__c,alias.Retailer_Review_Link_6__c,6,true));
                    }
                    else{
                        System.debug(' recently added condition else ');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_6__c,alias.Retailer_Review_Link_6__c,6,false));
                    }
                    
                }
            }
            system.debug('7----'+alias.Retailer_Review_Link_7__c);
            if(alias.Platform_Name_7__c!=Null && alias.Retailer_Review_Link_7__c!=Null)
            {
                system.debug('7----inside'+regalias); 
              if(regalias!= Null || mode == 'Preview')
                {
                    if(mode == 'Preview'&& alias.Retailer_Review_Link_7__c!=Null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_7__c,alias.Retailer_Review_Link_7__c,7,True));
                    }
                    else if(regalias!= Null && regalias.Review_7__c == Null && (regalias.Product_Assigned__c == alias.Product2__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_1__c) && alias.Retailer_Review_Link_7_1__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_7__c, alias.Retailer_Review_Link_7_1__c , 7, false));
                    }else if(regalias!= Null && regalias.Review_7__c == Null && (regalias.Product_Assigned__c == alias.Product3__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_2__c) && alias.Retailer_Review_Link_7_2__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_7__c, alias.Retailer_Review_Link_7_2__c , 7, false));  
                    }else if(regalias!= Null && regalias.Review_7__c == Null && (regalias.Product_Assigned__c == alias.Product4__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_3__c) && alias.Retailer_Review_Link_7_3__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_7__c, alias.Retailer_Review_Link_7_3__c , 7, false));  
                    }else if(regalias!= Null && regalias.Review_7__c == Null && (regalias.Product_Assigned__c == alias.Product5__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_4__c) && alias.Retailer_Review_Link_7_4__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_7__c, alias.Retailer_Review_Link_7_4__c , 7, false)); 
                    }else if(regalias!= Null && regalias.Review_7_Submitted__c == true){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_7__c,alias.Retailer_Review_Link_7__c,7,true));
                    }else{
                        System.debug(' recently added condition else ');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_7__c,alias.Retailer_Review_Link_7__c,7,false));
                    }
                    
                }
            }
            if(alias.Platform_Name_8__c!=Null && alias.Retailer_Review_Link_8__c!=Null)
            {
                if(regalias!= Null || mode == 'Preview')
                {
                    if(mode == 'Preview'&& alias.Retailer_Review_Link_8__c!=Null){
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_8__c,alias.Retailer_Review_Link_8__c,8,True));
                    }
                    else if(regalias!= Null && regalias.Review_8__c == Null && (regalias.Product_Assigned__c == alias.Product2__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_1__c) && alias.Retailer_Review_Link_8_1__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_8__c, alias.Retailer_Review_Link_8_1__c , 8, false));
                    }else if(regalias!= Null && regalias.Review_8__c == Null && (regalias.Product_Assigned__c == alias.Product3__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_2__c) && alias.Retailer_Review_Link_8_2__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_8__c, alias.Retailer_Review_Link_8_2__c , 8, false));  
                    }else if(regalias!= Null && regalias.Review_8__c == Null && (regalias.Product_Assigned__c == alias.Product4__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_3__c) && alias.Retailer_Review_Link_8_3__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_8__c, alias.Retailer_Review_Link_8_3__c , 8, false));  
                    }else if(regalias!= Null && regalias.Review_8__c == Null && (regalias.Product_Assigned__c == alias.Product5__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_4__c) && alias.Retailer_Review_Link_8_4__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_8__c, alias.Retailer_Review_Link_8_4__c , 8, false)); 
                    }else if(regalias!= Null && regalias.Review_8_Submitted__c == true){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_8__c,alias.Retailer_Review_Link_8__c,8,true));
                    }else{
                        System.debug(' recently added condition else ');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_8__c,alias.Retailer_Review_Link_8__c,8,false));
                    }
                    
                }
            }
            if(alias.Platform_Name_9__c!=Null && alias.Retailer_Review_Link_9__c!=Null)
            {
                if(regalias!= Null || mode == 'Preview')
                {
                    if(mode == 'Preview'&& alias.Retailer_Review_Link_9__c!=Null){
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_9__c,alias.Retailer_Review_Link_9__c,9,True));
                    }
                    else if(regalias!= Null && regalias.Review_9__c == Null && (regalias.Product_Assigned__c == alias.Product2__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_1__c) && alias.Retailer_Review_Link_9_1__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_9__c, alias.Retailer_Review_Link_9_1__c , 9, false));
                    }else if(regalias!= Null && regalias.Review_9__c == Null && (regalias.Product_Assigned__c == alias.Product3__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_2__c) && alias.Retailer_Review_Link_9_2__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_9__c, alias.Retailer_Review_Link_9_2__c , 9, false));  
                    }else if(regalias!= Null && regalias.Review_9__c == Null && (regalias.Product_Assigned__c == alias.Product4__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_3__c) && alias.Retailer_Review_Link_9_3__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_9__c, alias.Retailer_Review_Link_9_3__c , 9, false));  
                    }else if(regalias!= Null && regalias.Review_9__c == Null && (regalias.Product_Assigned__c == alias.Product5__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_4__c) && alias.Retailer_Review_Link_9_4__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_9__c, alias.Retailer_Review_Link_9_4__c , 9, false)); 
                    }else if(regalias!= Null && regalias.Review_9_Submitted__c == true){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_9__c,alias.Retailer_Review_Link_9__c,9,true));
                    }else{
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_9__c,alias.Retailer_Review_Link_9__c,9,false));
                    }
                    
                }
            }
            if(alias.Platform_Name_10__c!=Null && alias.Retailer_Review_Link_10__c!=Null)
            {
                 if(regalias!= Null || mode == 'Preview')
                {
                    if(mode == 'Preview'&& alias.Retailer_Review_Link_10__c!=Null){
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_10__c,alias.Retailer_Review_Link_10__c,10,True));
                    }
                    else if(regalias!= Null && regalias.Review_10__c == Null && (regalias.Product_Assigned__c == alias.Product2__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_1__c) && alias.Retailer_Review_Link_10_1__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_10__c, alias.Retailer_Review_Link_10_1__c , 10, false));
                    }else if(regalias!= Null && regalias.Review_10__c == Null && (regalias.Product_Assigned__c == alias.Product3__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_2__c) && alias.Retailer_Review_Link_10_2__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_10__c, alias.Retailer_Review_Link_10_2__c , 10, false));  
                    }else if(regalias!= Null && regalias.Review_10__c == Null && (regalias.Product_Assigned__c == alias.Product4__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_3__c) && alias.Retailer_Review_Link_10_3__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_10__c, alias.Retailer_Review_Link_10_3__c , 10, false));  
                    }else if(regalias!= Null && regalias.Review_10__c == Null && (regalias.Product_Assigned__c == alias.Product5__r.name || regalias.Product_Assigned__c == alias.Unknwon_PDLM_Product_CTN_4__c) && alias.Retailer_Review_Link_10_4__c != null){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_10__c, alias.Retailer_Review_Link_10_4__c , 10, false)); 
                    }else if(regalias!= Null && regalias.Review_10_Submitted__c == true){
                        
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_10__c,alias.Retailer_Review_Link_10__c,10,true));
                    }else{
                        System.debug(' recently added condition else ');
                        lstReviewLink.add(new ReviewLinkWrapper(alias.Platform_Name_10__c,alias.Retailer_Review_Link_10__c,10,false));
                    }
                    
                }
            }
            
        }  
        
        system.debug(lstReviewLink);
        return lstReviewLink;
        
    }
    /**
* @description : This method is responsible to get all Locale Records so that 
*                it could be used to display Country Selector page
* @return      : Returns the result/list of Locale Records.

**/
    @AuraEnabled
    public static List<Locale__c> getLocaleRecords(){
        try{
            List<Locale__c>  localeRecordList=[SELECT Translated_Country__c,Translated_Language__c,SFDC_Language_ID__c ,Language_Name__c,Language__c,Loacle_ID__c,
                                               Region__c,Column__c,PTP_Unique_Langauge_ID__c
                                               FROM Locale__c WHERE Translated_Country__c!=NULL
                                               AND Language_Name__c!=NULL
                                               AND Translated_Language__c !=NULL
                                               AND Region__c!=NULL
                                               AND PTP_Enabled__c=true
                                               ORDER BY Translated_Country__c,PTP_Region_Order__c
                                              ];
            
            return localeRecordList;
        }
        //catch any exception which prevents save action
        catch(Exception exc){String exceptionMessage = exc.getMessage(); }
        return null;
    }
    
    /**
* @description : This method is responsible to get all Locale Records so that 
*                it could be used to display General Terms and social icons
* @Author      : Prasun Dixit
*/
    @AuraEnabled
    public static Locale__c getLocaleGen(String LocID){
        try{
            String LOID = LocID;
            
            Locale__c locRecord = new Locale__c();
            if(LOID!=null){
                /* Query change as per US210648 */
                //Adding Test_Visible_On_Portal__c field in the query
                locRecord=[SELECT About_Philips_Link__c,Contact_Link__c,Cookie_policy_Link__c,
                           Investor_Relations_Link__c,Terms_of_use_Link__c,Facebook_caption__c,Twitter_caption__c,Linkedin_Link__c,Facebook_Link__c,Pinterest_Link__c,Twitter_Link__c,Youtube_Link__c,Instagram_Link__c,Google_Link__c,Cookie_Enabled__c,Privacy_Notice_Link__c,Test_Visible_On_Portal__c FROM Locale__c WHERE Loacle_ID__c=:LOID LIMIT 1];
                
            }
            return locRecord;
        } 
        //catch any exception which prevents save action
        catch(Exception exc){String exceptionMessage = exc.getMessage();}      
        return null;
    }
    
    // US225511 code changes started
    /**
* @description : This method is responsible to get information of logged in user
* @return      : Logged in UserInfo. 
*/
    @AuraEnabled
    public static User getLoggedinUser(){
        List<User> listUser = [SELECT Email,FederationIdentifier,FirstName,LastName,Name,LocaleSidKey,Locale__c,Profile.Name,ProfileId,UserType FROM User WHERE
                               Id=: UserInfo.getUserId() Limit 1];
        User userObj;
        if(listUser != null && !listUser.isEmpty()){
            userObj = listUser[0];
        }
        System.debug('userObj:::::::::'+userObj);
        return userObj;
    }
    
    // US215609 code changes started
    
    
    /**
* @description : This method is responsible to get the Product Test Records of user for whom they have enlisted based on the logged in User.
*               It fetches Product test registration records with status Approved/Review/  Product Test and Product Sent based on User's Account and searches there corresponding product Test Records.
* @param       : Integer defaultRecords      : Default number of records to return
* @return      : Returns the list of Product Test Records.
*/
    
    @AuraEnabled
    public static List<Product_Test__c> getMyProductTestsApprovedRecords(Integer defaultRecords) {  
        try{
            List<User> UserAccID =   [Select contact.AccountId from user where id =: Userinfo.getUserid() Limit 1 ];
            List<Product_Test_Registration__c> ptrs = new List<Product_Test_Registration__c>();
            String userObj;
            if(UserAccID != null && !UserAccID.isEmpty()){
                userObj = UserAccID[0].contact.AccountId;
            }
            system.debug('userObj '+userObj );
            
            List<Id> pTestIds = new List<Id>();
            for (Product_Test_Registration__c ptr : [SELECT Id, Email__c,Language__c,Locale__c,Person_Account__c,Product_Test__c,Status__c,Product_Image_URL_Assigned__c,Product_Test__r.Product_Imge_URL__c FROM Product_Test_Registration__c WHERE Person_Account__c = :userObj AND (Status__c = 'Approved' OR Status__c = 'Product Sent' OR Status__c = 'Product Test' OR Status__c = 'Review' OR Status__c = 'Sent Offerlink' OR Status__c = 'Return Product')])
            {
                system.debug('ptr'+ptr);
                pTestIds.add (ptr.Product_Test__c); 
                if(ptr.Product_Image_URL_Assigned__c == null || ptr.Product_Image_URL_Assigned__c == '') 
                {
                    ptr.Product_Image_URL_Assigned__c = ptr.Product_Test__r.Product_Imge_URL__c;
                    ptrs.add(ptr);
                }
            }
            system.debug('pTestIds'+pTestIds);
            system.debug('ptrs with no image'+ptrs);
            update ptrs;
            List<Product_Test__c> PtestRec = new List<Product_Test__c>();
            if(pTestIds != null && !pTestIds.isEmpty()){
                //Query change for US234129 to get the value of Number of Reviews Left, Status FROM Product Test Registrations of logged in user person account
                String strQuery = 'SELECT Id,Status__c,Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c,Number_of_Reviews_Completed__c,(SELECT Number_of_Reviews_Left__c,Status__c,Tracking_Number__c,Product_Image_URL_Assigned__c,BV_Review_Link_Assigned__c FROM Product_Test_Registrations__r where Person_Account__c = :userObj) FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null AND Id in :pTestIds ';
                if(defaultRecords != null && Integer.valueOf(defaultRecords) >0){
                    strQuery += 'Limit '+Integer.valueOf(defaultRecords);
                }
                PtestRec = Database.query(strQuery);
            }
            system.debug('PtestRec '+PtestRec);
            return PtestRec ;
            
        } 
        //catch any exception which prevents save action
        catch(Exception exc){String exceptionMessage = exc.getMessage();
                             return null;
                            }
        // return null;
    }
    
    
    
    /**
* @description : This method is responsible to get the Product Test Records of user for whom they have enlisted based on the logged in User.
*               It fetches Product test registration records with status Approved based on User's Account and searches there corresponding product Test Records.
* @return      : Returns the list of Product Test Records.
*/
    
    
    @AuraEnabled
    public static List<Product_Test__c> getTotalMyApprovedTestsRecords() { 
        try{
            
            List<User> UserAccID =   [Select contact.AccountId from user where id =: Userinfo.getUserid() Limit 1 ];
            String userObj;
            if(UserAccID != null && !UserAccID.isEmpty()){
                userObj = UserAccID[0].contact.AccountId;
            }
            
            
            List<Id> pTestIds = new List<Id>();
            for (Product_Test_Registration__c ptr : [SELECT Id, Email__c,Language__c,Locale__c,Person_Account__c,Product_Test__c,Status__c,Tracking_Number__c FROM Product_Test_Registration__c WHERE Person_Account__c = :userObj AND (Status__c = 'Approved' OR Status__c = 'Product Sent' OR Status__c = 'Product Test' OR Status__c = 'Review' OR Status__c = 'Return Product' OR Status__c ='Sent Offerlink')])
            {
                pTestIds.add(ptr.Product_Test__c);  
            }
            
            List<Product_Test__c> PtestRec = new List<Product_Test__c>();
            if(pTestIds != null && !pTestIds.isEmpty()){
                PtestRec = [SELECT Id, Name, Test_Description__c,Status__c,
                            Product_Name__c, Product_Description__c, 
                            Product_Imge_URL__c,Product_Image__c,
                            Tester_Profile_Specification__c,Product_Detail_Page__c,
                            Test_Process__c,Test_Summary__c,Product__r.Name,
                            Answering_Options1__c,Answering_Options2__c,
                            Answering_Options3__c,Answering_Options4__c,
                            Answering_Options5__c,Answering_Options6__c,Enlistment_Question_1__c,
                            Enlistment_Question_2__c,Enlistment_Question_3__c,
                            Enlistment_Question_4__c,Enlistment_Question_5__c,Enlistment_Question_6__c,
                            Enlistment_Question_7__c,Type_of_Question7__c,Answering_Options7__c,
                            Enlistment_Question_8__c,Type_of_Question8__c,Answering_Options8__c,
                            Enlistment_Question_9__c,Type_of_Question9__c,Answering_Options9__c,
                            Enlistment_Question_10__c,Type_of_Question10__c,Answering_Options10__c,
                            Type_of_Question1__c,Type_of_Question2__c,
                            Type_of_Question3__c,Type_of_Question4__c,Type_of_Question5__c,Type_of_Question6__c
                            FROM Product_Test__c 
                            WHERE Name != Null AND Product_Imge_URL__c != Null
                            AND Id in :pTestIds]; 
                
            }
            
            
            return PtestRec;
            
        } 
        //catch any exception which prevents save action
        catch(Exception exc){String exceptionMessage = exc.getMessage();            
                             return null;                  
                            }
        // return null;
    }  
    
    /**
* @description : This method is responsible to get Tracking Number from the Product Test Registration Records of the logged in user person account.
* @US234129: Product Tester - Active test status pages - Status "Product Testing", "Test completed" and  "Product Sent"
* @Date: 31/01/2017
* @author: Prasun Dixit
*/
    
    @AuraEnabled
    public static String getTrackingNumber(Id productTestRecId) { 
        
        
        List<User> UserAccID =   [Select contact.AccountId from user where id =: Userinfo.getUserid() Limit 1 ];
        
        String userObj;
        if(UserAccID != null && !UserAccID.isEmpty()){
            userObj = UserAccID[0].contact.AccountId;
        }
        List<Product_Test_Registration__c> testReg=[select Tracking_Number__c from Product_Test_Registration__c where Product_Test__r.id=:productTestRecId and Person_Account__r.id=:userObj];
        String trackingnumber = testReg[0].Tracking_Number__c;       
        return trackingnumber;
        
        
    }
    
    
    
    /**
* @description : This method is responsible to get the Product Test Records of user for whom they have enlisted based on the logged in User.
*               It fetches Product test registration records with status Closed based on User's Account and searches there corresponding product Test Records.
* @param       : Integer defaultRecords      : Default number of records to return
* @return      : Returns the list of Product Test Records.
*/
    @AuraEnabled
    public static List<Product_Test__c> getMyProductTestsClosedRecords(Integer defaultRecords) {  
        try{
            List<User> UserAccID =   [Select contact.AccountId from user where id =: Userinfo.getUserid() Limit 1 ];
            List<Product_Test_Registration__c> ptrs = new List<Product_Test_Registration__c>();
            String userObj;
            if(UserAccID != null && !UserAccID.isEmpty()){
                userObj = UserAccID[0].contact.AccountId;
            }
            
            
            List<Id> pTestIds = new List<Id>();
            for (Product_Test_Registration__c ptr : [SELECT Id, Email__c,Language__c,Locale__c,Person_Account__c,Product_Test__c,Status__c,Product_Image_URL_Assigned__c,Product_Test__r.Product_Imge_URL__c FROM Product_Test_Registration__c WHERE Person_Account__c = :userObj AND Status__c IN('Closed','Send Voucher') ])
            {
                pTestIds.add (ptr.Product_Test__c);  
                if(ptr.Product_Image_URL_Assigned__c == null || ptr.Product_Image_URL_Assigned__c == '') 
                {
                    ptr.Product_Image_URL_Assigned__c = ptr.Product_Test__r.Product_Imge_URL__c;
                    ptrs.add(ptr);
                }
            }
            system.debug('ptrs with no image'+ptrs);
            update ptrs;
            List<Product_Test__c> PtestRec = new List<Product_Test__c>();
            if(pTestIds != null && !pTestIds.isEmpty()){
                String strQuery = 'SELECT Id, Name,Product_Country__c,Product__r.Name,Product_Imge_URL__c,Product__r.ProductCode,Product_Detail_Page__c,Product_Image__c,Test_Description__c,(SELECT Product_Image_URL_Assigned__c FROM Product_Test_Registrations__r WHERE Person_Account__c = :userObj) FROM Product_Test__c WHERE Name != Null AND Product_Imge_URL__c != Null AND Id in :pTestIds ';
                
                if(defaultRecords != null && Integer.valueOf(defaultRecords) >0){
                    strQuery += 'Limit '+Integer.valueOf(defaultRecords);
                }
                
                PtestRec = Database.query(strQuery);
            }
            return PtestRec ;
            
        } 
        //catch any exception which prevents save action
        catch(Exception exc){ String exceptionMessage = exc.getMessage();}
        return null;
    }
    
    /**
* @description : This method is responsible to get the Product Test Records of user for whom they have enlisted based on the logged in User.
*               It fetches Product test registration records with status Closed based on User's Account and searches there corresponding product Test Records.
* @return      : Returns the list of Product Test Records.
*/
    
    @AuraEnabled
    public static List<Product_Test__c> getTotalMyClosedTestsRecords() { 
        try{
            
            List<User> UserAccID =   [Select contact.AccountId from user where id =: Userinfo.getUserid() Limit 1 ];
            String userObj;
            if(UserAccID != null && !UserAccID.isEmpty()){
                userObj = UserAccID[0].contact.AccountId;
            }
            
            
            List<Id> pTestIds = new List<Id>();
            for (Product_Test_Registration__c ptr : [SELECT Id, Email__c,Language__c,Locale__c,Person_Account__c,Product_Test__c,Status__c FROM Product_Test_Registration__c WHERE Person_Account__c = :userObj AND Status__c IN('Closed','Send Voucher')])
            {
                pTestIds.add (ptr.Product_Test__c);  
            }
            List<Product_Test__c> PtestRec = new List<Product_Test__c>();
            if(pTestIds != null && !pTestIds.isEmpty()){
                PtestRec = [SELECT Id, Name, Test_Description__c,Status__c,
                            Product_Name__c, Product_Description__c, 
                            Product_Imge_URL__c,Product_Image__c,
                            Tester_Profile_Specification__c,Product_Detail_Page__c,
                            Test_Process__c,Test_Summary__c,Product__r.Name,
                            Answering_Options1__c,Answering_Options2__c,
                            Answering_Options3__c,Answering_Options4__c,
                            Answering_Options5__c,Answering_Options6__c,Enlistment_Question_1__c,
                            Enlistment_Question_2__c,Enlistment_Question_3__c,
                            Enlistment_Question_4__c,Enlistment_Question_5__c,Enlistment_Question_6__c,
                            Enlistment_Question_7__c,Type_of_Question7__c,Answering_Options7__c,
                            Enlistment_Question_8__c,Type_of_Question8__c,Answering_Options8__c,
                            Enlistment_Question_9__c,Type_of_Question9__c,Answering_Options9__c,
                            Enlistment_Question_10__c,Type_of_Question10__c,Answering_Options10__c,
                            Type_of_Question1__c,Type_of_Question2__c,
                            Type_of_Question3__c,Type_of_Question4__c,Type_of_Question5__c,Type_of_Question6__c
                            FROM Product_Test__c 
                            WHERE Name != Null AND Product_Imge_URL__c != Null
                            AND Id in :pTestIds]; 
                
            }
            return PtestRec;
            
        } 
        //catch any exception which prevents save action
        catch(Exception exc){String exceptionMessage = exc.getMessage(); }
        return null;
    }
    
    
    // US215609 code changes end
    
    /**
* @description : This method is responsible to get the Product Test Record
* @param       : Id productTestRecId
* @return      : List of WrapperClass ProductTestWrapper
*/
    @AuraEnabled
    public static ProductTestWrapper getSelectedPTEnlistRecord(String productTestRecId) { 
        
        ProductTestWrapper productTestWrapperObj;
        List<Product_Test__c> listProductTest = [SELECT Id, Name, Test_Description__c,Product_TermsConditions_URL__c,Status__c,RecordTypeId,
                                                 Answering_Options1__c,Answering_Options2__c,
                                                 Answering_Options3__c,Answering_Options4__c,
                                                 Answering_Options5__c,Answering_Options6__c,Enlistment_Question_1__c,
                                                 Enlistment_Question_2__c,Enlistment_Question_3__c,
                                                 Enlistment_Question_4__c,Enlistment_Question_5__c,Enlistment_Question_6__c,
                                                 Enlistment_Question_7__c,Type_of_Question7__c,Answering_Options7__c,
                                                 Enlistment_Question_8__c,Type_of_Question8__c,Answering_Options8__c,
                                                 Enlistment_Question_9__c,Type_of_Question9__c,Answering_Options9__c,
                                                 Enlistment_Question_10__c,Type_of_Question10__c,Answering_Options10__c,
                                                 Type_of_Question1__c,Type_of_Question2__c,
                                                 Type_of_Question3__c,Type_of_Question4__c,Type_of_Question5__c,Type_of_Question6__c,
                                                 Maximum_Number_of_Eligible_Enlistments__c,
                                                 Eligible_Answers_1__c,Eligible_Answers_2__c,Eligible_Answers_3__c,Eligible_Answers_7__c,Eligible_Answers_8__c,Eligible_Answers_9__c,Eligible_Answers_10__c,
                                                 Eligible_Answers_4__c,Eligible_Answers_5__c,Eligible_Answers_6__c,Product_Test_Number__c ,Product_Country__c
                                                 FROM Product_Test__c
                                                 WHERE Id =:productTestRecId Or Product_Test_Number__c =:productTestRecId
                                                 LIMIT 1];
        system.debug('listProductTest----'+listProductTest);
        RecordType  ptRecordType=   [SELECT Name FROM RecordType where id =: listProductTest[0].RecordTypeId Limit 1 ];                                        
        //Changes done for US230541 : added eligible answer fields in query and constructor 
        Product_Test__c selectedProductTest = new Product_Test__c();
        if(listProductTest != null && listProductTest.size() == 1){
            selectedProductTest = listProductTest[0];
            List<EnlistQuestionsWrapper> enlistQWrapperList = new List<EnlistQuestionsWrapper>();
            
            if(selectedProductTest.Type_of_Question1__c != null && selectedProductTest.Enlistment_Question_1__c != null){
                enlistQWrapperList.add(new EnlistQuestionsWrapper(1, selectedProductTest.Type_of_Question1__c,
                                                                  selectedProductTest.Enlistment_Question_1__c, selectedProductTest.Answering_Options1__c,
                                                                  selectedProductTest.Eligible_Answers_1__c));
            }
            if(selectedProductTest.Type_of_Question2__c != null && selectedProductTest.Enlistment_Question_2__c!= null){
                enlistQWrapperList.add(new EnlistQuestionsWrapper(2, selectedProductTest.Type_of_Question2__c ,
                                                                  selectedProductTest.Enlistment_Question_2__c, selectedProductTest.Answering_Options2__c,
                                                                  selectedProductTest.Eligible_Answers_2__c));
            }
            if(selectedProductTest.Type_of_Question3__c != null && selectedProductTest.Enlistment_Question_3__c != null){
                enlistQWrapperList.add(new EnlistQuestionsWrapper(3, selectedProductTest.Type_of_Question3__c ,
                                                                  selectedProductTest.Enlistment_Question_3__c, selectedProductTest.Answering_Options3__c,
                                                                  selectedProductTest.Eligible_Answers_3__c));
            }
            if(selectedProductTest.Type_of_Question4__c != null && selectedProductTest.Enlistment_Question_4__c != null){
                enlistQWrapperList.add(new EnlistQuestionsWrapper(4, selectedProductTest.Type_of_Question4__c ,
                                                                  selectedProductTest.Enlistment_Question_4__c, selectedProductTest.Answering_Options4__c,
                                                                  selectedProductTest.Eligible_Answers_4__c));
            }
            if(selectedProductTest.Type_of_Question5__c != null && selectedProductTest.Enlistment_Question_5__c != null){
                enlistQWrapperList.add(new EnlistQuestionsWrapper(5, selectedProductTest.Type_of_Question5__c ,
                                                                  selectedProductTest.Enlistment_Question_5__c, selectedProductTest.Answering_Options5__c,
                                                                  selectedProductTest.Eligible_Answers_5__c));
            }
            if(selectedProductTest.Type_of_Question6__c != null && selectedProductTest.Enlistment_Question_6__c != null){
                enlistQWrapperList.add(new EnlistQuestionsWrapper(6, selectedProductTest.Type_of_Question6__c ,
                                                                  selectedProductTest.Enlistment_Question_6__c, selectedProductTest.Answering_Options6__c,
                                                                  selectedProductTest.Eligible_Answers_6__c));
            }
            if(selectedProductTest.Type_of_Question7__c != null && selectedProductTest.Enlistment_Question_7__c != null){
                enlistQWrapperList.add(new EnlistQuestionsWrapper(7, selectedProductTest.Type_of_Question7__c ,
                                                                  selectedProductTest.Enlistment_Question_7__c, selectedProductTest.Answering_Options7__c,
                                                                  selectedProductTest.Eligible_Answers_7__c));
            }
            if(selectedProductTest.Type_of_Question8__c != null && selectedProductTest.Enlistment_Question_8__c != null){
                enlistQWrapperList.add(new EnlistQuestionsWrapper(8, selectedProductTest.Type_of_Question8__c ,
                                                                  selectedProductTest.Enlistment_Question_8__c, selectedProductTest.Answering_Options8__c,
                                                                  selectedProductTest.Eligible_Answers_8__c));
            }
            if(selectedProductTest.Type_of_Question9__c != null && selectedProductTest.Enlistment_Question_9__c != null){
                enlistQWrapperList.add(new EnlistQuestionsWrapper(9, selectedProductTest.Type_of_Question9__c ,
                                                                  selectedProductTest.Enlistment_Question_9__c, selectedProductTest.Answering_Options9__c,
                                                                  selectedProductTest.Eligible_Answers_9__c));
            }
            if(selectedProductTest.Type_of_Question10__c != null && selectedProductTest.Enlistment_Question_10__c != null){
                enlistQWrapperList.add(new EnlistQuestionsWrapper(10, selectedProductTest.Type_of_Question10__c ,
                                                                  selectedProductTest.Enlistment_Question_10__c, selectedProductTest.Answering_Options10__c,
                                                                  selectedProductTest.Eligible_Answers_10__c));
            }
            productTestWrapperObj = new ProductTestWrapper(selectedProductTest.Name,selectedProductTest.Status__c,ptRecordType.Name,selectedProductTest.Id,selectedProductTest.Product_Test_Number__c,selectedProductTest.Test_Description__c,selectedProductTest.Product_TermsConditions_URL__c, enlistQWrapperList);
            
			 /*/ US  1197569 Start
            if(selectedProductTest.Product_Country__c != Null){
                system.debug('Inside product Test Country');
                 productTestWrapperObj = new ProductTestWrapper(selectedProductTest.Name,selectedProductTest.Status__c,ptRecordType.Name,selectedProductTest.Id,selectedProductTest.Product_Test_Number__c,selectedProductTest.Test_Description__c,selectedProductTest.Product_TermsConditions_URL__c, enlistQWrapperList,selectedProductTest.Product_Country__c);    
                system.debug('productTestWrapperObj-----'+productTestWrapperObj);
            }else{
                
            }
            // US 1197569 End       */     
        }
        system.debug('hdbhsjs'+productTestWrapperObj);
        return productTestWrapperObj ;
        
    }
    
    /*
* @description : This method is responsible to display the Questions related to the Product Test.
*/
    //Modified for the PDLM User stories: 227809 PDLM - Questionnaire batches
    @AuraEnabled
    public static map<string,List<QuestionsWrapper>> getQuestions(Id ProductTestId , string mode) {
        if(mode == 'Preview'){
            List<Questionnaire__c> LstQuestions = [Select Id,Name,Question__c,Answering_Options__c,Type_of_Question__c,Questionnaire_Batch__c,Product_Test_ID__c from Questionnaire__c where Product_Test_ID__c=:ProductTestId ];
            
            map<string,List<QuestionsWrapper>> returnQuestionSet = new map<string,List<QuestionsWrapper>> ();
            List<QuestionsWrapper> Questionwrap = new List<QuestionsWrapper>();
            List<QuestionsWrapper> Questionwrap2 = new List<QuestionsWrapper>();
            List<QuestionsWrapper> Questionwrap3 = new List<QuestionsWrapper>();
            Integer QuestionNumber =0;
            Integer QuestionNumber2 =0;
            Integer QuestionNumber3 =0;
            List<OptionsWrapper> listofOptionsWrapper;
            for(Questionnaire__c qalias : LstQuestions )
            {
                
                
                if(qalias.Questionnaire_Batch__c == null || qalias.Questionnaire_Batch__c == 'Questionnaire 1' ){
                    QuestionNumber = QuestionNumber +1;
                    Questionwrap.add(new QuestionsWrapper(QuestionNumber,qalias.Type_of_Question__c,qalias.Question__c,qalias.Answering_Options__c,qalias.Id));
                    
                }
                else if(qalias.Questionnaire_Batch__c == 'Questionnaire 2' ){
                    QuestionNumber2 = QuestionNumber2 +1;
                    Questionwrap2.add(new QuestionsWrapper(QuestionNumber2,qalias.Type_of_Question__c,qalias.Question__c,qalias.Answering_Options__c,qalias.Id));
                    
                }
                else if(qalias.Questionnaire_Batch__c == 'Questionnaire 3' ){
                    QuestionNumber3 = QuestionNumber3 +1;
                    Questionwrap3.add(new QuestionsWrapper(QuestionNumber3,qalias.Type_of_Question__c,qalias.Question__c,qalias.Answering_Options__c,qalias.Id));
                    
                }
                
            }
            returnQuestionSet.put('Questionnaire1', Questionwrap);
            returnQuestionSet.put('Questionnaire2', Questionwrap2);
            returnQuestionSet.put('Questionnaire3', Questionwrap3);
            
            system.debug('Questionwrap'+returnQuestionSet);
            return returnQuestionSet ;
        }
        else{
            string accountid = [select accountid from user where id=: Userinfo.getUserId()].accountid;
            List<Questionnaire__c> LstQuestions = new List<Questionnaire__c> ();
            list<Product_Test_Registration__c>  ss =  [select id, PDLM_Questionnaire_Status__c,Person_Account__c from Product_Test_Registration__c where Person_Account__c =:accountid and Product_Test__c =: ProductTestId]; 
            string questionnaireStage = null;
            if(ss.size() > 0)
                questionnaireStage = ss[0].PDLM_Questionnaire_Status__c;    
            
            list<string> questionnaireStageList = new list<string> ();
            if(questionnaireStage == 'Fill Questionnaire 1'){
                questionnaireStageList.add('Questionnaire 1');
            }
            if(questionnaireStage == 'Fill Questionnaire 2'){
                questionnaireStageList.add('Questionnaire 1');
                questionnaireStageList.add('Questionnaire 2');
            }
            if(questionnaireStage == 'Fill Questionnaire 3'){
                questionnaireStageList.add('Questionnaire 1');
                questionnaireStageList.add('Questionnaire 2');
                questionnaireStageList.add('Questionnaire 3');
            }
            
            if (questionnaireStageList.size() == 0){
                LstQuestions = [Select Id,Name,Question__c,Answering_Options__c,Type_of_Question__c,Questionnaire_Batch__c,Product_Test_ID__c from Questionnaire__c where Product_Test_ID__c=:ProductTestId and Questionnaire_Batch__c = null];
            }
            else{
                LstQuestions = [Select Id,Name,Question__c,Answering_Options__c,Type_of_Question__c,Questionnaire_Batch__c,Product_Test_ID__c from Questionnaire__c where Product_Test_ID__c=:ProductTestId and Questionnaire_Batch__c in: questionnaireStageList];
            }   
            
            map<string,List<QuestionsWrapper>> returnQuestionSet = new map<string,List<QuestionsWrapper>> ();
            List<QuestionsWrapper> Questionwrap = new List<QuestionsWrapper>();
            List<QuestionsWrapper> Questionwrap2 = new List<QuestionsWrapper>();
            List<QuestionsWrapper> Questionwrap3 = new List<QuestionsWrapper>();
            Integer QuestionNumber =0;
            Integer QuestionNumber2 =0;
            Integer QuestionNumber3 =0;
            List<OptionsWrapper> listofOptionsWrapper;
            
            // Bulkified: Query all answers once before the loop
            Set<Id> questionIds = new Set<Id>();
            for(Questionnaire__c qalias : LstQuestions) {
                questionIds.add(qalias.Id);
            }
            
            Map<Id, List<Answer__c>> questionToAnswersMap = new Map<Id, List<Answer__c>>();
            List<Answer__c> allAnswers = [Select Id, Question__c, Question__r.Questionnaire_Batch__c 
                                          from Answer__c 
                                          where Product_Test__c=:ProductTestId 
                                          AND Question__c IN :questionIds 
                                          AND CreatedBy.Id=:Userinfo.getUserId()];
            
            for(Answer__c ans : allAnswers) {
                if(!questionToAnswersMap.containsKey(ans.Question__c)) {
                    questionToAnswersMap.put(ans.Question__c, new List<Answer__c>());
                }
                questionToAnswersMap.get(ans.Question__c).add(ans);
            }
            
            for(Questionnaire__c qalias : LstQuestions )
            {
                List<Answer__c> lstAns = questionToAnswersMap.get(qalias.Id);
                If(lstAns == null || lstAns.size() == 0)
                {
                    if(qalias.Questionnaire_Batch__c == null || qalias.Questionnaire_Batch__c == 'Questionnaire 1' ){
                        QuestionNumber = QuestionNumber +1;
                        Questionwrap.add(new QuestionsWrapper(QuestionNumber,qalias.Type_of_Question__c,qalias.Question__c,qalias.Answering_Options__c,qalias.Id));
                        
                    }
                    else if(qalias.Questionnaire_Batch__c == 'Questionnaire 2' ){
                        QuestionNumber2 = QuestionNumber2 +1;
                        Questionwrap2.add(new QuestionsWrapper(QuestionNumber2,qalias.Type_of_Question__c,qalias.Question__c,qalias.Answering_Options__c,qalias.Id));
                        
                    }
                    else if(qalias.Questionnaire_Batch__c == 'Questionnaire 3' ){
                        QuestionNumber3 = QuestionNumber3 +1;
                        Questionwrap3.add(new QuestionsWrapper(QuestionNumber3,qalias.Type_of_Question__c,qalias.Question__c,qalias.Answering_Options__c,qalias.Id));
                        
                    }
                }
            }
            returnQuestionSet.put('Questionnaire1', Questionwrap);
            returnQuestionSet.put('Questionnaire2', Questionwrap2);
            returnQuestionSet.put('Questionnaire3', Questionwrap3);
            
            system.debug('Questionwrap'+returnQuestionSet);
            return returnQuestionSet ; 
        }
        
    }
    /**
* @description : This is a wrapper class that holds variables like NAme , Description , TandCURL and EnlistQuestionsWrapper list
* 
*/
    
    public class ProductTestWrapper{
        @AuraEnabled
        public String strName;
        @AuraEnabled
        public String strStatus;
        @AuraEnabled
        public String redTypeName;
        @AuraEnabled
        public String strId;
        @AuraEnabled
        public String strPTNum;
        @AuraEnabled
        public String strDescription;
        @AuraEnabled
        public String strTandCURL;
        @AuraEnabled
        public List<EnlistQuestionsWrapper> enlistQWrapperList;
        
        /*@AuraEnabled
        public String ProductTestCountry;*/
        
        public ProductTestWrapper(String strName,String strStatus,String redTypeName,String strId,String strPTNum,String strDescription,String strTandCURL, List<EnlistQuestionsWrapper> enlistQWrapperList){
            this.strName= strName;
            this.strStatus= strStatus;
            this.redTypeName= redTypeName;
            this.strDescription= strDescription;
            this.enlistQWrapperList = enlistQWrapperList;
            this.strTandCURL = strTandCURL;
            this.strId = strId;
            this.strPTNum = strPTNum;
        }
        
        /*/ US 1197569 Start
          public ProductTestWrapper(String strName,String strStatus,String redTypeName,String strId,String strPTNum,String strDescription,String strTandCURL, List<EnlistQuestionsWrapper> enlistQWrapperList,String ProductTestCountry){
            this.strName= strName;
            this.strStatus= strStatus;
            this.redTypeName= redTypeName;
            this.strDescription= strDescription;
            this.enlistQWrapperList = enlistQWrapperList;
            this.strTandCURL = strTandCURL;
            this.strId = strId;
            this.strPTNum = strPTNum;
              this.ProductTestCountry = ProductTestCountry;
        }
        // US 1197569 end*/
    }
    
    /**
* @description : This is a wrapper class that holds variables like qNum , TypeOfQuestion , Question ,TextVal and OptionsWrapper list
* 
*/
    
    public class EnlistQuestionsWrapper{
        @AuraEnabled
        public Integer qNum;
        @AuraEnabled
        public String strTypeOfQuestion;
        @AuraEnabled
        public String strQuestion;
        @AuraEnabled
        public List<OptionsWrapper> listofOptions;
        //code changes for US230541
        @AuraEnabled
        public List<String> listofEligibleAnswers;
        @AuraEnabled
        public String strEligibleAnswer;
        
        @AuraEnabled
        public String strTextVal;
        
        public EnlistQuestionsWrapper(Integer qNum, String strTypeOfQuestion, String strQuestion, String strAnsweringOptions,
                                      String strEligibleAnswer){
                                          this.qNum = qNum;
                                          this.strTypeOfQuestion = strTypeOfQuestion;
                                          this.strQuestion = strQuestion;
                                          this.strEligibleAnswer= strEligibleAnswer;
                                          if(strTypeOfQuestion != 'Open-Ended' && strAnsweringOptions != null && strEligibleAnswer != null){
                                              List<String> strListofOptions = strAnsweringOptions.split('\n');                
                                              List<OptionsWrapper> listofOptionsWrapper = new List<OptionsWrapper>();
                                              if(strTypeOfQuestion == 'Multiple Choice'){
                                                  listofOptionsWrapper.add(new OptionsWrapper(System.Label.B2C_PTP_PleaseSelectOption,0));   
                                              }
                                              for(Integer i=1;i<=strListofOptions.size();i++){
                                                  listofOptionsWrapper.add(new OptionsWrapper(strListofOptions[i-1],i));
                                              }
                                              listofOptions = listofOptionsWrapper;
                                              if(strEligibleAnswer.contains('\n')){
                                                  listofEligibleAnswers = strEligibleAnswer.split('\n'); 
                                              }else{
                                                  listofEligibleAnswers = new List<String>();
                                                  listofEligibleAnswers.add(strEligibleAnswer);
                                              }
                                          }            
                                      }
    }
    
    /**
* @description : This is a wrapper class that holds variables like qNum , TypeOfQuestion , Question ,TextVal and OptionsWrapper list for Question Object
* 
*/
    
    public class QuestionsWrapper{
        @AuraEnabled
        public Integer qNum;
        @AuraEnabled
        public String strTypeOfQuestion;
        @AuraEnabled
        public String strQuestion;
        @AuraEnabled
        public List<OptionsWrapper> listofOptions;
        @AuraEnabled
        public String strTextVal;
        @AuraEnabled
        public Id QuestionId;
        @AuraEnabled
        public string paginationFlage;
        
        public QuestionsWrapper(Integer qNum, String strTypeOfQuestion, String strQuestion,String strAnsweringOptions,Id QuestionId){
            this.qNum = qNum;
            this.strTypeOfQuestion = strTypeOfQuestion;
            this.strQuestion = strQuestion;
            this.QuestionId = QuestionId;
            this.paginationFlage = 'false';
            if(strTypeOfQuestion != 'Open-Ended' && strAnsweringOptions != null){
                List<String> strListofOptions = strAnsweringOptions.split('\n');                
                List<OptionsWrapper> listofOptionsWrapper = new List<OptionsWrapper>();
                if(strTypeOfQuestion == 'Multiple Choice'){
                    listofOptionsWrapper.add(new OptionsWrapper(System.Label.B2C_PTP_PleaseSelectOption,0));   
                }
                for(Integer i=1;i<=strListofOptions.size();i++){
                    listofOptionsWrapper.add(new OptionsWrapper(strListofOptions[i-1],i));
                }
                listofOptions = listofOptionsWrapper;
            }        
        }
    }
    
    /**
* @description : This is a wrapper class that holds variables like optionNum , strOption and boolean variable optionVal 
* 
*/
    
    public class OptionsWrapper{
        @AuraEnabled
        public Integer optionNum;
        
        @AuraEnabled
        public String strOption;
        
        @AuraEnabled
        public Boolean optionVal;        
        
        public OptionsWrapper(String strOption,Integer optionNum){
            this.optionNum = optionNum;
            this.strOption = strOption;
            this.optionVal = false;
        }
    }
    
    /**
* @description : This method is responsible to create a Product_Test_Registration__c record based on Enlisting a product and fetches 
*                enlistment answers to be checkbox, picklist or text box based on enlistment question to be multiple response 
*              
* @param       : String strProductTestWrapperObj      : Default number of records to return
*              : String productTestId                 : Selected Product test
*              : String strLocale                     : Selected Locale
*              : String strLanguage                   : Selected Language
* @return      : Returns the Jan Rain response.
*/
    
    @AuraEnabled
    public static String submitEnlistment(String strProductTestWrapperObj, String productTestId, String strLocale, String strLanguage, String cuID,
                                          Boolean isEnlistFromLogin, String strUserProfileInfo,String streetValue,String houseNumValue,String cityValue,String stateValue,String zipValue,String countryValue,
                                          String mobcountryValue,String mobValue, String Lastname,String Firstname,String firstNameUserInput,String lastNameUserInput){
                                              
                                              String returnStaus;
                                              try{        
                                                  //updatePersonAccount();
                                                  ProductTestWrapper productTestWrapperObj = (ProductTestWrapper)JSON.deserialize(strProductTestWrapperObj,ProductTestWrapper.class);
                                                  B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation userProfileInfo= (B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation)JSON.deserialize(strUserProfileInfo,B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation.class);
                                                  system.debug('userProfileInfo'+userProfileInfo);
                                                  //Fetch Locale record      
                                                  List<Locale__c> listLocale = new List<Locale__c>();     
                                                  String localeId;        
                                                  Boolean isBlacklisted; 
                                                  String[] Blacklistedlocales;
                                                  
                                                  if(strLocale != null){                      
                                                      listLocale = [Select Id FROM Locale__c WHERE Loacle_ID__c =:strLocale];     
                                                      if(listLocale != null && !listLocale.isEmpty()){        
                                                          localeId = listLocale[0].Id;        
                                                      }       
                                                  }
                                                  
                                                  //Person Account
                                                  Id personAccountId;            
                                                  List<User> listUser = [SELECT Email,FirstName,LastName,Name,ContactId FROM User WHERE UserType = 'CspLitePortal' AND 
                                                                         Id=: UserInfo.getUserId() Limit 1];
                                                  System.debug('listUser:::::'+listUser);
                                                  // Userstory1230671
                                                  List<Account> listAccountNew = new List<Account>();
                                                  if(listUser != null && !listUser.isEmpty()){
                                                     List<Account> listAccount = [SELECT Id,PTP_Blacklisted__c FROM Account WHERE PersonContactId =: listUser[0].ContactId ];
                                                      System.debug('listAccount:::::'+listAccount);
                                                      if(listAccount != null && !listAccount.isEmpty()){
                                                          personAccountId = listAccount[0].Id;
                                                          isBlacklisted = listAccount[0].PTP_Blacklisted__c;
                                                      }
                                                  }else{
                                                      personAccountId = userProfileInfo.accountId;
                                                      isBlacklisted = userProfileInfo.isBlacklisted;
                                                  }
                                                  // Userstory1230671 Start
                                                  listAccountNew = [SELECT Id,FirstName,LastName,PTP_Blacklisted__c FROM Account WHERE id =: personAccountId ];
                                                  
                                                  if(listAccountNew != null && listAccountNew.size() >0)
                                                      if(firstNameUserInput != listAccountNew[0].FirstName || lastNameUserInput != listAccountNew[0].LastName){
                                                          account accUpdate = new account();
                                                          accUpdate.id= personAccountId;
                                                          accUpdate.FirstName = firstNameUserInput;
                                                          accUpdate.LastName = lastNameUserInput;
                                                          
                                                          update accUpdate;
                                                      }
                                                  // Userstory1230671 End
                                                  String strOwnerId;
                                                  //entity.update variables
                                                  String strDirectAccessClientId;
                                                  String strDirectAccessClientSecret;
                                                  String strUpdateEntityEndPoint, strPatchEndPoint ;
                                                  List<B2C_JanRainSetting__c> listJanRainSetting = B2C_JanRainSetting__c.getall().values();
                                                  System.debug('listJanRainSetting:::::'+listJanRainSetting);
                                                  if(listJanRainSetting != null && listJanRainSetting.size() > 0 && listJanRainSetting[0] != null){            
                                                      strOwnerId = listJanRainSetting[0].B2C_PTP_Registration_IntUser__c;
                                                      //entity.update variables
                                                      strDirectAccessClientId = listJanRainSetting[0].B2C_PTP_DirectAccessClientId__c;
                                                      strDirectAccessClientSecret = listJanRainSetting[0].B2C_PTP_DirectAccessClientSecret__c;
                                                      strPatchEndPoint = listJanRainSetting[0].B2C_PTP_PatchEndpoint__c;
                                                      
                                                      strUpdateEntityEndPoint = listJanRainSetting[0].B2C_PTP_RegistrationUpdateEntity__c;
                                                      
                                                  }
                                                  system.debug('----> strUpdateEntityEndPoint '+strUpdateEntityEndPoint);
                                                  system.debug('----> productTestWrapperObj'+productTestWrapperObj);
                                                  if(productTestWrapperObj != null){
                                                      
                                                      Product_Test_Registration__c productTestRegObj = new Product_Test_Registration__c();
                                                      productTestRegObj.Status__c = 'Draft';
                                                      productTestRegObj.Locale__c = strLocale;
                                                      productTestRegObj.Language__c = strLanguage;
                                                      productTestRegObj.Person_Account__c = personAccountId;
                                                      productTestRegObj.Product_Test__c = productTestId;
                                                      productTestRegObj.Registration_Date__c= System.now();
                                                      system.debug('***localeId:'+localeId);
                                                      if(localeId != null){      
                                                          productTestRegObj.Locale1__c = localeId;        
                                                      }
                                                      if(productTestWrapperObj.enlistQWrapperList != null && !productTestWrapperObj.enlistQWrapperList.isEmpty()){
                                                          Boolean isMatched1;
                                                          Boolean isMatched2;
                                                          Boolean isMatched3;
                                                          Boolean isMatched4;
                                                          Boolean isMatched5;
                                                          Boolean isMatched6;
                                                          Boolean isMatched7;
                                                          Boolean isMatched8;
                                                          Boolean isMatched9;
                                                          Boolean isMatched10;
                                                          for(EnlistQuestionsWrapper enlistQWrapper : productTestWrapperObj.enlistQWrapperList){
                                                              if(enlistQWrapper.qNum == 1){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                                                                      isMatched1 = true;
                                                                  }
                                                                  if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                                                                      if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                                                          enlistQWrapper.strTextVal = '';
                                                                      }
                                                                      productTestRegObj.Enlistment_Answer_1__c = enlistQWrapper.strTextVal;                                
                                                                  }else{
                                                                      if(enlistQWrapper.listofOptions != null){
                                                                          productTestRegObj.Enlistment_Answer_1__c = getOptionString(enlistQWrapper.listofOptions);                                    
                                                                      }
                                                                  }
                                                              }
                                                              if(enlistQWrapper.qNum == 2){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                                                                      isMatched2 = true;
                                                                  }
                                                                  if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response' ){
                                                                      if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                                                          enlistQWrapper.strTextVal = '';
                                                                      }
                                                                      productTestRegObj.Enlistment_Answer_2__c = enlistQWrapper.strTextVal;
                                                                  }else{
                                                                      if(enlistQWrapper.listofOptions != null){
                                                                          productTestRegObj.Enlistment_Answer_2__c = getOptionString(enlistQWrapper.listofOptions);
                                                                      }
                                                                  }
                                                              }
                                                              if(enlistQWrapper.qNum == 3){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                                                                      isMatched3 = true;
                                                                  }
                                                                  if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                                                                      if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                                                          enlistQWrapper.strTextVal = '';
                                                                      }
                                                                      productTestRegObj.Enlistment_Answer_3__c = enlistQWrapper.strTextVal;
                                                                  }else{
                                                                      if(enlistQWrapper.listofOptions != null){
                                                                          productTestRegObj.Enlistment_Answer_3__c = getOptionString(enlistQWrapper.listofOptions);
                                                                      }
                                                                  }
                                                              }
                                                              if(enlistQWrapper.qNum == 4){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                                                                      isMatched4 = true;
                                                                  }
                                                                  if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                                                                      if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                                                          enlistQWrapper.strTextVal = '';
                                                                      }
                                                                      productTestRegObj.Enlistment_Answer_4__c = enlistQWrapper.strTextVal;
                                                                  }else{
                                                                      if(enlistQWrapper.listofOptions != null){
                                                                          productTestRegObj.Enlistment_Answer_4__c = getOptionString(enlistQWrapper.listofOptions);
                                                                      }
                                                                  }
                                                              }
                                                              if(enlistQWrapper.qNum == 5){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                                                                      isMatched5 = true;
                                                                  }
                                                                  if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                                                                      if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                                                          enlistQWrapper.strTextVal = '';
                                                                      }
                                                                      productTestRegObj.Enlistment_Answer_5__c = enlistQWrapper.strTextVal;
                                                                  }else{
                                                                      if(enlistQWrapper.listofOptions != null){
                                                                          productTestRegObj.Enlistment_Answer_5__c = getOptionString(enlistQWrapper.listofOptions);
                                                                      }
                                                                  }
                                                              }
                                                              if(enlistQWrapper.qNum == 6){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                                                                      isMatched6 = true;
                                                                  }
                                                                  if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                                                                      if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                                                          enlistQWrapper.strTextVal = '';
                                                                      }
                                                                      productTestRegObj.Enlistment_Answer_6__c = enlistQWrapper.strTextVal;                                
                                                                  }else{
                                                                      if(enlistQWrapper.listofOptions != null){
                                                                          productTestRegObj.Enlistment_Answer_6__c = getOptionString(enlistQWrapper.listofOptions);                                    
                                                                      }
                                                                  }
                                                              }
                                                              if(enlistQWrapper.qNum == 7){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                                                                      isMatched7 = true;
                                                                  }
                                                                  if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response' ){
                                                                      if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                                                          enlistQWrapper.strTextVal = '';
                                                                      }
                                                                      productTestRegObj.Enlistment_Answer_7__c = enlistQWrapper.strTextVal;
                                                                  }else{
                                                                      if(enlistQWrapper.listofOptions != null){
                                                                          productTestRegObj.Enlistment_Answer_7__c = getOptionString(enlistQWrapper.listofOptions);
                                                                      }
                                                                  }
                                                              }
                                                              if(enlistQWrapper.qNum == 8){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                                                                      isMatched8 = true;
                                                                  }
                                                                  if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                                                                      if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                                                          enlistQWrapper.strTextVal = '';
                                                                      }
                                                                      productTestRegObj.Enlistment_Answer_8__c = enlistQWrapper.strTextVal;
                                                                  }else{
                                                                      if(enlistQWrapper.listofOptions != null){
                                                                          productTestRegObj.Enlistment_Answer_8__c = getOptionString(enlistQWrapper.listofOptions);
                                                                      }
                                                                  }
                                                              }
                                                              if(enlistQWrapper.qNum == 9){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                                                                      isMatched9 = true;
                                                                  }
                                                                  if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                                                                      if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                                                          enlistQWrapper.strTextVal = '';
                                                                      }
                                                                      productTestRegObj.Enlistment_Answer_9__c = enlistQWrapper.strTextVal;
                                                                  }else{
                                                                      if(enlistQWrapper.listofOptions != null){
                                                                          productTestRegObj.Enlistment_Answer_9__c = getOptionString(enlistQWrapper.listofOptions);
                                                                      }
                                                                  }
                                                              }
                                                              if(enlistQWrapper.qNum == 10){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                                                                      isMatched10 = true;
                                                                  }
                                                                  if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                                                                      if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                                                          enlistQWrapper.strTextVal = '';
                                                                      }
                                                                      productTestRegObj.Enlistment_Answer_10__c = enlistQWrapper.strTextVal;
                                                                  }else{
                                                                      if(enlistQWrapper.listofOptions != null){
                                                                          productTestRegObj.Enlistment_Answer_10__c = getOptionString(enlistQWrapper.listofOptions);
                                                                      }
                                                                  }
                                                              }
                                                              //code changes for enlistment screener : US230541
                                                              if(enlistQWrapper.listofEligibleAnswers != null){
                                                                  if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                                                                      Set<String> setEligibleAnswersMC = new Set<String>();
                                                                      for(String ans : enlistQWrapper.listofEligibleAnswers){
                                                                          setEligibleAnswersMC.add(ans.trim());
                                                                      }
                                                                      if(enlistQWrapper.strTextVal != null){
                                                                          String multipleChoiceAns = enlistQWrapper.strTextVal.trim();
                                                                          if(enlistQWrapper.qNum == 1 ){
                                                                              if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                                                                  isMatched1 = true;
                                                                              }else{
                                                                                  isMatched1 = false;
                                                                              }
                                                                          }
                                                                          if(enlistQWrapper.qNum == 2 ){
                                                                              if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                                                                  isMatched2 = true;
                                                                              }else{
                                                                                  isMatched2 = false;
                                                                              }
                                                                          }
                                                                          if(enlistQWrapper.qNum == 3 ){
                                                                              if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                                                                  isMatched3 = true;
                                                                              }else{
                                                                                  isMatched3 = false;
                                                                              }
                                                                          }
                                                                          if(enlistQWrapper.qNum == 4 ){
                                                                              if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                                                                  isMatched4 = true;
                                                                              }else{
                                                                                  isMatched4 = false;
                                                                              }
                                                                          }
                                                                          if(enlistQWrapper.qNum == 5 ){
                                                                              if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                                                                  isMatched5 = true;
                                                                              }else{
                                                                                  isMatched5 = false;
                                                                              }
                                                                          }
                                                                          if(enlistQWrapper.qNum == 6 ){
                                                                              if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                                                                  isMatched6 = true;
                                                                              }else{
                                                                                  isMatched6 = false;
                                                                              }
                                                                          }
                                                                          if(enlistQWrapper.qNum == 7 ){
                                                                              if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                                                                  isMatched7 = true;
                                                                              }else{
                                                                                  isMatched7 = false;
                                                                              }
                                                                          }
                                                                          if(enlistQWrapper.qNum == 8 ){
                                                                              if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                                                                  isMatched8 = true;
                                                                              }else{
                                                                                  isMatched8 = false;
                                                                              }
                                                                          }
                                                                          if(enlistQWrapper.qNum == 9 ){
                                                                              if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                                                                  isMatched9 = true;
                                                                              }else{
                                                                                  isMatched9 = false;
                                                                              }
                                                                          }
                                                                          if(enlistQWrapper.qNum == 10 ){
                                                                              if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                                                                  isMatched10 = true;
                                                                              }else{
                                                                                  isMatched10 = false;
                                                                              }
                                                                          }
                                                                      }
                                                                  }else if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                            
                                                                      Set<String> setEligibleAnswers = new Set<String>();
                                                                      for(String ans : enlistQWrapper.listofEligibleAnswers){
                                                                          setEligibleAnswers.add(ans.trim());
                                                                      }
                                                                      if(enlistQWrapper.qNum == 1 ){
                                                                          if(productTestRegObj.Enlistment_Answer_1__c != null){
                                                                              if(productTestRegObj.Enlistment_Answer_1__c.contains('\n')){
                                                                                  List<String> listAnswers = productTestRegObj.Enlistment_Answer_1__c.split('\n');
                                                                                  for(String str : listAnswers ){
                                                                                      if(setEligibleAnswers.contains(str.trim())){
                                                                                          isMatched1 = true;
                                                                                          break;
                                                                                      }else{
                                                                                          isMatched1 = false;
                                                                                      }
                                                                                  }
                                                                              }else{
                                                                                  if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_1__c.trim())){
                                                                                      isMatched1 = true;
                                                                                  }else{
                                                                                      isMatched1 = false;
                                                                                  }
                                                                              }
                                                                          }else{
                                                                              isMatched1 = false;
                                                                          }                                                                       
                                                                      }
                                                                      if(enlistQWrapper.qNum == 2){
                                                                          if(productTestRegObj.Enlistment_Answer_2__c != null){                                    
                                                                              if(productTestRegObj.Enlistment_Answer_2__c.contains('\n')){
                                                                                  List<String> listAnswers = productTestRegObj.Enlistment_Answer_2__c.split('\n');
                                                                                  for(String str : listAnswers ){
                                                                                      if(setEligibleAnswers.contains(str.trim())){
                                                                                          isMatched2 = true;
                                                                                          break;
                                                                                      }else{
                                                                                          isMatched2 = false;
                                                                                      }
                                                                                  }
                                                                              }else{
                                                                                  if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_2__c.trim())){
                                                                                      isMatched2 = true;
                                                                                  }else{
                                                                                      isMatched2 = false;
                                                                                  }
                                                                              }
                                                                          }else{
                                                                              isMatched2 = false;
                                                                          }                                                                       
                                                                      } 
                                                                      if(enlistQWrapper.qNum == 3){
                                                                          if(productTestRegObj.Enlistment_Answer_3__c != null){
                                                                              if(productTestRegObj.Enlistment_Answer_3__c.contains('\n')){
                                                                                  List<String> listAnswers = productTestRegObj.Enlistment_Answer_3__c.split('\n');
                                                                                  for(String str : listAnswers ){
                                                                                      if(setEligibleAnswers.contains(str.trim())){
                                                                                          isMatched3 = true;
                                                                                          break;
                                                                                      }else{
                                                                                          isMatched3 = false;
                                                                                      }
                                                                                  }
                                                                              }else{
                                                                                  if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_3__c.trim())){
                                                                                      isMatched3 = true;
                                                                                  }else{
                                                                                      isMatched3 = false;                                        
                                                                                  }
                                                                              } 
                                                                          }else{
                                                                              isMatched3 = false;      
                                                                          }                                                                      
                                                                      } 
                                                                      if(enlistQWrapper.qNum == 4){
                                                                          if(productTestRegObj.Enlistment_Answer_4__c != null){
                                                                              if(productTestRegObj.Enlistment_Answer_4__c.contains('\n')){
                                                                                  List<String> listAnswers = productTestRegObj.Enlistment_Answer_4__c.split('\n');
                                                                                  for(String str : listAnswers ){
                                                                                      if(setEligibleAnswers.contains(str.trim())){
                                                                                          isMatched4 = true;
                                                                                          break;
                                                                                      }else{
                                                                                          isMatched4 = false;
                                                                                      }
                                                                                  }
                                                                              }else{
                                                                                  if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_4__c.trim())){
                                                                                      isMatched4 = true;
                                                                                  }else{
                                                                                      isMatched4 = false;
                                                                                  }
                                                                              } 
                                                                          }else{                                    
                                                                              isMatched4 = false;
                                                                          }                                                                      
                                                                      }
                                                                      if(enlistQWrapper.qNum == 5){
                                                                          if(productTestRegObj.Enlistment_Answer_5__c != null){
                                                                              if(productTestRegObj.Enlistment_Answer_5__c.contains('\n')){
                                                                                  List<String> listAnswers = productTestRegObj.Enlistment_Answer_5__c.split('\n');
                                                                                  for(String str : listAnswers ){
                                                                                      if(setEligibleAnswers.contains(str.trim())){
                                                                                          isMatched5 = true;
                                                                                          break;
                                                                                      }else{
                                                                                          isMatched5 = false;
                                                                                      }
                                                                                  }
                                                                              }else{
                                                                                  if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_5__c.trim())){
                                                                                      isMatched5 = true;
                                                                                  }else{
                                                                                      isMatched5 = false;
                                                                                  }
                                                                              } 
                                                                          }else{
                                                                              isMatched5 = false;
                                                                          }                                                                      
                                                                      }  
                                                                      if(enlistQWrapper.qNum == 6 ){
                                                                          if(productTestRegObj.Enlistment_Answer_6__c != null){
                                                                              if(productTestRegObj.Enlistment_Answer_6__c.contains('\n')){
                                                                                  List<String> listAnswers = productTestRegObj.Enlistment_Answer_6__c.split('\n');
                                                                                  for(String str : listAnswers ){
                                                                                      if(setEligibleAnswers.contains(str.trim())){
                                                                                          isMatched6 = true;
                                                                                          break;
                                                                                      }else{
                                                                                          isMatched6 = false;
                                                                                      }
                                                                                  }
                                                                              }else{
                                                                                  if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_6__c.trim())){
                                                                                      isMatched6 = true;
                                                                                  }else{
                                                                                      isMatched6 = false;
                                                                                  }
                                                                              }
                                                                          }else{
                                                                              isMatched6 = false;
                                                                          }                                                                       
                                                                      }
                                                                      if(enlistQWrapper.qNum == 7){
                                                                          if(productTestRegObj.Enlistment_Answer_7__c != null){                                    
                                                                              if(productTestRegObj.Enlistment_Answer_7__c.contains('\n')){
                                                                                  List<String> listAnswers = productTestRegObj.Enlistment_Answer_7__c.split('\n');
                                                                                  for(String str : listAnswers ){
                                                                                      if(setEligibleAnswers.contains(str.trim())){
                                                                                          isMatched7 = true;
                                                                                          break;
                                                                                      }else{
                                                                                          isMatched7 = false;
                                                                                      }
                                                                                  }
                                                                              }else{
                                                                                  if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_7__c.trim())){
                                                                                      isMatched7 = true;
                                                                                  }else{
                                                                                      isMatched7 = false;
                                                                                  }
                                                                              }
                                                                          }else{
                                                                              isMatched7 = false;
                                                                          }                                                                       
                                                                      } 
                                                                      if(enlistQWrapper.qNum == 8){
                                                                          if(productTestRegObj.Enlistment_Answer_8__c != null){
                                                                              if(productTestRegObj.Enlistment_Answer_8__c.contains('\n')){
                                                                                  List<String> listAnswers = productTestRegObj.Enlistment_Answer_8__c.split('\n');
                                                                                  for(String str : listAnswers ){
                                                                                      if(setEligibleAnswers.contains(str.trim())){
                                                                                          isMatched8 = true;
                                                                                          break;
                                                                                      }else{
                                                                                          isMatched8 = false;
                                                                                      }
                                                                                  }
                                                                              }else{
                                                                                  if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_8__c.trim())){
                                                                                      isMatched8 = true;
                                                                                  }else{
                                                                                      isMatched8 = false;                                        
                                                                                  }
                                                                              } 
                                                                          }else{
                                                                              isMatched8 = false;      
                                                                          }                                                                      
                                                                      } 
                                                                      if(enlistQWrapper.qNum == 9){
                                                                          if(productTestRegObj.Enlistment_Answer_9__c != null){
                                                                              if(productTestRegObj.Enlistment_Answer_9__c.contains('\n')){
                                                                                  List<String> listAnswers = productTestRegObj.Enlistment_Answer_9__c.split('\n');
                                                                                  for(String str : listAnswers ){
                                                                                      if(setEligibleAnswers.contains(str.trim())){
                                                                                          isMatched4 = true;
                                                                                          break;
                                                                                      }else{
                                                                                          isMatched4 = false;
                                                                                      }
                                                                                  }
                                                                              }else{
                                                                                  if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_9__c.trim())){
                                                                                      isMatched9 = true;
                                                                                  }else{
                                                                                      isMatched9 = false;
                                                                                  }
                                                                              } 
                                                                          }else{                                    
                                                                              isMatched9 = false;
                                                                          }                                                                      
                                                                      }
                                                                      if(enlistQWrapper.qNum == 10){
                                                                          if(productTestRegObj.Enlistment_Answer_10__c != null){
                                                                              if(productTestRegObj.Enlistment_Answer_10__c.contains('\n')){
                                                                                  List<String> listAnswers = productTestRegObj.Enlistment_Answer_10__c.split('\n');
                                                                                  for(String str : listAnswers ){
                                                                                      if(setEligibleAnswers.contains(str.trim())){
                                                                                          isMatched5 = true;
                                                                                          break;
                                                                                      }else{
                                                                                          isMatched5 = false;
                                                                                      }
                                                                                  }
                                                                              }else{
                                                                                  if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_10__c.trim())){
                                                                                      isMatched10 = true;
                                                                                  }else{
                                                                                      isMatched10 = false;
                                                                                  }
                                                                              } 
                                                                          }else{
                                                                              isMatched10 = false;
                                                                          }                                                                      
                                                                      }                       
                                                                  }
                                                              }
                                                              //end
                                                          }
                                                          //Changes for US230541 
                                                          if(isMatched1 == false || isMatched2 == false || isMatched3 == false || isMatched4 == false|| isMatched5 == false){
                                                              productTestRegObj.Status__c = 'Rejected';
                                                              productTestRegObj.Auto_Rejected__c = true;
                                                          }
                                                      }
                                                      //Janrain record update for mobile
                                                      //update address in sf and contact in janrain 
                                                      //user_Profile.accountId;
                                                      system.debug('***userProfileInfo.lastName:'+Lastname);
                                                      
                                                      JSONGenerator genAccount = JSON.createGenerator(true);
                                                      genAccount.writeStartObject();
                                                      boolean updatetrue =false;
                                                      if((userProfileInfo.lastName=='' || userProfileInfo.lastName==null)&& Lastname!=null && Lastname!=System.Label.B2C_PTP_LastNameUnavailable)
                                                      {
                                                          userProfileInfo.lastName=Lastname;
                                                          updatetrue=true;
                                                      }
                                                      if((userProfileInfo.firstName=='' || userProfileInfo.firstName==null)&& Firstname!=null && Firstname!=System.Label.B2C_PTP_FirstnameUnavailable)
                                                      {
                                                          userProfileInfo.firstName=Firstname;
                                                          updatetrue=true;
                                                      }
                                                      if(updatetrue)
                                                      {
                                                          boolean response = B2C_PTP_UserProfileController.update_JanrainInfoMethod(JSON.serialize(userProfileInfo),strLocale);
                                                          if(response==true)
                                                          {
                                                              if(Firstname!=null && Firstname!='')
                                                              {
                                                                  genAccount.writeStringField('firstName',Firstname);
                                                              }
                                                              
                                                              if(Lastname!=null && Lastname!='')
                                                              {
                                                                  genAccount.writeStringField('lastName',Lastname );  
                                                              }
                                                              
                                                          }
                                                      }       
                                                      
                                                      system.debug('***userProfileInfo.countryCode:'+userProfileInfo.countryCode);
                                                      String sfMobile = '+' + mobcountryValue + mobValue;
                                                      genAccount.writeStringField('PersonMobilePhone',sfMobile );
                                                      if(strLocale == 'en_US'){
                                                          genAccount.writeStringField('ShippingStreet',houseNumValue +' '+streetValue );
                                                          genAccount.writeStringField('PTP_State_code__c',stateValue );
                                                          productTestRegObj.ShippingStreet__c=houseNumValue +' '+streetValue;
                                                      }else{
                                                          genAccount.writeStringField('ShippingStreet',streetValue +','+houseNumValue );
                                                          productTestRegObj.ShippingStreet__c=streetValue +','+houseNumValue;
                                                          
                                                      }//genAccount.writeStringField('Other_Phone_Ext__pc',mobcountryValue );
                                                     productTestRegObj.ShippingCity__c= cityValue;
                                                     productTestRegObj.ShippingPostalCode__c=zipValue;
                                                      genAccount.writeStringField('ShippingCity',cityValue );                
                                                      genAccount.writeStringField('ShippingPostalCode',zipValue );
                                                    /*  if(userProfileInfo.invitationEmail == False)
                                                      {
                                                          genAccount.writeBooleanField('Sent_PTP_Invitation_Email__c',invitationOptIn);
                                                      }*/
                                                      B2C_PTP_CountryStateCombination__c countryState = B2C_PTP_CountryStateCombination__c.getValues(userProfileInfo.countryCode);
                                                      if(countryState != null && countryState.IsStateEnabled__c == true){
                                                          genAccount.writeStringField('ShippingStateCode',stateValue);
                                                           productTestRegObj.ShippingStateCode__c= stateValue;
                                                      } 
                                                      else{
                                                          genAccount.writeStringField('ShippingStateCode','');
                                                           productTestRegObj.ShippingStateCode__c='';
                                                      }
                                                      genAccount.writeStringField('ShippingCountryCode',countryValue);   
                                                      productTestRegObj.ShippingCountryCode__c=countryValue; 
                                                     if(stateValue!=null && stateValue!='')
                                                        {
                                                           List<Country_State_Mapping__mdt> csmap=[SELECT MasterLabel FROM Country_State_Mapping__mdt where Country_Code__c=:countryValue and State_Code__c=:stateValue limit 1];
                                                          if(csmap[0].MasterLabel!=null && csmap[0].MasterLabel!='')
                                                           productTestRegObj.ShippingState__c=csmap[0].MasterLabel;
                                                        }
                                                     if(countryValue!=null && countryValue!='')
                                                        {   
                                                            productTestRegObj.ShippingCountry__c=getNamefromISVCode('ShippingCountryCode','Account',countryValue);  
                                                        }                    
                                                      // genAccount.writeStringField('ShippingCountryCode',userProfileInfo.countryCode);             
                                                      //Stop Adding Fields here
                                                      genAccount.writeEndObject();
                                                      String strBodyAccount = genAccount.getAsString();
                                                      String janrainPhone = mobcountryValue + '-' + mobValue ;                
                                                      system.debug('****janrainPhone :'+janrainPhone );
                                                      returnStaus = sfAccountUpdate(strBodyAccount,personAccountId,strPatchEndPoint,userProfileInfo.strUUID,janrainPhone,strLocale,streetValue,houseNumValue,cityValue,zipValue,countryValue);                   
                                                      
                                                      if(strLocale != 'ru_RU'){
                                                          updateJanrainPhone(userProfileInfo.strUUID,janrainPhone,strLocale);
                                                      }
                                                      
                                                      system.debug('***returnStaus  in Submit Enlistment'+returnStaus );                
                                                      if(returnStaus == System.Label.B2C_PTP_AddressUpdated){
                                                          //if account is blacklisted, PTR status should be rejected      
                                                          if(isBlacklisted == true){   
                                                              productTestRegObj.Status__c = 'Rejected';       
                                                              productTestRegObj.Blacklisted__c = true;
                                                              productTestRegObj.Auto_Rejected__c = true;
                                                              
                                                          }
                                                          insert productTestRegObj;
                                                          if(productTestRegObj.Status__c == 'Rejected'){
                                                              returnStaus = 'Unfortunately you have not been selected for the test';
                                                          }else{
                                                              system.debug('cuID'+cuID);
                                                              if(cuID != null)
                                                              {
                                                                  Product_Test_Campaign_User__c campaignUser=   [select id,Product_Test__r.Locale__c,Product_Test__c,PTP_Registered_User__c, Status__c from Product_Test_Campaign_User__c where id =: cuID];
                                                                  If(campaignUser.Status__c == 'Pending Confirmation')
                                                                  {
                                                                      campaignUser.Status__c = 'Accepted';
                                                                      update campaignUser;
                                                                  }
                                                                  
                                                                  
                                                              }
                                                              returnStaus = 'Enlistment creation is successfull';
                                                          }
                                                      }      
                                                      
                                                      /*    else if(returnStaus == 'You are not allowed to select this state. Please select a valid state for this country.'){      
returnStaus = 'You are not allowed to select this state. Please select a valid state for this country.';
} */
                                                      
                                                  }
                                                  system.debug('-----> returnStaus try '+returnStaus );
                                                  
                                                  return returnStaus ;
                                              }catch(Exception exc){
                                                  returnStaus = exc.getMessage();
                                                  if(returnStaus.contains(System.Label.B2C_PTP_EnlistTwiceError))
                                                  {
                                                      returnStaus = System.Label.B2C_PTP_EnlistTwiceError;
                                                  }
                                                  system.debug('-----> returnStaus catch'+returnStaus ); 
                                              }
                                              return returnStaus ;
                                          }
    
    /*

@Description : This method is used to submit answer records.

*/
    //Method modified for User Story: 227809 PDLM - Questionnaire batches
    @AuraEnabled
    Public Static string submitAnswers(String Questionwrapper,String ProductTestid, String quesBatch)
    {
        try{
            system.debug('Question List is--->'+Questionwrapper);
            string flip='false';
            List<QuestionsWrapper> QuestionwrapperList = (List<QuestionsWrapper>)JSON.deserialize(Questionwrapper,List<QuestionsWrapper>.class);
            List<Answer__c> LstAnswer = new List<Answer__c>();
            //Map<Id,Answer__c> MapofQandA = new Map<Id,Answer__c>();
            //List<Answer__c> ExistingAnswers = [Select Id,Question__c,Answers__c,Product_Test__c,Createdby.Id from Answer__c where Product_Test__c=:ProductTestid and CreatedBy.Id=:Userinfo.getUserId()];
            User ualias = [Select Id,ContactId,name from User where Id=:userinfo.getUserId()];
            //'Philips Product Tester Program Site Guest User'
            if(ualias.name == System.Label.B2C_PTP_GuestUserName){
                // return 'You are not allowed to submit';
                return 'Not completed';
                
            }
            
            List<Contact> conalias = [Select Id,AccountId from Contact where Id=:ualias.ContactId];
            Product_Test_Registration__c registration = [Select Id,Return_Product_Reminder_Count__c,email__c,Temporary_Philips_Review_Submitted__c,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c,Number_of_Reviews_Left__c from Product_Test_Registration__c where Product_Test__c =:ProductTestid and Person_Account__c =: conalias[0].AccountId and Status__c!='Draft'];//US
            /* for(Answer__c ans : ExistingAnswers)
{
MapofQandA.put(ans.Question__c,ans);

}*/
            for(QuestionsWrapper enlistQWrapper : QuestionwrapperList )
            {
                system.debug('Inside');
                // Answer__c ans = new Answer__c();
                Answer__c ans1 = new Answer__c();
                system.debug('enlistQWrapper question'+ enlistQWrapper.strQuestion);
                system.debug('enlistQWrapper answer'+ enlistQWrapper.strTextVal);
                if(( string.isNotEmpty(enlistQWrapper.strTextVal) && enlistQWrapper.strTextVal != null && enlistQWrapper.strTextVal != System.Label.B2C_PTP_PleaseSelectOption) || enlistQWrapper.strTypeOfQuestion == 'Multiple Response')
                {
                    system.debug('enlistQWrapper question'+ enlistQWrapper.strQuestion);
                    //  ans = MapofQandA.get(enlistQWrapper.QuestionId);
                    
                    ans1.Email__c = registration.Email__c;
                    ans1.Product_Test__c=ProductTestid;
                    ans1.Product_Test_Registration__c=registration.id;
                    ans1.Question__c=enlistQWrapper.QuestionId;
                    if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response')
                    {
                        ans1.Answers__c=enlistQWrapper.strTextVal;
                    }
                    else
                    {
                        if(enlistQWrapper.listofOptions != null)
                        {
                            string MultAns = getOptionString(enlistQWrapper.listofOptions);
                            if( string.isEmpty(MultAns) || MultAns == null ){
                                return 'Not completed';
                            }
                            else{
                                ans1.Answers__c = MultAns;
                            }
                        }
                    }
                    LstAnswer.add(ans1);
                    
                    
                }
                else{
                    return 'Not completed';
                }
                system.debug('Inside'+LstAnswer);
            }
            Upsert LstAnswer;
            
            Product_Test__c pt =[Select Id,Allow_More_PDLM_Question__c,RecordTypeId,PDLM_Return_Product__c From Product_Test__c  where id =: ProductTestid];   
            //RecordType  ptRecordType=   [SELECT Name FROM RecordType where id =: pt.RecordTypeId Limit 1 ];   
            if(quesBatch == 'submitbutton')
            {
                registration.Response_Submitted__c =True;
            }
            else if(quesBatch == 'submitbutton2')
            {
                if(registration.Response_Submitted__c == true)
                {
                    registration.Response_Submitted__c =True;
                }
                registration.Response_Submitted_2__c =True;
            } 
            else if(quesBatch == 'submitbutton3')
            {
                if(registration.Response_Submitted__c == true)
                {
                    registration.Response_Submitted__c =True;
                }
                if(registration.Response_Submitted__c == true)
                {
                    registration.Response_Submitted_2__c =True;
                }
                registration.Response_Submitted_3__c =True;
            }
            List<Answer__c> lstAns = [Select Id,Question__c from Answer__c where Product_Test__c=:ProductTestId AND CreatedBy.Id=:Userinfo.getUserId()];
            
            List<Questionnaire__c> LstQuestions = [Select Id from Questionnaire__c where Product_Test_ID__c=:ProductTestId];
            boolean QuestionNOTComp = false;
            for(Questionnaire__c ques : LstQuestions){
                boolean AnsFlag = false;
                for(Answer__c ans : lstAns){
                    if(ans.Question__c == ques.id)
                        AnsFlag = true;
                }
                if(!AnsFlag){
                    QuestionNOTComp = true;
                }
            }
            
            if(registration.Number_of_Reviews_Left__c == 0 && QuestionNOTComp == false)
            {
                List<PTP_Voucher__c> vouchr = [Select PTP_Voucher_Code__c from PTP_Voucher__c where Voucher_Used__c =: false AND Product_Test__c =: ProductTestId And Voucher_For__c ='Approved' limit 1];
                if(pt.Allow_More_PDLM_Question__c ==  false)
                {
                    flip='true';
                    if(pt.PDLM_Return_Product__c)
                    {
                        registration.Status__c = 'Return Product';
                        if(registration.Return_Product_Reminder_Count__c == null)
                            registration.Return_Product_Reminder_Count__c = 1;
                    }
                    else
                    {
                        registration.Status__c = 'Closed';
                    }
                    
                    if(vouchr.size() > 0)
                    {
                        registration.PTP_Hybris_Voucher_Code__c = vouchr[0].PTP_Voucher_Code__c;
                        registration.Voucher_Assigned__c = true;
                        vouchr[0].Voucher_Used__c = true;
                        update vouchr[0];
                    }
                }
            }
            else if(registration.Philips_Review_Submitted__c == true && QuestionNOTComp == false)
            {
                List<PTP_Voucher__c> vouchr = [Select PTP_Voucher_Code__c from PTP_Voucher__c where Voucher_Used__c =: false AND Product_Test__c =: ProductTestId And Voucher_For__c ='Approved' limit 1];
                if(pt.Allow_More_PDLM_Question__c ==  false)
                {
                    flip='true';
                    if(pt.PDLM_Return_Product__c)
                    {
                        registration.Status__c = 'Return Product';
                        if(registration.Return_Product_Reminder_Count__c == null)
                            registration.Return_Product_Reminder_Count__c = 1;
                    }
                    else
                    {
                        registration.Status__c = 'Closed';
                    }
                    
                    if(vouchr.size() > 0)
                    {
                        registration.PTP_Hybris_Voucher_Code__c = vouchr[0].PTP_Voucher_Code__c;
                        registration.Voucher_Assigned__c = true;
                        vouchr[0].Voucher_Used__c = true;
                        update vouchr[0];
                    }
                }
            }
            
            Update registration;
            return flip;
        }
        catch(Exception exc){ string strMessage = exc.getMessage() +'line:'+exc.getLineNumber() ;            
                             return strMessage ;
                            }
    }
    
    public class ErrorWrapper{
        @AuraEnabled
        public String message;
        @AuraEnabled
        public String errorCode;
        @AuraEnabled
        public String[] fields;
    }
    
    
    public static String sfAccountUpdate(String strBody,Id accId, String strPatchEndPoint,String strUUID,String strPhone,String strLocale,String streetValue,String houseNumValue,String cityValue,String zipValue,String countryValue)
    {
        String strMessage;
        String strMessageRussia;
        
        
        try{
            if(strLocale == 'ru_RU'){
                strMessageRussia = updateJanrainPhoneRussia(strUUID, strPhone, strLocale, streetValue, houseNumValue, cityValue, zipValue, countryValue);
                if(strMessageRussia == 'fail'){
                    strMessage = 'System.Label.B2C_PTP_AddressUpdated';
                    
                }
            }
            if(strMessage == null){
                B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting();
                String strPatchUserName, strPatchPwd;
                if(janrainSetting != null){
                    strPatchUserName = janrainSetting.B2C_PTP_PatchIntegrationUserName__c;
                    system.debug('***strPatchUserName:'+strPatchUserName);
                    strPatchPwd = janrainSetting.B2C_PTP_PatchIntegrationUserPwd__c;
                    system.debug('***strPatchPwd:'+strPatchPwd);
                    
                }
                ErrorWrapper response;
                Http h1 = new Http();
                HttpRequest req1 = new HttpRequest();
                req1.setHeader('Authorization', 'OAuth ' + LightningLoginFormController.loginIntegrationUser(strPatchUserName ,strPatchPwd));
                req1.setHeader('Content-Type', 'application/json');
                system.debug('***strPatchEndPoint:'+strPatchEndPoint);
                system.debug('***accId:'+accId);
                req1.setEndpoint(strPatchEndPoint+'Account/'+accId+'?_HttpMethod=PATCH');
                req1.setBody(strBody);
                system.debug('****strBody:'+strBody);
                req1.setMethod('POST');
                HttpResponse res1 = h1.send(req1); 
                String strResponse = res1.getBody();
                system.debug('***strResponse :'+strResponse );
                if(strResponse == ''){      
                    strMessage = System.Label.B2C_PTP_AddressUpdated; 
                    system.debug('-----> In If strMessage  '+strMessage );         
                }   
                
            }
            
            /*   else{
strResponse = strResponse.substring(1,strResponse.length()-1);
response = (ErrorWrapper)JSON.deserialize(strResponse,ErrorWrapper.class);
system.debug('***Error Response is--->'+response );
String exceptionString = 'FIELD_INTEGRITY_EXCEPTION'; 
Boolean result = false;
if(response != null && response.errorCode!= null){
String  strErrorMessage = response.errorCode;
If(exceptionString.equals(strErrorMessage)){
result = true;
strMessage = 'You are not allowed to select this state. Please select a valid state for this country.';
}          
}
} */
            return strMessage ;
        }
        catch(Exception exc){ strMessage = exc.getMessage();            
                             return strMessage ;
                            }
        
    }
    /**
* @description : This method is responsible to return the string fron optionsWrapper based on wrapper list.
* @param       : List<OptionsWrapper> listofOptions      : List of OptionsWrapper
* @return      : String of options
*/
    
    public static String getOptionString(List<OptionsWrapper> listofOptions){
        String strOptionsString;
        for(Integer i=0; i< listofOptions.size(); i++){            
            if(listofOptions[i].optionVal == true){
                if(strOptionsString ==null){
                    strOptionsString = listofOptions[i].strOption;
                }else{
                    strOptionsString += '\n'+listofOptions[i].strOption ;
                }
            }
        }
        if(strOptionsString != null)
            strOptionsString = strOptionsString.trim();
        return strOptionsString;    
    }
    
    /**
* @description : This method is responsible to get Janrain User Information.
* @return      : Returns the Jan Rain user response.
*/
    
    
    @AuraEnabled
    public static B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation getJanrainUserInfo(String strUUID, String strlocale,String strfle){    
        B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation userInfo = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,strlocale,strfle.remove(' '));
        return userInfo;        
    }
    //UDIEnlist
/*    @AuraEnabled
    public Static String checkEnlistTwiceUDI(String strUUID, String strTestId ){
        system.debug('^^^^^***'+strTestId);
        String isEnlistedTwice = 'false';
        Account accObj = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID);
        System.debug('  accObj   '+accObj);
        List<Product_Test_Registration__c> listEnlistments = [SELECT Id FROM Product_Test_Registration__c 
                                                              WHERE Person_Account__c =: accObj.Id AND Person_Account__r.UUID__c =: strUUID
                                                              AND (Product_Test__c =: strTestId OR Product_Test__r.Product_Test_Number__c =: strTestId)];
        if(listEnlistments != null && !listEnlistments.isEmpty()){          
            isEnlistedTwice = 'true';
        }
        //code changes done to clear the user fields page name and product test id populated during login enlist flow
        clearPageRedirectionInfo();
        
        return isEnlistedTwice;
    }*/
    
    
    
    //UDIEnlist
  /*  @AuraEnabled
    public static B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation getAccountInformationforEnlistment(String strUUID, String strlocale){
        Account searchedAccount;  
        String countryCode,accountId,permiGranted,firstName,lastName,salutation,street,houseNumber,city,state,zip,country,mobile,emailAddress,receiveMarketingEmail,phoneCode,stateCode;
        Boolean perGranted,isBlacklisted,invitationEmail;    
        List<User> listUser = [SELECT Email,FederationIdentifier,UserType,User.ContactId FROM User WHERE
                               Id=: UserInfo.getUserId() AND FederationIdentifier =:strUUID AND UserType = 'CspLitePortal' Limit 1];
        
        if(listUser != null && !listUser.isEmpty()){
            List<Account> listAccount = [SELECT Id,FirstName,PTP_Blacklisted__c,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,
                                         ShippingCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,B2C_PTP_State_Province__c,
                                         ShippingState,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,
                                         Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,
                                         OwnerId,PersonMailingCountryCode,ShippingCountryCode,Sent_PTP_Invitation_Email__c,B2C_PTP_PhoneNumber__c
                                         FROM Account
                                         WHERE PersonContactId =:listUser[0].ContactId];
            system.debug('***listAccount'+listAccount);
            if(listAccount != null && !listAccount.isEmpty()){
                searchedAccount = listAccount[0];
                system.debug('***searchedAccount '+searchedAccount );
            }                               
        }
        else{
            searchedAccount = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID);
        }
        if(searchedAccount != null){ 
            system.debug('***65');
            if(searchedAccount.ShippingStreet != null && searchedAccount.ShippingStreet.contains(',')){
                String[] streetArray = searchedAccount.ShippingStreet.Split(',');
                if(streetArray != null && streetArray.size() > 0){
                    street = streetArray[0];
                    if(streetArray.size() > 1)
                        houseNumber = streetArray[1];
                }
            }else if(searchedAccount.ShippingStreet != null){
                street = searchedAccount.ShippingStreet;
            }
            
            if(searchedAccount.ShippingCity!= null){
                city = searchedAccount.ShippingCity;
            }
            if(searchedAccount.ShippingStateCode != null){
                state= searchedAccount.ShippingStateCode;
            }
            if(searchedAccount.ShippingPostalCode!= null){
                zip= searchedAccount.ShippingPostalCode;
            }
            if(searchedAccount.ShippingCountryCode!= null){
                countryCode = searchedAccount.ShippingCountryCode;
            }
            if(searchedAccount.ShippingCountry!= null){
                country = searchedAccount.ShippingCountry;
            }
            if(searchedAccount.Id!= null){
                accountId = searchedAccount.Id;
            }
            if(searchedAccount.Other_Phone_Ext__pc!= null){
                phoneCode = searchedAccount.Other_Phone_Ext__pc;
            }
            if(searchedAccount.FirstName != null){
                firstName = searchedAccount.FirstName;
            }
            if(searchedAccount.LastName != null){
                lastName = searchedAccount.LastName;
            } 
            if(searchedAccount.Salutation != null){
                salutation = searchedAccount.Salutation;
            }    
            if(searchedAccount.B2C_PTP_PhoneNumber__c != null){
                mobile = searchedAccount.B2C_PTP_PhoneNumber__c;
            }    
            if(searchedAccount.Permission_Granted__c != null){
                permiGranted = searchedAccount.Permission_Granted__c;
                if(permiGranted == 'Opt In')
                    perGranted = true;
                else
                    perGranted = false;  
            }    
            if(searchedAccount.personemail != null){
                emailAddress = searchedAccount.personemail;
            }    
            isBlacklisted = searchedAccount.PTP_Blacklisted__c;
            invitationEmail = searchedAccount.Sent_PTP_Invitation_Email__c;
        }
        
        List<B2C_PTP_CountryStateCombination__c>  listStateEnabled=  B2C_PTP_CountryStateCombination__c.getAll().values();    
        
        List<B2C_PTP_ContactSupportController.SelectOptionsWrapper> listCountry = new List<B2C_PTP_ContactSupportController.SelectOptionsWrapper>();
        listCountry.add(new B2C_PTP_ContactSupportController.SelectOptionsWrapper(country , country ));
        for ( PicklistEntry entry : Schema.getGlobalDescribe().get( 'Account').getDescribe().fields.getMap().get( 'PersonOtherCountryCode').getDescribe().getPicklistValues() ) {
            if(entry.getValue() != 'Problem' &&  entry.getValue() != 'Feature Request' && entry.getValue() != 'Question'){
                listCountry.add( new B2C_PTP_ContactSupportController.SelectOptionsWrapper( entry.getValue(), entry.getLabel() ) );
            }
        }
        
        B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation userProfileInfo = new B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation(countryCode,accountId,strUUID,firstName,lastName, salutation, street,
                                                                                                                                                        houseNumber,city,state,zip, country,listCountry,
                                                                                                                                                        mobile,perGranted,emailAddress,phoneCode,listStateEnabled,isBlacklisted,invitationEmail);
        
        return userProfileInfo;
    }*/
    
    
    /**
* @description : This is a wrapper class that holds wrapper response  from results wrapper
* 
*/
    
    public class B2C_PTP_JanrainUserInfoResponse{        
        public results[] results;
    }
    
    /**
* @description : This is a wrapper class that holds Address address ,mobile, zip,country from JanRain
* 
*/
    
    public class primaryAddress{            
        public String address1;            
        public String mobile;            
        public String zip;            
        public String country;
        
        public primaryAddress(String primaryAddress1,String primaryMobile, 
                              String primaryZip,String primaryCountry){
                                  this.address1 = primaryAddress1;
                                  this.mobile = primaryMobile;
                                  this.zip = primaryZip;
                                  this.country = primaryCountry;
                              }
    }
    
    /**
* @description : This is a wrapper class that holds address, name and email from JanRain
* 
*/
    
    public class results{
        public String familyName;        
        public String givenName;        
        public String email;
        public primaryAddress primaryAddress;
        
        public results(String familyNameResult,String givenNameResult,
                       String emailResult, primaryAddress primaryAddressResult){
                           this.familyName = familyNameResult;
                           this.givenName= givenNameResult;
                           this.email= emailResult;
                           this.primaryAddress= primaryAddressResult;
                       }
        
    }
    
    /**
* @description : This is a wrapper class that holds the user response from JanRain
* 
*/
    
    public class B2C_PTP_UserInfoResponse{
        @AuraEnabled
        public String userName;
        @AuraEnabled
        public String userEmail;
        @AuraEnabled
        public String userAddress;
        @AuraEnabled
        public String userZipCode;
        @AuraEnabled
        public String userMobile;
        @AuraEnabled
        public String userCountry;
        
        public B2C_PTP_UserInfoResponse(String familyName, String givenName, String email, String address1,
                                        String zip,String mobile, String country){
                                            this.userName = givenName + '  ' + familyName;
                                            this.userEmail = email;
                                            this.userAddress = address1;
                                            this.userZipCode = zip;
                                            this.userMobile = mobile;
                                            this.userCountry = country;
                                        }
    }
    /// US225511 code ended    
    /**
* @description : This method is used to update the PTR record with user entered Review link
* 
*/
    @AuraEnabled
    Public Static Boolean getPTRupdate(String PTId, String philipsReview, Integer PlatformNumber)
    {
        User useralias = [Select Id,Contact.AccountId from User where Id=:userinfo.getUserId()];
        Boolean flip=False;
        Product_Test_Registration__c PTR = [Select Id,Return_Product_Reminder_Count__c ,Temporary_Philips_Review_Submitted__c,Name,Response_Submitted__c,Number_of_Reviews_Left__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c, 
                                            Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,
                                            Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c  from Product_Test_Registration__c where Product_Test__c=:PTId and Person_Account__c=:useralias.Contact.AccountId and Status__c!='Draft'];//US 
        // US625379
        /*   if(PlatformNumber == 1 && philipsReview == 'true') {
PTR.Temporary_Philips_Review_Submitted__c = true;
}*/
        if(PlatformNumber == 2) {
            PTR.Review_2__c = 'True';
            PTR.Review_2_Submitted__c= true;
        }
        if(PlatformNumber==3)
        {
            PTR.Review_3__c = 'True';
            PTR.Review_3_Submitted__c= true;
        }
        if(PlatformNumber==4)
        {
            PTR.Review_4__c = 'True';
            PTR.Review_4_Submitted__c= true;
        }
        if(PlatformNumber==5)
        {
            PTR.Review_5__c = 'True';
            PTR.Review_5_Submitted__c= true;
        }
        if(PlatformNumber==6)
        {
            PTR.Review_6__c = 'True';
            PTR.Review_6_Submitted__c= true;
        }
        if(PlatformNumber==7)
        {
            PTR.Review_7__c = 'True';
            PTR.Review_7_Submitted__c= true;
        }
        if(PlatformNumber==8)
        {
            PTR.Review_8__c = 'True';
            PTR.Review_8_Submitted__c= true;
        }
        if(PlatformNumber==9)
        {
            PTR.Review_9__c = 'True';
            PTR.Review_9_Submitted__c= true;
        }
        if(PlatformNumber==10)
        {
            PTR.Review_10__c = 'True';
            PTR.Review_10_Submitted__c= true;
        }
        
        Update PTR;
        Product_Test_Registration__c PTR1 = [Select Id,Temporary_Philips_Review_Submitted__c,Philips_Review_Submitted__c,Response_Submitted__c,Product_Test__c,Number_of_Reviews_Left__c,Name,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c from Product_Test_Registration__c where Product_Test__c=:PTId and Person_Account__c=:useralias.Contact.AccountId and Status__c!='Draft'];
        system.debug('^^^^^'+PTR1);
        
        List<Questionnaire__c> LstQuestion = [Select Id,Product_Test_ID__c from Questionnaire__c where Product_Test_ID__c=:PTR1.Product_Test__c];
        Product_Test__c pt = [SELECT Id,RecordTypeId,Allow_More_PDLM_Question__c,PDLM_Return_Product__c FROM Product_Test__c where id =: PTR1.Product_Test__c Limit 1 ];
        //RecordType  ptRecordType=   [SELECT Name FROM RecordType where id =: pt.RecordTypeId Limit 1 ];
        List<PTP_Voucher__c> vouchr = [Select PTP_Voucher_Code__c from PTP_Voucher__c where Voucher_Used__c =: false AND Product_Test__c =: PTR1.Product_Test__c And Voucher_For__c ='Approved' limit 1];
        if(LstQuestion.size()==0)
        {
            if(ptr1.Number_of_Reviews_Left__c==0 && pt.Allow_More_PDLM_Question__c == false)
            {
                flip=True;
                if(pt.PDLM_Return_Product__c == true){
                    PTR.Status__c='Return Product';
                    if(PTR.Return_Product_Reminder_Count__c == null)
                        PTR.Return_Product_Reminder_Count__c = 1;
                }
                else{
                    PTR.Status__c='Closed';}
                if(vouchr.size() == 1)
                {
                    PTR.PTP_Hybris_Voucher_Code__c = vouchr[0].PTP_Voucher_Code__c;
                    PTR.Voucher_Assigned__c = true;
                }
                Update PTR;
                if(vouchr.size() == 1)
                {
                    vouchr[0].Voucher_Used__c = true;
                    update vouchr[0];
                }
            }
            
            else if(ptr1.Number_of_Reviews_Left__c==1 && ptr1.Philips_Review_Submitted__c == true && PTR1.Review_1__c == null)
            {
                flip=True;
                if(pt.PDLM_Return_Product__c == true){
                    PTR.Status__c='Return Product';
                    if(PTR.Return_Product_Reminder_Count__c == null)
                        PTR.Return_Product_Reminder_Count__c = 1;
                }
                else{
                    PTR.Status__c='Closed';}
                if(vouchr.size() == 1)
                {
                    PTR.PTP_Hybris_Voucher_Code__c = vouchr[0].PTP_Voucher_Code__c;
                    PTR.Voucher_Assigned__c = true;
                }
                Update PTR;
                if(vouchr.size() == 1)
                {
                    vouchr[0].Voucher_Used__c = true;
                    update vouchr[0];
                }
            }
        }
        else
        {
            List<Answer__c> lstAns = [Select Id,Question__c from Answer__c where Product_Test__c=:PTR1.Product_Test__c AND CreatedBy.Id=:Userinfo.getUserId()];
            boolean QuestionNOTComp = false;
            for(Questionnaire__c ques : LstQuestion){
                boolean AnsFlag = false;
                for(Answer__c ans : lstAns){
                    if(ans.Question__c == ques.id)
                        AnsFlag = true;
                }
                if(!AnsFlag){
                    QuestionNOTComp = true;
                }
            }
            if(ptr1.Number_of_Reviews_Left__c==0 && QuestionNOTComp ==false)
            {
                if(pt.Allow_More_PDLM_Question__c == false)
                {
                    flip=True;
                    if(pt.PDLM_Return_Product__c == true)
                    {
                        PTR.Status__c='Return Product';
                        if(PTR.Return_Product_Reminder_Count__c == null)
                            PTR.Return_Product_Reminder_Count__c = 1;
                    }
                    else
                    {
                        PTR.Status__c = 'Closed';
                    }
                    if(vouchr.size() == 1)
                    {
                        PTR.PTP_Hybris_Voucher_Code__c = vouchr[0].PTP_Voucher_Code__c; 
                        PTR.Voucher_Assigned__c = true;
                    }   
                    update PTR;
                    if(vouchr.size() == 1)
                    {
                        vouchr[0].Voucher_Used__c = true;
                        update vouchr[0];
                    }
                }
            }
            // US625379
            else if(ptr1.Number_of_Reviews_Left__c==1 && ptr1.Philips_Review_Submitted__c == true && PTR1.Review_1__c == null && QuestionNOTComp ==false)
            {
                flip=True;
                if(pt.PDLM_Return_Product__c == true)
                {
                    PTR.Status__c='Return Product';
                    if(PTR.Return_Product_Reminder_Count__c == null)
                        PTR.Return_Product_Reminder_Count__c = 1;
                }
                else
                {
                    PTR.Status__c = 'Closed';
                }
                if(vouchr.size() == 1)
                {
                    PTR.PTP_Hybris_Voucher_Code__c = vouchr[0].PTP_Voucher_Code__c; 
                    PTR.Voucher_Assigned__c = true;
                }   
                update PTR;
                if(vouchr.size() == 1)
                {
                    vouchr[0].Voucher_Used__c = true;
                    update vouchr[0];
                }
            }
        }
        return flip;
    }       
    @AuraEnabled
    public Static String checkAddressValid(String streetVal,String strTestId,String houseNumVal,String cityVal,String stateVal,String zipVal,String countryVal,String mobVal){
        //  Account accObj = B2C_PTP_JanRainRegistration.getValidAccount(strUUID, null); 
        //  System.debug('accObj'+accObj);
        System.debug('+strTestId'+strTestId);
        System.debug('streetVal'+streetVal);
        System.debug('cityVal'+cityVal);
        System.debug('stateVal'+stateVal); 
        System.debug('zipVal'+zipVal);   
        System.debug('countryVal'+countryVal); 
        String street;
        if(countryVal == 'United States' && houseNumVal == ''){
            street = streetVal;  
        }else{
            street = streetVal+','+ houseNumVal;   
        }        
        String isAddressValid = 'false';
        List<Product_Test_Registration__c> listEnlistments = [SELECT Id FROM Product_Test_Registration__c   
                                                              Where (Product_Test__c =: strTestId OR Product_Test__r.Product_Test_Number__c =: strTestId)
                                                              AND Person_Account__r.ShippingStreet =:street  AND Person_Account__r.ShippingCity =: cityVal
                                                              AND Person_Account__r.ShippingPostalCode =:zipVal AND Person_Account__r.ShippingState = :stateVal AND Person_Account__r.ShippingCountry =:countryVal ];
        System.debug('AddressValidation'+listEnlistments);
        if(listEnlistments != null && !listEnlistments.isEmpty()){          
            isAddressValid = 'true';
        }
        return isAddressValid;
    }
    @AuraEnabled
    public Static String checkEnlistTwice(String strUUID, String strTestId,String strFLE ){
        system.debug('^^^^^***'+strTestId);
        String isEnlistedTwice = 'false';
        Account accObj = B2C_PTP_JanRainRegistration.getValidAccount(strUUID, strFLE);
        System.debug('  accObj   '+accObj);
        List<Product_Test_Registration__c> listEnlistments = [SELECT Id FROM Product_Test_Registration__c 
                                                              WHERE Person_Account__c =: accObj.Id AND Person_Account__r.UUID__c =: strUUID AND Person_Account__r.FLE_Key__c=:String.escapeSingleQuotes(strFLE)
                                                              AND (Product_Test__c =: strTestId OR Product_Test__r.Product_Test_Number__c =: strTestId)];
        if(listEnlistments != null && !listEnlistments.isEmpty()){          
            isEnlistedTwice = 'true';
        }
        //code changes done to clear the user fields page name and product test id populated during login enlist flow
        clearPageRedirectionInfo();
        
        return isEnlistedTwice;
    }
    
    @AuraEnabled
    public static void clearPageRedirectionInfo(){
        //code changes done to clear the user fields page name and product test id populated during login Review flow
        List<User> listUser = [SELECT Id,B2C_PTP_PageName__c,B2C_PTP_ProductTestId__c FROM User WHERE Id =: UserInfo.getUserId()
                               AND IsActive = true AND B2C_PTP_PageName__c != null AND B2C_PTP_ProductTestId__c != null AND UserType = 'CspLitePortal' Limit 1];
        if(listUser != null && !listUser.isEmpty()){
            JSONGenerator genSFUser = JSON.createGenerator(true);
            genSFUser.writeStartObject();
            genSFUser.writeStringField('B2C_PTP_PageName__c','');
            genSFUser.writeStringField('B2C_PTP_ProductTestId__c','');
            genSFUser.writeEndObject();
            String strSFUserBody = genSFUser.getAsString();  
            LightningLoginFormController.updateSFUser(strSFUserBody,listUser[0].Id);
        }
    }
    
    @AuraEnabled
    public static void getJanrainAccountDetails(String strUUID, String strLocale){
        String strOwnerId ;
        B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting(); 
        if(janrainSetting != null){
            strOwnerId = janrainSetting.B2C_PTP_Registration_IntUser__c;
        }
        B2C_PTP_UserProfileController.B2C_PTP_JanrainUserProfile janrainUserInfoObj = B2C_PTP_UserProfileController.getUserProfileResponse(strUUID,strlocale);               
        Account searchedAccount; 
        List<User> listUser = [SELECT Email,FederationIdentifier,UserType,User.ContactId FROM User WHERE
                               Id=: UserInfo.getUserId() AND FederationIdentifier =:strUUID AND UserType = 'CspLitePortal' Limit 1];
        
        if(listUser != null && !listUser.isEmpty()){
            List<Account> listAccount = [SELECT Id,FirstName,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,
                                         ShippingCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,B2C_PTP_State_Province__c,
                                         ShippingState,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,
                                         Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,
                                         OwnerId,PersonMailingCountryCode,ShippingCountryCode,PersonOtherStreet,PersonOtherCity,
                                         PersonOtherPostalCode,PersonOtherCountryCode,PTP_Blacklisted__c 
                                         FROM Account
                                         WHERE PersonContactId =: listUser[0].ContactId ];
            if(listAccount != null && !listAccount.isEmpty()){
                searchedAccount = listAccount[0];
            } 
            
            
            //  Account searchedAccount = B2C_PTP_JanRainRegistration.getValidAccount(strUUID,null);
            if(searchedAccount != null){
                LightningLoginFormController.enrichAccount(null,janrainUserInfoObj,searchedAccount,strLocale,strOwnerId);  
            }
        }
    }
    
    @future(callout=true)
    public static void updateJanrainPhone(String strUUID,String strPhone,String strLocale)
    {
        String janrainLocale;
        if(strLocale != null && strLocale.contains('_')){
            janrainLocale = strLocale.replace('_','-');
        }
        B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting();
        String strAccessTokenEndPoint, strEndPointURL , strDirectAccessClientId, strDirectAccessClientSecret, strRegistrationClientId;         
        String strUpdateProfileFlowVersion, strUpdateProfileEndPoint;
        
        if(janrainSetting != null){
            strDirectAccessClientId = janrainSetting.B2C_PTP_DirectAccessClientId__c;
            strDirectAccessClientSecret = janrainSetting.B2C_PTP_DirectAccessClientSecret__c;  
            strRegistrationClientId = janrainSetting.B2C_PTP_Registration_ClientId__c;
            strUpdateProfileFlowVersion = janrainSetting.B2C_PTP_Update_Profile_FlowVersion__c;
            
            strAccessTokenEndPoint = janrainSetting.B2C_PTP_AccessToken_EndPoint__c;
            strUpdateProfileEndPoint = janrainSetting.B2C_PTP_Update_Profile_EndPoint__c;
            
        }
        strAccessTokenEndPoint = strAccessTokenEndPoint + '&uuid='+strUUID+'&client_id='+strDirectAccessClientId+'&client_secret='+strDirectAccessClientSecret;
        Http httpObj = new Http();    
        HttpRequest reqObj = new HttpRequest();
        reqObj.setHeader('Content-Type', 'application/json');
        
        reqObj.setEndpoint(strAccessTokenEndPoint);
        reqObj.setMethod('GET');
        reqObj.setTimeout(50000);
        HttpResponse responseVal = httpObj.send(reqObj);
        String strAccessTokenResponse = responseVal.getBody();   
        
        B2C_PTP_UserProfileController.AccessTokenWrapper accessTokenResponse= (B2C_PTP_UserProfileController.AccessTokenWrapper)JSON.deserialize(strAccessTokenResponse ,B2C_PTP_UserProfileController.AccessTokenWrapper.class);
        String strAccessToken = accessTokenResponse.accessToken;
        
        Http h = new Http();    
        HttpRequest req = new HttpRequest();
        
        //JSON for profile update janrain
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        //client_id
        system.debug('--> 1774 strRegistrationClientId'+strRegistrationClientId);
        gen.writeStringField('client_id',strRegistrationClientId);
        //locale 
        //US360336 starts
        if(janrainLocale != 'en-KE'){
            gen.writeStringField('locale',janrainLocale);
        }
        else
        {
            gen.writeStringField('locale','en-US');
        }
        //US360336 ends
        //flow
        gen.writeStringField('flow','editProfile');
        //flow_version //20170117193350617995
        gen.writeStringField('flow_version',strUpdateProfileFlowVersion  );  
        gen.writeStringField('access_token',strAccessToken);     
        gen.writeStringField('form','contactDetailsForm');
        gen.writeStringField('mainPhone',strPhone);
        
        
        gen.writeEndObject();
        String strBody = gen.getAsString();  
        system.debug('janrain strBody '+ strBody);  
        req.setHeader('Content-Type', 'application/json');
        req.setEndpoint(strUpdateProfileEndPoint);
        req.setMethod('POST');
        req.setTimeout(50000);
        req.setBody(strBody);
        
        HttpResponse res = h.send(req);
        system.debug('res 2427'+res);
        system.debug('res 2428'+res.getbody());
        
    }
    @AuraEnabled
    public static List<B2B2C_Utility.CountryStateDependency> fetchCountryStateDependency(){
        List<B2B2C_Utility.CountryStateDependency> countryStateDependencyList = new List<B2B2C_Utility.CountryStateDependency>();
        //fetch the metadata type records
        List<Country_State_Mapping__mdt> listCountryStateMapping = Country_State_Mapping__mdt.getAll().values();

        system.debug('***listCountryStateMapping :'+listCountryStateMapping );
        //prepare a wrapper list
        map<String, List<B2B2C_Utility.SelectOptionsWrapper>> mapCountryToStates = new map<String, List<B2B2C_Utility.SelectOptionsWrapper>>();
        if(listCountryStateMapping != null && !listCountryStateMapping.isEmpty()){
            for(Country_State_Mapping__mdt countryStateMapping : listCountryStateMapping){
                if(!mapCountryToStates.containsKey(countryStateMapping.Country_Code__c)){
                    mapCountryToStates.put(countryStateMapping.Country_Code__c, new List<B2B2C_Utility.SelectOptionsWrapper>());                    
                }
                B2B2C_Utility.SelectOptionsWrapper selectOptnWrap = new B2B2C_Utility.SelectOptionsWrapper(countryStateMapping.State_Code__c ,countryStateMapping.Label);
                mapCountryToStates.get(countryStateMapping.Country_Code__c).add(selectOptnWrap);
            }
        }
        if(mapCountryToStates != null && !mapCountryToStates.isEmpty()){
            
            for(String strCountryCode : mapCountryToStates.keySet()){
                countryStateDependencyList.add(new B2B2C_Utility.CountryStateDependency(strCountryCode, mapCountryToStates.get(strCountryCode)));
            }
        }
        return countryStateDependencyList;
    }
    
    @AuraEnabled
    public static Account getUserCountry(){
        User u = [select id ,Country,AccountId from user where id=: UserInfo.getUserId() ];
        Account acc =[Select Id,Name,ShippingCountryCode,ShippingStateCode from Account where Id=:u.AccountId];
        if(acc !=null){
            return acc;
        }
        else{
            return null;
        } 
    }
    @AuraEnabled   
    Public Static Boolean createPTRattachement(String parentId,String fileName1,String fileName2,String fileName3,String base64Data,String contentType)
    {                             
        User useralias = [Select Id,Contact.AccountId from User where Id=:userinfo.getUserId()];
        
        Product_Test_Registration__c PTR = [Select Id,Name,Response_Submitted__c,Number_of_Reviews_Left__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c   from Product_Test_Registration__c where Product_Test__c=:parentId and Person_Account__c=:useralias.Contact.AccountId Limit 1];
        system.debug('type' + contentType);
        system.debug('type' + parentId);
        system.debug('type' + fileName1);
        String fileName= fileName2 + fileName3;
        base64Data = EncodingUtil.urlDecode(base64Data, 'UTF-8');
        system.debug('type' + fileName);
        Attachment attachment = new Attachment();
        attachment.Body = EncodingUtil.base64Decode(base64Data);
        attachment.Name = fileName;
        attachment.ParentId = PTR.Id;
        attachment.ContentType = contentType;
        attachment.Description = fileName1;
        system.debug('type' + attachment.ContentType);
        insert attachment;
        system.debug('attchment inserted' +attachment.Id );
        return null;
        
    }
    public class FileDetails{
        @AuraEnabled
        public string fileLink;
        @AuraEnabled
        public string fileType;
        @AuraEnabled
        public string type;
        @AuraEnabled
        public string carouselID;
        
    }
    @AuraEnabled
    public static list<FileDetails>  getProductTestFile(string prodTestID, String prdtCTN) {
        string productCTN;
        Product_Test__c pro = new Product_Test__c();
        if(prdtCTN == '1')
        {
            pro = [Select id,Product__r.Name,Unknwon_PDLM_Product_CTN__c From Product_Test__c where id =: prodTestID OR Product_Test_Number__c =: prodTestID];
            if(pro.Unknwon_PDLM_Product_CTN__c != null)
            {
                productCTN = pro.Unknwon_PDLM_Product_CTN__c;
            }
            else if(pro.Product__r.Name != null)
            {
                productCTN = pro.Product__r.Name;
            }
            else
            {
                productCTN = 'notFound';
            }
        }
        else
        {
            pro = [Select id From Product_Test__c where id =: prodTestID OR Product_Test_Number__c =: prodTestID];
            productCTN = prdtCTN;
        }
        B2C_PTP_Community_URL__c commurl =B2C_PTP_Community_URL__c.getInstance();
        String attachmentUrl = commurl.Attachment_URL__c ;
        String baseurl = commurl.B2C_PTP_Community_URL_Address__c;
        if(baseurl != null && baseurl.length() >2 ) {
            baseurl = baseurl.substring(0,baseurl.length()-2);
        }
        integer count = 0;
        list<FileDetails> productTestFileRecord = new list<FileDetails>();
        list<Product_Test__c> productImage = new list<Product_Test__c>();
        list<Product_Test__c> productImage1 = new list<Product_Test__c>();
        list<Product_Test__c> productImage2 = new list<Product_Test__c>();
        list<Product_Test__c> productImage3 = new list<Product_Test__c>();
        list<Product_Test__c> productImage4 = new list<Product_Test__c>();
        // Perform isAccessible() checks here
        system.debug('prodTestID'+ prodTestID);
        list<ContentDocumentLink> contentLink =[SELECT id, LinkedEntityId, ContentDocument.title, ContentDocument.Id,ContentDocument.fileType,ContentDocument.Description  FROM ContentDocumentLink where LinkedEntityId =: pro.id AND ContentDocument.Description =: productCTN];
        list<id> contentDocumentID = new list<id> ();
        if(prdtCTN == '1')
        {
            productImage = [select id, Product_Imge_URL__c from Product_Test__c where id=:pro.id AND ((Unknwon_PDLM_Product_CTN__c =: productCTN OR Product__r.Name =: productCTN) OR Unknwon_PDLM_Product_CTN__c = null)];
        }
        else
        {
            productImage = [select id, Product_Imge_URL__c from Product_Test__c where id=:pro.id AND (Unknwon_PDLM_Product_CTN__c =: productCTN OR Product__r.Name =: productCTN)];
        }
        system.debug('productImage 2886'+productImage);
        if(productImage.size() == 0)
        {
            productImage1 = [select id, Product_Image_URL_1__c from Product_Test__c where id=:pro.id AND (Unknwon_PDLM_Product_CTN_1__c =: productCTN OR Product2__r.Name =: productCTN)];
            if(productImage1.size() == 0)
            {
                productImage2 = [select id, Product_Image_URL_2__c from Product_Test__c where id=:pro.id AND (Unknwon_PDLM_Product_CTN_2__c =: productCTN OR Product3__r.Name =: productCTN)];
                if(productImage2.size() == 0)
                {
                    productImage3 = [select id, Product_Image_URL_3__c from Product_Test__c where id=:pro.id AND (Unknwon_PDLM_Product_CTN_3__c =: productCTN OR Product4__r.Name =: productCTN)];
                    if(productImage3.size() == 0)
                    {
                        productImage4 = [select id, Product_Image_URL_4__c from Product_Test__c where id=:pro.id AND (Unknwon_PDLM_Product_CTN_4__c =: productCTN OR Product5__r.Name =: productCTN)];
                        //   system.debug('productImage4 '+productImage4[0].Unknwon_PDLM_Product_CTN_4__c);
                        system.debug('productImage4 '+productImage4[0].Product_Image_URL_4__c);
                        system.debug('productImage4 productCTN '+productCTN);
                        system.debug('productImage4 id '+productImage4[0].Id);
                        system.debug('productImage4 pro.id '+pro.id);
                        system.debug('productImage4 size'+productImage4.size());
                        if(productImage4.size() > 0)
                        {
                            if(productImage4[0].Product_Image_URL_4__c != null ){
                                FileDetails fileRecord = new FileDetails();
                                fileRecord.fileLink = productImage4[0].Product_Image_URL_4__c;
                                system.debug('File URL:'+productImage4[0].Product_Image_URL_4__c);
                                fileRecord.fileType = 'JPEG';
                                fileRecord.carouselID = 'indicatorId-'+count;
                                count += 1;
                                fileRecord.type = 'Image';
                                productTestFileRecord.add(fileRecord);
                            }
                        }
                    }
                    else{
                        if(productImage3[0].Product_Image_URL_3__c != null ){
                            FileDetails fileRecord = new FileDetails();
                            fileRecord.fileLink = productImage3[0].Product_Image_URL_3__c;
                            system.debug('File URL:'+productImage3[0].Product_Image_URL_3__c);
                            fileRecord.fileType = 'JPEG';
                            fileRecord.carouselID = 'indicatorId-'+count;
                            count += 1;
                            fileRecord.type = 'Image';
                            productTestFileRecord.add(fileRecord);
                        }
                    }
                }
                else{
                    if(productImage2[0].Product_Image_URL_2__c != null ){
                        FileDetails fileRecord = new FileDetails();
                        fileRecord.fileLink = productImage2[0].Product_Image_URL_2__c;
                        system.debug('File URL:'+productImage2[0].Product_Image_URL_2__c);
                        fileRecord.fileType = 'JPEG';
                        fileRecord.carouselID = 'indicatorId-'+count;
                        count += 1;
                        fileRecord.type = 'Image';
                        productTestFileRecord.add(fileRecord);
                    }
                }
            }
            else{
                
                if(productImage1[0].Product_Image_URL_1__c != null ){
                    FileDetails fileRecord = new FileDetails();
                    fileRecord.fileLink = productImage1[0].Product_Image_URL_1__c;
                    system.debug('File URL:'+productImage1[0].Product_Image_URL_1__c);
                    fileRecord.fileType = 'JPEG';
                    fileRecord.carouselID = 'indicatorId-'+count;
                    count += 1;
                    fileRecord.type = 'Image';
                    productTestFileRecord.add(fileRecord);
                }
            }
        }
        else{
            if(productImage[0].Product_Imge_URL__c != null ){
                FileDetails fileRecord = new FileDetails();
                fileRecord.fileLink = productImage[0].Product_Imge_URL__c;
                system.debug('File URL:'+productImage[0].Product_Imge_URL__c);
                fileRecord.fileType = 'JPEG';
                fileRecord.carouselID = 'indicatorId-'+count;
                count += 1;
                fileRecord.type = 'Image';
                productTestFileRecord.add(fileRecord);
            }
        }
        
        for(ContentDocumentLink conDoc : contentLink){
            if(conDoc.ContentDocument.fileType == 'JPEG' || conDoc.ContentDocument.fileType == 'MP4'  ||conDoc.ContentDocument.fileType == 'JPG' ||conDoc.ContentDocument.fileType == 'PNG' ||conDoc.ContentDocument.fileType == 'GIF' )
            {
                
                contentDocumentID.add(conDoc.ContentDocument.Id);
            }
        }
        
        if(contentDocumentID.size() >0){
            list<ContentVersion> conVersionRecod =   [SELECT ContentDocumentId,FileType,Id,Title,Description FROM ContentVersion where ContentDocumentId in :contentDocumentID];
            for(ContentVersion cv : conVersionRecod ){
                FileDetails fileRecord = new FileDetails();
                // fileRecord.fileLink = baseurl + attachmentUrl +  cv.Id + '&entity=' + System.now();
                fileRecord.fileLink = Label.B2C_PTP_FilesURL+cv.ID;
                
                fileRecord.fileType = cv.FileType;
                fileRecord.carouselID = 'indicatorId-'+count;
                count += 1;
                if(cv.FileType =='MP4'  ){
                    fileRecord.type = 'Video';
                    
                }
                else{
                    fileRecord.type = 'Image';
                    
                }
                system.debug('fileRecord:'+fileRecord);
                productTestFileRecord.add(fileRecord);
                
            }
        }
        system.debug('productTestFileRecord:'+productTestFileRecord);
        
        return productTestFileRecord;
    }    
    //Code for multi language by Nitesh Mishra
    @AuraEnabled
    public static list<Locale__c>  getProductTestMultiLanguage(string locale){
        list<Locale__c> mulitiLanguageRecord = new list<Locale__c>();
        string str =locale.substringAfterLast('_');
        if(locale == 'en_SA' || locale == 'ar_RW' ){
            mulitiLanguageRecord = [select id , SFDC_Language_ID__c,Loacle_ID__c, Language__c, Country_Code__c,Name from Locale__c where (Country_Code__c='SA' or Country_Code__c = 'RW') and PTP_Enabled__c = true ];
            for(Locale__c locLang : mulitiLanguageRecord){
                if(locLang.Loacle_ID__c == 'en_SA' || locLang.Loacle_ID__c == 'en_AE' ){
                    locLang.SFDC_Language_ID__c = 'cy';
                }
            }
        }   
        else{
            mulitiLanguageRecord = [select id , SFDC_Language_ID__c,Loacle_ID__c, Language__c, Country_Code__c,Name from Locale__c where Country_Code__c=: str and PTP_Enabled__c = true ];
            
        }
        for( Locale__c locLang : mulitiLanguageRecord){
            string lang =  locLang.Language__c;
            locLang.Language__c = lang.substringBefore('_').toUpperCase();
        }
        return mulitiLanguageRecord;
    }
    public static String updateJanrainPhoneRussia(String strUUID,String strPhone,String strLocale,String streetValue,String houseNumValue,String cityValue,String zipValue,String countryValue)
    {   String strMessage;
     String janrainLocale;
     if(strLocale != null && strLocale.contains('_')){
         janrainLocale = strLocale.replace('_','-');
     }
     B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting();
     String strAccessTokenEndPoint, strEndPointURL , strDirectAccessClientId, strDirectAccessClientSecret, strRegistrationClientId;         
     String strUpdateProfileFlowVersion, strUpdateProfileEndPoint;
     
     if(janrainSetting != null){
         strDirectAccessClientId = janrainSetting.B2C_PTP_DirectAccessClientId__c;
         strDirectAccessClientSecret = janrainSetting.B2C_PTP_DirectAccessClientSecret__c;  
         strRegistrationClientId = janrainSetting.B2C_PTP_Registration_ClientId__c;
         strUpdateProfileFlowVersion = janrainSetting.B2C_PTP_Update_Profile_FlowVersion__c;
         
         string strEntityUpdateRussiaEndPoint = janrainSetting.B2C_PTP_RU_RegistrationUpdateEntity__c;
         strAccessTokenEndPoint = janrainSetting.B2C_PTP_AccessToken_EndPoint__c;
         strUpdateProfileEndPoint = strEntityUpdateRussiaEndPoint+'?type_name=user&client_id='+strDirectAccessClientId+'&client_secret='+strDirectAccessClientSecret+'&uuid='+strUUID;
         
     }
     strAccessTokenEndPoint = strAccessTokenEndPoint + '&uuid='+strUUID+'&client_id='+strDirectAccessClientId+'&client_secret='+strDirectAccessClientSecret;
     Http httpObj = new Http();    
     HttpRequest reqObj = new HttpRequest();
     reqObj.setHeader('Content-Type', 'application/json');
     
     reqObj.setEndpoint(strAccessTokenEndPoint);
     reqObj.setMethod('GET');
     reqObj.setTimeout(50000);
     HttpResponse responseVal = httpObj.send(reqObj);
     String strAccessTokenResponse = responseVal.getBody();   
     
     B2C_PTP_UserProfileController.AccessTokenWrapper accessTokenResponse= (B2C_PTP_UserProfileController.AccessTokenWrapper)JSON.deserialize(strAccessTokenResponse ,B2C_PTP_UserProfileController.AccessTokenWrapper.class);
     String strAccessToken = accessTokenResponse.accessToken;
     
     Http h = new Http();    
     HttpRequest req = new HttpRequest();
     
     string strRUBody = 'attributes='+EncodingUtil.urlEncode('{"primaryAddress":{"address1":"'+streetValue+'","houseNumber":"'+houseNumValue+'","city":"'+cityValue+'","zip":"'+zipValue+'","country":"'+countryValue+'","phone":"'+strPhone+'"}}','UTF-8');
     system.debug('strRUBody -->'+strRUBody);
     req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
     req.setEndpoint(strUpdateProfileEndPoint);
     req.setMethod('POST');
     req.setTimeout(50000);
     req.setBody(strRUBody);
     
     HttpResponse res = h.send(req);
     system.debug('res 2427'+res);
     system.debug('res 2428'+res.getbody());
     ErrorOrSuccessResponse  response = (ErrorOrSuccessResponse)JSON.deserialize(res.getbody(),ErrorOrSuccessResponse.class);
     if(response != null && response.stat == 'ok')
     {
         strMessage = 'true';
     }
     else{
         strMessage = 'fail';
     }  
     
     return strMessage;   
    }
    
    public class ErrorOrSuccessResponse{
        @AuraEnabled
        public String stat;
        @AuraEnabled
        public String code;
        @AuraEnabled
        public String error_description;
        @AuraEnabled
        public String error;
    }
    
    @AuraEnabled
    public static list<FAQ_Topic__c>  getFAQtopics(string locale){
        List<FAQ__c> listfaq = [Select Id from FAQ__c where Locale__r.Loacle_Id__c =: locale limit 1];
        List<FAQ_Topic__c> lstFAQtopics = [Select Id,Question__c,Answer__c,FAQ__c,FAQ__r.Name,FAQ__r.FAQ_Welcome_Title__c from FAQ_Topic__c where FAQ__c=:listfaq[0].Id];
        if(lstFAQtopics.size()>0)
        {
            return lstFAQtopics ;
        }
        else
        {
            return null;
        } 
    }
    
    @AuraEnabled
    public static List<Product_Test_Registration__c> getMyPTR(String ptID) {  
        try{
            List<User> UserAccID =   [Select contact.AccountId from user where id =: Userinfo.getUserid() Limit 1 ];
            String userObj;
            if(UserAccID != null && !UserAccID.isEmpty()){
                userObj = UserAccID[0].contact.AccountId;
            }
            List<Product_Test_Registration__c> ptr = [SELECT Id, Email__c,Product_Assigned__c,Campain_Assigned__c,Product_ID__c,Language__c,Locale__c,Person_Account__c,Product_Test__c,Status__c,Number_of_Reviews_Left__c FROM Product_Test_Registration__c WHERE Person_Account__c = :userObj AND Product_Test__c =:ptID AND (Status__c = 'Approved' OR Status__c = 'Product Sent' OR Status__c = 'Product Test' OR Status__c = 'Review' OR Status__c = 'Return Product') Limit 1];
            
            return ptr;
        } 
        catch(Exception exc){
            //catch any exception which prevents save action
            String exceptionMessage = exc.getMessage();
            return null;
        }
        // return null;
    }
    
    @AuraEnabled
    public static ProductTestPDLMWrapper getSelectedPTRecordType(String productTestRecId) {  
        try{
            //ProductTestPDLMWrapper pdlmWrap = new ProductTestEnlistedWrapper();
            
            Product_Test__c pt = [SELECT Id,RecordTypeId,PDLM_Return_Product__c FROM Product_Test__c where id =: productTestRecId  Limit 1 ];
            RecordType  ptRecordType=   [SELECT Name FROM RecordType where id =: pt.RecordTypeId Limit 1 ];
            ProductTestPDLMWrapper pdlmWrap = new ProductTestPDLMWrapper(ptRecordType.Name,pt.PDLM_Return_Product__c);
            //return ptRecordType.Name;
            return pdlmWrap;
        } 
        catch(Exception exc){
            //catch any exception which prevents save action
            String exceptionMessage = exc.getMessage();
            return null;
        }
        
    }
    
    //Change starts User story:US625379
    @AuraEnabled
    public static void updatePhilipsReview(String ProductTestId){
        User useralias = [Select Id, contact.AccountId from User where Id=:userInfo.getUserId()];
        
        Product_Test_Registration__c PTR = [Select Id,Temporary_Philips_Review_Submitted__c  from Product_Test_Registration__c where Product_Test__c=:ProductTestId and Person_Account__c=:useralias.Contact.AccountId and Status__c!='Draft'];//US
        
        PTR.Temporary_Philips_Review_Submitted__c = true;
        
        if(PTR!= null){
            update PTR;
        }
        
    }
    //Change ends User story:US625379
    
    public class ProductTestPDLMWrapper{
        @AuraEnabled
        public String recTypeName;
        
        @AuraEnabled
        public boolean isReturnProduct;
        
        public ProductTestPDLMWrapper(String recTypeName, boolean isReturnProduct){
            this.recTypeName= recTypeName;
            this.isReturnProduct= isReturnProduct;
        }
    }
    
    public static B2C_PTP_LoginWrapper UnAuthdata(Auth.UserData data,String strlocale){          
        String  strUserName, strLastName, strFirstName,strErrorMessage,strOriginalUsername;
        EnlistLoginWrapper enlistWrapperObj;
        B2C_PTP_LoginWrapper loginWrapperObj;
        System.Debug('Hello '+data);
        strFirstName = data.firstName;
        strLastName = data.lastName;
        
        if((data.firstName ==null || data.firstName=='')&& data.lastName != null &&  data.lastName != '' )
            strUserName = data.lastName;
        else if(data.firstName !=null && data.firstName!=''&&(data.lastName == null ||  data.lastName == '' ))
            strUserName = data.firstName;
        else if (data.firstName !=null && data.firstName!=''&& data.lastName != null &&  data.lastName != '' )
            strUserName  = data.firstName  + ' ' +data.lastName;
        else
            strUserName  = data.email;
        
        //Original User name for FLE as Username changes for Japan don't move from below line
        strOriginalUsername=strUserName;
        
        if(strlocale=='ja_JP')
        {                   
            if((data.firstName ==null || data.firstName=='')&& data.lastName != null &&  data.lastName != '' )
                strUserName = data.lastName;
            else if(data.firstName !=null && data.firstName!=''&&(data.lastName == null ||  data.lastName == '' ))
                strUserName = data.firstName;
            else if(data.firstName !=null && data.firstName!=''&& data.lastName != null &&  data.lastName != '' )
                strUserName  = data.lastName  + ' ' +data.firstName;
            else
                strUserName  = data.email;
        }
        
        if(strlocale=='ja_JP')
        {
            if((data.lastName == null || data.lastName == '')&& data.firstName!= null && data.firstName != '')
                enlistWrapperObj = new EnlistLoginWrapper(data.attributeMap.get('sub'),data.email,strUserName,strErrorMessage,true,false,true,strOriginalUsername);
            if(data.lastName != null && data.lastName != ''&& (data.firstName== null || data.firstName == ''))
                enlistWrapperObj = new EnlistLoginWrapper(data.attributeMap.get('sub'),data.email,strUserName,strErrorMessage,false,true,true,strOriginalUsername);
            if((data.lastName == null || data.lastName == '')&&(data.firstName== null || data.firstName == ''))
                enlistWrapperObj = new EnlistLoginWrapper(data.attributeMap.get('sub'),data.email,strUserName,strErrorMessage,true,true,true,strOriginalUsername);
            if(data.lastName != null && data.lastName != ''&& data.firstName!= null && data.firstName != '')
                enlistWrapperObj = new EnlistLoginWrapper(data.attributeMap.get('sub'),data.email,strUserName,strErrorMessage,false,false,true,strOriginalUsername);
        }
        else{
            if((data.lastName == null || data.lastName == '')&& data.firstName!= null && data.firstName != '')
                enlistWrapperObj = new EnlistLoginWrapper(data.attributeMap.get('sub'),data.email,strUserName,strErrorMessage,true,false,false,strOriginalUsername);
            if(data.lastName != null && data.lastName != ''&& (data.firstName== null || data.firstName == ''))
                enlistWrapperObj = new EnlistLoginWrapper(data.attributeMap.get('sub'),data.email,strUserName,strErrorMessage,false,true,false,strOriginalUsername);
            if((data.lastName == null || data.lastName == '')&&(data.firstName== null || data.firstName == ''))
                enlistWrapperObj = new EnlistLoginWrapper(data.attributeMap.get('sub'),data.email,strUserName,strErrorMessage,true,true,false,strOriginalUsername);
            if(data.lastName != null && data.lastName != ''&& data.firstName!= null && data.firstName != '')
                enlistWrapperObj = new EnlistLoginWrapper(data.attributeMap.get('sub'),data.email,strUserName,strErrorMessage,false,false,false,strOriginalUsername);
        }
        
        loginWrapperObj = new B2C_PTP_LoginWrapper(enlistWrapperObj,'',true);
        System.Debug('Hello '+loginWrapperObj);
        return loginWrapperObj;
        
    }
    
    
    public class B2C_PTP_LoginWrapper{
        @AuraEnabled
        public EnlistLoginWrapper enlistLoginWrapObj {get;set;}
        @AuraEnabled
        public String strAccessToken {get;set;}
        @AuraEnabled
        public Boolean dummyUserLogin {get;set;}
        @AuraEnabled
        public String testId {get;set;}
        public B2C_PTP_LoginWrapper(EnlistLoginWrapper enlistLoginWrapObj, String strAccessToken, Boolean dummyUserLogin){
            this.enlistLoginWrapObj = enlistLoginWrapObj;
            this.strAccessToken = strAccessToken;
            this.dummyUserLogin = dummyUserLogin;
        }
    }
    
    public class OnLoadWrapper{
        @AuraEnabled
        public String regUrl;
        
        @AuraEnabled
        public String loginUrl;
        
        @AuraEnabled
        public Boolean oldLogin;
        
        public OnLoadWrapper(String regUrl, String loginUrl, Boolean oldLogin){
            this.regUrl = regUrl;
            this.loginUrl = loginUrl;
            this.oldLogin = oldLogin;   
        }
    }
    
    
    public class EnlistLoginWrapper{
        @AuraEnabled
        public String strUUID{get;set;}
        @AuraEnabled
        public String strEmailId {get;set;}
        @AuraEnabled
        public String strUserName{get;set;}
        @AuraEnabled
        public String strErrorMessage {get;set;}
        @AuraEnabled
        public Boolean LastNameNull {get;set;} 
        @AuraEnabled
        public Boolean FirstNameNull {get;set;} 
        @AuraEnabled
        public Boolean japanLocale {get;set;}
        @AuraEnabled
        public String ogstrUserName {get;set;} 
        
        public EnlistLoginWrapper(String strUUID, String strEmailId, String strUserName, String strErrorMessage,Boolean LastNameNull,Boolean FirstNameNull,Boolean japanLocale,String ogstrUserName){
            this.strUUID = strUUID ;
            this.strEmailId = strEmailId;
            this.strUserName = strUserName;
            this.strErrorMessage = strErrorMessage;
            this.LastNameNull=LastNameNull;
            this.FirstNameNull=FirstNameNull;
            this.japanLocale=japanLocale;
            this.ogstrUserName=ogstrUserName;
        }
    } 
    
    @AuraEnabled    
    public static String encrypt(String toEncrypt){
        Blob cryptoKey = EncodingUtil.base64Decode(Label.B2C_PTP_UDI_AES_Key);
        
        Blob data = Blob.valueOf(toEncrypt);
        Blob encryptedData = Crypto.encryptWithManagedIV('AES128', cryptoKey, data);
        String encryptedDataStr = EncodingUtil.base64Encode(encryptedData);
        
        return encryptedDataStr;}
    
    @AuraEnabled
    public static String decrypt(String toDecrypt){
        Blob encryptedData = EncodingUtil.base64Decode(toDecrypt);
        Blob cryptoKey = EncodingUtil.base64Decode(Label.B2C_PTP_UDI_AES_Key);
        
        Blob decryptedData = Crypto.decryptWithManagedIV('AES128', cryptoKey, encryptedData);
        
        return decryptedData.toString();}
    
    @AuraEnabled
    public static User authUDIUserAccountsync(String loc,String UUID)
    {
        User u = new User();
        Account acc = new Account();
        AuthProvider ap= new AuthProvider();
        HTTPResponse res ;
        String accessToken;
        System.debug('loc ' +loc);
        System.debug('UUID ' +UUID);
        
        u = [select id,AccountId from user where id=: UserInfo.getUserId()];
        System.debug('u ' +u);
        //Non Approved user
        if(u.AccountId == null && UUID != null){
            Account accalias = new Account(); 
            String strLocale,strCountryCode;
            
            acc =[Select Id,UUID__c,Locale__c from Account where UUID__c =: UUID limit 1];
            //System.debug('acc ' +acc);
            strLocale=loc;
            //system.debug('strLocale--1--'+strLocale);
            if(strLocale != null && strLocale.contains('_'))
            {
                if(strLocale == 'ar-RW')
                {
                    strCountryCode = 'SA';
                }
                else
                {
                    strCountryCode = strLocale.substringAfter('_');
                }
                strLocale = strLocale.replace('-','_');
            }
            
            //System.debug('strLocale--2--' +strLocale);
			// System.debug('strCountryCode ' +strCountryCode);
           	accalias.id = acc.id;
            accalias.Locale__c = strLocale;
            accalias.BillingCountryCode = strCountryCode ;
            accalias.PersonMailingCountryCode  = strCountryCode;
            accalias.ShippingCountryCode = strCountryCode;
            update accalias;
            return null;
        }
       else if(u.AccountId != null){
            system.debug('Approved USer section');
            //Approved user
            acc =[Select Id,B2C_PTP_Auth_Name__c,UUID__c from Account where Id=:u.AccountId limit 1];
            if(acc!=null)
                ap=[select id,friendlyName from AuthProvider where friendlyName=:acc.B2C_PTP_Auth_Name__c limit 1];
            System.debug('ap=='+ap);
            
            if(ap!=null)
                accessToken = Auth.AuthToken.getAccessToken(ap.Id,acc.B2C_PTP_Auth_Name__c);   
            System.debug('accessToken=='+accessToken);
            
            if(accessToken!=null && accessToken!='')
            {
                System.debug(accessToken);
                HttpRequest req = new HttpRequest();
                if(loc=='ru_RU')
                {
                    req.setEndpoint(System.Label.B2C_PTP_UDI_GetUserInfo_URLRussia+ '?access_token=' + accessToken);
                }
                else
                {
                    req.setEndpoint(System.Label.B2C_PTP_UDI_GetUserInfo_URL+ '?access_token=' + accessToken);      
                }
                req.setHeader('Content-Type','application/json');
                req.setMethod('POST');    
                Http http = new Http();
                res = http.send(req);
                System.debug(res.getBody());
                Auth.UserData adata=authdataresponse(String.valueOf(res.getBody()));
                updateUserUDI(adata,loc);
            }
            return  getLoggedinUser();
        }
        return null;
    }
    
    public static Auth.UserData authdataresponse(String responseBody)
    {
        System.debug('responseBody==='+responseBody);
        Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(responseBody);
        System.debug('responseMap==='+responseMap);
        
        String id = (String)responseMap.get('sub');
        String firstName = (String)responseMap.get('given_name');
        String lastName = (String)responseMap.get('family_name');
        String email= (String)responseMap.get('email');
        String loc = (String)responseMap.get('locale');
        
        Map<String, String> attrMap= new Map<String, String>();
        attrMap.put('email_verified',String.valueOf(responseMap.get('email_verified')));
        attrMap.put('sub',String.valueOf(responseMap.get('sub')));
        attrMap.put('gender',String.valueOf(responseMap.get('gender')));
        attrMap.put('birthdate',String.valueOf(responseMap.get('birthdate')));
        attrMap.put('phone number',String.valueOf(responseMap.get('phone_number')));
        attrMap.put('phone number verified',String.valueOf(responseMap.get('phone_number_verified')));
        attrMap.put('consent data transfer opted in at',String.valueOf(responseMap.get('consent_data_transfer.opted_in_at')));
        attrMap.put('consent terms and conditions.opted in at',String.valueOf(responseMap.get('consent_terms_and_conditions.opted_in_at')));
        attrMap.put('consent email marketing opted in',String.valueOf(responseMap.get('consent_email_marketing.opted_in')));
        attrMap.put('address1',String.valueOf(responseMap.get('address.address1')));
        attrMap.put('address2',String.valueOf(responseMap.get('address.address2')));
        attrMap.put('address3',String.valueOf(responseMap.get('address.address3')));
        attrMap.put('house number',String.valueOf(responseMap.get('address.house_number')));
        attrMap.put('locality',String.valueOf(responseMap.get('address.locality')));
        attrMap.put('country',String.valueOf(responseMap.get('address.country')));
        attrMap.put('region',String.valueOf(responseMap.get('address.region')));
        attrMap.put('postal code',String.valueOf(responseMap.get('address.postal_code')));
        attrMap.put('phone numbers daytime',String.valueOf(responseMap.get('phonenumbers.daytime')));
        attrMap.put('phone numbers mobile',String.valueOf(responseMap.get('phonenumbers.mobile')));
        attrMap.put('phonenumbers main',String.valueOf(responseMap.get('phonenumbers.main')));
        attrMap.put('locale',String.valueOf(responseMap.get('locale')));
        
        Auth.UserData authUser =new Auth.UserData(id,firstName,lastName,null,email,null,null,null,null,null,attrMap);    
        System.Debug('Auth User'+authUser);   
        return  authUser; 
    }
    
    public static void updateUserUDI(Auth.UserData data,String locale){
        
        System.debug('Data atribute'+data);
        try{
            List<Locale__c> lList=B2C_PTP_ProductTestController.getLocaleRecords();
            system.debug('lList-----'+lList);
            Map<String,Locale__c> mLoc= new Map<String,Locale__c>();
            String strLocale,strCountryCode;
            
            User u = new User();
            
            Account accalias = new Account();                  
            Account accObj = new Account();
            
            u.id=Userinfo.getUserId();
            
            for(Locale__c loc:lList)
            {
                mLoc.put(loc.Loacle_ID__c,loc);
            }
            
            //strLocale=data.attributeMap.get('locale');
            strLocale=locale;
            system.debug('strLocale'+strLocale);
            if(strLocale != null && strLocale.contains('_'))
            {
                if(strLocale == 'ar-RW')
                {
                    strCountryCode = 'SA';
                }
                else
                {
                    strCountryCode = strLocale.substringAfter('_');
                }
                strLocale = strLocale.replace('-','_');
            }
            
            /*if(data.attributeMap.containsKey('sub'))
                accObj = B2C_PTP_JanRainRegistration.getValidAccountUDI(data.attributeMap.get('sub'));
            */
            accObj = B2C_PTP_JanRainRegistration.getValidAccountForLoginwithCommunityUser();
            system.debug('accObj---'+accObj);
            if(accObj != null)
            {
                accalias.Id = accObj.Id;
                              
                /*if(data.provider!=null && data.provider!=''){
                if(accObj.B2C_PTP_Auth_Name__c!=data.provider){
                accalias.B2C_PTP_Auth_Name__c=data.provider;
                }
                }*/  
                
                if(data.FirstName!='' && data.FirstName!=null )
                {
                    if(accObj.FirstName!=data.FirstName){
                        accalias.FirstName=data.FirstName;
                        u.FirstName = data.FirstName;}
                }
                else
                {
                    // Userstory1230671
                    if(accObj.FirstName == '' || accObj.FirstName == null){
                        accObj.FirstName = System.Label.B2C_PTP_FirstNameUnavailable;
                    u.FirstName =System.Label.B2C_PTP_FirstNameUnavailable ;
                    }else{
                       System.debug('Sfdc is not blank');
                        u.FirstName =accObj.FirstName ;
                    }
                  
                }
                
                if(data.LastName!='' && data.LastName!=null )
                {
                    if(accObj.LastName!=data.LastName){
                        accalias.LastName=data.lastName;
                        u.LastName = data.LastName;
                    }
                }
                else
                {
                    // Userstory1230671
                    if(accObj.LastName == '' || accObj.LastName == null){
                         accObj.LastName = System.Label.B2C_PTP_LastNameUnavailable;
                    u.LastName =System.Label.B2C_PTP_LastNameUnavailable ;
                    }else{
                        System.debug('Sfdc is not blank');
                        u.LastName =accObj.LastName ;
                    }
                }
                
                if(data.attributeMap.get('consent email marketing opted in') != null ){
                    if(Boolean.valueOf(data.attributeMap.get('consent email marketing opted in') ))
                    {
                        accalias.Permission_Granted__c = 'Opt In';
                    }else{
                        accalias.Permission_Granted__c = 'Opt Out';                
                    }
            	}
            
                if(data.attributeMap.get('gender') != null && accObj.Gender__c!=data.attributeMap.get('gender'))          
                    accalias.Gender__c = data.attributeMap.get('gender');
                
                accalias.Locale__c = strLocale;
                accalias.BillingCountryCode = strCountryCode ;
                accalias.PersonMailingCountryCode  = strCountryCode;
                accalias.ShippingCountryCode = strCountryCode;
                
                if(data.email != null && accObj.personemail!=data.email)
                {
                    accalias.personemail=data.email; 
                    u.email = data.email;         
                } 
                
                if(accalias != null){
                    update accalias;
                }
                system.debug('accalias>>>>>>>>>>>>>'+accalias);
                
                if(accalias.Locale__c== NULL || accalias.Locale__c == '')
                {
                    u.languagelocalekey='en_US';
                    u.localesidkey='en_US';
                }
                /* # - 
20-Feb-2018, by Sahil Gupta
Description - This block of code is added to support community User creation when PTR(belongs on en_SA) status changes to APPROVED.
*/  
                //Changing user creation of en_SA locale to have language code as cy from ar_SA @Rahul Sharma US292967
                else if(accalias.Locale__c== 'en_SA'){
                    u.languagelocalekey='cy';      
                    u.localesidkey='cy_GB'; 
                    u.Locale__c = accalias.Locale__c;   
                }
                //Changing user langauge code to redirect to correct URL 
                else if(accalias.Locale__c== 'es_CL'){
                    u.languagelocalekey='es_CL';      
                    u.localesidkey=accalias.Locale__c;    
                }
                //Changing user langauge code to redirect to correct URL US47843 @Rahul Sharma
                else if(accalias.Locale__c == 'ar_RW'){
                    u.languagelocalekey='ar_SA';      
                    u.localesidkey='ar_SA';  
                    u.Locale__c = accalias.Locale__c;  
                }
                else if(accalias.Locale__c == 'en_AE'){
                    u.languagelocalekey='cy';      
                    u.localesidkey='cy_GB'; 
                    u.Locale__c = accalias.Locale__c;  
                }
                else if(accalias.Locale__c == 'id_ID'){
                    u.languagelocalekey='in';      
                    u.localesidkey='in_ID'; 
                    u.Locale__c = accalias.Locale__c;  
                }
                // Egypt
                else if(accalias.Locale__c == 'en_EG'){
                    u.languagelocalekey='en_US';      
                    u.localesidkey='xh_ZA'; 
                    u.Locale__c = accalias.Locale__c;  
                }
                else if(accalias.Locale__c == 'en_KE'){
                    u.languagelocalekey='en_US';      
                    u.localesidkey='en_KE'; 
                    u.Locale__c = accalias.Locale__c;  
                }
                else{                    
                    u.languagelocalekey=mLoc.get(strlocale).SFDC_Language_Id__c;
                    u.localesidkey=accalias.Locale__c;
                }
                if(!u.IsActive)
                {
                    u.IsActive = true;
                    
                }
                System.debug('User****'+u);
                if(u != null)
                	update u;
                
                System.Debug('Already Existing User:'+ u);
                system.debug('accalias---'+accalias);
                
            }
            
        }
        catch (Exception e) {
            System.debug('Exception type caught: ' + e.getTypeName());    
            System.debug('Message: ' + e.getMessage());    
            System.debug('Cause: ' + e.getCause());   
            System.debug('Line number: ' + e.getLineNumber());    
            System.debug('Stack trace: ' + e.getStackTraceString());   
            throw e;
        }
    }
   //UDIEnlist  
    public static String sfAccountUpdateUDI(String strBody, Id accId)
    {
        String strMessage;
        String strMessageRussia;
        String strPatchEndPoint;
        try{
            if(strMessage == null){
                B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting();
                String strPatchUserName, strPatchPwd;
                if(janrainSetting != null){
                    strPatchUserName = janrainSetting.B2C_PTP_PatchIntegrationUserName__c;
                    system.debug('***strPatchUserName:'+strPatchUserName);
                    strPatchPwd = janrainSetting.B2C_PTP_PatchIntegrationUserPwd__c;
                    system.debug('***strPatchPwd:'+strPatchPwd);
                    strPatchEndPoint = janrainSetting.B2C_PTP_PatchEndpoint__c;
                    
                }
                ErrorWrapper response;
                Http h1 = new Http();
                HttpRequest req1 = new HttpRequest();
                req1.setHeader('Authorization', 'OAuth ' + LightningLoginFormController.loginIntegrationUser(strPatchUserName ,strPatchPwd));
                req1.setHeader('Content-Type', 'application/json');
                system.debug('***strPatchEndPoint:'+strPatchEndPoint);
                system.debug('***accId:'+accId);
                req1.setEndpoint(strPatchEndPoint+'Account/'+accId+'?_HttpMethod=PATCH');
                req1.setBody(strBody);
                system.debug('****strBody:'+strBody);
                req1.setMethod('POST');
                HttpResponse res1 = h1.send(req1); 
                String strResponse = res1.getBody();
                system.debug('***strResponse :'+strResponse );
                if(strResponse == ''){      
                    strMessage = System.Label.B2C_PTP_AddressUpdated; 
                    system.debug('-----> In If strMessage  '+strMessage );         
                }   
                
            }
            return strMessage ;
        }
        catch(Exception exc){ 
            strMessage = exc.getMessage();            
            return strMessage ;
        }
        
    }
  //UDIEnlist  
    @AuraEnabled
    public static String submitEnlistmentUDI(String strProductTestWrapperObj, String productTestId, String strLocale, String strLanguage, String cuID,
                                             Boolean isEnlistFromLogin, String strUserProfileInfo,String streetValue,String houseNumValue,String cityValue,String stateValue,String zipValue,String countryValue,
                                             String mobcountryValue,String mobValue, String Lastname,String Firstname,String firstNameUserInput,String lastNameUserInput){
                                                 
    String returnStaus;
        //Defect No: 979164
        //Changes made for Private test enlistment Issue                                          
    id ProductTestIdVar;
    try{
        if (productTestId != null){
            List<Product_Test__c> listProdTest = new List<Product_Test__c>();
        listProdTest = [SELECT Id FROM Product_Test__c WHERE Id =: productTestId OR Product_Test_Number__c =: productTestId];
            if(listProdTest != null && !listProdTest.isEmpty()){        
                ProductTestIdVar = listProdTest[0].Id;        
            }       
            }
        ProductTestWrapper productTestWrapperObj = (ProductTestWrapper)JSON.deserialize(strProductTestWrapperObj,ProductTestWrapper.class);
        B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation userProfileInfo= (B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation)JSON.deserialize(strUserProfileInfo,B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation.class);
        system.debug('userProfileInfo:::::'+userProfileInfo);
        System.debug('productTestWrapperObj::::::'+productTestWrapperObj);
        //Fetch Locale record      
        List<Locale__c> listLocale = new List<Locale__c>();     
        String localeId;        
        Boolean isBlacklisted; 
        String[] Blacklistedlocales;
                                                     
        if(strLocale != null){                      
            listLocale = [Select Id FROM Locale__c WHERE Loacle_ID__c =:strLocale];     
            if(listLocale != null && !listLocale.isEmpty()){        
                localeId = listLocale[0].Id;        
            }       
        }
        
        //Person Account
        Id personAccountId;            
        List<User> listUser = [SELECT Email,FirstName,LastName,Name,ContactId FROM User WHERE UserType = 'CspLitePortal' AND 
                               Id=: UserInfo.getUserId() Limit 1];
        // Userstory1230671 
        List<Account> listAccountNew = new list<Account>();
        if(listUser != null && !listUser.isEmpty()){
            List<Account> listAccount = [SELECT Id,PTP_Blacklisted__c FROM Account WHERE PersonContactId =: listUser[0].ContactId ];
            if(listAccount != null && !listAccount.isEmpty()){
                personAccountId = listAccount[0].Id;
                isBlacklisted = listAccount[0].PTP_Blacklisted__c;
            }
        }else{
            personAccountId = userProfileInfo.accountId;
            isBlacklisted = userProfileInfo.isBlacklisted;
        }
        // Userstory1230671 Start
        listAccountNew = [SELECT Id,FirstName,LastName,PTP_Blacklisted__c FROM Account WHERE id =: personAccountId ];
     
        if(listAccountNew != null && listAccountNew.size() >0){
            system.debug('firstNameUserInput '+firstNameUserInput );
            system.debug(' lastNameUserInput '+listAccountNew[0].FirstName);
            system.debug('listAccountNew[0].FirstName'+listAccountNew[0].FirstName);
            system.debug('listAccountNew[0].LastName'+listAccountNew[0].LastName);
            //if(firstNameUserInput != listAccountNew[0].FirstName || lastNameUserInput != listAccountNew[0].LastName){
            account accUpdate = new account();
            accUpdate.id= personAccountId;
            if(firstNameUserInput != null && firstNameUserInput!= '')
            accUpdate.FirstName = firstNameUserInput;
            if(lastNameUserInput != null && lastNameUserInput!= '')
            accUpdate.LastName = lastNameUserInput;
            String sfMobile;
            String udiMobile;
            if(mobcountryValue != null && mobcountryValue!= '' && mobValue != null && mobValue!= ''){
             sfMobile = '+' + mobcountryValue + mobValue;
             udiMobile = mobcountryValue+'-'+mobValue;
            accUpdate.PersonMobilePhone = sfMobile;
            accUpdate.B2C_PTP_PhoneNumber__c = udiMobile;
            }
            if(strLocale == 'en_US'){
                if(houseNumValue != null && houseNumValue!= '' && streetValue != null && streetValue!= '' )
                accUpdate.ShippingStreet = houseNumValue +' '+streetValue;
                if(stateValue != null && stateValue != '')
                accUpdate.PTP_State_code__c = stateValue;
            }
            else{
                if(houseNumValue != null && houseNumValue!= '' && streetValue != null && streetValue!= '' )
                accUpdate.ShippingStreet = streetValue +','+houseNumValue;
            }
            if(cityValue!= null && cityValue != '')
            accUpdate.ShippingCity = cityValue; 
            if(zipValue != null && zipValue != '')
            accUpdate.ShippingPostalCode = zipValue;        
            B2C_PTP_CountryStateCombination__c countryState = B2C_PTP_CountryStateCombination__c.getValues(userProfileInfo.countryCode);
            if(countryState != null && countryState.IsStateEnabled__c == true){
                accUpdate.ShippingStateCode = stateValue;
            } 
            else{
                accUpdate.ShippingStateCode = '';
            }
            if(countryValue != null && countryValue!= '')
            accUpdate.ShippingCountryCode = countryValue;
            
            update accUpdate;
            //}
            // Userstory1230671 End
        } 
        if(productTestWrapperObj != null){
            
            Product_Test_Registration__c productTestRegObj = new Product_Test_Registration__c();
            productTestRegObj.Status__c = 'Draft';
            productTestRegObj.Locale__c = strLocale;
            productTestRegObj.Language__c = strLanguage;
            productTestRegObj.Person_Account__c = personAccountId;
            //productTestRegObj.Product_Test__c = productTestId;
            productTestRegObj.Product_Test__c = ProductTestIdVar;
            productTestRegObj.Registration_Date__c= System.now();
            system.debug('***localeId:'+localeId);
            if(localeId != null){      
                productTestRegObj.Locale1__c = localeId;        
            }
            if(productTestWrapperObj.enlistQWrapperList != null && !productTestWrapperObj.enlistQWrapperList.isEmpty()){
                Boolean isMatched1;
                Boolean isMatched2;
                Boolean isMatched3;
                Boolean isMatched4;
                Boolean isMatched5;
                Boolean isMatched6;
                Boolean isMatched7;
                Boolean isMatched8;
                Boolean isMatched9;
                Boolean isMatched10;
                for(EnlistQuestionsWrapper enlistQWrapper : productTestWrapperObj.enlistQWrapperList){
                    if(enlistQWrapper.qNum == 1){
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                            isMatched1 = true;
                        }
                        if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                enlistQWrapper.strTextVal = '';
                            }
                            productTestRegObj.Enlistment_Answer_1__c = enlistQWrapper.strTextVal;                                
                        }else{
                            if(enlistQWrapper.listofOptions != null){
                                productTestRegObj.Enlistment_Answer_1__c = getOptionString(enlistQWrapper.listofOptions);                                    
                            }
                        }
                    }
                    if(enlistQWrapper.qNum == 2){
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                            isMatched2 = true;
                        }
                        if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response' ){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                enlistQWrapper.strTextVal = '';
                            }
                            productTestRegObj.Enlistment_Answer_2__c = enlistQWrapper.strTextVal;
                        }else{
                            if(enlistQWrapper.listofOptions != null){
                                productTestRegObj.Enlistment_Answer_2__c = getOptionString(enlistQWrapper.listofOptions);
                            }
                        }
                    }
                    if(enlistQWrapper.qNum == 3){
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                            isMatched3 = true;
                        }
                        if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                enlistQWrapper.strTextVal = '';
                            }
                            productTestRegObj.Enlistment_Answer_3__c = enlistQWrapper.strTextVal;
                        }else{
                            if(enlistQWrapper.listofOptions != null){
                                productTestRegObj.Enlistment_Answer_3__c = getOptionString(enlistQWrapper.listofOptions);
                            }
                        }
                    }
                    if(enlistQWrapper.qNum == 4){
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                            isMatched4 = true;
                        }
                        if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                enlistQWrapper.strTextVal = '';
                            }
                            productTestRegObj.Enlistment_Answer_4__c = enlistQWrapper.strTextVal;
                        }else{
                            if(enlistQWrapper.listofOptions != null){
                                productTestRegObj.Enlistment_Answer_4__c = getOptionString(enlistQWrapper.listofOptions);
                            }
                        }
                    }
                    if(enlistQWrapper.qNum == 5){
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                            isMatched5 = true;
                        }
                        if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                enlistQWrapper.strTextVal = '';
                            }
                            productTestRegObj.Enlistment_Answer_5__c = enlistQWrapper.strTextVal;
                        }else{
                            if(enlistQWrapper.listofOptions != null){
                                productTestRegObj.Enlistment_Answer_5__c = getOptionString(enlistQWrapper.listofOptions);
                            }
                        }
                    }
                    if(enlistQWrapper.qNum == 6){
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                            isMatched6 = true;
                        }
                        if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                enlistQWrapper.strTextVal = '';
                            }
                            productTestRegObj.Enlistment_Answer_6__c = enlistQWrapper.strTextVal;                                
                        }else{
                            if(enlistQWrapper.listofOptions != null){
                                productTestRegObj.Enlistment_Answer_6__c = getOptionString(enlistQWrapper.listofOptions);                                    
                            }
                        }
                    }
                    if(enlistQWrapper.qNum == 7){
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                            isMatched7 = true;
                        }
                        if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response' ){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                enlistQWrapper.strTextVal = '';
                            }
                            productTestRegObj.Enlistment_Answer_7__c = enlistQWrapper.strTextVal;
                        }else{
                            if(enlistQWrapper.listofOptions != null){
                                productTestRegObj.Enlistment_Answer_7__c = getOptionString(enlistQWrapper.listofOptions);
                            }
                        }
                    }
                    if(enlistQWrapper.qNum == 8){
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                            isMatched8 = true;
                        }
                        if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                enlistQWrapper.strTextVal = '';
                            }
                            productTestRegObj.Enlistment_Answer_8__c = enlistQWrapper.strTextVal;
                        }else{
                            if(enlistQWrapper.listofOptions != null){
                                productTestRegObj.Enlistment_Answer_8__c = getOptionString(enlistQWrapper.listofOptions);
                            }
                        }
                    }
                    if(enlistQWrapper.qNum == 9){
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                            isMatched9 = true;
                        }
                        if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                enlistQWrapper.strTextVal = '';
                            }
                            productTestRegObj.Enlistment_Answer_9__c = enlistQWrapper.strTextVal;
                        }else{
                            if(enlistQWrapper.listofOptions != null){
                                productTestRegObj.Enlistment_Answer_9__c = getOptionString(enlistQWrapper.listofOptions);
                            }
                        }
                    }
                    if(enlistQWrapper.qNum == 10){
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){
                            isMatched10 = true;
                        }
                        if(enlistQWrapper.strTypeOfQuestion != 'Multiple Response'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                enlistQWrapper.strTextVal = '';
                            }
                            productTestRegObj.Enlistment_Answer_10__c = enlistQWrapper.strTextVal;
                        }else{
                            if(enlistQWrapper.listofOptions != null){
                                productTestRegObj.Enlistment_Answer_10__c = getOptionString(enlistQWrapper.listofOptions);
                            }
                        }
                    }
                    //code changes for enlistment screener : US230541
                    if(enlistQWrapper.listofEligibleAnswers != null){
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            Set<String> setEligibleAnswersMC = new Set<String>();
                            for(String ans : enlistQWrapper.listofEligibleAnswers){
                                setEligibleAnswersMC.add(ans.trim());
                            }
                            if(enlistQWrapper.strTextVal != null){
                                String multipleChoiceAns = enlistQWrapper.strTextVal.trim();
                                if(enlistQWrapper.qNum == 1 ){
                                    if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                        isMatched1 = true;
                                    }else{
                                        isMatched1 = false;
                                    }
                                }
                                if(enlistQWrapper.qNum == 2 ){
                                    if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                        isMatched2 = true;
                                    }else{
                                        isMatched2 = false;
                                    }
                                }
                                if(enlistQWrapper.qNum == 3 ){
                                    if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                        isMatched3 = true;
                                    }else{
                                        isMatched3 = false;
                                    }
                                }
                                if(enlistQWrapper.qNum == 4 ){
                                    if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                        isMatched4 = true;
                                    }else{
                                        isMatched4 = false;
                                    }
                                }
                                if(enlistQWrapper.qNum == 5 ){
                                    if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                        isMatched5 = true;
                                    }else{
                                        isMatched5 = false;
                                    }
                                }
                                if(enlistQWrapper.qNum == 6 ){
                                    if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                        isMatched6 = true;
                                    }else{
                                        isMatched6 = false;
                                    }
                                }
                                if(enlistQWrapper.qNum == 7 ){
                                    if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                        isMatched7 = true;
                                    }else{
                                        isMatched7 = false;
                                    }
                                }
                                if(enlistQWrapper.qNum == 8 ){
                                    if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                        isMatched8 = true;
                                    }else{
                                        isMatched8 = false;
                                    }
                                }
                                if(enlistQWrapper.qNum == 9 ){
                                    if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                        isMatched9 = true;
                                    }else{
                                        isMatched9 = false;
                                    }
                                }
                                if(enlistQWrapper.qNum == 10 ){
                                    if(setEligibleAnswersMC.contains(multipleChoiceAns)){
                                        isMatched10 = true;
                                    }else{
                                        isMatched10 = false;
                                    }
                                }
                            }
                        }else if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                            
                            Set<String> setEligibleAnswers = new Set<String>();
                            for(String ans : enlistQWrapper.listofEligibleAnswers){
                                setEligibleAnswers.add(ans.trim());
                            }
                            if(enlistQWrapper.qNum == 1 ){
                                if(productTestRegObj.Enlistment_Answer_1__c != null){
                                    if(productTestRegObj.Enlistment_Answer_1__c.contains('\n')){
                                        List<String> listAnswers = productTestRegObj.Enlistment_Answer_1__c.split('\n');
                                        for(String str : listAnswers ){
                                            if(setEligibleAnswers.contains(str.trim())){
                                                isMatched1 = true;
                                                break;
                                            }else{
                                                isMatched1 = false;
                                            }
                                        }
                                    }else{
                                        if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_1__c.trim())){
                                            isMatched1 = true;
                                        }else{
                                            isMatched1 = false;
                                        }
                                    }
                                }else{
                                    isMatched1 = false;
                                }                                                                       
                            }
                            if(enlistQWrapper.qNum == 2){
                                if(productTestRegObj.Enlistment_Answer_2__c != null){                                    
                                    if(productTestRegObj.Enlistment_Answer_2__c.contains('\n')){
                                        List<String> listAnswers = productTestRegObj.Enlistment_Answer_2__c.split('\n');
                                        for(String str : listAnswers ){
                                            if(setEligibleAnswers.contains(str.trim())){
                                                isMatched2 = true;
                                                break;
                                            }else{
                                                isMatched2 = false;
                                            }
                                        }
                                    }else{
                                        if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_2__c.trim())){
                                            isMatched2 = true;
                                        }else{
                                            isMatched2 = false;
                                        }
                                    }
                                }else{
                                    isMatched2 = false;
                                }                                                                       
                            } 
                            if(enlistQWrapper.qNum == 3){
                                if(productTestRegObj.Enlistment_Answer_3__c != null){
                                    if(productTestRegObj.Enlistment_Answer_3__c.contains('\n')){
                                        List<String> listAnswers = productTestRegObj.Enlistment_Answer_3__c.split('\n');
                                        for(String str : listAnswers ){
                                            if(setEligibleAnswers.contains(str.trim())){
                                                isMatched3 = true;
                                                break;
                                            }else{
                                                isMatched3 = false;
                                            }
                                        }
                                    }else{
                                        if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_3__c.trim())){
                                            isMatched3 = true;
                                        }else{
                                            isMatched3 = false;                                        
                                        }
                                    } 
                                }else{
                                    isMatched3 = false;      
                                }                                                                      
                            } 
                            if(enlistQWrapper.qNum == 4){
                                if(productTestRegObj.Enlistment_Answer_4__c != null){
                                    if(productTestRegObj.Enlistment_Answer_4__c.contains('\n')){
                                        List<String> listAnswers = productTestRegObj.Enlistment_Answer_4__c.split('\n');
                                        for(String str : listAnswers ){
                                            if(setEligibleAnswers.contains(str.trim())){
                                                isMatched4 = true;
                                                break;
                                            }else{
                                                isMatched4 = false;
                                            }
                                        }
                                    }else{
                                        if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_4__c.trim())){
                                            isMatched4 = true;
                                        }else{
                                            isMatched4 = false;
                                        }
                                    } 
                                }else{                                    
                                    isMatched4 = false;
                                }                                                                      
                            }
                            if(enlistQWrapper.qNum == 5){
                                if(productTestRegObj.Enlistment_Answer_5__c != null){
                                    if(productTestRegObj.Enlistment_Answer_5__c.contains('\n')){
                                        List<String> listAnswers = productTestRegObj.Enlistment_Answer_5__c.split('\n');
                                        for(String str : listAnswers ){
                                            if(setEligibleAnswers.contains(str.trim())){
                                                isMatched5 = true;
                                                break;
                                            }else{
                                                isMatched5 = false;
                                            }
                                        }
                                    }else{
                                        if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_5__c.trim())){
                                            isMatched5 = true;
                                        }else{
                                            isMatched5 = false;
                                        }
                                    } 
                                }else{
                                    isMatched5 = false;
                                }                                                                      
                            }  
                            if(enlistQWrapper.qNum == 6 ){
                                if(productTestRegObj.Enlistment_Answer_6__c != null){
                                    if(productTestRegObj.Enlistment_Answer_6__c.contains('\n')){
                                        List<String> listAnswers = productTestRegObj.Enlistment_Answer_6__c.split('\n');
                                        for(String str : listAnswers ){
                                            if(setEligibleAnswers.contains(str.trim())){
                                                isMatched6 = true;
                                                break;
                                            }else{
                                                isMatched6 = false;
                                            }
                                        }
                                    }else{
                                        if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_6__c.trim())){
                                            isMatched6 = true;
                                        }else{
                                            isMatched6 = false;
                                        }
                                    }
                                }else{
                                    isMatched6 = false;
                                }                                                                       
                            }
                            if(enlistQWrapper.qNum == 7){
                                if(productTestRegObj.Enlistment_Answer_7__c != null){                                    
                                    if(productTestRegObj.Enlistment_Answer_7__c.contains('\n')){
                                        List<String> listAnswers = productTestRegObj.Enlistment_Answer_7__c.split('\n');
                                        for(String str : listAnswers ){
                                            if(setEligibleAnswers.contains(str.trim())){
                                                isMatched7 = true;
                                                break;
                                            }else{
                                                isMatched7 = false;
                                            }
                                        }
                                    }else{
                                        if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_7__c.trim())){
                                            isMatched7 = true;
                                        }else{
                                            isMatched7 = false;
                                        }
                                    }
                                }else{
                                    isMatched7 = false;
                                }                                                                       
                            } 
                            if(enlistQWrapper.qNum == 8){
                                if(productTestRegObj.Enlistment_Answer_8__c != null){
                                    if(productTestRegObj.Enlistment_Answer_8__c.contains('\n')){
                                        List<String> listAnswers = productTestRegObj.Enlistment_Answer_8__c.split('\n');
                                        for(String str : listAnswers ){
                                            if(setEligibleAnswers.contains(str.trim())){
                                                isMatched8 = true;
                                                break;
                                            }else{
                                                isMatched8 = false;
                                            }
                                        }
                                    }else{
                                        if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_8__c.trim())){
                                            isMatched8 = true;
                                        }else{
                                            isMatched8 = false;                                        
                                        }
                                    } 
                                }else{
                                    isMatched8 = false;      
                                }                                                                      
                            } 
                            if(enlistQWrapper.qNum == 9){
                                if(productTestRegObj.Enlistment_Answer_9__c != null){
                                    if(productTestRegObj.Enlistment_Answer_9__c.contains('\n')){
                                        List<String> listAnswers = productTestRegObj.Enlistment_Answer_9__c.split('\n');
                                        for(String str : listAnswers ){
                                            if(setEligibleAnswers.contains(str.trim())){
                                                isMatched4 = true;
                                                break;
                                            }else{
                                                isMatched4 = false;
                                            }
                                        }
                                    }else{
                                        if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_9__c.trim())){
                                            isMatched9 = true;
                                        }else{
                                            isMatched9 = false;
                                        }
                                    } 
                                }else{                                    
                                    isMatched9 = false;
                                }                                                                      
                            }
                            if(enlistQWrapper.qNum == 10){
                                if(productTestRegObj.Enlistment_Answer_10__c != null){
                                    if(productTestRegObj.Enlistment_Answer_10__c.contains('\n')){
                                        List<String> listAnswers = productTestRegObj.Enlistment_Answer_10__c.split('\n');
                                        for(String str : listAnswers ){
                                            if(setEligibleAnswers.contains(str.trim())){
                                                isMatched5 = true;
                                                break;
                                            }else{
                                                isMatched5 = false;
                                            }
                                        }
                                    }else{
                                        if(setEligibleAnswers.contains(productTestRegObj.Enlistment_Answer_10__c.trim())){
                                            isMatched10 = true;
                                        }else{
                                            isMatched10 = false;
                                        }
                                    } 
                                }else{
                                    isMatched10 = false;
                                }                                                                      
                            }                       
                        }
                    }
                    //end
                }
                //Changes for US230541 
                if(isMatched1 == false || isMatched2 == false || isMatched3 == false || isMatched4 == false|| isMatched5 == false){
                    productTestRegObj.Status__c = 'Rejected';
                    productTestRegObj.Auto_Rejected__c = true;
                }
            }
            //Janrain record update for mobile
            //update address in sf and contact in janrain 
            //user_Profile.accountId;
            system.debug('***userProfileInfo.lastName:'+Lastname);
            
            JSONGenerator genAccount = JSON.createGenerator(true);
            genAccount.writeStartObject();
            boolean updatetrue =false;
            if((userProfileInfo.lastName=='' || userProfileInfo.lastName==null)&& Lastname!=null && Lastname!=System.Label.B2C_PTP_LastNameUnavailable)
            {
                userProfileInfo.lastName=Lastname;
                updatetrue=true;
            }
            if((userProfileInfo.firstName=='' || userProfileInfo.firstName==null)&& Firstname!=null && Firstname!=System.Label.B2C_PTP_FirstnameUnavailable)
            {
                userProfileInfo.firstName=Firstname;
                updatetrue=true;
            }
            if(updatetrue)
            {
                //boolean response = B2C_PTP_UserProfileController.update_JanrainInfo(JSON.serialize(userProfileInfo),strLocale);
                //  if(response==true)
                //{
                if(Firstname!=null && Firstname!='')
                {
                    genAccount.writeStringField('firstName',Firstname);
                }
                
                if(Lastname!=null && Lastname!='')
                {
                    genAccount.writeStringField('lastName',Lastname );  
                }
            }      
            
            system.debug('***userProfileInfo.countryCode:'+userProfileInfo.countryCode);
            String sfMobile = '+' + mobcountryValue + mobValue;
            String udiMobile = mobcountryValue+'-'+mobValue;
            genAccount.writeStringField('PersonMobilePhone',sfMobile );
            genAccount.writeStringField('B2C_PTP_PhoneNumber__c',udiMobile);
            if(strLocale == 'en_US'){
                genAccount.writeStringField('ShippingStreet',houseNumValue +' '+streetValue );
                genAccount.writeStringField('PTP_State_code__c',stateValue );
                 productTestRegObj.ShippingStreet__c=houseNumValue +' '+streetValue;
            }else{
                genAccount.writeStringField('ShippingStreet',streetValue +','+houseNumValue );
                 productTestRegObj.ShippingStreet__c=streetValue +','+houseNumValue;
            }
             productTestRegObj.ShippingCity__c= cityValue;
             productTestRegObj.ShippingPostalCode__c=zipValue;
            genAccount.writeStringField('ShippingCity',cityValue );                
            genAccount.writeStringField('ShippingPostalCode',zipValue );
         /*   if(userProfileInfo.invitationEmail == False)
            {
                genAccount.writeBooleanField('Sent_PTP_Invitation_Email__c',invitationOptIn);
            }*/
            B2C_PTP_CountryStateCombination__c countryState = B2C_PTP_CountryStateCombination__c.getValues(userProfileInfo.countryCode);
            if(countryState != null && countryState.IsStateEnabled__c == true){
                genAccount.writeStringField('ShippingStateCode',stateValue);
                productTestRegObj.ShippingStateCode__c= stateValue;
               } 
            else{
                 genAccount.writeStringField('ShippingStateCode','');
                 productTestRegObj.ShippingStateCode__c='';
                }
             genAccount.writeStringField('ShippingCountryCode',countryValue);   
             productTestRegObj.ShippingCountryCode__c=countryValue;  
             
             if(stateValue!=null && stateValue!='')
                {
                    List<Country_State_Mapping__mdt> csmap=[SELECT MasterLabel FROM Country_State_Mapping__mdt where Country_Code__c=:countryValue and State_Code__c=:stateValue limit 1];
                    if(csmap[0].MasterLabel!=null && csmap[0].MasterLabel!='')
                    productTestRegObj.ShippingState__c=csmap[0].MasterLabel;  
                }              
             if(countryValue!=null && countryValue!='')
                {   
                    productTestRegObj.ShippingCountry__c=getNamefromISVCode('ShippingCountryCode','Account',countryValue);  
                }                           
            genAccount.writeEndObject();
            String strBodyAccount = genAccount.getAsString();
            System.debug('strBodyAccount=='+strBodyAccount);
            //Commented as this not in used.
            //returnStaus = sfAccountUpdateUDI(strBodyAccount,personAccountId);
               
            //if(returnStaus == System.Label.B2C_PTP_AddressUpdated){
                //if account is blacklisted, PTR status should be rejected      
                if(isBlacklisted == true){   
                    productTestRegObj.Status__c = 'Rejected';       
                    productTestRegObj.Blacklisted__c = true;
                    productTestRegObj.Auto_Rejected__c = true;
                    
                }
                insert productTestRegObj;
                if(productTestRegObj.Status__c == 'Rejected'){
                    returnStaus = 'Unfortunately you have not been selected for the test';
                }else{
                    system.debug('cuID'+cuID);
                    if(cuID != null)
                    {
                        Product_Test_Campaign_User__c campaignUser=   [select id,Product_Test__r.Locale__c,Product_Test__c,PTP_Registered_User__c, Status__c from Product_Test_Campaign_User__c where id =: cuID];
                        If(campaignUser.Status__c == 'Pending Confirmation')
                        {
                            campaignUser.Status__c = 'Accepted';
                            update campaignUser;
                        }
                        
                        
                    }
                    returnStaus = 'Enlistment creation is successfull';
                }
            //}      
         
        }
        system.debug('-----> returnStaus try '+returnStaus );
        return returnStaus ;
    }
    catch(Exception exc){
        returnStaus = exc.getMessage() +' '+exc.getLineNumber();
        if(returnStaus.contains(System.Label.B2C_PTP_EnlistTwiceError))
        {
            returnStaus = System.Label.B2C_PTP_EnlistTwiceError;
        }
        system.debug('-----> returnStaus catch'+returnStaus ); 
    }
        return returnStaus ;
 }
    
      @AuraEnabled
    public static B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation getAccountInformationforEnlistment(String strUUID, String strlocale, String strFLE, String userEmail){
        Account searchedAccount;  
        String countryCode,accountId,permiGranted,firstName,lastName,salutation,street,houseNumber,city,state,zip,country,mobile,emailAddress,receiveMarketingEmail,phoneCode,stateCode;
        Boolean perGranted,isBlacklisted,invitationEmail;    
        List<User> listUser = [SELECT Email,FederationIdentifier,UserType,User.ContactId FROM User WHERE
                               Id=: UserInfo.getUserId() AND FederationIdentifier =:strUUID AND UserType = 'CspLitePortal' Limit 1];
        
        if(listUser != null && !listUser.isEmpty()){
            List<Account> listAccount = [SELECT Id,FirstName,PTP_Blacklisted__c,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,
                                         ShippingCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,B2C_PTP_State_Province__c,
                                         ShippingState,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,
                                         Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,
                                         OwnerId,PersonMailingCountryCode,ShippingCountryCode,Sent_PTP_Invitation_Email__c,B2C_PTP_PhoneNumber__c
                                         FROM Account
                                         WHERE PersonContactId =:listUser[0].ContactId];
            system.debug('***listAccount'+listAccount);
            if(listAccount != null && !listAccount.isEmpty()){
                searchedAccount = listAccount[0];
                system.debug('***searchedAccount '+searchedAccount );
            }                               
        }
        else{
            searchedAccount = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID,strFLE,userEmail);
        }
        if(searchedAccount != null){ 
            system.debug('***65');
            if(searchedAccount.ShippingStreet != null && searchedAccount.ShippingStreet.contains(',')){
                String[] streetArray = searchedAccount.ShippingStreet.Split(',');
                if(streetArray != null && streetArray.size() > 0){
                    street = streetArray[0];
                    if(streetArray.size() > 1)
                        houseNumber = streetArray[1];
                }
            }else if(searchedAccount.ShippingStreet != null){
                street = searchedAccount.ShippingStreet;
            }
            
            if(searchedAccount.ShippingCity!= null){
                city = searchedAccount.ShippingCity;
            }
            if(searchedAccount.ShippingStateCode != null){
                state= searchedAccount.ShippingStateCode;
            }
            if(searchedAccount.ShippingPostalCode!= null){
                zip= searchedAccount.ShippingPostalCode;
            }
            if(searchedAccount.ShippingCountryCode!= null){
                countryCode = searchedAccount.ShippingCountryCode;
            }
            if(searchedAccount.ShippingCountry!= null){
                country = searchedAccount.ShippingCountry;
            }
            if(searchedAccount.Id!= null){
                accountId = searchedAccount.Id;
            }
            if(searchedAccount.Other_Phone_Ext__pc!= null){
                phoneCode = searchedAccount.Other_Phone_Ext__pc;
            }
            if(searchedAccount.FirstName != null){
                firstName = searchedAccount.FirstName;
            }
            if(searchedAccount.LastName != null){
                lastName = searchedAccount.LastName;
            } 
            if(searchedAccount.Salutation != null){
                salutation = searchedAccount.Salutation;
            }    
            if(searchedAccount.B2C_PTP_PhoneNumber__c != null){
                mobile = searchedAccount.B2C_PTP_PhoneNumber__c;
            }    
            if(searchedAccount.Permission_Granted__c != null){
                permiGranted = searchedAccount.Permission_Granted__c;
                if(permiGranted == 'Opt In')
                    perGranted = true;
                else
                    perGranted = false;  
            }    
            if(searchedAccount.personemail != null){
                emailAddress = searchedAccount.personemail;
            }    
            isBlacklisted = searchedAccount.PTP_Blacklisted__c;
            invitationEmail = searchedAccount.Sent_PTP_Invitation_Email__c;
        }
        
        List<B2C_PTP_CountryStateCombination__c>  listStateEnabled=  B2C_PTP_CountryStateCombination__c.getAll().values();    
        
        List<B2C_PTP_ContactSupportController.SelectOptionsWrapper> listCountry = new List<B2C_PTP_ContactSupportController.SelectOptionsWrapper>();
        listCountry.add(new B2C_PTP_ContactSupportController.SelectOptionsWrapper(country , country ));
        //commented the existing for loop line and added new, as suggested in APex Guru: US 2273335
        //for ( PicklistEntry entry : Schema.getGlobalDescribe().get( 'Account').getDescribe().fields.getMap().get( 'PersonOtherCountryCode').getDescribe().getPicklistValues() ) {
        for ( PicklistEntry entry : ((SObject)Type.forName('Account').newInstance()).getSObjectType().getDescribe().fields.getMap().get( 'PersonOtherCountryCode' ).getDescribe().getPicklistValues() ) {
            if(entry.getValue() != 'Problem' &&  entry.getValue() != 'Feature Request' && entry.getValue() != 'Question'){
                listCountry.add( new B2C_PTP_ContactSupportController.SelectOptionsWrapper( entry.getValue(), entry.getLabel() ) );
            }
        }
        
        B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation userProfileInfo = new B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation(countryCode,accountId,strUUID,firstName,lastName, salutation, street,
                                                                                                                                                        houseNumber,city,state,zip, country,listCountry,
                                                                                                                                                        mobile,perGranted,emailAddress,phoneCode,listStateEnabled,isBlacklisted,invitationEmail);
        
        return userProfileInfo;
    }
    
       //UDIEnlist
  @AuraEnabled
    public Static String checkEnlistTwiceUDI(String strUUID, String strTestId, String strFLE, String userEmail){
        system.debug('^^^^^***'+strTestId);
        String isEnlistedTwice = 'false';
        Account accObj = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID,strFLE,userEmail);
        System.debug('  accObj   '+accObj);
        List<Product_Test_Registration__c> listEnlistments = [SELECT Id FROM Product_Test_Registration__c 
                                                              WHERE Person_Account__c =: accObj.Id AND Person_Account__r.UUID__c =: strUUID AND Person_Account__r.FLE_Key__c=:String.escapeSingleQuotes(strFLE)
                                                              AND (Product_Test__c =: strTestId OR Product_Test__r.Product_Test_Number__c =: strTestId)];
        if(listEnlistments != null && !listEnlistments.isEmpty()){          
            isEnlistedTwice = 'true';
        }
        //code changes done to clear the user fields page name and product test id populated during login enlist flow
        clearPageRedirectionInfo();
        
        return isEnlistedTwice;
    }
    
    public static String  getNamefromISVCode(String fieldName,String objectName,String isvCode)
    {
        Map<String,String> valueToLabelMap = new Map<String,String>();
        
        //commented the existing for loop line and added new, as suggested in APex Guru: US 2273335
       // for ( PicklistEntry entry : Schema.getGlobalDescribe().get( objectName ).getDescribe().fields.getMap().get( fieldName ).getDescribe().getPicklistValues() ) {
        for ( PicklistEntry entry : ((SObject)Type.forName(objectName).newInstance()).getSObjectType().getDescribe().fields.getMap().get( fieldName ).getDescribe().getPicklistValues() ) {
            valueToLabelMap.put(entry.getValue(),entry.getLabel());
        }
        
        return  valueToLabelMap.get(isvCode);
    }   
    
     @AuraEnabled
    public static EcryptObject encryptDecryptServer(String toDecryptServer){  
    
         EcryptObject en= new EcryptObject('','','');
         B2C_PTP_AkamaiRegistrationHandler.B2C_PTP_LoginDataWrapper WrapObj;
         try{           
             String dedata=decrypt(toDecryptServer);
             WrapObj=(B2C_PTP_AkamaiRegistrationHandler.B2C_PTP_LoginDataWrapper)JSON.deserialize(dedata, B2C_PTP_AkamaiRegistrationHandler.B2C_PTP_LoginDataWrapper.class); 
             en.loc=WrapObj.strlocale;
             en.lang=WrapObj.strlang;
             if(dedata!=null && dedata!='')
             {           
                B2C_PTP_LoginWrapper lWrapObj= getUserWrapper(dedata);       
                if(lWrapObj.dummyUserLogin == true)
                {
               en.enWrapstr=encrypt(JSON.serialize(lWrapObj.enlistLoginWrapObj));
                }
                else
                {
                    throw new AuraHandledException('Enlist Object Error');
                }
                
             }
         }catch(Exception e)
         {
             // System.debug('Exception e '+e);
            throw new AuraHandledException('Exception'+e); 
         }
         System.debug('Encrypted Object '+en);
        return en;
        }
        
        public class EcryptObject{
        @AuraEnabled
        public String enWrapstr{get;set;}
        @AuraEnabled
        public String loc{get;set;}
        @AuraEnabled
        public String lang{get;set;}
       
        
        public EcryptObject(String enWrapstr, String loc, String lang){
            this.enWrapstr = enWrapstr;
            this.loc = loc;
            this.lang = lang;

        }
    }   
    //1044070 Start
    @AuraEnabled
    public static list<B2C_PTP_EnlistmentValidationStructure__mdt> getEnlistmentValidationStructure(String locale){
        // list<ValidStructureWrapper> wraplst = new list<ValidStructureWrapper>();
        //ValidStructureWrapper wrap = new ValidStructureWrapper();
        List<B2C_PTP_EnlistmentValidationStructure__mdt> listEnlistmentValidationStructure = [SELECT id,Active__c,MasterLabel,Allowed_Special_Characters__c,
                                                                                              Field_API_Name__c,Length__c,Error_Message_Characters__c,Error_Message_Length__c,maximumLength__c,minimumLength__c,Help_Text__c FROM B2C_PTP_EnlistmentValidationStructure__mdt where MasterLabel =: locale];
       return listEnlistmentValidationStructure;
    }
    
    @AuraEnabled
    public static String getUserAccountURL(String userEmailId){
        //String userEmailId,or PersonEmail =:userEmailId 
        System.debug('Inside method value 1>>>>'+userEmailId);
        String strLocale;
        List<Account> lstAcc = new List<Account>();
        if(userEmailId != null && userEmailId != '')
        lstAcc = [Select id, name ,UUID__c,Locale__c,PersonEmail from Account where PersonEmail =: userEmailId Limit 1];
        if(lstAcc.size() >0) { strLocale= lstAcc[0].Locale__c;}
        System.debug('strLocale>>>>>>>>>>>'+strLocale);
        return strLocale;
    }
    
    public class ValidStructureWrapper{
        @AuraEnabled
        public Boolean active{get;set;}
        @AuraEnabled
        public String MasterLabel{get;set;}
        @AuraEnabled
        public String AllowedSpecialCharacters{get;set;}
        @AuraEnabled
        public String FieldAPIName{get;set;}
        @AuraEnabled
        public String FormatValue{get;set;}
        @AuraEnabled
        public Decimal Length{get;set;}
        @AuraEnabled
        public Decimal minimumLength{get;set;}
        @AuraEnabled
        public Decimal maximumLength{get;set;}
        @AuraEnabled
        public id Id{get;set;}
       
        
        public ValidStructureWrapper(Boolean active,String MasterLabel, String AllowedSpecialCharacters, String FieldAPIName, String FormatValue, Decimal Length,Decimal minimumLength,Decimal maximumLength, String Id){
            this.active = active;
            this.MasterLabel = MasterLabel;
            this.AllowedSpecialCharacters = AllowedSpecialCharacters;
            this.FieldAPIName = FieldAPIName;
            this.FormatValue = FormatValue;
            this.Length = Length;
            this.minimumLength = minimumLength;
            this.maximumLength = maximumLength;
            this.Id = Id;

        }
         public ValidStructureWrapper(){
            this.active = active;
            this.MasterLabel = MasterLabel;
            this.AllowedSpecialCharacters = AllowedSpecialCharacters;
            this.FieldAPIName = FieldAPIName;
            this.FormatValue = FormatValue;
            this.Length = Length;
            this.minimumLength = minimumLength;
            this.maximumLength = maximumLength;
            this.Id = Id;

        }
    }
    // 1044070 END
}