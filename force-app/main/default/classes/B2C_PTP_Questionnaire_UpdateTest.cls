@isTest(seeAllData=false)
public class B2C_PTP_Questionnaire_UpdateTest {
    
        Public @isTest static void NewQuestionnaireUpdateSaveMethod(){
        test.startTest(); 
        PageReference pageRef =Page.B2C_Questionnaire_UpdatePage;
        Test.setCurrentPage(pageRef);
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);    
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                        'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                        localeObj.Id,                                                          
                                                                        true);
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        List<Questionnaire__c> QuestList=B2C_UtilityClass.createQuestion(listProductTest);
        
        pageRef.getParameters().put('id',QuestList[0].id);
        ApexPages.StandardController sc = new ApexPages.StandardController(QuestList[0]);
        
        B2C_PTP_Questionnaire_Update newQuestionnaire_Update=new  B2C_PTP_Questionnaire_Update(sc);
        newQuestionnaire_Update.savemethod();
        
        Test.stoptest();
        
        
    }
    
       Public @isTest static void NewQuestionnaireUpdateSaveMethod1(){
        test.startTest(); 
        PageReference pageRef =Page.B2C_Questionnaire_UpdatePage;
        Test.setCurrentPage(pageRef);
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);    
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                        'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                        localeObj.Id,                                                          
                                                                        true);
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        List<Questionnaire__c> QuestList=B2C_UtilityClass.createQuestion(listProductTest);
        Questionnaire__c ques = QuestList[0];
        ques.Answering_Options__c = null;
        update ques;
        
        pageRef.getParameters().put('id',ques.id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ques);
        
        B2C_PTP_Questionnaire_Update newQuestionnaire_Update=new  B2C_PTP_Questionnaire_Update(sc);
        newQuestionnaire_Update.savemethod();
        
        Test.stoptest();
        
        
    }
    
      Public @isTest static void NewQuestionnaireUpdateSaveMethod2(){
        test.startTest(); 
        PageReference pageRef =Page.B2C_Questionnaire_UpdatePage;
        Test.setCurrentPage(pageRef);
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);    
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                        'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                        localeObj.Id,                                                          
                                                                        true);
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        List<Questionnaire__c> QuestList=B2C_UtilityClass.createQuestion(listProductTest);
        Questionnaire__c ques = QuestList[0];
        ques.Type_of_Question__c= null;
        update ques;
        
        pageRef.getParameters().put('id',ques.id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ques);
        
        B2C_PTP_Questionnaire_Update newQuestionnaire_Update=new  B2C_PTP_Questionnaire_Update(sc);
        newQuestionnaire_Update.savemethod();
        
        Test.stoptest();
    }
    
      Public @isTest static void NewQuestionnaireUpdateSaveMethod3(){
        test.startTest(); 
        PageReference pageRef =Page.B2C_Questionnaire_UpdatePage;
        Test.setCurrentPage(pageRef);
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);    
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                        'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                        localeObj.Id,                                                          
                                                                        true);
        System.assertNotEquals(null,listProducts);
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        List<Questionnaire__c> QuestList=B2C_UtilityClass.createQuestion(listProductTest);
        Questionnaire__c ques = QuestList[0];
        ques.Type_of_Question__c= 'Open-Ended';
        update ques;
        
        pageRef.getParameters().put('id',ques.id);
        ApexPages.StandardController sc = new ApexPages.StandardController(ques);
        
        B2C_PTP_Questionnaire_Update newQuestionnaire_Update=new  B2C_PTP_Questionnaire_Update(sc);
        newQuestionnaire_Update.savemethod();
        
        Test.stoptest();
        
        
    }
    

}