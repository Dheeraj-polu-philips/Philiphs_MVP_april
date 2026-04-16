/**
@Classname     :     B2C_Search_Hybris_Orders_ClassTest
@Description   :     This test class is written to cover B2C_Search_Hybris_Orders_Class . 
@Author        :     Ramandeep Kaur
@Last Modified :     01/10/2017
**/

@isTest(SeeAllData=false)
public class  B2C_Search_Hybris_Orders_ClassTest{
    
    static Locale__c loc = new Locale__c();
    static Case testCase = new Case();
    static Account testAcct = new Account();
    static Product2 p2 = new product2();
    
    public class WrapperProdDetailsController{
        
        @AuraEnabled
        public String prodName{get;set;}
        @AuraEnabled
        public Integer quantity{get;set;}
        @AuraEnabled
        public String Status{get;set;}
        @AuraEnabled
        public String statusDate{get;set;}
        @AuraEnabled
        public String track{get;set;}
        @AuraEnabled
        public String trackUrl{get;set;}
        
        
        public WrapperProdDetailsController(String name,Integer quan,String st,String sDate, String tr, String urlTrack){
            this.prodName = name;
            this.quantity = quan;
            this.Status = st;
            this.track = tr;
            this.statusDate = sDate;
            this.trackUrl = urlTrack;
        }   
    } 
    
    public class WrapperOrderDetailsController{
        
        @AuraEnabled
        public String OrderNumber{get;set;}
        @AuraEnabled
        public String DatePlaced{get;set;}
        @AuraEnabled
        public String OrderStatus{get;set;}
        @AuraEnabled
        public String Store{get;set;}
        @AuraEnabled
        public String Site{get;set;}
        @AuraEnabled
        public String OrderAmount{get;set;}
        @AuraEnabled
        public String OrderDiscount{get;set;}
        @AuraEnabled
        public String DelName{get;set;}
        @AuraEnabled
        public String DelAddress{get;set;}
        @AuraEnabled
        public String DelCode{get;set;}
        @AuraEnabled
        public String DelCity{get;set;}
        @AuraEnabled
        public String DelUUID{get;set;}
        @AuraEnabled
        public String DelPhone{get;set;}
        @AuraEnabled
        public String DelCountry{get;set;}
        @AuraEnabled
        public String DelStatusNew{get;set;}
        @AuraEnabled
        public String DelMode{get;set;}
        @AuraEnabled
        public String DelState{get;set;}
        @AuraEnabled
        public String DelFirstName{get;set;}
        @AuraEnabled
        public String DelLastName{get;set;}
        @AuraEnabled
        public String uEmail{get;set;}
        @AuraEnabled
        public List<String> promotions{get;set;}
        @AuraEnabled
        public List<String> vouchers{get;set;}
        @AuraEnabled
        public List<WrapperProdDetailsController> prodDetailsList{get;set;} // ApexClass version fix - AuraEnabled properties require at least one of the following global, public

        
        public WrapperOrderDetailsController(String OANumber,String datePlcd,String OrdStat,String Str,String St,
                                             String OAAmount, String disc, String name, String add, String pCode, String city, 
                                             String uuid, String phn, String cnty,String status, String mode, String state, String firstName, String lastName, String mail, List<String> prom, List<String> vch, List<WrapperProdDetailsController> prods){
                                                 this.OrderNumber = OANumber;
                                                 this.DatePlaced = datePlcd;
                                                 this.OrderStatus = OrdStat;
                                                 this.OrderAmount = OAAmount;
                                                 this.Store = Str;
                                                 this.Site = St;
                                                 this.OrderDiscount = disc;
                                                 this.DelStatusNew = status;
                                                 this.DelName = name;
                                                 this.DelAddress = add;
                                                 this.DelCode = pCode;
                                                 this.DelCity = city;
                                                 this.DelUUID = uuid;
                                                 this.DelPhone = phn;
                                                 this.DelCountry = cnty;
                                                 this.DelState = state;
                                                 this.DelFirstName = firstName;
                                                 this.DelLastName = lastName;
                                                 this.uEmail = mail;
                                                 this.promotions = prom;
                                                 this.vouchers = vch;
                                                 this.prodDetailsList = prods;
                                                 this.DelMode = mode;
                                             }   
    } 
    
    
    static void dataSetup() {
        p2.name='Test';
        p2.Language__c = 'AEN';
        p2.Product_Country__c = 'US';
        insert p2;   
        
        // Create a test account
        testAcct.Name = 'My Test Account';
        testAcct.UUID__c = '123456';
        insert testAcct;
        
        //Create a test case        
        testCase.Origin = 'Phone';
        testCase.Status = 'New';
        testCase.Order_Number__c = '1234';      
        insert testCase;
        
        //Create test Locale       
        loc.Name = 'en_US';
        loc.CCR_Language_Code__c = 'AEN';
        loc.Language__c = 'en';
        loc.Language_Name__c = 'English';
        insert loc;
        
    }
    
    @isTest static void getHybrisOrderTest(){
        dataSetup();
        B2C_Search_Hybris_Orders_Class.WrapperDemoController demoWrap = new B2C_Search_Hybris_Orders_Class.WrapperDemoController('Test','Test','Test',2,'Test','Test');
        B2C_Search_Hybris_Orders_Class.WrapperProdDetailsController prodWrap = new B2C_Search_Hybris_Orders_Class.WrapperProdDetailsController('Test',2,'Test','Test','Test','Test');
        B2C_Search_Hybris_Orders_Class.WrapperOrderDetailsController orderWrap = new B2C_Search_Hybris_Orders_Class.WrapperOrderDetailsController('Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test',null,null,null);
        string s2 = '[{"OrderNumber":"1234","DatePlaced":"2017/03/03","OrderStatus":"New","OrderAmount":"2500","Store":"Test","Site":"Test","OrderDiscount":"10","DelName":"ABC","DelAddress":"Test Add","DelCode":"Code","DelCity":"City","DelUUID":"123456","DelPhone":"8889894563","DelCountry":"US","DelState":"US","DelFirstName":"XYZ","DelLastName":"LName","uEmail":"xyz@gmail.com","promotions":["Data1","Data2"],"vouchers":["Voucher1","Voucher2"],"prodDetailsList":[{"prodName":"Test","quantity":2,"Status":"New","statusDate":"2017/04/04","track":"Test Track","trackUrl":"trackur123"}]}]';
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_HybrisServicesMock(true));     
        B2C_Search_Hybris_Orders_Class.getOrderOverview('Test');
        B2C_Search_Hybris_Orders_Class.associateCase(testCase.id,s2,'Test');
        B2C_Search_Hybris_Orders_Class.checkEmail('xyz@gmail.com');     
        Test.stopTest();                        
    }
    
    @isTest static void getHybrisOrderTest1(){
        dataSetup();
        testAcct.UUID__c = null;
        update testAcct;
        string s2 = '[{"OrderNumber":"1234","DatePlaced":"2017/03/03","OrderStatus":"New","OrderAmount":"2500","Store":"Test","Site":"Test","OrderDiscount":"10","DelName":"ABC","DelAddress":"Test Add","DelCode":"Code","DelCity":"City","DelUUID":"123456","DelPhone":"8889894563","DelCountry":"US","DelState":"US","DelFirstName":"XYZ","DelLastName":"LName","uEmail":"xyz@gmail.com"}]';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_HybrisServicesMock(true));
        B2C_Search_Hybris_Orders_Class.getOrderOverview('Test');
        B2C_Search_Hybris_Orders_Class.associateCase(testCase.id,s2,'Test');
        B2C_Search_Hybris_Orders_Class.checkEmail('xyz@gmail.com');
        Test.stopTest();                        
    }
    
    @isTest static void getHybrisOrderTest2(){
        dataSetup();
        testAcct.UUID__c = null;
        update testAcct;
        string s2 = '[{"OrderNumber":"1234","DatePlaced":"2017/03/03","OrderStatus":"New","OrderAmount":"2500","Store":"Test","Site":"Test","OrderDiscount":"10","DelName":"ABC","DelAddress":"Test Add","DelCode":"Code","DelCity":"City","DelPhone":"8889894563","DelCountry":"US","DelState":"US","DelFirstName":"XYZ","DelLastName":"LName","uEmail":"xyz@gmail.com"}]';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_HybrisServicesMock(true));
        B2C_Search_Hybris_Orders_Class.getOrderOverview('Test');
        B2C_Search_Hybris_Orders_Class.associateCase(testCase.id,s2,'Test');
        B2C_Search_Hybris_Orders_Class.checkEmail('xyz@gmail.com');
        Test.stopTest();                        
    }
    
    @isTest static void getHybrisOrderTest3(){
        dataSetup();
        Product2 p3 = new product2(name='Test');
        insert p3;          
        List<WrapperProdDetailsController> prodList = new List<WrapperProdDetailsController>();
        prodList.add(new WrapperProdDetailsController('TestName',2,'New','2017/03/04','track','trackurl123'));
        
        string s2 = '[{"OrderNumber":"1234","DatePlaced":"2017/03/03","OrderStatus":"New","OrderAmount":"2500","Store":"Test","Site":"Test","OrderDiscount":"10","DelName":"ABC","DelAddress":"Test Add","DelCode":"Code","DelCity":"City","DelUUID":"123456","DelPhone":"8889894563","DelCountry":"US","DelState":"US","DelFirstName":"XYZ","DelLastName":"LName","uEmail":"xyz@gmail.com","promotions":["Data1","Data2"],"vouchers":["Voucher1","Voucher2"],"prodDetailsList":[{"prodName":"Test","quantity":2,"Status":"New","statusDate":"2017/04/04","track":"Test Track","trackUrl":"trackur123"},{"prodName":"Test1","quantity":3,"Status":"New","statusDate":"2017/04/04","track":"Test Track1","trackUrl":"trackur1234"}]}]';        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_HybrisServicesMock(true));
        B2C_Search_Hybris_Orders_Class.getOrderOverview('Test');
        B2C_Search_Hybris_Orders_Class.associateCase(testCase.id,s2,'Test');
        B2C_Search_Hybris_Orders_Class.checkEmail('xyz@gmail.com');
        Test.stopTest();                        
    }
    
    @isTest static void getHybrisOrderTest4(){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_HybrisServicesMock(true));      
        B2C_Search_Hybris_Orders_Class.getOrderOverview('abc@gmail.com');
        B2C_Search_Hybris_Orders_Class.getOrderNumberOverview('1234');
        Test.stopTest();                        
    }
    
}