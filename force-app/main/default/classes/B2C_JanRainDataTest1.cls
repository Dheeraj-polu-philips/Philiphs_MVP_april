/**
@Classname :       B2C_JanRainDataTest1
@Description :     This test class is written to cover B2C_JanRainData. 
@Author:           Sahil Gupta
@Last Modified:    31/03/2015
**/

@isTest(SeeAllData=false)
public class  B2C_JanRainDataTest1{
    static TestMethod void getJanrainConsumerDataTest(){   
    Case caseObj = new Case();    
    
    B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
    B2C_JanrainConsumerDataWrapper consumerWrapperObj = new B2C_JanrainConsumerDataWrapper();
   
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= 'https://philips.dev.janraincapture.com/entity.find?type_name=user';
            insert mycs;
        } 
        test.startTest(); 
        
        //List<Account> accList = new List<Account>();
        //acclist = B2C_TestDataUtility.getPersonAccountData();
        Case caseJanRain = B2C_TestDataUtility.getCasejanRain();
        Case caseJanRain1 = B2C_TestDataUtility.getCasejanRain1();
        Product2 productJanRain = B2C_TestDataUtility.getProductjanRain();
        insert caseJanRain ; 
        insert caseJanRain1 ; 
        insert productJanRain;    
       
        B2C_JanRainData.getJanrainConsumerData('TestNull@mail.com','sdf','jill');
        B2C_JanRainData.getJanrainConsumerData(Null,Null,Null);
        test.stopTest();
    }
    
    static TestMethod void getJanrainConsumerDataTest1(){
    Account newPersonAccount = new account();
    newPersonAccount.lastName = 'gupta';
    Case cas = New Case();
    cas.Last_Name__c = 'gupta';
    insert newPersonAccount;
    insert cas;
     //B2C_JanrainProductDataWrapper productWrapperObj = new B2C_JanrainProductDataWrapper();
    
    }
    

}