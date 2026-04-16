@istest
public class B2C_webservicesGlobaladdressNetTest
{
    static TestMethod void B2C_webservicesGlobaladdressNetTest()
    {
        B2C_webservicesGlobaladdressNet addnet= new B2C_webservicesGlobaladdressNet ();
        B2C_webservicesGlobaladdressNet.SearchAddressExResponse_element ader= new B2C_webservicesGlobaladdressNet.SearchAddressExResponse_element();
        B2C_webservicesGlobaladdressNet.FormatAddressEx_element fae= new B2C_webservicesGlobaladdressNet.FormatAddressEx_element();
        B2C_webservicesGlobaladdressNet.GetCountryList_element gcl= new B2C_webservicesGlobaladdressNet.GetCountryList_element();
        B2C_webservicesGlobaladdressNet.ValidateAddress_element va= new B2C_webservicesGlobaladdressNet.ValidateAddress_element();
        B2C_webservicesGlobaladdressNet.GetTransactionHistory_element gth= new B2C_webservicesGlobaladdressNet.GetTransactionHistory_element();
        B2C_webservicesGlobaladdressNet.ProcessWithEnhancementExResponse_element per= new B2C_webservicesGlobaladdressNet.ProcessWithEnhancementExResponse_element();
        B2C_webservicesGlobaladdressNet.SearchMultipleAddresses_element sma= new B2C_webservicesGlobaladdressNet.SearchMultipleAddresses_element();
        B2C_webservicesGlobaladdressNet.EnhanceContactResponse_element ecr= new B2C_webservicesGlobaladdressNet.EnhanceContactResponse_element();
        B2C_webservicesGlobaladdressNet.SearchMultipleAddressesResponse_element smar= new B2C_webservicesGlobaladdressNet.SearchMultipleAddressesResponse_element();
        B2C_webservicesGlobaladdressNet.ProcessAddressResponse_element par= new B2C_webservicesGlobaladdressNet.ProcessAddressResponse_element();
        
        B2C_webservicesGlobaladdressNet.EnhanceContact_element ec= new B2C_webservicesGlobaladdressNet.EnhanceContact_element();
        B2C_webservicesGlobaladdressNet.ArrayOfContact ar= new B2C_webservicesGlobaladdressNet.ArrayOfContact();
        B2C_webservicesGlobaladdressNet.SearchAddressWithOptions_element sdo= new B2C_webservicesGlobaladdressNet.SearchAddressWithOptions_element();
        B2C_webservicesGlobaladdressNet.GetRequiredFieldListResponse_element grflr= new B2C_webservicesGlobaladdressNet.GetRequiredFieldListResponse_element();
        B2C_webservicesGlobaladdressNet.GetAcceptanceLevelResponse_element galp= new B2C_webservicesGlobaladdressNet.GetAcceptanceLevelResponse_element();
        B2C_webservicesGlobaladdressNet.COptimaOptionOther cooo= new B2C_webservicesGlobaladdressNet.COptimaOptionOther();
        B2C_webservicesGlobaladdressNet.SearchAddressV2014Q1_element sa= new B2C_webservicesGlobaladdressNet.SearchAddressV2014Q1_element();
        B2C_webservicesGlobaladdressNet.ArrayOfAnyType1 aoat= new B2C_webservicesGlobaladdressNet.ArrayOfAnyType1();
        B2C_webservicesGlobaladdressNet.FormatAddressV2010Q2Response_element far= new B2C_webservicesGlobaladdressNet.FormatAddressV2010Q2Response_element();
        B2C_webservicesGlobaladdressNet.ArrayOfCOptimaOptionMasks aoco= new B2C_webservicesGlobaladdressNet.ArrayOfCOptimaOptionMasks();
        
        B2C_webservicesGlobaladdressNet.ProcessAddressEx_element pae= new B2C_webservicesGlobaladdressNet.ProcessAddressEx_element();
        B2C_webservicesGlobaladdressNet.GetEnhancementDatasetListResponse_element gedlr= new B2C_webservicesGlobaladdressNet.GetEnhancementDatasetListResponse_element();
        B2C_webservicesGlobaladdressNet.ProcessAddressV2010Q2_element pad= new B2C_webservicesGlobaladdressNet.ProcessAddressV2010Q2_element();
        B2C_webservicesGlobaladdressNet.ArrayOfCOptimaOptionOther aocoo= new B2C_webservicesGlobaladdressNet.ArrayOfCOptimaOptionOther();
        B2C_webservicesGlobaladdressNet.SearchAddressV2010Q2_element saew= new B2C_webservicesGlobaladdressNet.SearchAddressV2010Q2_element();
        B2C_webservicesGlobaladdressNet.COptimaOption coo= new B2C_webservicesGlobaladdressNet.COptimaOption();
        B2C_webservicesGlobaladdressNet.ArrayOfString aos= new B2C_webservicesGlobaladdressNet.ArrayOfString();
        B2C_webservicesGlobaladdressNet.GetAcceptanceLevel_element gale= new B2C_webservicesGlobaladdressNet.GetAcceptanceLevel_element();
        B2C_webservicesGlobaladdressNet.ProcessAddressWithOptions_element pawo= new B2C_webservicesGlobaladdressNet.ProcessAddressWithOptions_element();
        B2C_webservicesGlobaladdressNet.SelectAlias_element sab= new B2C_webservicesGlobaladdressNet.SelectAlias_element();
        
        B2C_webservicesGlobaladdressNet.ProcessMultipleAddressesResponse_element pmar= new B2C_webservicesGlobaladdressNet.ProcessMultipleAddressesResponse_element();
        B2C_webservicesGlobaladdressNet.EnhancementDataSetObject edso= new B2C_webservicesGlobaladdressNet.EnhancementDataSetObject();
        B2C_webservicesGlobaladdressNet.GetRequiredFieldTypesResponse_element grftr= new B2C_webservicesGlobaladdressNet.GetRequiredFieldTypesResponse_element();
        B2C_webservicesGlobaladdressNet.OptimaCountry oc= new B2C_webservicesGlobaladdressNet.OptimaCountry();
        B2C_webservicesGlobaladdressNet.SelectV2010Q2_element sej= new B2C_webservicesGlobaladdressNet.SelectV2010Q2_element();
        B2C_webservicesGlobaladdressNet.ProcessWithEnhancementEx_element pwee= new B2C_webservicesGlobaladdressNet.ProcessWithEnhancementEx_element();
        B2C_webservicesGlobaladdressNet.ArrayOfEnhancementDataSetObject aoedso= new B2C_webservicesGlobaladdressNet.ArrayOfEnhancementDataSetObject();
        B2C_webservicesGlobaladdressNet.ProcessWithEnhancementResponse_element pwer= new B2C_webservicesGlobaladdressNet.ProcessWithEnhancementResponse_element();
        B2C_webservicesGlobaladdressNet.Select_element se= new B2C_webservicesGlobaladdressNet.Select_element();
        B2C_webservicesGlobaladdressNet.ArrayOfMetaData aomd= new B2C_webservicesGlobaladdressNet.ArrayOfMetaData();
        
        B2C_webservicesGlobaladdressNet.SearchAddressWithOptionsResponse_element sawop= new B2C_webservicesGlobaladdressNet.SearchAddressWithOptionsResponse_element();
        B2C_webservicesGlobaladdressNet.ProcessMultipleAddressesV2010Q2_element pmaec= new B2C_webservicesGlobaladdressNet.ProcessMultipleAddressesV2010Q2_element();
        B2C_webservicesGlobaladdressNet.SelectUnique_element sue= new B2C_webservicesGlobaladdressNet.SelectUnique_element();
        B2C_webservicesGlobaladdressNet.GetTransactionTotalResponse_element gttr= new B2C_webservicesGlobaladdressNet.GetTransactionTotalResponse_element();
        B2C_webservicesGlobaladdressNet.ProcessAddress_element pafdp= new B2C_webservicesGlobaladdressNet.ProcessAddress_element();        
        B2C_webservicesGlobaladdressNet.GetOCO_element goe= new B2C_webservicesGlobaladdressNet.GetOCO_element();
        B2C_webservicesGlobaladdressNet.ArrayOfCOptimaOption aocoj= new B2C_webservicesGlobaladdressNet.ArrayOfCOptimaOption();
        B2C_webservicesGlobaladdressNet.GetTransactionTotal_element gtte= new B2C_webservicesGlobaladdressNet.GetTransactionTotal_element();
        B2C_webservicesGlobaladdressNet.FormatAddressExResponse_element faere= new B2C_webservicesGlobaladdressNet.FormatAddressExResponse_element();
        B2C_webservicesGlobaladdressNet.ProcessAddressWithOptionsResponse_element pawor= new B2C_webservicesGlobaladdressNet.ProcessAddressWithOptionsResponse_element();
        
        B2C_webservicesGlobaladdressNet.ProcessAddressV2010Q2Response_element padd= new B2C_webservicesGlobaladdressNet.ProcessAddressV2010Q2Response_element();
        B2C_webservicesGlobaladdressNet.ArrayOfOFT aotft= new B2C_webservicesGlobaladdressNet.ArrayOfOFT();
        B2C_webservicesGlobaladdressNet.SearchMultipleAddressesV2010Q2_element smag= new B2C_webservicesGlobaladdressNet.SearchMultipleAddressesV2010Q2_element();
        B2C_webservicesGlobaladdressNet.ProcessWithEnhancement_element pwev= new B2C_webservicesGlobaladdressNet.ProcessWithEnhancement_element();
        B2C_webservicesGlobaladdressNet.SelectAliasResponse_element sar= new B2C_webservicesGlobaladdressNet.SelectAliasResponse_element();
        B2C_webservicesGlobaladdressNet.Criteria c= new B2C_webservicesGlobaladdressNet.Criteria();
        B2C_webservicesGlobaladdressNet.SelectV2010Q2Response_element sre= new B2C_webservicesGlobaladdressNet.SelectV2010Q2Response_element();
        B2C_webservicesGlobaladdressNet.SearchAddressEx_element sdee= new B2C_webservicesGlobaladdressNet.SearchAddressEx_element();
        B2C_webservicesGlobaladdressNet.EnhanceContactV2010Q2_element ec1= new B2C_webservicesGlobaladdressNet.EnhanceContactV2010Q2_element();
        B2C_webservicesGlobaladdressNet.GetTransactionHistoryResponse_element gthr= new B2C_webservicesGlobaladdressNet.GetTransactionHistoryResponse_element();
        B2C_webservicesGlobaladdressNet.ProcessMultipleAddressesV2010Q2Response_element pmare= new B2C_webservicesGlobaladdressNet.ProcessMultipleAddressesV2010Q2Response_element();
        B2C_webservicesGlobaladdressNet.COptimaOptionSet coos= new B2C_webservicesGlobaladdressNet.COptimaOptionSet();
        B2C_webservicesGlobaladdressNet.SearchAddress_element saeds= new B2C_webservicesGlobaladdressNet.SearchAddress_element();
        B2C_webservicesGlobaladdressNet.ValidateAddressResponse_element  vare= new B2C_webservicesGlobaladdressNet.ValidateAddressResponse_element ();
        B2C_webservicesGlobaladdressNet.ProcessAddressExResponse_element paere= new B2C_webservicesGlobaladdressNet.ProcessAddressExResponse_element();
        B2C_webservicesGlobaladdressNet.SearchMultipleAddressesV2010Q2Response_element smarec= new B2C_webservicesGlobaladdressNet.SearchMultipleAddressesV2010Q2Response_element();
        B2C_webservicesGlobaladdressNet.GetEnhancementDatasetList_element ged= new B2C_webservicesGlobaladdressNet.GetEnhancementDatasetList_element();
        B2C_webservicesGlobaladdressNet.ArrayOfCriteria aocc= new B2C_webservicesGlobaladdressNet.ArrayOfCriteria();
        B2C_webservicesGlobaladdressNet.GetOCOResponse_element gcre= new B2C_webservicesGlobaladdressNet.GetOCOResponse_element();
        B2C_webservicesGlobaladdressNet.GetCountryListResponse_element gclre= new B2C_webservicesGlobaladdressNet.GetCountryListResponse_element();
        
        B2C_webservicesGlobaladdressNet.SelectUniqueResponse_element  sure= new B2C_webservicesGlobaladdressNet.SelectUniqueResponse_element();
        B2C_webservicesGlobaladdressNet.GetRequiredFieldList_element grfl= new B2C_webservicesGlobaladdressNet.GetRequiredFieldList_element();
        B2C_webservicesGlobaladdressNet.Contact  con= new B2C_webservicesGlobaladdressNet.Contact ();
        B2C_webservicesGlobaladdressNet.ArrayOfOptimaCountry aoocc= new B2C_webservicesGlobaladdressNet.ArrayOfOptimaCountry();
        B2C_webservicesGlobaladdressNet.EnhanceContactV2010Q2Response_element  ecre= new B2C_webservicesGlobaladdressNet.EnhanceContactV2010Q2Response_element();
        B2C_webservicesGlobaladdressNet.StandardiseAddressResponse_element  sared= new B2C_webservicesGlobaladdressNet.StandardiseAddressResponse_element ();
        B2C_webservicesGlobaladdressNet.SearchAddressResponse_element sarcs= new B2C_webservicesGlobaladdressNet.SearchAddressResponse_element ();
        B2C_webservicesGlobaladdressNet.ProcessMultipleAddresses_element pmaed= new B2C_webservicesGlobaladdressNet.ProcessMultipleAddresses_element ();
        B2C_webservicesGlobaladdressNet.GetRequiredFieldTypes_element gerfte= new B2C_webservicesGlobaladdressNet.GetRequiredFieldTypes_element ();
        B2C_webservicesGlobaladdressNet.COptimaOptionMasks coom= new B2C_webservicesGlobaladdressNet.COptimaOptionMasks ();
        B2C_webservicesGlobaladdressNet.SearchAddressV2014Q1Response_element sdrers= new B2C_webservicesGlobaladdressNet.SearchAddressV2014Q1Response_element ();
        B2C_webservicesGlobaladdressNet.MetaData meta= new B2C_webservicesGlobaladdressNet.MetaData ();
        B2C_webservicesGlobaladdressNet.StandardiseAddress_element saedk= new B2C_webservicesGlobaladdressNet.StandardiseAddress_element ();
        B2C_webservicesGlobaladdressNet.FormatAddress_element fa= new B2C_webservicesGlobaladdressNet.FormatAddress_element ();
        B2C_webservicesGlobaladdressNet.SearchAddressV2010Q2Response_element sab1= new B2C_webservicesGlobaladdressNet.SearchAddressV2010Q2Response_element ();
        B2C_webservicesGlobaladdressNet.FormatAddressResponse_element fare= new B2C_webservicesGlobaladdressNet.FormatAddressResponse_element ();
        B2C_webservicesGlobaladdressNet.FormatAddressV2010Q2_element farev= new B2C_webservicesGlobaladdressNet.FormatAddressV2010Q2_element ();
        B2C_webservicesGlobaladdressNet.SelectResponse_element sen= new B2C_webservicesGlobaladdressNet.SelectResponse_element ();
        B2C_webservicesGlobaladdressNet.GlobalAddressSoap gas= new B2C_webservicesGlobaladdressNet.GlobalAddressSoap ();
        
        //Method calls
        
                                
    }
}