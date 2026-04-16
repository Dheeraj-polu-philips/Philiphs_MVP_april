/**
 * @Description : This class is an utility class which contains the generic methods and wrapper classes for B2B2C 
 */
public with sharing class B2B2C_Utility{
    
     /**
     * @Description : This is a wrapper class for the picklist values
     * used in B2B2C_SingleSelectPicklist lightning component
     * @Author : Aarti J
     * @User Story : US254775 : Guided Workflow for Subscriber Enrollment
     */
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
   
   /**
     * @Description : This is a wrapper class for the sobject instance and a exception message
     * used in insert/update of records from Enrollment process lightning components
     * @Author : Jayshree
     * @User Story : US254775 : Guided Workflow for Subscriber Enrollment
     */
    public class SobjExceptionWrapper{
        @AuraEnabled 
        public Sobject sobj;
        @AuraEnabled 
        public String exceptionMessage;
        
         public SobjExceptionWrapper(Sobject sobj, String exceptionMessage){
           
           this.sobj = sobj;
           this.exceptionMessage = exceptionMessage;
       
       }
    }
    
    /**
     * @Description : This method is used to get the picklist values from a sobject with the schema describe call
     * used in B2B2C_SingleSelectPicklist lightning component
     * @Author : Aarti J
     * @User Story : US254775 : Guided Workflow for Subscriber Enrollment
     * @ Param : String objectName : sObject API name
     * @ Param : String fieldName : field API name
     * @Last Modified : US2250115 :10-Oct-2022: Abhinaba Poddar:Updated code for performance improvement
     */
   @AuraEnabled
    public static List<SelectOptionsWrapper> getPicklistSelectOptions( String objectName, String fieldName ) {
        
        List<SelectOptionsWrapper> listSelectOptions = new List<SelectOptionsWrapper>();
        listSelectOptions.add(new SelectOptionsWrapper('', System.Label.B2C_PTP_NoneValue));
        
        //for ( PicklistEntry entry : Schema.getGlobalDescribe().get( objectName ).getDescribe().fields.getMap().get( fieldName ).getDescribe().getPicklistValues() ) {
        for ( PicklistEntry entry : ((SObject)Type.forName(objectName).newInstance()).getSObjectType().getDescribe().fields.getMap().get( fieldName ).getDescribe().getPicklistValues() ) {
           
            listSelectOptions.add( new SelectOptionsWrapper( entry.getValue(), entry.getLabel() ) );
        } 
              
        return listSelectOptions ;
    }
    
    /**
     * @Description : This method is used to get the map of picklist values to Label from a sobject with the schema describe call
     * @Author : Aarti J
     * @User Story : US254775 : Guided Workflow for Subscriber Enrollment
     * @ Param : String objectName : sObject API name
     * @ Param : String fieldName : field API name
     * @Last Modified : US2250115 :10-Oct-2022: Abhinaba Poddar:Updated code for performance improvement
     */
    public static Map<String,String> getPicklistValueToLabelMap( String objectName, String fieldName ) {
        
        Map<String,String> valueToLabelMap = new Map<String,String>();
        
        //for ( PicklistEntry entry : Schema.getGlobalDescribe().get( objectName ).getDescribe().fields.getMap().get( fieldName ).getDescribe().getPicklistValues() ) {
        for ( PicklistEntry entry : ((SObject)Type.forName(objectName).newInstance()).getSObjectType().getDescribe().fields.getMap().get( fieldName ).getDescribe().getPicklistValues() ) {
            
            valueToLabelMap.put(entry.getValue(),entry.getLabel());
        }        
        return valueToLabelMap ;
    }
    
    /**
     * @Description : This method is used to get the map of picklist values to Label from a sobject with the schema describe call
     * @Author : Aarti J
     * @User Story : US254775 : Guided Workflow for Subscriber Enrollment
     * @ Param : String objectName : sObject API name
     * @ Param : String fieldName : field API name
     * @Last Modified : US2250115 :10-Oct-2022: Abhinaba Poddar:Updated code for performance improvement
     */
    public static Map<String,String> getPicklistLabelToValueMap( String objectName, String fieldName ) {
        
        Map<String,String> labelLabelMap = new Map<String,String>();
        
        //for ( PicklistEntry entry : Schema.getGlobalDescribe().get( objectName ).getDescribe().fields.getMap().get( fieldName ).getDescribe().getPicklistValues() ) {
        for ( PicklistEntry entry : ((SObject)Type.forName(objectName).newInstance()).getSObjectType().getDescribe().fields.getMap().get( fieldName ).getDescribe().getPicklistValues() ) {
            
            labelLabelMap.put(entry.getLabel(),entry.getValue());
        }        
        return labelLabelMap ;
    }
    
    //constants used in other classes
    
    
    public static final String strPersonAccountRT = 'Person Account';
    
    public static final String strAccountObj = 'Account';
    
    public static final String strAccountShareObj = 'AccountShare';
    public static final String strServiceConShareObj = 'ServiceContractshare';
    public static final String strCaseShareObj = 'CaseShare';
    public static final String strEditAccessLevel = 'Edit';
    
    public static final String strBusinessAccountRT = 'Business Account';
    
    public static final String strShippingCountryCode = 'ShippingCountryCode';
    
    public static final String strShippingStateCode = 'ShippingStateCode';
    
    public static final String stRegion = 'Region';
    public static final String stPostcode = 'Postcode';
    public static final String stCity = 'City';
    public static final String stStreet = 'Street';
    public static final String stCedex = 'Cedex';
    public static final String stSubCity = 'SubCity';
    public static final String stDPS = 'DPS';
    public static final String stTownship = 'Township';
    
    
    public static final String strEnrollmentConsumer_Fields = 
    'Id,Fax,Salutation, ShippingCountryCode,ShippingStateCode,ShippingCity,ShippingCountry,'+
    'ShippingPostalCode,ShippingState,ShippingStreet,'+
    'Shipping_Complex_Facility_Number__pc,Shipping_House_Number__c,Phone_Type__pc,Shipping_Street__c,County__c,House_Number__c,Middle_Name__c,Suffix__pc,TTY_Required__pc, '+
    'Shipping_Township_Borough_Municipality__c,FirstName, LastName, First_Name_Preferred__c, Gender__c, PersonBirthdate,Medical_Conditions_A_L__pc,Allergies__pc,'+
    'PersonEmail, PersonHomePhone,Home_Phone_Ext__pc, PersonMobilePhone ,PersonOtherPhone, Other_Phone_Ext__pc, Phone_Type__c, Language__c,Medical_Conditions_M_Z__pc,'+
    'PersonMailingCountryCode , PersonMailingPostalCode , PersonMailingStateCode , PersonMailingCity ,PersonMailingStreet,Mailing_House_Number__c,'  +
     'PersonOtherCountryCode , PersonOtherPostalCode , PersonOtherStateCode ,PersonOtherCity  ,PersonOtherStreet,Home_Street__c,'+
     'Alternate_Country__c , Alternate_Zip_Postal_Code__c ,Alternate_Township_Borough_Municipality__c, Alternate_City__c,Alternate_Street__c , Alternate_House_Number__c ,'+
      'BillingCountryCode,BillingPostalCode,BillingStateCode ,BillingCity,BillingStreet,Alternate_State__c,CheckContact__c ';
     
    
    public static final String strEnrollmentBusinessAccount_Fields = 'Id,Name, ShippingCountryCode,ShippingStateCode,ShippingCity,ShippingCountry,'+
    'ShippingPostalCode,ShippingState,ShippingStreet,County__c,'+
    'Shipping_Complex_Facility_Number__pc,Shipping_House_Number__c,Shipping_Street__c,House_Number__c,'+
    'Shipping_Township_Borough_Municipality__c,Billing_Township_Borough_Municipality__c,Primary_Phone_Extension__c, Primary_Phone_Status__c, '+
    'Phone, Secondary_Phone__c, Secondary_Phone_Extension__c, Secondary_Phone_Status__c, Fax, Fax_Ext__c, Other_Email__c, Email_Address__c, '+
        'BillingCountryCode,BillingPostalCode,BillingStateCode ,BillingCity,BillingStreet ';
           
       
       //    US269779: added External Id field in query only  
       //    US268649: added Directions_to_Home_1__c field in query 
    public static final String strEnrollmentServiceContract_Fields = 
    'Id,ContractNumber,Primary_Service_Contract__c, Description, Service_Contract_Type__c , AccountId,Account.Name, Program__c,Disenrollment_Reason__c,Additional_Service_Offerings__c,'+
    'Service_Plan__c, Service_Status__c, Auxillary_Status__c, StartDate, Street_1__c, External_System_ID__c,Directions_to_Home_1__c, '+
    'City_1__c, County_1__c, State_1__c, Country_1__c, Zip_1__c, RecordTypeId, Name, Hidden_Key_Location_1__c, Household_Warnings_1__c,Special_Instructions_1__c ';
    
    public static final String strServiceContractRT_ActiveLink  = 'ActiveLink';
    
    public static final String strServiceContractRT_MedicalAlert  = 'Medical Alert Service'; 
    
    public static final String strAccountTypeProgram = 'Program'; 
    
    public static final String strCaseType_Installation = 'New installation';
    
    //US279806 :Removed one licence type and kept only login plus licence.
    public static final List<String> communityLicenseNames = new List<String> {'Customer Community Plus Login'};   
    
    public static boolean isExecuting = false; //variable to avoid recursive trigger call
    
    public static final String priceBookNameForProducts = 'Home Monitoring'; // PriceBook Name from which product will be listed for Selection on AssetAssignment
    
    public static final String portalUSerType = 'PowerCustomerSuccess';
    
    public static final String strEASQueue = 'EAS_Queue';
    public static final String strCaseRT_ManagedServices = 'Managed Services';
    public static final String strAssetStatus_PendingReturn = 'Pending Return';
    public static final String strAssetStatus_Deactive = 'Deactive';
    public static final String strProductCategory_HomeCommunicator = 'Home Communicator';
    public static final String strCaseStatus_Closed = 'Closed';
    public static final String strCaseStatus_Open = 'Open';
    public static final String strCaseOrigin_DeviceInitiated = 'Device Initiated';
    public static final String strCaseDomain_MedicalAlertService = 'Medical Alert Service';
    public static final String strCaseType_ProductRetrieval = 'Product Retrieval';
    public static final String strCaseReason_ProductBeingReturned = 'Product Being Returned';
    public static final List<String> ServiceContract_ActiveStatusList = new List<String> {'Active','New'};
    
    Public static void Accountduplicatecheck(List<Account> lstaccount)
    {
    
            Account acclist = new Account();
            Account acc = lstaccount[0];
            String contracts='';
            List<String> Contracttype = new List<String>();
            
            acclist = B2C_AccountDAO.getpersonAccountInfo(acc.firstname,acc.LastName,acc.PersonEmail,True,acc.PersonMobilePhone,acc.PersonHomePhone);
            system.debug('list is-->'+acclist);
              if(acclist != Null)
              {
                List<ServiceContract> LstSrvcContrct = new List<ServiceContract>();
                LstSrvcContrct = [Select Id,Service_Status__c,Service_Contract_Type__c,createdDate from ServiceContract where AccountId=:acclist.Id and (Service_Status__c=:'New' OR Service_Status__c=:'Active')];
                system.debug('contract is-->'+LstSrvcContrct );
                for(ServiceContract contract : LstSrvcContrct )
                {
                  contracts=contract.Service_Contract_Type__c+','+contracts;
                  Contracttype.add(contract.Service_Contract_Type__c );
                  
                }
                system.debug('acclist.CheckContact__c..'+acclist.CheckContact__c);
                if(!acclist.CheckContact__c)
                {
                    
                    if(LstSrvcContrct.size()>0 && !LstSrvcContrct.IsEmpty())
                    {
                      
                     // String exceptionMessage = 'This subscriber already has an Active Service Contract. Please contact Philips for assistance.'+acclist.Id;
                      String exceptionMessage = Label.B2B2C_ActiveServiceContractCheck;
                      acc.addError(exceptionMessage);
                      
                    }
                    
                    else
                    {
                      //String exceptionMessage = 'No Active Service Contract.'+acclist.Id;
                      String exceptionMessage = Label.B2B2C_NoActiveServiceContractCheck;
                      acc.addError(exceptionMessage);
                    }
                }
              }
    
    }
    
     /**
     * @Description : This method is used to Update the Program code on cases
       for the relevant Service Contract
     * @Author : Chiranjeeb Dhar
     * @User Story : US262340 : Code to Update Program Code on Cases
     */
     
    Public static void updateprogramcode(List<ServiceContract> lstsrvc)
    {
     
      Map<Id,Id> MapContractProgram = new Map<Id,Id>();
    
        Set<Id> srvcid = new Set<Id>();
      List<Case> casetoupdate = new List<Case>();
      for(ServiceContract con: lstsrvc)
      {
        MapContractProgram.put(con.Id,con.Program__c);
        srvcid.add(con.Id);
           
      }
        B2C_Future_Utility.futureupdate(srvcid,MapContractProgram);
        
        /*------commented for BUG fix -----anustup (code called in  B2C_Future_Utility.futureupdate(srvcid,MapContractProgram); for Apex CPU timelimit error)
      List<Case> lstcases = [Select Id,Program__c,Service_Contract__c from case where Service_contract__c In: srvcid ];
        
      for(case casealias : lstcases)
      {
        Id Program = MapContractProgram.get(casealias.Service_Contract__c);
        if(Program != Null)
        {
          casealias.Program__c= program;
          casetoupdate.add(casealias);
        }
      }
        System.debug('anustup--->'+casetoupdate.size());
        //update casetoupdate;
        Database.update(casetoupdate,false);
        
        */
    }
    /**
     * @Description : This method is used to populate the Program Value on Case when 
     a B2B2C case is created from the portal.
     * @Author : Chiranjeeb Dhar
     * @User Story : US262340 : Code to Update Program Code on Cases
     */
    public static void populateprogram(List<Case> lstcase)
    {
      Map<Id,Id> Mapuseraccount = new Map<Id,Id>();
      List<User> lstuser = [Select Id,AccountId,ContactId from User where Id=:userinfo.getUserId()];
      for(User ualias : lstuser)
      {
        Mapuseraccount.put(ualias.Id,ualias.AccountId);
      
      }
      
      for(Case casealias: lstcase)
      {
        
        Id AccountId = Mapuseraccount.get(userinfo.getUserId());
        if(AccountId != Null)
        {
         casealias.Program__c = AccountId;
        } 
      
      }
    
    }
    
    
    /**
     * @Description : This is a wrapper class for the picklist values
     * used in B2B2C_SingleSelectPicklist lightning component
     * @Author : Aarti J
     * @User Story : US254775 : Guided Workflow for Subscriber Enrollment
     */
    public class TrilliumAddressWrapper{
   
       @AuraEnabled 
       public String strCountry;
       @AuraEnabled 
       public String strPostalCode;
       @AuraEnabled 
       public String strState;
       @AuraEnabled 
       public String strCity;
       @AuraEnabled 
       public String strStreet;
       @AuraEnabled 
       public String strCounty;
       @AuraEnabled 
       public String strBorough;
       @AuraEnabled 
       public String strFacility;
       @AuraEnabled 
       public String strHouseNumber;
       //US-2850569:Abhinaba Poddar:18-Oct-2023:Added code:START
       @AuraEnabled 
       public String strStateLabel;
   	   //US-2850569:Abhinaba Poddar:18-Oct-2023:Added code:END
       public TrilliumAddressWrapper(String strCountry, String strPostalCode, String strState, String strCity, String strStreet,
                                       String strCounty, String strBorough, String strFacility){
           
           this.strCountry = strCountry;
           this.strPostalCode = strPostalCode;
           this.strState = strState;
           this.strCity = strCity;
           this.strStreet = strStreet;
           this.strCounty = strCounty;
           this.strBorough = strBorough;
           this.strFacility = strFacility;          
       
       }
   }  
   
   /**
     * @Description : This is a wrapper class for the state-country dependent picklist values
     * used in B2B2C_SingleSelectPicklist lightning component
     * @Author : Aarti J
     */
    public class CountryStateDependency{
        @AuraEnabled 
        public string strCountryCode;
        @AuraEnabled
        public List<SelectOptionsWrapper> selectOptionsWrapperList;
        
        public CountryStateDependency(string strCountryCode, List<SelectOptionsWrapper> selectOptionsWrapperList){
            this.strCountryCode = strCountryCode;
            this.selectOptionsWrapperList= selectOptionsWrapperList;
        }
    }
    
     /**
     * @Description : This method is to fetch records from External Link Metadata type-US278400
     * used in B2B2C_PortalExternalLinks lightning component
     * @Author : Preeti
     */
     @AuraEnabled
    Public static List<B2B2C_Portal_External_Link__mdt> getExternalLinks(){
        List<B2B2C_Portal_External_Link__mdt> extLinks = [Select Label, DeveloperName,URL__c,Display_Order_Number__c from B2B2C_Portal_External_Link__mdt ORDER BY Display_Order_Number__c ASC NULLS LAST];
        return extLinks;
    }
}