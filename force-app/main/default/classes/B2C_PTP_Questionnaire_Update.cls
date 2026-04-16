public with sharing class B2C_PTP_Questionnaire_Update {
    
Public List<Questionnaire__c> updateQuestionList {get;set;}
Public Id ProductTestId{get;set;}
private boolean isSave;
    
    public B2C_PTP_Questionnaire_Update(ApexPages.StandardController controller) {
    Id QuestionId = ApexPages.CurrentPage().getParameters().get('Id');
    updateQuestionList = new List<Questionnaire__c>();
    updateQuestionList = [Select Id,Question__c,Product_Test_ID__c,Type_Of_Question__c,Answering_Options__c from Questionnaire__c where Id=:QuestionId ];
    ProductTestId = updateQuestionList[0].Product_Test_ID__c;
    isSave =true;
    }
    
    
    Public Pagereference savemethod()
    {
      isSave = true;
      List<Questionnaire__c> newQuestionList = new List<Questionnaire__c>();
      for(Questionnaire__c quest : updateQuestionList )
      {
        if(quest.Type_of_Question__c != null && quest.Question__c != null ){
                if((quest.Type_of_Question__c == 'Multiple Choice' || quest.Type_of_Question__c == 'Multiple Response') && quest.Answering_Options__c == null){
                    isSave = false;  
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Answering option requires value when question type is not open-ended.'));
                }else{                    
                    newQuestionList.add(quest);
                }
            }else{   
                isSave = false;                
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Type of question and Question requires value.'));
            }
            if(quest.Type_Of_Question__c =='Open-Ended')
            {
              quest.Answering_Options__c=Null;
            }
      }
      if(isSave == true)
          Update newQuestionList;
      return null;
    }
}