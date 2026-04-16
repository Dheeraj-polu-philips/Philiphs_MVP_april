@isTest
public class VoucherBeforeInsertErrorTest {
    //  static String str = 'Name,AccountNumber,Type,Accountsource,Industry\n Esha Patharabe,10001,Prospect,Test,Banking\n Trupti Nimje,10002,Prospect,Test,Banking';       
    static String str ='Country_Code__c,Email__c,End_Date__c,Name,Start_Date__c,Status__c,Subtype_of_voucher__c,Type_of_voucher__c\nRO,FALSE,31-12-2020,KTQ-RKW6-AMP5-P6HR,29-05-2020,Not Shared,Reducere 50% Capete periuta,%\nRO,FALSE,31-12-2020,KTQ-RKW6-AR6R-D3DA,29-05-2020,Not Shared,Reducere 50% Capete periuta,%\nRO,FALSE,31-12-2020,KTQ-RKW6-APL6-RKD5,29-05-2020,Not Shared,Reducere 50% Capete periuta,%\nRO,FALSE,31-12-2020,KTQ-RKW6-APL6-RKD5,29-05-2020,Not Shared,Reducere 50% Capete periuta,%\nRO,FALSE,31-12-2020,KTQ-RKW6-APL6-RKD5,29-05-2020,Not Shared,Reducere 50% Capete periuta,%\nRO,FALSE,31-12-2020,KTQ-RKW6-APL6-RKD5,29-05-2020,Not Shared,Reducere 50% Capete periuta,%\nRO,FALSE,31-12-2020,KTQ-RKW6-APL6-RKD5,29-05-2020,Not Shared,Reducere 50% Capete periuta,%';   
    static String bulkstr = '';
    public static String[] csvFileLines;
    public static Blob csvFileBody;
    public static List<Voucher__c> VClist;    
    public static Integer searchResults;
    public static String searchText;
    
    // Covering VoucherBeforeInsertError class file with country code countt less than 10k
    static testmethod void testfileupload(){
        Test.startTest();       
        csvFileBody = Blob.valueOf(str);
        String csvAsString = csvFileBody.toString();
        csvFileLines = csvAsString.split('\n'); 
        
        VoucherBeforeInsertError importData = new VoucherBeforeInsertError();
        importData.csvFileBody = csvFileBody;
        //importData.importCSVFile();        
        importData.selectedvalue='Not Shared';
        //importData.countCSVFile();
        importData.countryCodeList='RO';        
        importData.getoppst();
        importData.countryCodeCount=50;       
        importData.search();
        importData.SearchResultTest='100';  
        importData.selectedOperation='Insert';
        importData.saveVouchersInBatch();
        importData.checkBatchStatus();        
        importData.pollerBool=false;
        importData.isTriggerExecuted=true;       
        
        importData.insertNewVouchers();
        importData.showVoucherPage(); 
        
        importData.selectedOperation='Update';
        importData.saveVouchersInBatch();
        
        importData.selectedOperation='Delete';
        importData.saveVouchersInBatch();      
        
        Test.stopTest();
    } 
    
    
    
    // Covering BatchApexExampleVoucher batch class
    static testMethod void coverBatchVoucherUpload()
    {
        VClist = new List<Voucher__c>();
        // Create test data according to your Batch job        
        for(Integer i=0 ;i <100;i++)
        {
            Voucher__c VCObj = new Voucher__c();
            VCObj.Name ='KTQ-RKW6-AMP5-P6H'+i;
            VCObj.Country_Code__c ='RO';                
            VCobj.Status__c ='Not Shared';
            VCobj.Subtype_of_voucher__c ='Reducere 50% Capete periuta';
            VCobj.Type_of_voucher__c ='%';
            VCobj.End_Date__c = Date.valueOf(System.now()) + 10;
            VCobj.Start_Date__c = Date.valueOf(System.now());
            VClist.add(VCobj);
        }
        Test.StartTest();
        insert VClist;        
        //Test.StartTest();        
        BatchApexExampleVoucher obj = new BatchApexExampleVoucher(); // Add you Class Name
        DataBase.executeBatch(obj);        
        Test.stopTest();
    } 
    
}