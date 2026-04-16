/*Test class for B2C_PTP_NewQuestionnaireController 
 * User Story US210651
  */

@isTest(seeAllData=false)
public class B2C_PTP_NewQuestionnaireControllerTest {

    
    
    Public @isTest static void NewQuestionnaireControllerTestMethod()
    {
        test.startTest();
         PageReference pageRef = Page.B2C_PTP_NewQuestionnaire;

       List<Product2> prod= B2C_UtilityClass.createProductRecord();
       System.assertNotEquals(null,prod);
        List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
        System.assertNotEquals(null,prod[0].Id);
        Test.setCurrentPage(pageRef);

         pageRef.getParameters().put('id',prodTest[0].id);
         pageRef.getParameters().put('batch',null);
        List<Questionnaire__c> QuestList=B2C_UtilityClass.createQuestion(prodTest);
        QuestList[1].Type_of_Question__c = 'Multiple Choice' ;
        update QuestList;
    ApexPages.StandardController sc = new ApexPages.StandardController(prodTest[0]);
       B2C_PTP_NewQuestionnaireController NewQuestionnaireController=new B2C_PTP_NewQuestionnaireController(sc);
       //Calling the add row method
        NewQuestionnaireController.addRow();
        
        //creating an additional add row method to delete it in the next step
         NewQuestionnaireController.addRow();
       
       // deleting the additional wor created earlier
        pageRef.getParameters().put('rowIndex','1');
         NewQuestionnaireController.deleteRow();
        
        //calling the makeVisible() method
        NewQuestionnaireController.makeVisible();
        System.assertNotEquals(null,NewQuestionnaireController.QuestionWrapper);
       
        //calling the save1Method
        NewQuestionnaireController.save1();
            System.assert(NewQuestionnaireController.newQuestionList!=null);
     
        //calling the createQuestion() method from the utility class, and deleting it by calling the deletequestion() method

        NewQuestionnaireController.questionid=QuestList[0].Id;
         NewQuestionnaireController.deletequestion();
        
      //calling the update question method
         NewQuestionnaireController.updatequestion();
        
        test.stopTest();
    }
    
   Public @isTest static void NewQuestionnaireController2TestMethod()
    {
        test.startTest();
         PageReference pageRef = Page.B2C_PTP_NewQuestionnaire;

       List<Product2> prod= B2C_UtilityClass.createProductRecord();
       System.assertNotEquals(null,prod);
        List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
          // List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
          //  prodTest[1].Product_Imge_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
       // update prodTest;
        System.assertNotEquals(null,prod[0].Id);
        Test.setCurrentPage(pageRef);
         Locale__c  localeObj = B2C_UtilityClass.createLocale(true);    
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            System.assertNotEquals(null,listProducts);
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
         List<Questionnaire__c> QuestList=B2C_UtilityClass.createQuestion(listProductTest);
        QuestList[0].Question__c= '' ;
        QuestList[0].Type_of_Question__c = 'Multiple Choice' ;
        update QuestList;

   pageRef.getParameters().put('id',listProductTest[0].id);
    pageRef.getParameters().put('batch','hdhd');
    ApexPages.StandardController sc = new ApexPages.StandardController(listProductTest[0]);
       B2C_PTP_NewQuestionnaireController NewQuestionnaireController=new B2C_PTP_NewQuestionnaireController(sc);
       
      //product_test_Id;
       //Calling the add row method
        NewQuestionnaireController.addRow();
        
        //creating an additional add row method to delete it in the next step
         NewQuestionnaireController.addRow();
       
       // deleting the additional wor created earlier
        pageRef.getParameters().put('rowIndex','1');
         NewQuestionnaireController.deleteRow();
        
        //calling the makeVisible() method
        NewQuestionnaireController.makeVisible();
        System.assertNotEquals(null,NewQuestionnaireController.QuestionWrapper);
        B2C_PTP_NewQuestionnaireController.WrapperClass cmp = new B2C_PTP_NewQuestionnaireController.WrapperClass(False,QuestList[0]);
        NewQuestionnaireController.QuestionWrapper[0] = cmp;
        
        //calling the save1Method
        NewQuestionnaireController.save1();
            System.assert(NewQuestionnaireController.newQuestionList!=null);
     
        //calling the createQuestion() method from the utility class, and deleting it by calling the deletequestion() method
       
        NewQuestionnaireController.questionid=QuestList[0].Id;
         NewQuestionnaireController.deletequestion();
        
      //calling the update question method
         NewQuestionnaireController.updatequestion();
        
        test.stopTest();
    }
    
}