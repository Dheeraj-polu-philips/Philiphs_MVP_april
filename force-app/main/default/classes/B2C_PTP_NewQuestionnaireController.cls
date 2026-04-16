public class B2C_PTP_NewQuestionnaireController {
    
    public WrapperClass delQuestionnaireRow;
    public Id questionid{get;set;}
    public Id Updatequestionid{get;set;}
    public Product_Test__c testalias{get;set;}
    public Integer rowIndex{get;set;}
    public boolean visible{get;set;}
    public List<Questionnaire__c> NewQuestionList{get;set;} 
    public List<Questionnaire__c> ExistingQuestionList{get;set;}
    public String product_test_Id;
    public String batch{get;set;}
    public List<Questionnaire__c> deleteQuestionList{get;set;} 
    public List<WrapperClass> QuestionWrapper{get;set;} 
    public Boolean rendertable1{get;set;}
    public Boolean rendertable2{get;set;}
    public List<Questionnaire__c> updateQuestionList{get;set;}
    private boolean isSave;
    //	Modified for the PDLM User stories: 227809 PDLM - Questionnaire batches
   public   B2C_PTP_NewQuestionnaireController(ApexPages.StandardController controller) 
   {
       visible=false;
       product_test_Id=ApexPages.CurrentPage().getParameters().get('Id');
       this.testalias=(Product_test__c)controller.getRecord();
       NewQuestionList=new List<Questionnaire__c>();
       deleteQuestionList=new List<Questionnaire__c>();
        batch = ApexPages.CurrentPage().getParameters().get('batch');
       system.debug('batch'+batch);
       if(batch != null || batch != 'null' ){
              ExistingQuestionList = [Select Id,Question__c,Answering_Options__c,Type_Of_Question__c from Questionnaire__c where Product_Test_Id__c=:testalias.Id and Questionnaire_Batch__c=:batch];
        }
       else{
       batch = null;
              ExistingQuestionList = [Select Id,Question__c,Answering_Options__c,Type_Of_Question__c from Questionnaire__c where Product_Test_Id__c=:testalias.Id];

       }
       QuestionWrapper = new List<WrapperClass>();
       updateQuestionList = new List<Questionnaire__c>();
       rendertable1 = True;
       rendertable2 = False;
       isSave = true;
   }
        
    public pagereference makeVisible()
    {
        try
     {
       for(WrapperClass quest : QuestionWrapper)
       {
       if(quest.Questalias.Type_Of_Question__c=='Multiple Response' || quest.Questalias.Type_Of_Question__c=='Multiple Choice')
       {
         quest.rows=true;
       }
       else
       {
          quest.rows=false; 
       }
       }
        system.debug('Visible= '+visible);
       return null;
       }
       Catch(Exception e)
     {
       ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
       return null;
     }
    }
    
    
    public void addRow()
    {
      try
      {
      visible= True;
       Questionnaire__c questionnaire=new Questionnaire__c();
      questionnaire.Product_Test_ID__c=testalias.Id;
      //newQuestionList.add(questionnaire);
       WrapperClass wrap = new WrapperClass(False,questionnaire);
      //product_test_Id;
      QuestionWrapper.add(wrap );
      }
      Catch(Exception e)
     {
       ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
     }
      
    }
    
    public void deleteRow()
    {
       try
       {
        rowIndex = Integer.valueOf(ApexPages.currentPage().getParameters().get('rowIndex'));
        delQuestionnaireRow = QuestionWrapper.get(rowIndex);
        QuestionWrapper.remove(rowIndex);
        for(WrapperClass wrap : QuestionWrapper)
        {
          deleteQuestionList.add(wrap.Questalias);
        }
        }
        Catch(Exception e)
     {
       ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
     }
    }
    
    public pagereference save1()
    {
      Try
      {
      isSave = true;  
      newQuestionList=new List<Questionnaire__c>();
       for(WrapperClass wrap : QuestionWrapper)
       {           
            if(wrap.questalias.Type_of_Question__c != null && wrap.questalias.Question__c != null ){
                if((wrap.questalias.Type_of_Question__c == 'Multiple Choice' || wrap.questalias.Type_of_Question__c == 'Multiple Response') && wrap.questalias.Answering_Options__c == null){
                    isSave = false;  
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Answering option requires value when question type is not open-ended.'));
                }else{                    
                    newQuestionList.add(wrap.Questalias);
                }
            }else{   
                isSave = false;                
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Type of question and Question requires value.'));
            }
       }       
       if( newQuestionList.size()>0 && isSave == true)
       {
           if(batch != null){
               for(Questionnaire__c quesBatchUpdate : newQuestionList){
                   quesBatchUpdate.Questionnaire_Batch__c = batch;
               }
               
           }
          insert newQuestionList;         
       } 
           
       If( deleteQuestionList.size()>0)
       {
         delete  deleteQuestionList;
       }
       
       return null;
      }
      Catch(Exception e)
     {
       ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
       return null;
     }
    }
    
    public pagereference deletequestion()
    {
      
       Questionnaire__c questalias =[Select ID from Questionnaire__c where Id=:questionid];
 try{
             delete questalias;
        }
        Catch(Exception e) {system.debug(e);	}
       return null;
       
    }
    //	Modified for the PDLM User stories: 227809 PDLM - Questionnaire batches
    public pagereference updatequestion()
    {
     PageReference acctPage;
       if(batch != null){
       acctPage = new PageReference('/apex/B2C_Questionnaire_UpdatePage?Id='+Updatequestionid+'&batch='+batch);
       }
       else{
                  acctPage = new PageReference('/apex/B2C_Questionnaire_UpdatePage?Id='+Updatequestionid);

       }
        acctPage.setRedirect(false);
        return acctPage;
     
    }
    Public Class WrapperClass
    {
      
      Public Boolean rows{get;set;}
      Public Questionnaire__c questalias{get;set;}
      public WrapperClass(Boolean visiblerow,Questionnaire__c quest)
      {
        rows = visiblerow;
        questalias = quest;
      }
    
    }
    
}