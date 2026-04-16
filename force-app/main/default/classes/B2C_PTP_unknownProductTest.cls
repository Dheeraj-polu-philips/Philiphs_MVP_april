public class B2C_PTP_unknownProductTest {
    
    
    public static Product_Test__c checkProductCountryforUnknownProdTest(map<String,String> mapCountryCodeToLocaleId,
                                                                        List<String> userCountryList,
                                                                        set<String> userCountrySet,String strSelectedCountry,
                                                                        String strBusinessGroup){
                                                                            Product_Test__c newInstance = new Product_Test__c();
                                                                            Id profileId=userinfo.getProfileId();
                                                                            boolean enableUserInputForBusinessGroup;
                                                                            String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
                                                                            String productCountryCode;
                                                                            String unknownCountry = strSelectedCountry.substring(3);
                                                                            List<Locale__c> listLocale =[SELECT Loacle_Id__c,Country_Code__c,SFDC_Language_ID__c,
                                                                                                         PTP_Public_Group_Name__c,PTP_Public_DA_Group_Name__c,
                                                                                                         PTP_Public_PH_Group_Name__c FROM Locale__c 
                                                                                                         WHERE PTP_Public_Group_Name__c IN: userCountrySet OR
                                                                                                         PTP_Public_DA_Group_Name__c IN: userCountrySet OR 
                                                                                                         PTP_Public_PH_Group_Name__c IN: userCountrySet];
                                                                            
                                                                            if(listLocale != null && listLocale.size() >0){
                                                                                for(Locale__c localeObj : listLocale){
                                                                                    if(localeObj.Country_Code__c == unknownCountry){
                                                                                        if(userCountryList.contains(localeObj.PTP_Public_DA_Group_Name__c) && 
                                                                                           !userCountryList.contains(localeObj.PTP_Public_PH_Group_Name__c)){
                                                                                               newInstance.Product_Business_Group__c = 'DA';
                                                                                               newInstance.Product_Business_Group_Code__c = '9042';
                                                                                           }
                                                                                        else if(userCountryList.contains(localeObj.PTP_Public_PH_Group_Name__c) && 
                                                                                                !userCountryList.contains(localeObj.PTP_Public_DA_Group_Name__c)){
                                                                                                    newInstance.Product_Business_Group__c = 'PH';
                                                                                                    newInstance.Product_Business_Group_Code__c = '0000';
                                                                                                }
                                                                                        else if(userCountryList.contains(localeObj.PTP_Public_PH_Group_Name__c) && 
                                                                                                userCountryList.contains(localeObj.PTP_Public_DA_Group_Name__c)){
                                                                                                    enableUserInputForBusinessGroup= true;
                                                                                                    if(strBusinessGroup == 'DA'){
                                                                                                       newInstance.Product_Business_Group__c = 'DA';
                                                                                                       newInstance.Product_Business_Group_Code__c = '9042';  
                                                                                                    }else{
                                                                                                      newInstance.Product_Business_Group__c = 'PH';
                                                                                                      newInstance.Product_Business_Group_Code__c = '0000';   
                                                                                                    }
                                                                                                }
                                                                                    }
                                                                                }
                                                                            }
                                                                            return newInstance;
                                                                        }
    
    
    public static Boolean DisplayBusinessGroupField(map<String,String> mapCountryCodeToLocaleId,
                                                    List<String> userCountryList,
                                                    set<String> userCountrySet,String strSelectedCountry){
                                                        
                                                        Boolean displayBusinessGroupSelection = false;
                                                        Id profileId=userinfo.getProfileId();
                                                        boolean enableUserInputForBusinessGroup;
                                                        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
                                                        String productCountryCode;
                                                        String unknownCountry = '';
                                                        if(strSelectedCountry != null && strSelectedCountry != '') unknownCountry = strSelectedCountry.substring(3);
                                                        List<Locale__c> listLocale =[SELECT Loacle_Id__c,Country_Code__c,SFDC_Language_ID__c,
                                                                                     PTP_Public_Group_Name__c,PTP_Public_DA_Group_Name__c,
                                                                                     PTP_Public_PH_Group_Name__c FROM Locale__c 
                                                                                     WHERE PTP_Public_Group_Name__c IN: userCountrySet OR
                                                                                     PTP_Public_DA_Group_Name__c IN: userCountrySet OR 
                                                                                     PTP_Public_PH_Group_Name__c IN: userCountrySet];
                                                        if(listLocale != null && listLocale.size() >0){
                                                            for(Locale__c localeObj : listLocale){
                                                                if(localeObj.Country_Code__c == unknownCountry){
                                                                    if(userCountryList.contains(localeObj.PTP_Public_PH_Group_Name__c) && 
                                                                       userCountryList.contains(localeObj.PTP_Public_DA_Group_Name__c)){
                                                                           displayBusinessGroupSelection = true; 
                                                                       }
                                                                }
                                                            }
                                                        }
                                                        
                                                        return displayBusinessGroupSelection;    
                                                    }
    
    public pageReference validateOnProductTestLevel(B2C_PTP_ProductTestCreationExtension.ProductTestWrapper productTestWrapperObj,
                                           String strProductTestType,
                                           List<B2C_PTP_ProductTestCreationExtension.ReviewPlatformWrapper> listReviewPlatform,
                                           String unknownProductName,
                                           String unknownProductCTN,
                                           List<B2C_PTP_ProductTestCreationExtension.EnlistmentQuestionWrapper> listEnlistmentQuestions,
                                           Boolean ShowHybrisEnabled,
                                           Boolean ShowHybrisDiscount,
                                           List<B2C_PTP_ProductTestCreationExtension.MultiProductWrapper> listMultiPrdt,
                                           map<String, Id> mapRecordTypeNameToId,
                                           map<String,String> mapCountryCodeToLocaleId,
                                           List<String> userCountryList,
                                           set<String> userCountrySet,
                                           String strSelectedCountry,
                                           String strBusinessGroup,
                                           Boolean isUnkn,
                                           Integer multiProductCount,
                                           set<Integer> setAddedQuestion,
                                           String Product,
                                           set<Integer> removedIndex,
                                           set<Integer> removedIndex1,
                                           set<Integer> removedIndex2,
                                          set<Integer> setAddedReview,
                                          set<Integer> setAddedPrdt,
                                          Set<string> rightvalues,
                                          String strPreviewURL,
                                           String tabNumber,
                                           Product_Test__c productTest,
                                           boolean useGITab,
                                           boolean useProductTab,
                                           String unknownProductNameGI,
                                                   Boolean redText){
                                              try{
                                                  Boolean isErrorOccured =  false; 
                                                  String MinimumNum;
                                                  String MaximumNum;
                                                  Integer str=0; 
                                                  if(System.Label.B2C_PTP_AllowedNum_ProductTested_inDays.split('-').size() >0 &&
                                                     System.Label.B2C_PTP_AllowedNum_ProductTested_inDays.split('-')[0] != null && 
                                                     System.Label.B2C_PTP_AllowedNum_ProductTested_inDays.split('-')[1] != null){
                                                         MinimumNum = System.Label.B2C_PTP_AllowedNum_ProductTested_inDays.split('-')[0];
                                                         MaximumNum = System.Label.B2C_PTP_AllowedNum_ProductTested_inDays.split('-')[1];
                                                     }
                                                  
                                                  if(productTestWrapperObj.productTestObj.Test_End_Date__c < productTestWrapperObj.productTestObj.Test_Start_Date__c){
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: You are not allowed to select past date in End date.' )); 
                                                      isErrorOccured = true;
                                                      productTestWrapperObj.productTestObj.Duration_In_Days__c = 0; 
                                                  }
                                                  if(productTestWrapperObj.productTestObj.Hybris_Enabled__c == true && productTestWrapperObj.productTestObj.PDLM_Return_Product__c == true){
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: Return product can not be enabled for hybris enabled product test.' )); 
                                                      isErrorOccured = true;
                                                  }
                                                  if(!(productTestWrapperObj.productTestObj.Name != null &&
                                                       productTestWrapperObj.productTestObj.Test_Start_Date__c != null && 
                                                       productTestWrapperObj.productTestObj.Test_End_Date__c != null &&
                                                       productTestWrapperObj.productTestObj.Test_Description__c != null &&
                                                       productTestWrapperObj.productTestObj.Status__c != null &&
                                                       strProductTestType != '--None--' )){
                                                           isErrorOccured = true;
                                                           ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: All fields on General Information tab are mandatory.' ));                
                                                       }
                                                  if(productTestWrapperObj.productTestObj.No_Philips_Review__c == true && productTestWrapperObj.productTestObj.Product_Review_links_for_retailers__c != null && listReviewPlatform.size() == 1){
                                                      productTestWrapperObj.productTestObj.No_Philips_Review__c = false;
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: There is no Extra Review Platform added, please add atleast one review platform.' ));
                                                  }
                                                   if(productTestWrapperObj.productTestObj.No_Philips_Review__c == true && listReviewPlatform.size() == 0){
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: There is no Review Platform added, please add atleast one review platform.' ));
                                                  } 
                                                  if(productTestWrapperObj.productTestObj.Instruction__c == null){
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Product Test Instruction is mandatory.' ));
                                                  }
                                                  if((strProductTestType == 'Known Products' || strProductTestType == 'UnKnown Products') &&
                                                           productTestWrapperObj.productTestObj.Maximum_Number_of_Eligible_Enlistments__c == null) 
                                                  {
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: All fields on General Information tab are mandatory.' ));                
                                                  } 
                                                  if((strProductTestType == 'Known Products' || strProductTestType == 'UnKnown Products') &&
                                                          productTestWrapperObj.productTestObj.Maximum_Number_of_Eligible_Enlistments__c == 0) 
                                                  {
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: The number of allowed enlistments should be between 1 to 10,000 per product test.' ));                
                                                  }
                                                  if((strProductTestType == 'Known Products' || strProductTestType == 'UnKnown Products') &&
                                                          productTestWrapperObj.productTestObj.Maximum_Number_of_Eligible_Enlistments__c > 10000){                 
                                                              isErrorOccured = true;
                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: The number of enlistments cannot exceed 10,000 per product test.' ));                
                                                          }
                                                  if((productTestWrapperObj.productTestObj.Do_you_want_to_send_vouchers__c && productTestWrapperObj.productTestObj.Send_Voucher_Retailer_link__c == null) ||(!rightvalues.isEmpty()&& productTestWrapperObj.productTestObj.Send_Voucher_Retailer_link__c == null))
                                                  {
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: Please enter Voucher Redemption URL.' ));                
                                                  }
                                                  if( productTestWrapperObj.productTestObj.Hybris_Enabled__c &&strProductTestType != 'UnKnown Products' && (productTestWrapperObj.productTestObj.Hybris_Discount__c== null ||productTestWrapperObj.productTestObj.Hybris_Discount__c >100 || productTestWrapperObj.productTestObj.Hybris_Discount__c < 1)) 
                                                  {
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: Only digits from 1 to 100 can be allowed for the Hybris Offerlink discount.' ));                
                                                  } 
                                                   if(strProductTestType == 'UnKnown Products' && unknownProductCTN == '' || productTestWrapperObj.productTestObj.Product_will_be_tested_in_days__c == null) 
                                                  {
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: All fields on General Information tab are mandatory.' ));                
                                                  }
                                                   if((strProductTestType == 'Known Products' || strProductTestType == 'Campaign Product' || strProductTestType == 'UnKnown Products') &&
                                                          productTestWrapperObj.productTestObj.Product_will_be_tested_in_days__c != null &&(productTestWrapperObj.productTestObj.Product_will_be_tested_in_days__c < Decimal.valueOf(String.valueOf(MinimumNum)) ||productTestWrapperObj.productTestObj.Product_will_be_tested_in_days__c > Decimal.valueOf(String.valueOf(MaximumNum)))){
                                                              isErrorOccured = true;
                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: Product will be tested: enter a value between 1 and 30 days.' ));                
                                                          }
                                                 if((strProductTestType == 'Known Products' || strProductTestType == 'Campaign Product') &&  !(unknownProductName != null && productTestWrapperObj.productTestObj.Product_Description__c != null && 
                                                                                                                                                                                                  productTestWrapperObj.productTestObj.Product_Category__c != null &&
                                                                                                                                                                                                  productTestWrapperObj.productTestObj.Campaign_ID__c != null && 
                                                                                                                                                                                                  productTestWrapperObj.productTestObj.Number_of_Products__c != null)){
                                                                                                                                                                                                      isErrorOccured = true;
                                                                                                                                                                                                      productTestWrapperObj.manualAttachment.body = null;
                                                                                                                                                                                                      //productTestWrapperObj.termsAndCondition.body = null;
                                                                                                                                                                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                                                                                                                                                                  }
                                                  if(strProductTestType == 'Unknown Products' && !(unknownProductName != null &&
                                                                                                productTestWrapperObj.productTestObj.Product_Description__c != null && 
                                                                                                productTestWrapperObj.productTestObj.Product_Category__c != null &&
                                                                                                productTestWrapperObj.productTestObj.Campaign_ID__c != null && 
                                                                                                productTestWrapperObj.productTestObj.Number_of_Products__c != null
                                                                                               )){
                                                                                                   isErrorOccured = true;
                                                                                                   productTestWrapperObj.manualAttachment.body = null;
                                                                                                  // productTestWrapperObj.termsAndCondition.body = null;
                                                                                                   ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                                                                   
                                                                                               }
               
                                                 if(productTestWrapperObj.termsAndCondition.body == null)
                                                  {
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: T&C File was not uploaded. Please try again.' ));
                                                  }                                                                                                                                                 
                                                  if(strProductTestType != 'Campaign Product'  && (productTestWrapperObj.productTestObj.Tester_Profile_Specification__c == null ||
                                                                                                        productTestWrapperObj.productTestObj.Test_Process__c == null || 
                                                                                                        //   productTestWrapperObj.productTestObj.PTP_T_C__c == null ||
                                                                                                        listEnlistmentQuestions[0].enlistmentQuestion == null || listEnlistmentQuestions[0].enlistmentQuestion == '' || listEnlistmentQuestions[0].enlistmentQuestion.trim() == '' || listEnlistmentQuestions[0].enlistmentQuestion.length() == 0 ||
                                                                                                        listEnlistmentQuestions[1].enlistmentQuestion == null || listEnlistmentQuestions[1].enlistmentQuestion == '' || listEnlistmentQuestions[1].enlistmentQuestion.trim() == '' || listEnlistmentQuestions[1].enlistmentQuestion.length() == 0 ||
                                                                                                        listEnlistmentQuestions[2].enlistmentQuestion == null || listEnlistmentQuestions[2].enlistmentQuestion == '' || listEnlistmentQuestions[2].enlistmentQuestion.trim() == '' || listEnlistmentQuestions[2].enlistmentQuestion.length() == 0 ||
                                                                                                        listEnlistmentQuestions[0].typeOfQuestion == '--None--' ||
                                                                                                        listEnlistmentQuestions[1].typeOfQuestion == '--None--' ||
                                                                                                        listEnlistmentQuestions[2].typeOfQuestion == '--None--')){
                                                                                                            isErrorOccured = true;
                                                                                                            ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: PTP T&Cs, Profile, Process and first 3 enlistment questions are mandatory.' ));
                                                                                                            
                                                                                                        }      
                                                 if(strProductTestType == 'Campaign Product'  && (productTestWrapperObj.productTestObj.Tester_Profile_Specification__c == null ||
                                                                                                        productTestWrapperObj.productTestObj.Test_Process__c == null ))
                                                  {
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: PTP T&Cs, Profile, Process  and first 3 enlistment questions are mandatory.' ));
                                                      
                                                  }     
                                                   if (strProductTestType != 'Campaign Product' && listEnlistmentQuestions.size() > 3 && (listEnlistmentQuestions[3].typeOfQuestion == '--None--' || listEnlistmentQuestions[3].enlistmentQuestion == '')){
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please select a value for Type of Question in 4th row. If not needed Please delete the respective row.'));
                                                  }
                                                  if (strProductTestType != 'Campaign Product' && listEnlistmentQuestions.size() > 4 &&  (listEnlistmentQuestions[4].enlistmentQuestion == '' || listEnlistmentQuestions[4].typeOfQuestion == '--None--')){
                                                      isErrorOccured = true;
                                                      ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please select a value for Type of Question in 5th row. If not needed Please delete the respective row.' ));
                                                      
                                                  }
                                                  
                                                      if(strProductTestType == 'UnKnown Products') //UseGITTab == true
                                                      {
                                                          productTestWrapperObj.productTestObj.Hybris_Enabled__c = false;
                                                          productTestWrapperObj.productTestObj.Hybris_Discount__c = null;
                                                          ShowHybrisEnabled = false;
                                                          ShowHybrisDiscount = false;
                                                      } 
                                                      if(productTestWrapperObj.productTestObj.No_Philips_Review__c == true)// useReviewTab == true 
                                                      {
                                                          for(B2C_PTP_ProductTestCreationExtension.ReviewPlatformWrapper reviewPlatform : listReviewPlatform){                                                       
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
                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Added review platform do not have either platform name or the review URL. Please add it in atleast one.' ));
                                                          }
                                                      } 
                                                      // Changes done to handle validations for multiple product data US300931 and 334081 @ Rahul Sharma                                    
                                                      if(listMultiPrdt.size() > 0)//useProductTab == true && 
                                                      {
                                                          for (Integer i = 0; i<listMultiPrdt.size(); i++)
                                                          {
                                                              
                                                              if(i == 0 && listMultiPrdt[i].prdtCTN == unknownProductCTN && strProductTestType == 'Unknown Products')
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: 2 or more Product Have Same Product CTN, Please ensure product CTNS are unique' ));
                                                              }
                                                              else if(i == 1 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtCTN == listMultiPrdt[i-1].prdtCTN || listMultiPrdt[i].prdtCTN == unknownProductCTN))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: 2 or more Product Have Same Product CTN, Please ensure product CTNS are unique' ));
                                                              }
                                                              else if(i == 2 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtCTN== listMultiPrdt[i-1].prdtCTN || listMultiPrdt[i].prdtCTN == listMultiPrdt[i-2].prdtCTN || listMultiPrdt[i].prdtCTN == unknownProductCTN))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: 2 or more Product Have Same Product CTN, Please ensure product CTNS are unique' ));
                                                              }
                                                              else if(i == 3 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtCTN == listMultiPrdt[i-1].prdtCTN || listMultiPrdt[i].prdtCTN == listMultiPrdt[i-2].prdtCTN || listMultiPrdt[i].prdtCTN == listMultiPrdt[i-3].prdtCTN || listMultiPrdt[i].prdtCTN == unknownProductCTN))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: 2 or more Product Have Same Product CTN, Please ensure product CTNS are unique' ));
                                                              }
                                                              else if(i == 0 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 1 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null))))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 2 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName == '' || listMultiPrdt[i-2].prdtName == null) && listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null))))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 3 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName == '' || listMultiPrdt[i-2].prdtName == null) && listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null)) || ((listMultiPrdt[i-3].prdtName == '' || listMultiPrdt[i-3].prdtName == null) && listMultiPrdt[i-3].prdtCTN != '' && (listMultiPrdt[i-3].prdtDes != '' || listMultiPrdt[i-3].prdtDes != null)) ))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 0 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN == '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 1 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN == '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN == '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null))))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 2 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN == '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN == '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && listMultiPrdt[i-2].prdtCTN == '' && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null))))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 3 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN == '' && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN == '' && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && listMultiPrdt[i-2].prdtCTN == '' && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null))|| ((listMultiPrdt[i-3].prdtName != '' || listMultiPrdt[i-3].prdtName != null) && listMultiPrdt[i-3].prdtCTN == '' && (listMultiPrdt[i-3].prdtDes != '' || listMultiPrdt[i-3].prdtDes != null)) ))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 0 && strProductTestType == 'Unknown Products' && (listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 1 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null))))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 2 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null)) || ((listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtDes == '' || listMultiPrdt[i-2].prdtDes == null))))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 3 && strProductTestType == 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && listMultiPrdt[i].prdtCTN != '' && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null)) || ((listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtDes == '' || listMultiPrdt[i-2].prdtDes == null))|| ((listMultiPrdt[i-3].prdtName != '' || listMultiPrdt[i-3].prdtName != null) && listMultiPrdt[i-3].prdtCTN != '' && (listMultiPrdt[i-3].prdtDes == '' || listMultiPrdt[i-3].prdtDes == null)) ))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 0 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && strProductTestType != 'Unknown Products' && (listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 1 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || ((listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null))))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 2 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && productTestWrapperObj.productTestObj.Campaign_ID_3__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || (listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null)) || (listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && (listMultiPrdt[i-2].prdtDes == '' || listMultiPrdt[i-2].prdtDes == null))))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 3 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && productTestWrapperObj.productTestObj.Campaign_ID_3__c != null && productTestWrapperObj.productTestObj.Campaign_ID_4__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName != '' || listMultiPrdt[i].prdtName != null) && (listMultiPrdt[i].prdtDes == '' || listMultiPrdt[i].prdtDes == null)) || (listMultiPrdt[i-1].prdtCTN != '' && (listMultiPrdt[i-1].prdtName != '' || listMultiPrdt[i-1].prdtName != null) && (listMultiPrdt[i-1].prdtDes == '' || listMultiPrdt[i-1].prdtDes == null)) || (listMultiPrdt[i-2].prdtCTN != '' && (listMultiPrdt[i-2].prdtName != '' || listMultiPrdt[i-2].prdtName != null) && (listMultiPrdt[i-2].prdtDes == '' || listMultiPrdt[i-2].prdtDes == null))|| (listMultiPrdt[i-3].prdtCTN != '' && (listMultiPrdt[i-3].prdtName != '' || listMultiPrdt[i-3].prdtName != null) && (listMultiPrdt[i-3].prdtDes == '' || listMultiPrdt[i-3].prdtDes == null)) ))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 0 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && strProductTestType != 'Unknown Products' && (listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 1 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null))))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 2 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && productTestWrapperObj.productTestObj.Campaign_ID_3__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName == '' || listMultiPrdt[i-2].prdtName == null) && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null))))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                              else if(i == 3 && productTestWrapperObj.productTestObj.Campaign_ID_1__c != null && productTestWrapperObj.productTestObj.Campaign_ID_2__c != null && productTestWrapperObj.productTestObj.Campaign_ID_3__c != null && productTestWrapperObj.productTestObj.Campaign_ID_4__c != null && strProductTestType != 'Unknown Products' && (((listMultiPrdt[i].prdtName == '' || listMultiPrdt[i].prdtName == null) && (listMultiPrdt[i].prdtDes != '' || listMultiPrdt[i].prdtDes != null)) || ((listMultiPrdt[i-1].prdtName == '' || listMultiPrdt[i-1].prdtName == null) && (listMultiPrdt[i-1].prdtDes != '' || listMultiPrdt[i-1].prdtDes != null)) || ((listMultiPrdt[i-2].prdtName == '' || listMultiPrdt[i-2].prdtName == null) && (listMultiPrdt[i-2].prdtDes != '' || listMultiPrdt[i-2].prdtDes != null)) || ((listMultiPrdt[i-3].prdtName == '' || listMultiPrdt[i-3].prdtName == null) && (listMultiPrdt[i-3].prdtDes != '' || listMultiPrdt[i-3].prdtDes != null)) ))
                                                              {
                                                                  isErrorOccured = true;
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Product Tab: All fields on Product tab are mandatory.' ));
                                                              }
                                                          }
                                                          
                                                      }
                                                      Id recTypeId;
                                                      boolean isCountryValid = false;
                                                      if(strProductTestType != null && mapRecordTypeNameToId != null && mapRecordTypeNameToId.containsKey(strProductTestType)){
                                                          recTypeId = mapRecordTypeNameToId.get(strProductTestType);
                                                          //if selected product is known
                                                          if(strProductTestType == 'Known Products' ||strProductTestType == 'Campaign Product'){
                                                              if(productTestWrapperObj.productTestObj.Product__c != null){
                                                                  //check country validation
                                                                  ApexPages.StandardController sc = new ApexPages.StandardController(productTest);
                                                                  //this.productTest   = (Product_Test__c)sc.getRecord();
                                                                  B2C_PTP_ProductTestCreationExtension PrdTestExtension= new B2C_PTP_ProductTestCreationExtension(sc);
                                                                  isCountryValid  = PrdTestExtension.checkProductCountryValidation(productTestWrapperObj,mapCountryCodeToLocaleId );
                                                                  // system.debug('isCountryValid '+isCountryValid);
                                                              }else{
                                                                  isCountryValid =true;
                                                              }                            
                                                          }
                                                          
                                                          if(strProductTestType == 'Unknown Products'){
                                                              Product_Test__c check= checkProductCountryforUnknownProdTest(mapCountryCodeToLocaleId,userCountryList,
                                                                                                                           userCountrySet,strSelectedCountry,strBusinessGroup);
                                                              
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
                                                          if(isCountryValid == false){
                                                              isErrorOccured = true;
                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'General Information Tab: You are not allowed to select product as you dont have access to this product business group.' ));                
                                                          } 
                                                          else
                                                          {
                                                              //Changes for US230541 : save logic added for eligible answers
                                                              productTestWrapperObj.productTestObj.recordtypeId = recTypeId;
                                                              if(Product != '--None--')//useFileTab == true &&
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
                                                              for(B2C_PTP_ProductTestCreationExtension.EnlistmentQuestionWrapper enlistQ : listEnlistmentQuestions){                                                       
                                                                  setAddedQuestion.add(enlistQ.questionNumber); 
                                                              }
                                                              Boolean clear4 = true;
                                                              Boolean clear5 = true;
                                                              Boolean clear6 = true;
                                                              Boolean clear7 = true;
                                                              Boolean clear8 = true;
                                                              Boolean clear9 = true;
                                                              for(B2C_PTP_ProductTestCreationExtension.EnlistmentQuestionWrapper enlistQ : listEnlistmentQuestions){                                                       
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
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please do not enter duplicate Eligible Answer for Question 1.' ));  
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
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please do not enter duplicate Eligible Answer for Question 2.' ));  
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
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please do not enter duplicate Eligible Answer for Question 3.' ));  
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
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please do not enter duplicate Eligible Answer for Question 4.' ));  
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
                                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please do not enter duplicate Eligible Answer for Question 5.' ));  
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
                                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please do not enter duplicate Eligible Answer for Question 6.' ));  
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
                                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please do not enter duplicate Eligible Answer for Question 7.' ));  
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
                                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Enlistment Tab: Please do not enter duplicate Eligible Answer for Question 8.' ));  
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
                                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please do not enter duplicate Eligible Answer for Question 9.' ));  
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
                                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Enlistment Tab: Please do not enter duplicate Eligible Answer for Question 10.' ));  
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
                                                              for(B2C_PTP_ProductTestCreationExtension.MultiProductWrapper prdt : listMultiPrdt){                                                       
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
                                                              for(B2C_PTP_ProductTestCreationExtension.ReviewPlatformWrapper reviewPlatform : listReviewPlatform){  
                                                                  
                                                                  setAddedReview.add(reviewPlatform.ReviewNumber); 
                                                                  for(B2C_PTP_ProductTestCreationExtension.MultiProductWrapper prdt : listMultiPrdt){  
                                                                      setAddedPrdt.add(prdt.prdtNo);
                                                                  }  
                                                                  //single product  && useReviewTab == true
                                                                  if(!setAddedPrdt.contains(1) && !setAddedPrdt.contains(2) && !setAddedPrdt.contains(3) && !setAddedPrdt.contains(4)){
                                                                      if(reviewPlatform.ReviewNumber == 2){
                                                                          if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                                              isErrorOccured = true;
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill Submission URL and Platform name for retailer 1 review'));
                                                                          }else{
                                                                              productTestWrapperObj.productTestObj.Platform_Name_2__c = reviewPlatform.ReviewName;
                                                                              productTestWrapperObj.productTestObj.Retailer_Review_Link_2__c = reviewPlatform.ReviewURL;
                                                                          }   
                                                                      }
                                                                      if(reviewPlatform.ReviewNumber == 3){
                                                                          if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                                              isErrorOccured = true;
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill Submission URL and Platform name for retailer 2 review'));
                                                                          }else{
                                                                              productTestWrapperObj.productTestObj.Platform_Name_3__c = reviewPlatform.ReviewName;
                                                                              productTestWrapperObj.productTestObj.Retailer_Review_Link_3__c = reviewPlatform.ReviewURL;
                                                                          }   
                                                                      }
                                                                      if(reviewPlatform.ReviewNumber == 4){
                                                                          if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                                              isErrorOccured = true;
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill Submission URL and Platform name for retailer 3 review'));
                                                                          }else{
                                                                              productTestWrapperObj.productTestObj.Platform_Name_4__c = reviewPlatform.ReviewName;
                                                                              productTestWrapperObj.productTestObj.Retailer_Review_Link_4__c = reviewPlatform.ReviewURL;
                                                                          }   
                                                                      }
                                                                      if(reviewPlatform.ReviewNumber == 5){
                                                                          if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                                              isErrorOccured = true;
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill Submission URL and Platform name for retailer 4 review'));
                                                                          }else{
                                                                              productTestWrapperObj.productTestObj.Platform_Name_5__c = reviewPlatform.ReviewName;
                                                                              productTestWrapperObj.productTestObj.Retailer_Review_Link_5__c = reviewPlatform.ReviewURL;
                                                                          }   
                                                                      }
                                                                      if(reviewPlatform.ReviewNumber == 6){
                                                                          if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                                              isErrorOccured = true;
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill Submission URL and Platform name for retailer 5 review'));
                                                                          }else{
                                                                              productTestWrapperObj.productTestObj.Platform_Name_6__c = reviewPlatform.ReviewName;
                                                                              productTestWrapperObj.productTestObj.Retailer_Review_Link_6__c = reviewPlatform.ReviewURL;
                                                                          }   
                                                                      }
                                                                      if(reviewPlatform.ReviewNumber == 7){
                                                                          if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                                              isErrorOccured = true;
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill Submission URL and Platform name for retailer 6 review'));
                                                                          }else{
                                                                              productTestWrapperObj.productTestObj.Platform_Name_7__c = reviewPlatform.ReviewName;
                                                                              productTestWrapperObj.productTestObj.Retailer_Review_Link_7__c = reviewPlatform.ReviewURL;
                                                                          }   
                                                                      }
                                                                      if(reviewPlatform.ReviewNumber == 8){
                                                                          if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                                              isErrorOccured = true;
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill Submission URL and Platform name for retailer 7 review'));
                                                                          }else{
                                                                              productTestWrapperObj.productTestObj.Platform_Name_8__c = reviewPlatform.ReviewName;
                                                                              productTestWrapperObj.productTestObj.Retailer_Review_Link_8__c = reviewPlatform.ReviewURL;
                                                                          }   
                                                                      }
                                                                      if(reviewPlatform.ReviewNumber == 9){
                                                                          if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                                              isErrorOccured = true;
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill Submission URL and Platform name for retailer 8 review'));
                                                                          }else{
                                                                              productTestWrapperObj.productTestObj.Platform_Name_9__c = reviewPlatform.ReviewName;
                                                                              productTestWrapperObj.productTestObj.Retailer_Review_Link_9__c = reviewPlatform.ReviewURL;
                                                                          }   
                                                                      }
                                                                      if(reviewPlatform.ReviewNumber == 10){
                                                                          if(string.isBlank(reviewPlatform.ReviewURL) ||  string.isBlank(reviewPlatform.ReviewName)){
                                                                              isErrorOccured = true;
                                                                              ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill Submission URL and Platform name for retailer 9 review'));
                                                                          }else{
                                                                              productTestWrapperObj.productTestObj.Platform_Name_10__c = reviewPlatform.ReviewName;
                                                                              productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c = reviewPlatform.ReviewURL;
                                                                          }   
                                                                      }
                                                                  }
                                                                  //product 2    && useReviewTab == true 
                                                                  if(setAddedPrdt.contains(1)  && !setAddedPrdt.contains(2) && !setAddedPrdt.contains(3) && !setAddedPrdt.contains(4)){	
                                                                      if(reviewPlatform.ReviewNumber == 2 )
                                                                      {
                                                                          if(string.isBlank(reviewPlatform.ReviewURL) || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2) ||
                                                                             string.isBlank(reviewPlatform.ReviewName)){
                                                                                 isErrorOccured = true;
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 1 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 2 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 3 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 4 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 5 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 6 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 7 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 8 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 9 review in Review platform tab'));
                                                                             }else{
                                                                                 productTestWrapperObj.productTestObj.Platform_Name_10__c = reviewPlatform.ReviewName;
                                                                                 productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c = reviewPlatform.ReviewURL;
                                                                                 productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                                             }
                                                                      }
                                                                      
                                                                      
                                                                  }
                                                                  //product 3  && useReviewTab == true
                                                                  if(setAddedPrdt.contains(2) && !setAddedPrdt.contains(3) && !setAddedPrdt.contains(4)){
                                                                      
                                                                      if(reviewPlatform.ReviewNumber == 2 )
                                                                      {
                                                                          if(string.isBlank(reviewPlatform.ReviewURL)
                                                                             || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                                                             || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                                                             ||string.isBlank(reviewPlatform.ReviewName)){
                                                                                 isErrorOccured = true;
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 1 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 2 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 3 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 4 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 5 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 6 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 7 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 8 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 9 review in Review platform tab'));
                                                                             }else{
                                                                                 productTestWrapperObj.productTestObj.Platform_Name_10__c = reviewPlatform.ReviewName;
                                                                                 productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c = reviewPlatform.ReviewURL;
                                                                                 productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                                                 productTestWrapperObj.productTestObj.Retailer_Review_Link_10_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                                             }
                                                                      }
                                                                      
                                                                      
                                                                  }
                                                                  //product 4  && useReviewTab == true
                                                                  if(setAddedPrdt.contains(3)&& !setAddedPrdt.contains(4) ){
                                                                      
                                                                      if(reviewPlatform.ReviewNumber == 2 )
                                                                      {
                                                                          if(string.isBlank(reviewPlatform.ReviewURL)
                                                                             || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                                                             || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                                                             || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                                                             ||string.isBlank(reviewPlatform.ReviewName)){
                                                                                 isErrorOccured = true;
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 1 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 2 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 3 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 4 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 5 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 6 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 7 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 8 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 9 review in Review platform tab'));
                                                                             }else{
                                                                                 productTestWrapperObj.productTestObj.Platform_Name_10__c = reviewPlatform.ReviewName;
                                                                                 productTestWrapperObj.productTestObj.Retailer_Review_Link_10__c = reviewPlatform.ReviewURL;
                                                                                 productTestWrapperObj.productTestObj.Retailer_Review_Link_10_1__c = reviewPlatform.ReviewPlatformURLPrd2;
                                                                                 productTestWrapperObj.productTestObj.Retailer_Review_Link_10_2__c = reviewPlatform.ReviewPlatformURLPrd3; 
                                                                                 productTestWrapperObj.productTestObj.Retailer_Review_Link_10_3__c = reviewPlatform.ReviewPlatformURLPrd4; 
                                                                             }
                                                                      }
                                                                      
                                                                  }
                                                                  //product 5  && useReviewTab == true
                                                                  if(setAddedPrdt.contains(4)){
                                                                      
                                                                      if(reviewPlatform.ReviewNumber == 2 )
                                                                      {
                                                                          if(string.isBlank(reviewPlatform.ReviewURL)
                                                                             || string.isBlank(reviewPlatform.ReviewPlatformURLPrd2)
                                                                             || string.isBlank(reviewPlatform.ReviewPlatformURLPrd3)
                                                                             || string.isBlank(reviewPlatform.ReviewPlatformURLPrd4)
                                                                             || string.isBlank(reviewPlatform.ReviewPlatformURLPrd5)
                                                                             ||string.isBlank(reviewPlatform.ReviewName)){
                                                                                 isErrorOccured = true;
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 1 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 2 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 3 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 4 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 5 review in Review platform tab'));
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
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 6 review in Review platform tab'));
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
                                                                                 isErrorOccured = true;
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 7 review in Review platform tab'));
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
                                                                                 isErrorOccured = true;
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 8 review in Review platform tab'));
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
                                                                                 isErrorOccured = true;
                                                                                 ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Review Platform Tab: Please fill all details in retailer 9 review in Review platform tab'));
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
                                                              productTestWrapperObj.productTestObj.Send_discount_code__c=rightvalues.toString().replace(',',';').replace('{','').replace('}','');
                                                              
                                                          }
                                                      }
                                                  if(isErrorOccured == true){
                                                      isErrorOccured = true;
                                                      redText = true;
                                                      B2C_PTP_ProductTestCreationExtension.customizeErrorMSg(redText);
                                                      //ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'Your changes were not saved!' ));                
                                                  }
                                                      if(isErrorOccured == false){
                                                          upsert productTestWrapperObj.productTestObj;    
                                                          List<Attachment> listAtt = new List<Attachment>();
                                                          List<Attachment> listAttRemove = new List<Attachment>();//disableGIT == true && 
                                                          if(strProductTestType != 'Campaign Product'){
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
                                                              }  catch(DMLException exc){
                                                                  //catch any exception which prevents save action
                                                                  String exceptionMessage = exc.getDmlMessage(0);
                                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , exceptionMessage ));
                                                              }finally { 
                                                                  productTestWrapperObj.termsAndCondition = new Attachment();
                                                                  productTestWrapperObj.termsAndCondition = productTestWrapperObj.termsAndCondition;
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
                                                          ApexPages.StandardController sc = new ApexPages.StandardController(productTest);
                                                          //this.productTest   = (Product_Test__c)sc.getRecord();
                                                          B2C_PTP_ProductTestCreationExtension PrdTestExtension= new B2C_PTP_ProductTestCreationExtension(sc);
                                                          strPreviewURL = PrdTestExtension.PreviewLink();
                                                          Pagereference ref = new Pagereference('/apex/B2C_PTP_ProductTestCreation?id='+productTestWrapperObj.productTestObj.Id+'&tab='+ tabNumber);
                                                          ref.setRedirect(true);                            
                                                           return ref;
                                                          
                                                          
                                                      }                            
                                                     
                                                 
                                              }
                                              catch(DMLException exc){
                                                  String exceptionMessage = exc.getDmlMessage(0);
                                                  system.debug('***exceptionMessage  in catch dml:'+exceptionMessage );
                                                  system.debug('***exceptionMessage  in catch dml:'+exc.getLineNumber());
                                                  
                                                  ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , exceptionMessage ));
                                              }catch(Exception exc){
                                                  //catch any exception which prevents save action
                                                  String exceptionMessage = exc.getMessage();   
                                                  system.debug('*** exceptionMessage :'+exceptionMessage );  
                                                  ApexPages.addMessage(new ApexPages.Message(ApexPages.SEVERITY.ERROR ,exceptionMessage ));
                                              }
                                               return null;
                 
}
}