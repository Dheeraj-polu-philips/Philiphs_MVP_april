/** Author: Wipro
   
   Created Date:       10.11.2014
   
   Last Modified Date: 25.10.2016
  
  * Modification Log ===================================================================================================
   Date: 25/10/2016                                            
   Author: Riddhi  
   Modification description:Added SP1642-US211612: Populating Alternate Address through Trillium Page.



**/  

public class B2C_AutoCompleteDemoExt 
{
    //Declaring Variables
    public String ISOCountry;
    Public Account acct;
    Public static integer count{get;set;}
    Public Account acct1= new Account();
    Public Account accalias{get;set;}
    public Boolean shippingaddress{get;set;}
    public Boolean billingaddress{get;set;}
    public Boolean homeaddress{get;set;}
    public Boolean mailingaddress{get;set;}
    public Boolean alternateaddress{get;set;}  //SP1642:US211612
    public String citypopulate{get;set;}
    public String streetpopulate{get;set;}
    public Boolean Housestreet=false;
    public Boolean Streethouse=false;
    private ApexPages.StandardController stdController;   
    public List<AddressWrapper> address = new List<AddressWrapper>();
    public static string HCB2BManager = 'HC B2B Manager';
    public static string HCB2BSupport = 'HC B2B Support';
    public static string HCReportingManager= 'HC Reporting Manager';
    public static string HCSupportAgent= 'HC Support Agent';
    public static string SRCConsumerAdministrator= 'SRC Consumer Administrator';
    public static string SRCConsumerExperienceManager= 'SRC Consumer Experience Manager';
    public static string SRCConsumerSalesAgent= 'SRC Consumer Sales Agent';
    public static string HCPartnerAdminLoginBased= 'HC Partner Admin Login Based';
    public static string HCPartnerAgentLoginBased= 'HC Partner Agent Login Based';
    public static string HCPartnerAdmin= 'HC Partner Admin';
    public static string HCPartnerAgent= 'HC Partner Agent';
    public static string ACGContentSpecialist = 'ACG Content Specialist';   //US1098919:Abhinaba Poddar:02-Feb-2021:Added code to display fields for the profile 'ACG Content Specialist'
    public String listvalue {get;set;}
    public String Postallistvalue {get;set;}
    public String listvaluestreet {get;set;}
    public String listvaluepostcode{get;set;}
    Public Boolean Hiddeninput{get;set;}
    Public Boolean Dropdown{get;set;}
    Public Boolean userProfile{get;set;}
    Public Boolean Inputhidden{get;set;}
    public Boolean errorValue{get;set;}
    Public Account acctRecType = new Account();
    Public Boolean addressCheck{get;set;}
    Public String DPS{get;set;}
    Public String street{get;set;}
    Public Boolean streetUpdate = false;
    List<Account> lstAcc = new List<Account>();//START:US 2595736: PIL : Technical Debt - Optimize the code for synchronous functions | VF- /apex/B2C_AutoCompleteDemo
  
    public B2C_AutoCompleteDemoExt(ApexPages.StandardController controller) 
    {
        //US157981: Added logic to extend the page for Business account 
        this.acct = (Account)controller.getRecord();
        count = 0;
        acctRecType = [Select RecordType.Name from Account where id=:acct.id];
        
        Id currrentUserId = UserInfo.getProfileId();
        String currentProfileName = [Select Name from Profile where Id =: currrentUserId].Name;
      
        //US1098919:Abhinaba Poddar:02-Feb-2021:Added currentProfileName == ACGContentSpecialist to the below if condition
        if(currentProfileName == HCB2BManager || currentProfileName == HCB2BSupport ||
           currentProfileName == HCReportingManager || currentProfileName == HCSupportAgent ||
           currentProfileName == SRCConsumerAdministrator || currentProfileName == SRCConsumerExperienceManager || currentProfileName == SRCConsumerSalesAgent ||
           currentProfileName == HCPartnerAdminLoginBased || currentProfileName == HCPartnerAgentLoginBased || currentProfileName == HCPartnerAdmin || currentProfileName == HCPartnerAgent || currentProfileName == ACGContentSpecialist){
            userProfile = false;
        } else{
            userProfile = true;
        }
        addressCheck = false;
        if(acctRecType.RecordType.Name == 'Person Account'){
            addressCheck = true;
        }
        //Code for US157981 ends.
        accalias = new Account();
        this.stdController = controller;
        //renderborough= False;
        shippingaddress=False;
        billingaddress=False;
        homeaddress=False;
        mailingaddress=False;
        alternateaddress=False; //SP1642:US211612
        Inputhidden = False;
        //Auto populate Current User's Country
        Id Userid= userinfo.getuserid();
        User u= [Select id,Country,Profile.Name from user where id=:Userid];
        
         if(u.Profile.Name.StartsWith('HC') || u.Profile.Name.StartsWith('ACG'))    //US1098919:Abhinaba Poddar:02-Feb-2021:Added u.Profile.Name.StartsWith('ACG') in this if-block
        {
          Inputhidden=true;
        }
         if(u.Profile.Name.StartsWith('System Administrator'))
        {
          Inputhidden=true;
        }
        //Describe Call to fetch Country ISO Code    
        Map<String,String> maplabelVal=new Map<String,String>();
        Schema.sObjectType objType = Account.getSObjectType(); 
        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();       
        map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
        list<Schema.PicklistEntry> values = fieldMap.get('ShippingCountryCode').getDescribe().getPickListValues();
        for (Schema.PicklistEntry a : values)
        { 
            maplabelVal.put(a.getLabel(), a.getValue()); 
        }           
        ISOCountry = maplabelVal.get(u.Country);
        
        // Making all address fields blank on Trillium Address section          
        acct.ShippingCountryCode= ISOCountry ;
        acct.ShippingPostalcode=null;
        acct.ShippingStateCode=null;
        acct.ShippingCity=null;
        acct.ShippingStreet=null;
        acct.House_Number__c=null;
        acct.Home_Complex_Facility_Name__pc=null; 
        acct.County__c=null;  
        acct.Township_Borough_Municipality__c=null;  
        
        if(acct.ShippingCountryCode =='BR')
        {
          HiddenInput=False;
          DropDown=true;
        }
        else
        {
          HiddenInput=True;
          DropDown=False;
        }
        
    }
    
    public void autopopulate()
    {
        try
        {
            //Describe call to fetch Country and State Code
            Map<String,String> maplabelValState=new Map<String,String>();
            Map<String,String> maplabelVal=new Map<String,String>();
            Schema.sObjectType objType = Account.getSObjectType(); 
            Schema.DescribeSObjectResult objDescribe = objType.getDescribe();       
            map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
            list<Schema.PicklistEntry> values = fieldMap.get('ShippingCountryCode').getDescribe().getPickListValues();
            for (Schema.PicklistEntry a : values)
            { 
                maplabelVal.put(a.getValue(),a.getLabel()); 
            }            
            String AccCountryName = maplabelVal.get(acct.ShippingCountryCode);                   
            list<Schema.PicklistEntry> values1 = fieldMap.get('ShippingStateCode').getDescribe().getPickListValues();  
            for (Schema.PicklistEntry a : values1)
            {   //US-2750204:Abhinaba Poddar:10-Aug-2023:START
                //US 2916035 - Added CountryName in if statements
                if((AccCountryName=='BE' || AccCountryName =='Belgium') && a.getLabel()=='Limburg'){
                    maplabelValState.put(a.getLabel(),'VLI'); 
                }
                else if((AccCountryName=='NL' || AccCountryName =='Netherlands') && a.getLabel()=='Limburg'){
                    maplabelValState.put(a.getLabel(),'LI'); 
                }
                //US-2750204:Abhinaba Poddar:10-Aug-2023:END
                else{
                maplabelValState.put(a.getLabel(),a.getValue());
                }
            }
            //Webservice Callout  
            
            B2C_webservicesGlobaladdressNet.GlobalAddressSoap trilliumService1 = new B2C_webservicesGlobaladdressNet.GlobalAddressSoap();
            string userName1 = Label.B2C_Trillium_Username;
            string password1 = Label.B2C_Trillium_Password;                
            B2C_webservicesGlobaladdressNet.GetCountryListResponse_element countryList1 = new B2C_webservicesGlobaladdressNet.GetCountryListResponse_element();
            if(!test.isrunningtest())
            {
                countryList1 = trilliumService1.GetCountryList(userName1,password1,null);
            }
            else
            {
                B2C_webservicesGlobaladdressNet.ArrayOfOptimaCountry aoc= new B2C_webservicesGlobaladdressNet.ArrayOfOptimaCountry();
                B2C_webservicesGlobaladdressNet.OptimaCountry[] country= new B2C_webservicesGlobaladdressNet.OptimaCountry[]{};
                B2C_webservicesGlobaladdressNet.OptimaCountry opcountry = new B2C_webservicesGlobaladdressNet.OptimaCountry();
                opcountry.CountryISO = 'IN';
                opcountry.CountryName = 'India';
                country.add(opcountry);
                aoc.OptimaCountry = country;
                countryList1 .CountryArray = aoc;
                countryList1 .GetCountryListResult = true;                                 
            }
         
            String ISO='';
            //Code added to support Trillium functionality for Korea November 2018 release : Aarti Jagtap
            //for south korea country names in Trillium and Salesforce are differrent 
            //with these 2 new custom labels, country names will be compared
            if(AccCountryName == System.Label.B2C_KoreaCountryName_SF){ 
              AccCountryName = System.Label.B2C_KoreaCountryName_Trillium ;
            }
            //code change end
            for(B2C_webservicesGlobaladdressNet.OptimaCountry loopVar : countryList1.CountryArray.OptimaCountry)
            {            
                String abc= loopVar.CountryName;
                if(abc==AccCountryName )
                {
                    ISO= loopVar.CountryISO;
                    //Code added to support Trillium functionality for Japan April 2019 release : Aarti Jagtap
                    //for JApan ISO codes referred in Trillium(JP2) and Salesforce(JPN) are differrent 
                    //with these 2 new custom labels, ISO codes will be compared
                    
                    if(ISO == System.Label.B2C_JapanSFISO){
                        ISO = System.Label.B2C_JapanTrilliumISO;
                    }
                    break;
                }            
            }
            //ISO = 'JP2';
            //Array that returns the response parameters            
            String[] OFTCodes= new String[]{}; 
            List<String> Autopopulateadd= new List<String>();       
            OFTCodes.add('Region');
            OFTCodes.add('Postcode');
            OFTCodes.add('City');
            OFTCodes.add('Street'); //US-2830061:Abhinaba Poddar:03-Oct-2023:Un-commented this code
            OFTCodes.add('Cedex');
            if(acct.ShippingCountryCode=='BR')
            {
            OFTCodes.add('DPS');
            }
            if(acct.ShippingPostalcode!=null)    
                address = populateaddress(acct.ShippingPostalcode , userName1, password1, ISO, OFTCodes); 
            //Auto population on text field if unique result is returned    
            if(address.size()>0)
            {    
                acct.ShippingCity=null;
                acct.ShippingStreet=null;
                acct.Township_Borough_Municipality__c=null;
                
                
                if(acct.ShippingCountryCode == 'US' || acct.ShippingCountryCode == 'AU' || acct.ShippingCountryCode == 'BR')
                    acct.ShippingStateCode= address[0].State;
                else
                    acct.ShippingStateCode= maplabelValState.get(address[0].State);
                Set<String> cityset= new Set<String>();
                for(AddressWrapper addr1 : address)
                {
                    cityset.add(addr1.city);
                }
                if(cityset!=null)
                {
                    if(cityset.size()==1)
                        acct.ShippingCity = address[0].City;
                }
                       
                acct.County__c= address[0].Borough;
                //if(address.size()==1 && address[0].Street!=null
                if(address[0].Street!=null && address[0].Street!=''){   //US-2830061:Abhinaba Poddar:03-Oct-2023:Commented above if-statement and added this if-statement
                    acct.ShippingStreet = address[0].Street;
                    this.street = address[0].Street;
                }
            }
            else
            {
                //Error Handling
                ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,'Postal Code does not exist.');
                ApexPages.addMessage(myMsg);        
            }   
          
        }     
        catch(Exception e)
        {
            //Error Handling    
            ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,'Oops there is an error in the connection. Please try again');
            ApexPages.addMessage(myMsg);
        }         
    }   
    
  
    
    public list<selectoption> getoptionlist()
    {
        //This selectlist is used to display multiple cities on autopopulate   
        Boolean option1=false;  
        list<selectoption> listofcity = new list<selectoption>();
        for(AddressWrapper addr1 : address)
        {
            if(addr1.City!=null && addr1.City!='')
            {
                option1=true;
                break;   
            }    
        }
        if(option1==true)
            listofcity.add(new selectoption('--None--','--Please Select--'));
        else   
            listofcity.add(new selectoption('--None--','--None--'));
        Set<String> SetofCityName = new Set<String>();        
        for(AddressWrapper addr : address)
        {
            if(addr.City!=null && addr.City!='')
            SetofCityName.add(addr.City);
        }
                
        for(String s: SetofCityName)
        {
            listofcity.add(new selectoption(s,s));
        } 
        listofcity.sort(); 
        return listofcity;
    } 
    
    public list<selectoption> getPostaloptionlist()
    {
        //This selectlist is used to display 3 digit Postal Code extension.
        list<selectoption> listofpostcodeext = new list<selectoption>();
        if(acct.ShippingCountryCode=='BR')
        {
        Boolean option1=false;  
        
        for(AddressWrapper addr1 : address)
        {
            if(addr1.DPS!=null && addr1.DPS!='')
            {
                option1=true;
                break;   
            }    
        }
        if(option1==true)
            listofpostcodeext.add(new selectoption('--None--','--Please Select--'));
        else   
            listofpostcodeext.add(new selectoption('--None--','--None--'));
        Set<String> SetofCityName = new Set<String>();        
        for(AddressWrapper addr : address)
        {
            if(addr.DPS!=null && addr.DPS!='')
            SetofCityName.add(addr.DPS);
        }
                
        for(String s: SetofCityName)
        {
            listofpostcodeext.add(new selectoption(s,s));
        } 
        listofpostcodeext.sort(); 
        
        return listofpostcodeext;
        }
        return Null;
        
    }
    
    public list<selectoption> getoptionliststreet()
    {
        //This selectlist is used to display multiple street on autopopulate
        Boolean option=false;
        list<selectoption> listofstreet = new list<selectoption>();
        Set<String> SetofStreetName = new Set<String>();        
        for(AddressWrapper addr1 : address)
        {
            if(addr1.Street!=null && addr1.Street!='')
            {
                option=true;
                break;   
            }    
        }
        /*if(option==true)
            listofstreet.add(new selectoption('--None--','--Please Select--'));
        else
            listofstreet.add(new selectoption('--None--','--None--'));*/
        //US-2830061:Abhinaba Poddar:04-Oct-2023:Commented above code and added below new code - START
        if(option==false){
            listofstreet.add(new selectoption('--None--','--None--'));
        }
        else{
            for(AddressWrapper addr : address)
            {
                if(addr.Street!=null && addr.Street!='')
                    SetofStreetName.add(addr.Street);
            }        
            for(String s: SetofStreetName)
            {
                listofstreet.add(new selectoption(s,s));
            } 
            listofstreet.sort();    
        }
        //US-2830061:Abhinaba Poddar:04-Oct-2023:Commented above code and added below new code - END
        return listofstreet;
    }
    
    public list<selectoption> getoptionlistpostcode()
    {        
        list<selectoption> listofpostcode = new list<selectoption>();
        listofpostcode.add(new selectoption('--None--','--None--'));
        Set<String> SetofPostCodeName = new Set<String>();        
        for(AddressWrapper addr : address)
        {
            if(addr.postcode!=null && addr.postcode!='')
                SetofPostCodeName.add(addr.postcode);
        }           
        for(String s: SetofPostCodeName)
        {
            listofpostcode.add(new selectoption(s,s));
        }  
        return listofpostcode;
    } 
    
    public static list<AddressWrapper> PopulateAddress(String value, String userName,String password, String countrySelected, String[] stringOFT)
    {
        //Webservice request and response elements      
        List<AddressWrapper> wrp3 = new List<AddressWrapper>();
        B2C_webservicesGlobaladdressNet.SelectV2010Q2_element selectreq =new B2C_webservicesGlobaladdressNet.SelectV2010Q2_element();
        B2C_webservicesGlobaladdressNet.ArrayOfCriteria criteriaArray= new B2C_webservicesGlobaladdressNet.ArrayOfCriteria();
        B2C_webservicesGlobaladdressNet.Criteria[] criteriaObj = new B2C_webservicesGlobaladdressNet.Criteria[] {};
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj1 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.ArrayOfOFT OFTArray= new B2C_webservicesGlobaladdressNet.ArrayOfOFT();
        String[] OFTstringarray = new String[]{};
        String[] OFTString ;
        String Postalcode;
        B2C_webservicesGlobaladdressNet.GlobalAddressSoap req= new B2C_webservicesGlobaladdressNet.GlobalAddressSoap();
        selectreq.username = userName;
        selectreq.password =  password;
        selectreq.CountryISO = countrySelected ;
        selectreq.Distinct = true;
        selectreq.Sorted = true;
        selectreq.Start = 1;
        if(countrySelected == 'BRA')
        {
          selectreq.MaxResults = 500;
        }
        else
        {
        selectreq.MaxResults = 100;
        }
        //BUG-2881304:Abhinaba Poddar:06-Nov-2023:Added fix - START
        List<String> valueStrList = value.split('-');
        criteriaObj1.setCriteriaValue = valueStrList[0];
        //BUG-2881304:Abhinaba Poddar:06-Nov-2023:Added fix - END
        criteriaObj1.setCriteriaSearchType = 'OPTIMA_EXACT_SEARCH';
        OFTString = stringOFT;
        OFTstringarray=OFTString;
        OFTArray.OFT = OFTstringarray;
        criteriaObj1.addCriteriaFields = OFTArray;
        criteriaObj.add(criteriaObj1);
        criteriaArray.Criteria = criteriaObj;
        selectreq.Criteria = criteriaArray;
        selectreq.ReturnFields = OFTArray;
        
        B2C_webservicesGlobaladdressNet.COptimaOptionSet optimaset= new B2C_webservicesGlobaladdressNet.COptimaOptionSet();
        B2C_webservicesGlobaladdressNet.ArrayOfCOptimaOption optimaoption= new B2C_webservicesGlobaladdressNet.ArrayOfCOptimaOption();
        B2C_webservicesGlobaladdressNet.COptimaOption[] arrayoptimaalias= new B2C_webservicesGlobaladdressNet.COptimaOption[]{};
        B2C_webservicesGlobaladdressNet.COptimaOption optimaalias= new B2C_webservicesGlobaladdressNet.COptimaOption();
        optimaalias.OptionNumber= 'SearchTimeout';
        optimaalias.OptionValue= 20;
        arrayoptimaalias.add(optimaalias);
        optimaoption.COptimaOption= arrayoptimaalias;
        optimaset.Options= optimaoption;        
        selectreq.Options = optimaset;
        
        //B2C_webservicesGlobaladdressNet.SelectResponse_element selectresponse = new B2C_webservicesGlobaladdressNet.SelectResponse_element();
        B2C_webservicesGlobaladdressNet.SelectV2010Q2Response_element selectresponse = new B2C_webservicesGlobaladdressNet.SelectV2010Q2Response_element();
        if(!test.isrunningtest())
        {
            selectresponse = req.SelectV2010Q2(selectreq.username , selectreq.password, selectreq.CountryISO, criteriaArray, OFTArray, selectreq.Distinct, selectreq.Sorted, selectreq.Start, selectreq.MaxResults,selectreq.Options,null);
         
        }
        else
        {
            //1st static response for test class
            B2C_webservicesGlobaladdressNet.ArrayOfContact arrcontact = new  B2C_webservicesGlobaladdressNet.ArrayOfContact();
            B2C_webservicesGlobaladdressNet.Contact[] contactinfo = new B2C_webservicesGlobaladdressNet.Contact[]{};
            B2C_webservicesGlobaladdressNet.Contact contact = new B2C_webservicesGlobaladdressNet.Contact();
            contact.Street= 'Boulevard Ave'; 
            contact.city= 'Los Angeles';
            contact.Region = 'MG';
            contact.PostCode= '90001';
            contact.DPS='123';
            contactinfo.add(contact);
            arrcontact.Contact = contactinfo;
            selectresponse.tmpContacts = arrcontact;
            //selectresponse.SelectResult = true;
        }
        for(B2C_webservicesGlobaladdressNet.Contact  loopVar : selectresponse.tmpContacts.Contact)
        {
            if (loopVar.Region!=null && loopVar.City != Null && loopVar.PostCode != Null && loopVar.Street!='' && loopVar.Street!=Null) //US-2850569:20-Oct-2023:Abhinaba Poddar:Added Street field in if-block
            {
                AddressWrapper w3 = new AddressWrapper(loopVar.Region,loopVar.City,loopVar.PostCode,loopVar.Street,loopVar.Cedex,loopVar.SubCity,loopVar.DPS);
                wrp3.add(w3);
            }
        }       
        //US-2850569:20-Oct-2023:Abhinaba Poddar:Added below code:START
        if(wrp3.size()<1){
            for(B2C_webservicesGlobaladdressNet.Contact  loopVar : selectresponse.tmpContacts.Contact)
            {
                if (loopVar.Region!=null && loopVar.City != Null && loopVar.PostCode != Null)
                {
                    AddressWrapper w3 = new AddressWrapper(loopVar.Region,loopVar.City,loopVar.PostCode,loopVar.Street,loopVar.Cedex,loopVar.SubCity,loopVar.DPS);
                    wrp3.add(w3);
                }
            }
        }
        //US-2850569:20-Oct-2023:Abhinaba Poddar:Added below code:END
        return wrp3;     
      
    }
    
    
    
    public Pagereference PostalRender()
    {
      acct.ShippingStateCode=Null;
      //US-2830061:Abhinaba Poddar:04-Oct-2023:Added code:START
      acct.ShippingCity=Null;
      acct.ShippingStreet=Null;
      this.listvaluestreet = Null;
      this.listvalue = Null;
      this.DPS = Null;
      this.listvalue = Null;
      this.Postallistvalue = Null;
      this.Street=Null;
      //US-2830061:Abhinaba Poddar:04-Oct-2023:Added code:END
      count=0;
      if(acct.ShippingCountryCode =='BR')
        {
          HiddenInput=False;
          DropDown=true;
        }
        else
        {
          HiddenInput=True;
          DropDown=False;
        }
        
        return Null;
    }
    
    public pagereference dosave()
    {
        try
        {
            //Save the address to different address section based on the checkboxes checked.
            Id AccountId = stdController.getId();
            String tsid= Apexpages.currentPage().getParameters().get('tsid');
            acct1.Id= AccountId;
          
            Account acctRecType1 = new Account();
            acctRecType1 = [Select RecordType.Name from Account where id=:acct1.id];
            
            
            errorValue = false;
            Housestreet=false;
            Streethouse=false;
            //Fetch the format of street from custom settings
            List<B2C_Trillium_HouseNumStreet__c> HouseStreetformat = B2C_Trillium_HouseNumStreet__c.getAll().values();
            List<B2C_Trillium_StreetHouseNum__c> StreetHouseformat = B2C_Trillium_StreetHouseNum__c.getAll().values();
            for(B2C_Trillium_HouseNumStreet__c alias:HouseStreetformat)
            {
                if(alias.country__c==acct.ShippingCountryCode)
                {
                    Housestreet=true;
                    break;
                }
            }
            if(Housestreet==false)
            {
                for(B2C_Trillium_StreetHouseNum__c alias:StreetHouseformat)
                {
                    if(alias.country__c==acct.ShippingCountryCode)
                    {
                        Streethouse=true;
                        break;
                    }
                }   
            }
            //Populate shipping address
            if(ShippingAddress == True)
            {
                acct1.ShippingCountryCode = acct.ShippingCountryCode;
              
                //if(Postallistvalue==Null || Postallistvalue=='' || Postallistvalue=='--None--')
                if(DPS==Null || DPS=='')    //US-2799457:Abhinaba Poddar:23-Sep-2023:Commented above if-block and added this new if-block
                {
                acct1.ShippingPostalCode = acct.ShippingPostalCode;
                }
                else
                {
                 //acct1.ShippingPostalCode = acct.ShippingPostalCode+'-'+Postallistvalue;
                 acct1.ShippingPostalCode = acct.ShippingPostalCode+'-'+DPS;    //US-2799457:Abhinaba Poddar:23-Sep-2023:Commented above code and added this new code
                }
                acct1.ShippingStateCode = acct.ShippingStateCode;
                if(addressCheck ==True)
                {
                acct1.Shipping_Complex_Facility_Number__pc=acct.Home_Complex_Facility_Name__pc;
                }
                acct1.Shipping_Township_Borough_Municipality__c=acct.Township_Borough_Municipality__c;
                if(acct.ShippingCity!=null)
                {
                    acct1.ShippingCity = acct.ShippingCity;         
                }     
                else
                {
                    acct1.ShippingCity = ((listvalue==null || listvalue=='--None--')?'':listvalue);
                }
                acct.ShippingStreet = this.Street;              
                if(acct.ShippingStreet != Null)
                {   
                    if(acct.House_Number__c != Null)
                    {
                        if(Streethouse==true)
                        {
                            acct1.ShippingStreet = ((acct.ShippingStreet==null)?'':acct.ShippingStreet)+ ' ' +acct.House_Number__c;
                        }
                        else if(Housestreet==true)
                        {
                            acct1.ShippingStreet = acct.House_Number__c+' '+((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        }
                        else{
                            acct1.ShippingStreet = acct.ShippingStreet; 
                        }
                        //seperate fields for street and hno
                        //acct1.Shipping_Street__c = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        acct1.Shipping_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                        
                    }
                    else
                    {
                        //acct1.ShippingStreet = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        acct1.ShippingStreet = acct.ShippingStreet;
                        acct1.Shipping_Street__c = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                    }       
                }
                else
                {  // acct.ShippingStreet = this.Street;
                    if(acct.House_Number__c != Null)
                    {
                        if(Streethouse==true)
                        {
                            acct1.ShippingStreet = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet)+ ' ' +acct.House_Number__c;
                        }
                        else if(Housestreet==true)
                        {
                            acct1.ShippingStreet = acct.House_Number__c+' '+((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        }
                        //seperate fields for street and hno
                        acct1.Shipping_Street__c = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Shipping_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }      
                    else
                    {
                        acct1.ShippingStreet = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Shipping_Street__c = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Shipping_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }
                } 
                if((acct.ShippingStreet != Null && acct.ShippingStreet != '') && (acct.House_Number__c != Null && acct.House_Number__c != ''))
                {
                    acct1.Validated_Shipping_Address__c = true;
                }
                else
                {
                    acct1.Validated_Shipping_Address__c = false;
                }
                acct1.TempShippingSplitCheck__c = true;
            } 
            //Populate Billing Address 
            if(BillingAddress == True)
            {
                acct1.BillingCountryCode = acct.ShippingCountryCode;
                //if(Postallistvalue==Null || Postallistvalue==''|| Postallistvalue=='--None--')
                if(DPS==Null || DPS=='')    //US-2799457:Abhinaba Poddar:23-Sep-2023:Commented above if-block and added this new if-block
                {
                acct1.BillingPostalCode = acct.ShippingPostalCode;
                }
                else
                {
                 //acct1.BillingPostalCode = acct.ShippingPostalCode+'-'+Postallistvalue;
                 acct1.BillingPostalCode = acct.ShippingPostalCode+'-'+DPS; //US-2799457:Abhinaba Poddar:23-Sep-2023:Commented above code and added this new code
                }
                acct1.BillingStateCode = acct.ShippingStateCode;
                if(addressCheck ==True)
                {
                acct1.Billing_Complex_Facility_Number__pc=acct.Home_Complex_Facility_Name__pc;
                }
                acct1.Billing_Township_Borough_Municipality__c=acct.Township_Borough_Municipality__c;
                if(acct.ShippingCity!=null)
                {
                    acct1.BillingCity = acct.ShippingCity;  
                }    
                else
                {
                    acct1.BillingCity = ((listvalue==null || listvalue=='--None--')?'':listvalue);
                }         
                if(acct.ShippingStreet != Null)
                {   //acct.ShippingStreet = this.Street;
                    if(acct.House_Number__c != Null)
                    {
                        if(Streethouse==true)
                        {
                            acct1.BillingStreet = ((acct.ShippingStreet==null)?'':acct.ShippingStreet)+ ' ' +acct.House_Number__c;
                        }
                        else if(Housestreet==true)
                        {
                            acct1.BillingStreet = acct.House_Number__c+' '+((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        }
                        //Seperate street and hno
                        acct1.Billing_Street__c = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        acct1.Billing_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }      
                    else           
                    {       
                        acct1.BillingStreet = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        acct1.Billing_House_Number__c  = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }
                }
                else
                {   //acct.ShippingStreet = this.Street;   
                    if(acct.House_Number__c != Null)
                    {
                        if(Streethouse==true)
                        {
                            acct1.BillingStreet = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet)+ ' ' +acct.House_Number__c;
                        }
                        else if(Housestreet==true)
                        {
                            acct1.BillingStreet = acct.House_Number__c+' '+((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        }
                        //seperate fields for street and hno
                        acct1.Billing_Street__c = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Billing_House_Number__c  = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }
                    else
                    {
                        acct1.BillingStreet = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Billing_Street__c = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Billing_House_Number__c  = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }
                } 
                if((acct.ShippingStreet != Null && acct.ShippingStreet != '') && (acct.House_Number__c != Null && acct.House_Number__c != ''))
                {
                    acct1.Validated_Billing_Address__c = true;
                }
                else
                {
                    acct1.Validated_Billing_Address__c = false;
                }
                acct1.TempBillingSplitCheck__c = true;
            }   
            //Populate Home Address   
            if(HomeAddress == True)
            {
                acct1.PersonOtherCountryCode = acct.ShippingCountryCode;
                //if(Postallistvalue==Null || Postallistvalue==''|| Postallistvalue=='--None--')
                if(DPS==Null || DPS=='')    //US-2799457:Abhinaba Poddar:23-Sep-2023:Commented above if-block and added this new if-block
                {
                acct1.PersonOtherPostalCode = acct.ShippingPostalCode;
                }
                else
                {
                  //acct1.PersonOtherPostalCode = acct.ShippingPostalCode+'-'+Postallistvalue;
                  acct1.PersonOtherPostalCode = acct.ShippingPostalCode+'-'+DPS;    //US-2799457:Abhinaba Poddar:23-Sep-2023:Commented above code and added this new code
                }
                acct1.PersonOtherStateCode = acct.ShippingStateCode;
                if(addressCheck ==True)
                {
                acct1.Home_Complex_Facility_Name__pc=acct.Home_Complex_Facility_Name__pc;
                }
                acct1.Township_Borough_Municipality__c=acct.Township_Borough_Municipality__c;
                acct1.County__c=acct.County__c;
                if(acct.ShippingCity!=null)
                {
                    acct1.PersonOtherCity = acct.ShippingCity;  
                }     
                else
                {
                    acct1.PersonOtherCity = ((listvalue==null || listvalue=='--None--')?'':listvalue);
                }         
                if(acct.ShippingStreet != Null)
                {   //acct.ShippingStreet = this.Street;
                    if(acct.House_Number__c != Null)
                    {
                        if(Streethouse==true)
                        {
                            acct1.PersonOtherStreet = ((acct.ShippingStreet==null)?'':acct.ShippingStreet)+ ' ' +acct.House_Number__c;
                        }
                        else if(Housestreet==true)
                        {
                            acct1.PersonOtherStreet = acct.House_Number__c+' '+((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        }
                        // Seperate steet and hno
                        acct1.Home_Street__c = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        acct1.Home_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                        
                    }       
                    else
                    {
                        acct1.PersonOtherStreet = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        acct1.Home_Street__c = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                    }
                }       
                else
                {   //acct.ShippingStreet = this.Street;  
                    if(acct.House_Number__c != Null)
                    {
                        if(Streethouse==true)
                        {
                            acct1.PersonOtherStreet = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet)+ ' ' +acct.House_Number__c;
                        }
                        else if(Housestreet==true)
                        {
                            acct1.PersonOtherStreet = acct.House_Number__c+' '+((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        }
                        //seperate street and hno
                        acct1.Home_Street__c = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Home_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }      
                    else
                    {
                        acct1.PersonOtherStreet = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Home_Street__c = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Home_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }       
                }  
                if((acct.ShippingStreet != Null && acct.ShippingStreet != '') && (acct.House_Number__c != Null && acct.House_Number__c != ''))
                {
                    acct1.Validated_Home_Address__c = true;
                }
                else
                {
                    acct1.Validated_Home_Address__c = false;
                }
                acct1.TempHomeSplitCheck__c = true;
            } 
            
            //Populate Alternate Address SP1642:US211612
            
            if(AlternateAddress == True)
            { 
                Map<String,String> maplabelVal=new Map<String,String>();
                Schema.sObjectType objType = Account.getSObjectType(); 
                Schema.DescribeSObjectResult objDescribe = objType.getDescribe();       
                map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
                list<Schema.PicklistEntry> values = fieldMap.get('ShippingCountryCode').getDescribe().getPickListValues();
                for (Schema.PicklistEntry a : values)
                { 
                    maplabelVal.put(a.getValue(),a.getLabel()); 
                }          
                acct1.Alternate_Country__c =maplabelVal.get( acct.ShippingCountryCode);
                 //if(Postallistvalue==Null || Postallistvalue=='' || Postallistvalue=='--None--')
                if(DPS==Null || DPS=='')    //US-2799457:Abhinaba Poddar:23-Sep-2023:Commented above if-block and added this new if-block
                {
                acct1.Alternate_Zip_Postal_Code__c = acct.ShippingPostalCode;
                }
                else
                {
                 //acct1.Alternate_Zip_Postal_Code__c = acct.ShippingPostalCode+'-'+Postallistvalue;
                 acct1.Alternate_Zip_Postal_Code__c = acct.ShippingPostalCode+'-'+DPS;  //US-2799457:Abhinaba Poddar:23-Sep-2023:Commented above code and added this new code
                }
                acct1.Alternate_State__c = acct.ShippingStateCode;
                if(addressCheck ==True)
                {
                acct1.Alternate_Complex_Facility_Name__c = acct.Home_Complex_Facility_Name__pc;
                }
                acct1.Alternate_Township_Borough_Municipality__c = acct.Township_Borough_Municipality__c;
                acct1.Alternate_County__c = acct.County__c;
                if(acct.ShippingCity!=null)
                {
                    acct1.Alternate_City__c = acct.ShippingCity;         
                }     
                else
                {
                    acct1.Alternate_City__c = ((listvalue==null || listvalue=='--None--')?'':listvalue);
                }    
                if(acct.ShippingStreet != Null)
                {   //acct.ShippingStreet = this.Street;
                    if(acct.House_Number__c != Null)
                    {
                        if(Streethouse==true)
                        {
                            acct1.Alternate_Street__c = ((acct.ShippingStreet==null)?'':acct.ShippingStreet)+ ' ' +acct.House_Number__c;
                        }
                        else if(Housestreet==true)
                        {
                            acct1.Alternate_Street__c = acct.House_Number__c+' '+((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        }
                        //seperate fields for street and hno
                        acct1.Alternate_Street__c= ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        acct1.Alternate_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                        
                    }
                    else
                    {
                        acct1.Alternate_Street__c = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        acct1.Alternate_Street__c = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                    }       
                }
                else
                {   //acct.ShippingStreet = this.Street;
                    if(acct.House_Number__c != Null)
                    {
                        if(Streethouse==true)
                        {
                            acct1.Alternate_Street__c = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet)+ ' ' +acct.House_Number__c;
                        }
                        else if(Housestreet==true)
                        {
                            acct1.Alternate_Street__c = acct.House_Number__c+' '+((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        }
                        //seperate fields for street and hno
                        acct1.Alternate_Street__c  = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Alternate_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }      
                    else
                    {
                        acct1.Alternate_Street__c= ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Alternate_Street__c = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Alternate_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }
                } 
          
            }
            
            //Populate Mailing Address 
            if(MailingAddress == True)
            { 
                acct1.PersonMailingCountryCode = acct.ShippingCountryCode;
                //if(Postallistvalue==Null || Postallistvalue==''|| Postallistvalue=='--None--')
                if(DPS==Null || DPS=='')    //US-2799457:Abhinaba Poddar:23-Sep-2023:Commented above if-block and added this new if-block
                {
                acct1.PersonMailingPostalCode = acct.ShippingPostalCode;
                }
                else
                {
                 //acct1.PersonMailingPostalCode = acct.ShippingPostalCode+'-'+Postallistvalue;
                 acct1.PersonMailingPostalCode = acct.ShippingPostalCode+'-'+DPS;   //US-2799457:Abhinaba Poddar:23-Sep-2023:Commented above code and added this new code
                }
                acct1.PersonMailingStateCode = acct.ShippingStateCode;
                if(addressCheck ==True)
                {
                acct1.Mailing_Complex_Facility_Number__pc=acct.Home_Complex_Facility_Name__pc;
                }
                if(acct.ShippingCity!=null)
                {
                    acct1.PersonMailingCity = acct.ShippingCity;   
                }     
                else
                {
                    acct1.PersonMailingCity = ((listvalue==null || listvalue=='--None--')?'':listvalue);
                }     
                if(acct.ShippingStreet != Null)
                {   //acct.ShippingStreet = this.Street;
                    if(acct.House_Number__c != Null)
                    {      
                        if(Streethouse==true)
                        {
                            acct1.PersonMailingStreet = ((acct.ShippingStreet==null)?'':acct.ShippingStreet)+ ' ' +acct.House_Number__c;
                        }
                        else if(Housestreet==true)
                        {
                            acct1.PersonMailingStreet = acct.House_Number__c+' '+((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        }
                        // Seperate steet and hno
                        acct1.Mailing_Street__c = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);
                        acct1.Mailing_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }      
                    else      
                    {
                        acct1.PersonMailingStreet = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);  
                        acct1.Mailing_Street__c = ((acct.ShippingStreet==null)?'':acct.ShippingStreet);    
                    }
                }
                else
                {   //acct.ShippingStreet = this.Street;
                    if(acct.House_Number__c != Null)
                    {      
                        if(Streethouse==true)
                        {
                            acct1.PersonMailingStreet = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet)+ ' ' +acct.House_Number__c;
                        }
                        else if(Housestreet==true)
                        {
                            acct1.PersonMailingStreet = acct.House_Number__c+' '+((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        }
                        // Seperate steet and hno
                        acct1.Mailing_Street__c = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Mailing_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);
                    }       
                    else
                    {
                        acct1.PersonMailingStreet = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet);
                        acct1.Mailing_Street__c = ((listvaluestreet==null || listvaluestreet=='--None--')?'':listvaluestreet); 
                        acct1.Mailing_House_Number__c = ((acct.House_Number__c==null)?'':acct.House_Number__c);     
                    }       
                } 
                if((acct.ShippingStreet != Null && acct.ShippingStreet != '') && (acct.House_Number__c != Null && acct.House_Number__c != ''))
                {
                    acct1.Validated_Mailing_Address__c = true;
                }
                else
                {
                    acct1.Validated_Mailing_Address__c = false;
                }
                acct1.TempMailingSplitCheck__c = true; 
            }  
            
            acct1.Township_Borough_Municipality__c=acct.Township_Borough_Municipality__c;
            
             update acct1;
        
      }
        catch(Exception e)
        {
        //US274550
          //Error Handling  
            System.debug('An Error occurs:'+e.getLineNumber()+''+ e.getMessage());   
            String errorMsg = e.getMessage();
             if(errorMsg.contains('Please enter the Township/Borough/Municipality')){
             errorValue=true;
              errorMsg = 'Please enter the Township/Borough/Municipality';
             ApexPages.addMessage(new ApexPages.Message(ApexPages.severity.FATAL,errorMsg));
             return null;

              }
              else{
              ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,'Oops there is an error in the connection. Please try again');
            ApexPages.addMessage(myMsg);
            return null;
              }
        }
        //update acct1;  //US274550:DML should be inside Try
          return null; 
    }    
    //Wrapper Class to get the response
    public class AddressWrapper
    {
        Public String State;
        Public String City;
        Public String postcode;
        Public String Street;
        Public String Borough;
        Public String SubCity;
        Public String DPS;
        public AddressWrapper(String aName,String bName,String cName,String dname,String ename,String fname,String gname)
        {
            State= aName;
            City= bName;
            postcode= cName;
            Street = dname;
            Borough = ename;  
            SubCity=fname;   
            DPS=gname;
        }
    }
 }