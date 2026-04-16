Public Class B2C_ProductTestEnlistmentandReview
{
  Public List<Product_Test__c> LstnewProductTest {get;set;}
  Public String udata{get;set;}
        
  Public B2C_ProductTestEnlistmentandReview()
  {
     
  }
  Public List<Product_Test__c> Getdata(User ualias)
  {
        system.debug('USER IS-->'+ualias);
        Set<String> PublicGroupNameSet = new Set<String>();
        Set<Id> UserId = new Set<Id>();
        Set<Id> PTestId = new Set<Id>();
        Set<String> PTCountryCode = new Set<String>();
        Map<Id,List<String>> MapofUidandPGName = new Map<Id,List<String>>();
        Map<String,List<String>> MapofPGNameandCountryCode= new Map<String,List<String>>();
        Map<String,List<Product_Test__c>> MapofCodeandProductTest = new Map<String,List<Product_Test__c>>();
        LstnewProductTest = new List<Product_Test__c>();
       
        udata = ualias.Name;
        List<Product_Test__c> lstProductTest = [Select Id,Name,Product_Country__c from Product_Test__c where Status__c !='Closed' and Product_Country__c != Null];
        for(Product_Test__c pro : lstProductTest)
        {
          PTestId.add(pro.Id);
          PTCountryCode.add(pro.Product_Country__c);
          List<Product_Test__c > LstProdTest = new List<Product_Test__c >();
          if(MapofCodeandProductTest.containskey(pro.Product_Country__c))
            {                                     
                LstProdTest = MapofCodeandProductTest.get(pro.Product_Country__c);
                MapofCodeandProductTest.remove(pro.Product_Country__c);
                LstProdTest.add(pro);
                MapofCodeandProductTest.put(pro.Product_Country__c,LstProdTest);
            }
            else
            {
                LstProdTest.add(pro);
                MapofCodeandProductTest.put(pro.Product_Country__c,LstProdTest);
            }  
          
        }
        List<Locale__c> listLocale =[SELECT Loacle_Id__c,Country_Code__c,PTP_Public_Group_Name__c FROM Locale__c WHERE PTP_Enabled__c=:True and Country_Code__c In: PTCountryCode];
        for(Locale__c loc: listLocale )
        {
          PublicGroupNameSet.add(loc.PTP_Public_Group_Name__c);
          List<String> LstCountryCode = new List<String>();
        if(MapofPGNameandCountryCode.containskey(loc.PTP_Public_Group_Name__c))
            {                                     
                LstCountryCode = MapofPGNameandCountryCode.get(loc.PTP_Public_Group_Name__c);
                MapofPGNameandCountryCode.remove(loc.PTP_Public_Group_Name__c);
                LstCountryCode.add(loc.Country_Code__c);
                MapofPGNameandCountryCode.put(loc.PTP_Public_Group_Name__c,LstCountryCode );
            }
            else
            {
                LstCountryCode.add(loc.Country_Code__c);
                MapofPGNameandCountryCode.put(loc.PTP_Public_Group_Name__c,LstCountryCode );
            }    
        }
        list<GroupMember> listGroupIdAndNames = [SELECT GroupId,Group.Name,UserOrGroupId  FROM GroupMember WHERE Group.Name IN: PublicGroupNameSet];
        for(GroupMember groupalias : listGroupIdAndNames)
        {
          UserId.add(groupalias.UserOrGroupId);
          List<String> LstPGName = new List<String>();
        if(MapofUidandPGName.containskey(groupalias.UserOrGroupId))
            {                                     
                LstPGName = MapofUidandPGName.get(groupalias.UserOrGroupId);
                MapofUidandPGName.remove(groupalias.UserOrGroupId);
                LstPGName.add(groupalias.Group.Name);
                MapofUidandPGName.put(groupalias.UserOrGroupId,LstPGName);
            }
            else
            {
                LstPGName.add(groupalias.Group.Name);
                MapofUidandPGName.put(groupalias.UserOrGroupId,LstPGName);
            }    
        }
        
        List<String> PGName = new List<String>();
        system.debug('GOT USER-->'+ualias.Id);
        PGName = MapofUidandPGName.get(ualias.Id);
        system.debug('MAPofUserandPG-->'+PGName);
        system.debug('MAPofPT-->'+MapofCodeandProductTest);
        List<Product_Test__c> LstgetProdTest;
        List<Product_Test__c> returnProdTest = new List<Product_Test__c>();
        if(PGName != Null)
        {
          
          for(String name : PGName)
          {
            
            List<String> CountryCode =  new List<String>();
            CountryCode = MapofPGNameandCountryCode.get(name);
            system.debug('Country Code-->'+CountryCode);
            if(CountryCode != Null)
            {
                LstgetProdTest = new List<Product_Test__c>();
                for(String country : CountryCode)
                {
                  LstgetProdTest  = MapofCodeandProductTest.get(country);
                  system.debug('TEST got-->'+LstgetProdTest  );
                  if(LstgetProdTest  != Null)
                  { 
                    for(Product_Test__c pro: LstgetProdTest)
                    {
                      returnProdTest.add(pro);
                    }
                  }
                }
            }
          }
        }     
       //.debug('TESTS-->'+LstProductTest); 
      return returnProdTest;
  }

}