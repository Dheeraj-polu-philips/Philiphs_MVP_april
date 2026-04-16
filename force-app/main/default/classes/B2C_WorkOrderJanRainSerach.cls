/**
@Classname :       B2C_WorkOrderJanRainSerach
@Description :     This class is written to get Consumer and Products records from Janrain and copy them in SFDC. 
@Author:           
@Last Modified:    
**/

global with sharing class B2C_WorkOrderJanRainSerach
{
    private static Map<String, Object> parameters = new Map<String, Object>();
    public static List<B2C_JanrainConsumerDataWrapper> search360List;
    public static B2C_JanrainConsumerDataWrapper search360;
    Public static List<Account> janrainAccountListInsert;
    Public static List<B2C_JanrainProductDataWrapper> janrainProductList;
    Public static Set<String> uuid = new Set<String>();
    Public static List<Product2> productModelNumberList=new List<Product2>();
    Public static List<Asset> assetInsertList;
    Public static Map<String,Object> resultMap = new Map<String,Object>();
    Public static Map<String,Object> primaryAddressMap = new Map<String,Object>();
    Public static Account  newAccountInfo= new Account ();
                        
    public static Account searchJanRain(String jainRainString,B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation)
    {
        parameters = (Map<String, Object>) JSON.deserializeUntyped(jainRainString);
        List<Object>deserializedResultList=(List<Object>)parameters.get('results');
        if(deserializedResultList==null || deserializedResultList.Isempty())
        {
            return Null;
        }
        Else
        {
            search360List = new List<B2C_JanrainConsumerDataWrapper> ();
            for(Object strt: deserializedResultList)
            {
                resultMap = (Map<String, Object>) strt;
                if(resultMap.get('primaryAddress')!=null)
                {
                    primaryAddressMap = (Map<String,Object>)resultMap.get('primaryAddress');
                }
                search360 = new B2C_JanrainConsumerDataWrapper();
                if(resultMap .get('email')!=null)
                {
                    search360.email360 = (String)resultMap .get('email');
                }
                if(resultMap .get('lastLogin')!=null)
                {
                    search360.lastlogin360 = (String)resultMap .get('lastLogin');
                }
                if(resultMap .get('givenName')!=null)
                {
                    search360.givenname360 = (String)resultMap .get('givenName');
                }
                if(resultMap .get('familyName')!=null)
                {
                    search360.LastName360 =  (String)resultMap .get('familyName');
                }
                if(resultMap .get('uuid')!=null)
                {
                    search360.uuid360  = (String)resultMap .get('uuid');
                }
                if(resultMap .get('gender')!=null)
                {
                    search360.gender360= (String)resultMap .get('gender');
                }
                if(resultMap .get('birthday')!=null)
                {
                    search360.birthday360 = (String)resultMap .get('birthday');
                }
                if(primaryAddressMap.get('address1')!=null)
                {
                    search360.primaryAddress1360 = (String)primaryAddressMap.get('address1');
                }
                if(primaryAddressMap.get('address2')!=null)
                {
                    search360.primaryAddress2360 = (String)primaryAddressMap.get('address2');
                }
                if(primaryAddressMap.get('address3')!=null)
                {
                    search360.primaryAddress3360 = (String)primaryAddressMap.get('address3');
                }
                if(primaryAddressMap.get('city')!=null)
                {
                    search360.city360 = (String)primaryAddressMap.get('city');
                }
                if(primaryAddressMap.get('dayTimePhoneNumber')!=null)
                {
                    search360.mobile360 = (String)primaryAddressMap.get('dayTimePhoneNumber');
                }
                if(primaryAddressMap.get('zip')!=null)
                {
                    search360.zip360 = (String)primaryAddressMap.get('zip');
                }
                if(primaryAddressMap.get('state')!=null)
                {
                    search360.state360 = (String)primaryAddressMap.get('state');
                }
                if(primaryAddressMap.get('state')!=null)
                {
                    search360.state360 = (String)primaryAddressMap.get('state');
                }
                if(primaryAddressMap.get('country')!=null)
                {
                    search360.country360 = (String)primaryAddressMap.get('country');
                }
                search360List.add(search360); 
                uuid.add(search360.uuid360);
            }
            if(search360!=null)
            {
                B2C_JanRainData.janrainEmail = search360.email360; //Added By Nithin for ITAAP (US-3827844)
                B2C_JanRainData.getJanrainProductsData(search360.uuid360);
                system.debug(LoggingLevel.Info, 'search360 #### : ' + search360);
                system.debug('WorkOrderInformation#### : ' + WorkOrderInformation);
                newAccountInfo = B2C_WorkOrderClassExt.mapAccount(search360, WorkOrderInformation, true);
                system.debug('newAccountInfo #### : ' + newAccountInfo);
                list<account> accountList=new List<Account>();
                accountList.add(newAccountInfo);
                if(accountList != null && !Test.IsRunningTest())
                {
                    B2C_JanRainData.insertJanrainProducts(accountList);
                    system.debug('List'+newAccountInfo);
                }
            }
            return newAccountInfo;
        }
    }
}