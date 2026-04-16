/**
@Classname :       B2C_CaseDAO
@Description :     This class is written to perform query/DML operation on Case Object.
@Author:           Anurag Singh
@Last Modified:    05/28/2014
@Date Modified             Modified By             Description of the update
	13-Nov-2020			Anustup Biswal			Updated SOQL to fetch Business Type of Case as per US 1009080
	25-Nov-2020		  	Abhinaba Poddar			Added future method 'call_DA_ReplacementOrderService' as per US 1009080 
	11-Nov-2021			Srijan Saurya			Added d2bWebtocaseRecord for US#1654133 
**/

public with sharing class B2C_CaseDAO {

   
    /**
    @Description: Queries the  PersonAccount Recordtype on the account Object
    @Return:      RecordType(Person Account)
    **/
    public static QueueSobject getCaseQueue(String queueName,String queueSObjectType) {
        QueueSobject queueRecord = new QueueSobject ();
        try {
            /* Missing SR : Snehal Raut : 04-12-19 : Added 50k Query Limit */
            queueRecord = [Select Id,SobjectType,QueueSobject.Queue.Name from QueueSobject q where q.Queue.Name =:queueName and q.SobjectType=:queueSObjectType limit 50000];
        }Catch(Exception e){
          //  catcherror(e);
        }
        return queueRecord;
    }
      
    
     /**
    @Description:Inserts one Case
    @Param:Case
    @return:Case
    **/
   
    public static Case insertNewCase(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation,Case NewCase) {
        List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();
        Database.DMLOptions autoResponseOptions= new Database.DMLOptions();
        autoResponseOptions.EmailHeader.triggerAutoResponseEmail = false;
        Database.DMLOptions dmo = new Database.DMLOptions();
		dmo.assignmentRuleHeader.useDefaultRule= true;
        
        try {
            if(NewCase!=null){
                
                //Insert NewCase;
                NewCase.setOptions(dmo);
				insert NewCase;
                
            }
         } catch(Exception e) {
          WorkOrderClassList.add(WorkOrderInformation);
          B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,e.getStackTraceString() + '..'+ String.valueOf(e));//User Story 1633505:to get complete error line number 
         }
         return NewCase;
     }
     
    /**
    @Description:Inserts one Case 
    @Param:Case
    @return:Case
    **/
    public static List<Case> updateCaseList(List<Case> newCaseList) {
               
        try {
            if(newCaseList.size()>0) {
                update newCaseList;
            }
        }Catch(Exception e){
           // catcherror(e);
        }
        return newCaseList;
    }  
    
    /**
    
    @Description:Get one Case
    @return:List of Accounts
    **/
   
    public static Case getCaseRecord() {
    Case caseRecord;
       try {
           caseRecord = [Select Id, CaseNumber,ContactId, AccountId from Case where Id = :ApexPages.currentPage().getParameters().get('id')];
       }Catch(Exception e){
          //  catcherror(e);
        }
       return caseRecord;
    }
    
    /**
    @Description: Queries the  cases with blank Address fields
    @param: Set of Case Id's
    @Return: list of cases
    **/
    public static List<Case> getcasesWithAddressBlank (Set<Id> caseIdSet) {
        List<Case> casesWithAddressBlankList = new List<Case>();
        try {
            casesWithAddressBlankList = [SELECT Account_Billing_Country__c,Id,IsBillingAddressAccount__c,IsHomeAddressAccount__c,
            IsMailingAddressAccount__c,IsShippingAddressAccount__c FROM Case
             WHERE IsBillingAddressAccount__c = False AND IsHomeAddressAccount__c = False 
             AND IsMailingAddressAccount__c = False AND IsShippingAddressAccount__c = False AND Id =:caseIdSet];
        }Catch(Exception e){
           // catcherror(e);
        }
        return casesWithAddressBlankList;
    }
    
      /**
    @Description:Inserts one Case
    @Param:Case
    @return:Case
    **/
   
    public static Case UpdateCase(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation,Case Caserecord){
        List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();
        try {
            
            Database.DMLOptions dmo = new Database.DMLOptions();
            dmo.assignmentRuleHeader.useDefaultRule = true;
            Caserecord.setOptions(dmo);
            Database.update(Caserecord);
        } catch(Exception e) {
          WorkOrderClassList.add(WorkOrderInformation);
          B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,e.getStackTraceString() + '..'+ String.ValueOf(e));//User Story 1633505:to get complete error line number 
        }
         return Caserecord;
     }
     
       /**
    @Description:Query on Case
    @Param: First Name, Last Name, Email
    @return:Case
    **/
   
    public static Case webtocaseRecord(String firstname, String email, String lastname){
        Case caseObj=new Case();
        try {
          //Story 2413857 CodeModified By Rohit Start
           caseObj= [Select Id, OwnerId,Case_Domain__c, First_Name__c,Business_Type__c, Home_Zip_Postal_Code__c, Home_State_Province__c, Email_Address__c, Home_City__c, Home_Street_Number__c, Home_Country__c,Language__c, Home_Phone__c, Salutation__c, Middle_Name__c, AccountId, Last_Name__c, IsJanRain__c, ContactId,Opt_In__c,SuppliedPhone,Other_Phone__c,Home_House_Number__c,B2B_Sold_to_Cust_Id__c,B2B_Sold_to_Cust_Name__c from Case where Email_Address__c=: email AND First_Name__c=: firstname AND Last_Name__c=: lastname AND IsJanRain__c = false AND (AccountId = null OR AccountId='') limit 1];
           caseObj.Business_Type__c = 'PH'; 
            If(caseObj.SuppliedPhone!= Null && caseObj.SuppliedPhone!= '' ){  //Rohit
              caseObj.Home_Phone__c = caseObj.SuppliedPhone;  
            }
          //Story 2413857 CodeModified By Rohit End
        }Catch(QueryException e){
          // catcherror(e);
        }
        return caseObj;
    }    
       /**
    @Description:Query on Case calling from D2B_WebToCaseService
    @Param: Case Id
    @return:Case
    **/
   // Added by Srijan Saurya on 11 Nov 2021 for US#1654133 
    public static List<Case> d2bWebtocaseRecord(String Id){
       
        List<Case> caseList = new List<Case>();
        try {
          
           caseList = [Select Id, OwnerId, First_Name__c, Case_Domain__c, Home_Zip_Postal_Code__c, Home_State_Province__c, Email_Address__c, Home_City__c, Home_Street_Number__c, Home_Country__c,Language__c, Home_Phone__c, Salutation__c, Middle_Name__c, AccountId, Last_Name__c, IsJanRain__c, ContactId,Opt_In__c,Other_Phone__c,Home_House_Number__c,B2B_Sold_to_Cust_Id__c,B2B_Sold_to_Cust_Name__c from Case where Id=: Id limit 1];
          }Catch(QueryException e){
         //  catcherror(e);
        }
        return caseList;
    }
    
    /**
    @Description : Update list of Cases
    @Param : List of Cases
    @Return : void
    **/
    public static void updateCaseList(List<Task> caseList) {
        try {
            update caseList;
        }Catch(Exception e){
          //  catcherror(e);
        }
    }
    
     /**
    @Description: Queries a list of cases 
    @param: Set of Case Id's
    @Return: list of cases
    **/
    public static List<Case> getcasesCreatedNowList (List<case> caseSet) {
        List<Case> casesCreatedNowList = new List<Case>();
        try {
            casesCreatedNowList = [SELECT Id,Origin,CreatedDate  FROM Case
             WHERE  (Origin='Web' OR Origin='Email') AND CreatedDate=:System.now() AND Id =:caseSet];
        }Catch(Exception e){
          //  catcherror(e);
        }
        return casesCreatedNowList;
    }
    
          /**
    @Description:Query on Case
    @Param: First Name, Last Name, Email
    @return:Case
    **/
   
    public static Case webtocaseRecordDlife(String firstname, String email, String lastname) {
        Case caseObj=new Case();
        try {
          
           caseObj= [Select Id, OwnerId, First_Name__c, Home_Zip_Postal_Code__c, Home_State_Province__c, Email_Address__c, Home_City__c, Home_Street_Number__c, Home_Country__c,Language__c, Home_Phone__c, Salutation__c, Middle_Name__c, AccountId, Last_Name__c, IsJanRain__c, ContactId,Opt_In__c,Other_Phone__c,Home_House_Number__c from Case where SuppliedEmail=: email AND First_Name__c=: firstname AND Last_Name__c=: lastname AND IsJanRain__c = false AND (AccountId = null OR AccountId='')];
        }Catch(Exception e){
          //  catcherror(e);
        }
        return caseObj;
    }
    
          /**
    @Description:Query on Case
    @Param: case Id
    @return:Case
    @Date Modified             Modified By             Description of the update
        13-Nov-2020			Anustup Biswal			Updated SOQL to fetch Business Type of Case as per US 1009080
    **/
   
    public static List<Case> getWorkOrderCase(Set<Id> caseid) {
        List<Case> caseObjList=new List<Case>();
        //Added by Saheli pal, (added field Li_ion_battery_Issue__c)
        try
        {
            caseObjList= [SELECT Account.Name,Business_Type__c,Account.Tax_Number__c,Account.Billing_Township_Borough_Municipality__c,Account.Billing_House_Number__c,Account.Billing_Street__c,Account.Shipping_House_Number__c,Account.Shipping_Street__c,Account.Home_Street__c,Account.Home_House_Number__c,Replacement_Order_Status__c,Ship_To_Consumer__c,Claim_ID__c,Account.BillingCountry,Account.PersonHomePhone,Account.PersonOtherCountry,Account.Phone,Account.Fax,AccountId,View_Order__c,productId,Product__r.Product_Country__c,Lastmodifiedby.name,Lastmodifiedby.alias,lastmodifieddate,Product__r.Brand__c,Product__r.Name,AssetId,Asset.SerialNumber,Asset.PurchaseDate,Asset.Extended_Warranty__c,Asset.Contract_Number__c,Account.Language__c,Account.Salutation,Account.LastName,Account.FirstName,Account.PersonMobilePhone,Account.Middle_Name__c,Account.PersonOtherStreet,Account.PersonOtherPostalCode,Account.PersonOtherState,Account.PersonOtherCountryCode,Account.PersonOtherCity,Account.PersonEmail,
            Account.billingStreet,Send_Case_Number_TNT_Update__c,Account.BillingPostalCode,RO_Sales_Info__c,Language__c,Exchange_By_Model__r.name,Account.BillingCity,Account.BillingCountryCode,Account.BillingState,Account.Other_Email__c,Country__c,CaseNumber,OwnerId,Appointment_Date__c,Condition_Code__c,Symptom_Code__c,Repair_Code__c,Forwarder_Data__c,Tracking_Number__c,Appointment_Time__c,External_Work_Order_Number__c,Error_Description__c,Refund_Amount__c,Consumer_Contribution_Amount__c,Currency_Code__c,Account.Permission_Granted__c,Service_Scenario__c,Work_Order_Creation_Date__c,Work_Order_No__c,Work_Order_Status_Consumer__c,Work_Order_Status__c,Work_Order_Type__c,Work_Order_Warranty__c,Wo_Repair_Code__c,
            Li_ion_battery_Issue__c,Workshop__c,Workshop__r.Claimer_Id__c,Workshop__r.Requires_Combined_Address__c,Workshop__r.Other_Email__c,External_Comments__c,Internal_Comments__c,Workshop__r.House_Number__c,Workshop__r.Type,Workshop__r.Name,Workshop__r.BillingStreet,Workshop__r.BillingPostalCode,Workshop__r.BillingCity,Workshop__r.Phone,Account.RecordType.Name,Replacement_Order_Number__c,RO_Sold_To__c,RO_Ship_To__c,Account.Shipping_Township_Borough_Municipality__c,Account.ShippingStreet,Account.ShippingPostalCode,Account.ShippingCity,Account.ShippingCountry,Account.ShippingCountryCode,Account.BillingStateCode,Account.PersonOtherStateCode,Account.ShippingStatecode,Account.Mailing_Street__c FROM Case where id in:caseId];
        }
        //END
        Catch(Exception e){
          //  catcherror(e);
        }
        return caseObjList;
    }
    
    /**
    @Description: This method queries Work Order and Replacement order with other details of case.
    @Param: case Numer
    @Author: Jairaj Jadhav
    @returntype: Case
	@Date Modified             Modified By             Description of the update
        13-Nov-2020			Anustup Biswal			Updated SOQL to fetch Business Type of Case as per US 1009080
    **/
    public static Case getWorkOrderexistingCaseInfo(String caseNumber) {
    Case workOrderExistingCase;
        try {
            
           workOrderExistingCase = [Select Id,Business_Type__c,Appointment_Time__c,Appointment_Date__c,Forwarder_Data__c,CaseNumber,Condition_Code__c,
               Work_Order_Creation_Date__c,WO_Repair_Code__c,External_Comments__c,Internal_Comments__c,Symptom_Code__c,Error_Description__c,
               External_Work_Order_Number__c,Service_Scenario__c,Work_Order_Warranty__c,Claim_ID__c,View_Order__c,Tracking_Number__c,
               Work_Order_Status__c,Work_Order_Status_Consumer__c,Refund_Amount__c,Currency_Code__c,Consumer_Contribution_Amount__c,
               Exchange_By_Model__c,RO_Sales_Info__c,Send_Case_Number_TNT_Update__c,RO_Sold_To__c,RO_Ship_To__c,Standard_Exchange__c,
               Workshop__c,Workshop__r.id,Workshop__r.Website,Workshop__r.name,Workshop__r.BillingStreet,Workshop__r.BillingPostalCode,
               Workshop__r.BillingCity,Workshop__r.Phone,Workshop__r.PersonEmail,Workshop__r.Claimer_Id__c,
               Product.id,Product.name,Product.brand__c,WO_Last_Update_Date__c,RO_Last_Update__c,
               Exchange_By_Model__r.name,Exchange_By_Model__r.Product_Country__c,
               Asset.id,Asset.SerialNumber,Asset.PurchaseDate,asset.product2.name,Asset.Contract_Number__c,Asset.Extended_Warranty__c,
               AccountID,Account.billingcountrycode,Account.PersonOtherPhone,Account.Id,Account.Type,Account.BillingStreet,
               Account.BillingPostalCode,Account.BillingCity,Account.BillingCountry,Account.BillingState,Account.PersonOtherCountryCode,
               Account.Other_Email__c,Account.PersonMobilePhone,Account.Tax_Number__c,Account.name,Account.RecordTypeid,
               Account.Permission_Granted__c,Account.Language__c,Account.Salutation,Account.LastName,Account.FirstName,
               Account.PersonOtherStreet,Account.PersonOtherPostalCode,Account.PersonOtherCity,Account.PersonOtherCountry,
               Account.PersonOtherState,Account.Phone,Account.PersonEmail,Account.Fax,Account.PersonHomePhone
            from Case where CaseNumber=:caseNumber Limit 1];
        }
        Catch(Exception e){
          //  catcherror(e);
        }
        return workOrderExistingCase;
    }
    
    /**
    @Description: This method queries Work Order with other details of case.
    @Creation Date: 15-04-2015
    @Modified Date: 15-04-2015
    @Author: JAiraj Jadhav
    @Param: External Work Order Number
    @returnType: Case
    @Date Modified             Modified By             Description of the update
    13-Nov-2020			Anustup Biswal			Updated SOQL to fetch Business Type of Case as per US 1009080
    **/
    public static Case getWOCaseByExtWONo(String extWONumber)
    {
        Case wOCase;
        try {
          
            wOCase = [Select Id,Business_Type__c,Appointment_Time__c,Appointment_Date__c,Forwarder_Data__c,CaseNumber,Condition_Code__c,
               Work_Order_Creation_Date__c,WO_Repair_Code__c,External_Comments__c,Internal_Comments__c,Symptom_Code__c,Error_Description__c,
               External_Work_Order_Number__c,Service_Scenario__c,Work_Order_Warranty__c,Claim_ID__c,View_Order__c,Tracking_Number__c,
               Work_Order_Status__c,Work_Order_Status_Consumer__c,Refund_Amount__c,Currency_Code__c,Consumer_Contribution_Amount__c,
               Exchange_By_Model__c,Send_Case_Number_TNT_Update__c,RO_Sales_Info__c,RO_Sold_To__c,RO_Ship_To__c,Standard_Exchange__c,
               Workshop__c,Workshop__r.id,Workshop__r.Website,Workshop__r.name,Workshop__r.BillingStreet,Workshop__r.BillingPostalCode,
               Workshop__r.BillingCity,Workshop__r.Phone,Workshop__r.PersonEmail,Workshop__r.Claimer_Id__c,
               Product.id,Product.name,Product.brand__c,WO_Last_Update_Date__c,
               Exchange_By_Model__r.name,Exchange_By_Model__r.Product_Country__c,
               Asset.id,Asset.SerialNumber,Asset.PurchaseDate,asset.product2.name,Asset.Contract_Number__c,Asset.Extended_Warranty__c,
               AccountID,Account.billingcountrycode,Account.PersonOtherPhone,Account.Id,Account.Type,Account.BillingStreet,
               Account.BillingPostalCode,Account.BillingCity,Account.BillingCountry,Account.BillingState,Account.PersonOtherCountryCode,
               Account.Other_Email__c,Account.PersonMobilePhone,Account.Tax_Number__c,Account.name,Account.RecordTypeid,
               Account.Permission_Granted__c,Account.Language__c,Account.Salutation,Account.LastName,Account.FirstName,
               Account.PersonOtherStreet,Account.PersonOtherPostalCode,Account.PersonOtherCity,Account.PersonOtherCountry,
               Account.PersonOtherState,Account.Phone,Account.PersonEmail,Account.Fax,Account.PersonHomePhone
            from Case where External_Work_Order_Number__c=:extWONumber Limit 1];
        }
        Catch(Exception e){
          //  catcherror(e);
        }
        return wOCase;
    }
    
    
    /**
    @Description:Query on Case
    @Param: Set of asset id
    @return:List of case.
    **/
    public static List<Case> GetopenWOAsset(Set<Id> setassetid, Set<Id> setDealerAccountId) {
    List<Case> ListofopenWOcase=new List<Case>();
        try 
        {           
            /* Missing SR : Snehal Raut : 04-12-19 : Added query limit 50k*/       
            ListofopenWOcase= [Select id,assetid,recordtypeid from case where Work_Order_No__c != null and Work_Order_Status_Consumer__c != 'Order closed' and assetid in:setassetid and AccountId not in :setDealerAccountId limit 50000];
        } 
        Catch(Exception e){
          //  catcherror(e);
        }
        return ListofopenWOcase;
    }
    
    //Common Method for Errorlogging //Code added by Rohit as part of Enhancement.
  /*  public static Void catcherror(exception e)
    {
        Error_Log__c errLogRec = new Error_Log__c(Source__c = 'CaseDAO class Error', Message_Body__c = 'Errors List', Error_Status__c = 'New', Error_Description__c = e.getMessage()+' '+e.getStackTraceString());
        insert errLogRec; 
    }  */

    /**
    @Description:This method will enable asynchronous invocation of B2C_DA_ReplacementOrderInvokeService.DAcaseCalloutMethod
				 from the case trigger
    @Param: Case Id
    @return:None.
    **/   
    @future(callout = true)
    public static void call_DA_ReplacementOrderService(Id caseId){
        B2C_DA_ReplacementOrderInvokeService.DAcaseCalloutMethod(caseId); 
    }
}