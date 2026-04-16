/* test class to test B2C_PTP_Product_Test_Registration */
@isTest
public class B2C_PTP_Product_Test_RegistrationTest {
    
    public @isTest static void  createProduct_Test_Registration()
    {
        Test.startTest();
        // boolean s=   B2C_PTP_Product_Test_Registration.stat;
        // System.assertEquals(false,s);
        
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        
        List<Product_Test_Registration__c> ptReg=B2C_UtilityClass.createProductTestRegRecords(acList,ptList);
        
        System.assertNotEquals(NULL,ptReg);
        List<Product_Test_Registration__c> ptgList=new List<Product_Test_Registration__c> (); 
        List<Product_Test_Registration__c> ptgList2=new List<Product_Test_Registration__c> ();
        
        
        
        
        for(Product_Test_Registration__c p:ptReg){
            p.status__c='Closed';
            ptgList.add(p);
        }
        update ptgList;  
        
        
        
        Test.stopTest();
        
        
        
        
        // System.assertEquals(true,ptReg[3].BlackListed__c);
        //   boolean s=   B2C_PTP_Product_Test_Registration.stat;
        //    System.assertEquals(false,s);
        
        
        
        // System.assertEquals(true,ptgList2[0].Blacklisted__c);
        //  B2C_PTP_Product_Test_Registration pp=new B2C_PTP_Product_Test_Registration();
        // pp.checkRegistrationForPreviousTests(ptgList2);
        
        //System.assertEquals(true,ptReg[0].Person_Account__r.PTP_Blacklisted__c);
        // System.assertEquals('Rejected',ptReg[1].status__c); 
        
        /*  for(integer i=0;i<20;i++){
Product_Test_Registration__c pt=new Product_Test_Registration__c();
pt.Person_Account__c=ptReg[0].Person_Account__c;
pt.Product_Test__c=ptReg[0].Product_Test__c;
pt.Enlistment_Answer_1__c='Ans1'+i;
pt.Enlistment_Answer_2__c='Ans2'+i;
pt.Enlistment_Answer_3__c='Ans3'+i;
pt.Enlistment_Answer_4__c='Ans4'+i;
pt.Enlistment_Answer_5__c='Ans5'+i;
pt.Status__c='Draft';
pt.Blacklisted__c=false;
ptgList2.add(pt);

}
insert ptgList2;        //calls the trigger 
ptgList2[0].Blacklisted__c=true;
update  ptgList2[0]; */
        
        // B2C_PTP_Product_Test_Registration pp=new B2C_PTP_Product_Test_Registration();
        // pp.checkRegistrationForPreviousTests(ptgList2);
        
        
        
    }
    public @isTest static void  createProduct_Test_Registration2(){
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        
        Test.startTest();
        List<Product_Test_Registration__c> ptgList3=new List<Product_Test_Registration__c> (); 
        List<Product_Test_Registration__c> ptReg1=B2C_UtilityClass.createProductTestRegRecords(acList,ptList);
        
        for(Product_Test_Registration__c p:ptReg1){
            p.status__c='Product Sent';
            ptgList3.add(p);
        }
        update ptgList3; 
        Test.stopTest();
    }
    
    public @isTest static void  createProduct_Test_Registration3(){
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        
        
         ptList[0].Send_discount_code__c='Upon Completion';
            update ptList[0];
        Test.startTest();
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> (); 
        
        List<Product_Test_Registration__c> ptReg2=B2C_UtilityClass.createProductTestRegRecords(acList,ptList);
        
        for(Product_Test_Registration__c p:ptReg2){
            p.status__c='Closed';
            ptgList4.add(p);
        }
         Test.stopTest();
        update ptgList4;  
        
       
        
    }
        public @isTest static void  createProduct_Test_Registration4(){
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        
        Test.startTest();
            ptList[0].Send_discount_code__c='Upon Completion';
            update ptList[0];
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> (); 
        
        List<Product_Test_Registration__c> ptReg2=B2C_UtilityClass.createProductTestRegRecordsReview(acList,ptList);
        
        for(Product_Test_Registration__c p:ptReg2){
            p.status__c='Review';
            ptgList4.add(p);
        }
        
        update ptgList4;  
        
        Test.stopTest();
        
    }
     public @isTest static void  createProduct_Test_Registration5(){
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        
        Test.startTest();
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> (); 
        
        List<Product_Test_Registration__c> ptReg2=B2C_UtilityClass.createProductTestRegRecordsReview1(acList,ptList);
        
        for(Product_Test_Registration__c p:ptReg2){
            p.status__c='Review';
            ptgList4.add(p);
        }
        
        update ptgList4;  
        
        Test.stopTest();
        
    }
     public @isTest static void  deleteProduct_Test_Registration(){
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
        
        Test.startTest();
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> (); 
        
        List<Product_Test_Registration__c> ptReg2=B2C_UtilityClass.createProductTestRegRecords(acList,ptList);
        
        for(Product_Test_Registration__c p:ptReg2){
            p.status__c='Closed';
            ptgList4.add(p);
        }
        
        delete ptgList4;  
        
        Test.stopTest();
        
    }
    
      public @isTest static void  createProduct_Test_Registration_01(){
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        List<Product2> prdList=B2C_UtilityClass.createProductRecord();
        List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
          set<id> PTIdSet = new set<id>();
          for(Product_Test__c pt:ptList){
              PTIdSet.add(pt.id);
          }
        Test.startTest();
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> (); 
        
        List<Product_Test_Registration__c> ptReg2=B2C_UtilityClass.createProductTestRegRecords(acList,ptList);
        
        for(Product_Test_Registration__c p:ptReg2){
            p.status__c='Closed';
            ptgList4.add(p);
        }
        B2C_PTP_Product_Test_Registration.CheckPersonAccountActiveNONFuture(PTIdSet);
        delete ptgList4;  
        
        Test.stopTest();
        
    }
}