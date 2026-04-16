public without sharing class B2C_PTP_ContactSupportController{

      
    /**
     * Given an API object and field name, returns list of the picklist values for use in select input.
     */
    @AuraEnabled
    public static List<SelectOptionsWrapper> getPicklistSelectOptions( String objectName, String fieldName ) {
        
        List<SelectOptionsWrapper> listSelectOptions = new List<SelectOptionsWrapper>();
        
        listSelectOptions.add(new SelectOptionsWrapper('--None--', System.Label.B2C_PTP_NoneValue));
        //Commented Below line as suggested in apex guru US 2273335 and modified loop as below 
        //for ( PicklistEntry entry : Schema.getGlobalDescribe().get( objectName ).getDescribe().fields.getMap().get( fieldName ).getDescribe().getPicklistValues() ) {
        for ( PicklistEntry entry : ((SObject)Type.forName(objectName).newInstance()).getSObjectType().getDescribe().fields.getMap().get( fieldName ).getDescribe().getPicklistValues()) {
            if(entry.getValue() != 'Problem' &&  entry.getValue() != 'Feature Request' && entry.getValue() != 'Question' && entry.getValue() != 'Existing Case Chat'){
                listSelectOptions.add( new SelectOptionsWrapper( entry.getValue(), entry.getLabel() ) );
            }
        }        
        return listSelectOptions ;
    }
     
      /**
     * @description : This method is responsible to get all Product Test Records so that 
     *                it could be used to display the latest record and size of list to control disabling of "Load More" button
     * @return      : Returns the result/list of Product Test Records.
     * @Last Modified : Modified on 21-Aug-2018, #CHG0066154 for updating the logic to get the Product Tests on Contact Page.
     */
    @AuraEnabled
    public static List<Product_Test__c> getProductTestPerCountry(String strLocale) 
    {
        String strCountryCode;
        if(strLocale != null){
            strCountryCode = strLocale.substringAfter('_');
        } 
        List<Product_Test__c> allProductTestList = [SELECT Id, Name,
                                                          Product_Imge_URL__c,
                                                          Product_Image__c,                                                          
                                                          Test_Description__c,Product_Detail_Page__c,Product__r.Name
                                                   FROM Product_Test__c 
                                                   WHERE Name != Null                                                        
                                                   AND Product_Country__c =:strCountryCode
                                                   AND (Status__c != 'Closed - Published' AND Status__c != 'Closed - Archived' AND Status__c != 'Draft')];
        return allProductTestList ;
   }
   
   @AuraEnabled
    public static String saveCaseRecord(String strLocale, String selectedType, String selectedProductTest, String selectedSubject,
                                        String selectedComment, String selectedSalutation, String selectedFirstName,
                                        String selectedLastName,String strUUID, String selectedEmail) 
    {
        
        String returnStaus;
        try{
            String strOwnerId;
            String strCountryCode;
            String strFName;
            String strLName;
           List<Account> listPersonAccount = new List<Account>();
            strLocale = strLocale.trim();
            if(strLocale.contains('_'))
              strCountryCode = strLocale.substringAfter('_');          
          
            List<B2C_JanRainSetting__c> listJanRainSetting = B2C_JanRainSetting__c.getall().values();
            if(listJanRainSetting != null && listJanRainSetting.size() > 0 && listJanRainSetting[0] != null){            
                strOwnerId = listJanRainSetting[0].B2C_PTP_Registration_IntUser__c;
            }
            if(selectedFirstName != '' && selectedFirstName != null){
                            strFName = selectedFirstName.trim();
                strFName = strFName.replaceAll( '\\s+', '');
            }
            
            if(selectedLastName != '' && selectedLastName != null){
               strLName = selectedLastName.trim();
            strLName = strLName.replaceAll( '\\s+', '');
            }
            //check FLEKey for person account
            
           /* if(selectedFirstName != null){
                strFName = selectedFirstName.trim();
                strFName = strFName.replaceAll( '\\s+', '');
            }
            selectedLastName = selectedLastName.trim();
            selectedLastName = selectedLastName.replaceAll( '\\s+', '');*/
            selectedEmail = selectedEmail.trim();
            System.debug('strLName>>>>'+strLName);
            System.debug('strFName>>>>'+strFName);
            System.debug('selectedFirstName>>>>'+selectedFirstName);
            System.debug('selectedLastName>>>>'+selectedLastName);
            System.debug('selectedEmail>>>>'+selectedEmail);
            String strFLEKey = strFName + strLName + selectedEmail;
            String strFLEKey2 = System.Label.B2C_PTP_FirstNameUnavailable + System.Label.B2C_PTP_LastNameUnavailable + selectedEmail;
            system.debug('***75strFLEKey :'+strFLEKey);
            system.debug('***strUUID :'+strUUID);
            if(strUUID != null && strUUID != ''){
             listPersonAccount = [SELECT Id, FirstName,UUID__c ,FLE_Key__c,PersonEmail,IsPersonAccount,LastName FROM Account WHERE UUID__c =:strUUID order by CreatedDate desc Limit 1]; 
            }else{
             listPersonAccount = [SELECT Id, FirstName,UUID__c ,FLE_Key__c,PersonEmail,IsPersonAccount,LastName FROM Account WHERE FLE_Key__c =:strFLEKey OR  FLE_Key__c =:strFLEKey2 order by CreatedDate desc Limit 1];
            }
                system.debug('***istPersonAccount :'+listPersonAccount);
            Case caseObj = new Case();
            if(listPersonAccount != null && !listPersonAccount.isEmpty()){ 
                 Account accObj = new Account();
                 accObj.id = listPersonAccount[0].id;
                 accObj.FirstName = strFName;
                accObj.LastName = strLName;
                accObj.personemail = selectedEmail;
                Update accObj;
                if(listPersonAccount[0].UUID__c != Null && listPersonAccount[0].UUID__c !='')
                {
                List<Group> grpList = [SELECT Id,DeveloperName,Type FROM Group WHERE Type = 'Queue' AND DeveloperName = 'PTP_Queue'];
              B2C_PTP_ContactSupportController.creatCase(grpList[0].Id,listPersonAccount[0].Id,strCountryCode,selectedType,selectedProductTest,selectedSubject,selectedComment, selectedSalutation,strFName,strLName,selectedEmail);
                }
            else{
             // caseObj.AccountId = listPersonAccount[0].Id; 
             List<Group> grpList = [SELECT Id,DeveloperName,Type FROM Group WHERE Type = 'Queue' AND DeveloperName = 'PTP_Catch_All_Queue'];
              B2C_PTP_ContactSupportController.creatCase(grpList[0].Id,listPersonAccount[0].Id,strCountryCode,selectedType,selectedProductTest,selectedSubject,selectedComment, selectedSalutation,strFName,strLName,selectedEmail);
                }
               
            }else{
                Account accObj = new Account();
                accObj.FirstName = strFName;
                accObj.LastName = strLName;
                accObj.personemail = selectedEmail;
                accObj.BillingCountryCode = strCountryCode;
                accObj.Salutation = selectedSalutation;
                accObj.Locale__c = strLocale;
                accObj.OwnerId = strOwnerId;
                accObj.BillingCountryCode = strCountryCode ;
                accObj.PersonMailingCountryCode  = strCountryCode;
                accObj.ShippingCountryCode = strCountryCode;
                Id devRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
                accObj.recordtypeId = devRecordTypeId;
                Insert accObj;
               List<Group> grpList = [SELECT Id,DeveloperName,Type FROM Group WHERE Type = 'Queue' AND DeveloperName = 'PTP_Queue'];
               //caseObj.AccountId = accObj.Id;  
               system.debug('***101CaseaccObj:'+caseObj.AccountId); 
                B2C_PTP_ContactSupportController.creatCase(grpList[0].Id,accObj.Id,strCountryCode,selectedType,selectedProductTest,selectedSubject,selectedComment, selectedSalutation,strFName,strLName,selectedEmail);            
            }
           
            
            returnStaus = 'Thank you for your request. We have received your inquiry or your comment.';
         }
         catch(Exception exc)
         {
            String exceptionMessage = exc.getMessage();     
            returnStaus = exceptionMessage;
         }
         return returnStaus;
   }
   
 /*  US282846 Method creatCase Created so that case creation can be handled in future to avoid conflicts and improve performane 
  ** Aurhor : Sunil Dhankhar
  ** Last Modified Date: 21/03/2018 */
  
   @future
   public static void creatCase(string queId,string accId,string strCountryCode,string selectedType,string selectedProductTest,string selectedSubject,string selectedComment,
                                   string selectedSalutation,string selectedFirstName,string selectedLastName,string selectedEmail)
       {
          try
           {
            case caseobj=new case();
            caseObj.AccountId = accId;  
            caseObj.Status = 'New';
            caseObj.PTP_Country__c = strCountryCode;
            Id ptpRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Product Tester').getRecordTypeId();
            caseObj.recordtypeId = ptpRecordTypeId;
            caseObj.Type = selectedType;
            caseObj.Product_Test__C = selectedProductTest;
            caseObj.Subject = selectedSubject;
            caseObj.Description = selectedComment;
            caseObj.Salutation__c = selectedSalutation;
            caseObj.Contact_First_Name__c = selectedFirstName;
            caseObj.Contact_Last_Name__c = selectedLastName;
            caseObj.Email_Address__c = selectedEmail;
            //owner
           // List<Group> grpList = [SELECT Id,DeveloperName,Type FROM Group WHERE Type = 'Queue' AND DeveloperName = 'PTP_Queue'];
            //if(grpList != null && !grpList.isEmpty())
            if(queId != null && queId !='')
            {
             // caseObj.OwnerId = grpList[0].Id;
             caseObj.OwnerId =queId;
            }
            insert caseObj;
         }
         catch(Exception exc)
         {
            String exceptionMessage = exc.getMessage();     
         }   
   }
   
   public class SelectOptionsWrapper{
   
       @AuraEnabled 
       public String pickVal;
       @AuraEnabled 
       public String picklable;
   
       public SelectOptionsWrapper(String pickVal, String picklable){
           
           this.pickVal = pickVal;
           this.picklable = picklable;
       
       }
   }
    
     @AuraEnabled
    public static Account getAccountDetails( String strUUID) {
         Account AccountDetails = [SELECT Id,FirstName,PTP_Blacklisted__c,LastName,personemail,PersonContactId,UUID__c,BillingCountryCode,
                                         ShippingCity,ShippingCountry,Shipping_House_Number__c,ShippingPostalCode,B2C_PTP_State_Province__c,
                                         ShippingState,ShippingStateCode,ShippingStreet,Other_Phone_Ext__pc,
                                         Salutation,Permission_Granted__c,Type_of_products__c,Locale__c,PersonMobilePhone,
                                         OwnerId,PersonMailingCountryCode,ShippingCountryCode,Sent_PTP_Invitation_Email__c,B2C_PTP_PhoneNumber__c
                                         FROM Account
                                         WHERE UUID__c =:strUUID Limit 1];
        
        return AccountDetails; 
    }
}