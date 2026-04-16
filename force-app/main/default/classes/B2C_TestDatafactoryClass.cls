/**
* @ClassName         : TestDatafactoryClass
* @Description       : This is utility class for storing the test data of B2C classes.
* @Last Modified     : 26/11/2019

**/
@isTest 
public with sharing class B2C_TestDatafactoryClass
{

/**    @Description : This method creates Account record.
    * @param       : Account
    * @return      : Account records**/
    
    public static Account createAccount(Boolean doInsert)
    {
        Id accRec = [Select Id From RecordType Where SObjectType ='Account' and name = 'Person Account' limit 1].id;
        Account acc = new Account();
        //acc.Name = 'OmniNew';
        acc.RecordTypeId = accRec;
        acc.FirstName = 'Onkar11';
        acc.LastName = 'Raj';
        acc.PersonEmail = 'omi.raj11@gmail.com';
        acc.PersonHomePhone= '9561987500';
        acc.Retype_Home_Phone__pc = '95619875';
        acc.PersonMobilePhone ='999007';
        acc.Retype_Mobile_Phone__pc = '999007';
        acc.Phone_Type__pc = 'Other Work';
        
        insert acc;
        return acc;
    }
    public static Account createAccount2(Boolean doInsert){
    
    Account acc1 =new Account(name ='Test Acc');
        acc1.RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId();
        acc1.Type='Workshop';
        acc1.Inactive__c=false;
        insert acc1;
        return acc1;
        }
        
    public static Account createAccount3(Boolean doInsert){     
     Account acc3=new Account();
       acc3.Name='Test Attachment';
        acc3.RecordTypeId=[Select Name, Id From RecordType where sObjectType='Account' AND isActive=true AND Name='Business Account'].Id;
        acc3.BillingCountry ='Netherlands';
        insert acc3; 
         return acc3;
        }
          
    public static Contact createcontact(Boolean doInsert)
    {
        Contact c = new Contact();
        c.LastName='Feed Test';
        insert c;
        return c;
    }
    
     public static Task createtsk(Boolean doInsert,Id cseid)
    {
        Task tsk = new Task();
        tsk.WhatId=[select id from Case where id=:cseid].Id;
        tsk.IsChatTranscript__c=false;
        tsk.Chat_Email__c='test@test.com';
        insert tsk;
        return tsk;
    }
    
    public static Contact createcontact2(Boolean doInsert,Id acct3id)
    {
        Contact cont = new Contact();
        cont.AccountId =acct3id;
        cont.LastName='Test ContactAttachment';
        cont.Email='snehal.raut1@wipro.com';
        insert cont;
        return cont;
    }
    
    public static Case createcase4(Boolean doInsert,Id acct3id ,Id contid)
    {
        Case cse=new Case();
        cse.ContactId=contid;
        cse.AccountId=acct3id;
        insert cse;
        return cse;
    }
    
    public static Case createcase5(Boolean doInsert,Id acct3id)
    {
        Case cse1=new Case();
        cse1.AccountId=acct3id;
        insert cse1;
        return cse1;
    }
    
    public static Case createnewcase1(Boolean doInsert,Id acctid)
    {
        Case newCase = new Case();
                    newcase.accountID = acctid;
                    newcase.Status = 'New';
                    newcase.Origin = 'Inbound Call';
                    newcase.Case_Domain__c = 'Update Information';
                    newcase.Case_Type__c = 'Customer Details';
                    newcase.Case_Reason__c = 'Existing Information';
                    newcase.isCreatedForPersonAccountUpdate__c = true;
                    newcase.Subject = 'Update Information after confirmation with Subscriber';  
                    newcase.Description = '';
                    insert newcase;
                     return newcase;
    }
    
    public static FeedItem createfeed(Boolean doInsert,Id cid)
    {
         FeedItem fitem = new FeedItem();
        fItem.ParentId=cid;
        fItem.Body='Feed Body';
        insert fItem;
        return fItem;
    }
    public static Master_Product__c createmasterProd (Boolean doInsert)
    {
    Master_Product__c masterProd = new Master_Product__c();
    masterProd.IsMedicalDevice__c=true;
    masterProd.Name ='Test Master Prod';
    insert masterProd;
    return masterProd;
    }
    
     public static Product2 createProd (Boolean doInsert,Id masterProdid)
     {
     Locale__c loc = new Locale__c();
     loc.Name='en_US2';
     insert loc; 
     // [SELECT ID, NAME FROM Locale__c WHERE NAME ='en_US'];
     Product2 prod1 =new Product2();
     prod1.Medical_Device__c=true;
     prod1.ProductId__c=masterProdid;
     prod1.Name ='Test Prood1';
     prod1.ProductCode ='te6876';
     prod1.LocaleId__c=loc.Id;
     prod1.Product_Country__c ='India';
     prod1.zqu__SKU__c='XYSK';
     insert prod1;
     return prod1;
     
    }
    
    public static Asset createAsset(Boolean doInsert,Id accid,id prod1id)
    {
    Asset ast =new Asset();
    ast.Name='Test';
    ast.AccountId = accid;
    ast.product2Id=prod1id; 
    ast.SerialNumber = NULL;
    insert ast;
     return ast; 
}

public static Asset createAsset1(Boolean doInsert,Id accid,id prod1id)
    {
    Asset ast =new Asset();
    ast.Name = 'TestAsset123';
    ast.AccountId = accid;
    ast.product2Id=prod1id;
        insert ast;
        return ast;
}


public static Md5Hash__c md5custsetting (Boolean doInsert)
{
Md5Hash__c mdCustmSetting = new Md5Hash__c();
    mdCustmSetting.Hash_Code__c ='0000111112222';
    insert mdCustmSetting;
    return mdCustmSetting;
    
    }
    
    public static Product2 createPro (Boolean doInsert)
{
 Product2 product = new Product2();
    product.Name='7178830P0Test';
    product.Category__c ='Choose a fixture Test';
    product.SubCategory__c = 'myKidsRoom Test';
    product.Product_Country__c ='GB';
    insert product;
    return product;
    
    }
    public static Product2 createPro1 (Boolean doInsert)
{
 Product2 productobj = new Product2();
    productobj.Name='testProduct12';
    productobj.Category__c ='Choose a fixture Test';
    productobj.SubCategory__c = 'testProduct Sub Cate Test';
    productobj.Product_Country__c ='GB';
    insert productobj;
    return productobj;
 
    
    }
    

    public static list<Recommendation> createRecommendation(Boolean doInsert)
    {
    
    Product2 product = new Product2();
    product.Name='7178830P0Test';
    product.Category__c ='Choose a fixture Test';
    product.SubCategory__c = 'myKidsRoom Test';
    product.Product_Country__c ='GB';
    insert product;
    
   Product2 productobj = new Product2();
    productobj.Name='testProduct12';
    productobj.Category__c ='Choose a fixture Test';
    productobj.SubCategory__c = 'testProduct Sub Cate Test';
    productobj.Product_Country__c ='GB';
    insert productobj;
     
       List<Recommendation> reclst = new List<Recommendation>();
    
    Recommendation recObj = new Recommendation();
                    recObj.Name = 'My Test Class Campaign';
                    recObj.Campaign_Category__c = System.Label.B2C_Camapaign_Category;
                    recObj.Category__c = System.Label.B2C_Camapaign_Category;
                    recObj.Description = 'Description';
                    recObj.Country_Code__c = 'GB';
                    recObj.VoucherPercentage__c = '10';
                    recObj.Valid_From__c = system.today();
                    recObj.Valid_Till__c = system.today() + 1;
                    recObj.AcceptanceLabel = System.Label.B2C_Campaign_Accept;
                    recObj.ActionReference= System.Label.B2C_Apply_Voucher;
                    recObj.RejectionLabel= System.Label.B2C_Campaign_Reject;
                    recObj.Product_Category__c = product.Category__c ;
                    /*recObj.Product_CTN__c = product.Name;
                    recObj.Product_Sub_Category__c = '';*/
                    insert recObj;
                    reclst.add(recObj);
    
            
                    Recommendation recObj1 = new Recommendation();
                    recObj1.Name = 'My Test Class Campaign2';
                    recObj1.Campaign_Category__c = '';
                    recObj1.Category__c = '';
                    recObj1.Description = 'Description';
                    recObj1.Country_Code__c = 'GB';
                    recObj1.VoucherPercentage__c = '10';
                    recObj1.Valid_From__c = system.today();
                    recObj1.Valid_Till__c = system.today() + 13;
                    recObj1.AcceptanceLabel = System.Label.B2C_Campaign_Accept;
                    recObj1.ActionReference= System.Label.B2C_Apply_Voucher;
                    recObj1.RejectionLabel= System.Label.B2C_Campaign_Reject;
                    recObj1.Product_Category__c = productobj.Category__c ;
                    
                    insert recObj1;
                    reclst.add(recObj1);
    
    
            Recommendation recObjNew = new Recommendation();
                    recObjNew.Name = 'My Test Class Campaign12';
                    recObjNew.Campaign_Category__c = 'Subscription';
                    recObjNew.Category__c = System.Label.B2C_Camapaign_Category;
                    recObjNew.Description = 'Description';
                    recObjNew.Country_Code__c = 'GB';
                    recObjNew.VoucherPercentage__c = '10';
                    recObjNew.Valid_From__c = system.today();
                    recObjNew.Valid_Till__c = system.today() + 13;
                    recObjNew.AcceptanceLabel = System.Label.B2C_Campaign_Accept;
                    recObjNew.ActionReference= System.Label.B2C_Apply_Voucher;
                    recObjNew.RejectionLabel= System.Label.B2C_Campaign_Reject;
                    recObjNew.Product_Category__c = productobj.Category__c ;
                    recObjNew.Product_CTN__c = '';
                    recObjNew.Product_Sub_Category__c = productobj.SubCategory__c;
                    insert recObjNew;
                    reclst.add(recObjNew);
            
          
            Voucher__c voucher = new Voucher__c();
            voucher.Subtype_of_voucher__c='10';
            voucher.Country_Code__c='GB';
                    voucher.Type_of_voucher__c='Percentage';
                    voucher.Status__c='Not Shared';
                    voucher.Start_Date__c=system.today();
                    voucher.End_Date__c=system.today() +1;
            insert voucher;
            Product2 productobj1 = new Product2();
                    productobj1.Name='United Product';
                    productobj1.Category__c ='United Product Category';
                    productobj1.SubCategory__c = 'United Product SubCat';
                    productobj1.Product_Country__c ='GB';
                    insert productobj1;
                    
                   Recommendation recObj2 = new Recommendation();
                    recObj2.Name = 'My Test Class Campaign3';
                    recObj2.Campaign_Category__c = 'Subscription';
                    recObj2.Category__c = System.Label.B2C_Camapaign_Category;
                    recObj2.Description = 'Description';
                    recObj2.Country_Code__c = 'GB';
                    recObj2.VoucherPercentage__c = '10';
                    recObj2.Valid_From__c = system.today();
                    recObj2.Valid_Till__c = system.today() + 13;
                    recObj2.AcceptanceLabel = System.Label.B2C_Campaign_Accept;
                    recObj2.ActionReference= System.Label.B2C_Apply_Non_Percentage_Voucher;
                    recObj2.RejectionLabel= System.Label.B2C_Campaign_Reject;
                    recObj2.Product_Category__c = productobj1.Category__c ;
                    recObj2.Product_CTN__c = productobj1.Name;
                    recObj2.Product_Sub_Category__c = productobj1.SubCategory__c;
                    insert recObj2;
                    reclst.add(recObj2);
        
            Recommendation recObj3 = new Recommendation();
                    recObj3.Name = 'My Test Class Campaign1';
                    recObj3.Campaign_Category__c = 'Subscription';
                    recObj3.Category__c = System.Label.B2C_Camapaign_Category;
                    recObj3.Description = 'Description';
                    recObj3.Country_Code__c = 'GB';
                    recObj3.VoucherPercentage__c = '10';
                    recObj3.Valid_From__c = system.today();
                    recObj3.Valid_Till__c = system.today() + 23;
                    recObj3.AcceptanceLabel = System.Label.B2C_Campaign_Accept;
                    recObj3.ActionReference= System.Label.B2C_Apply_Non_Percentage_Voucher;
                    recObj3.RejectionLabel= System.Label.B2C_Campaign_Reject;
                    recObj3.Product_Category__c = productobj1.Category__c ;
                    recObj3.Product_CTN__c = '';
                    recObj3.Product_Sub_Category__c = productobj1.SubCategory__c;
                    insert recObj3;
                    reclst.add(recObj3);
    
            Recommendation recObjExc = new Recommendation();
                    recObjExc.Name ='Test Exception' ;
                    recObjExc.Campaign_Category__c = 'Subscription';
                    recObjExc.Category__c = System.Label.B2C_Camapaign_Category;
                    recObjExc.Description = 'Description';
                    recObjExc.Country_Code__c = 'GB';
                    recObjExc.VoucherPercentage__c = '10';
                    recObjExc.Valid_From__c = system.today();
                    recObjExc.Valid_Till__c = system.today() + 23;
                    recObjExc.AcceptanceLabel = System.Label.B2C_Campaign_Accept;
                    recObjExc.ActionReference= System.Label.B2C_Apply_Non_Percentage_Voucher;
                    recObjExc.RejectionLabel= System.Label.B2C_Campaign_Reject;
                    recObjExc.Product_Category__c = productobj1.Category__c ;
                    recObjExc.Product_CTN__c = '';
                    recObjExc.Product_Sub_Category__c = '000000';
                    insert recObjExc;
                    reclst.add(recObjExc);
 
 
 return reclst;  
 }
  public static List<task> getAttachmentTaskList(List<case> attachmentCaseList) {
        
        list<task> attachmentTaskList= new List<Task>();
        for(integer loopVar=0;loopVar<2;loopVar++) {
            task newTask= new task();
            newTask.IsChatTranscript__c=true;
            if(loopVar==0) {
             newTask.WhatId=null;
             newTask.Chat_Email__c='test@onlinechat.com'; 
             newTask.CallObject='1';         
            }else{
            newTask.WhatId=attachmentCaseList[1].Id;
             newTask.Chat_Email__c='test@onlinechat.com';  
             newTask.CallObject='2'; 
            }
            attachmentTaskList.add(newTask);
        }
           return attachmentTaskList;      
}

public static Case createCase(Boolean doInsert,Id accid,Id astid){
Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
List<Case> csList = new List<Case>();
Case newCase = new Case();
                    newcase.accountID = accid;
                    newcase.Status = 'New';
                    newcase.Origin = 'Inbound Call';
                    newcase.Case_Domain__c = 'Update Information';
                    newcase.Case_Type__c = 'Customer Details';
                    newcase.Case_Reason__c = 'Existing Information';
                    newcase.isCreatedForPersonAccountUpdate__c = true;
                    newcase.Subject = 'Update Information after confirmation with Subscriber';  
                    newcase.Description = '';
                    newcase.Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)';
                    newcase.MDReason__c = 'PCKG: Packaging related issue';
                    newcase.assetId = astid;
                    newcase.recordtypeId=caseProdRecordTypeId;
        //insert newcase;
        return newcase;
       // csList.add(newcase);
}

public static Case createCase2(Boolean doInsert,Id accid,Id astid,Id prodid){
Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
Case cas2 = new Case();
         cas2.Subject='Test Cse';
         cas2.Replacement_Order_Status__c='000 - Order Created';
         cas2.Work_Order_Status__c='111 - Order created partly';
         cas2.Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)';
         cas2.MDReason__c = 'PCKG: Packaging related issue';
         cas2.Status='New';
         cas2.Origin='Email';
         cas2.assetId = astid;
         cas2.RO_Sales_Info__c='Sales Info';
         cas2.Exchange_By_Model__c=prodid;
         cas2.Work_Order_Warranty__c='In Warranty';
         cas2.Workshop__c=accid;
         cas2.Work_Order_Type__c='Repair';
         cas2.AccountId=accid;
         cas2.recordtypeId=caseProdRecordTypeId;
        //insert cas2;
        return cas2;
        }
        
public static Case createCase1(Boolean doInsert,Id accid,Id astid,Id prodid){ 
Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
       Case cas1 = new Case();
       cas1.Subject='Test Cse';
        cas1.Replacement_Order_Status__c='000 - Order Created';
        cas1.Work_Order_Status__c='111 - Order created partly';
        cas1.Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)'; 
        cas1.MDReason__c = 'PCKG: Packaging related issue';
        cas1.Status='New';
        cas1.Origin='Email';
        cas1.assetId = astid;
        cas1.RO_Sales_Info__c='Sales Info';
         cas1.Exchange_By_Model__c=prodid;
         cas1.Work_Order_Type__c='Repair';
         cas1.Work_Order_Warranty__c='Out of Warranty';
         cas1.Workshop__c=accid;
         cas1.AccountId=accid;
         cas1.recordtypeId=caseProdRecordTypeId;
        //insert cas1;
        return cas1;       
}
public static ServiceContract createScontract(Boolean doInsert,Id accid){
ServiceContract scontr = new ServiceContract();
            scontr.AccountId=accid;
            scontr.Name='Test Contract';
            scontr.Service_Status__c='New';
            scontr.Auxillary_Status__c='Pending Unit Assignment';
            insert scontr;
            return scontr;
            }
            
     public static B2C_CountrySettings__c createCSetting1(Boolean doInsert){   
        B2C_CountrySettings__c cSetting1 = new B2C_CountrySettings__c();
        cSetting1.Name='BR1';
        cSetting1.Order_Interface__c='SAP PIL';
        cSetting1.OutOfWarranty_orderType__c='YBFF';
        cSetting1.Conditions_OutOfWarranty__c='ZCIP|BAVI|';
        cSetting1.Conditions_InWarranty__c='|||002||';
        cSetting1.Automated_Repl_Order__c='N';
        cSetting1.Default_Currency__c='BRL';
        cSetting1.InWarranty_OrderType__c='YBFF';
        cSetting1.InWarranty_StorageLocation__c='SERV';
        cSetting1.OutOfWarranty_StorageLocation__c='SERV';
        cSetting1.OutOfWarranty_orderType__c='YAOR';
        cSetting1.InWarranty_OTC_Number__c='0000000212';
        cSetting1.OutOfWarranty_OTC_Number__c='0000000213';
        cSetting1.Chat_Transcript_Email_Template__c='test';
        insert cSetting1; 
        return cSetting1;
        }
        
         public static B2C_CountrySettings__c createCSetting(Boolean doInsert){   
       B2C_CountrySettings__c cSetting = new B2C_CountrySettings__c();
        cSetting.Name='INTEst';
        cSetting.Order_Interface__c='SAP PIL';
        cSetting.InWarranty_OrderType__c='YBFF';
        cSetting.Conditions_InWarranty__c='|||002||';
        cSetting.InWarranty_StorageLocation__c='SERV';
        cSetting.InWarranty_OTC_Number__c='0000000212';
        insert cSetting;
        return cSetting;
        }
        
         public static B2C_CountrySettings__c createCSetting11(Boolean doInsert){   
       B2C_CountrySettings__c cSetting11 = new B2C_CountrySettings__c();
        cSetting11.Name='BRTEst';
        cSetting11.Order_Interface__c='SAP PIL';
        cSetting11.OutOfWarranty_orderType__c='YBFF';
        cSetting11.Conditions_OutOfWarranty__c='ZCIP|BAVI|';
        cSetting11.OutOfWarranty_StorageLocation__c='SERV';
        cSetting11.OutOfWarranty_OTC_Number__c='0000000213';
        insert cSetting11;
        return cSetting11;
        }
        
        public static B2C_CountrySettings__c createCSetting2(Boolean doInsert){  
        B2C_CountrySettings__c cSetting2 = new B2C_CountrySettings__c();
        cSetting2.Name='NewTEst';
        cSetting2.Order_Interface__c='Test';
        cSetting2.OutOfWarranty_orderType__c='BFF';
        cSetting2.Conditions_OutOfWarranty__c='ZCIP|BAVI|';
        cSetting2.OutOfWarranty_StorageLocation__c='SERV';
        cSetting2.OutOfWarranty_OTC_Number__c='00000002133';
        cSetting2.OutOfWarranty_orderType__c='oofwa';
        insert cSetting2;
        return cSetting2;
        }
        
         public static B2C_SMSConfigTable__c createCSetting3(Boolean doInsert){  
        B2C_SMSConfigTable__c csSetting3 = new B2C_SMSConfigTable__c();
        csSetting3.Name='TestCS';
        csSetting3.Change_Field__c='Work_Order_Status__c';
        csSetting3.Change_Value__c='431 - Approved AR';
        csSetting3.Country__c='BR';
        csSetting3.Language__c='Portuguese (Brazil)';
        csSetting3.Priority__c=1;
        csSetting3.Template__c='B2C_Approved_AR_BR';
        insert csSetting3;
        return csSetting3;
        }
        
         public static Attachment createattach(Boolean doInsert,Id cseid){  
         Attachment attach=new Attachment();     
        attach.Name='Unit Test Attachment';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.ParentId=cseid;
        insert attach;
        return attach;
        }
        
        public static B2C_SmsMergeFields__c createCSetting4(Boolean doInsert){ 
        B2C_SmsMergeFields__c merg1 = new B2C_SmsMergeFields__c();
        merg1.Name='Merg1 Asset';
        merg1.Field_Name__c ='AssetId';
        merg1.Object_Name__c='Asset';
        insert merg1;
        return merg1;
        }
        
        public static B2C_SmsMergeFields__c createCSetting5(Boolean doInsert){ 
        B2C_SmsMergeFields__c merg2 = new B2C_SmsMergeFields__c();
        merg2.Name='Merg1 Exchange_By_Model__r';
        merg2.Field_Name__c ='Exchange_By_Model__r';
        merg2.Object_Name__c='Exchange_By_Model__r';
        insert merg2;
        return merg2;
        }
        
        public static B2C_SmsMergeFields__c createCSetting6(Boolean doInsert){ 
        B2C_SmsMergeFields__c merg3 = new B2C_SmsMergeFields__c();
        merg3.Name='Merg1 Product__r';
        merg3.Field_Name__c ='Product__r';
        merg3.Object_Name__c='Product__r';
        insert merg3;
        return merg3;
        }
            
        //----- Snehal Raut:14/01/2020:Method for AccountTrigger Before Insert to populate FLE,FLH,FLP
        public static List<Account> testAccountInsert(integer numberOfAccount)
        {
           List<Account>accList = new List<Account>();
           for(integer i=0;i<numberOfAccount;i++)
           {
                Account acc=new Account();
                acc.FirstName ='PopulateKeys'+i;
                acc.LastName='Test Account'+i;
                acc.PersonEmail='test@test'+i+'.com';
                accList.add(acc);
           }
           insert accList;
           system.debug('accList' +accList);
           system.debug('accList[0]' +accList[0].FLE_Key__c);
           system.debug('accList[1] FLE' +accList[1].FLE_Key__c);
           system.debug('accList[1] FLP' +accList[1].FLP_Key__c);
           system.debug('accList[1] FLH' +accList[1].FLH_Key__c);
           return accList;
        }

}