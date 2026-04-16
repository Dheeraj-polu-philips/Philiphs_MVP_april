/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   28-May-2018
* Description   :   Test Class to call Tree troubleshooting class B2C_Troubleshooting_Tree_Controller_XC
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Pavan ME          28-May-2018       Created  
*****************************************************************************************/

@isTest
public class B2C_Troubleshooting_Tree_Cont_Test_XC {
    @isTest
    public static void caseCreattion()
    {
        Product2 productDetails = new Product2();
        productDetails.Name = 'TestingSkinCare';
        productDetails.Product_Type__c = 'TestType';
        productDetails.Category__c = 'TestCategory';
        productDetails.SubCategory__c = 'TestSubCategory';
        productDetails.Group__c = 'TestGroup';
        productDetails.ProductCode = 'TestCode';
        productDetails.SubCategory_Code__c = 'TestCategory';
        insert productDetails;
        system.debug('****productDetails:'+productDetails.Id);
        
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account personAccount = new Account();
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.FirstName = 'James';
        personAccount.LastName = 'Harrison';
        personAccount.PersonEmail = 'pavan_pavan@mail.com';
        personAccount.Phone='1234567890';
        personAccount.AccountNumber='98765';
        personAccount.PersonOtherPostalCode='567';
        personAccount.BillingCountry = 'Netherlands';
        personAccount.PersonMailingCountry = 'Netherlands';
        personAccount.PersonOtherCountry = 'Netherlands';
        personAccount.ShippingCountry = 'Netherlands';
        personAccount.UUID__c='1b9f67c1-9b06-4d55-8e07-3b44937f4d7b';
        personAccount.PersonOtherCountry = 'Netherlands';
        personAccount.PersonMobilePhone = '1234567890';
        insert personAccount;
        system.debug('****personAccount:'+personAccount.Id);
        
        recordType prodRT = [SELECT Id FROM RecordType WHERE sObjectType='Case' AND Name='Products'];
          system.debug('****prodRT :'+prodRT);
          case cs = new case();
            cs.RecordTypeId = prodRT.id;
            cs.Subject = 'new case';
            cs.Origin = 'web';
            cs.Status = 'New';
            cs.Case_Domain__c = 'CARE';
            cs.Case_Reason__c = 'Product Issue';
            cs.Case_Type__c = 'Product related';
            cs.AccountId = personAccount.id;
            cs.Product__c = productDetails.id;
            cs.Symptom_code_required__c = true;
            cs.No_Info_Account__c =true;
            cs.Symptom_Code_1__c = 'Nonfunctioning';
            cs.Symptom_Code_2__c ='Testing';
            cs.Symptom_Code_3__c ='Overheating';
            cs.Symptom_Key__c = 'Testing Purpose';
            cs.Additional_Information__c = 'Additional Information';
            cs.Follow_Up_Questions__c ='Questions';
            system.debug('****cs:'+cs);
        insert cs;
        system.debug('****cs:'+cs.Id);
        
        Trouble_shooting_Tree_XC__c troubleShoot = new Trouble_shooting_Tree_XC__c();
        
            troubleShoot.Country_XC__c = 'NL';
            troubleShoot.Product_Category_XC__c = 'TestCategory';
            troubleShoot.Complaint_XC__c = 'TestComplaint';
            troubleShoot.Diagnostic_Question_XC__c = 'Hi How are you';
            troubleShoot.Question_Number_XC__c = 1;
            troubleShoot.Answer_XC__c = 'I am doing good';
            troubleShoot.Local_Policy_Process_XC__c = 'No Policy';
            troubleShoot.Resolution_Answer__c = 'Yes';
            
        
        insert troubleShoot;
        Account act = new Account();
        act.LastName = 'Test';
        insert act;
        
        product2 pr = new product2();
        pr.Name='Test';
        insert pr;
        
        Asset ast = new Asset();
        ast.Name = 'Test';
        ast.AccountId = act.id;
        ast.Product2Id = pr.Id;
        insert ast;
        
       
        
        Contact con = new Contact();
        con.LastName = 'Test1';
        insert con;
        string SelectRec = ast.id;
        
        test.startTest();
        B2C_Troubleshooting_Tree_Controller_XC.getselectOptions();
        B2C_Troubleshooting_Tree_Controller_XC.getCaseCountry(cs.Id);
        B2C_Troubleshooting_Tree_Controller_XC.getAccntEmail(cs.Id);
        B2C_Troubleshooting_Tree_Controller_XC.getCaseComplaints('NL','TestCategory');
        B2C_Troubleshooting_Tree_Controller_XC.getLegalPolicy('NL', troubleShoot.Product_Category_XC__c,troubleShoot.Complaint_XC__c);
        B2C_Troubleshooting_Tree_Controller_XC.getProdCategories('NL');
        B2C_Troubleshooting_Tree_Controller_XC.getIntProdCat(cs.Id);
        B2C_Troubleshooting_Tree_Controller_XC.getQuest('NL', troubleShoot.Product_Category_XC__c,troubleShoot.Complaint_XC__c,1);
        
        //Code added by Aarti : 130618 Troubleshoot changes : 3rd Dec 2018
        List<B2C_Troubleshooting_Tree_Controller_XC.TTQuestionAnswersWrapper> ttQuestionAnswersWrapperList 
            = new List<B2C_Troubleshooting_Tree_Controller_XC.TTQuestionAnswersWrapper>();
        ttQuestionAnswersWrapperList.add(new B2C_Troubleshooting_Tree_Controller_XC.TTQuestionAnswersWrapper('Question 1','Yes','1'));
        ttQuestionAnswersWrapperList.add(new B2C_Troubleshooting_Tree_Controller_XC.TTQuestionAnswersWrapper('Question 2','No','2'));
        ttQuestionAnswersWrapperList.add(new B2C_Troubleshooting_Tree_Controller_XC.TTQuestionAnswersWrapper('Question 3','Yes','3'));
        ttQuestionAnswersWrapperList.add(new B2C_Troubleshooting_Tree_Controller_XC.TTQuestionAnswersWrapper('Question 4','No','4'));
        ttQuestionAnswersWrapperList.add(new B2C_Troubleshooting_Tree_Controller_XC.TTQuestionAnswersWrapper('Question 5','Yes','5'));
        ttQuestionAnswersWrapperList.add(new B2C_Troubleshooting_Tree_Controller_XC.TTQuestionAnswersWrapper('Question 6','No','6'));
        ttQuestionAnswersWrapperList.add(new B2C_Troubleshooting_Tree_Controller_XC.TTQuestionAnswersWrapper('Question 7','Yes','7'));
        ttQuestionAnswersWrapperList.add(new B2C_Troubleshooting_Tree_Controller_XC.TTQuestionAnswersWrapper('Question 8','No','8'));
        String TTQuestionAnswersWrapperStr = JSON.serialize(ttQuestionAnswersWrapperList);
        //Code end
        Date todayDate = Date.today();
        B2C_Troubleshooting_Tree_Controller_XC.createTask(cs.id,'Test', 'Test', 'Yes', 'Test', 
                                  'Test', 'Test', 'Test', 'Test', 'Yes',
                                  'Test', 'Yes', 'Yes', 'GB',
                                  'pavan_pavan@mail.com',TTQuestionAnswersWrapperStr,'Healthy White toothbrushes',true, 'Faulty Brush Head',String.valueOf(todayDate)  );
        B2C_Troubleshooting_Tree_Controller_XC.getcaseData(cs.id,'Test','Test',TTQuestionAnswersWrapperStr,cs.Id,'Offer Replacement Voucher');
        test.stopTest();   
        system.assertEquals(troubleShoot.Country_XC__c, 'NL', 'Success');
        
        //Code added by Aarti : 130618 Troubleshoot changes : 3rd Dec 2018
        List<Task> taskList = [Select Id, TT_Question_1__c, TT_Question_2__c, TT_Question_3__c, TT_Question_4__c, TT_Question_5__c, TT_Question_6__c, TT_Question_7__c, TT_Question_8__c,
                                           TT_Answer_1__c, TT_Answer_2__c, TT_Answer_3__c, TT_Answer_4__c, TT_Answer_5__c, TT_Answer_6__c, TT_Answer_7__c, TT_Answer_8__c 
                                           From Task Where WhatID =: cs.Id];
        if(taskList != null && !taskList.isEmpty()){
            system.assertNotEquals(taskList.size(),0);
            system.assertEquals(taskList.size(),1);
            Task taskObj = taskList[0];
            system.assertEquals(taskObj.TT_Question_1__c,'Question 1');
            system.assertEquals(taskObj.TT_Question_2__c,'Question 2');
            system.assertEquals(taskObj.TT_Question_3__c,'Question 3');
            system.assertEquals(taskObj.TT_Question_4__c,'Question 4');
            system.assertEquals(taskObj.TT_Question_5__c,'Question 5');
            system.assertEquals(taskObj.TT_Question_6__c,'Question 6');
            system.assertEquals(taskObj.TT_Question_7__c,'Question 7');
            system.assertEquals(taskObj.TT_Question_8__c,'Question 8');
            system.assertEquals(taskObj.TT_Answer_1__c,'Yes');
            system.assertEquals(taskObj.TT_Answer_2__c,'No');
            system.assertEquals(taskObj.TT_Answer_3__c,'Yes');
            system.assertEquals(taskObj.TT_Answer_4__c,'No');
            system.assertEquals(taskObj.TT_Answer_5__c,'Yes');
            system.assertEquals(taskObj.TT_Answer_6__c,'No');
            system.assertEquals(taskObj.TT_Answer_7__c,'Yes');
            system.assertEquals(taskObj.TT_Answer_8__c,'No');
        }  
        //Code end                            
    }

}