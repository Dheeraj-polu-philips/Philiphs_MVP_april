/*
@Author: Wipro

@Created Date:

@Description: This Class is used for the Type Ahead functionality for the Trillium section.


*/
public with sharing class B2C_AccountJSONCreator{
	 
    public static Map<String,String> MapofCountryISOandName= new Map<String,String>();

    public String getJSON()
    {
        
        String AccountPostalCode = Apexpages.currentPage().getParameters().get('AccPostalcode');
        String AccountCountry = Apexpages.currentPage().getParameters().get('AccCountry');
        String AccountCity = Apexpages.currentPage().getParameters().get('AccCity');
        String AccountStreet = Apexpages.currentPage().getParameters().get('AccStreet');
        String AccountDistrict = Apexpages.currentPage().getParameters().get('AccDistrict');
        String PostalDPS = Apexpages.currentPage().getParameters().get('AccDPS');       
        
        //Block for Post Code Type Ahead
        if(AccountPostalCode != null && AccountPostalCode != '' && AccountCountry!=null && AccountCountry!= '' && (AccountCity == null || AccountCity == '') )  //Rohit Blank Check added
       {           
           Map<String,String> maplabelVal=new Map<String,String>();
            // Get the object type of the SObject.
           Schema.sObjectType objType = Account.getSObjectType(); 
            // Describe the SObject using its object type.
           Schema.DescribeSObjectResult objDescribe = objType.getDescribe();       
            // Get a map of fields for the SObject
           map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
            // Get the list of picklist values for this field.
           list<Schema.PicklistEntry> values = fieldMap.get('ShippingCountryCode').getDescribe().getPickListValues();
            // Add these values to the selectoption list.
            If(!values.IsEmpty()){   //Rohit is Empty check is added
            for (Schema.PicklistEntry a : values)
                 { 
                  maplabelVal.put(a.getValue(),a.getLabel()); 
                 }
            }
            String AccCountryName = maplabelVal.get(AccountCountry);
            //Code added to support Trillium functionality for Korea November 2018 release : Aarti Jagtap
            //for south korea country names in Trillium and Salesforce are differrent 
            //with these 2 new custom labels, country names will be compared            
            if(AccCountryName == System.Label.B2C_KoreaCountryName_SF){ 
              AccCountryName = System.Label.B2C_KoreaCountryName_Trillium ;
            }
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
        
        String[] OFTCodes= new String[]{};        
        OFTCodes.add('Postcode');
        //Response being captured.
        String address = PopulateAddress(AccountPostalCode ,userName1, password1, ISO, OFTCodes);   
        return address;
        
       } 
       
       //Block for City Type Ahead
       if(AccountCity != null && AccountCity != '' && AccountCountry != null && AccountCountry != ''  && (AccountStreet == null || AccountStreet == ''))  // Rohit is blank check is added 
       {
           
           Map<String,String> maplabelVal=new Map<String,String>();
            // Get the object type of the SObject.
           Schema.sObjectType objType = Account.getSObjectType(); 
            // Describe the SObject using its object type.
           Schema.DescribeSObjectResult objDescribe = objType.getDescribe();       
            // Get a map of fields for the SObject
           map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
            // Get the list of picklist values for this field.
           list<Schema.PicklistEntry> values = fieldMap.get('ShippingCountryCode').getDescribe().getPickListValues();
            // Add these values to the selectoption list.
            If(!values.IsEmpty()){   //Rohit Is Empty check is added 
            for (Schema.PicklistEntry a : values)
                 { 
                  maplabelVal.put(a.getValue(),a.getLabel()); 
                 }
            }
            String AccCountryName = maplabelVal.get(AccountCountry);
            //Code added to support Trillium functionality for Korea November 2018 release : Aarti Jagtap
            //for south korea country names in Trillium and Salesforce are differrent 
            //with these 2 new custom labels, country names will be compared
            if(AccCountryName == System.Label.B2C_KoreaCountryName_SF){ 
              AccCountryName = System.Label.B2C_KoreaCountryName_Trillium ;
            }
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
        String[] OFTCodes= new String[]{};        
        OFTCodes.add('Region');
        OFTCodes.add('Postcode');
        OFTCodes.add('City');
        String[] criteria = new String[]{};
        criteria.add(AccountPostalCode); 
        criteria.add( AccountCity); 
        //Response being captured.
        String ccode=selectaddressRegion(AccountPostalCode,AccountCity, userName1, password1, ISO, OFTCodes);   
        return ccode; 
        
       }  
       
       //Block for Street Type Ahead
       if(AccountCity != null && AccountCity != '' && AccountCountry != null && AccountCountry != ''  && AccountPostalCode != null && AccountPostalCode != '' && AccountStreet != null && AccountStreet != '' && (AccountDistrict == null || AccountDistrict == ''))  //Rohit Blank Check added 
       {
           
           Map<String,String> maplabelVal=new Map<String,String>();
            // Get the object type of the SObject.
           Schema.sObjectType objType = Account.getSObjectType(); 
            // Describe the SObject using its object type.
           Schema.DescribeSObjectResult objDescribe = objType.getDescribe();       
            // Get a map of fields for the SObject
           map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
            // Get the list of picklist values for this field.
           list<Schema.PicklistEntry> values = fieldMap.get('ShippingCountryCode').getDescribe().getPickListValues();
            // Add these values to the selectoption list.
            If(!values.IsEmpty()){   //Rohit Empty check added
            for (Schema.PicklistEntry a : values)
                 { 
                  maplabelVal.put(a.getValue(),a.getLabel()); 
                 }
            }
            String AccCountryName = maplabelVal.get(AccountCountry);
            //Code added to support Trillium functionality for Korea November 2018 release : Aarti Jagtap
            //for south korea country names in Trillium and Salesforce are differrent 
            //with these 2 new custom labels, country names will be compared
            if(AccCountryName == System.Label.B2C_KoreaCountryName_SF){ 
              AccCountryName = System.Label.B2C_KoreaCountryName_Trillium ;
            }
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
        String[] OFTCodes= new String[]{};        
        OFTCodes.add('Region');
        OFTCodes.add('Postcode');
        OFTCodes.add('City');
        OFTCodes.add('Street');
        
        String[] criteria = new String[]{};
        criteria.add(AccountPostalCode); 
        criteria.add(AccountCity); 
        criteria.add(AccountStreet);
        
        //Response being captured.
        String ccode1=selectaddressRegion1(AccountPostalCode,AccountCity,AccountStreet,userName1, password1, ISO, OFTCodes);   
        return ccode1; 
        
       }  
       
       //Block for District Type Ahead
       if(AccountCity != null && AccountCity != '' && AccountCountry != null && AccountCountry != '' && AccountPostalCode != null && AccountPostalCode != '' && AccountStreet != null && AccountStreet != '' && AccountDistrict != null && AccountDistrict != '')  //Rohit Blank Check Added 
       {
           
           Map<String,String> maplabelVal=new Map<String,String>();
            // Get the object type of the SObject.
           Schema.sObjectType objType = Account.getSObjectType(); 
            // Describe the SObject using its object type.
           Schema.DescribeSObjectResult objDescribe = objType.getDescribe();       
            // Get a map of fields for the SObject
           map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
            // Get the list of picklist values for this field.
           list<Schema.PicklistEntry> values = fieldMap.get('ShippingCountryCode').getDescribe().getPickListValues();
            // Add these values to the selectoption list.
			If(!values.IsEmpty()){   //Rohit Empty check added
            for (Schema.PicklistEntry a : values)
                 { 
                  maplabelVal.put(a.getValue(),a.getLabel()); 
                 }
            }
            String AccCountryName = maplabelVal.get(AccountCountry);
            //Code added to support Trillium functionality for Korea November 2018 release : Aarti Jagtap
            //for south korea country names in Trillium and Salesforce are differrent 
            //with these 2 new custom labels, country names will be compared
            if(AccCountryName == System.Label.B2C_KoreaCountryName_SF){ 
              AccCountryName = System.Label.B2C_KoreaCountryName_Trillium ;
            }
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
        String[] OFTCodes= new String[]{};        
        OFTCodes.add('Region');
        OFTCodes.add('Postcode');
        OFTCodes.add('City');
        OFTCodes.add('Street');
        OFTCodes.add('SubCity');
        OFTCodes.add('DPS');
        String[] criteria = new String[]{};
        criteria.add(AccountPostalCode); 
        criteria.add(AccountCity); 
        criteria.add(AccountStreet);
        criteria.add(AccountDistrict);
        criteria.add(PostalDPS);
        //Response being captured.
        String ccode2=selectaddressRegion2(AccountPostalCode,AccountCity,AccountStreet,AccountDistrict,PostalDPS,userName1, password1, ISO, OFTCodes);   
        return ccode2; 
        
       }  
       
     return null;

    }
     
     //Method for Sending and getting Response for City. This method also cascades Cities based on the Country and postal code entered.
     public String selectaddressRegion(String value,String value1,String userName,String password, String countrySelected, String[] stringOFT)
     {   
        List<AccountWrapper> wrp2 = new List<AccountWrapper>();
        Set<String> SetofCity = new Set<String>();
        List<String> ListofCity= new List<String>();
        B2C_webservicesGlobaladdressNet.SelectV2010Q2_element selectreq =new B2C_webservicesGlobaladdressNet.SelectV2010Q2_element();
        B2C_webservicesGlobaladdressNet.ArrayOfCriteria criteriaArray= new B2C_webservicesGlobaladdressNet.ArrayOfCriteria();
        B2C_webservicesGlobaladdressNet.Criteria[] criteriaObj = new B2C_webservicesGlobaladdressNet.Criteria[] {};
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj2 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj1 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.ArrayOfOFT OFTArray= new B2C_webservicesGlobaladdressNet.ArrayOfOFT();
        B2C_webservicesGlobaladdressNet.ArrayOfOFT OFTArray1= new B2C_webservicesGlobaladdressNet.ArrayOfOFT();
        String[] OFTstringarray = new String[]{};
        String[] OFTString = new String[]{};
        String[] returnarray = new String[]{};
        returnarray.add('Postcode');
        returnarray.add('City');
        B2C_webservicesGlobaladdressNet.GlobalAddressSoap req= new B2C_webservicesGlobaladdressNet.GlobalAddressSoap();
        selectreq.username = userName;
        selectreq.password =  password;
        selectreq.CountryISO = countrySelected ;
        selectreq.Distinct = true;
        selectreq.Sorted = true;
        selectreq.Start = 1;
        selectreq.MaxResults = 100;
        criteriaObj1.setCriteriaValue = value;
        criteriaObj1.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        criteriaObj2.setCriteriaValue = value1;
        criteriaObj2.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        OFTString = stringOFT;
        OFTstringarray=OFTString;
        OFTArray.OFT = OFTstringarray;
        OFTArray1.OFT= returnarray;
        criteriaObj1.addCriteriaFields = OFTArray;
        criteriaObj2.addCriteriaFields = OFTArray;
        criteriaObj.add(criteriaObj1);
        criteriaObj.add(criteriaObj2);
        criteriaArray.Criteria = criteriaObj;
        selectreq.Criteria = criteriaArray;
        selectreq.ReturnFields = OFTArray;
        B2C_webservicesGlobaladdressNet.SelectV2010Q2Response_element V20response = new B2C_webservicesGlobaladdressNet.SelectV2010Q2Response_element();
       
        if(!test.isrunningtest())
        {
           //Response for City
           V20response = req.SelectV2010Q2(selectreq .username , selectreq .password, selectreq .CountryISO, criteriaArray,OFTArray,selectreq.Distinct, selectreq.Sorted, selectreq.Start, selectreq.MaxResults,null,null);
        }
        else        {
            B2C_webservicesGlobaladdressNet.ArrayOfContact arrcontact = new  B2C_webservicesGlobaladdressNet.ArrayOfContact();
            B2C_webservicesGlobaladdressNet.Contact[] contactinfo = new B2C_webservicesGlobaladdressNet.Contact[]{};
            B2C_webservicesGlobaladdressNet.Contact contact = new B2C_webservicesGlobaladdressNet.Contact();
            contact.Street= 'E 62ND ST'; 
            contact.city= 'Kolkata';
            contact.Region = 'West Bengal';
            contact.PostCode= '700054';
            contactinfo.add(contact);
            arrcontact.Contact = contactinfo;
            V20response.tmpContacts = arrcontact;
        } 
        
        if(OFTString[2].contains('City')){
        for(B2C_webservicesGlobaladdressNet.Contact  loopVar : V20response.tmpContacts.Contact){
            if (loopVar.City!=null){
                SetofCity.add(loopVar.City);
                
            }
        }
        ListofCity.addAll(SetofCity);
        ListofCity.sort();
         for(String s : ListofCity)
         {
           AccountWrapper w1 = new AccountWrapper (s);
           wrp2.add(w1);
         }
        
          return JSON.serialize(wrp2);
        }
        
       return null;
        
    }
    
    //Method for Sending and getting Response for Street. This method also cascades Street based on the Country,city and postal code entered.
     public String selectaddressRegion1(String value,String value1,String value2,String userName,String password, String countrySelected, String[] stringOFT)
     {   
        List<AccountWrapper> wrp3 = new List<AccountWrapper>();
        Set<String> SetofStreet = new Set<String>();
        List<String> ListofStreet = new List<String>();
        B2C_webservicesGlobaladdressNet.SelectV2010Q2_element selectreq =new B2C_webservicesGlobaladdressNet.SelectV2010Q2_element();
        B2C_webservicesGlobaladdressNet.ArrayOfCriteria criteriaArray= new B2C_webservicesGlobaladdressNet.ArrayOfCriteria();
        B2C_webservicesGlobaladdressNet.Criteria[] criteriaObj = new B2C_webservicesGlobaladdressNet.Criteria[] {};
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj2 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj1 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj3 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.ArrayOfOFT OFTArray= new B2C_webservicesGlobaladdressNet.ArrayOfOFT();
        B2C_webservicesGlobaladdressNet.ArrayOfOFT OFTArray1= new B2C_webservicesGlobaladdressNet.ArrayOfOFT();
        String[] OFTstringarray = new String[]{};
        String[] OFTString = new String[]{};
        String[] returnarray = new String[]{};
        returnarray.add('Postcode');
        returnarray.add('Street');
        B2C_webservicesGlobaladdressNet.GlobalAddressSoap req= new B2C_webservicesGlobaladdressNet.GlobalAddressSoap();
        selectreq.username = userName;
        selectreq.password =  password;
        selectreq.CountryISO = countrySelected ;
        selectreq.Distinct = true;
        selectreq.Sorted = true;
        selectreq.Start = 1;
        selectreq.MaxResults = 100;
        criteriaObj1.setCriteriaValue = value;
        criteriaObj1.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        criteriaObj2.setCriteriaValue = value1;
        criteriaObj2.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        if(value2==Null || value2=='')
        {
         
          criteriaObj3.setCriteriaValue = '*';
        }
        else
        {
            
            criteriaObj3.setCriteriaValue = value2;
        }
        criteriaObj3.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        OFTString = stringOFT;
        OFTstringarray=OFTString;
        OFTArray.OFT = OFTstringarray;
        OFTArray1.OFT= returnarray;
        criteriaObj1.addCriteriaFields = OFTArray;
        criteriaObj2.addCriteriaFields = OFTArray;
        criteriaObj3.addCriteriaFields = OFTArray;
        criteriaObj.add(criteriaObj1);
        criteriaObj.add(criteriaObj2);
        criteriaObj.add(criteriaObj3);
        criteriaArray.Criteria = criteriaObj;
        selectreq.Criteria = criteriaArray;
        selectreq.ReturnFields = OFTArray;
        B2C_webservicesGlobaladdressNet.SelectV2010Q2Response_element V20response = new B2C_webservicesGlobaladdressNet.SelectV2010Q2Response_element();
       
        if(!test.isrunningtest())
        {
           //Response for street
           V20response = req.SelectV2010Q2(selectreq .username , selectreq .password, selectreq .CountryISO, criteriaArray,OFTArray,selectreq .Distinct, selectreq .Sorted, selectreq .Start, selectreq.MaxResults,null,null);
           
        }
        else
        {
            B2C_webservicesGlobaladdressNet.ArrayOfContact arrcontact = new  B2C_webservicesGlobaladdressNet.ArrayOfContact();
            B2C_webservicesGlobaladdressNet.Contact[] contactinfo = new B2C_webservicesGlobaladdressNet.Contact[]{};
            B2C_webservicesGlobaladdressNet.Contact contact = new B2C_webservicesGlobaladdressNet.Contact();
            contact.Street= 'E 62ND ST'; 
            contact.city= 'Kolkata';
            contact.Region = 'West Bengal';
            contact.PostCode= '700054';
            contactinfo.add(contact);
            arrcontact.Contact = contactinfo;
            V20response.tmpContacts = arrcontact;
        } 
        if(V20response.tmpContacts.Contact!=null)
        {
            if(OFTString[3].contains('Street')){
            for(B2C_webservicesGlobaladdressNet.Contact  loopVar : V20response.tmpContacts.Contact){
                if (loopVar.Street != null && loopVar.Street!= ''){  //Rohit
                    SetofStreet.add(loopVar.Street);   
                }
            }
            
            wrp3.clear();
            ListofStreet.addAll(SetofStreet);
            ListofStreet.sort();
             for(String s : ListofStreet)
             {
               AccountWrapper w1 = new AccountWrapper (s);
               wrp3.add(w1);
             }
            
              return JSON.serialize(wrp3);
            }
        }
        
    return null;
        
    }
    
    //Method for Sending and getting Response for District. This method also cascades District based on the Country,city,postal code and District entered.
     public String selectaddressRegion2(String value,String value1,String value2,String value3,String value4,String userName,String password, String countrySelected, String[] stringOFT)
     {   
        List<AccountWrapper> wrp3 = new List<AccountWrapper>();
        Set<String> SetofDistrict = new Set<String>();
        List<String> ListofStreet = new List<String>();
        B2C_webservicesGlobaladdressNet.SelectV2010Q2_element selectreq =new B2C_webservicesGlobaladdressNet.SelectV2010Q2_element();
        B2C_webservicesGlobaladdressNet.ArrayOfCriteria criteriaArray= new B2C_webservicesGlobaladdressNet.ArrayOfCriteria();
        B2C_webservicesGlobaladdressNet.Criteria[] criteriaObj = new B2C_webservicesGlobaladdressNet.Criteria[] {};
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj2 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj1 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj3 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj4 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.Criteria criteriaObj5 = new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.ArrayOfOFT OFTArray= new B2C_webservicesGlobaladdressNet.ArrayOfOFT();
        B2C_webservicesGlobaladdressNet.ArrayOfOFT OFTArray1= new B2C_webservicesGlobaladdressNet.ArrayOfOFT();
        String[] OFTstringarray = new String[]{};
        String[] OFTString = new String[]{};
        String[] returnarray = new String[]{};
        returnarray.add('Region');
        returnarray.add('Postcode');
        returnarray.add('Street');
        returnarray.add('SubCity');
        B2C_webservicesGlobaladdressNet.GlobalAddressSoap req= new B2C_webservicesGlobaladdressNet.GlobalAddressSoap();
        selectreq.username = userName;
        selectreq.password =  password;
        selectreq.CountryISO = countrySelected ;
        selectreq.Distinct = true;
        selectreq.Sorted = true;
        selectreq.Start = 1;
        selectreq.MaxResults = 100;
        criteriaObj1.setCriteriaValue = value;
        criteriaObj1.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        criteriaObj2.setCriteriaValue = value1;
        criteriaObj2.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        criteriaObj3.setCriteriaValue = value2;
        criteriaObj3.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        if(value3==Null || value3=='')
        {
          criteriaObj4.setCriteriaValue = '*';
        }
        else
        {
            criteriaObj4.setCriteriaValue = value3;
        }
        criteriaObj4.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        criteriaObj5.setCriteriaValue = value4;
        criteriaObj5.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        OFTString = stringOFT;
        OFTstringarray=OFTString;
        OFTArray.OFT = OFTstringarray;
        OFTArray1.OFT= returnarray;
        criteriaObj1.addCriteriaFields = OFTArray;
        criteriaObj2.addCriteriaFields = OFTArray;
        criteriaObj3.addCriteriaFields = OFTArray;
        criteriaObj4.addCriteriaFields = OFTArray;
        criteriaObj5.addCriteriaFields = OFTArray;
        criteriaObj.add(criteriaObj1);
        criteriaObj.add(criteriaObj2);
        criteriaObj.add(criteriaObj3);
        criteriaObj.add(criteriaObj4);
        criteriaObj.add(criteriaObj5);
        criteriaArray.Criteria = criteriaObj;
        selectreq.Criteria = criteriaArray;
        selectreq.ReturnFields = OFTArray;
        B2C_webservicesGlobaladdressNet.SelectV2010Q2Response_element V20response = new B2C_webservicesGlobaladdressNet.SelectV2010Q2Response_element();
       
        if(!test.isrunningtest())
        {
           //Response for street
           V20response = req.SelectV2010Q2(selectreq .username , selectreq .password, selectreq .CountryISO, criteriaArray,OFTArray,selectreq .Distinct, selectreq .Sorted, selectreq .Start, selectreq.MaxResults,null,null);
           
        }
        else
        {
            B2C_webservicesGlobaladdressNet.ArrayOfContact arrcontact = new  B2C_webservicesGlobaladdressNet.ArrayOfContact();
            B2C_webservicesGlobaladdressNet.Contact[] contactinfo = new B2C_webservicesGlobaladdressNet.Contact[]{};
            B2C_webservicesGlobaladdressNet.Contact contact = new B2C_webservicesGlobaladdressNet.Contact();
            contact.Street= 'E 62ND ST'; 
            contact.city= 'Kolkata';
            contact.Region = 'West Bengal';
            contact.PostCode= '700054';
            contactinfo.add(contact);
            arrcontact.Contact = contactinfo;
            V20response.tmpContacts = arrcontact;
        } 
        if(V20response.tmpContacts.Contact!=null)
        {
            if(OFTString[4].contains('SubCity')){
            for(B2C_webservicesGlobaladdressNet.Contact  loopVar : V20response.tmpContacts.Contact){
                if (loopVar.SubCity != null && loopVar.SubCity != ''){
                    SetofDistrict.add(loopVar.SubCity);
                    
                }
            }
            ListofStreet.addAll(SetofDistrict);
        ListofStreet.sort();
             for(String s : ListofStreet)
             {
               AccountWrapper w1 = new AccountWrapper (s);
               wrp3.add(w1);
             }
            
              return JSON.serialize(wrp3);
            }
        }
       
       return null;
        
    }
    
    
    //Method for Sending and getting Response for Postal Code
    public String PopulateAddress(String value, String userName,String password, String countrySelected, String[] stringOFT){
        
        List<AccountWrapper> wrp1 = new List<AccountWrapper>();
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
        selectreq.MaxResults = 100;
        criteriaObj1.setCriteriaValue = value;
        criteriaObj1.setCriteriaSearchType = 'OPTIMA_EXACT_COMPLETE_SEARCH';
        OFTString = stringOFT;
        OFTstringarray=OFTString;
        OFTArray.OFT = OFTstringarray;
        criteriaObj1.addCriteriaFields = OFTArray;
        criteriaObj.add(criteriaObj1);
        criteriaArray.Criteria = criteriaObj;
        selectreq.Criteria = criteriaArray;
        selectreq.ReturnFields = OFTArray;
        B2C_webservicesGlobaladdressNet.SelectResponse_element selectresponse = new B2C_webservicesGlobaladdressNet.SelectResponse_element();
        if(!test.isrunningtest())
        {
            //Response for Postal Code.
            selectresponse = req.select_x(selectreq.username , selectreq.password, selectreq.CountryISO, criteriaArray, OFTArray, selectreq.Distinct, selectreq.Sorted, selectreq.Start, selectreq.MaxResults);
        }
        else
        {
            B2C_webservicesGlobaladdressNet.ArrayOfContact arrcontact = new  B2C_webservicesGlobaladdressNet.ArrayOfContact();
            B2C_webservicesGlobaladdressNet.Contact[] contactinfo = new B2C_webservicesGlobaladdressNet.Contact[]{};
            B2C_webservicesGlobaladdressNet.Contact contact = new B2C_webservicesGlobaladdressNet.Contact();
            contact.Street= 'E 62ND ST'; 
            contact.city= 'Kolkata';
            contact.Region = 'West Bengal';
            contact.PostCode= '700054';
            contactinfo.add(contact);
            arrcontact.Contact = contactinfo;
            selectresponse.tmpContacts = arrcontact;
            selectresponse.SelectResult = true;
        }    
        
        if(OFTString[0].contains('Postcode')){
        for(B2C_webservicesGlobaladdressNet.Contact  loopVar : selectresponse.tmpContacts.Contact){
            if (loopVar.Postcode != null && loopVar.Postcode != ''){  //Rohit
               Postalcode=Postalcode+loopVar.Postcode+'\r\n';
			   AccountWrapper w;
			   //BUG-2881304:Abhinaba Poddar:06-Nov-2023:Added fix - START
			   if(loopVar.DPS != null && countrySelected == 'BRA'){
					w = new AccountWrapper (loopVar.Postcode+'-'+loopVar.DPS);
			   }
			   else{
					w = new AccountWrapper (loopVar.Postcode);
			   }
			   //BUG-2881304:Abhinaba Poddar:06-Nov-2023:Added fix - END
               wrp1.add(w); 
               
            }
        }
           return JSON.serialize(wrp1);
           
        }
        
       return null;
        
    }
 
    public String nullToBlank(String val)
    {
        return val == null ?'':val;
    }

    public class AccountWrapper
    {
        Public String AccName;

        public AccountWrapper(String aName)
        {
            AccName = aName;
        }
    }
    
    //Wrapper Class for Displaying Response
    public class AddressWrapper
    {
        String State;
        String City;
        String postcode;
        String Street;

        public AddressWrapper(String aName,String bName,String cName,String dname)
        {
            State= aName;
            City= bName;
            postcode= cName;
            Street = dname;
        }
    }    
}