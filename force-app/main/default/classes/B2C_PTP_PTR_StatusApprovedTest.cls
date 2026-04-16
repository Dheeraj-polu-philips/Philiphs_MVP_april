// test class to test B2C_PTP_PTR_StatusApproved
@isTest(seeAllData=false)
public class B2C_PTP_PTR_StatusApprovedTest {
   
    //test method for statusApproved nethod
   @isTest static  void statusApprovedtest()
    {
      
    List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
    List<Product2> prdList=B2C_UtilityClass.createProductRecord();
    List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
    
    List<Account> Acclist=new List<Account> ();
        for(Account Acc:acList)
        {
        Acc.Locale__c = '';
        Acclist.add(Acc);
        } 
        update Acclist;
        List<Product_Test_Registration__c> ptReg=B2C_UtilityClass.createProductTestRegRecords(Acclist,ptList);
        
          List<Product_Test_Registration__c> ptgList3=new List<Product_Test_Registration__c> ();
     
          test.startTest();
          for(Product_Test_Registration__c p1:ptReg){
            p1.Locale__c = '';
            p1.status__c='Approved';
            ptgList3.add(p1);
            } 
        update ptgList3;
         test.stopTest();
}

   @isTest static  void statusApprovedtest1()
    {
      
    List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
    List<Product2> prdList=B2C_UtilityClass.createProductRecord();
    List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
    List<Account> Acclist=new List<Account> ();
        for(Account Acc:acList)
        {
        Acc.Locale__c = 'en_US';
        Acclist.add(Acc);
        } 
        update Acclist;
        List<Product_Test_Registration__c> ptReg=B2C_UtilityClass.createProductTestRegRecords(Acclist,ptList);
        
        List<Product_Test_Registration__c> ptgList3=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList5=new List<Product_Test_Registration__c> ();
             
          test.startTest();
            for(Product_Test_Registration__c p1:ptReg){
        p1.Locale__c = 'en_US';
        p1.status__c='Approved';
        ptgList3.add(p1);
        } 
     
        update ptgList3;
    test.stopTest();
}
    //test method for statusApproved nethod
   @isTest static  void statusApprovedtest2()
    {
      
    List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
    List<Product2> prdList=B2C_UtilityClass.createProductRecord();
    List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
    
        List<Account> Acclist=new List<Account> ();
        for(Account Acc:acList)
        {
        Acc.Locale__c = 'es_CL';
        Acclist.add(Acc);
        } 
        update Acclist;
        List<Product_Test_Registration__c> ptReg=B2C_UtilityClass.createProductTestRegRecords(Acclist,ptList);
        
          List<Product_Test_Registration__c> ptgList3=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList5=new List<Product_Test_Registration__c> ();
             
        test.startTest();
        for(Product_Test_Registration__c p1:ptReg){
        p1.Locale__c = 'es_CL';
        p1.status__c='Approved';
        ptgList3.add(p1);
       } 
     update ptgList3;
    test.stopTest();

     }
     //test method for statusApproved nethod
   @isTest static  void statusApprovedtest3()
    {
      
    List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
    List<Product2> prdList=B2C_UtilityClass.createProductRecord();
    List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
    
        List<Account> Acclist=new List<Account> ();
        for(Account Acc:acList)
        {
        Acc.Locale__c = 'en_SA';
        Acclist.add(Acc);
        } 
        update Acclist;
        List<Product_Test_Registration__c> ptReg=B2C_UtilityClass.createProductTestRegRecords(Acclist,ptList);
        
          List<Product_Test_Registration__c> ptgList3=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList5=new List<Product_Test_Registration__c> ();
             
       test.startTest();
          for(Product_Test_Registration__c p1:ptReg){
        p1.Locale__c = 'en_SA';
        p1.status__c='Approved';
        ptgList3.add(p1);
        } 
        
      update ptgList3;
        test.stopTest();

     }
     
    
    
   @isTest static  void statusApprovedtest4()
    {
      
    List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
    List<Product2> prdList=B2C_UtilityClass.createProductRecord();
    List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
    
        List<Account> Acclist=new List<Account> ();
        for(Account Acc:acList)
        {
        Acc.Locale__c = 'ar_RW';
        Acc.FirstName = null;
        Acclist.add(Acc);
        } 
        update Acclist;
        List<Product_Test_Registration__c> ptReg=B2C_UtilityClass.createProductTestRegRecords(Acclist,ptList);
        
          List<Product_Test_Registration__c> ptgList3=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList5=new List<Product_Test_Registration__c> ();

          test.startTest();
        for(Product_Test_Registration__c p1:ptReg){
        p1.Locale__c = 'ar_RW';
        p1.status__c='Approved';
        ptgList3.add(p1);
        } 
     
        update ptgList3;
        test.stopTest();

     }
     //test method for statusApproved nethod
   @isTest static  void statusApprovedtest5()
    {
      
    List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
    List<Product2> prdList=B2C_UtilityClass.createProductRecord();
    List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
    User user = B2C_UtilityClass.createUserRecord1(acList);
        List<Account> Acclist=new List<Account> ();
        for(Account Acc:acList)
        {
        Acc.Locale__c = 'en_AE';
        Acc.FirstName = 'hdkshkdhhhhhhhhhhhhhhhhhhhhhhhhhhhhh';
        Acclist.add(Acc);
        } 
        update Acclist;
        List<Product_Test_Registration__c> ptReg=B2C_UtilityClass.createProductTestRegRecords(Acclist,ptList);
        
          List<Product_Test_Registration__c> ptgList3=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList5=new List<Product_Test_Registration__c> ();
    
       test.startTest();
       user.IsActive = false;
          B2C_PTP_PTR_StatusApproved.UpdateSfUser(user.Id);
          for(Product_Test_Registration__c p1:ptReg){
        p1.Locale__c = 'en_AE';
        p1.status__c='Approved';
        ptgList3.add(p1);
        } 
     
        update ptgList3;
      test.stopTest();
    }
	  @isTest static  void statusApprovedtest6()
    {
      
    List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
    List<Product2> prdList=B2C_UtilityClass.createProductRecord();
    List<Product_Test__c> ptList=B2C_UtilityClass.createProductTestRecordsforPTR(prdList);
    User user = B2C_UtilityClass.createUserRecord1(acList);
        List<Account> Acclist=new List<Account> ();
        for(Account Acc:acList)
        {
        Acc.Locale__c = 'id_ID';
        Acc.FirstName = 'hdkshkdhhhhhhhhhhhhhhhhhhhhhhhhhhhhh';
        Acclist.add(Acc);
        } 
        update Acclist;
        List<Product_Test_Registration__c> ptReg=B2C_UtilityClass.createProductTestRegRecords(Acclist,ptList);
        
          List<Product_Test_Registration__c> ptgList3=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList4=new List<Product_Test_Registration__c> ();
        List<Product_Test_Registration__c> ptgList5=new List<Product_Test_Registration__c> ();
    
       test.startTest();
       user.IsActive = false;
          B2C_PTP_PTR_StatusApproved.UpdateSfUser(user.Id);
          for(Product_Test_Registration__c p1:ptReg){
        p1.Locale__c = 'id_ID';
        p1.status__c='Approved';
        ptgList3.add(p1);
        } 
     
        update ptgList3;
      test.stopTest();
    }
  
}