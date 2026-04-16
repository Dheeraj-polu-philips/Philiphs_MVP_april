@isTest(seeAllData=false)
public class B2C_GenerateVoucherCodeTest {
    
     
    public static testMethod void testPageLoad(){
        
        //Sample Voucher data for testing     
        List<Voucher__c> vlist = new List<Voucher__c>();
        Voucher__c vdata = new Voucher__c();
        vdata.Country_Code__c = 'NL';
        vdata.End_Date__c = System.today()+2;
        vdata.Start_Date__c = System.today()-4;
        vdata.Status__c = 'Not Shared';
        vdata.Type_of_voucher__c = 'typeofvoucher';
        vdata.Subtype_of_voucher__c = 'stov';
        vdata.Name = 'testvoucher';
        insert vdata;
        vlist.add(vdata);
        
        Voucher__c vdata1 = new Voucher__c();
        vdata1.Country_Code__c = 'NL';
        vdata1.End_Date__c = System.today()+1;
        vdata1.Start_Date__c = System.today()-3;
        vdata1.Status__c = 'Not Shared';
        vdata1.Type_of_voucher__c = 'typeofvoucher1';
        vdata1.Subtype_of_voucher__c = 'stov1';
        vdata1.Name = 'testvoucher';
        insert vdata1;
        vlist.add(vdata1);
        
        Voucher__c vdata2 = new Voucher__c();
        vdata2.Country_Code__c = 'NL';
        vdata2.End_Date__c = System.today()+1;
        vdata2.Start_Date__c = System.today()-30;
        vdata2.Status__c = 'Not Shared';
        vdata2.Type_of_voucher__c = 'typeofvoucher2';
        vdata2.Subtype_of_voucher__c = 'stov2';
        vdata2.Name = 'testvoucher';
        insert vdata2;
        vlist.add(vdata2);
        
        //Sample case data 
        List<Case> caseToInsertList = new List<Case>();
        Product2 p1 = new Product2(Name='58PFL9956H/12',ProductCode='58PFL9956H/12', Product_Country__c = 'NL');
        Insert p1;
        //Creating the account for testing
        account a1 = new account(name = 'test' ); 
        a1.Email_Address__c = 'test@email.com';
        Insert a1;
        //Creating the Contact 
        contact con = new contact(lastname ='testing', firstname = 'testcontact',email='testingit@gmail.com', accountid = a1.Id);
        Insert con;
        
        //Creating a case with the required fields
        case cs = new Case(Account = a1, Contact = con, Status = 'Open', Origin = 'Web', Product__c = p1.id,  Subject = 'testing for apex class', 
                           Description = 'this needs to be a long description');
        Insert cs;
        caseToInsertList.add(cs);
        
        PageReference pageRef = Page.B2C_VoucherPage;
        Test.setCurrentPage(pageRef);
        Test.startTest();
        B2C_GenerateVoucherCode controller = new B2C_GenerateVoucherCode(new ApexPages.StandardController(new Voucher__c(case__c = cs.Id))); 
        controller.lstType = vlist;
        //System.assert(controller.caseCountry!=null,'Page Load Failed Check Test data or for an error in the controller of the Page');
        controller.CountryVouchers();
        controller.selectedVoucher = vlist[0].Type_of_voucher__c;
        controller.TypeVouchers();
        controller.selectedSubType = vlist[0].Subtype_of_voucher__c;
        controller.enableSelect();
        controller.GenerateVoucher();
        controller.lstSearched = vlist;
        controller.lstSearched[0].Status__c = 'Selected';
        controller.selectedVoucher = 'TestLongTextArea';
        controller.countryAccount.ShippingCountryCode = 'IN';
        controller.selectedSubType = 'TestSubTypeText';
        update controller.lstSearched;
        update vlist;
        controller.cancel();
        controller.disableEmail = true;
        controller.val2= true;
        controller.disablebtn = true;
        controller.SubmitVoucher();
       
        Test.stopTest(); 
    }
    
}