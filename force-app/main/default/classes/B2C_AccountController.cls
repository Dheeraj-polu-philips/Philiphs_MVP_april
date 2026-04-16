/***************************************************************************************************************************
Name: B2C_AccountController
Copyright © Philips
============================================================================================================================
Purpose: This class is used to display account info on Case & Chat Transcript pages
============================================================================================================================
Test Class:  B2C_AccountControllerTest
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula	     19/Feb/2024      This class is used to display account info on Case & Chat Transcript pages
2.0			Nithin Vemula		 22/Apr/2024	  Added Case domain in query and assign to wrapper
3.0			Nithin Vemula		 25/July/2024	  Added if condition to fix bug - 3285352 in associateCaseNew method. 
4.0			Nithin Vemula		 19/Feb/2025	  Added new methods getPincodeMatcherRecs & getBussinessAcc (US-3596849)
5.0         Vedha S              28/03/2025        Migration from Salesforce Standard to Enhanced Channel (US-3675499)
***************************************************************************************************************************/

/**
@Description: Method to fetch accountId, CaseId, ProductId
@Param :   record Id, Object Api Name
@return : MemberWrapper
@Author : Nithin Vemula
**/ 
public without sharing class B2C_AccountController {
    @AuraEnabled(cacheable=true)
    public static MemberWrapper getAccount(Id recordId, String objectApiName) {
        MemberWrapper wrapper = new MemberWrapper();
        Id accId;
        if(objectApiName == 'Case'){
            Case ca = [SELECT id, AccountId, Phone_Number__c, No_Info_Account__c, Product__c, Case_Domain__c  FROM Case WHERE Id =: recordId];
                wrapper.accRecId=ca.AccountId;
                wrapper.caseRecId = ca.id;
                wrapper.prodId = ca.Product__c;
                wrapper.casePhone = ca.Phone_Number__c;
            	//Added Case Domain by Nithin Vemula
            	wrapper.caseDomain = ca.Case_Domain__c;
            
            if (ca.Product__c != null) {
                String prodName = [Select Id, Name from Product2 Where Id =:ca.Product__c Limit 1].Name;
                wrapper.assetName = prodName + ' ['+system.now().format()+']';
            }
            
        }
        if(objectApiName == 'LiveChatTranscript'){
            LiveChatTranscript lct = [SELECT id, caseId, Case.Phone_Number__c, Case.Case_Domain__c, Case.AccountId, AccountId, Case.No_Info_Account__c, Case.Product__c FROM LiveChatTranscript WHERE Id =: recordId];
                wrapper.accRecId = lct.Case.AccountId;
                wrapper.caseRecId = lct.caseId;
                wrapper.prodId = lct.Case.Product__c; 
                wrapper.casePhone = lct.Case.Phone_Number__c;
            	wrapper.caseDomain = lct.Case.Case_Domain__c;
        }
        
        if(objectApiName == 'MessagingSession'){
          MessagingSession ms =[select id, Case.Phone_Number__c,Case.Case_Domain__c, Case.AccountId, Case.Product__c from MessagingSession WHERE Id =: recordId];
                wrapper.accRecId = ms.Case.AccountId;
                wrapper.caseRecId = ms.caseId;
                wrapper.prodId = ms.Case.Product__c;
                wrapper.casePhone = ms.Case.Phone_Number__c;
            	wrapper.caseDomain = ms.Case.Case_Domain__c;
        }
        return wrapper;
    }
    
    /**
@Description: Method to account record
@Param :   account Id
@return : Account
@Author : Nithin Vemula
**/ 
    @AuraEnabled(cacheable=true)
    public static Account getAccountRecord(Id accId) {
        Account acc = [SELECT id, Name, LastName, PersonMobilePhone, PersonOtherCountry, Other_Email__c, FirstName, UUID__c, IsFraudConsumer__c, Language__c, Salutation, BillingCountry, Gender__c, PersonEmail, Phone, Permission_Granted__c, PersonHomePhone, PersonOtherPhone, Never_survey__c, Tax_Number__c FROM Account WHERE Id=: accId];
        return acc;
    }
    
     /**
@Description: Method to auto populate account's email in search box
@Param :   
@return : Email
@Author : Navdeep Pundeer

@Description: Method to attact accountId, Product, AssetId to case
@Param :   record Id, Object Api name, accountId, product name, assetId, medicalReason
@return : Case
@Author : Nithin Vemula
**/
    
    @AuraEnabled
    public static Case attachToCase(Id recordId, String objectName, String accountId, String prodName, String assetId){
        String caseId;
        String result;
        caseId = getCaseId(objectName,recordId);
        
        Case csc = new Case();
        csc.Id = caseId;
        
        if(accountId!=null){
            csc.AccountId = accountId;
        	csc.No_Info_Account__c = false;
        }
        if(prodName !=null){
           	Product2 prod = getProductRecord(prodName);
        	if(prod!=null){
           	csc.Product__c =prod.Id; 
        	}
         
        }
        if(assetId!=null){
           csc.assetId = assetId; 
        }
        /*if(medicalReason!=null){
            csc.MDReason__c  = medicalReason;
        }*/
       update csc;
       return csc;
    }
    
/**
@Description: Method to fetch product record
@Param :  product name
@return : Product2
@Author : Nithin Vemula
**/
@AuraEnabled
public static Product2 getProductRecord(String productName){
    String userLocale = [SELECT id, Locale__c  FROM User WHERE id =: UserInfo.getUserId()].Locale__c;
    List<String> userLocals;
    List<Product2> prod;
    if(String.isNotBlank(userLocale)){
        userLocals = userLocale.split(',');
        system.debug('userLocals'+userLocals);
        List<String> localeList = new List<String>();
        for (String str : userLocals) {
            if(String.isNotBlank(str)){
                localeList.add(str.trim());
            }
        }
        
        prod = [SELECT Id,Locale__c, Medical_Device__c, Name, Group_Code__c, Category_Code__c, SubCategory_Code__c FROM Product2 
        WHERE Name =:productName AND isActive = true AND Locale__c IN :localeList AND Product_Type__c != 'Category' LIMIT 1];
    }else{
        prod = [SELECT Id,Locale__c, Medical_Device__c, Name, Group_Code__c, Category_Code__c, SubCategory_Code__c FROM Product2 
        WHERE Name =:productName AND isActive = true AND Product_Type__c != 'Category' LIMIT 1];
    }
 
    if(prod.size()>0){
        return prod[0];
    }
    return null;
}

/**
@Description: Method to assign account id to case
@Param :  recordId, accountId, object Api Name
@return : String
@Author : Nithin Vemula
**/
    @AuraEnabled
    public static String assignAccountId(String recordId, String accountId, String objectApiName){
        String result;
        if(objectApiName == 'Case'){
            Case ca = [SELECT id, accountId, AssetId, No_Info_Account__c FROM Case WHERE id=:recordId];
            if(ca!=null){
                ca.accountId = accountId;
                  ca.No_Info_Account__c = false;
                UPDATE ca;
                result = 'success';
            }
              
        }
        return result;
    }

/**
@Description: Method to fetch account record based on phone or email
@Param :  phone, email
@return : List<Account>
@Author : Nithin Vemula
**/
 
    @AuraEnabled
    public static List<Account> getSFAccountWithPhone(String phone, String email){
        List<Account> accList;
        Id personAccRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();            
        String accQuery = 'SELECT Id, Permission_Granted__c, Other_Email__c,Name, Primary_Phone__c, PersonEmail,Phone,FirstName,LastName,PersonOtherAddress,PersonOtherCountry,PersonOtherPostalCode,BillingCountry,BillingState,BillingPostalCode,ShippingPostalCode,PersonOtherCity,PersonOtherState,PersonOtherStreet,PersonMailingCity,PersonMailingStreet,PersonMailingCountry,PersonMailingState,PersonMailingPostalCode,PersonHomePhone,PersonMobilePhone,PersonOtherPhone,BillingCity,BillingStreet,ShippingStreet,ShippingCity,ShippingCountry,ShippingState,UUID__c,CreatedDate FROM Account ';
        if(phone!=null && phone != ''){
          	//phone = (phone.contains('-')) ? ('%'+phone.replaceAll('-','')) :'%'+ phone;
           accQuery+='WHERE (PersonHomePhone =:phone OR PersonMobilePhone =:phone OR PersonOtherPhone =:phone) AND RecordTypeId =: personAccRecTypeId ORDER BY LastModifiedDate DESC LIMIT 1';
               accList = Database.query(accQuery);
         }
         //Added googlemail/gmail condition as part of US-4159446

        else if(email!=null && email != ''){
           List<String> emailList = email.split('@');
            if(!emailList.isEmpty() && (emailList[1].toLowerCase() == 'gmail.com' || emailList[1].toLowerCase() == 'googlemail.com')){
                String googleEmailText = emailList[0]+'@googlemail.com';
                String gmailText = emailList[0]+'@gmail.com';
                accQuery+='WHERE (PersonEmail =: googleEmailText OR PersonEmail =:gmailText) AND RecordTypeId =: personAccRecTypeId ORDER BY LastModifiedDate DESC LIMIT 1' ;
            }
            else{
                accQuery+='WHERE PersonEmail =: email AND RecordTypeId =: personAccRecTypeId ORDER BY LastModifiedDate DESC LIMIT 1' ;
            }
            accList = Database.query(accQuery);
          }
         return accList;    
    }
    
/**
@Description: This method is used fetch the case Id based on object Api name, record Id
@Param :  object api name, record id
@return : String
@Author : Nithin Vemula
**/
    public static String getCaseId(String objectName, String recordId){
        String caseId;
        if(objectName == 'Case'){
            caseId = recordId;
        }
        if(objectName == 'LiveChatTranscript'){
            List<LiveChatTranscript> lctList = new List<LiveChatTranscript>([select id, CaseId from LiveChatTranscript where id =: recordId]);
            caseId = (String)lctList[0].get('CaseId');
        }
        if(objectName == 'MessagingSession'){
            caseId = [Select Id, CaseId From MessagingSession Where Id =: recordId].CaseId;
        }
        return caseId;
    }


/**
@Description: This method is used to associate hybris order to case
@Param :  caseId, jsonOrderInfo, product name, medical device reason
@return : List<caseExceptionWrapper>
@Author : Nithin Vemula
**/
    @AuraEnabled    
    public static List<caseExceptionWrapper> associateCaseNew (String caseId , string jsonOrderInfo, String prodCode){ 
        List<caseExceptionWrapper> ExcWrapper = new  List<caseExceptionWrapper>();
        String exc = null;
        User u = [SELECT id, Locale__c FROM User WHERE Id = :UserInfo.getUserId()];
        List<Locale__c> userLocale = [Select CCR_Language_Code__c from Locale__c where Name =:u.Locale__c];
        List<Product2> prodWithLocale = new List<Product2>();
        List<Product2> prodWithCountry = new List<Product2>();
        List<Account> a = new List<Account>();
        Case c = new Case();
        String uPhone = null;
        Boolean updateAccount = false;
        String uEmail = null;
        String uuid = null;
        try{
            List<WrapperOrderDetailsController> orderInfo = (List<WrapperOrderDetailsController>)JSON.deserialize(jsonOrderInfo,List<WrapperOrderDetailsController>.class);  
            if(caseid !=null && orderInfo != null && orderInfo.size()>0 ){
                c = [Select Id, Account.UUID__c,Account.personOtherCity, Account.personOtherStreet, Account.PersonOtherCountry, accountId,Account.PersonMobilePhone, Account.PersonEmail, Delivery_Address__c, Site__c, Store__c, Product__c, Phone_Number__c From Case Where Id =:caseId Limit 1];
                c.Order_Number1__c = orderInfo[0].OrderNumber;
                c.Case_Domain__c = 'ONLINE SHOP';
                
                c.Detailed_Order_Status__c = orderInfo[0].DelStatusNew;
                
                if(orderInfo[0].DelAddress != null)
                    c.Delivery_Address__c = orderInfo[0].DelAddress;
                if(orderInfo[0].DelCity != null){
                    if(c.Delivery_Address__c != null)
                        c.Delivery_Address__c = c.Delivery_Address__c + ',';
                    c.Delivery_Address__c =c.Delivery_Address__c +  orderInfo[0].DelCity;
                }
               
                if(orderInfo[0].DelCountry != null){
                    if(c.Delivery_Address__c != null)
                        c.Delivery_Address__c = c.Delivery_Address__c + ',';
                    c.Delivery_Address__c =c.Delivery_Address__c +  orderInfo[0].DelCountry;
                }
                
                if(orderInfo[0].Site != null){
                    
                    c.Site__c = orderInfo[0].Site;
                }
                if(orderInfo[0].Store != null ){
                    c.Store__c = orderInfo[0].Store;
                }
                
                if(orderInfo[0].prodDetailsList != null && orderInfo[0].prodDetailsList.size()>0)
                {
                    c.Tracking_Ids__c = '';
                    for(WrapperProdDetailsController prod : orderInfo[0].prodDetailsList){
                        if(c.Tracking_Ids__c != null && c.Tracking_Ids__c != '' && prod.track != null)
                            c.Tracking_Ids__c = c.Tracking_Ids__c + ', ';
                       if(prod.track != null)
                            c.Tracking_Ids__c = c.Tracking_Ids__c + prod.track;
                    } 
                }
                String fName =orderInfo[0].delFirstName ;
                String lName =orderInfo[0].delLastName ; 
				
                if(orderInfo[0].DelUUID != null && orderInfo[0].DelUUID != 'NA'){
                    uuid = orderInfo[0].DelUUID;
                }                       

                if(orderInfo[0].uEmail != null){
                    uEmail = orderInfo[0].uEmail;
                    uEmail = uEmail.substring(uEmail.lastIndexOf('|')+1); 
				}

                if(orderInfo[0].DelPhone != null ){
                    uPhone = orderInfo[0].DelPhone;                
				}
                        
                if(c.AccountId !=null){
                    Account acc1= new Account();
                    acc1.id = c.AccountId;
                    string accphone = c.Account.PersonMobilePhone;
                   if(c.Account.PersonMobilePhone == null && uPhone != null){
                            acc1.PersonMobilePhone = uPhone;
                            accphone = uPhone;
                            updateAccount = true;
                        } 
                    string accEmail = c.account.PersonEmail;  
                    if(c.account.PersonEmail != uEmail){
                            acc1.PersonEmail = uEmail;
                            accEmail = uEmail;
                            updateAccount = true;
                        }
                    Account acc2;
                    //Added if condition to fix Bug - 3285352 
                    if(updateAccount == true){
                        acc2 = B2C_AccountDAO.getpersonAccountDuplicateCheck(accphone, accEmail, null, null, null);
                    	if(acc2!=null){
                        acc1=acc2;
                        c.accountId = acc2.Id;
                        updateAccount = false;
                    	} 
                    }
                        
                    if(c.account.UUID__c != uuid){
                            acc1.UUID__c = uuid;
                            updateAccount = true;
                        }
                    if(c.account.personOtherCity == null && orderInfo[0].DelCity != null){
                            acc1.personOtherCity = orderInfo[0].DelCity;
                            updateAccount = true;
                        }
                        if(c.account.personOtherStreet == null && orderInfo[0].DelAddress != null){
                            acc1.personOtherStreet = orderInfo[0].DelAddress;
                            updateAccount = true;
                        }
                        if(c.account.PersonOtherCountry == null && orderInfo[0].DelCountry != null){
                             Schema.DescribeFieldResult fieldResult = Account.PersonOtherCountrycode.getDescribe();
                        	List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                        	for( Schema.PicklistEntry f : ple){
                            if(f.getValue() == orderInfo[0].DelCountry){
                                acc1.PersonOtherCountry = f.getLabel();
                                updateAccount = true;
                                break; 
                            	}
                        	}
                            
                        }
                        //end of changes done by nithin
                        if(updateAccount == true)
                            update acc1;
                    	}

            else{
                String phone;
                if(c.Phone_Number__c !=null){
                    phone = c.Phone_Number__c;
                }
                else if(uPhone!=null){
                    phone = uPhone;
                }
                Account acc1 = B2C_AccountDAO.getpersonAccountDuplicateCheck(phone, uEmail, null, null, null);
                
                if(acc1!=null ){
                    
                    c.accountId = acc1.Id;
                    if(acc1.PersonMobilePhone != c.Phone_Number__c && c.Phone_Number__c!=null){
                            acc1.PersonMobilePhone = c.Phone_Number__c;
                            updateAccount = true;
                        }
                    else if(acc1.PersonMobilePhone != c.Phone_Number__c && uPhone!=null){
                        	acc1.PersonMobilePhone = uPhone;
                            updateAccount = true;
                    }
                    if(acc1.UUID__c != uuid){
                            acc1.UUID__c = uuid;
                            updateAccount = true;
                    }
                    if(acc1.personOtherCity == null && orderInfo[0].DelCity != null){
                            acc1.personOtherCity = orderInfo[0].DelCity;
                            updateAccount = true;
                        }
                        if(acc1.personOtherStreet == null && orderInfo[0].DelAddress != null){
                            acc1.personOtherStreet = orderInfo[0].DelAddress;
                            updateAccount = true;
                        }
                        if(acc1.PersonOtherCountry == null && orderInfo[0].DelCountry != null){
                             Schema.DescribeFieldResult fieldResult = Account.PersonOtherCountrycode.getDescribe();
                        	List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                        	for( Schema.PicklistEntry f : ple){
                            if(f.getValue() == orderInfo[0].DelCountry){
                                acc1.PersonOtherCountry = f.getLabel();
                                updateAccount = true;
                                break; 
                            	}
                        	}
                            
                        }
                        //end of changes done by nithin
                        if(updateAccount == true)
                            update acc1;
                    	}
                else{
                    system.debug('came to new account block @@@');
                    Account acc = new Account();
                    acc.firstName = (orderInfo[0].delLastName !=null && orderInfo[0].delLastName !='')?orderInfo[0].delFirstName:'';
                    acc.lastName = (orderInfo[0].delLastName !=null && orderInfo[0].delLastName !='')?orderInfo[0].delLastName:orderInfo[0].delFirstName;
                   	String cEmail = orderInfo[0].uEmail;
                    cEmail = cEmail.substring(cEmail.lastIndexOf('|')+1);
                    acc.PersonEmail= cEmail;
                    if(orderInfo[0].DelUUID!='NA' && orderInfo[0].DelUUID != null){
                    acc.UUID__c = orderInfo[0].DelUUID;}
                    //acc.PersonMobilePhone = orderInfo[0].DelPhone;
                     //Added if/else condition to fix Bug - 3285352  
                    if(c.Phone_Number__c!=null){
                            acc.PersonMobilePhone = c.Phone_Number__c;
                        }
                    else{
                        	acc.PersonMobilePhone = orderInfo[0].DelPhone;
                    }
                    if(orderInfo[0].DelAddress != null){
                        acc.personOtherStreet = orderInfo[0].DelAddress ;
                    }
                    if(orderInfo[0].DelCity != null){
                        acc.personOtherCity = orderInfo[0].DelCity;
                    }
                    
                    if(orderInfo[0].DelCountry != null){
                        Schema.DescribeFieldResult fieldResult = Account.PersonOtherCountrycode.getDescribe();
                        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                        
                        for( Schema.PicklistEntry f : ple){
                            if(f.getValue() == orderInfo[0].DelCountry){
                               
                                acc.PersonOtherCountry = f.getLabel();
                                break;
                            }
                        } 
                    }
                   
                       insert acc;  
                   	   c.accountId = acc.Id;
                	}
                }
            
                
                if(prodCode != null || prodCode != ''){
                    System.debug('prod code -> '+prodCode);
                    List<Product2> prodList = [Select id, Name, ProductCode, Product_Country__c, Language__c from Product2 where Name=:prodCode AND isActive = true]; //Added isActive = true for code optimize of performance improvement
                    System.debug('prodList -> '+prodList);
                    
                    if(prodList != null && prodList.size()>0){
                        if(prodList.size() ==1)
                            c.Product__c = ProdList[0].id;
                        else{
                            for(product2 p : prodList){
                                if(userLocale != null && userLocale.size()>0){
                                    if(p.Language__c == userLocale[0].CCR_Language_Code__c)
                                        prodWithLocale.add(p);
                                }
                                if(p.Product_Country__c == orderInfo[0].DelCountry)
                                    prodWithCountry.add(p);
                            }
                            
                            if(prodWithLocale != null && prodWithLocale.size() >0){
                                c.Product__c = prodWithLocale[0].id;
                                
                            }
                            else if(prodWithCountry != null && prodWithCountry.size() >0){
                                c.Product__c = prodWithCountry[0].id;
                                
                            }
                          
                            else if( prodWithLocale.isEmpty() && prodWithCountry.isEmpty()) {
                                c.Product__c = prodList[0].id;
                                
                            }
                        }
                    }
                }
                 update c;
             
            }
        }
        catch(exception e){
            exc =  e.getMessage();
        }
       
        if(exc != null){
            exc = exc.substringAfter('first error:');
        }
        ExcWrapper.add(new caseExceptionWrapper(c.id, exc));
        
        return ExcWrapper;
    }
    
/**
@Description: This method is used to validate the phone number
@Param :  accphone
@return : boolean
@Author : Nithin Vemula
**/
    @AuraEnabled
    public static boolean checkPhoneFormat(String accphone){
        boolean isvalid = false;
        String x = accphone;
            String phoneRegex = '^[0-9+-]+$';
            Pattern MyPattern = Pattern.compile(phoneRegex);
            Matcher MyMatcher = MyPattern.matcher(x);
            if (MyMatcher.matches()) {
                isvalid = true;
            }
        
           return isvalid;
    }
    
        /**
@Description: Method to fetch b2cPinCodeMatcher records
@Param :  postalCode, magCode
@return : List<WrapperPinCode>
@Author : Nithin Vemula
**/ 
    @AuraEnabled
    public static List<WrapperPinCode> getPincodeMatcherRecs(String postalCode, String magCode) {
        List<Account> acc = new List<Account>();
        List<WrapperPinCode> wpList = new List<WrapperPinCode>();
        List<B2C_Pincode_Matcher__c> pmList= [SELECT id,B2C_Authorized_Service_Center__c ,B2C_Claimer_Id__c ,B2C_GCS_Claimer_Id__c ,B2C_MAG_Code__c ,B2C_Model_Category__c ,B2C_Postal_Code__c ,
            B2C_Reporting_Organization__c ,B2C_Scenario__c FROM B2C_Pincode_Matcher__c WHERE B2C_Postal_Code__c =:postalCode AND B2C_MAG_Code__c=:magCode limit 1];
        if(!pmList.isEmpty()){
            WrapperPinCode wp = new WrapperPinCode();
            wp.claimName = pmList.get(0).B2C_Claimer_Id__c;
            String claimerId = pmList.get(0).B2C_GCS_Claimer_Id__c;
           	acc = B2C_AccountController.getBussinessAcc(claimerId);
            if(acc !=null){
                wp.accountName = acc[0].Name;
                wp.phone = acc[0].Phone;
                wp.billingCity = (!String.isEmpty(acc[0].BillingCity))?acc[0].BillingCity:'null';
                wp.billingCountry = (!String.isEmpty(acc[0].BillingCountry))?acc[0].BillingCountry:'null';
                wp.billingPostalCode = (!String.isEmpty(acc[0].BillingPostalCode))?acc[0].BillingPostalCode:'null';
                wp.billingState = (!String.isEmpty(acc[0].BillingState))?acc[0].BillingState:'null';
                wp.billingStreet = (!String.isEmpty(acc[0].BillingStreet))?acc[0].BillingStreet:'null'; 
                
                wpList.add(wp);
                return wpList;
            }else{
                return null;
            }
        }
        else
        return null;
    }
  
/**
@Description: Method to fetch bussiness account records
@Param :  claimerId
@return : List<Account>
@Author : Nithin Vemula
**/
    public static List<Account> getBussinessAcc(String claimerId){
        List<Account> accList = [SELECT id, Name, Claimer_Id__c, BillingAddress, Phone, BillingCity,
         	BillingCountry,BillingPostalCode,BillingState,BillingStreet FROM Account where Claimer_Id__c =:claimerId LIMIT 1];
        if(!accList.isEmpty()){
            return accList;
        }
        else{
            return null;
        }
    }
    
           /**
@Description: Method to fetch messagingSession records
@Param :   caseId, reocrdId
@return : List<MessagingSession>
@Author : Nithin Vemula
**/
    @AuraEnabled(cacheable=true)
    public Static List<MessagingSession> getMsgSessionRecords(String caseId, String recId, String channelType){
        String msQuery = 'SELECT Id, Name, ConversationId, EndTime, Case.CaseNumber, CaseId, CreatedDate, Owner.Name, MessagingChannel.PlatformType,ChannelType FROM MessagingSession';
         
        if (channelType == 'WhatsApp') {
            msQuery += ' WHERE ChannelType = \'WhatsApp\' AND CaseId =:caseId AND Id !=:recId   AND MessagingChannel.PlatformType = \'Standard\' ORDER BY LastModifiedDate DESC LIMIT 1'; //
        } else if (channelType == 'EmbeddedMessaging') {
            msQuery += ' WHERE ChannelType = \'EmbeddedMessaging\'  AND CaseId =:caseId AND Id !=:recId order by CreatedDate desc';
        }
        List<MessagingSession> msList = new  List<MessagingSession>();
        msList = Database.query(msQuery);
        if(!msList.isEmpty()){
            Map<Id, MessagingSession> msMap = new Map<Id, MessagingSession>();
            for(MessagingSession ms: msList){
                if(!msMap.containsKey(ms.ConversationId) && ms.ChannelType == 'EmbeddedMessaging'){
                    msMap.put(ms.ConversationId, ms);
                }
                else if(ms.ChannelType == 'WhatsApp'){
                    msMap.put(ms.Id, ms);
                }
            }
            system.debug('msMap'+msMap);
            return msMap.values();
        }
        else 
            return null;
    }
    
    public class WrapperPinCode{
        @AuraEnabled
        public String claimName{get;set;}
        @AuraEnabled
        public String accountName{get;set;}
        @AuraEnabled
        public String phone{get;set;}
        @AuraEnabled
        public String billingCity{get;set;}
        @AuraEnabled
        public String billingCountry{get;set;}
        @AuraEnabled
        public String billingPostalCode{get;set;}
        @AuraEnabled
        public String billingState{get;set;}
        @AuraEnabled
        public String billingStreet{get;set;}
        
    }
    
    public class WrapperOrderDetailsController{
        
        @AuraEnabled
        public String OrderNumber{get;set;}
        @AuraEnabled
        public String DatePlaced{get;set;}
        @AuraEnabled
        public String OrderStatus{get;set;}
        @AuraEnabled
        public String DelStatusNew{get;set;}
        
        @AuraEnabled
        public String Store{get;set;}
        @AuraEnabled
        public String Site{get;set;}
        @AuraEnabled
        public String OrderAmount{get;set;}
        @AuraEnabled
        public String OrderDiscount{get;set;}
        @AuraEnabled
        public String DelName{get;set;}
        @AuraEnabled
        public String DelAddress{get;set;}
        @AuraEnabled
        public String DelCode{get;set;}
        @AuraEnabled
        public String DelCity{get;set;}
        @AuraEnabled
        public String DelUUID{get;set;}
        @AuraEnabled
        public String DelPhone{get;set;}
        @AuraEnabled
        public String DelCountry{get;set;}
        @AuraEnabled
        public String DelMode{get;set;}
        @AuraEnabled
        public String DelState{get;set;}
        @AuraEnabled
        public String DelFirstName{get;set;}
        @AuraEnabled
        public String DelLastName{get;set;}
        @AuraEnabled
        public String uEmail{get;set;}
        @AuraEnabled
        public List<String> promotions{get;set;}
        @AuraEnabled
        public List<String> vouchers{get;set;}
        
        @AuraEnabled
        public List<WrapperProdDetailsController> prodDetailsList{ get;set;}
        
        public WrapperOrderDetailsController(String OANumber,String datePlcd,String OrdStat,String Str,String St,
                                             String OAAmount, String disc, String name, String add, String pCode,
                                             String city, String uuid, String phn, String cnty, String status,String mode, String state, 
                                             String firstName, String lastName, String mail, List<String> prom, List<String> vch, 
                                             List<WrapperProdDetailsController> prods){
                                                 this.OrderNumber = OANumber;
                                                 this.DatePlaced = datePlcd;
                                                 this.OrderStatus = OrdStat;
                                                 this.OrderAmount = OAAmount;
                                                 this.DelStatusNew = status;
                                                 this.Store = Str;
                                                 this.Site = St;
                                                 this.OrderDiscount = disc;
                                                 this.DelName = name;
                                                 this.DelAddress = add;
                                                 this.DelCode = pCode;
                                                 this.DelCity = city;
                                                 this.DelUUID = uuid;
                                                 this.DelPhone = phn;
                                                 this.DelCountry = cnty;
                                                 this.DelState = state;
                                                 this.DelFirstName = firstName;
                                                 this.DelLastName = lastName;
                                                 this.uEmail = mail;
                                                 this.promotions = prom;
                                                 this.vouchers = vch;
                                                 this.prodDetailsList = prods;
                                                 this.DelMode = mode;
                                             }   
    } 
    
    
    public class MemberWrapper{
        @AuraEnabled public id accRecId{get;set;}
        @AuraEnabled public Id caseRecId{get;set;}
        @AuraEnabled public Id prodId{get;set;}
        @AuraEnabled public String assetName{get;set;}
        @AuraEnabled public String casePhone{get;set;}
        @AuraEnabled public String caseDomain{get;set;}
    }
    
    public class caseExceptionWrapper{
        @AuraEnabled 
        public String cs;
        @AuraEnabled 
        public String exceptionMessage;
        
        public caseExceptionWrapper(String cs, String exceptionMessage){
            this.cs = cs;
            this.exceptionMessage = exceptionMessage;
        }
    }
    
    public class WrapperProdDetailsController{
        
        @AuraEnabled
        public String prodName{get;set;}
        @AuraEnabled
        public Integer quantity{get;set;}
        @AuraEnabled
        public String Status{get;set;}
        @AuraEnabled
        public String statusDate{get;set;}
        @AuraEnabled
        public String track{get;set;}
        @AuraEnabled
        public String trackUrl{get;set;}
        
        public WrapperProdDetailsController(String name,Integer quan,String st,String sDate, String tr, String urlTrack){
            this.prodName = name;
            this.quantity = quan;
            this.Status = st;
            this.track = tr;
            this.statusDate = sDate;
            this.trackUrl = urlTrack;
        }   
    }
    
    public class AssetWrapper{
      @AuraEnabled public String contractNumber {get;set;}
      @AuraEnabled public String deviceId {get;set;}
      @AuraEnabled public String extendedWarranty {get;set;}
      @AuraEnabled public String id {get;set;}
      @AuraEnabled public String productCatalogLocaleId {get;set;}
      @AuraEnabled public String productId {get;set;}
      @AuraEnabled public String productModelNumber {get;set;}
      @AuraEnabled public String productRegistrationID {get;set;}
      @AuraEnabled public String productSerialNumber {get;set;}
      @AuraEnabled public String purchaseDate {get;set;}
      @AuraEnabled public String purchasePlace {get;set;}
      @AuraEnabled public String registrationChannel {get;set;}
      @AuraEnabled public String registrationDate {get;set;}
      @AuraEnabled public String status {get;set;}
      @AuraEnabled public String userUUID {get;set;}
      @AuraEnabled public String uuid {get;set;}
      @AuraEnabled public String warrantyInMonths {get;set;}
            
    }

}