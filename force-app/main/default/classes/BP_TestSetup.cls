@isTest
public  class BP_TestSetup {
    static string country = 'United States';
    static String timezone = 'America/Los_Angeles';            
    public static profile profileName(string profileName)
    {
        Profile pf= [Select Id from profile where Name=:profileName]; 
        return pf;
    }
    public static user createUser(string firstName, string lastName,id pf){
        User ohcUser=new User(firstname = firstName, 
                              lastName = LastName, 
                              email = firstName+'.' + 'ohc@test.com', 
                              Username = firstName+'.' + 'ohc@test.com', 
                              EmailEncodingKey = 'ISO-8859-1', 
                              Alias = 'test', 
                              BP_Market__c = 'NAM',
                              TimeZoneSidKey = timezone, 
                              LocaleSidKey = 'en_US', 
                              LanguageLocaleKey = 'en_US', 
                              ProfileId = pf); 
        return ohcUser;
    }
    public static user createBP_admin(string profileName){
        profile p1 = [select Name,id from profile where name=:profileName Limit 1];
        user tempU = new user(ProfileId=p1.Id,FirstName='Test',LastName='Admin',Email='test_'+profileName+'@philips.com',
                              UserName='test_'+profileName+'@philips.com',CommunityNickName='Ja'+profileName.substring(0,4),
                              Alias='J_Hud',IsActive=TRUE,
                              TimeZoneSidKey=timezone,LocaleSidKey='en_US',EmailEncodingKey='UTF-8',
                              LanguageLocaleKey='en_US');
        insert tempU;
        return tempu;
    }
    public static List<BP_Territory__c> territoryMapping(){
        List<BP_Territory__c> ohcTerMapList = new List<BP_Territory__c>();
        OHCTerMapList.add(new BP_Territory__c(BP_District__c='South RM District 3',
                                              BP_Region__c='South',BP_Territory__c='Tampa',
                                              BP_Zip_Code__c='32159-2342',BP_Market__c='NAM',BP_Country__c='US'));
        OHCTerMapList.add(new BP_Territory__c(BP_District__c='Central District 1',
                                              BP_Region__c='Central',BP_Territory__c='Tennessee',
                                              BP_Zip_Code__c='37010-6345',BP_Market__c='NAM',BP_Country__c='US'));
        OHCTerMapList.add(new BP_Territory__c(BP_District__c='South RM District 3',
                                              BP_Region__c='South',BP_Territory__c='Alabama',
                                              BP_Zip_Code__c='31901-3423',BP_Market__c='NAM',BP_Country__c='US'));
        OHCTerMapList.add(new BP_Territory__c(BP_District__c='CAN District 1',
                                              BP_Region__c='Canada',BP_Territory__c='Torrento',
                                              BP_Zip_Code__c='e5r',BP_Market__c='NAM',BP_Country__c='CA'));
        OHCTerMapList.add(new BP_Territory__c(BP_District__c='CAN District 1',
                                              BP_Region__c='Canada',BP_Territory__c='Qubec East',
                                              BP_Zip_Code__c='e6r',BP_Market__c='NAM',BP_Country__c='CA'));
        return OHCTerMapList;
    }
    
    public static List<Account> bulkOhcAcc(){
        List<Account> accList= New List<Account>();
        for(integer i=0;i<=101;i++){
            accList.add(new Account(Name='OHC Account Bulk'+i,BillingPostalCode='37010-4322',BP_is_OHC_Account__c=true,BillingCountry=country,BillingCity='Minisp',BP_Market__c='NAM'));
        }
        return accList;
    }
    Public static List<Account> ohcAccount(){
        List<Account> accList= New List<Account>();
        accList.add(createAccount('OHC Account Test', '37010-4332', 'New York', country, 'US', 'NAM'));
        accList.add(createAccount('OHC Account Test3', '31901-4324', 'Chicago', country, 'US', 'NAM'));
        accList.add(createAccount('OHC Account Test4', '37011-2342', 'Phoenix', country, 'US', 'NAM'));
        accList.add(createAccount('OHC Account Test5', 'J6A 2N9', 'Calgary', 'Canada', 'CA', 'NAM'));
        
        return accList; 
    }
    
    public static Account createAccount(String name, String postalCode, String city, String country, String countryCode, String market) {
        return new Account(
            Name = name,
            BillingPostalCode = postalCode,
            BillingCity = city,
            BP_is_OHC_Account__c = true,
            BillingCountry = country,
            BillingCountryCode = countryCode,
            BP_Market__c = market
        );
    }
    
    public static Opportunity ohcOpportunity(string accId,string sName){
        Id ohcRTId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('BP_Oral_Health_Opportunity').getRecordTypeId();
        Opportunity oppList = New Opportunity(AccountId = accId, RecordTypeId = ohcRTId, CloseDate= system.Today(), name='Opp'+accId,StageName=sName);
        return oppList;
    }
    
    public static order ohcOrder(string accId, string ordNo,id pbID){
        ID recId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('BP_Sales_Order').getRecordTypeId();
        order ord = new order(Status='Complete', BP_Order_No__c=ordNo,AccountId=accId,  
                              EffectiveDate=Date.newInstance(2020, 5, 19), RecordTypeId=recId,Pricebook2Id=pbID);  
        return ord; 
    }
    
    public static product2 ohcProduct(string pName){
        ID recId = Schema.SObjectType.Product2.getRecordTypeInfosByDeveloperName().get('BP_Product_Hierarchy').getRecordTypeId();
        product2 tempPr = new product2(BP_Class_Description__c='Sonicare Marketing', BP_Class_No__c='SC5', 
                                       BP_Commodity_Description__c='Sonicare Marketing', BP_Commodity_No__c='SC51', 
                                       BP_Part_No__c=pName, BP_Product_Line__c='Sonicare', Name=pName,recordTypeId=recId);
        return tempPr; 
    }
    
    public static orderItem ohcOrderItem(string spDt, string dlspDt, id pbeId, string inv,id prodId,id orID){
        orderitem ori = new orderitem(BP_Shipped_Dt__c = DateTime.valueOf(spDt),BP_Daylight_Saving_Dt__c=dlspDt,BP_DLS_Entered_Dt__c=dlspDt, PricebookEntryId=pbeId,
                                      BP_Invoice_No__c=inv, unitprice=400, BP_order_line_skey__c=1, Product2Id= prodId, 
                                      OrderId=orID,  BP_Net_Ext__c=1000.00, Quantity=10, BP_Ext_Price__c=1010.00);	//Abhinaba Poddar:07-Mar-2023:Updated for US-2545180 and added BP_Ext_Price__c
        return ori;                   
    }
    
    public static task createTask(id acc){
        ID recId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('BP_OHC_Task').getRecordTypeId();
        task t = new task(subject='Meeting',whatid=acc,Priority='Low',recordTypeId=recId,Status='Not Started',ActivityDate=system.today()+3);
        return t;
    }
    public static event createEvent(id acc, id conId){
        ID recId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('BP_Record').getRecordTypeId();
        event t = new event(subject='Meeting',whatid=acc,recordTypeId=recId,StartDateTime=system.today(),endDateTime=system.today(),description='Meeting',WhoId=conId);
        return t;
    }
    public static BP_Activities__c createActivity(id acc,id conid){
        BP_Activities__c t = new BP_Activities__c();
        t.BP_Account__c=acc;
        t.BP_Contact__c=conid;
        t.BP_Activity_Class__c='Lunch and Learn + QP';
        t.BP_Activity_Date__c=system.today();
        t.BP_Activity_Type__c='SC/Whitening';
        t.BP_Inbound_Activity__c=false;
        t.BP_Follow_Up_Date__c=system.today();
        t.BP_Role__c='Inside Sales';
        return t;
    }
    
    //Abhinaba Poddar:07-Mar-2023:Added for US-2545180:START
    public static orderItem ohcOrderItem_2(string spDt, string dlspDt, string inv,id prodId,id orID){
        
        orderitem ori = new orderitem(BP_Shipped_Dt__c = DateTime.valueOf(spDt),BP_Daylight_Saving_Dt__c=dlspDt,BP_DLS_Entered_Dt__c=dlspDt,
                                      BP_Invoice_No__c=inv, unitprice=400, BP_order_line_skey__c=1, Product2Id= prodId, 
                                      OrderId=orID,  BP_Net_Ext__c=1000.00, Quantity=10, BP_Order_Line_Unique_Identifier__c = String.valueOf(System.now().millisecond()), BP_Ext_Price__c=1010.00);
        return ori;                   
    }
    //Abhinaba Poddar:07-Mar-2023:Added for US-2545180:END
    //Naresh Chenikkayala :10-Oct-2023:Added for US-2826658:START
    public static user createDACHUser(string firstName, string lastName,id pf){
        User ohcDachUser=new User();
        ohcDachUser.firstname = firstName;
        ohcDachUser.lastName = LastName;
        ohcDachUser.email = firstName+'.' + 'dach@test.com';
        ohcDachUser.Username = firstName+'.' + 'dach@test.com'; 
        ohcDachUser.EmailEncodingKey = 'ISO-8859-1'; 
        ohcDachUser.Alias = 'test';
        ohcDachUser.TimeZoneSidKey = timezone;
        ohcDachUser.LocaleSidKey = 'en_US'; 
        ohcDachUser.LanguageLocaleKey = 'en_US'; 
        ohcDachUser.BP_Market__c = 'DACH';
        ohcDachUser.ProfileId = pf;
        return ohcDachUser;
    }
    
    public static List<BP_Territory__c> territoryMappingDACH(){
        List<BP_Territory__c> ohcDACHTerMapList = new List<BP_Territory__c>();
        ohcDACHTerMapList.add(new BP_Territory__c(BP_District__c='Center-Germany' , BP_Region__c='Center',
                                                  BP_Territory__c='Dortmund Munster',BP_Zip_Code__c='32159',
                                                  BP_Market__c='DACH',BP_Country__c='DE'));
        ohcDACHTerMapList.add(new BP_Territory__c(BP_District__c='North-Germany',BP_Region__c='North',
                                                  BP_Territory__c='Berlin Potsdam',BP_Zip_Code__c='37010',
                                                  BP_Market__c='DACH',BP_Country__c='DE'));
        ohcDACHTerMapList.add(new BP_Territory__c(BP_District__c='South-Germany',BP_Region__c='South',BP_Territory__c='Freiburg',
                                                  BP_Zip_Code__c='31901',BP_Market__c='DACH',BP_Country__c='DE'));
        
        return ohcDACHTerMapList;
    }    
    //Naresh Chenikkayala :10-Oct-2023:Added for US-2826658:END
    
    //Hrisikesh Upadhye: 29-05-2024 added for US-3152832 : START
    public static Account businessAccRec(String name,String market,String countryCode){
        Account acc= new Account();
        acc.name= name;
        acc.BP_Market__c = market;
        acc.BP_is_OHC_Account__c = true;
        acc.BillingCity='Calgary';
        acc.BillingPostalCode='37010';
        acc.BillingCountryCode=countryCode;
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();
        return acc;
    }
    //Hrisikesh Upadhye: 29-05-2024 added for US-3152832 : END
    
    //
    public static BP_Sample_Survey__c sampleSurveyRec(Id accId,String surveyId){
        BP_Sample_Survey__c survey = new BP_Sample_Survey__c(
            BP_Account__c= accId,
            BP_Survey_Id__c = surveyId
        );
        return survey;
    }
    //
}