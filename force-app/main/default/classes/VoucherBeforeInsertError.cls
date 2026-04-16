global class VoucherBeforeInsertError {
    public transient Blob csvFileBody{get;set;}
    public string csvAsString;
    public transient String csvFileName{get;set;}
    public String[] csvFileLines;
    public List<Voucher__c> VClist;  // For record insert 
    public integer vclist_Count{get;set;}
    public transient String selectedvalue{get;set;}     
    public transient String SearchResultTest {get;set;}
    public transient String getExistingCount {get;set;}
    public Boolean isTriggerExecuted {get;set;} 
    public Integer countryCodeCount=0; 
    public boolean batchStatusBool  {get; set;} // for Action method batch
    public String batchStatus {get;set;}
    Id batchId;
    public Boolean pollerBool {get;set;}
    public String countryCodeList {get;set;}
    
    //New implementation V2
    public transient String selectedCountryCode{get;set;} 
    public String selectedOperation {get;set;}
    public Integer checkOperation;// 0- Insert, 1- Update, 2- Delete
    public String voucherFinalStatus{get;set;} 
    public Set<String> voucherNames = new Set<String>(); 
    public List<Voucher__c> VCUpDelist;

    
    public VoucherBeforeInsertError(){      
        checkOperation = 0;
        isTriggerExecuted = false;
        batchStatusBool = false;
        pollerBool = false;
        csvFileLines = new String[]{};
        VClist = New List<Voucher__c>(); // Initialized List Done By Rohit
        vclist_Count = 0;
            }
    
    
    
    public void search()
    {        
        if( selectedCountryCode !='' ){        
            Integer vouchers=[select count() from Voucher__c where Status__c=:selectedvalue and Country_Code__c=:selectedCountryCode];             
            SearchResultTest = vouchers !=0 ? String.valueof(vouchers) : 'No Vouchers available for '+selectedCountryCode;   
            getExistingCount = vouchers >= 0 && (selectedvalue =='Not Shared')  ? String.valueof(9999 - vouchers) :'Cannot Insert for Shared & Selected';

        }
        else{            
            SearchResultTest = 'Please select country code';
            getExistingCount = 'Not Applicable';
        }
    }
    
    public List<SelectOption> getoppst(){
        list<selectoption> opt = new list<selectoption>();
        schema.DescribeFieldResult fd =  Voucher__c.Status__c.getDescribe();
        list<schema.PicklistEntry> pc = fd.getpicklistvalues();        
        for(schema.PicklistEntry f: pc){
            opt.add(new selectoption(f.getlabel(),f.getvalue()));
        }
        return opt;
    }
    
    //Exception handling with Null values;
    public void importCSVFile(){    
        try{
            VClist = New List<Voucher__c>(); 
            csvAsString = csvFileBody.toString();
            // csvAsString = blobToString(csvFileBody,'ISO-8859-1');
            //csvFileLines = csvAsString.split('\n');
            //Bug :2604562 SIT: Getting Regex too complicated error message while trying to upload more than 5k records on upload voucher:START
            while(csvAsString != '')
            {
                Integer indexstr = csvAsString.IndexOf('\n');
                if(indexstr > -1) {
                    csvFileLines.add(csvAsString.substring(0,indexstr));
                    if(csvAsString.length() > indexstr+1){
                        csvAsString = csvAsString.substring(indexstr+1, csvAsString.length());
                    }
                    else{
                        csvAsString = '';
                    }
                }
                else{
                    csvFileLines.add(csvAsString);
                    csvAsString = '';
                }
            }
             //Bug :2604562 SIT: Getting Regex too complicated error message while trying to upload more than 5k records on upload voucher:END
            for(Integer i=1;i<csvFileLines.size();i++){
                Voucher__c VCObj = new Voucher__c() ;
                string[] csvRecordData = csvFileLines[i].split(',');                           
                
                VCObj.Country_Code__c=csvRecordData[0];  
                VCObj.Email__c = Boolean.valueof(csvRecordData[1]) ;
                VCObj.Name = csvRecordData[3] ;
                VCobj.Status__c= csvRecordData[5];
                VCobj.Subtype_of_voucher__c= csvRecordData[6];
                VCobj.Type_of_voucher__c= csvRecordData[7];
                voucherNames.add(csvRecordData[3]);
                
                String startDate=csvRecordData[4];
                if(String.isNotBlank(startDate))
                {                  
                    String Day=startDate.substring(0,2);
                    String Month=startDate.substring(3,5);
                    String Year=startDate.substring(6,10);
                    
                    // String dd=Year+'-'+Month+'-'+day;   
                    startDate=Year+'-'+Month+'-'+day;        
                    VCObj.Start_Date__c=Date.valueOf(startDate);                
                }
                
                String EndDate=csvRecordData[2];
                if(String.isNotBlank(EndDate))
                {
                    String EndDay=EndDate.substring(0,2);
                    String EndMonth=EndDate.substring(3,5);
                    String EndYear=EndDate.substring(6,10);
                    
                    //  String dd1=EndYear+'-'+EndMonth+'-'+EndDay;
                    EndDate=EndYear+'-'+EndMonth+'-'+EndDay;
                    VCObj.End_Date__c=Date.valueOf(EndDate);
                }
                if(String.isNotBlank(csvRecordData[0]))
                    VClist.add(VCObj);   
            }
            csvFileLines.clear();
        }     
        catch (Exception e)
        {
            ApexPages.Message errorMessage = new ApexPages.Message(ApexPages.severity.ERROR,'An error has occured while uploading file, Kindly upload file in CSV format.');
            ApexPages.addMessage(errorMessage);
        }  
    }
    
    
    public PageReference insertNewVouchers() {      
        Pagereference ref =new Pagereference('/apex/UploadVoucherPage');//Paste your vfpage name
        ref.setredirect(true);
        return ref;
    }
    
    public PageReference showVoucherPage() {        
        Pagereference ref =new Pagereference('/a31/o');//Paste your vfpage name     
        ref.setredirect(true);
        return ref;        
    }
    
    public List<Voucher__c> saveVouchersInBatch(){
        isTriggerExecuted=false;
        importCSVFile();      
        if(VClist.size()>0)
        {
            countryCodeList = VClist[0].Country_Code__c;  
            if( selectedOperation == 'Insert' ){
                
               // countryCodeList = VClist[0].Country_Code__c;
                String statusExisting=  VClist[0].Status__c;
                
                countryCodeCount = [Select Count() from Voucher__c where Country_Code__c =:countryCodeList and Status__c=:statusExisting];
                
                If ((VClist.size() + countryCodeCount)> 9999)
                {
                    try{
                        ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,'Error: You cannot insert more than 10k records for any specific country.');
                        ApexPages.addMessage(myMsg);
                        //VClist = null;
                        VClist.clear();
                        countryCodeList=null;
                    }
                    catch(exception e){
                    }
                }   
                else{
                    try{
                        batchStatusBool = true;
                        batchId = Database.executeBatch(new BatchApexExampleVoucher(VClist));
                        voucherFinalStatus = 'Insertion';
                        checkBatchStatus();                      
                    }
                    catch(exception e){
                    }
                }             
                
            }//
            
            //If selected Operation is update or delete
            else{
                VCUpDelist = new List<Voucher__c>();            
                batchStatusBool = true;                          
                               
                For(Voucher__c updatedVouchers : [SELECT Id,Name,Start_Date__c,End_Date__c,Subtype_of_voucher__c,Type_of_voucher__c,Country_Code__c FROM Voucher__c WHERE Name =: voucherNames and Country_Code__c=:countryCodeList])
                {                           
                    updatedVouchers.Start_Date__c = VClist[0].Start_Date__c;
                    updatedVouchers.End_Date__c = VClist[0].End_Date__c;
                    updatedVouchers.Subtype_of_voucher__c = VClist[0].Subtype_of_voucher__c;
                    updatedVouchers.Type_of_voucher__c = VClist[0].Type_of_voucher__c;
                    VCUpDelist.add(updatedVouchers);
                }
                checkOperation = selectedOperation == 'Update' ? 1 : 2; 
                voucherFinalStatus = checkOperation == 1 ? 'Updation' : 'Deletion'; 
                batchId = Database.executeBatch(new BatchApexExampleVoucher(VCUpDelist,checkOperation));
                VCUpDelist.clear();
                checkBatchStatus(); 
      }
            
        }
        else
        {
            ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,'Error: Cannot Insert , CSV file contain 0 records.');
            ApexPages.addMessage(myMsg);
        }
        
        vclist_Count = VClist.size();
		VClist.clear();
        return null;
    }
    
    public void checkBatchStatus() {
        AsyncApexJob job = [SELECT Id, Status FROM AsyncApexJob WHERE Id =: batchId];
        batchStatus = job.Status;
        if(batchStatus == 'Completed') {            
            pollerBool = false;
            isTriggerExecuted = true;
        } else {
            pollerBool = true;
        }
    }
}