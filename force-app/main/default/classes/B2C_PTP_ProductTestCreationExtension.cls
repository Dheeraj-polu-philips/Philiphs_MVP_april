/**
*@Desciption : This class is an extension for Product Test Creation Page and update for PDLM flow
*Modified for the PDLM User stories: 227809 PDLM - Questionnaire batches
*Modified for handling mutiple product setup US300931 and 334081 @ Rahul Sharma
*Modified for Email notification - Product test activation US330683 @ Malathesh S Patil
*Modified for Vouchers for retailers and third parties US329250 @Malathesh S Patil
*Modified by Mehaboob Arshiya - 11-Aug-2025 - 3776754 - ApexGuru Fix
*/
public with sharing class B2C_PTP_ProductTestCreationExtension {
    
    // Variable declarations
    
    public ProductTestWrapper productTestWrapperObj {get; set; }     
    private Product_Test__c productTest {get; set;}    
    public String strProductTestType { get; set; }
    public List<SelectOption> listProductTestTypes { get; set; }    
    private map<String, Id> mapRecordTypeNameToId;     
    public String strSelectedCountry { get; set; }
    public String strBusinessGroup { get; set; }
    public List<SelectOption> listAvailableCountries { get; set; } 
    public List<SelectOption> listDAPHOptions { get; set; } 
    public List<String> userCountryList { get; set; }
    public boolean displayLookup{ get; set;}  
    public boolean displayMaxEnlistField{ get; set; }   
    public boolean displayText{ get; set; } 
    public boolean displayBusinessGroupSelection{ get; set; } 
    public boolean displayBusinessGroupSelectionVar{ get; set; } 
    
    public boolean isRedError{get; set;}
    
    public static boolean redText{get; set;}
    
    public boolean displayInput{ get; set;}    
    public boolean displayOutput{ get; set; } 
    public boolean displayManualLink { get; set; }
    public boolean displayInviteText { get; set; }
    public boolean displayVoucherText{ get; set; }
    public boolean displayVoucherRejectedText {get; set;}
    public String unknownProductNameGI {get; set;}
    public String unknownProductCTN {get; set;}
    public String unknownProductName {get; set;}
    public String unknownProductBusinessGroup {get; set;}
    public boolean useGITab {get;set;}
    public boolean useProductTab {get;set;}
    public boolean useFileTab {get;set;}
    public boolean useEnlistmentTab {get;set;}
    public boolean useReviewTab {get;set;}
    public boolean disableGIT {get;set;}
    public String tabNumber{get;set;} 
    public boolean displayPreviewBtn {get;set;} 
    map<String,String> mapCountryCodeToLocaleId ;
    public boolean disableAddQBtn { get; set; }
    public boolean disableAddReviewBtn { get; set; }
    public boolean disableAddPrdtBtn { get; set; }
    public boolean addMoreProduct { get; set; }
    public integer delRowIndex { get; set; }   
    public integer delRowIndex1 { get; set; }
    public integer delRowIndex2 { get; set; }
    public List<EnlistmentQuestionWrapper> listEnlistmentQuestions {get; set;}  
    public List<ReviewPlatformWrapper> listReviewPlatform {get; set;}
    public List<MultiProductWrapper> listMultiPrdt {get; set;}
    set<Integer> removedIndex; 
    set<Integer> removedIndex1; 
    set<Integer> removedIndex2; 
    set<Integer> setAddedQuestion; 
    set<Integer> setAddedReview;
    set<Integer> setAddedPrdt;
    //public List<String> userCountryList {get; set;}
    set<String> userCountrySet = new set<String>(); 
    public boolean isErrorOccured;
    public boolean ShowDisableForOtherLocale{ get; set; }
    public String strPreviewURL { get; set; }
    public List<Locale__c> strLocaleID { get; set; }
    public String strCommmunityPage { get; set; }
    ApexPages.StandardController controller;
    public String unknownProdCountryCode;
    public String unknownProdLocId;
    public boolean isClone { get; set;}
    public String QuestionnaireTab { get; set; }
    public boolean closedStageAlert {get;set;}
    public boolean ShowHybrisEnabled {get;set;} 
    public boolean ShowHybrisDiscount {get;set;} 
    Public Boolean isMultiProduct{get;set;}
    Public Integer multiProductCount{get;set;}
    Public String testalias{get;set;}
    Public String Product{get;set;}
    public boolean isUnkn { get; set; }
    // Constructor Call
    Set<String> originalvalues{get;set;}
    public String objectName = 'Product_Test__c';
    public String fieldName ='Send_discount_code__c';
    Public List<string> leftselected{get;set;}
    Public List<string> rightselected{get;set;}
    Set<string> leftvalues = new Set<string>();
    Set<string> rightvalues = new Set<string>();
    public B2C_PTP_ProductTestCreationExtension (ApexPages.StandardController stdController) {
        originalvalues = new Set<String>();
        leftselected = new List<String>();
        rightselected = new List<String>();
        Schema.SObjectType s = ((SObject)Type.forName(objectName).newInstance()).getSObjectType() ;
        Schema.DescribeSObjectResult r = s.getDescribe() ;
        Map<String,Schema.SObjectField> fields = r.fields.getMap() ;
        Schema.DescribeFieldResult fieldResult = fields.get(fieldName).getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            originalvalues.add(pickListVal.getValue()); 
        }
        productTest = (Product_Test__c)stdController.getRecord();
        displayMaxEnlistField = false;
        isClone= false;
        displayLookup= false;
        displayText = false;
       
        
        displayBusinessGroupSelection = false;
        displayBusinessGroupSelectionVar = false;
        displayInput= false;
        displayOutput = false;
        displayInviteText = false;
        displayVoucherText = false;
        displayVoucherRejectedText = false;
        displayManualLink = false;
        addMoreProduct = false; 
        this.controller = stdController;
        useGITab = false; 
        useProductTab = false;
        useEnlistmentTab = false;
        useReviewTab = false;
        disableGIT = false;
        displayPreviewBtn = false;
        mapRecordTypeNameToId = new map<String, Id>();
        listProductTestTypes = fetchProductTestTypes();
        listAvailableCountries = new List<SelectOption>();
        listDAPHOptions = new List<SelectOption>();
        userCountryList = new List<String>();
        mapCountryCodeToLocaleId =  fetchUserPublicGroup();
        disableAddQBtn = false;
        disableAddReviewBtn = false; 
        disableAddPrdtBtn = false; 
        listEnlistmentQuestions = new List<EnlistmentQuestionWrapper>();
        listReviewPlatform = new List<ReviewPlatformWrapper>();
        listMultiPrdt = new List<MultiProductWrapper>();
        removedIndex = new set<Integer>();
        removedIndex1 = new set<Integer>();
        removedIndex2 = new set<Integer>();
        setAddedQuestion = new set<Integer> ();
        setAddedReview = new set<Integer> ();  
        setAddedPrdt = new set<Integer> (); 
        
        isErrorOccured =  false;
        QuestionnaireTab = 'tab-scoped-5';
        closedStageAlert = false;
        ShowDisableForOtherLocale = false;
        ShowHybrisEnabled = false;
        ShowHybrisDiscount = false;
        isMultiProduct= false;
        multiProductCount = 0;
        isUnkn = false;
        strCommmunityPage = 'B2C_PTP_TestDetail';
        leftvalues.addAll(originalValues);
        //prepare an empty wrapper with other things
        
        productTestWrapperObj = new ProductTestWrapper(productTest, new List<Attachment>());
        
        if(productTest.Id != null){
            testalias = productTest.Id;
            
            List<Product_Test__c> listProductTest = [SELECT Id, Locale__r.SFDC_Language_ID__c,Hybris_Discount__c,Product_Business_Group__c,Product_Business_Group_Code__c,Hybris_Enabled__c,Locale__r.Hybris_Enabled__c,Locale__r.Country_Code__c,Product_Manual__c, Name,Status__c, Product_Country__c, Test_Start_Date__c, 
                                                     Test_End_Date__c,Disable_for_other_locale__c, Test_Description__c,Product_will_be_tested_in_days__c,Duration_In_Days__c, Product__c,Product__r.Name,Product__r.Business_Group_Code__c,Admin_use_product_ctn__c,
                                                     RecordTypeId, Product_Name__c, Product_Description__c, Product_Category__c,Product_Image__c,Product_Category_1__c,Product_Category_2__c,Product_Category_3__c,Product_Category_4__c,
                                                     Number_of_Products__c, Campaign_ID__c, Preview_Link__c,Product_Imge_URL__c,
                                                     Test_Process__c,Tester_Profile_Specification__c, Enlistment_Question_1__c, Enlistment_Question_2__c,
                                                     Enlistment_Question_3__c, Enlistment_Question_4__c, Enlistment_Question_5__c ,Platform_Name_1__c, 
                                                     Platform_Name_2__c, Platform_Name_3__c, Platform_Name_4__c, Platform_Name_5__c,Platform_Name_6__c,
                                                     Platform_Name_7__c,Platform_Name_8__c,Platform_Name_9__c,Platform_Name_10__c,AttachmentID__c,
                                                     Product_Review_links_for_retailers__c, Retailer_Review_Link_2__c, Retailer_Review_Link_3__c,
                                                     Retailer_Review_Link_4__c,Retailer_Review_Link_5__c,Retailer_Review_Link_6__c,
                                                     Retailer_Review_Link_7__c,Retailer_Review_Link_8__c,Retailer_Review_Link_9__c,
                                                     Retailer_Review_Link_10__c,Instruction__c,Test_Summary__c,Locale__c,
                                                     Answering_Options1__c,Answering_Options2__c,Answering_Options3__c,Answering_Options4__c,
                                                     Answering_Options5__c,Type_of_Question1__c,Type_of_Question2__c,Type_of_Question3__c,
                                                     Type_of_Question4__c,Type_of_Question5__c,Product_Detail_Page__c,Maximum_Number_of_Eligible_Enlistments__c,
                                                     Eligible_Answers_1__c,Eligible_Answers_2__c,Eligible_Answers_3__c,Eligible_Answers_4__c,Eligible_Answers_5__c,
                                                     Answering_Options6__c,Answering_Options7__c,Answering_Options8__c,Answering_Options9__c,Answering_Options10__c,
                                                     Eligible_Answers_6__c,Eligible_Answers_7__c,Eligible_Answers_8__c,Eligible_Answers_9__c,Eligible_Answers_10__c,
                                                     Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,PDLM_Return_Product__c,Do_you_want_to_send_vouchers__c,Send_Vouchers_to_Rejected_Users__c,
                                                     Type_of_Question6__c,Type_of_Question7__c,Type_of_Question8__c,Allow_More_PDLM_Question__c,Type_of_Question9__c,Type_of_Question10__c,Product_Test_Number__c,Test_Detail_Page_URL__c,
                                                     AttachmentID_1__c,AttachmentID_2__c,AttachmentID_3__c,AttachmentID_4__c,Campaign_ID_1__c,Campaign_ID_2__c,Campaign_ID_3__c,Campaign_ID_4__c,
                                                     Preview_Link_1__c,Preview_Link_2__c,Preview_Link_3__c,Preview_Link_4__c,Product_Image_1__c,Product_Image_2__c,Product_Image_3__c,Product_Image_4__c,
                                                     Product_Name_1__c,Product_Name_2__c,Product_Name_3__c,Product_Name_4__c,Product_Review_links_for_retailers_1__c,Product_Review_links_for_retailers_2__c,Product_Review_links_for_retailers_3__c,Product_Review_links_for_retailers_4__c, 
                                                     Send_Voucher_Retailer_link__c,Do_you_want_to_send_test_activation_mail__c,How_It_Works_Page_URL__c,No_Philips_Review__c,Test_Archive_Page_URL__c,Contact_Page_URL__c,FAQ_Page_URL__c,Registration_Page_URL__c,Locale__r.Loacle_ID__c,
                                                     Unknwon_PDLM_Product_CTN__c,Unknwon_PDLM_Product_CTN_1__c,Unknwon_PDLM_Product_CTN_2__c,Unknwon_PDLM_Product_CTN_3__c,Unknwon_PDLM_Product_CTN_4__c,Product2__c,Product3__c,Product4__c,Product5__c,
                                                     Product_Description_1__c,Product_Description_2__c,Product_Description_3__c,Product_Description_4__c,Product_Detail_Page_1__c,Product_Detail_Page_2__c,
                                                     Product_Detail_Page_3__c,Product_Detail_Page_4__c,Product_Manual_1__c,Product_Manual_2__c,Product_Manual_3__c,Product_Manual_4__c,Product_Manual_URL_1__c,
                                                     Product_Manual_URL_2__c,Product_Manual_URL_3__c,Product_Manual_URL_4__c,Product2__r.Name,Product3__r.Name,Product4__r.Name,Product5__r.Name,Terms_of_participation__c,Send_discount_code__c,
                                                     Retailer_Review_Link_2_1__c,Retailer_Review_Link_2_2__c,Retailer_Review_Link_2_3__c,Retailer_Review_Link_2_4__c,
                                                    Retailer_Review_Link_3_1__c,Retailer_Review_Link_3_2__c,Retailer_Review_Link_3_3__c,Retailer_Review_Link_3_4__c,
                                                    Retailer_Review_Link_4_1__c,Retailer_Review_Link_4_2__c,Retailer_Review_Link_4_3__c,Retailer_Review_Link_4_4__c,
                                                    Retailer_Review_Link_5_1__c,Retailer_Review_Link_5_2__c,Retailer_Review_Link_5_3__c,Retailer_Review_Link_5_4__c,
                                                     Retailer_Review_Link_6_1__c,Retailer_Review_Link_6_2__c,Retailer_Review_Link_6_3__c,Retailer_Review_Link_6_4__c,
                                                    Retailer_Review_Link_7_1__c,Retailer_Review_Link_7_2__c,Retailer_Review_Link_7_3__c,Retailer_Review_Link_7_4__c,
                                                    Retailer_Review_Link_8_1__c,Retailer_Review_Link_8_2__c,Retailer_Review_Link_8_3__c,Retailer_Review_Link_8_4__c,
                                                    Retailer_Review_Link_9_1__c,Retailer_Review_Link_9_2__c,Retailer_Review_Link_9_3__c,Retailer_Review_Link_9_4__c,
                                                    Retailer_Review_Link_10_1__c,Retailer_Review_Link_10_2__c,Retailer_Review_Link_10_3__c,Retailer_Review_Link_10_4__c
                                                     FROM Product_Test__c WHERE id=:productTest.Id Limit 1];
            
            RecordType  ptRecordType=   [SELECT Name FROM RecordType where id =: listProductTest[0].RecordTypeId Limit 1 ];  
            if(ptRecordType.Name == 'Unknown Products')
            {
                isUnkn = true;
            }
            unknownProdLocId=listProductTest[0].Locale__r.Loacle_ID__c;
            unknownProdCountryCode=listProductTest[0].Locale__r.Country_Code__c;
            if(listProductTest[0].Send_discount_code__c!='' && listProductTest[0].Send_discount_code__c!=null)
            {
                List<String> dicountvalues=listProductTest[0].Send_discount_code__c.split(';');
                rightvalues.addAll(dicountvalues);
                for(String str:leftvalues)
                {
                    if(rightvalues.contains(str))
                    {
                        leftvalues.remove(str);
                    }
                }
                if(!rightvalues.isEmpty())
                { 
                    displayVoucherText=true;
                    if(rightvalues.contains('For Product Purchase'))
                    {
                        disableAddPrdtBtn =true;
                    }
                    else
                    {
                        disableAddPrdtBtn =false;
                    }
                }
                else
                {
                    disableAddPrdtBtn =false;
                    displayVoucherText=false;
                }
            }
            else
            {
                leftvalues.addAll(originalValues);
            }         
            //Changes for US230541 : added eligible answers fields in query                                        
            if(!listProductTest.isEmpty() && listProductTest.size() > 0){
                
                list<locale__c> localCount=[select  id from locale__c where PTP_Enabled__C = true and Country_Code__c = :listProductTest[0].Locale__r.Country_Code__c ];
                if(localCount.size() > 1){
                    ShowDisableForOtherLocale = true;
                }
                //Added below lines to check number of product in test US334087 @Rahul Sharma
                if(listProductTest.size() > 0)
                {
                    if(isUnkn == true)
                    {
                            if(listProductTest[0].Unknwon_PDLM_Product_CTN__c != null)
                            multiProductCount += 1;
                        if(listProductTest[0].Unknwon_PDLM_Product_CTN_1__c != null)
                            multiProductCount += 1;
                        if(listProductTest[0].Unknwon_PDLM_Product_CTN_2__c != null)
                            multiProductCount += 1;
                        if(listProductTest[0].Unknwon_PDLM_Product_CTN_3__c != null)
                            multiProductCount += 1;
                        if(listProductTest[0].Unknwon_PDLM_Product_CTN_4__c != null)
                            multiProductCount += 1;
                    }
                    else
                    {
                        if(listProductTest[0].Product__r.Name != null)
                            multiProductCount += 1;
                        if(listProductTest[0].Product2__r.Name != null)
                            multiProductCount += 1;
                        if(listProductTest[0].Product3__r.Name != null)
                            multiProductCount += 1;
                        if(listProductTest[0].Product4__r.Name != null)
                            multiProductCount += 1;
                        if(listProductTest[0].Product5__r.Name!= null)
                            multiProductCount += 1;
                    }
                } 
                
                if(multiProductCount > 1)
                    isMultiProduct = true;      
                
                //Changes to show clone button only when click edit button from detail page US300931 @ Rahul Sharma
                String editClick= ApexPages.currentPage().getParameters().get('scontrolCaching');
                if(editClick != ' ' && editClick != null)
                {
                    isClone= true;
                }
                // productTestWrapperObj.productTestObj.PTP_T_C__c='Terms and conditions of participation';
                //Changes end here
                List<Attachment> listAttachments = [SELECT Body,BodyLength,ContentType,Description,Id,IsPrivate,Name,ParentId FROM Attachment 
                                                    WHERE ParentId =: listProductTest[0].Id];
                
                productTestWrapperObj = new ProductTestWrapper(listProductTest[0], listAttachments );
                unknownProductNameGI = productTestWrapperObj.productTestObj.Product_Name__c ;
                unknownProductCTN = productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN__c;
                unknownProductName = productTestWrapperObj.productTestObj.Product_Name__c;
                unknownProductBusinessGroup = productTestWrapperObj.productTestObj.Product_Business_Group__c;
                if(mapRecordTypeNameToId != null && mapRecordTypeNameToId.values().size() >0){
                    for(String strRT : mapRecordTypeNameToId.keySet()){
                        if(mapRecordTypeNameToId.get(strRT) == listProductTest[0].RecordTypeId){
                            strProductTestType = strRT;
                            if(strRT == 'Known Products' || strRT == 'Campaign Product'){
                                if(listProductTest[0].Product_Manual__c != null){
                                    displayManualLink = true;
                                }
                                if(listProductTest[0].Locale__r.Hybris_Enabled__c){
                                    ShowHybrisEnabled = true;
                                }
                                if(listProductTest[0].Hybris_Enabled__c && listProductTest[0].Locale__r.Hybris_Enabled__c){
                                    ShowHybrisDiscount = true;
                                }
                                
                            }
                            else{
                                ShowHybrisEnabled = false;
                                ShowHybrisDiscount = false;
                                QuestionnaireTab = 'tab-scoped-7';//Modified for the PDLM User stories: 227809 PDLM - Questionnaire batches
                            }
                        }
                    }
                }                      
                //Changes for US230541 : added eligible answers fields in constructor call
                listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,1,productTestWrapperObj.productTestObj.Type_of_Question1__c,productTestWrapperObj.productTestObj.Enlistment_Question_1__c,productTestWrapperObj.productTestObj.Answering_Options1__c,productTestWrapperObj.productTestObj.Eligible_Answers_1__c));
                listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,2,productTestWrapperObj.productTestObj.Type_of_Question2__c,productTestWrapperObj.productTestObj.Enlistment_Question_2__c,productTestWrapperObj.productTestObj.Answering_Options2__c,productTestWrapperObj.productTestObj.Eligible_Answers_2__c));
                listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,3,productTestWrapperObj.productTestObj.Type_of_Question3__c,productTestWrapperObj.productTestObj.Enlistment_Question_3__c,productTestWrapperObj.productTestObj.Answering_Options3__c,productTestWrapperObj.productTestObj.Eligible_Answers_3__c));
                if(listProductTest[0].Type_of_Question4__c != null || listProductTest[0].Enlistment_Question_4__c != null)
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,4,productTestWrapperObj.productTestObj.Type_of_Question4__c,productTestWrapperObj.productTestObj.Enlistment_Question_4__c,productTestWrapperObj.productTestObj.Answering_Options4__c,productTestWrapperObj.productTestObj.Eligible_Answers_4__c));
                if(listProductTest[0].Type_of_Question5__c != null || listProductTest[0].Enlistment_Question_5__c != null )
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,5,productTestWrapperObj.productTestObj.Type_of_Question5__c,productTestWrapperObj.productTestObj.Enlistment_Question_5__c,productTestWrapperObj.productTestObj.Answering_Options5__c,productTestWrapperObj.productTestObj.Eligible_Answers_5__c)); 
                if(listProductTest[0].Type_of_Question6__c != null || listProductTest[0].Enlistment_Question_6__c != null )
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,6,productTestWrapperObj.productTestObj.Type_of_Question6__c,productTestWrapperObj.productTestObj.Enlistment_Question_6__c,productTestWrapperObj.productTestObj.Answering_Options6__c,productTestWrapperObj.productTestObj.Eligible_Answers_6__c)); 
                if(listProductTest[0].Type_of_Question7__c != null || listProductTest[0].Enlistment_Question_7__c != null )
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,7,productTestWrapperObj.productTestObj.Type_of_Question7__c,productTestWrapperObj.productTestObj.Enlistment_Question_7__c,productTestWrapperObj.productTestObj.Answering_Options7__c,productTestWrapperObj.productTestObj.Eligible_Answers_7__c)); 
                if(listProductTest[0].Type_of_Question8__c != null || listProductTest[0].Enlistment_Question_8__c != null )
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,8,productTestWrapperObj.productTestObj.Type_of_Question8__c,productTestWrapperObj.productTestObj.Enlistment_Question_8__c,productTestWrapperObj.productTestObj.Answering_Options8__c,productTestWrapperObj.productTestObj.Eligible_Answers_8__c)); 
                if(listProductTest[0].Type_of_Question9__c != null || listProductTest[0].Enlistment_Question_9__c != null )
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,9,productTestWrapperObj.productTestObj.Type_of_Question9__c,productTestWrapperObj.productTestObj.Enlistment_Question_9__c,productTestWrapperObj.productTestObj.Answering_Options9__c,productTestWrapperObj.productTestObj.Eligible_Answers_9__c)); 
                if(listProductTest[0].Type_of_Question10__c != null || listProductTest[0].Enlistment_Question_10__c != null )
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,10,productTestWrapperObj.productTestObj.Type_of_Question10__c,productTestWrapperObj.productTestObj.Enlistment_Question_10__c,productTestWrapperObj.productTestObj.Answering_Options10__c,productTestWrapperObj.productTestObj.Eligible_Answers_10__c)); 
                if(listEnlistmentQuestions.size() >= 10)
                    disableAddQBtn = true;     
                if(listProductTest[0].No_Philips_Review__c == false ){
                    //  reviewPlatform.ReviewName;
                    productTestWrapperObj.productTestObj.Platform_Name_1__c = 'Philips';
                    productTestWrapperObj.productTestObj.Product_Review_links_for_retailers__c = productTestWrapperObj.productTestObj.Preview_Link__c;
                    productTestWrapperObj.productTestObj.Product_Review_links_for_retailers_1__c = productTestWrapperObj.productTestObj.Preview_Link_1__c;
                    productTestWrapperObj.productTestObj.Product_Review_links_for_retailers_2__c = productTestWrapperObj.productTestObj.Preview_Link_2__c;
                    productTestWrapperObj.productTestObj.Product_Review_links_for_retailers_3__c = productTestWrapperObj.productTestObj.Preview_Link_3__c;
                    productTestWrapperObj.productTestObj.Product_Review_links_for_retailers_4__c = productTestWrapperObj.productTestObj.Preview_Link_4__c;                    
                }
                if(listProductTest[0].No_Philips_Review__c == false)
                    listReviewPlatform.add(new ReviewPlatformWrapper(1,productTestWrapperObj.productTestObj.Platform_Name_1__c,productTestWrapperObj.productTestObj.Product_Review_links_for_retailers__c));
                else if(listProductTest[0].Platform_Name_1__c != null || listProductTest[0].Product_Review_links_for_retailers__c!= null)
                    listReviewPlatform.add(new ReviewPlatformWrapper(1,productTestWrapperObj.productTestObj.Platform_Name_1__c,productTestWrapperObj.productTestObj.Product_Review_links_for_retailers__c));
               
                if(listProductTest[0].Platform_Name_2__c != null || listProductTest[0].Retailer_Review_Link_2__c!= null){
                    listReviewPlatform.add(new ReviewPlatformWrapper(2,productTestWrapperObj.productTestObj.Platform_Name_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2_4__c)); // sayali 
                }
                if(listProductTest[0].Platform_Name_3__c != null || listProductTest[0].Retailer_Review_Link_3__c!= null){
                    listReviewPlatform.add(new ReviewPlatformWrapper(3,productTestWrapperObj.productTestObj.Platform_Name_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_3_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_3_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_3_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4_4__c)); // sayali 
                    }
                if(listProductTest[0].Platform_Name_4__c != null || listProductTest[0].Retailer_Review_Link_4__c!= null){
                    listReviewPlatform.add(new ReviewPlatformWrapper(4,productTestWrapperObj.productTestObj.Platform_Name_4__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4_4__c)); // sayali 
                    }
                if(listProductTest[0].Platform_Name_5__c != null || listProductTest[0].Retailer_Review_Link_5__c!= null){
                    listReviewPlatform.add(new ReviewPlatformWrapper(5,productTestWrapperObj.productTestObj.Platform_Name_5__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_5__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_5_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_5_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_5_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_5_4__c)); // sayali 
                    }
                if(listProductTest[0].Platform_Name_6__c != null || listProductTest[0].Retailer_Review_Link_6__c!= null){
                    listReviewPlatform.add(new ReviewPlatformWrapper(6,productTestWrapperObj.productTestObj.Platform_Name_6__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_6__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_6_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_6_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_6_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_6_4__c)); // sayali US 1340124
                }                   
                if(listProductTest[0].Platform_Name_7__c != null || listProductTest[0].Retailer_Review_Link_7__c!= null){
                    listReviewPlatform.add(new ReviewPlatformWrapper(7,productTestWrapperObj.productTestObj.Platform_Name_7__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_7__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_7_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_7_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_7_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_7_4__c)); // sayali US 1340124
                    }
                if(listProductTest[0].Platform_Name_8__c != null || listProductTest[0].Retailer_Review_Link_8__c!= null){
                    listReviewPlatform.add(new ReviewPlatformWrapper(8,productTestWrapperObj.productTestObj.Platform_Name_8__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_8__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_8_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_8_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_8_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_8_4__c)); // sayali US 1340124
                    }
                if(listProductTest[0].Platform_Name_9__c != null || listProductTest[0].Retailer_Review_Link_9__c!= null){
                    //listReviewPlatform.add(new ReviewPlatformWrapper(9,productTestWrapperObj.productTestObj.Platform_Name_9__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c)); 
                    listReviewPlatform.add(new ReviewPlatformWrapper(9,productTestWrapperObj.productTestObj.Platform_Name_9__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9_4__c)); // sayali US 1340124
                    }
                if(listProductTest[0].Platform_Name_10__c != null || listProductTest[0].Retailer_Review_Link_10__c!= null){
                    //listReviewPlatform.add(new ReviewPlatformWrapper(10,productTestWrapperObj.productTestObj.Platform_Name_10__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c)); 
                    listReviewPlatform.add(new ReviewPlatformWrapper(10,productTestWrapperObj.productTestObj.Platform_Name_10__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10_4__c)); // sayali US 1340124
                    }
                if(listReviewPlatform.size() >= 10)
                    disableAddReviewBtn = true;  
                //Changes done to add product details in constructor to display on load US300931 and 334081 @Rahul Sharma
                //Add Products To Wrapper
                if(listProductTest[0].Product_Name_1__c != null || listProductTest[0].Product2__c!= null)
                    listMultiPrdt.add(new MultiProductWrapper(1,productTestWrapperObj.productTestObj.Product_Name_1__c,productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_1__c,productTestWrapperObj.productTestObj.Campaign_ID_1__c,productTestWrapperObj.productTestObj.Preview_Link_1__c,productTestWrapperObj.productTestObj.Product_Image_1__c,productTestWrapperObj.productTestObj.Product2__c,productTestWrapperObj.productTestObj.Product_Manual_1__c,productTestWrapperObj.productTestObj.Product_Description_1__c,productTestWrapperObj.productTestObj.Product_Detail_Page_1__c,productTestWrapperObj.productTestObj.Product_Category_1__c));
                if(listProductTest[0].Product_Name_2__c != null || listProductTest[0].Product3__c!= null)
                    listMultiPrdt.add(new MultiProductWrapper(2,productTestWrapperObj.productTestObj.Product_Name_2__c,productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_2__c,productTestWrapperObj.productTestObj.Campaign_ID_2__c,productTestWrapperObj.productTestObj.Preview_Link_2__c,productTestWrapperObj.productTestObj.Product_Image_2__c,productTestWrapperObj.productTestObj.Product3__c,productTestWrapperObj.productTestObj.Product_Manual_2__c,productTestWrapperObj.productTestObj.Product_Description_2__c,productTestWrapperObj.productTestObj.Product_Detail_Page_2__c,productTestWrapperObj.productTestObj.Product_Category_2__c));
                if(listProductTest[0].Product_Name_3__c != null || listProductTest[0].Product4__c!= null)
                    listMultiPrdt.add(new MultiProductWrapper(3,productTestWrapperObj.productTestObj.Product_Name_3__c,productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_3__c,productTestWrapperObj.productTestObj.Campaign_ID_3__c,productTestWrapperObj.productTestObj.Preview_Link_3__c,productTestWrapperObj.productTestObj.Product_Image_3__c,productTestWrapperObj.productTestObj.Product4__c,productTestWrapperObj.productTestObj.Product_Manual_3__c,productTestWrapperObj.productTestObj.Product_Description_3__c,productTestWrapperObj.productTestObj.Product_Detail_Page_3__c,productTestWrapperObj.productTestObj.Product_Category_3__c));
                if(listProductTest[0].Product_Name_4__c != null || listProductTest[0].Product5__c!= null)
                    listMultiPrdt.add(new MultiProductWrapper(4,productTestWrapperObj.productTestObj.Product_Name_4__c,productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_4__c,productTestWrapperObj.productTestObj.Campaign_ID_4__c,productTestWrapperObj.productTestObj.Preview_Link_4__c,productTestWrapperObj.productTestObj.Product_Image_4__c,productTestWrapperObj.productTestObj.Product5__c,productTestWrapperObj.productTestObj.Product_Manual_4__c,productTestWrapperObj.productTestObj.Product_Description_4__c,productTestWrapperObj.productTestObj.Product_Detail_Page_4__c,productTestWrapperObj.productTestObj.Product_Category_4__c));
                      
                if(listMultiPrdt.size() >= 4 || productTestWrapperObj.productTestObj.Status__c !='Draft')
                    disableAddPrdtBtn = true;  
                
                if(listMultiPrdt.size() > 0)
                    addMoreProduct = true;  
                //Changes end here US300931 and 334081 @Rahul Sharma                           
                strSelectedCountry = unknownProdLocId;
                strBusinessGroup = listProductTest[0].Product_Business_Group__c;
                displayPreviewBtn = true;                    
            } 
             if(ptRecordType.Name == 'Unknown Products'){
        displayBusinessGroupSelectionVar= B2C_PTP_unknownProductTest.DisplayBusinessGroupField(mapCountryCodeToLocaleId,userCountryList,userCountrySet,
                                                                                                strSelectedCountry);
        }
        }
       
            isdisplayProductFields(); 
        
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
        
        if(prdtTst.size() > 0)
        {
            options.add(new SelectOption('--None--','--None--'));
            if(strProductTestType == 'Unknown Products')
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
    /**
* @description : This is a wrapper class that holds details about Product_Test__c record and Attachments records
* @
*/
    
    /*
* Description : Multiple product set up in Creation Page
Multiple product set up - Creation Page (Known/Private Mode)
* User Story  : US300931 and 334081
* Modified By : Rahul Sharma
*/
    public class ProductTestWrapper{
        public Product_Test__c productTestObj { get; set; }
        public Attachment termsAndCondition { get; set; }
        public Attachment manualAttachment { get; set; }
        public Attachment productImage { get; set; }
        //Changes done to handle multiple product image and manual US300931 and 334081 @ Rahul Sharma
        public Attachment productImage1 { get; set; }
        public Attachment productImage2 { get; set; }
        public Attachment productImage3 { get; set; }
        public Attachment productImage4 { get; set; }
        public Attachment manualAttachment1 { get; set; }
        public Attachment manualAttachment2 { get; set; }
        public Attachment manualAttachment3 { get; set; }
        public Attachment manualAttachment4 { get; set; }
        
        public ProductTestWrapper(Product_Test__c productTestRecord,List<Attachment> listAttachments){
            termsAndCondition = new attachment();
            manualAttachment = new attachment();
            productImage = new attachment();
            productImage1 = new attachment();
            productImage2 = new attachment();
            productImage3 = new attachment();
            productImage4 = new attachment();
            manualAttachment1 = new attachment();
            manualAttachment2 = new attachment();
            manualAttachment3 = new attachment();
            manualAttachment4 = new attachment();
            this.productTestObj = productTestRecord;
            
            if(this.productTestObj.Id == null){
                this.productTestObj.Test_Start_Date__c = system.today();
                this.productTestObj.Test_End_Date__c = system.today();
                this.productTestObj.Duration_In_Days__c = 0;
                this.productTestObj.Product_will_be_tested_in_days__c = 0;
                this.productTestObj.Status__c = 'Draft';
            }
            if(listAttachments != null && !listAttachments.isEmpty()){
                for(Attachment attachObj : listAttachments){
                    
                    if(attachObj.Description != null && attachObj.Description.contains('Terms and Conditions')){
                        termsAndCondition = attachObj;
                        
                    }
                    if(attachObj.Description != null && attachObj.Description.equals('Manual')){
                        manualAttachment = attachObj;
                    }
                    if(attachObj.Description != null && attachObj.Description.equals('Manual 1')){
                        manualAttachment1 = attachObj;
                    }
                    if(attachObj.Description != null && attachObj.Description.equals('Manual 2')){
                        manualAttachment2 = attachObj;
                    }
                    if(attachObj.Description != null && attachObj.Description.equals('Manual 3')){
                        manualAttachment3 = attachObj;
                    }
                    if(attachObj.Description != null && attachObj.Description.equals('Manual 4')){
                        manualAttachment4 = attachObj;
                    }
                    if(attachObj.Description != null && attachObj.Description.equals('Product Image')){
                        productImage = attachObj;
                    }
                    if(attachObj.Description != null && attachObj.Description.equals('Product Image 1')){
                        productImage1 = attachObj;
                    }
                    if(attachObj.Description != null && attachObj.Description.equals('Product Image 2')){
                        productImage2 = attachObj;
                    }
                    if(attachObj.Description != null && attachObj.Description.equals('Product Image 3')){
                        productImage3 = attachObj;
                    }
                    if(attachObj.Description != null && attachObj.Description.equals('Product Image 4')){
                        productImage4 = attachObj;
                    }
                    //Changes end here US300931 and 334081 @ Rahul Sharma
                }
            }           
        }
    } 
    
    /**
* @description : This is a wrapper class that holds details about Enlistment Questions. 
*              : Variables are questionNumber ,rows ,enlistmentQuestion , typeOfQuestion and answeringOptions
* 
*/
    
    public class EnlistmentQuestionWrapper{
        public Integer questionNumber { get; set; }
        Public Boolean rows{get;set;}
        public String enlistmentQuestion {get; set;}
        public String typeOfQuestion {get; set;}
        public String answeringOptions {get; set;}
        public String eligibleAnswers {get;set;}
        
        
        public EnlistmentQuestionWrapper(Boolean visiblerow ,Integer qNum,String typeqstr, String qStr,String ansStr,String eligibleAnswers){
            rows = visiblerow;
            this.questionNumber = qNum;
            this.enlistmentQuestion = qStr;
            this.typeOfQuestion = typeqstr;
            this.answeringOptions = ansStr;
            this.eligibleAnswers = eligibleAnswers;
            
            if(this.answeringOptions != null){
                this.rows = true; 
            }
            if(this.eligibleAnswers != null){
                this.rows = true; 
            }
        }
    }
    
    /**
* @description : This method is responsible for displaying rows on visualforce page , based on Type of Question.
* @return      : variable rows as true or false
*/
    
    public void AnsweringOptionVisible()
    {
        try
        {
            for(EnlistmentQuestionWrapper quest : listEnlistmentQuestions)
            {
                if(quest.typeOfQuestion=='Multiple Response' || quest.typeOfQuestion=='Multiple Choice' )
                    
                {
                    quest.rows=true;
                }
                else
                {
                    quest.rows=false; 
                    quest.answeringOptions = '';
                    quest.eligibleAnswers= '';
                }
            }
            
        }
        Catch(Exception e)
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
            
        }
    }
    
    /**
* @description : This method is responsible to get Picklist values for Type of Questions.
* @return      : Returns the list of Question options.
*/
    
    public List<SelectOption> getQuestionOptions() {
        List<SelectOption> QuestOptions = new List<SelectOption>();
        QuestOptions.add(new SelectOption('--None--','--None--'));
        QuestOptions.add(new SelectOption('Open-Ended','Open-Ended'));
        QuestOptions.add(new SelectOption('Multiple Choice','Multiple Choice'));
        QuestOptions.add(new SelectOption('Multiple Response','Multiple Response'));
        
        return QuestOptions;
    }
    
    /**
* @description : This method is responsible for Add Row functionality on Visualforce page to Add Enlistment Questions.
* 
*/
    
    public void addEnlistmentQuestion(){
        if(productTestWrapperObj != null){ 
            Integer totalDisplayedQ = listEnlistmentQuestions.size();
            setAddedQuestion = new set<Integer>();
            if(totalDisplayedQ < 10){
                for(EnlistmentQuestionWrapper enlistWrap : listEnlistmentQuestions){
                    setAddedQuestion.add(enlistWrap.questionNumber);                
                }
                
                if(!setAddedQuestion.contains(5)){
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,5,productTestWrapperObj.productTestObj.Type_of_Question5__c,productTestWrapperObj.productTestObj.Enlistment_Question_5__c,productTestWrapperObj.productTestObj.Answering_Options5__c,productTestWrapperObj.productTestObj.Eligible_Answers_5__c));
                }
                
                else if(!setAddedQuestion.contains(4)){
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,4,productTestWrapperObj.productTestObj.Type_of_Question4__c,productTestWrapperObj.productTestObj.Enlistment_Question_4__c,productTestWrapperObj.productTestObj.Answering_Options4__c,productTestWrapperObj.productTestObj.Eligible_Answers_4__c));
                }
                else if(!setAddedQuestion.contains(6)){
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,6,productTestWrapperObj.productTestObj.Type_of_Question6__c,productTestWrapperObj.productTestObj.Enlistment_Question_6__c,productTestWrapperObj.productTestObj.Answering_Options6__c,productTestWrapperObj.productTestObj.Eligible_Answers_6__c));
                }
                else if(!setAddedQuestion.contains(7)){
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,7,productTestWrapperObj.productTestObj.Type_of_Question7__c,productTestWrapperObj.productTestObj.Enlistment_Question_7__c,productTestWrapperObj.productTestObj.Answering_Options7__c,productTestWrapperObj.productTestObj.Eligible_Answers_7__c));
                }
                else if(!setAddedQuestion.contains(8)){
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,8,productTestWrapperObj.productTestObj.Type_of_Question8__c,productTestWrapperObj.productTestObj.Enlistment_Question_8__c,productTestWrapperObj.productTestObj.Answering_Options8__c,productTestWrapperObj.productTestObj.Eligible_Answers_8__c));
                }
                else if(!setAddedQuestion.contains(9)){
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,9,productTestWrapperObj.productTestObj.Type_of_Question9__c,productTestWrapperObj.productTestObj.Enlistment_Question_9__c,productTestWrapperObj.productTestObj.Answering_Options9__c,productTestWrapperObj.productTestObj.Eligible_Answers_9__c));
                }
                else if(!setAddedQuestion.contains(10)){
                    listEnlistmentQuestions.add(new EnlistmentQuestionWrapper(False,10,productTestWrapperObj.productTestObj.Type_of_Question10__c,productTestWrapperObj.productTestObj.Enlistment_Question_10__c,productTestWrapperObj.productTestObj.Answering_Options10__c,productTestWrapperObj.productTestObj.Eligible_Answers_10__c));
                }
                if(listEnlistmentQuestions.size() == 10){
                    disableAddQBtn = true;
                }       
            }
        }
    }
    
    /**
* @description : This method is responsible for Remove Row functionality on Visualforce page to Remove Enlistment Questions.
*
*/
    
    public void removeEnlistmentQuestion(){
        if(listEnlistmentQuestions != null && listEnlistmentQuestions.size() > 0){
            for(Integer i=0;i < listEnlistmentQuestions.size(); i++){
                if(delRowIndex == listEnlistmentQuestions[i].questionNumber){
                    removedIndex.add(delRowIndex);
                    listEnlistmentQuestions[i].enlistmentQuestion = ' ';
                    listEnlistmentQuestions[i].typeOfQuestion = ' ';
                    listEnlistmentQuestions[i].answeringOptions = ' ';
                    listEnlistmentQuestions[i].eligibleAnswers = ' ';
                    listEnlistmentQuestions.remove(i);                    
                    if(listEnlistmentQuestions.size() < 10)
                        disableAddQBtn = false;
                }
            }
        }
    }
    
    /**
* @description : This is a wrapper class thatthat holds details about Review URLs. 
*              : Variables are ReviewNumber ,ReviewName  and ReviewURL
*/
    
    public class ReviewPlatformWrapper{
        public Integer ReviewNumber { get; set; }
        public String ReviewName {get; set;}
        public String ReviewURL {get; set;}
         public String ReviewPlatformURLPrd2 {get; set;}
         public String ReviewPlatformURLPrd3 {get; set;}
         public String ReviewPlatformURLPrd4 {get; set;}
         public String ReviewPlatformURLPrd5 {get; set;}
        
        public ReviewPlatformWrapper(Integer rNum, String rStr, String rurl){
            this.ReviewNumber = rNum;
            this.ReviewName = rStr;
            this.ReviewURL = rurl;
        }
         public ReviewPlatformWrapper(Integer rNum, String rStr, String rurl, String ReviewPlatformURLPrd2, String ReviewPlatformURLPrd3, String ReviewPlatformURLPrd4,String ReviewPlatformURLPrd5 ){
            this.ReviewNumber = rNum;
            this.ReviewName = rStr;
            this.ReviewURL = rurl;
             this.ReviewPlatformURLPrd2= ReviewPlatformURLPrd2;
             this.ReviewPlatformURLPrd3= ReviewPlatformURLPrd3;
             this.ReviewPlatformURLPrd4= ReviewPlatformURLPrd4;
             this.ReviewPlatformURLPrd5= ReviewPlatformURLPrd5;
             
        }
    }
    
    /**
* @description : This method is responsible for Add Row functionality on Visualforce page to Add Review URLs.
*/
    
    public void addReviewPlatform(){
        if(productTestWrapperObj != null){ 
            Integer totalDisplayedReview = listReviewPlatform.size();
            setAddedReview = new set<Integer>();
            if(totalDisplayedReview < 10){
                
                for(ReviewPlatformWrapper reviewWrap : listReviewPlatform){
                    setAddedReview.add(reviewWrap.ReviewNumber);    
                }
                if(!setAddedReview.contains(1) && productTestWrapperObj.productTestObj.No_Philips_Review__c == false){
                    listReviewPlatform.add(new ReviewPlatformWrapper(1,productTestWrapperObj.productTestObj.Platform_Name_1__c,productTestWrapperObj.productTestObj.Product_Review_links_for_retailers__c));
                }
                else if(!setAddedReview.contains(2)){
                    //listReviewPlatform.add(new ReviewPlatformWrapper(2,productTestWrapperObj.productTestObj.Platform_Name_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c));
                    listReviewPlatform.add(new ReviewPlatformWrapper(2,productTestWrapperObj.productTestObj.Platform_Name_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_2_4__c)); // sayali 
                    
                }
                else if(!setAddedReview.contains(3)){
                    listReviewPlatform.add(new ReviewPlatformWrapper(3,productTestWrapperObj.productTestObj.Platform_Name_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_3_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_3_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_3_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_3_4__c)); // sayali 
                }
                else if(!setAddedReview.contains(4)){
                    listReviewPlatform.add(new ReviewPlatformWrapper(4,productTestWrapperObj.productTestObj.Platform_Name_4__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_4_4__c)); // sayali 
                }
                else if(!setAddedReview.contains(5)){
                    listReviewPlatform.add(new ReviewPlatformWrapper(5,productTestWrapperObj.productTestObj.Platform_Name_5__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_5__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_5_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_5_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_5_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_5_4__c)); // sayali 
                }
                else if(!setAddedReview.contains(6)){
                   listReviewPlatform.add(new ReviewPlatformWrapper(6,productTestWrapperObj.productTestObj.Platform_Name_6__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_6__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_6_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_6_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_6_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_6_4__c)); // sayali US 1340124
                }
                else if(!setAddedReview.contains(7)){
                  listReviewPlatform.add(new ReviewPlatformWrapper(7,productTestWrapperObj.productTestObj.Platform_Name_7__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_7__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_7_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_7_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_7_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_7_4__c)); // sayali US 1340124
                }
                else if(!setAddedReview.contains(8)){
                    listReviewPlatform.add(new ReviewPlatformWrapper(8,productTestWrapperObj.productTestObj.Platform_Name_8__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_8__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_8_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_8_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_8_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_8_4__c)); // sayali US 1340124
                }
                else if(!setAddedReview.contains(9)){
                   listReviewPlatform.add(new ReviewPlatformWrapper(9,productTestWrapperObj.productTestObj.Platform_Name_9__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_9_4__c)); // sayali US 1340124
                }
                else if(!setAddedReview.contains(10)){
                    listReviewPlatform.add(new ReviewPlatformWrapper(10,productTestWrapperObj.productTestObj.Platform_Name_10__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10_2__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10_3__c,productTestWrapperObj.productTestObj.Retailer_Review_Link_10_4__c)); // sayali US 1340124
                }
                if(listReviewPlatform.size() == 9 && productTestWrapperObj.productTestObj.No_Philips_Review__c == true){
                    disableAddReviewBtn = true;
                }
                else if(listReviewPlatform.size() == 10 && productTestWrapperObj.productTestObj.No_Philips_Review__c == false){
                    disableAddReviewBtn = true;
                }      
            }
        }
    }
    
    /**
* @description :  This method is responsible for Remove Row functionality on Visualforce page to Remove Review URLs.
*/
    
    public void removeReviewPlatform(){
        if(listReviewPlatform != null && listReviewPlatform.size() > 0){
            for(Integer i=0;i < listReviewPlatform.size(); i++){
                if(delRowIndex1 == listReviewPlatform[i].ReviewNumber){
                    removedIndex1.add(delRowIndex1);
                    listReviewPlatform[i].ReviewName = ' ';
                    listReviewPlatform[i].ReviewURL = ' ';
                    // Start US 1340124
                    listReviewPlatform[i].ReviewPlatformURLPrd2 = ' ';
                    listReviewPlatform[i].ReviewPlatformURLPrd3 = ' ';
                    listReviewPlatform[i].ReviewPlatformURLPrd4 = ' ';
                    listReviewPlatform[i].ReviewPlatformURLPrd5 = ' ';
                    // End US 1340124
                    listReviewPlatform.remove(i);                    
                    if(listReviewPlatform.size() < 10)
                        disableAddReviewBtn = false;
                }
            }
        }
    }
    
    
    /**
* @description : This method is responsible to Fetch the record types in a picklist
* @return      : Returns the list of Product test record types.
*/ 
    
    private List<SelectOption> fetchProductTestTypes(){
        List<SelectOption> productTestTypes = new List<SelectOption>();
        
        Schema.DescribeSObjectResult ptdescribeResult = Product_Test__c.SObjectType.getDescribe();
        List<Schema.RecordTypeInfo> listRTInfo = ptdescribeResult.getRecordTypeInfos();
        
        if(listRTInfo != null && !listRTInfo.isEmpty()){
            productTestTypes.add(new SelectOption('--None--','--None--'));
            for(Schema.RecordTypeInfo obj : listRTInfo){
                //Changing record type name with custom label @ Rahul Sharma and Modified for the PDLM User stories: 227809 PDLM - Questionnaire batches
                if(String.ValueOf(obj.Name) != System.Label.B2C_PTP_PTRecordTypeName){
                    if(String.ValueOf(obj.Name) == 'Unknown Products'){
                        productTestTypes.add(new SelectOption(String.ValueOf(obj.Name),'Unknown/PDLM Test'));
                        
                    }
                    else if(String.ValueOf(obj.Name) == 'Campaign Product'){
                        productTestTypes.add(new SelectOption(String.ValueOf(obj.Name),'Private Mode Test'));
                        
                    }
                    else if(String.ValueOf(obj.Name) == 'Known Products'){
                        productTestTypes.add(new SelectOption(String.ValueOf(obj.Name),'Known Product Test'));
                    }
                    else{
                        productTestTypes.add(new SelectOption(String.ValueOf(obj.Name),String.ValueOf(obj.Name))); 
                    }
                    if(!mapRecordTypeNameToId.containsKey(String.ValueOf(obj.Name))){
                        mapRecordTypeNameToId.put(String.ValueOf(obj.Name),obj.RecordTypeId);
                    }
                }
            }
        }
        return productTestTypes; 
    }
    
    /**
* @description : This method is responsible to display list of fields on visualforce page based on Record type selection.
*/
    
    private void isdisplayProductFields(){
        if(strProductTestType == 'Known Products'){
            displayLookup = true;
            displayText = false;
            displayBusinessGroupSelection = false;
            // Changes made as per @US210706 - Product Tester - Learn more about this product
            displayInput = false;
            displayOutput = true;
            displayMaxEnlistField = true;
            
        }
        if(strProductTestType == 'Campaign Product'){
            displayLookup = true;
            displayText = false;
            displayBusinessGroupSelection = false;
            // Changes made as per @US210706 - Product Tester - Learn more about this product
            displayInput = false;
            displayOutput = true;
            displayMaxEnlistField = false;
            
        }
        if(strProductTestType == 'Unknown Products'){
            displayText = true;
            displayLookup = false;
           //if(unknownProductBusinessGroup != null && unknownProductBusinessGroup !=''){
                if(displayBusinessGroupSelectionVar){
                displayBusinessGroupSelection = true;
            }else{
                displayBusinessGroupSelection = false;
            }
            // Changes made as per @US210706 - Product Tester - Learn more about this product
            displayInput = true;
            displayOutput = false;
            displayMaxEnlistField = true;
            
        }
        if(strProductTestType == '--None--'){
            displayLookup = false;
            displayText = false;
            displayBusinessGroupSelection = false;
            // Changes made as per @US210706 - Product Tester - Learn more about this product
            displayInput = false;
            displayOutput = false;
            displayMaxEnlistField = false;
            
        }
        
    }
    
    
    /**
* @description : This method is responsible to display list of fields and setting the values of fields on visualforce page based on Record type change.
*/
    //  Modified for the PDLM User stories: 227809 PDLM - Questionnaire batches
    public pageReference onchangeProductType(){
        isdisplayProductFields();
        if(strProductTestType == 'Unknown Products'){
            displayBusinessGroupSelectionVar= B2C_PTP_unknownProductTest.DisplayBusinessGroupField(mapCountryCodeToLocaleId,userCountryList,userCountrySet,
                                                                                                strSelectedCountry);
            isdisplayProductFields();
        }
        
        
        
        if(strProductTestType == 'Unknown Products'){
            unknownProductNameGI = '';
            unknownProductCTN = '';
            productTestWrapperObj.productTestObj.Hybris_Enabled__c= false;
            productTestWrapperObj.productTestObj.Hybris_Discount__c= null;
            // Changes made as per @US210706 - Product Tester - Learn more about this product
            productTestWrapperObj.productTestObj.Product_Detail_Page__c = null;
            
        }
        if(strProductTestType == 'known Products' || strProductTestType == 'Campaign Product'){
            productTestWrapperObj.productTestObj.Product__c = null;
            
        }
        
        // Changes made as per @US210706 - Product Tester - Learn more about this product
        if((strProductTestType == 'known Products' || strProductTestType == 'Campaign Product') && productTestWrapperObj.productTestObj.Product__c == null){
            productTestWrapperObj.productTestObj.Product_Detail_Page__c = null;
        }
        
        
        if(strProductTestType != '--None--'){
            string recTypeId = mapRecordTypeNameToId.get(strProductTestType);
            productTestWrapperObj.productTestObj.recordtypeId = recTypeId;
            
            productTestWrapperObj.productTestObj.Status__c = 'Draft';
        }
        return null;
    }
   
    // Changes made as per @US374035 - Show & Hide Hybris discount
    public pageReference onchangeHybris(){
        //ShowHybrisDiscount = true;
        if(productTestWrapperObj.productTestObj.Hybris_Enabled__c){
            ShowHybrisDiscount = true;
        }
        else{
            productTestWrapperObj.productTestObj.Hybris_Discount__c = null;
            ShowHybrisDiscount = false;
            
        }
        return null;
    }
    /**
* @description : This method is responsible to calculate Number of days between test start date and test end date.
* Displays errors if Start date is greater than end date.
*/
    
    public void calculateDuration(){
        
        if(productTestWrapperObj != null && productTestWrapperObj.productTestObj.Test_Start_Date__c != null
           && productTestWrapperObj.productTestObj.Test_End_Date__c != null){             
               if(productTestWrapperObj.productTestObj.Test_End_Date__c < productTestWrapperObj.productTestObj.Test_Start_Date__c ){
                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'You are not allowed to select past date in End date.' )); 
                   productTestWrapperObj.productTestObj.Duration_In_Days__c = 0;                              
               }
               else
                   productTestWrapperObj.productTestObj.Duration_In_Days__c = productTestWrapperObj.productTestObj.Test_Start_Date__c.daysBetween(productTestWrapperObj.productTestObj.Test_End_Date__c);            
           }
    }
    
    
    /**
* @description : This method is responsible to clone the product test records.
*                and to return the user to cloned record. 
*            US300931 @ Rahul Sharma
*/
    
    public pageReference cloneProductTest(){
        try
        {
            String productTestId = ApexPages.currentPage().getParameters().get('id');
            Product_Test__c productTest = [SELECT Id, Locale__r.SFDC_Language_ID__c,Locale__r.Country_Code__c,Product_Manual__c, Name,Status__c, Product_Country__c, Test_Start_Date__c, 
                                           Test_End_Date__c, Test_Description__c,Product_will_be_tested_in_days__c,Duration_In_Days__c, Product__c,
                                           RecordTypeId, Product_Name__c, Product_Description__c, Product_Category__c,Product_Image__c,
                                           Number_of_Products__c, Campaign_ID__c, Preview_Link__c,Product_Imge_URL__c,
                                           Test_Process__c,Tester_Profile_Specification__c, Enlistment_Question_1__c, Enlistment_Question_2__c,
                                           Enlistment_Question_3__c, Enlistment_Question_4__c, Enlistment_Question_5__c ,Platform_Name_1__c, 
                                           Platform_Name_2__c, Platform_Name_3__c, Platform_Name_4__c,Platform_Name_5__c,Platform_Name_6__c,
                                           Platform_Name_7__c,Platform_Name_8__c,Platform_Name_9__c,Platform_Name_10__c,AttachmentID__c,
                                           Product_Review_links_for_retailers__c, Retailer_Review_Link_2__c, Retailer_Review_Link_3__c,
                                           Retailer_Review_Link_4__c,Retailer_Review_Link_5__c,Retailer_Review_Link_6__c,Retailer_Review_Link_7__c,
                                           Retailer_Review_Link_8__c,Retailer_Review_Link_9__c,Retailer_Review_Link_10__c,Instruction__c,Test_Summary__c,Locale__c,
                                           Answering_Options1__c,Answering_Options2__c,Answering_Options3__c,Answering_Options4__c,
                                           Answering_Options5__c,Type_of_Question1__c,Type_of_Question2__c,Type_of_Question3__c,
                                           Type_of_Question4__c,Type_of_Question5__c,Product_Detail_Page__c,Maximum_Number_of_Eligible_Enlistments__c,
                                           Eligible_Answers_1__c,Eligible_Answers_2__c,Eligible_Answers_3__c,Eligible_Answers_4__c,Eligible_Answers_5__c,
                                           Answering_Options6__c,Answering_Options7__c,Answering_Options8__c,Answering_Options9__c,Answering_Options10__c,
                                           Eligible_Answers_6__c,Eligible_Answers_7__c,Eligible_Answers_8__c,Eligible_Answers_9__c,Eligible_Answers_10__c,
                                           Enlistment_Question_6__c,Enlistment_Question_7__c,Enlistment_Question_8__c,Enlistment_Question_9__c,Enlistment_Question_10__c,
                                           Type_of_Question6__c,Type_of_Question7__c,Type_of_Question8__c,Type_of_Question9__c,Type_of_Question10__c,Send_discount_code__c
                                           FROM Product_Test__c WHERE id=:productTestId Limit 1];
            
            Product_Test__c cloneTest = productTest.clone(false); 
            cloneTest.Status__c = 'Draft'; 
            cloneTest.Send_discount_code__c=productTest.Send_discount_code__c;         
            insert cloneTest;
            Pagereference ref = new Pagereference('/apex/B2C_PTP_ProductTestCreation?id='+cloneTest.Id+'&tab='+ tabNumber +'&clone='+ '1');
            ref.setRedirect(true);                            
            return ref;
        }
        catch(Exception exc){
            //catch any exception which prevents save action
            String exceptionMessage = exc.getMessage();   
            system.debug('*** exceptionMessage :'+exceptionMessage );  
            ApexPages.addMessage(new ApexPages.Message(ApexPages.SEVERITY.ERROR ,exceptionMessage ));
            return null;
        }
    }
    
    /**
* @description : This method is responsible to save the product test records.
*                Several Validations are included in the method for saving the record, based on tab selection and product selection.
*/
    /*
* Description : Multiple product set up in Creation Page
Multiple product set up - Creation Page (Known/Private Mode)
* User Story  : US300931 and 334081
* Modified By : Rahul Sharma
*/
    public pageReference saveProductTest(){
        try{   
            redText = false;
            isErrorOccured =  false; 
            Integer str=0; 
            String MinimumNum;
            String MaximumNum;
            if(productTestWrapperObj != null && productTestWrapperObj.productTestObj != null && productTestWrapperObj.productTestObj.Status__c == 'Draft'){ 
                if(System.Label.B2C_PTP_AllowedNum_ProductTested_inDays.split('-').size() >0 &&
                  System.Label.B2C_PTP_AllowedNum_ProductTested_inDays.split('-')[0] != null && 
                   System.Label.B2C_PTP_AllowedNum_ProductTested_inDays.split('-')[1] != null){
                MinimumNum = System.Label.B2C_PTP_AllowedNum_ProductTested_inDays.split('-')[0];
                MaximumNum = System.Label.B2C_PTP_AllowedNum_ProductTested_inDays.split('-')[1];
                   }
               
                if(useGITab == true && productTestWrapperObj.productTestObj.Test_End_Date__c < productTestWrapperObj.productTestObj.Test_Start_Date__c){
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'You are not allowed to select past date in End date.' )); 
                    isErrorOccured = true;
                    productTestWrapperObj.productTestObj.Duration_In_Days__c = 0; 
                }
                else if(useGITab == true && productTestWrapperObj.productTestObj.Hybris_Enabled__c == true && productTestWrapperObj.productTestObj.PDLM_Return_Product__c == true){
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Return product can not be enabled for hybris enabled product test' )); 
                    isErrorOccured = true;
                }
                else if(useGITab == true && !(productTestWrapperObj.productTestObj.Name != null &&
                                              productTestWrapperObj.productTestObj.Test_Start_Date__c != null && 
                                              productTestWrapperObj.productTestObj.Test_End_Date__c != null &&
                                              productTestWrapperObj.productTestObj.Test_Description__c != null &&
                                              productTestWrapperObj.productTestObj.Status__c != null &&
                                              strProductTestType != '--None--' )){
                                                  isErrorOccured = true;
                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on General Information tab are mandatory.' ));                
                                              }
                
                else if(useReviewTab == true && productTestWrapperObj.productTestObj.No_Philips_Review__c == true && productTestWrapperObj.productTestObj.Product_Review_links_for_retailers__c != null && listReviewPlatform.size() == 1){
                    productTestWrapperObj.productTestObj.No_Philips_Review__c = false;
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'There is no Extra Review Platform added, please add atleast one review platform' ));
                }
                else if(useReviewTab == true && productTestWrapperObj.productTestObj.No_Philips_Review__c == true && listReviewPlatform.size() == 0){
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'There is no Review Platform added, please add atleast one review platform' ));
                }   
                //US845621
                else if(useReviewTab == true && productTestWrapperObj.productTestObj.Instruction__c == null){
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Test Instruction is mandatory' ));
                } 
                else if(useGITab == true && (strProductTestType == 'Known Products' || strProductTestType == 'UnKnown Products') &&
                        productTestWrapperObj.productTestObj.Maximum_Number_of_Eligible_Enlistments__c == null) 
                {
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on General Information tab are mandatory.' ));                
                }
                else if(useGITab == true && (strProductTestType == 'Known Products' || strProductTestType == 'UnKnown Products') &&
                        productTestWrapperObj.productTestObj.Maximum_Number_of_Eligible_Enlistments__c == 0) 
                {
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'The number of allowed enlistments should be between 1 to 10,000 per product test.' ));                
                }
                else if(useGITab == true && (strProductTestType == 'Known Products' || strProductTestType == 'UnKnown Products') &&
                        productTestWrapperObj.productTestObj.Maximum_Number_of_Eligible_Enlistments__c > 10000){                 
                            isErrorOccured = true;
                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'The number of enlistments cannot exceed 10,000 per product test.' ));                
                        }
                else if((useGITab == true && productTestWrapperObj.productTestObj.Do_you_want_to_send_vouchers__c && productTestWrapperObj.productTestObj.Send_Voucher_Retailer_link__c == null) ||(!rightvalues.isEmpty()&& productTestWrapperObj.productTestObj.Send_Voucher_Retailer_link__c == null))
                {
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please enter Voucher Redemption URL.' ));                
                }
                else if(useGITab == true && productTestWrapperObj.productTestObj.Hybris_Enabled__c &&strProductTestType != 'UnKnown Products' && (productTestWrapperObj.productTestObj.Hybris_Discount__c== null ||productTestWrapperObj.productTestObj.Hybris_Discount__c >100 || productTestWrapperObj.productTestObj.Hybris_Discount__c < 1)) 
                {
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Only digits from 1 to 100 can be allowed for the Hybris Offerlink discount' ));                
                } 
                else if(useGITab == true && strProductTestType == 'UnKnown Products' && unknownProductCTN == '' || productTestWrapperObj.productTestObj.Product_will_be_tested_in_days__c == null) 
                {
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on General Information tab are mandatory.' ));                
                } 
                else if(useGITab == true && (strProductTestType == 'Known Products' || strProductTestType == 'Campaign Product' || strProductTestType == 'UnKnown Products') &&
                        productTestWrapperObj.productTestObj.Product_will_be_tested_in_days__c != null &&(productTestWrapperObj.productTestObj.Product_will_be_tested_in_days__c < Decimal.valueOf(String.valueOf(MinimumNum)) ||productTestWrapperObj.productTestObj.Product_will_be_tested_in_days__c > Decimal.valueOf(String.valueOf(MaximumNum)))){
                            isErrorOccured = true;
                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product will be tested: enter a value between 1 and 30 days.' ));                
                        }
                else if(useProductTab == true &&  (strProductTestType == 'Known Products' || strProductTestType == 'Campaign Product') &&  !(unknownProductName != null &&
                                                                                                                                             productTestWrapperObj.productTestObj.Product_Description__c != null && 
                                                                                                                                             productTestWrapperObj.productTestObj.Product_Category__c != null &&
                                                                                                                                             productTestWrapperObj.productTestObj.Campaign_ID__c != null && 
                                                                                                                                             productTestWrapperObj.productTestObj.Number_of_Products__c != null)){
                                                                                                                                                 isErrorOccured = true;
                                                                                                                                                 productTestWrapperObj.manualAttachment.body = null;
                                                                                                                                                 //productTestWrapperObj.termsAndCondition.body = null;
                                                                                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                                                                                                                                                 
                                                                                                                                             }
               else if(useProductTab == true &&  strProductTestType == 'Unknown Products' && !(unknownProductName != null &&
                                                                                                productTestWrapperObj.productTestObj.Product_Description__c != null && 
                                                                                                productTestWrapperObj.productTestObj.Product_Category__c != null &&
                                                                                                productTestWrapperObj.productTestObj.Campaign_ID__c != null && 
                                                                                                productTestWrapperObj.productTestObj.Number_of_Products__c != null
                                                                                               )){
                                                                                                   isErrorOccured = true;
                                                                                                   productTestWrapperObj.manualAttachment.body = null;
                                                                                                   //productTestWrapperObj.termsAndCondition.body = null;
                                                                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                                                                                                   
                                                                                               }
                
                else if(useProductTab == true && productTestWrapperObj.termsAndCondition.body == null)
                {
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'T&C File was not uploaded. Please try again.' ));
                }
                //ends here                
                else if(useEnlistmentTab == true && strProductTestType != 'Campaign Product'  && (productTestWrapperObj.productTestObj.Tester_Profile_Specification__c == null ||
                                                                                                  productTestWrapperObj.productTestObj.Test_Process__c == null || 
                                                                                                  //   productTestWrapperObj.productTestObj.PTP_T_C__c == null ||
                                                                                                  listEnlistmentQuestions[0].enlistmentQuestion == null || listEnlistmentQuestions[0].enlistmentQuestion == '' || listEnlistmentQuestions[0].enlistmentQuestion.trim() == '' || listEnlistmentQuestions[0].enlistmentQuestion.length() == 0 ||
                                                                                                  listEnlistmentQuestions[1].enlistmentQuestion == null || listEnlistmentQuestions[1].enlistmentQuestion == '' || listEnlistmentQuestions[1].enlistmentQuestion.trim() == '' || listEnlistmentQuestions[1].enlistmentQuestion.length() == 0 ||
                                                                                                  listEnlistmentQuestions[2].enlistmentQuestion == null || listEnlistmentQuestions[2].enlistmentQuestion == '' || listEnlistmentQuestions[2].enlistmentQuestion.trim() == '' || listEnlistmentQuestions[2].enlistmentQuestion.length() == 0 ||
                                                                                                  listEnlistmentQuestions[0].typeOfQuestion == '--None--' ||
                                                                                                  listEnlistmentQuestions[1].typeOfQuestion == '--None--' ||
                                                                                                  listEnlistmentQuestions[2].typeOfQuestion == '--None--')){
                                                                                                      isErrorOccured = true;
                                                                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'PTP T&Cs, Profile, Process and first 3 enlistment questions are mandatory.' ));
                                                                                                      
                                                                                                  } 
                else if(useEnlistmentTab == true && strProductTestType == 'Campaign Product'  && (productTestWrapperObj.productTestObj.Tester_Profile_Specification__c == null ||
                                                                                                  productTestWrapperObj.productTestObj.Test_Process__c == null ))
                {
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'PTP T&Cs, Profile, Process  and first 3 enlistment questions are mandatory.' ));
                    
                }                                      
                else if (useEnlistmentTab == true && strProductTestType != 'Campaign Product' && listEnlistmentQuestions.size() > 3 && (listEnlistmentQuestions[3].typeOfQuestion == '--None--' || listEnlistmentQuestions[3].enlistmentQuestion == '')){
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please select a value for Type of Question in 4th row. If not needed Please delete the respective row.' ));
                    
                }
                
                else if (useEnlistmentTab == true && strProductTestType != 'Campaign Product' && listEnlistmentQuestions.size() > 4 &&  (listEnlistmentQuestions[4].enlistmentQuestion == '' || listEnlistmentQuestions[4].typeOfQuestion == '--None--')){
                    isErrorOccured = true;
                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please select a value for Type of Question in 5th row. If not needed Please delete the respective row.' ));
                    
                }
                
                else{
                    if(useGITab == true && strProductTestType == 'UnKnown Products') 
                    {
                        productTestWrapperObj.productTestObj.Hybris_Enabled__c = false;
                        productTestWrapperObj.productTestObj.Hybris_Discount__c = null;
                        ShowHybrisEnabled = false;
                        ShowHybrisDiscount = false;
                    } 
                    if(useReviewTab == true && productTestWrapperObj.productTestObj.No_Philips_Review__c == true)
                    {
                        for(ReviewPlatformWrapper reviewPlatform : listReviewPlatform){                                                       
                            if(reviewPlatform.ReviewName == ''||  reviewPlatform.ReviewURL == '')
                            {
                                str = str+1;
                            }
                        }
                        if((listReviewPlatform.size() - str == 1 && (productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c == null && productTestWrapperObj.productTestObj.Retailer_Review_Link_3__c == null && productTestWrapperObj.productTestObj.Retailer_Review_Link_4__c == null && productTestWrapperObj.productTestObj.Retailer_Review_Link_5__c == null && productTestWrapperObj.productTestObj.Retailer_Review_Link_6__c == null && productTestWrapperObj.productTestObj.Retailer_Review_Link_7__c == null && productTestWrapperObj.productTestObj.Retailer_Review_Link_8__c == null && productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c == null && productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c == null)) || (listReviewPlatform.size() - str == 0))   
                        {
                            if(listReviewPlatform.size() - str == 0)
                            {
                                productTestWrapperObj.productTestObj.No_Philips_Review__c = true;
                            }
                            else
                            {
                                productTestWrapperObj.productTestObj.No_Philips_Review__c = false;
                            }
                            isErrorOccured = true;
                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Added review platform do not have either platform name or the review URL. Please add it in atleast one.' ));
                        }
                    } 
                    // Changes done to handle validations for multiple product data US300931 and 334081 @ Rahul Sharma                                    
                    if(useProductTab == true && listMultiPrdt.size() > 0)
                    {
                        for (Integer i = 0; i<listMultiPrdt.size(); i++)
                        {
                            
                            if(i == 0 && listMultiPrdt[i].prdtCTN == unknownProductCTN && strProductTestType == 'Unknown Products')
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , '2 or more Product Have Same Product CTN, Please ensure product CTNS are unique' ));
                            }
                            else if(i == 1 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtCTN == listMultiPrdt[i-1].prdtCTN || listMultiPrdt[i].prdtCTN == unknownProductCTN))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , '2 or more Product Have Same Product CTN, Please ensure product CTNS are unique' ));
                            }
                            else if(i == 2 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtCTN== listMultiPrdt[i-1].prdtCTN || listMultiPrdt[i].prdtCTN == listMultiPrdt[i-2].prdtCTN || listMultiPrdt[i].prdtCTN == unknownProductCTN))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , '2 or more Product Have Same Product CTN, Please ensure product CTNS are unique' ));
                            }
                            else if(i == 3 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtCTN == listMultiPrdt[i-1].prdtCTN || listMultiPrdt[i].prdtCTN == listMultiPrdt[i-2].prdtCTN || listMultiPrdt[i].prdtCTN == listMultiPrdt[i-3].prdtCTN || listMultiPrdt[i].prdtCTN == unknownProductCTN))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , '2 or more Product Have Same Product CTN, Please ensure product CTNS are unique' ));
                            }
                            else if(i == 0 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 1 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null))))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 2 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName == '' || listMultiPrdt[i-2].prdtName == null) && listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null))))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 3 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName == '' || listMultiPrdt[i-2].prdtName == null) && listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null)) || ((listMultiPrdt[i-3].prdtName == '' || listMultiPrdt[i-3].prdtName == null) && listMultiPrdt[i-3].prdtCTN != '' && (listMultiPrdt[i-3].prdtDes != '' || listMultiPrdt[i-3].prdtDes != null)) ))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 0 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN == '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 1 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN == '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN == '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null))))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 2 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN == '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN == '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && listMultiPrdt[i-2].prdtCTN == '' && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null))))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 3 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN == '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN == '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && listMultiPrdt[i-2].prdtCTN == '' && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null))|| ((listMultiPrdt[i-3].prdtName != '' || listMultiPrdt[i-3].prdtName != null) && listMultiPrdt[i-3].prdtCTN == '' && (listMultiPrdt[i-3].prdtDes != '' || listMultiPrdt[i-3].prdtDes != null)) ))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 0 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 1 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null))))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 2 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null)) || ((listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtDes == '' || listMultiPrdt[i-2].prdtDes == null))))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 3 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null)) || ((listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtDes == '' || listMultiPrdt[i-2].prdtDes == null))|| ((listMultiPrdt[i-3].prdtName != '' || listMultiPrdt[i-3].prdtName != null) && listMultiPrdt[i-3].prdtCTN != '' && (listMultiPrdt[i-3].prdtDes == '' || listMultiPrdt[i-3].prdtDes == null)) ))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 0 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && strProductTestType != 'Unknown Products' && (listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 1 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null))))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 2 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && productTestWrapperObj.productTestObj.Campaign_ID_3__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || (listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null)) || (listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && (listMultiPrdt[i-2].prdtDes == '' || listMultiPrdt[i-2].prdtDes == null))))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 3 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && productTestWrapperObj.productTestObj.Campaign_ID_3__c != null && productTestWrapperObj.productTestObj.Campaign_ID_4__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || (listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null)) || (listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && (listMultiPrdt[i-2].prdtDes == '' || listMultiPrdt[i-2].prdtDes == null))|| (listMultiPrdt[i-3].prdtCTN != '' && (listMultiPrdt[i-3].prdtName != '' || listMultiPrdt[i-3].prdtName != null) && (listMultiPrdt[i-3].prdtDes == '' || listMultiPrdt[i-3].prdtDes == null)) ))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 0 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && strProductTestType != 'Unknown Products' && (listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 1 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null))))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 2 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && productTestWrapperObj.productTestObj.Campaign_ID_3__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName == '' || listMultiPrdt[i-2].prdtName == null) && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null))))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                            else if(i == 3 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && productTestWrapperObj.productTestObj.Campaign_ID_3__c != null && productTestWrapperObj.productTestObj.Campaign_ID_4__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName == '' || listMultiPrdt[i-2].prdtName == null) && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null)) || ((listMultiPrdt[i-3].prdtName == '' || listMultiPrdt[i-3].prdtName == null) && (listMultiPrdt[i-3].prdtDes != '' || listMultiPrdt[i-3].prdtDes != null)) ))
                            {
                                isErrorOccured = true;
                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'All fields on Product tab are mandatory.' ));
                            }
                        }
                        
                    }
                    // Chnages end here  US300931 and 334081 @Rahul Sharma
                    Id recTypeId;
                    boolean isCountryValid = false;
                    if(strProductTestType != null && mapRecordTypeNameToId != null && mapRecordTypeNameToId.containsKey(strProductTestType)){
                        recTypeId = mapRecordTypeNameToId.get(strProductTestType);
                        //if selected product is known
                        if(strProductTestType == 'Known Products' ||strProductTestType == 'Campaign Product'){
                            if(productTestWrapperObj.productTestObj.Product__c != null){
                                //check country validation
                                
                                isCountryValid  = checkProductCountryValidation(productTestWrapperObj,mapCountryCodeToLocaleId );
                                
                            }else{
                                isCountryValid =true;
                            }                            
                        }
                        
                        if(strProductTestType == 'Unknown Products'){
                           Product_Test__c check=  B2C_PTP_unknownProductTest.checkProductCountryforUnknownProdTest(mapCountryCodeToLocaleId,userCountryList,userCountrySet,
                                                                                                           strSelectedCountry,strBusinessGroup);
                          
                            String unknownCountry = strSelectedCountry.substring(3);
                            productTestWrapperObj.productTestObj.Product__c = null;
                            productTestWrapperObj.productTestObj.Product_Country__c = unknownCountry;
                            if(productTestWrapperObj.productTestObj.Product_Business_Group__c == null || 
                               productTestWrapperObj.productTestObj.Product_Business_Group__c == '' ||
                              (productTestWrapperObj.productTestObj.Product_Business_Group__c != check.Product_Business_Group__c &&
                              check.Product_Business_Group__c != null && check.Product_Business_Group__c != '')){
                             productTestWrapperObj.productTestObj.Product_Business_Group__c = check.Product_Business_Group__c;
                               }
                             if(productTestWrapperObj.productTestObj.Product_Business_Group_Code__c == null || 
                               productTestWrapperObj.productTestObj.Product_Business_Group_Code__c == '' ||
                               (productTestWrapperObj.productTestObj.Product_Business_Group_Code__c != check.Product_Business_Group_Code__c &&
                               check.Product_Business_Group_Code__c != null && check.Product_Business_Group_Code__c != '')){
                            productTestWrapperObj.productTestObj.Product_Business_Group_Code__c = check.Product_Business_Group_Code__c;
                               }
                            if(useGITab == true) 
                            {                   
                                productTestWrapperObj.productTestObj.Product_Name__c = unknownProductNameGI;
                                productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN__c = unknownProductCTN.replaceAll( '\\s+', '');
                            }
                            else if(useProductTab == true)
                                productTestWrapperObj.productTestObj.Product_Name__c = unknownProductName;
                            isCountryValid = true;
                        }
                    }
                    if(isCountryValid == false){
                        isErrorOccured = true;
                        ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'You are not allowed to select product as you dont have access to this product business group.' ));                
                    } 
                    else{
                        
                        //Changes for US230541 : save logic added for eligible answers
                        productTestWrapperObj.productTestObj.recordtypeId = recTypeId;
                        if(useFileTab == true && Product != '--None--')
                        {
                            productTestWrapperObj.productTestObj.Admin_use_product_ctn__c = Product;
                        }
                        if(multiProductCount == 1 && isUnkn == true)
                        {
                            productTestWrapperObj.productTestObj.Admin_use_product_ctn__c = productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN__c ;
                        }
                        if(multiProductCount == 1 && isUnkn == false)
                        {
                            productTestWrapperObj.productTestObj.Admin_use_product_ctn__c = productTestWrapperObj.productTestObj.Product__r.Name;
                        }
                        setAddedQuestion = new set<Integer>(); 
                        for(EnlistmentQuestionWrapper enlistQ : listEnlistmentQuestions){                                                       
                            setAddedQuestion.add(enlistQ.questionNumber); 
                        }
                        Boolean clear4 = true;
                        Boolean clear5 = true;
                        Boolean clear6 = true;
                        Boolean clear7 = true;
                        Boolean clear8 = true;
                        Boolean clear9 = true;
                        for(EnlistmentQuestionWrapper enlistQ : listEnlistmentQuestions){                                                       
                            // code added by sunil for eligible answer validation
                            if(enlistQ.questionNumber == 1){
                                if(enlistQ.typeOfQuestion=='Multiple Choice'  || enlistQ.typeOfQuestion=='Multiple Response'){
                                    set<string> setAnsweringOps =new set<string>();
                                    List<string> eglist = new List<string>();
                                    List<string> AOps;
                                    List<string> elig ;
                                    if(enlistQ.answeringOptions.contains('\n')){
                                        AOps=enlistQ.answeringOptions.split('\r\n');
                                    }else
                                        AOps=enlistQ.answeringOptions.split('\r');
                                    
                                    for(String ans : AOps){
                                        setAnsweringOps.add(ans.trim());
                                    }
                                    if(enlistQ.eligibleAnswers.contains('\n')){
                                        elig =enlistQ.eligibleAnswers.split('\r\n');
                                    }else
                                        elig =enlistQ.eligibleAnswers.split('\r');
                                    
                                    set<string> Selig = new set<string>(elig);
                                    if(elig.size() != Selig.size() ){
                                        isErrorOccured = true;
                                        ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please do not enter duplicate Eligible Answer for Question 1.' ));  
                                    }     
                                    for(String Eg : elig){
                                        set<string> eglist2 = new set<string>();
                                        if(setAnsweringOps.contains(Eg)){
                                            eglist.add(eg);
                                            eglist2.add(eg);
                                        }
                                        
                                        if(eglist2.size()== 0 ){
                                            isErrorOccured = true;
                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please correct the Eligible Answer for Question 1.' ));  
                                        } 
                                    }
                                }                 
                                
                                productTestWrapperObj.productTestObj.Enlistment_Question_1__c = enlistQ.enlistmentQuestion;
                                productTestWrapperObj.productTestObj.Type_of_Question1__c = enlistQ.typeOfQuestion;
                                productTestWrapperObj.productTestObj.Answering_Options1__c = enlistQ.answeringOptions;
                                productTestWrapperObj.productTestObj.Eligible_Answers_1__c = enlistQ.eligibleAnswers;
                            }
                            if(enlistQ.questionNumber == 2){
                                if(enlistQ.typeOfQuestion=='Multiple Choice'  || enlistQ.typeOfQuestion=='Multiple Response'){
                                    set<string> setAnsweringOps =new set<string>();
                                    List<string> eglist = new List<string>();
                                    List<string> AOps;
                                    List<string> elig ;
                                    if(enlistQ.answeringOptions.contains('\n')){
                                        AOps=enlistQ.answeringOptions.split('\r\n');
                                    }else
                                        AOps=enlistQ.answeringOptions.split('\r');
                                    
                                    for(String ans : AOps){
                                        setAnsweringOps.add(ans.trim());
                                    }
                                    
                                    if(enlistQ.eligibleAnswers.contains('\n')){
                                        elig =enlistQ.eligibleAnswers.split('\r\n');
                                    }else
                                        elig =enlistQ.eligibleAnswers.split('\r');
                                    
                                    set<string> Selig = new set<string>(elig);
                                    if(elig.size() != Selig.size() ){
                                        isErrorOccured = true;
                                        ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please do not enter duplicate Eligible Answer for Question 2.' ));  
                                    }     
                                    for(String Eg : elig){
                                        set<string> eglist2 = new set<string>();
                                        if(setAnsweringOps.contains(Eg)){
                                            eglist.add(eg);
                                            eglist2.add(eg);
                                        }
                                        
                                        if(eglist2.size()== 0 ){
                                            isErrorOccured = true;
                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please correct the Eligible Answer for Question 2.' ));  
                                        }   
                                    }               
                                    
                                }    
                                productTestWrapperObj.productTestObj.Enlistment_Question_2__c = enlistQ.enlistmentQuestion;
                                productTestWrapperObj.productTestObj.Type_of_Question2__c = enlistQ.typeOfQuestion;
                                productTestWrapperObj.productTestObj.Answering_Options2__c = enlistQ.answeringOptions;
                                productTestWrapperObj.productTestObj.Eligible_Answers_2__c = enlistQ.eligibleAnswers;
                            }
                            if(enlistQ.questionNumber == 3){
                                if(enlistQ.typeOfQuestion=='Multiple Choice'  || enlistQ.typeOfQuestion=='Multiple Response'){
                                    set<string> setAnsweringOps =new set<string>();
                                    List<string> eglist = new List<string>();
                                    List<string> AOps;
                                    List<string> elig ;
                                    if(enlistQ.answeringOptions.contains('\n')){
                                        AOps=enlistQ.answeringOptions.split('\r\n');
                                    }else
                                        AOps=enlistQ.answeringOptions.split('\r');
                                    
                                    for(String ans : AOps){
                                        setAnsweringOps.add(ans.trim());
                                    }
                                    
                                    if(enlistQ.eligibleAnswers.contains('\n')){
                                        elig =enlistQ.eligibleAnswers.split('\r\n');
                                    }else
                                        elig =enlistQ.eligibleAnswers.split('\r');
                                    
                                    set<string> Selig = new set<string>(elig);
                                    if(elig.size() != Selig.size() ){
                                        isErrorOccured = true;
                                        ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please do not enter duplicate Eligible Answer for Question 3.' ));  
                                    }     
                                    for(String Eg : elig){
                                        set<string> eglist2 = new set<string>();
                                        if(setAnsweringOps.contains(Eg)){
                                            eglist.add(eg);
                                            eglist2.add(eg);
                                        }
                                        
                                        
                                        if(eglist2.size()== 0 ){
                                            isErrorOccured = true;
                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please correct the Eligible Answer for Question 3.' ));  
                                        }  
                                    }                
                                    
                                }    
                                productTestWrapperObj.productTestObj.Enlistment_Question_3__c = enlistQ.enlistmentQuestion;
                                productTestWrapperObj.productTestObj.Type_of_Question3__c = enlistQ.typeOfQuestion;
                                productTestWrapperObj.productTestObj.Answering_Options3__c = enlistQ.answeringOptions;
                                productTestWrapperObj.productTestObj.Eligible_Answers_3__c = enlistQ.eligibleAnswers;
                            }
                            
                            if(enlistQ.questionNumber == 4){
                                if(enlistQ.typeOfQuestion=='Multiple Choice'  || enlistQ.typeOfQuestion=='Multiple Response'){
                                    set<string> setAnsweringOps =new set<string>();
                                    List<string> eglist = new List<string>();
                                    List<string> AOps;
                                    List<string> elig ;
                                    if(enlistQ.answeringOptions.contains('\n')){
                                        AOps=enlistQ.answeringOptions.split('\r\n');
                                    }else
                                        AOps=enlistQ.answeringOptions.split('\r');
                                    
                                    for(String ans : AOps){
                                        setAnsweringOps.add(ans.trim());
                                    }
                                    
                                    if(enlistQ.eligibleAnswers.contains('\n')){
                                        elig =enlistQ.eligibleAnswers.split('\r\n');
                                    }else
                                        elig =enlistQ.eligibleAnswers.split('\r');
                                    
                                    set<string> Selig = new set<string>(elig);
                                    if(elig.size() != Selig.size() ){
                                        isErrorOccured = true;
                                        ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please do not enter duplicate Eligible Answer for Question 4.' ));  
                                    }     
                                    for(String Eg : elig){
                                        set<string> eglist2 = new set<string>();
                                        if(setAnsweringOps.contains(Eg)){
                                            eglist.add(eg);
                                            eglist2.add(eg);
                                        }
                                        
                                        if(eglist2.size()== 0 ){
                                            isErrorOccured = true;
                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please correct the Eligible Answer for Question 4.' ));  
                                        }   
                                    }              
                                    
                                }    
                                productTestWrapperObj.productTestObj.Enlistment_Question_4__c = enlistQ.enlistmentQuestion;
                                productTestWrapperObj.productTestObj.Type_of_Question4__c = enlistQ.typeOfQuestion;
                                productTestWrapperObj.productTestObj.Answering_Options4__c = enlistQ.answeringOptions;
                                productTestWrapperObj.productTestObj.Eligible_Answers_4__c = enlistQ.eligibleAnswers;
                            }
                            if(enlistQ.questionNumber == 5){
                                if(setAddedQuestion.contains(4)){
                                    if(enlistQ.typeOfQuestion=='Multiple Choice'  || enlistQ.typeOfQuestion=='Multiple Response'){
                                        set<string> setAnsweringOps =new set<string>();
                                        List<string> eglist = new List<string>();
                                        List<string> AOps;
                                        List<string> elig ;
                                        if(enlistQ.answeringOptions.contains('\n')){
                                            AOps=enlistQ.answeringOptions.split('\r\n');
                                        }else
                                            AOps=enlistQ.answeringOptions.split('\r');
                                        
                                        for(String ans : AOps){
                                            setAnsweringOps.add(ans.trim());
                                        }
                                        
                                        if(enlistQ.eligibleAnswers.contains('\n')){
                                            elig =enlistQ.eligibleAnswers.split('\r\n');
                                        }else
                                            elig =enlistQ.eligibleAnswers.split('\r');
                                        
                                        set<string> Selig = new set<string>(elig);
                                        if(elig.size() != Selig.size() ){
                                            isErrorOccured = true;
                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please do not enter duplicate Eligible Answer for Question 5.' ));  
                                        }     
                                        for(String Eg : elig){
                                            set<string> eglist2 = new set<string>();
                                            if(setAnsweringOps.contains(Eg)){
                                                eglist.add(eg);
                                                eglist2.add(eg);
                                            }
                                            
                                            if(eglist2.size()== 0 ){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please correct the Eligible Answer for Question 5.' ));  
                                            }   
                                        }              
                                    }    
                                    productTestWrapperObj.productTestObj.Enlistment_Question_5__c = enlistQ.enlistmentQuestion; 
                                    productTestWrapperObj.productTestObj.Type_of_Question5__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options5__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_5__c = enlistQ.eligibleAnswers;
                                }else{
                                    clear4 = false;
                                    productTestWrapperObj.productTestObj.Enlistment_Question_4__c = enlistQ.enlistmentQuestion;
                                    productTestWrapperObj.productTestObj.Type_of_Question4__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options4__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_4__c = enlistQ.eligibleAnswers;
                                    
                                    productTestWrapperObj.productTestObj.Enlistment_Question_5__c = '';
                                    productTestWrapperObj.productTestObj.Type_of_Question5__c = '';
                                    productTestWrapperObj.productTestObj.Answering_Options5__c = '';
                                    productTestWrapperObj.productTestObj.Eligible_Answers_5__c = '';
                                }
                            }
                            if(enlistQ.questionNumber == 6){
                                if(setAddedQuestion.contains(5)){
                                    if(enlistQ.typeOfQuestion=='Multiple Choice'  || enlistQ.typeOfQuestion=='Multiple Response'){
                                        set<string> setAnsweringOps =new set<string>();
                                        List<string> eglist = new List<string>();
                                        List<string> AOps;
                                        List<string> elig ;
                                        if(enlistQ.answeringOptions.contains('\n')){
                                            AOps=enlistQ.answeringOptions.split('\r\n');
                                        }else
                                            AOps=enlistQ.answeringOptions.split('\r');
                                        
                                        for(String ans : AOps){
                                            setAnsweringOps.add(ans.trim());
                                        }
                                        
                                        if(enlistQ.eligibleAnswers.contains('\n')){
                                            elig =enlistQ.eligibleAnswers.split('\r\n');
                                        }else
                                            elig =enlistQ.eligibleAnswers.split('\r');
                                        
                                        set<string> Selig = new set<string>(elig);
                                        if(elig.size() != Selig.size() ){
                                            isErrorOccured = true;
                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please do not enter duplicate Eligible Answer for Question 6.' ));  
                                        }     
                                        for(String Eg : elig){
                                            set<string> eglist2 = new set<string>();
                                            if(setAnsweringOps.contains(Eg)){
                                                eglist.add(eg);
                                                eglist2.add(eg);
                                            }
                                            
                                            if(eglist2.size()== 0 ){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please correct the Eligible Answer for Question 6.' ));  
                                            }   
                                        }              
                                        
                                    }     
                                    productTestWrapperObj.productTestObj.Enlistment_Question_6__c = enlistQ.enlistmentQuestion; 
                                    productTestWrapperObj.productTestObj.Type_of_Question6__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options6__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_6__c = enlistQ.eligibleAnswers;
                                }else{
                                    clear5 = false;
                                    productTestWrapperObj.productTestObj.Enlistment_Question_5__c = enlistQ.enlistmentQuestion;
                                    productTestWrapperObj.productTestObj.Type_of_Question5__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options5__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_5__c = enlistQ.eligibleAnswers;
                                    
                                    productTestWrapperObj.productTestObj.Enlistment_Question_6__c = '';
                                    productTestWrapperObj.productTestObj.Type_of_Question6__c = '';
                                    productTestWrapperObj.productTestObj.Answering_Options6__c = '';
                                    productTestWrapperObj.productTestObj.Eligible_Answers_6__c = '';
                                }
                            }
                            if(enlistQ.questionNumber == 7){
                                if(setAddedQuestion.contains(6)){
                                    if(enlistQ.typeOfQuestion=='Multiple Choice'  || enlistQ.typeOfQuestion=='Multiple Response'){
                                        set<string> setAnsweringOps =new set<string>();
                                        List<string> eglist = new List<string>();
                                        List<string> AOps;
                                        List<string> elig ;
                                        if(enlistQ.answeringOptions.contains('\n')){
                                            AOps=enlistQ.answeringOptions.split('\r\n');
                                        }else
                                            AOps=enlistQ.answeringOptions.split('\r');
                                        
                                        for(String ans : AOps){
                                            setAnsweringOps.add(ans.trim());
                                        }
                                        
                                        if(enlistQ.eligibleAnswers.contains('\n')){
                                            elig =enlistQ.eligibleAnswers.split('\r\n');
                                        }else
                                            elig =enlistQ.eligibleAnswers.split('\r');
                                        
                                        set<string> Selig = new set<string>(elig);
                                        if(elig.size() != Selig.size() ){
                                            isErrorOccured = true;
                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please do not enter duplicate Eligible Answer for Question 7.' ));  
                                        }     
                                        for(String Eg : elig){
                                            set<string> eglist2 = new set<string>();
                                            if(setAnsweringOps.contains(Eg)){
                                                eglist.add(eg);
                                                eglist2.add(eg);
                                            }
                                            
                                            if(eglist2.size()== 0 ){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please correct the Eligible Answer for Question 7.' ));  
                                            }   
                                        }              
                                        
                                    }    
                                    productTestWrapperObj.productTestObj.Enlistment_Question_7__c = enlistQ.enlistmentQuestion; 
                                    productTestWrapperObj.productTestObj.Type_of_Question7__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options7__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_7__c = enlistQ.eligibleAnswers;
                                }else{
                                    clear6 = false;
                                    productTestWrapperObj.productTestObj.Enlistment_Question_6__c = enlistQ.enlistmentQuestion;
                                    productTestWrapperObj.productTestObj.Type_of_Question6__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options6__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_6__c = enlistQ.eligibleAnswers;
                                    
                                    productTestWrapperObj.productTestObj.Enlistment_Question_7__c = '';
                                    productTestWrapperObj.productTestObj.Type_of_Question7__c = '';
                                    productTestWrapperObj.productTestObj.Answering_Options7__c = '';
                                    productTestWrapperObj.productTestObj.Eligible_Answers_7__c = '';
                                }
                            }
                            if(enlistQ.questionNumber == 8){
                                if(setAddedQuestion.contains(7)){
                                    if(enlistQ.typeOfQuestion=='Multiple Choice'  || enlistQ.typeOfQuestion=='Multiple Response'){
                                        set<string> setAnsweringOps =new set<string>();
                                        List<string> eglist = new List<string>();
                                        List<string> AOps;
                                        List<string> elig ;
                                        if(enlistQ.answeringOptions.contains('\n')){
                                            AOps=enlistQ.answeringOptions.split('\r\n');
                                        }else
                                            AOps=enlistQ.answeringOptions.split('\r');
                                        
                                        for(String ans : AOps){
                                            setAnsweringOps.add(ans.trim());
                                        }
                                        
                                        if(enlistQ.eligibleAnswers.contains('\n')){
                                            elig =enlistQ.eligibleAnswers.split('\r\n');
                                        }else
                                            elig =enlistQ.eligibleAnswers.split('\r');
                                        
                                        set<string> Selig = new set<string>(elig);
                                        if(elig.size() != Selig.size() ){
                                            isErrorOccured = true;
                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please do not enter duplicate Eligible Answer for Question 8.' ));  
                                        }     
                                        for(String Eg : elig){
                                            set<string> eglist2 = new set<string>();
                                            if(setAnsweringOps.contains(Eg)){
                                                eglist.add(eg);
                                                eglist2.add(eg);
                                            }
                                            
                                            if(eglist2.size()== 0 ){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please correct the Eligible Answer for Question 8.' ));  
                                            }   
                                        }              
                                        
                                    }    
                                    productTestWrapperObj.productTestObj.Enlistment_Question_8__c = enlistQ.enlistmentQuestion; 
                                    productTestWrapperObj.productTestObj.Type_of_Question8__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options8__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_8__c = enlistQ.eligibleAnswers;
                                }else{
                                    clear7 = false;
                                    productTestWrapperObj.productTestObj.Enlistment_Question_7__c = enlistQ.enlistmentQuestion;
                                    productTestWrapperObj.productTestObj.Type_of_Question7__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options7__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_7__c = enlistQ.eligibleAnswers;
                                    
                                    productTestWrapperObj.productTestObj.Enlistment_Question_8__c = '';
                                    productTestWrapperObj.productTestObj.Type_of_Question8__c = '';
                                    productTestWrapperObj.productTestObj.Answering_Options8__c = '';
                                    productTestWrapperObj.productTestObj.Eligible_Answers_8__c = '';
                                }
                            }
                            if(enlistQ.questionNumber == 9){
                                if(setAddedQuestion.contains(8)){
                                    if(enlistQ.typeOfQuestion=='Multiple Choice'  || enlistQ.typeOfQuestion=='Multiple Response'){
                                        set<string> setAnsweringOps =new set<string>();
                                        List<string> eglist = new List<string>();
                                        List<string> AOps;
                                        List<string> elig ;
                                        if(enlistQ.answeringOptions.contains('\n')){
                                            AOps=enlistQ.answeringOptions.split('\r\n');
                                        }else
                                            AOps=enlistQ.answeringOptions.split('\r');
                                        
                                        for(String ans : AOps){
                                            setAnsweringOps.add(ans.trim());
                                        }
                                        
                                        if(enlistQ.eligibleAnswers.contains('\n')){
                                            elig =enlistQ.eligibleAnswers.split('\r\n');
                                        }else
                                            elig =enlistQ.eligibleAnswers.split('\r');
                                        
                                        set<string> Selig = new set<string>(elig);
                                        if(elig.size() != Selig.size() ){
                                            isErrorOccured = true;
                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please do not enter duplicate Eligible Answer for Question 9.' ));  
                                        }     
                                        for(String Eg : elig){
                                            set<string> eglist2 = new set<string>();
                                            if(setAnsweringOps.contains(Eg)){
                                                eglist.add(eg);
                                                eglist2.add(eg);
                                            }
                                            
                                            if(eglist2.size()== 0 ){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please correct the Eligible Answer for Question 9.' ));  
                                            }   
                                        }              
                                        
                                    }    
                                    productTestWrapperObj.productTestObj.Enlistment_Question_9__c = enlistQ.enlistmentQuestion; 
                                    productTestWrapperObj.productTestObj.Type_of_Question9__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options9__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_9__c = enlistQ.eligibleAnswers;
                                }else{
                                    clear8 = false;
                                    productTestWrapperObj.productTestObj.Enlistment_Question_8__c = enlistQ.enlistmentQuestion;
                                    productTestWrapperObj.productTestObj.Type_of_Question8__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options8__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_8__c = enlistQ.eligibleAnswers;
                                    
                                    productTestWrapperObj.productTestObj.Enlistment_Question_9__c = '';
                                    productTestWrapperObj.productTestObj.Type_of_Question9__c = '';
                                    productTestWrapperObj.productTestObj.Answering_Options9__c = '';
                                    productTestWrapperObj.productTestObj.Eligible_Answers_9__c = '';
                                }
                            }
                            if(enlistQ.questionNumber == 10){
                                if(setAddedQuestion.contains(9)){
                                    if(enlistQ.typeOfQuestion=='Multiple Choice'  || enlistQ.typeOfQuestion=='Multiple Response'){
                                        set<string> setAnsweringOps =new set<string>();
                                        List<string> eglist = new List<string>();
                                        List<string> AOps;
                                        List<string> elig ;
                                        if(enlistQ.answeringOptions.contains('\n')){
                                            AOps=enlistQ.answeringOptions.split('\r\n');
                                        }else
                                            AOps=enlistQ.answeringOptions.split('\r');
                                        
                                        for(String ans : AOps){
                                            setAnsweringOps.add(ans.trim());
                                        }
                                        
                                        if(enlistQ.eligibleAnswers.contains('\n')){
                                            elig =enlistQ.eligibleAnswers.split('\r\n');
                                        }else
                                            elig =enlistQ.eligibleAnswers.split('\r');
                                        
                                        set<string> Selig = new set<string>(elig);
                                        if(elig.size() != Selig.size() ){
                                            isErrorOccured = true;
                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please do not enter duplicate Eligible Answer for Question 10.' ));  
                                        }     
                                        for(String Eg : elig){
                                            set<string> eglist2 = new set<string>();
                                            if(setAnsweringOps.contains(Eg)){
                                                eglist.add(eg);
                                                eglist2.add(eg);
                                            }
                                            
                                            if(eglist2.size()== 0 ){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please correct the Eligible Answer for Question 10.' ));  
                                            }   
                                        }              
                                        
                                    }      
                                    productTestWrapperObj.productTestObj.Enlistment_Question_10__c = enlistQ.enlistmentQuestion; 
                                    productTestWrapperObj.productTestObj.Type_of_Question10__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options10__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_10__c = enlistQ.eligibleAnswers;
                                }else{
                                    clear9 = false;
                                    productTestWrapperObj.productTestObj.Enlistment_Question_9__c = enlistQ.enlistmentQuestion;
                                    productTestWrapperObj.productTestObj.Type_of_Question9__c = enlistQ.typeOfQuestion;
                                    productTestWrapperObj.productTestObj.Answering_Options9__c = enlistQ.answeringOptions;
                                    productTestWrapperObj.productTestObj.Eligible_Answers_9__c = enlistQ.eligibleAnswers;
                                    
                                    productTestWrapperObj.productTestObj.Enlistment_Question_10__c = '';
                                    productTestWrapperObj.productTestObj.Type_of_Question10__c = '';
                                    productTestWrapperObj.productTestObj.Answering_Options10__c = '';
                                    productTestWrapperObj.productTestObj.Eligible_Answers_10__c = '';
                                }
                            }
                        }
                       
                        if(removedIndex.contains(4) && !setAddedQuestion.contains(4) && clear4 == true){
                            productTestWrapperObj.productTestObj.Enlistment_Question_4__c = '';
                            productTestWrapperObj.productTestObj.Type_of_Question4__c = '';
                            productTestWrapperObj.productTestObj.Answering_Options4__c ='';
                            productTestWrapperObj.productTestObj.Eligible_Answers_4__c = '';
                        }
                        if(removedIndex.contains(5) && !setAddedQuestion.contains(5) && clear5 == true){
                            productTestWrapperObj.productTestObj.Enlistment_Question_5__c = '';
                            productTestWrapperObj.productTestObj.Type_of_Question5__c = '';
                            productTestWrapperObj.productTestObj.Answering_Options5__c = '';
                            productTestWrapperObj.productTestObj.Eligible_Answers_5__c = '';
                        }
                        if(removedIndex.contains(6) && !setAddedQuestion.contains(6) && clear6 == true){
                            productTestWrapperObj.productTestObj.Enlistment_Question_6__c = '';
                            productTestWrapperObj.productTestObj.Type_of_Question6__c = '';
                            productTestWrapperObj.productTestObj.Answering_Options6__c ='';
                            productTestWrapperObj.productTestObj.Eligible_Answers_6__c = '';
                        }
                        if(removedIndex.contains(7) && !setAddedQuestion.contains(7) && clear7 == true){
                            productTestWrapperObj.productTestObj.Enlistment_Question_7__c = '';
                            productTestWrapperObj.productTestObj.Type_of_Question7__c = '';
                            productTestWrapperObj.productTestObj.Answering_Options7__c ='';
                            productTestWrapperObj.productTestObj.Eligible_Answers_7__c = '';
                        }
                        if(removedIndex.contains(8) && !setAddedQuestion.contains(8) && clear8 == true){
                            productTestWrapperObj.productTestObj.Enlistment_Question_8__c = '';
                            productTestWrapperObj.productTestObj.Type_of_Question8__c = '';
                            productTestWrapperObj.productTestObj.Answering_Options8__c ='';
                            productTestWrapperObj.productTestObj.Eligible_Answers_8__c = '';
                        }
                        if(removedIndex.contains(9) && !setAddedQuestion.contains(9) && clear9 == true){
                            productTestWrapperObj.productTestObj.Enlistment_Question_9__c = '';
                            productTestWrapperObj.productTestObj.Type_of_Question9__c = '';
                            productTestWrapperObj.productTestObj.Answering_Options9__c ='';
                            productTestWrapperObj.productTestObj.Eligible_Answers_9__c = '';
                        }
                        if(removedIndex.contains(10) && !setAddedQuestion.contains(10)){
                            productTestWrapperObj.productTestObj.Enlistment_Question_10__c = '';
                            productTestWrapperObj.productTestObj.Type_of_Question10__c = '';
                            productTestWrapperObj.productTestObj.Answering_Options10__c ='';
                            productTestWrapperObj.productTestObj.Eligible_Answers_10__c = '';
                        }
                        
                        setAddedReview = new set<Integer>(); 
                       
                        if(removedIndex1.contains(1) && !setAddedReview.contains(1) && productTestWrapperObj.productTestObj.No_Philips_Review__c != true){
                            productTestWrapperObj.productTestObj.Platform_Name_1__c = '';
                            productTestWrapperObj.productTestObj.Product_Review_links_for_retailers__c = '';
                        }
                        if(removedIndex1.contains(2) && !setAddedReview.contains(2)){
                            productTestWrapperObj.productTestObj.Platform_Name_2__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_2_1__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_2_2__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_2_3__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_2_4__c = '';// US 1340124
                        }
                        if(removedIndex1.contains(3) && !setAddedReview.contains(3)){
                            productTestWrapperObj.productTestObj.Platform_Name_3__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_3__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_3_1__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_3_2__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_3_3__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_3_4__c = '';// US 1340124
                        }
                        if(removedIndex1.contains(4) && !setAddedReview.contains(4)){
                            productTestWrapperObj.productTestObj.Platform_Name_4__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_4__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_4_1__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_4_2__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_4_3__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_4_4__c = '';// US 1340124
                        }
                        if(removedIndex1.contains(5) && !setAddedReview.contains(5)){
                            productTestWrapperObj.productTestObj.Platform_Name_5__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_5__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_5_1__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_5_2__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_5_3__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_5_4__c = '';// US 1340124
                        }
                        if(removedIndex1.contains(6) && !setAddedReview.contains(6)){
                            productTestWrapperObj.productTestObj.Platform_Name_6__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_6__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_6_1__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_6_2__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_6_3__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_6_4__c = '';// US 1340124

                        }
                        if(removedIndex1.contains(7) && !setAddedReview.contains(7)){
                            productTestWrapperObj.productTestObj.Platform_Name_7__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_7__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_7_1__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_7_2__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_7_3__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_7_4__c = '';// US 1340124

                        }
                        if(removedIndex1.contains(8) && !setAddedReview.contains(8)){
                            productTestWrapperObj.productTestObj.Platform_Name_8__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_8__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_8_1__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_8_2__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_8_3__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_8_4__c = '';// US 1340124

                        }
                        if(removedIndex1.contains(9) && !setAddedReview.contains(9)){
                            productTestWrapperObj.productTestObj.Platform_Name_9__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_9_1__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_9_2__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_9_3__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_9_4__c = '';// US 1340124

                        }
                        if(removedIndex1.contains(10) && !setAddedReview.contains(10)){
                            productTestWrapperObj.productTestObj.Platform_Name_10__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_10_2__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_10_3__c = '';// US 1340124
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_10_4__c = '';// US 1340124

                        }
                        if(productTestWrapperObj.productTestObj.No_Philips_Review__c == true){
                            productTestWrapperObj.productTestObj.Platform_Name_1__c = '';
                            productTestWrapperObj.productTestObj.Product_Review_links_for_retailers__c = '';
                        }
                        // Changes Done to save multiple product data US300931 and 334081 @ Rahul Sharma                             
                        //Save MultiProduct   
                        setAddedPrdt = new set<Integer>(); 
                        for(MultiProductWrapper prdt : listMultiPrdt){                                                       
                            setAddedPrdt.add(prdt.prdtNo); 
                            
                            if(prdt.prdtNo == 1){
                                if(strProductTestType == 'Unknown Products')
                                {
                                    productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_1__c = (prdt.prdtCTN).replaceAll( '\\s+', '');
                                }
                                productTestWrapperObj.productTestObj.Product_Category_1__c= prdt.prdtCategory;
                                productTestWrapperObj.productTestObj.Product_Description_1__c = prdt.prdtDes;
                                productTestWrapperObj.productTestObj.Product_Name_1__c = prdt.prdtName;
                                productTestWrapperObj.productTestObj.Product_Detail_Page_1__c = prdt.prdtInfoLink;
                                
                            }
                            if(prdt.prdtNo == 2){
                                if(strProductTestType == 'Unknown Products')
                                {
                                    productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_2__c = (prdt.prdtCTN).replaceAll( '\\s+', '');
                                }
                                productTestWrapperObj.productTestObj.Product_Name_2__c = prdt.prdtName;
                                productTestWrapperObj.productTestObj.Product_Description_2__c = prdt.prdtDes;
                                productTestWrapperObj.productTestObj.Product_Detail_Page_2__c = prdt.prdtInfoLink;
                                productTestWrapperObj.productTestObj.Product_Category_2__c= prdt.prdtCategory;
                                
                            }
                            if(prdt.prdtNo == 3){
                                if(strProductTestType == 'Unknown Products')
                                {
                                    productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_3__c = (prdt.prdtCTN).replaceAll( '\\s+', '');
                                }
                                productTestWrapperObj.productTestObj.Product_Name_3__c = prdt.prdtName;
                                productTestWrapperObj.productTestObj.Product_Description_3__c = prdt.prdtDes;
                                productTestWrapperObj.productTestObj.Product_Detail_Page_3__c = prdt.prdtInfoLink;
                                productTestWrapperObj.productTestObj.Product_Category_3__c= prdt.prdtCategory;
                                
                                
                            }
                            if(prdt.prdtNo == 4){
                                if(strProductTestType == 'Unknown Products')
                                {
                                    productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_4__c = (prdt.prdtCTN).replaceAll( '\\s+', '');
                                }
                                productTestWrapperObj.productTestObj.Product_Name_4__c = prdt.prdtName;
                                productTestWrapperObj.productTestObj.Product_Description_4__c = prdt.prdtDes;
                                productTestWrapperObj.productTestObj.Product_Detail_Page_4__c = prdt.prdtInfoLink;
                                productTestWrapperObj.productTestObj.Product_Category_4__c= prdt.prdtCategory;
                                
                            }
                        }
                        
                           Integer totalDisplayedPrdt = listMultiPrdt.size();
                        setAddedPrdt = new set<Integer>();
                       //validations start : US 1340124
                            for(ReviewPlatformWrapper reviewPlatform : listReviewPlatform){  
                                
                                setAddedReview.add(reviewPlatform.ReviewNumber); 
                                for(MultiProductWrapper prdt : listMultiPrdt){  
                                    setAddedPrdt.add(prdt.prdtNo);
                                     }  
                                   
                                    //single product
                                    if(!setAddedPrdt.contains(1) && !setAddedPrdt.contains(2) && !setAddedPrdt.contains(3) && !setAddedPrdt.contains(4) && useReviewTab == true){
                                        if(reviewPlatform.ReviewNumber == 2){
                                            if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill Submission URL and Platform name for retailer 1 review'));
                                            }else{
                                                productTestWrapperObj.productTestObj.Platform_Name_2__c = reviewPlatform.ReviewName;
                                                productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c = reviewPlatform.ReviewURL;
                                                    }   
                                        }
                                         if(reviewPlatform.ReviewNumber == 3){
                                            if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill Submission URL and Platform name for retailer 2 review'));
                                            }else{
                                                productTestWrapperObj.productTestObj.Platform_Name_3__c = reviewPlatform.ReviewName;
                                                productTestWrapperObj.productTestObj.Retailer_Review_Link_3__c = reviewPlatform.ReviewURL;
                                                    }   
                                        }
                                         if(reviewPlatform.ReviewNumber == 4){
                                            if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill Submission URL and Platform name for retailer 3 review'));
                                            }else{
                                                productTestWrapperObj.productTestObj.Platform_Name_4__c = reviewPlatform.ReviewName;
                                                productTestWrapperObj.productTestObj.Retailer_Review_Link_4__c = reviewPlatform.ReviewURL;
                                                    }   
                                        }
                                         if(reviewPlatform.ReviewNumber == 5){
                                            if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill Submission URL and Platform name for retailer 4 review'));
                                            }else{
                                                productTestWrapperObj.productTestObj.Platform_Name_5__c = reviewPlatform.ReviewName;
                                                productTestWrapperObj.productTestObj.Retailer_Review_Link_5__c = reviewPlatform.ReviewURL;
                                                    }   
                                        }
                                         if(reviewPlatform.ReviewNumber == 6){
                                            if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill Submission URL and Platform name for retailer 5 review'));
                                            }else{
                                                productTestWrapperObj.productTestObj.Platform_Name_6__c = reviewPlatform.ReviewName;
                                                productTestWrapperObj.productTestObj.Retailer_Review_Link_6__c = reviewPlatform.ReviewURL;
                                                    }   
                                        }
                                         if(reviewPlatform.ReviewNumber == 7){
                                            if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill Submission URL and Platform name for retailer 6 review'));
                                            }else{
                                                productTestWrapperObj.productTestObj.Platform_Name_7__c = reviewPlatform.ReviewName;
                                                productTestWrapperObj.productTestObj.Retailer_Review_Link_7__c = reviewPlatform.ReviewURL;
                                                    }   
                                        }
                                         if(reviewPlatform.ReviewNumber == 8){
                                            if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill Submission URL and Platform name for retailer 7 review'));
                                            }else{
                                                productTestWrapperObj.productTestObj.Platform_Name_8__c = reviewPlatform.ReviewName;
                                                productTestWrapperObj.productTestObj.Retailer_Review_Link_8__c = reviewPlatform.ReviewURL;
                                                    }   
                                        }
                                         if(reviewPlatform.ReviewNumber == 9){
                                            if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill Submission URL and Platform name for retailer 8 review'));
                                            }else{
                                                productTestWrapperObj.productTestObj.Platform_Name_9__c = reviewPlatform.ReviewName;
                                                productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c = reviewPlatform.ReviewURL;
                                                    }   
                                        }
                                         if(reviewPlatform.ReviewNumber == 10){
                                            if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                isErrorOccured = true;
                                                ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill Submission URL and Platform name for retailer 9 review'));
                                            }else{
                                                productTestWrapperObj.productTestObj.Platform_Name_10__c = reviewPlatform.ReviewName;
                                                productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c = reviewPlatform.ReviewURL;
                                                    }   
                                        }
                                    }
                                    //product 2 
                                    if(setAddedPrdt.contains(1)  && !setAddedPrdt.contains(2) && !setAddedPrdt.contains(3) && !setAddedPrdt.contains(4)   && useReviewTab == true){ 
                                        if(reviewPlatform.ReviewNumber == 2 )
                                        {
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) ||
                                               string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 1 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_2__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2_1__c = reviewPlatform.ReviewPlatformURLPrd2; 
                                                 
                                               }    
                                        }
                                        if(reviewPlatform.ReviewNumber == 3){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) ||
                                               string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 2 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_3__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3_1__c = reviewPlatform.ReviewPlatformURLPrd2; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 4){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) ||
                                               string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 3 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_4__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 5){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) ||
                                               string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 4 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_5__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 6){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) ||
                                               string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 5 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_6__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 7){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) ||
                                               string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 6 review in Review platform tab'));
                                               }else{
                                                   
                                                   productTestWrapperObj.productTestObj.Platform_Name_7__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 8){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) ||
                                               string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 7 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_8__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 9){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) ||
                                               string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 8 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_9__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                               }
                                        }
                                         if(reviewPlatform.ReviewNumber == 10){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) ||
                                               string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 9 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_10__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                               }
                                        }
                                            
                                        
                                    }
                                    //product 3
                                    if(setAddedPrdt.contains(2) && !setAddedPrdt.contains(3) && !setAddedPrdt.contains(4) && useReviewTab == true){
                                         
                                        if(reviewPlatform.ReviewNumber == 2 )
                                        {
                                            if(string.isBlank(reviewPlatform.ReviewURL)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               ||string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 1 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_2__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2_1__c = reviewPlatform.ReviewPlatformURLPrd2; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                  
                                               }    
                                        }
                                        if(reviewPlatform.ReviewNumber == 3){
                                            if(string.isBlank(reviewPlatform.ReviewURL)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               ||string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 2 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_3__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3_1__c = reviewPlatform.ReviewPlatformURLPrd2; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 4){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               ||string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 3 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_4__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 5){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 4 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_5__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 6){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                              ||  string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 5 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_6__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6_2__c = reviewPlatform.ReviewPlatformURLPrd3;
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 7){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 6 review in Review platform tab'));
                                               }else{
                                                   
                                                   productTestWrapperObj.productTestObj.Platform_Name_7__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 8){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 7 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_8__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 9){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                              || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                              || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 8 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_9__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                               }
                                        }
                                         if(reviewPlatform.ReviewNumber == 10){
                                            if(string.isBlank(reviewPlatform.ReviewURL)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 9 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_10__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                               }
                                        }
                                            
                                        
                                    }
                                    //product 4
                                    if(setAddedPrdt.contains(3)&& !setAddedPrdt.contains(4)  && useReviewTab == true){
                                 
                                         if(reviewPlatform.ReviewNumber == 2 )
                                        {
                                            if(string.isBlank(reviewPlatform.ReviewURL)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               ||string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 1 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_2__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2_1__c = reviewPlatform.ReviewPlatformURLPrd2; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                 
                                               }    
                                        }
                                        if(reviewPlatform.ReviewNumber == 3){
                                            if(string.isBlank(reviewPlatform.ReviewURL)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               ||string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 2 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_3__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3_1__c = reviewPlatform.ReviewPlatformURLPrd2; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 4){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               ||string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 3 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_4__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4_2__c = reviewPlatform.ReviewPlatformURLPrd3;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 5){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 4 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_5__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5_2__c = reviewPlatform.ReviewPlatformURLPrd3;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 6){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                              ||  string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 5 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_6__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6_2__c = reviewPlatform.ReviewPlatformURLPrd3;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 7){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 6 review in Review platform tab'));
                                               }else{
                                                   
                                                   productTestWrapperObj.productTestObj.Platform_Name_7__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 8){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 7 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_8__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 9){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                              || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                              || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 8 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_9__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                               }
                                        }
                                         if(reviewPlatform.ReviewNumber == 10){
                                            if(string.isBlank(reviewPlatform.ReviewURL)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 9 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_10__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                               }
                                        }
                                        
                                    }
                                    //product 5
                                    if(setAddedPrdt.contains(4) && useReviewTab == true){
                                     
                                          if(reviewPlatform.ReviewNumber == 2 )
                                        {
                                            if(string.isBlank(reviewPlatform.ReviewURL)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd5)
                                               ||string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 1 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_2__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2_1__c = reviewPlatform.ReviewPlatformURLPrd2; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_2_4__c = reviewPlatform.ReviewPlatformURLPrd5;
                                               }    
                                        }
                                        if(reviewPlatform.ReviewNumber == 3){
                                            if(string.isBlank(reviewPlatform.ReviewURL)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd5)
                                               ||string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 2 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_3__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3_1__c = reviewPlatform.ReviewPlatformURLPrd2; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_3_4__c = reviewPlatform.ReviewPlatformURLPrd5; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 4){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd5)
                                               ||string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 3 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_4__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4_2__c = reviewPlatform.ReviewPlatformURLPrd3;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_4_4__c = reviewPlatform.ReviewPlatformURLPrd5;
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 5){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd5)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 4 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_5__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5_2__c = reviewPlatform.ReviewPlatformURLPrd3;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_5_4__c = reviewPlatform.ReviewPlatformURLPrd5; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 6){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd5)
                                              ||  string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 5 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_6__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6_2__c = reviewPlatform.ReviewPlatformURLPrd3;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_6_4__c = reviewPlatform.ReviewPlatformURLPrd5; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 7){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd5)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 6 review in Review platform tab'));
                                               }else{
                                                   
                                                   productTestWrapperObj.productTestObj.Platform_Name_7__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_7_4__c = reviewPlatform.ReviewPlatformURLPrd5; 
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 8){
                                            if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd5)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   system.debug('inside contains 2 products');
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 7 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_8__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_8_4__c = reviewPlatform.ReviewPlatformURLPrd5;
                                               }
                                        }
                                        if(reviewPlatform.ReviewNumber == 9){
                                            if(string.isBlank(reviewPlatform.ReviewURL) 
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                              || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd5)
                                              || string.isBlank(reviewPlatform.ReviewName)){
                                                   system.debug('inside contains 2 products');
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 8 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_9__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_9_4__c = reviewPlatform.ReviewPlatformURLPrd5; 
                                               }
                                        }
                                         if(reviewPlatform.ReviewNumber == 10){
                                            if(string.isBlank(reviewPlatform.ReviewURL)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) 
                                                || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                               || string.isBlank(reviewPlatform.ReviewPlatformURLPrd5)
                                               || string.isBlank(reviewPlatform.ReviewName)){
                                                   system.debug('inside contains 2 products');
                                                   isErrorOccured = true;
                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Please fill all details in retailer 9 review in Review platform tab'));
                                               }else{
                                                   productTestWrapperObj.productTestObj.Platform_Name_10__c = reviewPlatform.ReviewName;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c = reviewPlatform.ReviewURL;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                   productTestWrapperObj.productTestObj.Retailer_Review_Link_10_4__c = reviewPlatform.ReviewPlatformURLPrd5; 
                                               }
                                        }
                                    }
                                  
                            
                            }
                         //validations END : US 1340124
                        if(removedIndex2.contains(1) && !setAddedPrdt.contains(1)){
                            system.debug('removedIndex2---1'+productTestWrapperObj.productTestObj.Product2__c);
                            if(strProductTestType == 'Unknown Products')
                            {
                                productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_1__c = '';
                                productTestWrapperObj.productTestObj.AttachmentID_1__c = '';
                            }
                            else
                            {
                                productTestWrapperObj.productTestObj.Product2__c = null;
                                productTestWrapperObj.productTestObj.Product_Manual_1__c= '';
                                productTestWrapperObj.productTestObj.Product_Manual_URL_1__c= '';
                            }
                            productTestWrapperObj.productTestObj.Product_Name_1__c = '';
                            productTestWrapperObj.productTestObj.Product_Description_1__c = '';
                            productTestWrapperObj.productTestObj.Product_Detail_Page_1__c = '';
                            productTestWrapperObj.productTestObj.Product_Image_URL_1__c = '';
                            productTestWrapperObj.productTestObj.Product_Category_1__c= '';
                            
                              // US 1340124  Start
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_2_1__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_3_1__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_4_1__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_5_1__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_6_1__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_7_1__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_8_1__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_9_1__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c = '';
                             // US 1340124  END
                            
                        }
                        if(removedIndex2.contains(2) && !setAddedPrdt.contains(2)){
                            system.debug('removedIndex2---2'+productTestWrapperObj.productTestObj.Product2__c);
                            if(strProductTestType == 'Unknown Products')
                            {
                                productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_2__c = '';
                                productTestWrapperObj.productTestObj.AttachmentID_2__c = '';
                                
                            }
                            else
                            {
                                productTestWrapperObj.productTestObj.Product3__c = null;
                                productTestWrapperObj.productTestObj.Product_Manual_2__c= '';
                                productTestWrapperObj.productTestObj.Product_Manual_URL_2__c= '';
                            }
                            productTestWrapperObj.productTestObj.Product_Name_2__c = '';
                            productTestWrapperObj.productTestObj.Product_Description_2__c = '';
                            productTestWrapperObj.productTestObj.Product_Detail_Page_2__c = '';
                            productTestWrapperObj.productTestObj.Product_Image_URL_2__c = '';
                            productTestWrapperObj.productTestObj.Product_Category_2__c= '';
                            
                            // US 1340124  Start
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_2_2__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_3_2__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_4_2__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_5_2__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_6_2__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_7_2__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_8_2__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_9_2__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_10_2__c = '';
                             // US 1340124  END
                        }
                        if(removedIndex2.contains(3) && !setAddedPrdt.contains(3)){
                            system.debug('removedIndex2---3'+productTestWrapperObj.productTestObj.Product2__c);
                            if(strProductTestType == 'Unknown Products')
                            {
                                
                                productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_3__c = '';
                                productTestWrapperObj.productTestObj.AttachmentID_3__c = '';
                                
                            }
                            else
                            {
                                productTestWrapperObj.productTestObj.Product4__c = null;
                                productTestWrapperObj.productTestObj.Product_Manual_3__c= '';
                                productTestWrapperObj.productTestObj.Product_Manual_URL_3__c= '';
                                
                            }
                            productTestWrapperObj.productTestObj.Product_Name_3__c = '';
                            productTestWrapperObj.productTestObj.Product_Description_3__c = '';
                            productTestWrapperObj.productTestObj.Product_Detail_Page_3__c = '';
                            productTestWrapperObj.productTestObj.Product_Image_URL_3__c = '';
                            productTestWrapperObj.productTestObj.Product_Category_3__c= '';
                            
                              // US 1340124  Start
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_2_3__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_3_3__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_4_3__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_5_3__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_6_3__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_7_3__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_8_3__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_9_3__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_10_3__c = '';
                             // US 1340124  END
                            
                        }
                        if(removedIndex2.contains(4) && !setAddedPrdt.contains(4)){
                            system.debug('removedIndex2---4'+productTestWrapperObj.productTestObj.Product2__c);
                            if(strProductTestType == 'Unknown Products')
                            {
                                productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_4__c = '';
                                productTestWrapperObj.productTestObj.AttachmentID_4__c = '';
                            }
                            else
                            {
                                productTestWrapperObj.productTestObj.Product5__c = null;
                                productTestWrapperObj.productTestObj.Product_Manual_4__c= '';
                                productTestWrapperObj.productTestObj.Product_Manual_URL_4__c= '';
                                
                            }
                            productTestWrapperObj.productTestObj.Product_Name_4__c = '';
                            productTestWrapperObj.productTestObj.Product_Description_4__c = '';
                            productTestWrapperObj.productTestObj.Product_Detail_Page_4__c = '';
                            productTestWrapperObj.productTestObj.Product_Image_URL_4__c = '';
                            productTestWrapperObj.productTestObj.Product_Category_4__c= '';
                            
                              // US 1340124  Start
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_2_4__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_3_4__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_4_4__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_5_4__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_6_4__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_7_4__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_8_4__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_9_4__c = '';
                            productTestWrapperObj.productTestObj.Retailer_Review_Link_10_4__c = '';
                             // US 1340124  END
                            
                        }
                        /*if(!rightvalues.isEmpty())
{*/
                        System.debug('rightvalues>>>>> inside save'+rightvalues);
                        productTestWrapperObj.productTestObj.Send_discount_code__c=rightvalues.toString().replace(',',';').replace('{','').replace('}','');
                        
                        //}
                        //chnages end here US300931 and 334081 @ Rahul Sharma
                        if(useGITab == true){
                            strLocaleID = new List<Locale__c>();
                            strLocaleID = getLocaleRecord();
                            if(strLocaleID != null && strLocaleID.size() > 0  ){
                                system.debug('-----> Locale__c'+strLocaleID[0].Id);
                                productTestWrapperObj.productTestObj.Locale__c = strLocaleID[0].Id;
                                
                                if(productTestWrapperObj.productTestObj.Test_Process__c == null){
                                    productTestWrapperObj.productTestObj.Test_Process__c= strLocaleID[0].Process__c;
                                }
                                if(productTestWrapperObj.productTestObj.Instruction__c == null){
                                    productTestWrapperObj.productTestObj.Instruction__c= strLocaleID[0].Instructions__c;
                                }
                            }    
                        }     
                        if(isErrorOccured == false){
                            upsert productTestWrapperObj.productTestObj;
                          
                            
                            List<Attachment> listAtt = new List<Attachment>();
                            List<Attachment> listAttRemove = new List<Attachment>();
                            if(disableGIT == true && strProductTestType != 'Campaign Product'){
                                if((productTestWrapperObj.productTestObj.Status__c == 'Enlistment Open') && productTestWrapperObj.productTestObj.Do_you_want_to_send_test_activation_mail__c == false){            
                                   
                                }
                            }
                            if(productTestWrapperObj.termsAndCondition != null && productTestWrapperObj.termsAndCondition.body != null){
                                if(productTestWrapperObj.termsAndCondition.ParentId == null)
                                    productTestWrapperObj.termsAndCondition.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.termsAndCondition.Description = 'Terms and Conditions';  
                                listAtt.add(productTestWrapperObj.termsAndCondition);
                            } 
                            
                            if(productTestWrapperObj.manualAttachment != null && productTestWrapperObj.manualAttachment.body != null){
                                if(productTestWrapperObj.manualAttachment.ParentId == null)
                                    productTestWrapperObj.manualAttachment.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.manualAttachment.Description = 'Manual';
                                listAtt.add(productTestWrapperObj.manualAttachment);
                            }
                            // Changed Done to handle multiple product manual and images US300931 and 334081 @ Rahul Sharma      
                            if(productTestWrapperObj.manualAttachment1 != null && productTestWrapperObj.manualAttachment1.body != null){
                                if(productTestWrapperObj.manualAttachment1.ParentId == null)
                                    productTestWrapperObj.manualAttachment1.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.manualAttachment1.Description = 'Manual 1';
                                listAtt.add(productTestWrapperObj.manualAttachment1);
                            }   
                            
                            if(productTestWrapperObj.manualAttachment2 != null && productTestWrapperObj.manualAttachment2.body != null){
                                if(productTestWrapperObj.manualAttachment2.ParentId == null)
                                    productTestWrapperObj.manualAttachment2.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.manualAttachment2.Description = 'Manual 2';
                                listAtt.add(productTestWrapperObj.manualAttachment2);
                            }
                            
                            if(productTestWrapperObj.manualAttachment3 != null && productTestWrapperObj.manualAttachment3.body != null){
                                if(productTestWrapperObj.manualAttachment3.ParentId == null)
                                    productTestWrapperObj.manualAttachment3.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.manualAttachment3.Description = 'Manual 3';
                                listAtt.add(productTestWrapperObj.manualAttachment3);
                            }
                            
                            if(productTestWrapperObj.manualAttachment4 != null && productTestWrapperObj.manualAttachment4.body != null){
                                if(productTestWrapperObj.manualAttachment4.ParentId == null)
                                    productTestWrapperObj.manualAttachment4.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.manualAttachment4.Description = 'Manual 4';
                                listAtt.add(productTestWrapperObj.manualAttachment4);
                            }
                            
                            if(productTestWrapperObj.productImage != null && productTestWrapperObj.productImage.body != null){
                                if(productTestWrapperObj.productImage.ParentId == null)
                                    productTestWrapperObj.productImage.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.productImage.Description = 'Product Image';
                                listAtt.add(productTestWrapperObj.productImage);
                            } 
                            if(productTestWrapperObj.productImage1 != null && productTestWrapperObj.productImage1.body != null){
                                if(productTestWrapperObj.productImage1.ParentId == null)
                                    productTestWrapperObj.productImage1.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.productImage1.Description = 'Product Image 1';
                                listAtt.add(productTestWrapperObj.productImage1);
                            } 
                            if(productTestWrapperObj.productImage2 != null && productTestWrapperObj.productImage2.body != null){
                                if(productTestWrapperObj.productImage2.ParentId == null)
                                    productTestWrapperObj.productImage2.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.productImage2.Description = 'Product Image 2';
                                listAtt.add(productTestWrapperObj.productImage2);
                            } 
                            if(productTestWrapperObj.productImage3 != null && productTestWrapperObj.productImage3.body != null){
                                if(productTestWrapperObj.productImage3.ParentId == null)
                                    productTestWrapperObj.productImage3.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.productImage3.Description = 'Product Image 3';
                                listAtt.add(productTestWrapperObj.productImage3); 
                            } 
                            if(productTestWrapperObj.productImage4 != null && productTestWrapperObj.productImage4.body != null){
                                if(productTestWrapperObj.productImage4.ParentId == null)
                                    productTestWrapperObj.productImage4.ParentId = productTestWrapperObj.productTestObj.Id;
                                productTestWrapperObj.productImage4.Description = 'Product Image 4';
                                listAtt.add(productTestWrapperObj.productImage4);
                            }    
                            
                            for(Integer i=0;i <listAtt.size();i++){
                                if((listAtt[i].Description == 'Product Image' || listAtt[i].Description == 'Product Image 1' || listAtt[i].Description == 'Product Image 2' || listAtt[i].Description == 'Product Image 3' || listAtt[i].Description == 'Product Image 4') && B2C_PTP_checkRecursiveExecution.isFirstExecution == false){
                                    listAtt.remove(i);
                                }
                                if((listAtt[i].Description == 'Manual' || listAtt[i].Description == 'Manual 1' || listAtt[i].Description == 'Manual 2' || listAtt[i].Description == 'Manual 3' || listAtt[i].Description == 'Manual 4') && B2C_PTP_checkRecursiveExecution.isFirstExecution == false){
                                    listAtt.remove(i);
                                }
                            }
                            
                            for(Integer i=0;i <listAtt.size();i++){
                                if(removedIndex2.contains(i) && !setAddedPrdt.contains(i)){
                                    listAtt.remove(i);
                                    if(i == 1)
                                    {
                                        if(productTestWrapperObj.productImage1 != null && productTestWrapperObj.productImage1.body != null)
                                            listAttRemove.add(productTestWrapperObj.productImage1);
                                        if(productTestWrapperObj.manualAttachment1 != null && productTestWrapperObj.manualAttachment1.body != null)
                                            listAttRemove.add(productTestWrapperObj.manualAttachment1);
                                    }
                                    if(i == 2)
                                    {
                                        if(productTestWrapperObj.productImage2 != null && productTestWrapperObj.productImage2.body != null)
                                            listAttRemove.add(productTestWrapperObj.productImage2);
                                        if(productTestWrapperObj.manualAttachment2 != null && productTestWrapperObj.manualAttachment2.body != null)
                                            listAttRemove.add(productTestWrapperObj.manualAttachment2);
                                    }
                                    if(i == 3)
                                    {
                                        if(productTestWrapperObj.productImage3 != null && productTestWrapperObj.productImage3.body != null)
                                            listAttRemove.add(productTestWrapperObj.productImage3);
                                        if(productTestWrapperObj.manualAttachment3 != null && productTestWrapperObj.manualAttachment3.body != null)
                                            listAttRemove.add(productTestWrapperObj.manualAttachment3);
                                    }
                                    if(i == 4)
                                    {
                                        if(productTestWrapperObj.productImage4 != null && productTestWrapperObj.productImage4.body != null)
                                            listAttRemove.add(productTestWrapperObj.productImage4);
                                        if(productTestWrapperObj.manualAttachment4 != null && productTestWrapperObj.manualAttachment4.body != null)
                                            listAttRemove.add(productTestWrapperObj.manualAttachment4);
                                    }
                                }
                            }
                            system.debug('-----> listAttRemove'+listAttRemove.size());
                            if(productTestWrapperObj.productTestObj.id != null && listAtt != null && listAtt.size() > 0){                     
                                try{
                                    if(listAttRemove != null && listAttRemove.size() > 0)
                                    { 
                                        delete listAttRemove;
                                        listAttRemove = new List<Attachment>();
                                    }
                                    upsert listAtt;
                                    // Database.rollback(sp1);
                                    listAtt = new List<Attachment>();
                                    
                                    //changes end here US300931 and 334081 @ Rahul Sharma   
                                    system.debug('-----> listAtt in try'+listAtt);
                                }catch(DMLException exc){
                                    //catch any exception which prevents save action
                                    String exceptionMessage = exc.getDmlMessage(0);
                                    ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , exceptionMessage ));
                                }finally {                                   
                                    productTestWrapperObj.termsAndCondition = new Attachment();
                                    productTestWrapperObj.productImage = new Attachment();
                                    productTestWrapperObj.productImage1 = new Attachment();
                                    productTestWrapperObj.productImage2 = new Attachment();
                                    productTestWrapperObj.productImage3 = new Attachment();
                                    productTestWrapperObj.productImage4 = new Attachment();
                                    productTestWrapperObj.manualAttachment = new Attachment();
                                    productTestWrapperObj.manualAttachment1 = new Attachment();
                                    productTestWrapperObj.manualAttachment2 = new Attachment();
                                    productTestWrapperObj.manualAttachment3 = new Attachment();
                                    productTestWrapperObj.manualAttachment4 = new Attachment();
                                    listAtt = new List<Attachment>();
                                    listAttRemove = new List<Attachment>();
                                    
                                }  
                            }
                            
                            productTestWrapperObj.termsAndCondition.body = null; 
                            // @US210650 - Draft Product Test
                            strPreviewURL = PreviewLink();
                            Pagereference ref = new Pagereference('/apex/B2C_PTP_ProductTestCreation?id='+productTestWrapperObj.productTestObj.Id+'&tab='+ tabNumber);
                            ref.setRedirect(true);  
                            system.debug('ref------extension>'+ref);
                            return ref;
                            
                        }
                    }    
                }  
            }
            //US  1495424 : validation at product Test level: Start
            else if(productTestWrapperObj != null && productTestWrapperObj.productTestObj != null && productTestWrapperObj.productTestObj.Status__c != 'Draft' ){
                if(productTestWrapperObj.productTestObj.Product_Name__c == null){
                       ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'You can create a Product Test only in Draft Status' )); 
                       isErrorOccured = true;
                }else{
                    disableAddPrdtBtn= true;                    
                B2C_PTP_unknownProductTest prdTEst = new B2C_PTP_unknownProductTest();
            Pagereference ref = prdTEst.validateOnProductTestLevel(productTestWrapperObj,
                                                   strProductTestType,
                                                   listReviewPlatform,
                                                   unknownProductName,
                                                   unknownProductCTN,
                                                   listEnlistmentQuestions,
                                                   ShowHybrisEnabled,
                                                   ShowHybrisDiscount,
                                                   listMultiPrdt,
                                                   mapRecordTypeNameToId,
                                                   mapCountryCodeToLocaleId,
                                                   userCountryList,
                                                   userCountrySet,
                                                   strSelectedCountry,
                                                   strBusinessGroup,
                                                   isUnkn,
                                                   multiProductCount,
                                                   setAddedQuestion,
                                                   Product,
                                                   removedIndex,
                                                   removedIndex1,
                                                   removedIndex2,
                                                   setAddedReview,
                                                   setAddedPrdt,
                                                   rightvalues,
                                                 strPreviewURL,
                                                 tabNumber,
                                                 productTest,
                                                 useGITab,
                                                 useProductTab,
                                                 unknownProductNameGI,
                                                  redText);
                    if(ref != Null){
                        ref.setRedirect(true);  
                        system.debug('ref------extension>'+ref);
                        return ref;
                    }
                   
                    
           } }//US 1495424 : validation at product Test level: End
        }catch(DMLException exc){
            String exceptionMessage = exc.getDmlMessage(0);
            system.debug('***exceptionMessage  in catch dml:'+exceptionMessage );
            
            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , exceptionMessage ));
        }catch(Exception exc){
            //catch any exception which prevents save action
            String exceptionMessage = exc.getMessage();   
            Integer exceptionLineNo = exc.getLineNumber();   
            system.debug('*** exceptionMessage :'+exceptionMessage );  
            system.debug('*** exceptionLineNo :'+exceptionLineNo ); 
            ApexPages.addMessage(new ApexPages.Message(ApexPages.SEVERITY.ERROR ,exceptionMessage+'abcdtest' ));
        }
        return null;
    }
    
    /**
* @description : This method is used to redirect to Product test detail page if the record is created
*                  or it reficts to product test list view page if its a new record page.
* @return      : This method returns the URL of record detail page or list view page.
*/
    
    public PageReference returnToPage() {
        if(productTest.Id != null){
            
            PageReference recordDetail = new PageReference('/' + productTest.Id);
            recordDetail.setRedirect(true);
            return recordDetail;
        }
        else{
            
            PageReference cancel = controller.cancel();
            return cancel;
        }
        //return null; //commented due to Unreachable statement as a part of Apexclass Version Update
    }
    
    /**
* @description : This method is responsible to fetch the country code and locale of all the groups of which logged in user is a member.
* @return      : This method returns Map of Country code to Locale ID.
*/
    
    private map<String,String> fetchUserPublicGroup(){
        map<String,String> mapCountryCodeToLocaleId = new map<String,String>();
        //loggedin user
        String currentUserId = userinfo.getUserId();
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
         listDAPHOptions.add(new SelectOption('DA','Domestic Appliances'));
         listDAPHOptions.add(new SelectOption('PH','Personal Health'));
        listAvailableCountries.add(new SelectOption('--None--','--None--'));
        if(profileName != 'CMS Super User'){
            // if(profileName != 'System Administrator'){
            list<GroupMember> listGroupIdAndNames = [SELECT GroupId,Group.Name FROM GroupMember WHERE UserOrGroupId =: currentUserId ];
            
            //country names
            if(listGroupIdAndNames != null && !listGroupIdAndNames.isEmpty()){
                for(GroupMember grpObj : listGroupIdAndNames ){
                    userCountrySet.add(grpObj.Group.Name);
                    userCountryList.add(grpObj.Group.Name); 
                }
            }
           
            // 1225470
            List<Locale__c> listLocale =[SELECT Loacle_Id__c,Country_Code__c,SFDC_Language_ID__c,PTP_Public_Group_Name__c,PTP_Public_DA_Group_Name__c,PTP_Public_PH_Group_Name__c FROM Locale__c WHERE PTP_Public_Group_Name__c IN: userCountrySet OR PTP_Public_DA_Group_Name__c IN: userCountrySet OR PTP_Public_PH_Group_Name__c IN: userCountrySet];
            
            if(listLocale != null && listLocale.size() >0){
                for(Locale__c localeObj : listLocale){
                    
                    if(localeObj.Country_Code__c != null && localeObj.Loacle_Id__c != null){
                        listAvailableCountries.add(new SelectOption(String.ValueOf(localeObj.Loacle_Id__c),String.ValueOf(localeObj.Loacle_Id__c))); 
                       
                        if(!mapCountryCodeToLocaleId.containsKey(localeObj.Loacle_Id__c)){
                            mapCountryCodeToLocaleId.put(String.ValueOf(localeObj.Loacle_Id__c),String.ValueOf(localeObj.Loacle_Id__c));
                        }
                    }                
                }
            }        
        }
        else{
            List<Locale__c> listLocale =[SELECT Loacle_Id__c,Country_Code__c,SFDC_Language_ID__c,PTP_Public_Group_Name__c,PTP_Enabled__c FROM Locale__c WHERE PTP_Enabled__c = true];  
            if(listLocale != null && listLocale.size() >0){
                for(Locale__c localeObj : listLocale){
                    if(localeObj.Country_Code__c != null && localeObj.Loacle_Id__c != null){
                        listAvailableCountries.add(new SelectOption(String.ValueOf(localeObj.Loacle_Id__c),String.ValueOf(localeObj.Loacle_Id__c))); 
                        
                        if(!mapCountryCodeToLocaleId.containsKey(localeObj.Loacle_Id__c)){
                            mapCountryCodeToLocaleId.put(String.ValueOf(localeObj.Loacle_Id__c),String.ValueOf(localeObj.Loacle_Id__c));
                        }
                    }                
                }
            } 
        }
        
        return mapCountryCodeToLocaleId ;
    }
    
    /**
* @description : This method is responsible to check weather valid country is selected based on User in a Public group.
* @param       : ProductTestWrapper productTestWrapperObj     : Instance of ProductTestWrapper
*              : map<String,String> mapCountryCodeToLocaleId  : MAp of Countrycode to Locale.
* @return      : Returns the list of Product Test Records.
*/
    //changed method from private to public
    public boolean checkProductCountryValidation(ProductTestWrapper productTestWrapperObj, map<String,String> mapCountryCodeToLocaleId){
        
        boolean isCountryValid = false;
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        String productCountryCode;  
        if(profileName != 'CMS Super User'){
            //  if(profileName != 'System Administrator'){
            if(productTestWrapperObj.productTestObj.Product__c != null){
                // 1225470 START
                List<Product2> listProdObj = [SELECT Product_Country__c,Business_Group_Code__c,LocaleId__r.PTP_Public_PH_Group_Name__c,LocaleId__r.PTP_Public_Group_Name__c,LocaleId__r.PTP_Public_DA_Group_Name__c,LocaleId__r.Loacle_ID__c from Product2 where id =: productTestWrapperObj.productTestObj.Product__c Limit 1];
                
                if(listProdObj  != null && !listProdObj.isempty() && listProdObj.size() == 1){
                   
                    if(listProdObj[0].Business_Group_Code__c != null && listProdObj[0].Business_Group_Code__c != '' && listProdObj[0].Business_Group_Code__c == '9042' ){
                      
                        if(listProdObj[0].LocaleId__r.PTP_Public_DA_Group_Name__c != null&& listProdObj[0].LocaleId__r.PTP_Public_DA_Group_Name__c != '' && userCountrySet.contains(listProdObj[0].LocaleId__r.PTP_Public_DA_Group_Name__c)){
                            productTestWrapperObj.productTestObj.Product_Business_Group__c = 'DA';
                            productTestWrapperObj.productTestObj.Product_Business_Group_Code__c = listProdObj[0].Business_Group_Code__c;
                            isCountryValid = true;
                        }else{
                             productCountryCode = listProdObj[0].LocaleId__r.Loacle_ID__c; 
                            if(mapCountryCodeToLocaleId != null && mapCountryCodeToLocaleId.size() > 0 &&  productCountryCode != null && userCountrySet.contains(listProdObj[0].LocaleId__r.PTP_Public_Group_Name__c)){
                                isCountryValid = true;
                            } 
                        }
                    }
                    else{
                        if(listProdObj[0].LocaleId__r.PTP_Public_PH_Group_Name__c != null&& listProdObj[0].LocaleId__r.PTP_Public_PH_Group_Name__c != '' && userCountrySet.contains(listProdObj[0].LocaleId__r.PTP_Public_PH_Group_Name__c)){
                            productTestWrapperObj.productTestObj.Product_Business_Group__c = 'PH';
                           
                            if(listProdObj[0].Business_Group_Code__c != null && listProdObj[0].Business_Group_Code__c != '')
                            productTestWrapperObj.productTestObj.Product_Business_Group_Code__c = listProdObj[0].Business_Group_Code__c;
                            isCountryValid = true;
                        }
                        else{
                            productCountryCode = listProdObj[0].LocaleId__r.Loacle_ID__c; 
                            if(mapCountryCodeToLocaleId != null && mapCountryCodeToLocaleId.size() > 0 &&  productCountryCode != null && userCountrySet.contains(listProdObj[0].LocaleId__r.PTP_Public_Group_Name__c)){
                               
                                isCountryValid = true;
                            }
                        }
                    }
                }
              // 1225470 END
            } 
        } else {
            isCountryValid = true;
        }
        
        return isCountryValid;
    }
    
    public String PreviewLink(){
        String productCountry; 
        String productLocale; 
        ID localeID;
        String strURL;
        String OrgID = UserInfo.getOrganizationId();

        //get the base url
        B2C_PTP_Community_URL__c commurl =B2C_PTP_Community_URL__c.getInstance();
        
        String strBaseURL= commurl.B2C_PTP_Community_URL_Address__c+'?language=';
        if(strProductTestType == 'Known Products' || strProductTestType == 'Campaign Product'){
            if(productTestWrapperObj.productTestObj.Product__c != null){
                List<Product2> listProdObj = [SELECT LocaleId__c from Product2 where id =: productTestWrapperObj.productTestObj.Product__c Limit 1]; 
                if(listProdObj  != null && !listProdObj.isempty() && listProdObj.size() == 1){
                    localeID = listProdObj[0].LocaleId__c;            
                }
                List<Locale__c> listLocaleObj = [SELECT Country_Code__c,
                                                 Loacle_ID__c,
                                                 PTP_Enabled__c,SFDC_Language_ID__c,PTP_Unique_Langauge_ID__c  from Locale__c where PTP_Enabled__c = true AND id =: localeID Limit 1]; 
                if(listLocaleObj != null){
                    if(listLocaleObj.size() > 0){ 
                        if(listLocaleObj[0].PTP_Unique_Langauge_ID__c != null)
                        {
                            strURL = strBaseURL+listLocaleObj[0].PTP_Unique_Langauge_ID__c+'&locale='+listLocaleObj[0].Loacle_ID__c+'&testid='+productTestWrapperObj.productTestObj.id+'&OrgID='+OrgID+'&mode='+'Preview'+'&pageNameVF='+strCommmunityPage;                                      
                          
                        }
                        else
                        {
                            strURL = strBaseURL+listLocaleObj[0].SFDC_Language_ID__c+'&locale='+listLocaleObj[0].Loacle_ID__c+'&testid='+productTestWrapperObj.productTestObj.id+'&OrgID='+OrgID+'&mode='+'Preview'+'&pageNameVF='+strCommmunityPage;              
                           
                        }
                    }
                }
            }
        }
        if(strProductTestType == 'Unknown Products'){
            if(productTestWrapperObj.productTestObj.Product_Country__c != null){
                List<Product_Test__c> listProdTestObj = [SELECT Product_Country__c from Product_Test__c where id =: productTestWrapperObj.productTestObj.id Limit 1];
                if(listProdTestObj  != null && !listProdTestObj.isempty() && listProdTestObj.size() == 1){
                    productCountry = listProdTestObj[0].Product_Country__c;            
                }
                List<Locale__c> listLocaleObj = new List<Locale__c> ();
                listLocaleObj = [SELECT Country_Code__c,Loacle_ID__c,PTP_Enabled__c,SFDC_Language_ID__c,PTP_Unique_Langauge_ID__c from Locale__c where PTP_Enabled__c = true AND Loacle_ID__c =: unknownProdLocId Limit 1]; 
                if(listLocaleObj != null){
                    if(listLocaleObj.size() > 0){                                
                        if(listLocaleObj[0].PTP_Unique_Langauge_ID__c != null)
                        {
                            strURL = strBaseURL+listLocaleObj[0].PTP_Unique_Langauge_ID__c+'&locale='+listLocaleObj[0].Loacle_ID__c+'&testid='+productTestWrapperObj.productTestObj.id+'&OrgID='+OrgID+'&mode='+'Preview'+'&pageNameVF='+strCommmunityPage;                                      
                           
                        }
                        else
                        {
                            strURL = strBaseURL+listLocaleObj[0].SFDC_Language_ID__c+'&locale='+listLocaleObj[0].Loacle_ID__c+'&testid='+productTestWrapperObj.productTestObj.id+'&OrgID='+OrgID+'&mode='+'Preview'+'&pageNameVF='+strCommmunityPage;              
                            
                        }
                    }
                }
            }
        }
        
        return strURL;  
    }
    public List<Locale__c> getLocaleRecord(){
        String productCountry;
        String businessGroup;
        String productLocale; 
        String localeID;
        List<Locale__c> listLocaleObj; 
        if(strProductTestType == 'Known Products' || strProductTestType == 'Campaign Product'){
            if(productTestWrapperObj.productTestObj.Product__c != null){
                List<Product2> listProdObj = [SELECT LocaleId__c from Product2 where id =: productTestWrapperObj.productTestObj.Product__c Limit 1]; 
                if(listProdObj  != null && !listProdObj.isempty() && listProdObj.size() == 1){
                    localeID = listProdObj[0].LocaleId__c;   
                    listLocaleObj = [SELECT Country_Code__c,Loacle_ID__c,id,
                                     PTP_Enabled__c,SFDC_Language_ID__c,Process__c,Instructions__c 
                                     from Locale__c where Id=:localeID  Limit 1]; 
                }
            }
        }
        if(strProductTestType == 'Unknown Products'){
            
            businessGroup =strBusinessGroup;
            productCountry = strSelectedCountry;
            listLocaleObj = [SELECT Country_Code__c,Loacle_ID__c,id,
                             PTP_Enabled__c,SFDC_Language_ID__c,Process__c,Instructions__c 
                             from Locale__c where PTP_Enabled__c = true AND (Loacle_ID__c=:productCountry) Limit 1]; 
            if(listLocaleObj  != null && !listLocaleObj.isempty() && listLocaleObj.size() == 1){
                localeID = listLocaleObj[0].id ;
                
                unknownProdCountryCode = listLocaleObj[0].Country_Code__c;
                unknownProdLocId=listLocaleObj[0].Loacle_ID__c;
            }
        }
        return listLocaleObj;  
    } 
    
    public pageReference checkStatusForClosed(){
        if((productTestWrapperObj.productTestObj.Status__c == 'Closed - Published' || productTestWrapperObj.productTestObj.Status__c == 'Closed - Archived')&& productTestWrapperObj.productTestObj.id != null){
            
            integer queryCount = [SELECT count() FROM Product_Test_Registration__c where Product_Test__c =: productTestWrapperObj.productTestObj.id and status__c in ('Draft','Approved','Review','Product Sent','Product Test') ];
            if (queryCount > 0 )
                closedStageAlert = true;
        }
        else{
            closedStageAlert = false;
        }
        return null;
    }   
    
    /*
* Description : Multiple product set up in Creation Page
Multiple product set up - Creation Page (Known/Private Mode)
* User Story  : US300931 and 334081
* Modified By : Rahul Sharma
*/
    //Multiple Product Wrapper
    public class MultiProductWrapper{
        public Integer prdtNo { get; set; }
        public String prdtName {get; set;}
        public String prdtCTN {get; set;}
        public String prdtCampgnId {get; set;}
        public String prdtBVLink {get; set;}
        public String prdtImage {get; set;}
        public String prdtlookup {get; set;}
        public String prdtManual {get; set;}
        public String prdtDes {get; set;}
        public String prdtInfoLink {get; set;}
        public String prdtCategory {get; set;}
        
        public MultiProductWrapper(Integer pNum, String pName, String pCTN, String pCID, String pBVLink, String pimg, String pLookup,String pManual, String pDes,String pInfoLink, String pCategory){
            this.prdtNo = pNum;
            this.prdtName = pName;
            this.prdtCTN = pCTN;
            this.prdtCampgnId = pCID;
            this.prdtBVLink = pBVLink;
            this.prdtImage = pimg;
            this.prdtlookup = pLookup;
            this.prdtManual = pManual;
            this.prdtDes = pDes;
            this.prdtInfoLink = pInfoLink;
            this.prdtCategory = pCategory;
        }
    }
    /*
* Description : Multiple product set up in Creation Page
Multiple product set up - Creation Page (Known/Private Mode)
* User Story  : US300931 and 334081
* Modified By : Rahul Sharma
*/  
    //Add multi product
    public void addProduct(){
        if(productTestWrapperObj != null){ 
            Integer totalDisplayedPrdt = listMultiPrdt.size();
            setAddedPrdt = new set<Integer>();
            if(totalDisplayedPrdt < 4){
                for(MultiProductWrapper prdtWrap : listMultiPrdt){
                    setAddedPrdt.add(prdtWrap.prdtNo);                
                }
                if(!setAddedPrdt.contains(1)){
                    listMultiPrdt.add(new MultiProductWrapper(1,productTestWrapperObj.productTestObj.Product_Name_1__c,productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_1__c,productTestWrapperObj.productTestObj.Campaign_ID_1__c,productTestWrapperObj.productTestObj.Preview_Link_1__c,productTestWrapperObj.productTestObj.Product_Image_1__c,productTestWrapperObj.productTestObj.Product2__c,productTestWrapperObj.productTestObj.Product_Manual_1__c,productTestWrapperObj.productTestObj.Product_Description_1__c,productTestWrapperObj.productTestObj.Product_Detail_Page_1__c,productTestWrapperObj.productTestObj.Product_Category_1__c));
                }
                else if(!setAddedPrdt.contains(2)){
                    listMultiPrdt.add(new MultiProductWrapper(2,productTestWrapperObj.productTestObj.Product_Name_2__c,productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_2__c,productTestWrapperObj.productTestObj.Campaign_ID_2__c,productTestWrapperObj.productTestObj.Preview_Link_2__c,productTestWrapperObj.productTestObj.Product_Image_2__c,productTestWrapperObj.productTestObj.Product3__c,productTestWrapperObj.productTestObj.Product_Manual_2__c,productTestWrapperObj.productTestObj.Product_Description_2__c,productTestWrapperObj.productTestObj.Product_Detail_Page_2__c,productTestWrapperObj.productTestObj.Product_Category_2__c));
                }
                else if(!setAddedPrdt.contains(3)){
                    listMultiPrdt.add(new MultiProductWrapper(3,productTestWrapperObj.productTestObj.Product_Name_3__c,productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_3__c,productTestWrapperObj.productTestObj.Campaign_ID_3__c,productTestWrapperObj.productTestObj.Preview_Link_3__c,productTestWrapperObj.productTestObj.Product_Image_3__c,productTestWrapperObj.productTestObj.Product4__c,productTestWrapperObj.productTestObj.Product_Manual_3__c,productTestWrapperObj.productTestObj.Product_Description_3__c,productTestWrapperObj.productTestObj.Product_Detail_Page_3__c,productTestWrapperObj.productTestObj.Product_Category_3__c));
                }
                else if(!setAddedPrdt.contains(4)){
                    listMultiPrdt.add(new MultiProductWrapper(4,productTestWrapperObj.productTestObj.Product_Name_4__c,productTestWrapperObj.productTestObj.Unknwon_PDLM_Product_CTN_4__c,productTestWrapperObj.productTestObj.Campaign_ID_4__c,productTestWrapperObj.productTestObj.Preview_Link_4__c,productTestWrapperObj.productTestObj.Product_Image_4__c,productTestWrapperObj.productTestObj.Product5__c,productTestWrapperObj.productTestObj.Product_Manual_4__c,productTestWrapperObj.productTestObj.Product_Description_4__c,productTestWrapperObj.productTestObj.Product_Detail_Page_4__c,productTestWrapperObj.productTestObj.Product_Category_4__c));
                }
                
                if(listMultiPrdt.size() == 4 || productTestWrapperObj.productTestObj.Status__c != 'Draft'){
                    disableAddPrdtBtn = true;
                }  
                if(listMultiPrdt.size() > 0){
                    addMoreProduct = true; 
                }   
            }
        }
        
    }
    /*
* Description : Multiple product set up in Creation Page
Multiple product set up - Creation Page (Known/Private Mode)
* User Story  : US300931 and 334081
* Modified By : Rahul Sharma
*/
    //Remove MultiProducts
    public void removeProduct(){
        if(listMultiPrdt != null && listMultiPrdt.size() > 0){
            for(Integer i=0;i < listMultiPrdt.size(); i++){
                if(delRowIndex2 == listMultiPrdt[i].prdtNo){
                    removedIndex2.add(delRowIndex2);
                    
                    listMultiPrdt[i].prdtName = ' ';
                    listMultiPrdt[i].prdtCTN = ' ';
                    listMultiPrdt[i].prdtlookup = ' ';
                    listMultiPrdt[i].prdtDes = ' ';
                    listMultiPrdt[i].prdtInfoLink = ' ';
                    listMultiPrdt[i].prdtCategory = ' ';
                    listMultiPrdt.remove(i);                    
                    if(listMultiPrdt.size() < 4)
                        disableAddPrdtBtn = false;
                    if(listMultiPrdt.size() == 0)
                        addMoreProduct = false;    
                }
            }
        }
    }
    public PageReference selectclick(){
        If(((leftselected.contains('For Product Purchase') || leftselected.contains('Upon Completion')) && (rightvalues.contains('For Product Purchase')|| rightvalues.contains('Upon Completion')))  || (leftselected.contains('For Product Purchase') && leftselected.contains('Upon Completion')))
        {
            
            ApexPages.addMessage(new ApexPages.Message(ApexPages.SEVERITY.ERROR ,'General Information Tab: It\'s not possible to combine these two discounts - \'For product purchase\' and \'Upon completion\'.'));
        }
        else{
            rightselected.clear();
            for(String s : leftselected){
                leftvalues.remove(s);
                rightvalues.add(s);
            }
            if(!rightvalues.isEmpty())
            {
                displayVoucherText=true;
                if(rightvalues.contains('For Product Purchase'))
                {
                    disableAddPrdtBtn =true;
                }
                else
                {
                    disableAddPrdtBtn =false;
                }
            }
            else
            {
                displayVoucherText=false;
                disableAddPrdtBtn =false;
            }
        }
        
        return null;
    }
    
    public PageReference unselectclick(){
        leftselected.clear();
        for(String s : rightselected){
            rightvalues.remove(s);
            leftvalues.add(s);
        }
        if(!rightvalues.isEmpty())
        {
            displayVoucherText=true;
            if(rightvalues.contains('For Product Purchase'))
            {
                disableAddPrdtBtn =true;
            }
            else
            {
                disableAddPrdtBtn =false;
            }
        }
        else
        {
            disableAddPrdtBtn =false;
            displayVoucherText=false;
        }
        
        
        return null;
    }
    
    public List<SelectOption> getunSelectedValues(){
        List<SelectOption> options = new List<SelectOption>();
        List<string> tempList = new List<String>();
        tempList.addAll(leftvalues);
        tempList.sort();
        for(string s : tempList)
            options.add(new SelectOption(s,s));
        
        return options;
    }
    
    public List<SelectOption> getSelectedValues(){
        List<SelectOption> options1 = new List<SelectOption>();
        List<string> tempList = new List<String>();
        tempList.addAll(rightvalues);
        tempList.sort();
        for(String s : tempList)
            options1.add(new SelectOption(s,s));
        
        return options1;
    }    
    
    public static void customizeErrorMSg(Boolean red){
        redText = red;
        system.debug('redText---->'+redText);
      
    }
   
}