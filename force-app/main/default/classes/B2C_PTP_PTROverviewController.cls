/**
@Classname :       B2C_PTP_PTROverviewController
@Description :     This class is used to show the PTR per status and manage masss.
@Author:           Rahul Sharma and Sunil Dhankhar
@Last Modified:    25/11/2020
@Last Modified:    Nitesh mishra Modified for the PDLM User stories: 227809 PDLM - Questionnaire batches
@Last Modified:    Malathesh S Patil for adding the validation for product test revert User Status
@Last Modified:    Deepkumar Raithatha for New Discount Code Story
**/
/*
* Description : Multiple product set up for Manage registration Page
* User Story  : US334087
* Modified By : Rahul Sharma
*/
/*
* Description : Hybris Integration for Offerlink & Validation
* User Story  : US372805
* Modified By : Nitesh Mishra & Malathesh S Patil
*/
public with sharing class B2C_PTP_PTROverviewController{
    
    public String tabNumm{get;set;}
    Public List<EnlistmentWrapper> LstDraftEnlistments{get;set;}
    Public List<EnlistmentWrapper> LstBlacklistEnlistments{get;set;}
    Public List<EnlistmentWrapper> LstApprovedEnlistments{get;set;}
    Public List<EnlistmentWrapper> LstReviewEnlistments{get;set;}
    Public List<EnlistmentWrapper> LstClosedEnlistments{get;set;}  
    Public String testalias{get;set;}
    //Public String recordTypeID{get;set;}
    Public String recordTypeName{get;set;}
    Public Integer DraftCount{get;set;}
    Public Integer BacklistedCount{get;set;}
    Public Integer ApprovedCount{get;set;}
    Public Integer ClosedCount{get;set;}
    Public Integer ReviewCount{get;set;}
    Public String Product{get;set;}
    Public String reportURL{get;set;}//reportURL 
    Public String reportPara1{get;set;}//reportPara1 
    Public boolean lightningFlag{get;set;}//reportPara1 
    Public String Status{get;set;}
    Public String Status1{get;set;}
    Public String Status2{get;set;}
    Public String Status3{get;set;}
    Public String Status5{get;set;}
    Public String statusVoucher{get;set;}
    public String selectedStatus{get;set;}
    Public Boolean tntlinkenabler{get;set;}
    Public Boolean firstTime = true;
    Public Integer size{get;set;}
    Public Boolean isHybrisStockCallout {get;set;}
    // Public Integer noOfRecords{get; set;}
    Public Integer noOfRecordsDraft{get; set;}
    Public Integer noOfRecordsBlacklist{get; set;}
    Public Integer noOfRecordsApproved{get; set;}
    Public Integer noOfRecordsReview{get; set;}
    Public Integer noOfRecordsClosed{get; set;}
    Public String strLocale{get;set;}
    public map<string,string> multiHybrisCount;
    public List<PTP_Voucher__c> voucherLst;
    Public List<Product_Test_Registration__c> ptrtoApproveUpdate = new List<Product_Test_Registration__c>();
    public Boolean hasDraftPTR{get;set;}//rakshita
    
    
    
    //US280745: Parameters/properties for Search code Author @ Rahul Sharma
    Public string searchText{get
    {if (searchText==null) searchText = '';
     return searchText;}
                             set;}
    Public string searchText1{get
    {if (searchText1==null) searchText1 = '';
     return searchText1;}
                              set;}
    Public string searchText2{get
    {if (searchText2==null) searchText2 = '';
     return searchText2;}
                              set;}
    Public string searchText3{get
    {if (searchText3==null) searchText3 = '';
     return searchText3;}
                              set;}
    
    // End defining Parameters/properties for Search code Author @ Rahul Sharma  
    Public Boolean isClearEnabled{get;set;}
    Public Boolean isPDLMTest{get;set;}
    Public Integer vouSize{get;set;}
    Public Boolean isVoucherEnabled{get;set;}
    public Boolean isVoucherRejectEnabled{get;set;}
    Public string isReturnProduct{get;set;}
    Public Boolean isMultiProduct{get;set;}
    Public Integer multiProductCount{get;set;}
    public string callValidationStatus{get;set;}
    public string callValidationStock{get;set;}
    public string callValidationStockLimit{get;set;}
    public boolean statusUpdate{get;set;}
    public Integer selectedInvalidStatusCount{get;set;}
    public Integer selectedStatusCount{get;set;}
    Public Boolean isHybris{get;set;}
    Public String hybrisCount{get;set;}
    Public String hybrisCount2{get;set;}
    Public String hybrisCount3{get;set;}
    Public String hybrisCount4{get;set;}
    Public String hybrisCount5{get;set;}
    Public String hybrisProduct1{get;set;}
    Public String hybrisProduct2{get;set;}
    Public String hybrisProduct3{get;set;}
    Public String hybrisProduct4{get;set;}
    Public String hybrisProduct5{get;set;}
    Public Boolean showVoucherCount{get;set;}
    Public Integer rejectedVoucherCount{get;set;}
    Public Integer productPurchasedVoucherCount{get;set;}
    Public Integer uponCompletionVoucherCount{get;set;}
    
    public ApexPages.StandardSetController setCon{
        get {
            System.debug('StandardSetController');
            if(setCon == null) {
                String sortFullExp = sortExpression  + ' ' + sortDirection;
                size = integer.valueof(System.Label.B2C_PTP_RecordsPagination);
                testalias = apexpages.currentpage().getparameters().get('id');
                String draft = Label.B2C_PTP_RecordsPaginationStatusDraft;
                String DraftRejected = Label.B2C_PTP_RecordsPaginationStatusDraftRejected;
                list<String> DraftRejectedSet=DraftRejected.split(',');
                
                String qry = 'Select Id,Candidate_Name__c,Product_Test__r.Locale__c,Product_Test__r.Product__c,Locale__c,Product_Test__r.Hybris_Enabled__c,Product_Test__r.Hybris_Discount__c,Product_Test__r.Locale__r.Hybris_Enabled__c,Candidate_Gender__c,Candidate_Age__c,Status__c,OfferLink_Requested_Time__c,Response_Submitted__c,Country_Admin_Action__c,Hybris_Request_Count__c,BlackListed__c,Email__c,Language__c,Questionnaire_email_reminder_count__c,Product_Test__r.Product__r.Name,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
                    'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
                    'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
                    'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
                    'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
                    'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
                    'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
                    'Product_Test__r.Platform_Name_4__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
                    'Number_of_Reminders_Sent__c,B2C_PTP_Review_Reminder_Sent_Date__c,PTP_Voucher_Code__c,Product_Test__r.Product2__c,Product_Test__r.Product3__c,Product_Test__r.Product4__c,Product_Test__r.Product5__c,Product_Test__r.Product2__r.name,Product_Test__r.Product3__r.name,Product_Test__r.Product4__r.name,Product_Test__r.Product5__r.name,Status_Last_Changed__c  from Product_Test_Registration__c where Status__c IN:DraftRejectedSet AND Auto_Rejected__c = false AND Product_Test__c=:testalias AND  Blacklisted__c = false AND Person_Account__r.PersonEmail!=null Order by ' + sortFullExp + ' limit 10000';
                
                setCon = new ApexPages.StandardSetController(Database.getQueryLocator(qry));
                // sets the number of records in each page set
                setCon.setPageSize(size );
                noOfRecordsDraft = setCon.getResultSize(); 
                system.debug('noOfRecordsDraft ' +noOfRecordsDraft ); 
                system.debug('==noOfRecordsDraft='+noOfRecordsDraft);
            }
            return setCon;
        }
        set;
    }    
    public ApexPages.StandardSetController setConBlacklist{
        get {
            System.debug('===setConBlacklist===');
            if(setConBlacklist == null) {
                String sortFullExp = sortExpression  + ' ' + sortDirection;
                size = integer.valueof(System.Label.B2C_PTP_RecordsPagination);
                testalias = apexpages.currentpage().getparameters().get('id');
                String draft = Label.B2C_PTP_RecordsPaginationStatusDraft;
                String DraftRejected = Label.B2C_PTP_RecordsPaginationStatusDraftRejected;
                list<String> DraftRejectedSet=DraftRejected.split(',');
                
                String qry = 'Select Id,Candidate_Name__c,Person_Account__r.id,Product_Test__r.Locale__c,Auto_Rejected__c,Product_Test__r.Product__c,Personal_Info__c,Locale__c,In_Active_Tests__c,Did_they_register_for_previous_tests__c,Registration_Date__c,Product_Test__r.Hybris_Enabled__c,Product_Test__r.Hybris_Discount__c,Product_Test__r.Locale__r.Hybris_Enabled__c,Candidate_Gender__c,Candidate_Age__c,Status__c,OfferLink_Requested_Time__c,Response_Submitted__c, Country_Admin_Action__c,Hybris_Request_Count__c,BlackListed__c,Email__c,Language__c,Questionnaire_email_reminder_count__c,Product_Test__r.Product__r.Name,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,Person_Account__r.ShippingStreet,'+
                    'Number_of_Reminders_Sent__c,Product_Test__r.Product2__c,B2C_PTP_Review_Reminder_Sent_Date__c,Product_Test__r.Product3__c,Product_Test__r.Product4__c,Product_Test__r.Product5__c,Product_Test__r.Product2__r.name,Product_Test__r.Product3__r.name,Product_Test__r.Product4__r.name,PTP_Voucher_Code__c,Product_Test__r.Product5__r.name,Status_Last_Changed__c  from Product_Test_Registration__c where Status__c IN:DraftRejectedSet AND Blacklisted__c = true AND Product_Test__c=:testalias AND Person_Account__r.PersonEmail!=null Order by ' + sortFullExp + '';
                
                setConBlacklist = new ApexPages.StandardSetController(Database.getQueryLocator(qry));
                // sets the number of records in each page set
                setConBlacklist.setPageSize(size );
                noOfRecordsBlacklist = setConBlacklist.getResultSize(); 
                system.debug('noOfRecordsDraft ' +noOfRecordsBlacklist ); 
                system.debug('==noOfRecordsDraft='+noOfRecordsBlacklist);
            }
            return setConBlacklist;
        }
        set;
    }    
    public ApexPages.StandardSetController setCon1{
        get {
            if(setCon1 == null) {
                String sortFullExp = sortExpression  + ' ' + sortDirection;
                String approveString = Label.B2C_PTP_RecordsPaginationStatusApproved;
                
                list<String> approvedStatusSet=approveString.split(',');
                
                size = integer.valueof(System.Label.B2C_PTP_RecordsPagination);
                testalias = apexpages.currentpage().getparameters().get('id');
                system.debug('testalias>>>'+testalias);
                String qry1 = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,First_Offerlink_Sent_Date__c,Locale__c,Product_Test__r.Product__c,Product_Test__r.Hybris_Enabled__c,Product_Test__r.Locale__r.Hybris_Enabled__c,Email__c,Product_Test__r.Hybris_Discount__c,OfferLink_Requested_Time__c,Country_Admin_Action__c,Hybris_Request_Count__c,PTP_Hybris_Reason_Field__c,Offer_link_Assigned__c,Language__c,Status__c,PDLM_Questionnaire_Status__c,Questionnaire_email_reminder_count__c,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c,BlackListed__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
                    'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
                    'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
                    'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
                    'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
                    'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
                    'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
                    'Product_Test__r.Platform_Name_4__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
                    'Number_of_Reminders_Sent__c,B2C_PTP_Review_Reminder_Sent_Date__c,PTP_Voucher_Code__c,Product_Test__r.Product2__c,Product_Test__r.Product3__c,Product_Test__r.Product4__c,Product_Test__r.Product5__c,Product_Test__r.Product__r.name,Product_Test__r.Product2__r.name,Product_Test__r.Product3__r.name,Product_Test__r.Product4__r.name,Product_Test__r.Product5__r.name,Status_Last_Changed__c from Product_Test_Registration__c where Status__c IN:approvedStatusSet AND Product_Test__c=:testalias AND Person_Account__r.PersonEmail!=null Order by ' + sortFullExp + '';
                
                
                setCon1= new ApexPages.StandardSetController(Database.getQueryLocator(qry1));
                // sets the number of records in each page set
                system.debug(size+'set con result::'+setCon1);
                setCon1.setPageSize(size);
                noOfRecordsApproved = setCon1.getResultSize();
                system.debug(setCon+'no of records :::'+noOfRecordsApproved);
                
            }
            return setCon1;
        }
        set;
    }    
    
    public ApexPages.StandardSetController Reviewsetcon{
        get {
            if(Reviewsetcon == null) {
                String sortFullExp = sortExpression  + ' ' + sortDirection;
                size = integer.valueof(System.Label.B2C_PTP_RecordsPagination);
                testalias = apexpages.currentpage().getparameters().get('id');
                String revieww;
                system.debug('recordTypeName '+recordTypeName);
                if(isReturnProduct == '1'){
                    revieww = Label.B2C_PTP_RecordsPaginationStatusPDLM;
                    list<String> reviewwSet=revieww.split(',');
                    system.debug('reviewwSet 131'+reviewwSet);
                    String qry1 = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,Email__c,Locale__c,Product_Test__r.Hybris_Discount__c,Product_Test__r.Hybris_Enabled__c,Product_Test__r.Locale__r.Hybris_Enabled__c,PDLM_Questionnaire_Status__c,Questionnaire_email_reminder_count__c,Response_Submitted__c,OfferLink_Requested_Time__c,Country_Admin_Action__c,Hybris_Request_Count__c,Response_Submitted_2__c,Language__c,Response_Submitted_3__c,BlackListed__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
                        'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
                        'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
                        'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
                        'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
                        'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c, '+
                        'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
                        'Product_Test__r.Platform_Name_4__c,Status_Last_Changed__c,B2C_PTP_Review_Reminder_Sent_Date__c,PTP_Voucher_Code__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
                        'Number_of_Reminders_Sent__c from Product_Test_Registration__c where Status__c IN:reviewwSet AND Product_Test__c=:testalias AND Person_Account__r.PersonEmail!=null Order by ' + sortFullExp + '';
                    Reviewsetcon = new ApexPages.StandardSetController(Database.getQueryLocator(qry1));
                    // sets the number of records in each page set
                    Reviewsetcon.setPageSize(size);
                    noOfRecordsReview = Reviewsetcon.getResultSize(); 
                    system.debug('noOfRecordsReview  '+noOfRecordsReview );        
                    
                }
                else{
                    revieww = Label.B2C_PTP_RecordsPaginationStatusReview;
                    list<String> reviewwSet=revieww.split(',');
                    system.debug('reviewwSet 144'+reviewwSet);
                    String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,Email__c,Locale__c,Product_Test__r.Hybris_Enabled__c,Product_Test__r.Hybris_Discount__c,Product_Test__r.Locale__r.Hybris_Enabled__c,PDLM_Questionnaire_Status__c,Response_Submitted__c,OfferLink_Requested_Time__c,Country_Admin_Action__c,Hybris_Request_Count__c,Response_Submitted_2__c,Response_Submitted_3__c,BlackListed__c,Language__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
                        'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
                        'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
                        'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
                        'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
                        'Tracking_Number__c,Questionnaire_email_reminder_count__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
                        'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
                        'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,PTP_Voucher_Code__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
                        'Number_of_Reminders_Sent__c from Product_Test_Registration__c where Status__c IN:reviewwSet AND Product_Test__c=:testalias AND Person_Account__r.PersonEmail!=null Order by ' + sortFullExp + '';
                    
                    Reviewsetcon = new ApexPages.StandardSetController(Database.getQueryLocator(qry));
                    // sets the number of records in each page set
                    Reviewsetcon.setPageSize(size);
                    noOfRecordsReview = Reviewsetcon.getResultSize(); 
                    system.debug('noOfRecordsReview  '+noOfRecordsReview );
                }
                
            }
            return Reviewsetcon;
        }
        set;
    }    
    
    public ApexPages.StandardSetController Closedsetcon{
        get {
            
            if(Closedsetcon == null) {
                String sortFullExp = sortExpression  + ' ' + sortDirection;
                String closeString = Label.B2C_PTP_RecordsPaginationStatusClosed;
                list<String> closedStatusSet=closeString.split(',');
                system.debug('closedStatusSet'+closedStatusSet);
                size = integer.valueof(System.Label.B2C_PTP_RecordsPagination);
                testalias = apexpages.currentpage().getparameters().get('id');
                
                String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,Email__c,Locale__c,Product_Test__r.Hybris_Enabled__c,Product_Test__r.Hybris_Discount__c,Product_Test__r.Locale__r.Hybris_Enabled__c,PDLM_Questionnaire_Status__c,Questionnaire_email_reminder_count__c,Response_Submitted__c,OfferLink_Requested_Time__c,Country_Admin_Action__c,Hybris_Request_Count__c,Response_Submitted_2__c,Language__c,Response_Submitted_3__c,BlackListed__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
                    'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
                    'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
                    'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
                    'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
                    'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
                    'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
                    'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,PTP_Voucher_Code__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
                    'Number_of_Reminders_Sent__c from Product_Test_Registration__c where Status__c IN:closedStatusSet AND Product_Test__c=:testalias Order by ' + sortFullExp + '';
                
                Closedsetcon = new ApexPages.StandardSetController(Database.getQueryLocator(qry));
                // sets the number of records in each page set
                Closedsetcon.setPageSize(size);
                noOfRecordsClosed = Closedsetcon.getResultSize();    
            }
            return Closedsetcon;
        }
        set;
    }        
    
    public B2C_PTP_PTROverviewController(ApexPages.StandardController Controller) {
        system.debug('getUiTheme'+UserInfo.getUiTheme());
        system.debug('getUiThemeDisplayed'+UserInfo.getUiThemeDisplayed());
        // Get the base URL.
        String sfdcBaseURL = URL.getSalesforceBaseUrl().toExternalForm();
        System.debug('Base URL: ' + sfdcBaseURL );       
        
        // Get the URL for the current request.
        String currentRequestURL = URL.getCurrentRequestUrl().toExternalForm();
        List<String> strPTSplit = new List<String>();
        System.debug('Current request URL: ' + currentRequestURL); 
        hybrisCount = '0';
        sortDirection='ASC';
        isVoucherEnabled = false;
        isVoucherRejectEnabled = false;
        isClearEnabled = false;
        isMultiProduct= false;
        multiProductCount = 0;
        
        statusVoucher = '';
        sortExpression = 'Registration_Date__c';
        multiHybrisCount = new map<string,string>();
        LstDraftEnlistments= new List<EnlistmentWrapper>();
        LstBlacklistEnlistments= new List<EnlistmentWrapper>();
        LstApprovedEnlistments = new List<EnlistmentWrapper>();
        LstReviewEnlistments = new List<EnlistmentWrapper>();
        LstClosedEnlistments = new List<EnlistmentWrapper>();
        testalias = apexpages.currentpage().getparameters().get('id');
        //  recordTypeID = apexpages.currentpage().getparameters().get('RecordTypeId');
        recordTypeName = apexpages.currentpage().getparameters().get('RecordTypeName');
        isReturnProduct = apexpages.currentpage().getparameters().get('ReturnProduct');
        system.debug('recordTypeName:'+recordTypeName);
        
        DraftCount=0;
        ApprovedCount=0;
        ReviewCount=0;
        ClosedCount=0;
        BacklistedCount = 0;
        strLocale = '';
        if(recordTypeName == 'Unknown Products'){
            isPDLMTest = true;
        }
        lightningFlag = [select id,UserPreferencesLightningExperiencePreferred from user  where id = :userinfo.getUserId()].UserPreferencesLightningExperiencePreferred;
        if(lightningFlag){
            
            reportURL =  Label.B2C_PTP_LightningReportURL;
            reportPara1 =Label.B2C_PTP_LightningReportPara1;
        }
        else{
            reportURL ='/' ;
            reportPara1 = '?pv0=';
        }
        Product_Test__c pdtst = [Select Id,Send_discount_code__c,PDLM_Return_Product__c,Locale__r.Loacle_ID__c,Do_you_want_to_send_vouchers__c,Send_Vouchers_to_Rejected_Users__c ,Unknwon_PDLM_Product_CTN__c,Unknwon_PDLM_Product_CTN_1__c,Unknwon_PDLM_Product_CTN_2__c,Unknwon_PDLM_Product_CTN_3__c,Unknwon_PDLM_Product_CTN_4__c,Product__r.Name,Product2__r.Name,Product3__r.Name,Product4__r.Name,Product5__r.Name From Product_Test__c where id =: testalias limit 1];
        if(pdtst.Locale__r.Loacle_ID__c != null)
        {
            strLocale = pdtst.Locale__r.Loacle_ID__c;
        }
        if(pdtst.Send_discount_code__c != null){
            strPTSplit = (pdtst.Send_discount_code__c).split(';');
        }
        If(pdtst.Send_discount_code__c != null && strPTSplit.contains('Upon Completion'))
        {
            isVoucherEnabled = true;
        }
        
        //Added below lines to check number of product in test US334087 @Rahul Sharma
        if(pdtst != null)
        {
            system.debug('multiProductCount '+multiProductCount );
            if(recordTypeName == 'Unknown Products')
            {
                if(pdtst.Unknwon_PDLM_Product_CTN__c != null)
                    multiProductCount += 1;
                if(pdtst.Unknwon_PDLM_Product_CTN_1__c != null)
                    multiProductCount += 1;
                if(pdtst.Unknwon_PDLM_Product_CTN_2__c != null)
                    multiProductCount += 1;
                if(pdtst.Unknwon_PDLM_Product_CTN_3__c != null)
                    multiProductCount += 1;
                if(pdtst.Unknwon_PDLM_Product_CTN_4__c != null)
                    multiProductCount += 1;
            }
            else
            {
                if(pdtst.Product__r.Name != null)
                    multiProductCount += 1;
                if(pdtst.Product2__r.Name != null)
                    multiProductCount += 1;
                if(pdtst.Product3__r.Name != null)
                    multiProductCount += 1;
                if(pdtst.Product4__r.Name != null)
                    multiProductCount += 1;
                if(pdtst.Product5__r.Name!= null)
                    multiProductCount += 1;
            }
        }
        system.debug('multiProductCount '+multiProductCount );
        if(multiProductCount > 1)
            isMultiProduct = true;  
        //Changes End here US334087 @Rahul Sharma
        
        selectedStatus='Draft';
        List<Product_Test_Registration__c> totalRecords =new List<Product_Test_Registration__c>(); 
        //draft list
        totalRecords.addAll((List<Product_Test_Registration__c>)setCon.getRecords());
        DraftCount = setCon.getResultSize();
        system.debug('set con result::'+DraftCount);
        if(recordTypeName != 'Unknown Products')
        {
            
            if(totalRecords.size() > 0 && totalRecords[0].Product_Test__r.Locale__r.Hybris_Enabled__c && totalRecords[0].Product_Test__r.Hybris_Enabled__c){
                isHybris = totalRecords[0].Product_Test__r.Locale__r.Hybris_Enabled__c;
                B2C_PTP_OfferLinkRegistration bb = new B2C_PTP_OfferLinkRegistration();                   
                if(isMultiProduct == true){
                    hybrisProduct1 = totalRecords[0].Product_Test__r.Product__r.name;                       
                    hybrisProduct2 = totalRecords[0].Product_Test__r.Product2__r.name;                        
                    hybrisProduct3 = totalRecords[0].Product_Test__r.Product3__r.name;
                    hybrisProduct4 = totalRecords[0].Product_Test__r.Product4__r.name;
                    hybrisProduct5 = totalRecords[0].Product_Test__r.Product5__r.name;
                    
                    if(hybrisProduct1 != null){                             
                        hybrisCount =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product__c,totalRecords[0].Product_Test__r.Locale__c);
                        multiHybrisCount.put(hybrisProduct1, hybrisCount);
                    }if(hybrisProduct2 != null){                            
                        hybrisCount2 =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product2__c,totalRecords[0].Product_Test__r.Locale__c);            multiHybrisCount.put(hybrisProduct2 , hybrisCount2)  ;                 
                    }if(hybrisProduct3 != null){
                        hybrisCount3 =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product3__c,totalRecords[0].Product_Test__r.Locale__c);                multiHybrisCount.put(hybrisProduct3, hybrisCount3)  ;            
                    }if(hybrisProduct4 != null){
                        hybrisCount4 =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product4__c,totalRecords[0].Product_Test__r.Locale__c);                    multiHybrisCount.put(hybrisProduct4, hybrisCount4) ;          
                    }if(hybrisProduct5 != null){
                        hybrisCount5 =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product5__c,totalRecords[0].Product_Test__r.Locale__c);                        multiHybrisCount.put(hybrisProduct5 , hybrisCount5)   ;   
                        isHybrisStockCallout = true; 
                    } 
                }else{ 
                    hybrisCount =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product__c,totalRecords[0].Product_Test__r.Locale__c); 
                    isHybrisStockCallout = true; 
                }
            }
        }
        if(DraftCount > 0){
            for(Product_Test_Registration__c ptralias : totalRecords)
                LstDraftEnlistments.add(new EnlistmentWrapper(False,ptralias));
            system.debug('set con result::'+LstDraftEnlistments);}
        //draft list complete 
        // BlackListed start
        totalRecords =new List<Product_Test_Registration__c>(); 
        //BlackListed list
        totalRecords.addAll((List<Product_Test_Registration__c>)setConBlacklist.getRecords());
        BacklistedCount = setConBlacklist.getResultSize();
        system.debug('set con result::'+BacklistedCount);
        
        if(BacklistedCount > 0){
            for(Product_Test_Registration__c ptralias : totalRecords)
                LstBlacklistEnlistments.add(new EnlistmentWrapper(False,ptralias));
            system.debug('set con result::'+LstBlacklistEnlistments);}
        
        //BlackListed complete 
        //approved list start
        totalRecords = new List<Product_Test_Registration__c>(); 
        totalRecords.addAll((List<Product_Test_Registration__c>)setCon1.getRecords());
        ApprovedCount=setCon1.getResultSize();
        if(recordTypeName != 'Unknown Products')
        {
            if(totalRecords.size() > 0 && totalRecords[0].Product_Test__r.Locale__r.Hybris_Enabled__c && totalRecords[0].Product_Test__r.Hybris_Enabled__c && isHybrisStockCallout !=  true){
                isHybris = totalRecords[0].Product_Test__r.Locale__r.Hybris_Enabled__c;
                B2C_PTP_OfferLinkRegistration bb = new B2C_PTP_OfferLinkRegistration();                   
                if(isMultiProduct == true){
                    hybrisProduct1 = totalRecords[0].Product_Test__r.Product__r.name;                       
                    hybrisProduct2 = totalRecords[0].Product_Test__r.Product2__r.name;                        
                    hybrisProduct3 = totalRecords[0].Product_Test__r.Product3__r.name;
                    hybrisProduct4 = totalRecords[0].Product_Test__r.Product4__r.name;
                    hybrisProduct5 = totalRecords[0].Product_Test__r.Product5__r.name;
                    
                    if(hybrisProduct1 != null){                             
                        hybrisCount =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product__c,totalRecords[0].Product_Test__r.Locale__c);
                        multiHybrisCount.put(hybrisProduct1, hybrisCount);
                    }if(hybrisProduct2 != null){                            
                        hybrisCount2 =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product2__c,totalRecords[0].Product_Test__r.Locale__c);            
                        multiHybrisCount.put(hybrisProduct2 , hybrisCount2)  ;                 
                    }if(hybrisProduct3 != null){
                        hybrisCount3 =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product3__c,totalRecords[0].Product_Test__r.Locale__c);                multiHybrisCount.put(hybrisProduct3, hybrisCount3)  ;            
                    }if(hybrisProduct4 != null){
                        hybrisCount4 =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product4__c,totalRecords[0].Product_Test__r.Locale__c);                    multiHybrisCount.put(hybrisProduct4, hybrisCount4) ;          
                    }if(hybrisProduct5 != null){
                        hybrisCount5 =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product5__c,totalRecords[0].Product_Test__r.Locale__c);                        multiHybrisCount.put(hybrisProduct5 , hybrisCount5)   ;   
                    } 
                }else{ 
                    hybrisCount =bb.hybrisProductCount(totalRecords[0].Product_Test__r.Product__c,totalRecords[0].Product_Test__r.Locale__c); 
                }
            }
        }
        if(ApprovedCount > 0){
            for(Product_Test_Registration__c ptralias : totalRecords)
                LstApprovedEnlistments.add(new EnlistmentWrapper(False,ptralias));}
        //approved list complete
        
        //Review list start
        totalRecords = new List<Product_Test_Registration__c>(); 
        totalRecords.addAll((List<Product_Test_Registration__c>)Reviewsetcon.getRecords());
        ReviewCount=Reviewsetcon.getResultSize();
        if(ReviewCount > 0){
            for(Product_Test_Registration__c ptralias : totalRecords)
                LstReviewEnlistments.add(new EnlistmentWrapper(False,ptralias));
            System.debug('LstReviewEnlistments=='+LstReviewEnlistments);
        }
        //Review list complete
        
        //Closed list start
        totalRecords = new List<Product_Test_Registration__c>(); 
        totalRecords.addAll((List<Product_Test_Registration__c>)Closedsetcon.getRecords());
        system.debug('totalrecords' +totalRecords);
        ClosedCount=Closedsetcon.getResultSize();
        if(ClosedCount > 0){
            for(Product_Test_Registration__c ptralias : totalRecords)
                LstClosedEnlistments.add(new EnlistmentWrapper(False,ptralias));}
        //Closed list complete
        
        //Added US : 1299110
        showVoucherCount = false;
        productPurchasedVoucherCount = 0;
        rejectedVoucherCount = 0;
        uponCompletionVoucherCount = 0;
        if(pdtst.Send_discount_code__c != null){
            showVoucherCount = true;
            voucherLst = [Select PTP_Voucher_Code__c,Voucher_For__c,Voucher_Used_In_PTR__c from PTP_Voucher__c where Voucher_Used_In_PTR__c =: false AND Product_Test__c =: testalias]; 
            if(!voucherLst.isEmpty()){
                for(PTP_Voucher__c voucherObj : voucherLst){
                    if(voucherObj.Voucher_For__c == 'Rejected')
                        rejectedVoucherCount = rejectedVoucherCount+1;
                    else if (voucherObj.Voucher_For__c == 'Product Purchase')
                        productPurchasedVoucherCount = productPurchasedVoucherCount+1;
                    else if (voucherObj.Voucher_For__c == 'Upon completion')
                        uponCompletionVoucherCount = uponCompletionVoucherCount+1;    
                }
            }
        }
        //End US : 1299110
    }
    /*
* Description : Multiple product set up for Manage registration Page
* User Story  : US334087
* Modified By : Rahul Sharma
*/
    //Added below property to get all products of test US334087 @Rahul Sharma
    public List<SelectOption> getProducts() {
        List<SelectOption> options = new List<SelectOption>();
        List<Product_Test__c> prdtTst = [Select Id,Unknwon_PDLM_Product_CTN__c,Unknwon_PDLM_Product_CTN_1__c,Unknwon_PDLM_Product_CTN_2__c,Unknwon_PDLM_Product_CTN_3__c,Unknwon_PDLM_Product_CTN_4__c,Product__r.Name,Product2__r.Name,Product3__r.Name,Product4__r.Name,Product5__r.Name From Product_Test__c where id =: testalias limit 1];
        system.debug('prdtTst '+prdtTst );
        if(prdtTst.size() > 0)
        {
            options.add(new SelectOption('--None--','--None--'));
            if(recordTypeName == 'Unknown Products')
            {
                if(prdtTst[0].Unknwon_PDLM_Product_CTN__c != null)
                    options.add(new SelectOption(prdtTst[0].Unknwon_PDLM_Product_CTN__c,prdtTst[0].Unknwon_PDLM_Product_CTN__c));
                if(prdtTst[0].Unknwon_PDLM_Product_CTN_1__c != null)
                    options.add(new SelectOption(prdtTst[0].Unknwon_PDLM_Product_CTN_1__c,prdtTst[0].Unknwon_PDLM_Product_CTN_1__c));
                if(prdtTst[0].Unknwon_PDLM_Product_CTN_2__c != null)
                    options.add(new SelectOption(prdtTst[0].Unknwon_PDLM_Product_CTN_2__c,prdtTst[0].Unknwon_PDLM_Product_CTN_2__c));
                if(prdtTst[0].Unknwon_PDLM_Product_CTN_3__c != null)
                    options.add(new SelectOption(prdtTst[0].Unknwon_PDLM_Product_CTN_3__c,prdtTst[0].Unknwon_PDLM_Product_CTN_3__c));
                if(prdtTst[0].Unknwon_PDLM_Product_CTN_4__c != null)
                    options.add(new SelectOption(prdtTst[0].Unknwon_PDLM_Product_CTN_4__c,prdtTst[0].Unknwon_PDLM_Product_CTN_4__c));
            }
            else
            {
                if(prdtTst[0].Product__r.Name != null)
                    options.add(new SelectOption(prdtTst[0].Product__r.Name,prdtTst[0].Product__r.Name));
                if(prdtTst[0].Product2__r.Name != null)
                    options.add(new SelectOption(prdtTst[0].Product2__r.Name,prdtTst[0].Product2__r.Name));
                if(prdtTst[0].Product3__r.Name != null)
                    options.add(new SelectOption(prdtTst[0].Product3__r.Name,prdtTst[0].Product3__r.Name));
                if(prdtTst[0].Product4__r.Name != null)
                    options.add(new SelectOption(prdtTst[0].Product4__r.Name,prdtTst[0].Product4__r.Name));
                if(prdtTst[0].Product5__r.Name!= null)
                    options.add(new SelectOption(prdtTst[0].Product5__r.Name,prdtTst[0].Product5__r.Name));
            }
        }
        return options;
    }
    public List<SelectOption> getItems5() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('--None--','--None--'));
        // options.add(new SelectOption('Review','Review'));
        //options.add(new SelectOption('Blacklisted','Blacklisted'));
        return options;
    }
    public List<SelectOption> getItems() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('--None--','--None--'));
        options.add(new SelectOption('Approved','Approved'));
        options.add(new SelectOption('Rejected','Rejected'));
        //options.add(new SelectOption('Draft','Draft'));
        //options.add(new SelectOption('Blacklisted','Blacklisted'));
        return options;
    }   
    
    public List<SelectOption> getItems1() {
        List<Product_Test__c> prdtTst = [Select Id,Send_discount_code__c,Hybris_Enabled__c FROM Product_Test__c where id =: testalias limit 1];
        List<String> strPASplit = new List<String>();
        
        if(prdtTst.size() >0 && prdtTst[0].Send_discount_code__c != null){
            strPASplit = (prdtTst[0].Send_discount_code__c).split(';');//PTP
            System.debug('strPASplit::::::'+strPASplit);
        }
        List<SelectOption> options1 = new List<SelectOption>();
        options1.add(new SelectOption('--None--','--None--'));
        if(isHybris== true)
        {
            // options1.add(new SelectOption('Get Offerlink','Get Offerlink'));
            options1.add(new SelectOption('Sent Offerlink','Resend Offerlink'));
        }
        else{
            if((prdtTst[0].Send_discount_code__c == null || (prdtTst[0].Send_discount_code__c != null && strPASplit.contains('Upon Completion'))) && prdtTst[0].Hybris_Enabled__c == false){
                options1.add(new SelectOption('Product Sent','Product Sent'));
            }
            
        }
        
        options1.add(new SelectOption('Product Test','Product Test'));
        options1.add(new SelectOption('Review','Review'));
        return options1;
    }        
    public List<SelectOption> getItems2() {
        List<SelectOption> options1 = new List<SelectOption>();
        options1.add(new SelectOption('--None--','--None--'));
        options1.add(new SelectOption('Send Review reminder mail','Send Review reminder mail'));
        if(recordTypeName == 'Unknown Products'){
            list<AggregateResult> questionnaireCount =[SELECT COUNT(id) batch, Questionnaire_Batch__c FROM Questionnaire__c WHERE Product_Test_ID__c =: testalias GROUP BY Questionnaire_Batch__c];
            for(AggregateResult rs : questionnaireCount ){
                if(rs.get('Questionnaire_Batch__c') == 'Questionnaire 1' ){
                    options1.add(new SelectOption('Fill Questionnaire 1','Fill Questionnaire 1'));
                    
                }
                else if(rs.get('Questionnaire_Batch__c') == 'Questionnaire 2' ) {
                    options1.add(new SelectOption('Fill Questionnaire 2','Fill Questionnaire 2'));
                    
                }
                else if(rs.get('Questionnaire_Batch__c') == 'Questionnaire 3'){
                    options1.add(new SelectOption('Fill Questionnaire 3','Fill Questionnaire 3'));
                }
                
            }
            
        }
        if(isReturnProduct == '1'){  
            options1.add(new SelectOption('Return Product','Return Product'));
            options1.add(new SelectOption('Closed','Closed'));
        }
        options1.add(new SelectOption('Blacklist','Blacklist'));
        
        options1.add(new SelectOption('Closed - Incomplete','Closed - Incomplete'));
        
        return options1;
    }    
    
    public List<SelectOption> getItems3() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('--None--','--None--'));
        options.add(new SelectOption('Send Voucher','Send Voucher'));
        return options;
    }
    
    public PageReference searchDraft()
    {
        
        system.debug('searchText' + searchText );
        if(searchText != '')
        {
            if( LstDraftEnlistments == null)
            {
                LstDraftEnlistments= new List<EnlistmentWrapper>();
            }
            else
            {
                LstDraftEnlistments.Clear();
            }
            
            String sortFullExp = sortExpression  + ' ' + sortDirection;
            String draft = Label.B2C_PTP_RecordsPaginationStatusDraft;
            String DraftRejected = Label.B2C_PTP_RecordsPaginationStatusDraftRejected;
            list<String> DraftRejectedSet=DraftRejected.split(',');
            String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,OfferLink_Requested_Time__c,Response_Submitted__c,Email__c,Country_Admin_Action__c,Hybris_Request_Count__c,BlackListed__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
                'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
                'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
                'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Language__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
                'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
                'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
                'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
                'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
                'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:DraftRejectedSet AND Auto_Rejected__c = false AND ( Personal_Info__c like \'%'+searchText+'%\') AND Product_Test__c =:testalias Order by ' + sortFullExp + '';
            
            system.debug('==QueryResult='+qry);
            setCon= new ApexPages.StandardSetController(Database.getQueryLocator(qry));
            setCon.setPageSize(size);
            //Searched draft list
            DraftCount = setCon.getResultSize();
            if(DraftCount>0)
            {
                for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)setCon.getRecords())
                    LstDraftEnlistments.add(new EnlistmentWrapper(False,ptralias));
                //Searched draft list complete                             
                return null;
            }
            else
            {   //Setting it to true to show clear button when searching returns no records 
                isClearEnabled = true;
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Invalid Input.. Please refine your search'));
                
                return null;
            }
        }
        else
        {
            
            return null;
        }
    }
    
    public PageReference searchApproved()
    {
        
        If(searchText1 != '')
        {
            if( LstApprovedEnlistments == null)
            {
                LstApprovedEnlistments= new List<EnlistmentWrapper>();
            }
            else
            {
                LstApprovedEnlistments.Clear();
            }
            String sortFullExp = sortExpression  + ' ' + sortDirection;
            String approveString = Label.B2C_PTP_RecordsPaginationStatusApproved;
            list<String> approvedStatusSet=approveString.split(',');
            String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,BlackListed__c,Email__c,Product_Test__r.Hybris_Discount__c,Response_Submitted__c,OfferLink_Requested_Time__c,Country_Admin_Action__c,Hybris_Request_Count__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
                'Enlistment_Question_1__c,Enlistment_Answer_1__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
                'Enlistment_Question_3__c,Enlistment_Answer_3__c,Language__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
                'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
                'Enlistment_Question_6__c,Enlistment_Question_7__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
                'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
                'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
                'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
                'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:approvedStatusSet AND ( Candidate_Name__c like \'%'+searchText1+'%\' or Home_Address__c like \'%'+searchText1+'%\' or Shipping_Address__c like \'%'+searchText1+'%\' or Tracking_Number__c like \'%'+searchText1+'%\' or Person_Account__r.UUID__c like \'%'+searchText1+'%\' or Status__c like \'%'+searchText1+'%\' or Product_Assigned__c like \'%'+searchText1+'%\') AND Product_Test__c =:testalias Order by ' + sortFullExp + ' ';
            
            system.debug('==QueryResult='+qry);
            setCon1= new ApexPages.StandardSetController(Database.getQueryLocator(qry));
            setCon1.setPageSize(size);
            ApprovedCount = setCon1.getResultSize();
            if(ApprovedCount>0)
            {
                for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)setCon1.getRecords() )
                { LstApprovedEnlistments.add(new EnlistmentWrapper(False,ptralias));}
                //Searched Approved list complete     
                
                return null;
            }
            else
            {   //Setting it to true to show clear button when searching returns no records 
                isClearEnabled = true;
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Invalid Input.. Please refine your search'));
                
                return null;
            }
        }
        else
        {
            
            return null;
        }
        
    }
    public PageReference searchReview()
    {
        if(searchText2 != '')
        {
            if( LstReviewEnlistments == null)
            {
                LstReviewEnlistments= new List<EnlistmentWrapper>();
            }
            else
            {
                LstReviewEnlistments.Clear();
            }
            String sortFullExp = sortExpression  + ' ' + sortDirection;
            String revieww;
            if(isReturnProduct == '1'){  
                revieww = Label.B2C_PTP_RecordsPaginationStatusPDLM;
            }
            else{
                revieww = Label.B2C_PTP_RecordsPaginationStatusReview;
            }
            
            list<String> reviewwSet=revieww.split(',');
            String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,PDLM_Questionnaire_Status__c,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c,Email__c,Product_Test__r.Hybris_Discount__c,OfferLink_Requested_Time__c,Country_Admin_Action__c,Hybris_Request_Count__c,Questionnaire_email_reminder_count__c,BlackListed__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
                'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
                'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
                'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Language__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
                'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
                'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
                'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
                'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
                'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:reviewwSet And ( Personal_Info__c like \'%'+searchText2+'%\' or Status__c like \'%'+searchText2+'%\' or Review_1__c like \'%'+searchText2+'%\' or Review_2__c like \'%'+searchText2+'%\' or Review_3__c like \'%'+searchText2+'%\' or Review_4__c like \'%'+searchText2+'%\' or Review_5__c like \'%'+searchText2+'%\' or Review_6__c like \'%'+searchText2+'%\' or Review_7__c like \'%'+searchText2+'%\' or Review_8__c like \'%'+searchText2+'%\' or Review_9__c like \'%'+searchText2+'%\' or Review_10__c like \'%'+searchText2+'%\' or Product_Assigned__c like \'%'+searchText2+'%\') AND Product_Test__c =:testalias Order by ' + sortFullExp + '';
            
            system.debug('==QueryResult='+qry);
            Reviewsetcon = new ApexPages.StandardSetController(Database.getQueryLocator(qry));
            Reviewsetcon.setPageSize(size);
            ReviewCount = Reviewsetcon.getResultSize();
            if(ReviewCount>0)
            {
                for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)Reviewsetcon.getRecords() )
                { LstReviewEnlistments.add(new EnlistmentWrapper(False,ptralias));}
                //Searched Review list complete                             
                return null;
            }
            else
            {   //Setting it to true to show clear button when searching returns no records 
                isClearEnabled = true;
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Invalid Input.. Please refine your search'));
                return null;
            }
        }
        else
        {
            return null;
        }
        
    }
    public PageReference searchCompleted()
    {   
        if(searchText3 != '')
        {
            if( LstClosedEnlistments == null)
            {
                LstClosedEnlistments= new List<EnlistmentWrapper>();
            }
            else
            {
                LstClosedEnlistments.Clear();
            }
            String sortFullExp = sortExpression  + ' ' + sortDirection;
            String closeString = Label.B2C_PTP_RecordsPaginationStatusClosed;
            list<String> closedStatusSet=closeString.split(',');
            
            String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,Questionnaire_email_reminder_count__c,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c,Email__c,Product_Test__r.Hybris_Discount__c,OfferLink_Requested_Time__c,Country_Admin_Action__c,Hybris_Request_Count__c,BlackListed__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
                'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
                'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
                'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
                'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
                'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
                'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
                'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
                'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:closedStatusSet And ( Candidate_Name__c like \'%'+searchText3+'%\' or Person_Account__r.UUID__c like \'%'+searchText3+'%\' or Review_1__c like \'%'+searchText3+'%\' or Review_2__c like \'%'+searchText3+'%\' or Review_3__c like \'%'+searchText3+'%\' or Review_4__c like \'%'+searchText3+'%\' or Review_5__c like \'%'+searchText3+'%\' or Review_6__c like \'%'+searchText3+'%\' or Review_7__c like \'%'+searchText3+'%\' or Review_8__c like \'%'+searchText3+'%\' or Review_9__c like \'%'+searchText3+'%\' or Review_10__c like \'%'+searchText3+'%\'  or Product_Assigned__c like \'%'+searchText3+'%\') AND Product_Test__c =:testalias Order by ' + sortFullExp + '';
            
            system.debug('==QueryResult='+qry);
            Closedsetcon = new ApexPages.StandardSetController(Database.getQueryLocator(qry));
            // sets the number of records in each page set
            Closedsetcon.setPageSize(size);
            ClosedCount = Closedsetcon.getResultSize(); 
            if(ClosedCount>0)
            {
                for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)Closedsetcon.getRecords() )
                { LstClosedEnlistments.add(new EnlistmentWrapper(False,ptralias));}
                //Searched Review list complete                             
                return null;
            }
            else
            {   //Setting it to true to show clear button when searching returns no records 
                isClearEnabled = true;
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Invalid Input.. Please refine your search'));
                return null;
            }
        }
        else
        {
            return null;
        }
    }
    // Searching ends here per tab Author @ Rahul Sharma
    
    //Clear the serach result to see full list Author @Rahul Sharma
    public PageReference clearDraft()
    {          
        
        string sortFullExp = sortExpression  + ' ' + sortDirection;
        String draft = Label.B2C_PTP_RecordsPaginationStatusDraft;
        String DraftRejected = Label.B2C_PTP_RecordsPaginationStatusDraftRejected;
        list<String> DraftRejectedSet=DraftRejected.split(',');
        String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,BlackListed__c,OfferLink_Requested_Time__c,Email__c,Product_Test__r.Hybris_Discount__c,Country_Admin_Action__c,Hybris_Request_Count__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
            'Enlistment_Question_1__c,Enlistment_Answer_1__c,Enlistment_Question_2__c,PTP_Hybris_Offer_Link__c,Enlistment_Answer_2__c,'+
            'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
            'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
            'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
            'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
            'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
            'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
            'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:DraftRejectedSet AND Auto_Rejected__c = false AND Product_Test__c=:testalias Order by   ' + sortFullExp + ' ';
        
        
        setCon= new ApexPages.StandardSetController(Database.getQueryLocator(qry));       
        
        setCon.setPageSize(size);
        noOfRecordsDraft= setCon.getResultSize();
        DraftCount = setCon.getResultSize(); 
        LstDraftEnlistments.clear();
        for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)setCon.getRecords()){
            system.debug('list@@#' + ptralias);
            LstDraftEnlistments.add(new EnlistmentWrapper(False,ptralias));
        }
        
        this.searchText = '';  
        
        return null;
    }
    public PageReference clearApproved()
    {           
        
        String sortFullExp = sortExpression  + ' ' + sortDirection;
        String approveString = Label.B2C_PTP_RecordsPaginationStatusApproved;
        list<String> approvedStatusSet=approveString.split(',');
        String qry1 = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,BlackListed__c,Email__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
            'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
            'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
            'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
            'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
            'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
            'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
            'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
            'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c,Country_Admin_Action__c from Product_Test_Registration__c where Status__c IN:approvedStatusSet AND Product_Test__c=:testalias Order by  ' + sortFullExp + ' ';
        
        setCon1= new ApexPages.StandardSetController(Database.getQueryLocator(qry1));
        // sets the number of records in each page set
        system.debug(size+'set con result::'+setCon1);
        setCon1.setPageSize(size);
        noOfRecordsApproved = setCon1.getResultSize();
        ApprovedCount = setCon1.getResultSize();
        LstApprovedEnlistments.clear();
        for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)setCon1.getRecords())
        {
            system.debug('Apprlist@@#' + ptralias);
            LstApprovedEnlistments.add(new EnlistmentWrapper(False,ptralias));
        }
        this.searchText1 = ''; 
        
        return null;   
        
    }
    public PageReference clearReview()
    {
        
        string sortFullExp = sortExpression  + ' ' + sortDirection;
        String revieww;
        if(isReturnProduct == '1'){  
            revieww = Label.B2C_PTP_RecordsPaginationStatusPDLM;
        }
        else{
            revieww = Label.B2C_PTP_RecordsPaginationStatusReview;
        }
        list<String> reviewwSet=revieww.split(',');
        String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,BlackListed__c,Email__c,Questionnaire_email_reminder_count__c,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c,PDLM_Questionnaire_Status__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
            'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
            'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
            'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
            'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
            'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
            'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
            'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
            'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:reviewwSet  AND Product_Test__c=:testalias Order by  ' + sortFullExp + '';
        
        Reviewsetcon = new ApexPages.StandardSetController(Database.getQueryLocator(qry));
        // sets the number of records in each page set
        Reviewsetcon.setPageSize(size);
        noOfRecordsReview = Reviewsetcon.getResultSize(); 
        ReviewCount = Reviewsetcon.getResultSize();
        
        LstReviewEnlistments.clear();
        for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)Reviewsetcon.getRecords())
        {   
            system.debug('Reviewlist@@#' + ptralias);
            LstReviewEnlistments.add(new EnlistmentWrapper(False,ptralias));
        }
        this.searchText2 = ''; 
        return null;
        
    }
    
    public PageReference clearCompleted()
    {       
        string sortFullExp = sortExpression  + ' ' + sortDirection;
        String closeString = Label.B2C_PTP_RecordsPaginationStatusClosed;
        list<String> closedStatusSet=closeString.split(',');
        String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,BlackListed__c,Email__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
            'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
            'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
            'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
            'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
            'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
            'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
            'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
            'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:closedStatusSet AND Product_Test__c=:testalias Order by ' + sortFullExp + ' ';
        
        Closedsetcon = new ApexPages.StandardSetController(Database.getQueryLocator(qry));
        // sets the number of records in each page set
        Closedsetcon.setPageSize(size);
        noOfRecordsClosed = Closedsetcon.getResultSize(); 
        ClosedCount = Closedsetcon.getResultSize(); 
        LstClosedEnlistments.clear();
        for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)Closedsetcon.getRecords())
        {
            system.debug('list@@#' + ptralias);
            LstClosedEnlistments.add(new EnlistmentWrapper(False,ptralias));    
        }
        this.searchText3 = ''; 
        return null;
    }
    //Clear end
    //Modified for the PDLM User stories: 227809 PDLM - Questionnaire batches
    //MOdified below method to assign product at time of approval US334087 @Rahul Sharma
    //Modified for adding the validation for Hybris US374039 @Malathesh S Patil
    public pageReference updatePTRStatus()
    {
        
        list<string> ptrID = new list<string> ();
        List<Product_Test__c> prdtTst = [Select Id,Send_discount_code__c,Unknwon_PDLM_Product_CTN__c,Unknwon_PDLM_Product_CTN_1__c,Unknwon_PDLM_Product_CTN_2__c,Unknwon_PDLM_Product_CTN_3__c,Unknwon_PDLM_Product_CTN_4__c,Product__r.Name,Product2__r.Name,Product3__r.Name,Product4__r.Name,Product5__r.Name,Product_Review_links_for_retailers__c,Product_Review_links_for_retailers_1__c,Product_Review_links_for_retailers_2__c,Product_Review_links_for_retailers_3__c,Product_Review_links_for_retailers_4__c,Product_Imge_URL__c,Product_Image_URL_1__c,Product_Image_URL_2__c,Product_Image_URL_3__c,Product_Image_URL_4__c,Product_Name__c,Product_Name_1__c,Product_Name_2__c,Product_Name_3__c,Product_Name_4__c From Product_Test__c where id =: testalias limit 1];
        System.debug('prdtTst:::::'+prdtTst);
        System.debug('prdtTst.Send_discount_code__c:::::'+prdtTst[0].Send_discount_code__c);
        List<Boolean> ptrApproveUpdate = new List<Boolean>(); 
        selectedStatusCount = 0;
        List<PTP_Voucher__c> vouchrs = new List<PTP_Voucher__c>();
        List<PTP_Voucher__c> vouchersListUpdate = new List<PTP_Voucher__c>();
        List<String> strPASplit = new List<String>();
        
        if(prdtTst.size() >0 && prdtTst[0].Send_discount_code__c != null){
            strPASplit = (prdtTst[0].Send_discount_code__c).split(';');//PTP
            System.debug('strPASplit::::::'+strPASplit);
        }
        Integer vouSize1 = 0;
        Integer i = 0;
        
        for(EnlistmentWrapper lst : LstDraftEnlistments )
        {
            //RejectedVoucher
            if(status=='Rejected' && lst.ptr.Status__c == 'Draft' && lst.rownumber == True && lst.ptr.PTP_Voucher_Code__c == null){
                if(prdtTst[0].Send_discount_code__c != null && strPASplit.contains('To All Rejected')){
                    System.debug('selectedStatusCount '+selectedStatusCount);
                    if(selectedStatusCount >= rejectedVoucherCount){ 
                        callValidationStatus ='<script> callValidationFuncReject(); </script>';                            
                        Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=1'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
                        ref.setRedirect(false);  
                        return ref;
                    }  
                    for(Integer j = voucherLst.size() - 1; j >= 0 ; --j){
                        System.debug('voucherLst[j] '+voucherLst[j]);
                        if(voucherLst[j].Voucher_For__c == 'Rejected' && voucherLst[j].Voucher_Used_In_PTR__c == false){
                            lst.ptr.PTP_Voucher_Code__c = voucherLst[j].PTP_Voucher_Code__c;
                            voucherLst[j].Voucher_Used_In_PTR__c = true;
                            vouchersListUpdate.add(voucherLst[j]);
                            ptrtoApproveUpdate.add(lst.ptr);
                            voucherLst.remove(j);
                            break;
                        }
                        
                    } 
                }
            }
            
            //ApprovedVoucher
            if(status=='Approved' && (lst.ptr.Status__c == 'Draft' || lst.ptr.Status__c == 'Rejected' ) && lst.rownumber == True){
                if(prdtTst[0].Send_discount_code__c != null && strPASplit.contains('For Product Purchase')){
                    System.debug('selectedStatusCount '+selectedStatusCount);
                    if(selectedStatusCount >= productPurchasedVoucherCount){ 
                        callValidationStatus ='<script> callValidationFuncApproved(); </script>';                            
                        Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=1'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
                        ref.setRedirect(false);  
                        return ref;
                    }
                    for(Integer j = voucherLst.size() - 1; j >= 0 ; --j){
                        System.debug('voucherLst[j] '+voucherLst[j]);
                        if(voucherLst[j].Voucher_For__c == 'Product Purchase' && voucherLst[j].Voucher_Used_In_PTR__c == false){
                            lst.ptr.PTP_Voucher_Code__c = voucherLst[j].PTP_Voucher_Code__c;
                            voucherLst[j].Voucher_Used_In_PTR__c = true;
                            vouchersListUpdate.add(voucherLst[j]);
                            ptrtoApproveUpdate.add(lst.ptr);
                            voucherLst.remove(j);
                            break;
                        }
                    }
                    
                }
                else if(prdtTst[0].Send_discount_code__c != null && strPASplit.contains('Upon Completion'))
                {
                    if(selectedStatusCount >= uponCompletionVoucherCount){ 
                        callValidationStatus ='<script> callValidationFuncUponCompletion(); </script>';                            
                        Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=1');
                        ref.setRedirect(false); 
                        
                        return ref;
                    }                     
                }   
            }   
            
            if(lst.rownumber == True)
            {
                selectedStatusCount = selectedStatusCount+1;   
                if(Status == 'Approved' && Product == '--None--' && prdtTst.size() > 0){         
                    callValidationStatus ='<script> callValidationFunc1(); </script>';
                    Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=2'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
                    ref.setRedirect(false);  
                    
                    return ref;
                }
                
                if(Status == 'Approved' && isHybris == true && isHybris!=null && (hybrisCount == '0' || hybrisCount == 'Product not found') && !isMultiProduct){
                    System.debug('GetParams'+Apexpages.currentPage().getParameters().get('tab1chck'));
                    callValidationStatus ='<script> callValidationStock(); </script>';
                    Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
                    ref.setRedirect(false);   
                    
                    return ref;
                }
                else if(Status == 'Approved' && isHybris == true && isMultiProduct && ( multiHybrisCount.get(Product) == null || multiHybrisCount.get(Product) == '0' ||  multiHybrisCount.get(Product) == 'Product not found')  ){
                    callValidationStatus ='<script> callValidationStock(); </script>';
                    Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
                    ref.setRedirect(false);  
                    
                    return ref;
                }
                else if(Status == 'Approved' && isHybris == true && isMultiProduct == false && (selectedStatusCount > Integer.valueOf(hybrisCount))){
                    callValidationStatus ='<script> callValidationStockLimit(); </script>';
                    Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
                    ref.setRedirect(false);  
                    
                    return ref;
                }
                else if(Status == 'Approved' && isHybris == true && isMultiProduct == true && (selectedStatusCount > Integer.valueOf( multiHybrisCount.get(Product)))){
                    callValidationStatus ='<script> callValidationStockLimit(); </script>';
                    Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
                    ref.setRedirect(false);   
                    
                    return ref;
                }  
                else if(lst.ptr.Status__c == 'Draft' && status=='Rejected' && isVoucherRejectEnabled == true && (vouSize1 == 0 || selectedStatusCount>vouSize1)){
                    System.debug('inside Voucher check');
                    callValidationStatus ='<script> callRejectFunc(); </script>';
                    Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=1'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
                    ref.setRedirect(false); 
                    
                    return ref;
                }
                if(Status == 'Approved' && Product == '--None--' && prdtTst.size() > 0){
                    system.debug('Product ' + Product );
                    lst.rownumber = false;
                    ptrApproveUpdate.add(true);
                    
                } 
                else{
                    System.debug('inside else'+status);
                    System.debug('inside else 1'+lst.ptr.Status__c);
                    if(lst.ptr.Status__c == 'Draft' && status=='Rejected' && isVoucherRejectEnabled == true )
                    {
                        // vouchrs =[Select id,Voucher_Used__c,Voucher_For__c,PTP_Voucher_Code__c from PTP_Voucher__c where Voucher_Used__c =: false And Product_Test__c =: testalias And Voucher_For__c ='Rejected'];
                        vouSize1 = vouchrs.size();
                        System.debug('vouSize1'+vouSize1);
                    }
                    
                    if(lst.ptr.Status__c == 'Draft' && status=='Rejected' && isVoucherRejectEnabled == true && vouSize1> 0 && selectedStatusCount<=vouSize1){
                        lst.ptr.PTP_Hybris_Voucher_Code__c = vouchrs[i].PTP_Voucher_Code__c;
                        lst.ptr.Voucher_Assigned__c = true;
                        vouchrs[i].Voucher_Used__c = true;
                        lst.ptr.Status__c = 'Rejected';
                        vouchersListUpdate.add(vouchrs[i]); 
                        i = i+1;
                        ptrtoApproveUpdate.add(lst.ptr);
                        System.debug('ptrtoApproveUpdate bfre Update'+ptrtoApproveUpdate);
                        //  Database.Update(ptrtoApproveUpdate, false); 
                        System.debug('ptrtoApproveUpdate aftr Update'+ptrtoApproveUpdate);
                        
                    }
                    
                    if(Status=='Approved')
                    { 
                        System.debug('isHybris'+isHybris);
                        if(isHybris == true && isHybris!=null){
                            System.debug('isHybrisEnabled'+isHybris);
                            System.debug('LstDraftEnlistments'+lst.ptr);
                            list<EnlistmentWrapper> ss = new list<EnlistmentWrapper>();
                            ss.add(lst);
                            // offerLink.getHybrisAuthorizationCode(ss);
                            // lst.ptr.OfferLink_Requested_Time__c = system.now();
                            // lst.ptr.Hybris_Request_Count__c = 0;
                            lst.ptr.Country_Admin_Action__c ='Offerlink Requested';
                            //offerLink.getHybrisAuthorizationCode(LstDraftEnlistments);
                        }
                        lst.ptr.Status__c='Approved';
                        
                        // if(Test.isRunningTest()) Product = 'ProductCTN';
                        //Added below line for product and review URL assignment US334087 @Rahul Sharma
                        if(Product != '' && Product != '--None--' && Product != null)
                        {
                            lst.ptr.Product_Assigned__c=Product;
                            if(prdtTst[0].Unknwon_PDLM_Product_CTN__c == Product)
                            {
                                lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers__c;
                                lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Imge_URL__c;
                                lst.ptr.Product_Name__c= prdtTst[0].Product_Name__c;
                            }
                            if(prdtTst[0].Unknwon_PDLM_Product_CTN_1__c == Product)
                            {
                                lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers_1__c;
                                lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Image_URL_1__c;
                                lst.ptr.Product_Name__c= prdtTst[0].Product_Name_1__c;
                            }
                            if(prdtTst[0].Unknwon_PDLM_Product_CTN_2__c == Product)
                            {
                                lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers_2__c;
                                lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Image_URL_2__c;
                                lst.ptr.Product_Name__c= prdtTst[0].Product_Name_2__c;
                            }
                            if(prdtTst[0].Unknwon_PDLM_Product_CTN_3__c == Product)
                            {
                                lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers_3__c;
                                lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Image_URL_3__c;
                                lst.ptr.Product_Name__c= prdtTst[0].Product_Name_3__c;
                            }
                            if(prdtTst[0].Unknwon_PDLM_Product_CTN_4__c == Product)
                            {
                                lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers_4__c;
                                lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Image_URL_4__c;
                                lst.ptr.Product_Name__c= prdtTst[0].Product_Name_4__c;
                            }
                            if(prdtTst[0].Product__r.Name == Product)
                            {
                                lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers__c;
                                lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Imge_URL__c;
                                lst.ptr.Product_Name__c= prdtTst[0].Product_Name__c;
                            }
                            if(prdtTst[0].Product2__r.Name == Product)
                            {
                                lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers_1__c;
                                lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Image_URL_1__c;
                                lst.ptr.Product_Name__c= prdtTst[0].Product_Name_1__c;
                            }
                            if(prdtTst[0].Product3__r.Name == Product)
                            {
                                lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers_2__c;
                                lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Image_URL_2__c;
                                lst.ptr.Product_Name__c= prdtTst[0].Product_Name_2__c;
                            }
                            if(prdtTst[0].Product4__r.Name == Product)
                            {
                                lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers_3__c;
                                lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Image_URL_3__c;
                                lst.ptr.Product_Name__c= prdtTst[0].Product_Name_3__c;
                            }
                            if(prdtTst[0].Product5__r.Name == Product)
                            {
                                lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers_4__c;
                                lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Image_URL_4__c;
                                lst.ptr.Product_Name__c= prdtTst[0].Product_Name_4__c;
                            }
                        }
                        else
                        {
                            lst.ptr.BV_Review_Link_Assigned__c = prdtTst[0].Product_Review_links_for_retailers__c;
                            lst.ptr.Product_Image_URL_Assigned__c= prdtTst[0].Product_Imge_URL__c;
                            lst.ptr.Product_Name__c= prdtTst[0].Product_Name__c;
                        }
                        //Changes end here US334087 @Rahul Sharma
                        ptrtoApproveUpdate.add(lst.ptr);
                    }
                }
                if(Status=='Rejected')
                {
                    lst.ptr.Status__c='Rejected';
                    ptrtoApproveUpdate.add(lst.ptr);
                }
                if(Status=='Draft')
                {
                    lst.ptr.Status__c='Draft';
                    ptrtoApproveUpdate.add(lst.ptr);
                }
                if(Status=='Blacklisted')
                {
                    lst.ptr.Blacklisted__c=True;
                    ptrtoApproveUpdate.add(lst.ptr);
                }
            }
        }
        //Added below line for validation to assign product while approving US334087 @Rahul Sharma
        if(!ptrApproveUpdate.isEmpty()){ 
            callValidationStatus ='<script> callValidationFunc1(); </script>';
            Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=2'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
            ref.setRedirect(false);   
            
            return ref;
        }   
        //Changes end here US334087 @Rahul Sharma
        //Update ptrtoApproveUpdate;
        if(!vouchersListUpdate.isEmpty())
        {
            try{
                update vouchersListUpdate;
            }
            Catch(Exception e){
                System.debug('An error occurs'+ e.getMessage());
            }
        }   
        Set<Product_Test_Registration__c> uniqueList = new Set<Product_Test_Registration__c> ();
        uniqueList.addAll(ptrtoApproveUpdate);
        ptrtoApproveUpdate.clear();
        ptrtoApproveUpdate.addAll(uniqueList);   
        Database.SaveResult[] SuccessList = Database.Update(ptrtoApproveUpdate, false); 
        
        for (Database.SaveResult sr : SuccessList) {
            if (sr.isSuccess()) {
                // Operation was successful, so get the ID of the record that was processed
                System.debug('--- User inserted Successfully: ' + sr.getid());
                if(isHybris == true && isHybris!=null){
                    ptrID.add(sr.getid());
                }
                
            }
            else {
                // Operation failed, so get all errors                
                for(Database.Error err : sr.getErrors()) {
                    System.debug(err.getStatusCode() + ': ' + err.getMessage());
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ err.getMessage()));
                    
                    return null;
                }
            }
        } 
        if(ptrID.size() > 0){
            System.debug('before execute batch==='+ptrID);
            database.executeBatch(new B2C_PTP_HybrisBatch(ptrID), 1);
            
            
        }
        Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=1'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
        ref.setRedirect(true); 
        
        return ref;
    }
    
    public void callLoader(){
        updatePTRStatus();
        
    }
    public pageReference OpenReport() {        
        
        system.debug('**** in setTabNumber:'+tabNumm);
        //String PTRId = testalias;
        //PTRId = PTRId.substring(0,15);
        Pagereference ref = new Pagereference('/{!$Label.B2C_PTP_Report_Draft_Product_Test_Registrations}?pv0='+testalias);
        
        ref.setRedirect(true);                            
        return ref;
    } 
    public pageReference UpdateTrackingNumber() { 
        // B2C_PTP_OfferLinkRegistration offerLink = new B2C_PTP_OfferLinkRegistration();
        
        System.debug('UpdateTrackingNumber');  
        Boolean statusUpdate = false;
        Boolean reviewUpdate = true;
        Integer vouSize1 = 0;
        selectedStatusCount = 0;
        selectedInvalidStatusCount = 0;
        ptrtoApproveUpdate = new List<Product_Test_Registration__c>();
        List<Boolean> ptrApproveUpdate = new List<Boolean>(); 
        system.debug(' Outside For '+statusUpdate);
        list<string> ptrIDResend =  new list<string>();
        List<Product_Test__c> prdtTst = [Select Id,Send_discount_code__c,Hybris_Enabled__c From Product_Test__c where id =: testalias limit 1];
        List<String> strPASplit = new List<String>();
        if(prdtTst.size() >0 && prdtTst[0].Send_discount_code__c != null){
            strPASplit = (prdtTst[0].Send_discount_code__c).split(';');//PTP
            System.debug('strPASplit::::::'+strPASplit);
        }
        if(status1=='Review')
        {
            List<PTP_Voucher__c> vouchrs =[Select id,Voucher_Used__c,Voucher_For__c from PTP_Voucher__c where Voucher_Used__c =: false And Product_Test__c =: testalias And Voucher_For__c ='Approved'];
            vouSize1 = vouchrs.size();
        }
        for(EnlistmentWrapper lst : LstApprovedEnlistments)
        {
            if(lst.rownumber)
            {   
                selectedStatusCount = selectedStatusCount+1;
                
                system.debug('Status'+status1);
                if(status1=='Sent Offerlink')
                { system.debug(isHybris) ;
                 if(isHybris == true && isHybris!=null){
                     System.debug('isHybrisEnabled'+isHybris);
                     System.debug('LstDraftEnlistments'+lst.ptr);
                     // list<EnlistmentWrapper> ss = new list<EnlistmentWrapper>();
                     // ss.add(lst);
                     //  offerLink.getHybrisAuthorizationCode(ss);
                     //lst.ptr.OfferLink_Requested_Time__c = system.now();
                     lst.ptr.Hybris_Request_Count__c = null;
                     lst.ptr.Country_Admin_Action__c ='Offerlink Requested';
                     // lst.ptr.Status__c ='Offerlink Sent';
                     ptrIDResend.add(lst.ptr.id);
                     
                     //offerLink.getHybrisAuthorizationCode(LstDraftEnlistments);
                 }
                 
                 
                } 
                else if(lst.ptr.Status__c == 'Approved' && (status1=='Product Test' || status1=='Review') && prdtTst[0].Hybris_Enabled__c == True){
                    selectedInvalidStatusCount = selectedInvalidStatusCount+1;
                    lst.rownumber = false;
                    //  status1 = 'none';
                    ptrApproveUpdate.add(true);
                }
                else if(lst.ptr.Status__c == 'Approved' && (status1=='Product Test' || status1=='Review') && prdtTst[0].Hybris_Enabled__c == False && prdtTst[0].Send_discount_code__c == null){
                    selectedInvalidStatusCount = selectedInvalidStatusCount+1;
                    lst.rownumber = false;
                    //  status1 = 'none';
                    ptrApproveUpdate.add(true);
                }
                
                else if(lst.ptr.Status__c == 'Approved' && (status1=='Product Test' || status1=='Review') && prdtTst[0].Hybris_Enabled__c == False && prdtTst[0].Send_discount_code__c != null && strPASplit.contains('Upon Completion')){
                    selectedInvalidStatusCount = selectedInvalidStatusCount+1;
                    lst.rownumber = false;
                    //  status1 = 'none';
                    ptrApproveUpdate.add(true);
                }
                else if(lst.ptr.Status__c == 'Product Sent' && status1=='Review'){
                    selectedInvalidStatusCount = selectedInvalidStatusCount+1;
                    lst.rownumber = false;
                    // status1 = 'none';
                    ptrApproveUpdate.add(true);
                    
                }else if(lst.ptr.Status__c == 'Product Test' && status1=='Product Sent'){
                    selectedInvalidStatusCount = selectedInvalidStatusCount+1;
                    lst.rownumber = false;
                    // status1 = 'none';
                    ptrApproveUpdate.add(true);
                }else if(lst.ptr.Status__c == 'Product Test' && status1=='Sent Offerlink'){
                    selectedInvalidStatusCount = selectedInvalidStatusCount+1;
                    lst.rownumber = false;
                    // status1 = 'none';
                    ptrApproveUpdate.add(true);
                } 
                else{                
                    lst.rownumber = false;
                    lst.ptr.Status__c=status1;
                }    
                
                ptrtoApproveUpdate.add(lst.ptr);
            }
        }  
        
        if(reviewUpdate != false)
        {
            Update  ptrtoApproveUpdate; 
            if(ptrIDResend.size() > 0){
                database.executeBatch(new B2C_PTP_HybrisBatch(ptrIDResend), 1);
            }
        }
        if(!ptrApproveUpdate.isEmpty()){ 
            callValidationStatus ='<script> callValidationFunc(); </script>';                            
            Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=2'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
            ref.setRedirect(false);  
            
            return ref;
        }   
        if(reviewUpdate == false){ 
            callValidationStatus ='<script> callReviewFunc(); </script>';
            Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=2'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
            ref.setRedirect(false);  
            
            return ref;
        }  
        Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=2'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
        ref.setRedirect(true);  
        
        return ref;
        
    }
    
    public pageReference UpdateCompleteTab() {        
        system.debug('status3'+status3);
        
        ptrtoApproveUpdate = new List<Product_Test_Registration__c>();
        
        for(EnlistmentWrapper lst : LstClosedEnlistments)
        {
            if(lst.rownumber == True)
            {   
                if(status3=='Send Voucher')
                {
                    
                    lst.ptr.Status__c=status3;
                    
                    ptrtoApproveUpdate.add(lst.ptr);
                }
            }
        }  
        system.debug('statusVoucher'+statusVoucher);
        Update  ptrtoApproveUpdate; 
        
        Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=4'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
        ref.setRedirect(true);
        return ref;
    }
    
    public pageReference Blacklist() {        
        
        ptrtoApproveUpdate = new List<Product_Test_Registration__c>();
        system.debug('Status is-->'+status2);
        
        for(EnlistmentWrapper lst : LstReviewEnlistments)
        {
            if(lst.rownumber == True)
            {   
                
                if(Status2=='Blacklist')
                {
                    lst.ptr.Blacklisted__c= True;
                    ptrtoApproveUpdate.add(lst.ptr);
                } 
                if(Status2 == 'Send Review reminder mail')
                {   
                    
                    lst.ptr.Trigger_Review_Reminder_Mail__c= True;
                    if(lst.ptr.Number_of_Reminders_sent__c==Null)
                    {
                        lst.ptr.Number_of_Reminders_sent__c=0+1;
                        
                    }
                    else
                    {
                        lst.ptr.Number_of_Reminders_sent__c=lst.ptr.Number_of_Reminders_sent__c+1;
                    }
                    ptrtoApproveUpdate.add(lst.ptr);
                }
                if(Status2 == 'Closed - Incomplete' ||Status2 == 'Return Product' || Status2 == 'Closed')
                {
                    system.debug('Status is-->'+status2);
                    lst.ptr.Status__c=Status2;
                    if(lst.ptr.Return_Product_Reminder_Count__c == null)
                        lst.ptr.Return_Product_Reminder_Count__c = 1;
                    else
                        lst.ptr.Return_Product_Reminder_Count__c += 1;
                    ptrtoApproveUpdate.add(lst.ptr);
                }//,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c
                else if(Status2 == 'Fill Questionnaire 1' ||Status2 == 'Fill Questionnaire 2' ||Status2 == 'Fill Questionnaire 3'){
                    system.debug('Status is-->'+status2);
                    Decimal qusCount =  lst.ptr.Questionnaire_email_reminder_count__c;
                    if(qusCount == null){
                        qusCount = 1;
                    }
                    lst.ptr.PDLM_Questionnaire_Status__c = Status2;
                    if(Status2 == 'Fill Questionnaire 1' &&   lst.ptr.Response_Submitted__c == false){
                        lst.ptr.Questionnaire_email_reminder_count__c = qusCount + 1;
                    }
                    if(Status2 == 'Fill Questionnaire 2' &&   lst.ptr.Response_Submitted_2__c == false){
                        lst.ptr.Questionnaire_email_reminder_count__c = qusCount + 1;
                    }
                    if(Status2 == 'Fill Questionnaire 3' &&   lst.ptr.Response_Submitted_3__c == false){
                        lst.ptr.Questionnaire_email_reminder_count__c = qusCount + 1;
                    }
                    
                    ptrtoApproveUpdate.add(lst.ptr);
                }
                system.debug('Status is-->'+status2);
            }
        }  
        Update  ptrtoApproveUpdate;  
        
        Pagereference ref1 = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);       
        ref1.setRedirect(true);                            
        return ref1;
    }
    
    
    Public class EnlistmentWrapper
    {
        Public boolean rownumber {get;set;}
        Public Product_test_Registration__c ptr{get;set;}
        
        Public EnlistmentWrapper(Boolean row,Product_test_Registration__c ptalias)
        {
            this.rownumber =row;
            this.ptr=ptalias;
        }
    }
    
    public Boolean hasNext {
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            string myParam = apexpages.currentpage().getparameters().get('status');
            System.debug('hasnextr method==myParam==='+ myParam);
            System.debug('@@@@@@@con' + setCon);
            if(selectedStatus != null && selectedStatus.equals('Draft') && setCon != null){System.debug('##in if next');return setCon.getHasNext();}
            else if(selectedStatus != null && myParam.equals('Approved') && setCon1 != null){return setCon1.getHasNext();}
            else if(selectedStatus != null && myParam.equals('Review') && Reviewsetcon != null){return Reviewsetcon.getHasNext();}
            else if(selectedStatus != null && myParam.equals('Closed') && Closedsetcon != null){return Closedsetcon.getHasNext();}
            else{
                return false;
            }
        }
        set;
    }
    
    public Boolean hasNextDraft{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            if(setCon != null){return setCon.getHasNext();}
            else{
                return false;
            }
        }
        set;
    }
    public Boolean hasNextApproved{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            
            if(setCon1 != null){return setCon1.getHasNext();}
            else{
                return false;
            }
        }
        set;
    }
    public Boolean hasNextReview{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            
            if(Reviewsetcon != null){return Reviewsetcon.getHasNext();}
            else{
                return false;
            }
            
        }
        set;
    }
    public Boolean hasNextClosed{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            
            if(Closedsetcon != null){return Closedsetcon.getHasNext();}
            else{
                return false;
            }
            
        }
        set;
    }
    public Boolean hasPrevious {
        get {
            
            if(selectedStatus != null && selectedStatus.equals('Draft') && setCon != null){return setCon.getHasPrevious();}
            else if(selectedStatus != null && selectedStatus.equals('Approved') && setCon1 != null){return setCon1.getHasPrevious();}
            else if(selectedStatus != null && selectedStatus.equals('Review') && Reviewsetcon != null){return Reviewsetcon.getHasPrevious();}
            else if(selectedStatus != null && selectedStatus.equals('Closed') && Closedsetcon != null){return Closedsetcon.getHasPrevious();}
            else{
                return false;
            }
        }
        set;
    }
    public Boolean hasPreviousDraft{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            
            if(setCon != null){return setCon.getHasPrevious();}
            else{
                return false;
            }
            
        }
        set;
    }
    public Boolean hasPreviousApproved{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            
            if(setCon1 != null){return setCon1.getHasPrevious();}
            else{
                return false;
            }
            
        }
        set;
    }
    public Boolean hasPreviousReview{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            
            if(Reviewsetcon != null){return Reviewsetcon.getHasPrevious();}
            else{
                return false;
            }
            
        }
        set;
    }
    public Boolean hasPreviousClosed{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            
            if(Closedsetcon != null){return Closedsetcon.getHasPrevious();}
            else{
                return false;
            }
            
        }
        set;
    }
    
    
    public Integer haspageNumberDraft{
        get {
            
            if( setCon != null){return setCon.getPageNumber();}
            else{
                return 1;
            }
            
        }
        set;
    }
    
    public Integer haspageNumberApproved{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            
            if(setCon1 != null){return setCon1.getPageNumber();}
            else{
                return 1;
            }
        }
        set;
    }
    public Integer haspageNumberReview{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            
            if( Reviewsetcon != null){return Reviewsetcon.getPageNumber();}
            else{
                return 1;
            }
            
        }
        set;
    }
    public Integer haspageNumberClosed{
        get {
            system.debug('old one===selectedStatus='+selectedStatus);
            
            if(Closedsetcon != null){return Closedsetcon.getPageNumber();}
            else{
                return 1;
            }
            
        }
        set;
    }
    
    public Integer pageNumber {
        get {
            
            if(selectedStatus != null && selectedStatus.equals('Draft') && setCon != null){return setCon.getPageNumber();}
            else if(selectedStatus != null && selectedStatus.equals('Approved') && setCon1 != null){return setCon1.getPageNumber();}
            else if(selectedStatus != null && selectedStatus.equals('Review') && Reviewsetcon != null){return Reviewsetcon.getPageNumber();}
            else if(selectedStatus != null && selectedStatus.equals('Closed') && Closedsetcon != null){return Closedsetcon.getPageNumber();}
            
            else{
                return 1;
            }
            
        }
        set;
    }
    
    public void first() {
        this.selectedStatus =selectedStatus;
        if(selectedStatus != null && selectedStatus.equals('Draft')){setCon.first();LstDraftEnlistments=getNextRecords(setCon);}
        else if(selectedStatus != null && selectedStatus.equals('Approved')){setCon1.first();LstApprovedEnlistments=getNextRecords(setCon1);}
        else if(selectedStatus != null && selectedStatus.equals('Review')){Reviewsetcon.first();LstReviewEnlistments=getNextRecords(Reviewsetcon);}
        else if(selectedStatus != null && selectedStatus.equals('Closed')){Closedsetcon.first();LstClosedEnlistments=getNextRecords(Closedsetcon);}
    }
    public void last() {
        this.selectedStatus =selectedStatus;
        if(selectedStatus != null && selectedStatus.equals('Draft')){setCon.last();LstDraftEnlistments=getNextRecords(setCon);}
        else if(selectedStatus != null && selectedStatus.equals('Approved')){setCon1.last();LstApprovedEnlistments=getNextRecords(setCon1);}
        else if(selectedStatus != null && selectedStatus.equals('Review')){Reviewsetcon.last();LstReviewEnlistments=getNextRecords(Reviewsetcon);}
        else if(selectedStatus != null && selectedStatus.equals('Closed')){Closedsetcon.last();LstClosedEnlistments=getNextRecords(Closedsetcon);}
        
    }
    public void previous() {
        this.selectedStatus =selectedStatus;
        if(selectedStatus != null && selectedStatus.equals('Draft')){setCon.previous();LstDraftEnlistments=getNextRecords(setCon);}
        else if(selectedStatus != null && selectedStatus.equals('Approved')){setCon1.previous();LstApprovedEnlistments=getNextRecords(setCon1);}
        else if(selectedStatus != null && selectedStatus.equals('Review')){Reviewsetcon.previous();LstReviewEnlistments=getNextRecords(Reviewsetcon);}
        else if(selectedStatus != null && selectedStatus.equals('Closed')){Closedsetcon.previous();LstClosedEnlistments=getNextRecords(Closedsetcon);}
    }
    public void next() {
        this.selectedStatus =selectedStatus;
        system.debug('nextr method==selectedStatus==='+selectedStatus);
        string myParam = apexpages.currentpage().getparameters().get('status');
        system.debug('nextr method==myParam==='+myParam);
        if(selectedStatus != null && selectedStatus.equals('Draft')){setCon.next();LstDraftEnlistments=getNextRecords(setCon);}
        else if(selectedStatus != null && myParam.equals('Approved')){setCon1.save();setCon1.next();LstApprovedEnlistments=getNextRecords(setCon1);}
        else if(selectedStatus != null && myParam.equals('Review')){Reviewsetcon.next();LstReviewEnlistments=getNextRecords(Reviewsetcon);}
        else if(selectedStatus != null && myParam.equals('Closed')){Closedsetcon.next();LstClosedEnlistments=getNextRecords(Closedsetcon);}
    }
    
    
    
    public List<EnlistmentWrapper> getNextRecords(ApexPages.StandardSetController setConInstance){
        List<Product_Test_Registration__c> nextRecordList = new List<Product_Test_Registration__c>();
        nextRecordList.addAll((List<Product_Test_Registration__c>)setConInstance.getRecords());
        List<EnlistmentWrapper> wrapperList =  new List<EnlistmentWrapper>();
        for(Product_Test_Registration__c ptralias : nextRecordList)
        {wrapperList.add(new EnlistmentWrapper(False,ptralias));}
        return wrapperList;
    }
    
    private List<Product_Test_Registration__c> ptrr;
    public String sortDirection = 'ASC';
    public String sortExp = 'name';
    
    public String sortExpression
    {
        get
        {
            return sortExp;
        }
        set
        {
            //if the column is clicked on then switch between Ascending and Descending modes
            if (value == sortExp)
                sortDirection = (sortDirection == 'ASC')? 'DESC' : 'ASC';
            else
                sortDirection = 'DESC';
            sortExp = value;
        }
    }
    
    public String getSortDirection()
    {
        //if not column is selected 
        if (sortExpression == null || sortExpression == '')
            return 'ASC';
        else
            return sortDirection;
    }
    
    public void setSortDirection(String value)
    {  
        sortDirection = value;
    }
    
    
    public PageReference ViewData1() {
        String sortFullExp = sortExpression  + ' ' + sortDirection;
        String approveString = Label.B2C_PTP_RecordsPaginationStatusApproved;
        list<String> approvedStatusSet=approveString.split(',');
        String qry1 = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c,PDLM_Questionnaire_Status__c,BlackListed__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
            'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
            'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
            'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
            'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
            'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
            'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
            'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
            'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:approvedStatusSet AND Product_Test__c=:testalias Order by  ' + sortFullExp + ' ';
        
        
        
        
        setCon1= new ApexPages.StandardSetController(Database.getQueryLocator(qry1));
        // sets the number of records in each page set
        system.debug(size+'set con result::'+setCon1);
        setCon1.setPageSize(size);
        noOfRecordsApproved = setCon1.getResultSize();
        system.debug(setCon+'no of records :::'+noOfRecordsApproved);
        LstApprovedEnlistments.clear();
        for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)setCon1.getRecords())
            LstApprovedEnlistments.add(new EnlistmentWrapper(False,ptralias));
        
        //  noOfRecordsDraft.addAll((List<Product_Test_Registration__c>)setCon.getRecords());
        
        return null;} 
    
    public PageReference ViewData() {
        //build the full sort expression
        if(sortExpression == 'Status__c' && firstTime == true){
            firstTime = false;
            sortDirection = 'ASC';
        }
        string sortFullExp = sortExpression  + ' ' + sortDirection;
        System.debug('sortFullExp:::::::'+sortFullExp);
        String draft = Label.B2C_PTP_RecordsPaginationStatusDraftRejected;
        list<String> draftset=draft.split(',');
        String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,BlackListed__c,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c,PDLM_Questionnaire_Status__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
            'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
            'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
            'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
            'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
            'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
            'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
            'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
            'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:draftset AND Product_Test__c=:testalias Order by   ' + sortFullExp + ' ';
        
        System.debug('qry:::::::'+qry);
        setCon= new ApexPages.StandardSetController(Database.getQueryLocator(qry));       
        //query the database based on the sort expression
        
        setCon.setPageSize(size);
        noOfRecordsDraft= setCon.getResultSize();
        LstDraftEnlistments.clear();
        for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)setCon.getRecords())
            LstDraftEnlistments.add(new EnlistmentWrapper(False,ptralias));
        
        //  noOfRecordsDraft.addAll((List<Product_Test_Registration__c>)setCon.getRecords());
        
        return null;
    }
    
    
    
    public PageReference ViewData2() {
        string sortFullExp = sortExpression  + ' ' + sortDirection;
        String revieww;
        if(isReturnProduct == '1'){
            revieww = Label.B2C_PTP_RecordsPaginationStatusPDLM;
        }
        else{
            revieww = Label.B2C_PTP_RecordsPaginationStatusReview;
        }
        list<String> reviewwSet=revieww.split(',');
        String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c,PDLM_Questionnaire_Status__c,BlackListed__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
            'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
            'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
            'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
            'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
            'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
            'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
            'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
            'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:reviewwSet AND Number_of_Reviews_Left__c>0 AND Product_Test__c=:testalias Order by  ' + sortFullExp + ' ';
        
        Reviewsetcon = new ApexPages.StandardSetController(Database.getQueryLocator(qry));
        // sets the number of records in each page set
        Reviewsetcon.setPageSize(size);
        noOfRecordsReview = Reviewsetcon.getResultSize(); 
        
        LstReviewEnlistments.clear();
        for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)Reviewsetcon.getRecords())
            LstReviewEnlistments.add(new EnlistmentWrapper(False,ptralias));
        return null;} 
    
    public PageReference ViewData3() {
        string sortFullExp = sortExpression  + ' ' + sortDirection;
        String closeString = Label.B2C_PTP_RecordsPaginationStatusClosed;
        list<String> closedStatusSet=closeString.split(',');
        
        //size = integer.valueof(System.Label.B2C_PTP_RecordsPagination);
        //testalias = apexpages.currentpage().getparameters().get('id');
        
        String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c,PDLM_Questionnaire_Status__c,BlackListed__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
            'Enlistment_Question_1__c,Enlistment_Answer_1__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
            'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
            'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
            'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
            'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,PTP_Hybris_Offer_Link__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
            'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
            'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
            'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c IN:closedStatusSet AND Number_of_Reviews_Left__c = 0 AND Product_Test__c=:testalias Order by ' + sortFullExp + ' ';
        
        Closedsetcon = new ApexPages.StandardSetController(Database.getQueryLocator(qry));
        
        // sets the number of records in each page set
        Closedsetcon.setPageSize(size);
        noOfRecordsClosed = Closedsetcon.getResultSize(); 
        System.Debug('Closed Status page no records'+Closedsetcon.getRecords());
        LstClosedEnlistments.clear();
        for(Product_Test_Registration__c ptralias : (List<Product_Test_Registration__c>)Closedsetcon.getRecords())
            LstClosedEnlistments.add(new EnlistmentWrapper(False,ptralias));    
        
        return null;} 
    /*  Name: bulkRejectPTR
Description: Reject all the PTR when country admin click reject remaining button on PTRoverview VF page.
US: US304769
Author: Rahul Sharma
*/  
    public pageReference bulkRejectPTR()
    {
        //1263822 START
        List<Product_Test__c> prdtTst = [Select Id,Send_discount_code__c,Unknwon_PDLM_Product_CTN__c,Unknwon_PDLM_Product_CTN_1__c,Unknwon_PDLM_Product_CTN_2__c,Unknwon_PDLM_Product_CTN_3__c,Unknwon_PDLM_Product_CTN_4__c,Product__r.Name,Product2__r.Name,Product3__r.Name,Product4__r.Name,Product5__r.Name,Product_Review_links_for_retailers__c,Product_Review_links_for_retailers_1__c,Product_Review_links_for_retailers_2__c,Product_Review_links_for_retailers_3__c,Product_Review_links_for_retailers_4__c,Product_Imge_URL__c,Product_Image_URL_1__c,Product_Image_URL_2__c,Product_Image_URL_3__c,Product_Image_URL_4__c,Product_Name__c,Product_Name_1__c,Product_Name_2__c,Product_Name_3__c,Product_Name_4__c From Product_Test__c where id =: testalias limit 1];
        List<String> strPASplit = new List<String>();
        
        if(prdtTst.size() >0 && prdtTst[0].Send_discount_code__c != null){
            strPASplit = (prdtTst[0].Send_discount_code__c).split(';');//PTP
            System.debug('strPASplit::::::'+strPASplit);
            if(strPASplit.contains('To All Rejected')){
                isVoucherRejectEnabled = true;
            }
        }
        //1263822 END
        
        system.debug('in bulkRejectPTR ');
        String draft = Label.B2C_PTP_RecordsPaginationStatusDraft;
        Integer batchSize = integer.valueof(Label.PTP_Reject_Remaining_Batch_Size);
        system.debug('batchSize '+batchSize);
        List<PTP_Voucher__c> vouchrs;
        Integer vouSize1 = 0;
        testalias = apexpages.currentpage().getparameters().get('id');
        if(isVoucherRejectEnabled == true )
        {
            //1263822
            vouchrs =[Select id,Voucher_Used_In_PTR__c,PTP_Voucher_Code__c from PTP_Voucher__c where Voucher_Used_In_PTR__c =: false And Product_Test__c =: testalias And Voucher_For__c ='Rejected'];
            vouSize1 = vouchrs.size();
            System.debug('vouSize1'+vouSize1);
        }
        String qry = 'Select Id,Candidate_Name__c,Candidate_Gender__c,Candidate_Age__c,Status__c,BlackListed__c,Home_Address__c,Shipping_Address__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,'+
            'Enlistment_Question_1__c,Enlistment_Answer_1__c,PTP_Hybris_Offer_Link__c,Enlistment_Question_2__c,Enlistment_Answer_2__c,'+
            'Enlistment_Question_3__c,Enlistment_Answer_3__c,Enlistment_Question_4__c,Enlistment_Answer_4__c,'+
            'Enlistment_Question_5__c,Enlistment_Answer_5__c,Enlistment_Answer_6__c,Enlistment_Answer_7__c,Enlistment_Answer_8__c,Enlistment_Answer_9__c,Enlistment_Answer_10__c,Return_Product_Reminder_Count__c,'+
            'Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,Person_Account__r.UUID__c,Did_they_register_for_previous_tests__c,'+
            'Tracking_Number__c,Personal_Info__c,In_Active_Tests__c,Registration_Date__c,Number_of_Reviews_Left__c,BV_Review_Link_Assigned__c,Product_Assigned__c,Product_Name__c,Product_Image_URL_Assigned__c,'+
            'Number_of_Reviews_Requested__c,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Philips_Review_Submitted__c,Review_2_Submitted__c,Review_3_Submitted__c,Review_4_Submitted__c,Review_5_Submitted__c,Review_6_Submitted__c,Review_7_Submitted__c,Review_8_Submitted__c,Review_9_Submitted__c,Review_10_Submitted__c,'+
            'Product_Test__r.Platform_Name_4__c,B2C_PTP_Review_Reminder_Sent_Date__c,Status_Last_Changed__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c,Review_1__c,Review_2__c,Review_3__c,Review_4__c,Review_5__c,Review_6__c,Review_7__c,Review_8__c,Review_9__c,Review_10__c,Person_Account__r.ShippingStreet,'+
            'Number_of_Reminders_Sent__c,PTP_Voucher_Code__c from Product_Test_Registration__c where Status__c =\''+draft+'\' AND Product_Test__c=:testalias';
        
        List<Product_Test_Registration__c> draftCount = [Select Id FROM Product_Test_Registration__c where Status__c = 'draft' AND Product_Test__c=:testalias];
        
        System.debug('vouSize1'+qry.length());
        System.debug('noOfRecordsDraft'+noOfRecordsDraft);
        if(!draftCount.isEmpty() && isVoucherRejectEnabled == true && (vouSize1 == 0 || draftCount.size() >vouSize1)){
            callValidationStatus ='<script> callRejectFunc(); </script>';
            Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=1'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
            ref.setRedirect(false);                            
            return ref;
        }else{
            B2C_PTP_UpdatePTRRejectBatchClass batchJob = new B2C_PTP_UpdatePTRRejectBatchClass(qry,draftCount.size(),isVoucherRejectEnabled);
            ID batchprocessid = Database.executeBatch(batchJob, batchSize);
            system.debug('after batch processed' + batchprocessid ); 
            Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=1');
            ref.setRedirect(true);
            
            return ref; 
        }
        
    }
    
    public pageReference UpdateBlacklist() { 
        // B2C_PTP_OfferLinkRegistration offerLink = new B2C_PTP_OfferLinkRegistration(); 
        System.debug('===UpdateBlacklist==');     
        Boolean statusUpdate = false;
        list<account> blacklistedAccount = new list<account> ();
        Integer vouSize1 = 0; 
        selectedStatusCount = 0;
        selectedInvalidStatusCount = 0;
        ptrtoApproveUpdate = new List<Product_Test_Registration__c>();
        List<Boolean> ptrApproveUpdate = new List<Boolean>(); 
        system.debug(' Outside For '+statusUpdate);
        list<string> ptrIDResend =  new list<string>();
        System.debug('LstBlacklistEnlistments=='+LstBlacklistEnlistments);
        for(EnlistmentWrapper lst : LstBlacklistEnlistments)
        {
            if(lst.rownumber && status5 == 'Review' )
            {   
                
                account unBlacklist = new account();
                unBlacklist.id = lst.ptr.Person_Account__r.id;  
                unBlacklist.PTP_Blacklisted__c= false;
                blacklistedAccount.add(unBlacklist);             
                lst.rownumber = false;
                lst.ptr.Status__c=status5;
                lst.ptr.Blacklisted__c = false;
                lst.ptr.Auto_Rejected__c = false;
                ptrApproveUpdate.add(true);
                
                ptrtoApproveUpdate.add(lst.ptr);
            }
        }  
        
        if(ptrtoApproveUpdate.size() > 0)
        {
            Update  ptrtoApproveUpdate; 
            
        }
        
        if(blacklistedAccount.size() > 0)
        {
            Update  blacklistedAccount; 
            
        }          
        
        Pagereference ref = new Pagereference('/apex/B2C_PTP_PTROverview?Id='+testalias+'&tab=1'+'&RecordTypeName='+RecordTypeName+'&ReturnProduct='+isReturnProduct);
        ref.setRedirect(true);                            
        return ref;
        
    }
    /**************************************************************************
* Description: This is called by javascript from VF page.Checks whether selected Account (for blacklist) has Draft PTR
* User Story: 574284 
***************************************************************************/   
    public PageReference findHasDraftPTR(){
        System.debug('==in findHasDraftPTR=='); 
        Set<Id> accountIds = new Set<Id>();
        hasDraftPTR = false;
        for(EnlistmentWrapper lst : LstReviewEnlistments)
        {
            if(lst.rownumber == True)
            {   
                if(Status2=='Blacklist')
                {
                    accountIds.add(lst.ptr.Person_Account__c);
                }
            }
        }
        
        if(accountIds != null){
            for(Product_Test_Registration__c ptr : [Select id, Status__c from Product_Test_Registration__c where Person_Account__c in :accountIds ])
            {
                
                if(ptr.Status__c!= null & ptr.Status__c == 'Draft')
                {
                    hasDraftPTR = true;
                    break;  
                }
            }
        }    
        System.debug('==hasDraftPTR Val=='+hasDraftPTR);
        return null;
    }
    
}