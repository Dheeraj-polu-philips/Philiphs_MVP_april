@isTest
public class  B2C_AccountJSONCreatorTest
 {
   static TestMethod void B2C_AccountJSONCreatorTest()
   { 
       String[] OFTCodes= new String[]{};  
        OFTCodes.add('Postcode');    
        OFTCodes.add('Region');
        OFTCodes.add('City');
        OFTCodes.add('Street');
        OFTCodes.add('SubCity');       
      
      B2C_AccountJSONCreator alias = new B2C_AccountJSONCreator();
      //ApexPages.CurrentPage().getparameters().put('AccName', 'India');
      ApexPages.CurrentPage().getparameters().put('AccPostalcode', '700054');
      ApexPages.CurrentPage().getparameters().put('AccCountry', 'IN');
      ApexPages.CurrentPage().getparameters().put('AccCity', null);
      alias.getJSON();
      alias.selectaddressRegion('700054','test','test','test1','IN',OFTCodes);
      
            
      B2C_AccountJSONCreator alias1 = new B2C_AccountJSONCreator();
      //ApexPages.CurrentPage().getparameters().put('AccName', 'India');
      ApexPages.CurrentPage().getparameters().put('AccPostalcode', '700054');
      ApexPages.CurrentPage().getparameters().put('AccCountry', 'IN');
      ApexPages.CurrentPage().getparameters().put('AccCity', 'Kolkata');
      alias1.getJSON();
      alias1.PopulateAddress('700054','test','test1','IN',OFTCodes);
      
      B2C_AccountJSONCreator alias2 = new B2C_AccountJSONCreator();
      //ApexPages.CurrentPage().getparameters().put('AccName', 'India');
      ApexPages.CurrentPage().getparameters().put('AccPostalcode', '700054');
      ApexPages.CurrentPage().getparameters().put('AccCountry', 'IN');
      ApexPages.CurrentPage().getparameters().put('AccCity', 'Kolkata');
      ApexPages.CurrentPage().getparameters().put('AccStreet', 'abc');
      alias2.getJSON();
      alias2.selectaddressRegion1('700054','test','test1','test','test','IN',OFTCodes);
      
      
      B2C_AccountJSONCreator alias4 = new B2C_AccountJSONCreator();
      //ApexPages.CurrentPage().getparameters().put('AccName', 'India');
      
      
      ApexPages.CurrentPage().getparameters().put('AccPostalcode', '411057');
      ApexPages.CurrentPage().getparameters().put('AccCountry', null);
      ApexPages.CurrentPage().getparameters().put('AccCity', 'Pune');
      ApexPages.CurrentPage().getparameters().put('AccountStreet', '15');
      ApexPages.CurrentPage().getparameters().put('AccSubCity', 'Hinjewadi');
      ApexPages.CurrentPage().getparameters().put('AccDistrict', 'Pune');
      ApexPages.CurrentPage().getparameters().put('AccPostalDPS', 'test');
      alias4.getJSON();
      alias4.selectaddressRegion2('490001', 'Chhattisgarh', '15', 'Durg', '490001', 'test', 'test','IN',OFTCodes);
      
      
      B2C_AccountJSONCreator alias3 = new B2C_AccountJSONCreator();
      ApexPages.CurrentPage().getparameters().put('AccName', 'India');
      ApexPages.CurrentPage().getparameters().put('AccPostalcode', '700054');
      ApexPages.CurrentPage().getparameters().put('AccCountry', 'IN');
      ApexPages.CurrentPage().getparameters().put('AccCity', 'Kolkata');
      ApexPages.CurrentPage().getparameters().put('AccStreet', 'abc');
      ApexPages.CurrentPage().getparameters().put('AccountDistrict', 'Kolkata');
      alias3.getJSON();
      alias3.selectaddressRegion2('700054','test','testing1','testing2','testing13','test','test','IN',OFTCodes);
    
      B2C_AutoCompleteDemoExt.AddressWrapper aw= new B2C_AutoCompleteDemoExt.AddressWrapper('California','Los Angeles','90001','E 62ND ST','Los Angeles','Los', 'Angeles');

   }
   
}