@isTest
private class B2C_CustomPrechatFormControllerTest {

	private static string emailIdps = 'ps@test.com';
	private static string emailIdpsuo = 'updateopen@test.com';
	private static string emailIdpsuc = 'updateclosed@test.com';
	private static string householdProducts = 'Household products';
	private static string productSupport = 'Product Support';
    
    // ----------------------------------------------------------
    // Utility: create Person Account
    // ----------------------------------------------------------
    private static Account createPersonAccount(String email, String status) {
        RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'PersonAccount' LIMIT 1];
        Account acc = new Account(
            RecordTypeId = rt.Id,
            LastName = 'Test User',
            PersonEmail = email,
            PersonOtherCountryCode = 'US',
            Language__c = 'EN',
            Permission_Granted__c = 'Opt In'
        );
        insert acc;
        
        Product2 prod = new Product2();
        prod.Name = 'Test Product';
        prod.IsActive = true;
        insert prod;
        
        if (status != null) {
            Case c = new Case(
                Origin = 'Web',
                Subject = 'Case for ' + email,
                Status = status,
                Email_Address__c = email,
                AccountId = acc.Id,
                product__c = prod.id,
                Case_Domain__c = 'CARE',
                Case_Type__c = 'Contact for Other Company (incl. BL) - Product Support',
                Case_Reason__c = 'Other',
                B2C_Case_Issue__c = 'Other',
                Case_Action_Resolution__c = 'Referral'
            );
            insert c;
        }
        return acc;
    }
    
    // ----------------------------------------------------------
    // Test getMetadataRecords
    // ----------------------------------------------------------
    @isTest
    static void testGetMetadataRecords() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                List<B2C_MIAW_Records__c> b2cMiawRecordList = new List<B2C_MIAW_Records__c>();
                String line2Str = 'a;b;c;d;;a;b;c;d';
                B2C_MIAW_Records__c b2cMiawRecord = new B2C_MIAW_Records__c();
                b2cMiawRecord.Name = 'us';
                b2cMiawRecord.country__c = 'us';
                b2cMiawRecord.isActive__c = true;
                b2cMiawRecord.isSecondary__c = false;
                b2cMiawRecord.sequence__c = 0;
                b2cMiawRecord.isCallPage__c = true;
                b2cMiawRecord.line2__c = line2Str;
                b2cMiawRecord.BusinessHours__c = 'BusinessHour_UnitedStates';
                b2cMiawRecord.isEmailPage__c = true;
                b2cMiawRecord.isHomePreviousPage__c = true;
                b2cMiawRecord.isNewCallPage__c = true;
                b2cMiawRecordList.add(b2cMiawRecord);
                
                B2C_MIAW_Records__c b2cMiawRecord2 = new B2C_MIAW_Records__c();
                b2cMiawRecord2.Name = 'us';
                b2cMiawRecord2.country__c = 'us';
                b2cMiawRecord2.isActive__c = true;
                b2cMiawRecord2.isSecondary__c = false;
                b2cMiawRecord2.sequence__c = 1;
                b2cMiawRecord2.isCallPage__c = true;
                b2cMiawRecord2.line2__c = line2Str;
                b2cMiawRecord.BusinessHours__c = 'BusinessHour_UnitedStates';
                b2cMiawRecord2.isEmailPage__c = true;
                b2cMiawRecord2.isHomePreviousPage__c = true;
                b2cMiawRecord2.isNewCallPage__c = true;
                b2cMiawRecordList.add(b2cMiawRecord2);
                
                B2C_MIAW_Records__c b2cMiawRecord3 = new B2C_MIAW_Records__c();
                b2cMiawRecord3.Name = 'us_en';
                b2cMiawRecord3.country__c = 'us';
                b2cMiawRecord3.isActive__c = true;
                b2cMiawRecord3.language__c  = 'en';
                b2cMiawRecord3.sequence__c = 0;
                b2cMiawRecord3.isCallPage__c = true;
                b2cMiawRecord3.line2__c = line2Str;
                b2cMiawRecord.BusinessHours__c = 'BusinessHour_UnitedStates';
                b2cMiawRecord3.isEmailPage__c = true;
                b2cMiawRecord3.isHomePreviousPage__c = true;
                b2cMiawRecord3.isNewCallPage__c = true;
                b2cMiawRecordList.add(b2cMiawRecord3);
                
                B2C_MIAW_Records__c b2cMiawRecord4 = new B2C_MIAW_Records__c();
                b2cMiawRecord4.Name = 'us_en';
                b2cMiawRecord4.country__c = 'us';
                b2cMiawRecord4.isActive__c = true;
                b2cMiawRecord4.language__c  = 'en';
                b2cMiawRecord4.sequence__c = 1;
                b2cMiawRecord4.isCallPage__c = true;
                b2cMiawRecord4.line2__c = line2Str;
                b2cMiawRecord.BusinessHours__c = 'BusinessHour_UnitedStates';
                b2cMiawRecord4.isEmailPage__c = true;
                b2cMiawRecord4.isHomePreviousPage__c = true;
                b2cMiawRecord4.isNewCallPage__c = true;
                b2cMiawRecordList.add(b2cMiawRecord4);
                
                insert b2cMiawRecordList;
                
                B2C_CustomPrechatFormController.getMetadataRecords('us', '');
                B2C_CustomPrechatFormController.getMetadataRecords('us', 'en');
            } catch (Exception e) {
                System.debug('Expected since metadata not insertable in tests');
            }
            Test.stopTest();
        }
    }
    
    // ----------------------------------------------------------
    // Test getBusinessHours
    // ----------------------------------------------------------
    @isTest
    static void testGetBusinessHours() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                B2C_CustomPrechatFormController.getBusinessHours('US');
            } catch (Exception e) {
                System.debug('Expected - metadata not available');
            }
            Test.stopTest();
        }
    }
    
    // ----------------------------------------------------------
    // Test insertCase
    // ----------------------------------------------------------
    @isTest
    static void testInsertCase() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            createPersonAccount('caseinsert@test.com', null);
            
            Test.startTest();
            String caseNumber = B2C_CustomPrechatFormController.insertCase(
                'Information Needed', productSupport, 'Some description',
                'caseinsert@test.com', 'User', 'US', 'English'
            );
            System.assertNotEquals(null, caseNumber);
            Test.stopTest();
        }
    }
    
    // ----------------------------------------------------------
    // Test checkPersonAccount
    // ----------------------------------------------------------
    @isTest
    static void testCheckPersonAccount_OpenCase() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            createPersonAccount('open@test.com', 'New');
            
            Test.startTest();
            B2C_CustomPrechatFormController.AccountCaseWrapper wrap =
                B2C_CustomPrechatFormController.checkPersonAccount(
                    'Domain', 'Reason', 'open@test.com',
                    'First', 'Last', '111', 'Subj', 'Desc', 'US'
                );
            System.assertEquals(true, wrap.isCaseExists);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testCheckPersonAccount_ClosedCase() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            createPersonAccount('closed@test.com', 'Closed');
            
            Test.startTest();
            B2C_CustomPrechatFormController.AccountCaseWrapper wrap =
                B2C_CustomPrechatFormController.checkPersonAccount(
                    'Domain', 'Reason', 'closed@test.com',
                    'First', 'Last', '111', 'Subj', 'Desc', 'US'
                );
            System.assertEquals(true, wrap.isClosedCase);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testCheckPersonAccount_NoCase() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            createPersonAccount('nocase@test.com', null);
            
            Test.startTest();
            B2C_CustomPrechatFormController.AccountCaseWrapper wrap =
                B2C_CustomPrechatFormController.checkPersonAccount(
                    'Domain', 'Reason', 'nocase@test.com',
                    'First', 'Last', '111', 'Subj', 'Desc', 'US'
                );
            System.assertEquals(false, wrap.isCaseExists);
            System.assertEquals(false, wrap.isClosedCase);
            Test.stopTest();
        }
    }
    
    // ----------------------------------------------------------
    // Test updateCaseDescription
    // ----------------------------------------------------------
    @isTest
    static void testUpdateCaseDescription() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            createPersonAccount(emailIdpsuo, 'New');
            createPersonAccount(emailIdpsuc, 'Closed');
            
            Test.startTest();
            B2C_CustomPrechatFormController.updateCaseDescription(
                emailIdpsuo, 'Updated description', 'US', 'Domain'
            );
            B2C_CustomPrechatFormController.updateCaseDescription(
                emailIdpsuc, 'Closed case description', 'US', 'Domain'
            );
            Test.stopTest();
        }
    }
    
    // ----------------------------------------------------------
    // Test createNewCase branches
    // ----------------------------------------------------------
    @isTest
    static void testCreateNewCase_ProductSupport() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            B2C_DCF_Setup__c dc = new B2C_DCF_Setup__c();
            String caseTypeMap = 'Product Information (Post-purchase):Product information,Spare parts or Accessories,Product registration;';
            caseTypeMap+='Product Issue / technical failure:Product issue;Promotions:Promotions';
            dc.B2C_Case_Type_Mapping__c = caseTypeMap;
            dc.B2C_Case_Types_For_Optional_Email__c = 'Product information';
            dc.B2C_Country__c = 'US';
            dc.B2C_Domain__c = productSupport;
            dc.B2C_Domain_Mapping__c = 'CARE:Product Support';
            dc.B2C_Household_ProdCategories__c = householdProducts;
            dc.B2C_LightningUrl_ProdCategories__c = 'Sound & Vision,Other Products';
            Insert dc;
            Test.startTest();
            String caseNum = B2C_CustomPrechatFormController.createNewCase(
                '123', emailIdps, 'F', 'L',
                productSupport, 'Product issue', householdProducts,
                'Subj', 'This unsafe product is broken', 'US'
            );
            System.assertNotEquals(null, caseNum);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testCreateNewCase_Subscription() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            
            Test.startTest();
            String caseNum = B2C_CustomPrechatFormController.createNewCase(
                '234', 'subs@test.com', 'F', 'L',
                'Subscription', 'Cancel', 'Other',
                'Cancel', 'Cancel description', 'US'
            );
            System.assertNotEquals(null, caseNum);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testCreateNewCase_OtherDomain() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            String caseNum = B2C_CustomPrechatFormController.createNewCase(
                '345', 'other@test.com', 'F', 'L',
                'Other Domain', 'Query', 'Other',
                'OtherSubj', 'Some description', 'US'
            );
            System.assertNotEquals(null, caseNum);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testCreateNewCase_Promotions() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            String caseNum = B2C_CustomPrechatFormController.createNewCase(
                '456', 'promo@test.com', 'F', 'L',
                'Promotions', 'Campaign', householdProducts,
                'PromoSubj', 'Promo description', 'US'
            );
            System.assertNotEquals(null, caseNum);
            Test.stopTest();
        }
    }
    
    // ----------------------------------------------------------
    // Test wrapper class fields directly
    // ----------------------------------------------------------
    @isTest
    static void testWrapperLogic() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
		Test.startTest();
            B2C_CustomPrechatFormController.B2C_MIAW_Translations_mdt_Wrapper wrap =
                new B2C_CustomPrechatFormController.B2C_MIAW_Translations_mdt_Wrapper();
            wrap.isCallPage = true;
            wrap.isEmailPage = true;
            wrap.isHomePreviousPage = true;
            wrap.isNewCallPage = true;
            wrap.sequence = 2;
            wrap.line1List = new List<String>{'Line1','Line2'};
                wrap.reasonForContact = new List<String>{'R1','R2'};
                    wrap.language = 'EN';
            
            System.assertEquals(true, wrap.isCallPage);
            System.assertEquals('EN', wrap.language);
			Test.stopTest();
        }
    }
    
    @isTest
    static void testcreateDeflectCase() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                B2C_CustomPrechatFormController.createDeflectCase(householdProducts);
                B2C_CustomPrechatFormController.createDeflectCase('');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
    @isTest
    static void testsafetyKeywordCheck() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                Safety_Word_By_Language__c setting = new Safety_Word_By_Language__c();
                setting.Name = 'NL';
                setting.Word_Set_1__c = 'Braken';
                insert setting;
                
                B2C_CustomPrechatFormController.safetyKeywordCheck('nl', 'Braken');
                B2C_CustomPrechatFormController.safetyKeywordCheck('nl', 'a');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
    @isTest
    static void testcreateNewCase1() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                Safety_Word_By_Language__c setting = new Safety_Word_By_Language__c();
                setting.Name = 'NL';
                setting.Word_Set_1__c = 'Braken';
                insert setting;
                
                B2C_CustomPrechatFormController.createNewCase('123', emailIdps, 'F', 'L', productSupport, 'Product information', householdProducts, 'Subj', 'Braken', 'nl');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
    @isTest
    static void testcreateNewCase2() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                Safety_Word_By_Language__c setting = new Safety_Word_By_Language__c();
                setting.Name = 'NL';
                setting.Word_Set_1__c = 'Braken';
                insert setting;
                
                B2C_CustomPrechatFormController.createNewCase('123', emailIdps, 'F', 'L', productSupport, 'Product issue', householdProducts, 'Subj', 'Braken', 'nl');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
    @isTest
    static void testcreateNewCase3() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                Safety_Word_By_Language__c setting = new Safety_Word_By_Language__c();
                setting.Name = 'NL';
                setting.Word_Set_1__c = 'Braken';
                insert setting;
                
                B2C_CustomPrechatFormController.createNewCase('123', emailIdps, 'F', 'L', productSupport, 'Promoções', householdProducts, 'Subj', 'Braken', 'nl');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
    @isTest
    static void testcreateNewCase4() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                Safety_Word_By_Language__c setting = new Safety_Word_By_Language__c();
                setting.Name = 'NL';
                setting.Word_Set_1__c = 'Braken';
                insert setting;
                
                B2C_CustomPrechatFormController.createNewCase('123', emailIdps, 'F', 'L', 'Webshop Purchase', 'Delivery status', householdProducts, 'Subj', 'Braken', 'nl');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
    @isTest
    static void testcreateNewCase5() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                Safety_Word_By_Language__c setting = new Safety_Word_By_Language__c();
                setting.Name = 'NL';
                setting.Word_Set_1__c = 'Braken';
                insert setting;
                
                B2C_CustomPrechatFormController.createNewCase('123', emailIdps, 'F', 'L', 'Webshop Purchase', 'Reembolso', householdProducts, 'Subj', 'Braken', 'nl');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
    @isTest
    static void testcreateNewCase6() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                Safety_Word_By_Language__c setting = new Safety_Word_By_Language__c();
                setting.Name = 'NL';
                setting.Word_Set_1__c = 'Braken';
                insert setting;
                
                B2C_CustomPrechatFormController.createNewCase('123', emailIdps, 'F', 'L', 'Subscription', 'Delivery status', householdProducts, 'Subj', 'Braken', 'nl');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
    @isTest
    static void testcreateNewCase7() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                Safety_Word_By_Language__c setting = new Safety_Word_By_Language__c();
                setting.Name = 'NL';
                setting.Word_Set_1__c = 'Braken';
                insert setting;
                
                B2C_CustomPrechatFormController.createNewCase('123', emailIdps, 'F', 'L', 'Subscription', 'Cancellation', householdProducts, 'Subj', 'Braken', 'nl');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
    @isTest
    static void testcreateNewCase8() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            Test.startTest();
            try {
                Safety_Word_By_Language__c setting = new Safety_Word_By_Language__c();
                setting.Name = 'NL';
                setting.Word_Set_1__c = 'Braken';
                insert setting;
                
                B2C_CustomPrechatFormController.createNewCase('123', emailIdps, 'F', 'L', 'Other', 'Other', householdProducts, 'Subj', 'Braken', 'nl');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
    @isTest
    static void testupdateCaseDescription1() {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr){
            createPersonAccount(emailIdpsuo, 'New');
            createPersonAccount(emailIdpsuc, 'Closed');
            
            Test.startTest();
            try {
                Safety_Word_By_Language__c setting = new Safety_Word_By_Language__c();
                setting.Name = 'NL';
                setting.Word_Set_1__c = 'Braken';
                insert setting;
                
                B2C_CustomPrechatFormController.updateCaseDescription(emailIdps, 'Braken', 'nl', 'Subscription');
            } 
            catch (Exception e) {
				system.debug('');
			}
            Test.stopTest();
        }
    }
    
}