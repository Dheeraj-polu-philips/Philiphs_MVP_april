/** 
   Author: Karan 
   Description: SP1644:US221319 This controller is extensions of B2C_VoucherCode visualforce page through which we are generating distinct vouchercode 
   Created Date:       4.11.2016
   Last Modified Date: 1.12.2016
	
	Modified by: Vedha S ; Date: Sep-09-2023;
    US2779985 PIL : Technical Debt -B2C_GenerateVoucherCode : List has no rows ; 
	
**/
public with sharing class B2C_GenerateVoucherCode{
    Public Account countryAccount{get;set;}
    Public List<Voucher__c> lstCountry{get;set;} 
    Public List<Voucher__c> lstType{get;set;}
    Public List<Voucher__c> lstSubType{get;set;}
    Public List<Voucher__c> lstSearched{get;set;}
    Public boolean disablebtn{get;set;}
    Public boolean val{get;set;}
    Public boolean val1{get;set;}
    Public boolean val2{get;set;}
    Public boolean Emailflag{get;set;}
    public boolean disableEmail{get;set;}
    public string AccountEmail{ get;set; }
    public string Basket { get;set; }
    public string Comments { get;set; }
    public string caseId { get;set; } 
    public Case caseRecord{ get;set; }
    public Voucher__c voucherRecord{get;set;}
    public string selectedVoucher { get;set; }
    public string selectedSubType { get;set; }
    
    public B2C_GenerateVoucherCode(ApexPages.StandardController controller) {
        countryAccount = new Account();
        Emailflag = false;
        disablebtn = true;
        voucherRecord =  (Voucher__c)controller.getrecord(); 
        //2779985 PIL : Technical Debt -B2C_GenerateVoucherCode : List has no rows
        if( voucherRecord.Case__c != Null){ 
            caseId = voucherRecord.Case__c;
            caseRecord = [select Id, Country__c,AccountId,Account.PersonEmail from case where Id =: voucherRecord.Case__c LIMIT 1];
            AccountEmail = caseRecord.Account.PersonEmail;
        }
        if(caseRecord != null && caseRecord.Country__c == null ){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.info,'Select country !!!'));  
        }
        else if(caseRecord != null){ 
            countryAccount.ShippingCountryCode = caseRecord.Country__c;
        }
        if(AccountEmail==null || AccountEmail==''){
            disableEmail = true;
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'There is no valid email address present for the consumer to be able to send an automated email'));
        }
        //-----------------------------------------------------------------------
        
        Try{
        lstSubType = lstType = lstCountry = new List<voucher__c>();
        }catch(QueryException ex) {
        system.debug('Query Failed ' + ex);
      }
    } 
    
  
    public List<SelectOption> getVoucheritems() {  
        List<SelectOption> options = new List<SelectOption>();
        Set<String> testSet = new Set<String>();
        for(Voucher__c voucher : lstType){             
            testSet.add(voucher.Type_of_voucher__c );
          }
         if(lstType.size() > 0 ){
         options.add(new SelectOption('-Select Type-','-Select Type-' ));
         for(String voucherType : testSet ){             
             options.add(new SelectOption(voucherType  ,voucherType   ));
         }
        }
        return options;
    }
    
    public List<SelectOption> getSubTypes() {
        List<SelectOption> options = new List<SelectOption>();
        Set<String> testSet = new Set<String>();
        
         for(Voucher__c voucher : lstSubType){             
            testSet.add(voucher.Subtype_of_voucher__c);
          }
         options.add(new SelectOption('-Select SubType-','-Select SubType-' ));
         for(String voucher : testSet){             
             options.add(new SelectOption(voucher ,voucher));
         }       
       return options;
    }
    
    public void CountryVouchers() {
        Try{
            if(countryAccount.ShippingCountryCode!=''  &&  (countryAccount.ShippingCountryCode!= null)){
            lstType = [SELECT id ,Start_Date__c, End_Date__c, Country_Code__c,Status__c, Subtype_of_voucher__c ,Type_of_voucher__c FROM Voucher__c where Country_Code__c =: countryAccount.ShippingCountryCode AND Status__c = 'Not Shared' AND Start_Date__c <= :System.today() AND End_Date__c >= :System.today() LIMIT 49990 ] ;
            }
        } catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
         }
        val = true;
        val1 = false;
        disablebtn = true;
        selectedVoucher = '-Select Type-';
        selectedSubType = '-Select SubType-';
        ////2779985 PIL : Technical Debt -B2C_GenerateVoucherCode : List has no rows
        if(lstType.size()>0){
        	getVoucheritems();
        }
    }
    
    public void TypeVouchers() {
        Try{
            if(countryAccount.ShippingCountryCode!='' &&  (countryAccount.ShippingCountryCode!= null) && (selectedVoucher!='') &&  (selectedVoucher!= null)){
            lstSubType = [SELECT id, Start_Date__c, End_Date__c, Case__r.Country__c ,Country_Code__c,Status__c, Subtype_of_voucher__c ,Type_of_voucher__c FROM Voucher__c where Type_of_voucher__c =: selectedVoucher AND Country_Code__c  =: countryAccount.ShippingCountryCode  AND Status__c = 'Not Shared' AND Start_Date__c <= :System.today() AND End_Date__c >= :System.today() LIMIT 49990 ] ;
            }
        } catch(QueryException ex) {
          system.debug('Query Failed ' + ex);
          }
        val1 = true;
        disablebtn = true;
        ////2779985 PIL : Technical Debt -B2C_GenerateVoucherCode : List has no rows
        if(lstSubType.size()> 0 ){ 
            getSubTypes();
        }
    }
    
    public void enableSelect() {
        disablebtn = false;
    }
    
    // Select Button functionality
    public PageReference GenerateVoucher(){
        if(selectedSubType==null || selectedSubType=='-Select SubType-' ){
        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.error,'No Subtype Selected !!!'));  
        }
         if(countryAccount.ShippingCountryCode!='' &&  (countryAccount.ShippingCountryCode!= null) && (selectedVoucher!='') &&  (selectedVoucher!= null) && (selectedSubType!='') &&  (selectedSubType!= null)){
         lstSearched = [Select id, Comments__c, Basket_ID__c , End_Date__c, Email__c, Name, OwnerId, Shared_By__c, Country_Code__c, Status__c, Subtype_of_voucher__c, Type_of_voucher__c FROM Voucher__c where Type_of_voucher__c =: selectedVoucher AND Country_Code__c  =: countryAccount.ShippingCountryCode  AND Subtype_of_voucher__c =: selectedSubType AND Status__c = 'Not Shared' AND Start_Date__c <= :System.today() AND End_Date__c >= :System.today()  LIMIT 1  ];
           if(lstSearched.size()>0){
            lstSearched[0].Status__c = 'Selected';
             try{
             update lstSearched;
            } catch(DmlException updatedFailedException) {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Update Failed  "'+updatedFailedException.getDmlMessage(0)));
               }        
            val2 = true;
            disablebtn = true;
            selectedVoucher = '-Select Type-';
            selectedSubType = '-Select SubType-';
            }
          }
          return null;
    }
    
    // Submit Button functionality
    public PageReference SubmitVoucher(){
        if(lstSearched.size() > 0 ){
            lstSearched[0].Basket_ID__c = Basket;
            lstSearched[0].Comments__c = Comments;
            lstSearched[0].Status__c = 'Shared';
            lstSearched[0].Case__c = caseId;
            lstSearched[0].Shared_By__c = UserInfo.getUserId();
            lstSearched[0].Email__c = Emailflag;
            lstSearched[0].Consumer_Email_Address__c = AccountEmail;
            try{
              update lstSearched;
            } catch(DmlException updatedFailedException) {
                       ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Update Failed  "'+updatedFailedException.getDmlMessage(0)));
               }    
        }
        PageReference pageRef = new PageReference(label.B2C_SFDC_Server_URL + caseId ); 
        pageRef.setRedirect(true);
        return pageRef ;
    }
   
    public PageReference cancel(){
        //2779985 PIL : Technical Debt -B2C_GenerateVoucherCode : List has no rows
        if(val2 == true && lstSearched.Size() > 0){
            lstSearched[0].Status__c = 'Not Shared';
            try{
              update lstSearched;
            } catch(DmlException updatedFailedException) {
                       ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Update Failed  "'+updatedFailedException.getDmlMessage(0)));
               }    
        }        
        PageReference pageRef = new PageReference(label.B2C_SFDC_Server_URL + caseId ); 
        pageRef.setRedirect(true);
        return pageRef ;
    }

  }