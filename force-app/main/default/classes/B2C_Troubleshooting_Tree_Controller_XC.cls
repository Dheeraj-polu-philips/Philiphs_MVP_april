/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   28-May-2018
* Description   :   Class to get Trouble shooting values based on input values which will be received 
from the trouble shooting object
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Pavan ME          28-May-2018       Created  

User Story: 3112462 Shrivatsa Sanjeev 		Added Automated Activity as true and Customer Interaction as false for Differentiating 
											with Automated and manual tasks.
                                           removed automated activity logic
*****************************************************************************************/
public class B2C_Troubleshooting_Tree_Controller_XC {
public static String caseDescription;
@AuraEnabled
    public static string getAssetName(String CaseId)
    {
        system.debug('@@@caseId '+caseId);
        Case c = [Select asset.name from case where id =: caseId];
        system.debug('@@@c '+c);
        system.debug('@@@asset.name '+asset.name);
        return c.asset.Name;
        
    }
    //Method to get all Country codes from User Object to show Country picklist values
    @AuraEnabled
    public static List < String > getselectOptions() {
        List<String> pickListValuesList= new List<String>();
        Schema.DescribeFieldResult fieldResult = Account.BillingCountryCode.getDescribe();// getting values from User Object 
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValuesList.add(pickListVal.getValue());
        }     
        pickListValuesList.sort();
        return pickListValuesList;
    }
    
    //Method to get Case country to predefine in Trouble shooting Country picklist
    @AuraEnabled
    public static String getCaseCountry(String CaseId)
    {
        //String caseState = [select Country__c from Case where id =: CaseId limit 1].Country__c;
        return [select Country__c from Case where id =: CaseId limit 1].Country__c;
    }
    
     @AuraEnabled
    public static String getCaseProdCat(String CaseId)
    {
        //String caseState = [select Country__c from Case where id =: CaseId limit 1].Country__c;
        return [select Product__r.Category__c from Case where id =: CaseId limit 1].Product__r.Category__c;
    }
    //Method to get Account Email to send an email
    @AuraEnabled
    public static String getAccntEmail(String CaseId)
    {
        String accntMail;
        For(Case cs: [select Account.PersonEmail from Case where id =: CaseId limit 1])
        {
            accntMail = cs.Account.PersonEmail;
        }
        return accntMail;
    }
    
    //Method to get all Complaints related to the Country and Product Category
    @AuraEnabled
    public static List<String> getCaseComplaints(String caseCnt, String prodCat)
    {
        System.debug('caseCnt '+caseCnt+'  prodCat '+prodCat);
        List<String> compLst = new List<String>();
        for(Trouble_shooting_Tree_XC__c trob: [select Complaint_XC__c from Trouble_shooting_Tree_XC__c 
                                               where Country_XC__c =: caseCnt and 
                                               Product_Category_XC__c =: prodCat Order by Complaint_XC__c 
                                               limit 49999])
        {
            compLst.add(trob.Complaint_XC__c);
        }
        System.debug('compLst '+compLst);
        return compLst;
    }
     @AuraEnabled
    public static void getcaseData(String caseId,String compVal,String SelectRec,String TTQuestionAnswersWrapperStr,String retVal,String troubleShoot_Solution){
    system.debug('****in getcaseData');
    system.debug('****in SelectRec:'+SelectRec);
    system.debug('****in caseId:'+caseId);
        String caseDom;
        String CaseRes;
        String CaseTyp;
        String CaseSol; 
        String rval='R';    
        String ival='I';    
        String tval='T';    
        String sval='S';    
        String description='';
        List<case> caseListUpdate = new List<case>();
        map<id,case> csmap = new map<id,case>();
        for(Trouble_shooting_Tree_XC__c trob:[select Case_Domain__c,Case_Reason__c,Case_Type__c from Trouble_shooting_Tree_XC__c 
                                             where Complaint_XC__c=: compVal limit 1])
        {
            
            caseDom = trob.Case_Domain__c;
            caseRes = trob.Case_Reason__c;
            caseTyp = trob.Case_Type__c;
            caseSol = troubleShoot_Solution; //trob.Answer_XC__c;
        }
           system.debug('****caseSol:'+caseSol);
            Case c = new case();
            if(caseDom != null){
                c.Case_Domain__c = caseDom;
            }
            if(caseRes != null){
                c.Case_Reason__c = caseRes;
            }
            if(caseTyp != null){
                c.Case_Type__c = caseTyp;
            }
            if(caseSol != null){    
                c.Solution__c = caseSol;    
            }
            
            c.id = caseId;
            if(SelectRec != ''){
                c.AssetId =[select id from asset where name =: SelectRec limit 1].id;
                system.debug('****c.AssetId'+c.AssetId);
                c.subject = [select id,name from product2 where id IN (select Product2Id from asset where name =: SelectRec)].name;
                system.debug('****c.subject'+c.subject);
                system.debug('****SelectRec'+SelectRec);
                c.subject = c.subject + '_' +compVal;
                c.Solution__c = c.Solution__c;
                
               } 
                String caseRecType = [Select Id, RecordType.DeveloperName From Case where Id =: caseId limit 1].RecordType.DeveloperName;
                system.debug('caseRecType *****' +caseRecType);
                if(caseRecType=='Consumer_Lifestyle')
                {
                List<TTQuestionAnswersWrapper> listTTQuestionAnswersWrapper = (List<TTQuestionAnswersWrapper>)JSON.deserialize(TTQuestionAnswersWrapperStr,List<TTQuestionAnswersWrapper>.class);
                system.debug('****listTTQuestionAnswersWrapper in create task :'+listTTQuestionAnswersWrapper );
                //system.debug('****listTTQuestionAnswersWrapper[0] in create task :'+listTTQuestionAnswersWrapper[0] );
            
                if(listTTQuestionAnswersWrapper != null && !listTTQuestionAnswersWrapper.isEmpty()){
                    for(TTQuestionAnswersWrapper ttQuestionAnswersWrapperObj : listTTQuestionAnswersWrapper){
                       if(ttQuestionAnswersWrapperObj.questionNumber == 1){                       
                          caseDescription = ttQuestionAnswersWrapperObj.questionNumber +'.  '+ ttQuestionAnswersWrapperObj.questionText +'  '+ ttQuestionAnswersWrapperObj.answerText +'\n';
                          system.debug('caseDescription 1 +++++' +caseDescription);
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 2){                       
                          caseDescription = caseDescription+' '+ ttQuestionAnswersWrapperObj.questionNumber +'.  '+ ttQuestionAnswersWrapperObj.questionText +'  '+ ttQuestionAnswersWrapperObj.answerText +'\n';
                          system.debug('caseDescription 2 +++++' +caseDescription);
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 3){                       
                          caseDescription = caseDescription+' '+ ttQuestionAnswersWrapperObj.questionNumber +'.  '+ ttQuestionAnswersWrapperObj.questionText +'  '+ ttQuestionAnswersWrapperObj.answerText +'\n';
                          system.debug('caseDescription 3 +++++' +caseDescription);
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 4){                       
                          caseDescription = caseDescription+' '+ ttQuestionAnswersWrapperObj.questionNumber +'.  '+ ttQuestionAnswersWrapperObj.questionText +'  '+ ttQuestionAnswersWrapperObj.answerText +'\n';
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 5){                       
                          caseDescription = caseDescription+' '+ ttQuestionAnswersWrapperObj.questionNumber +'.  '+ ttQuestionAnswersWrapperObj.questionText +'  '+ ttQuestionAnswersWrapperObj.answerText +'\n';
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 6){                       
                          caseDescription = caseDescription+' '+ ttQuestionAnswersWrapperObj.questionNumber +'.  '+ ttQuestionAnswersWrapperObj.questionText +'  '+ ttQuestionAnswersWrapperObj.answerText +'\n';
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 7){                       
                          caseDescription = caseDescription+' '+ ttQuestionAnswersWrapperObj.questionNumber +'.  '+ ttQuestionAnswersWrapperObj.questionText +'  '+ ttQuestionAnswersWrapperObj.answerText +'\n';
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 8){                       
                          caseDescription = caseDescription+' '+ ttQuestionAnswersWrapperObj.questionNumber +'.  '+ ttQuestionAnswersWrapperObj.questionText +'  '+ ttQuestionAnswersWrapperObj.answerText +'\n';
                       }
                }
                String existingDescription =[Select Id, Description From Case where Id =: caseId limit 1].Description; 
                if(existingDescription!= '' && existingDescription!= null)
                {
                description = 'R'+'-'+retVal+'\n\n'+'I'+'-'+c.Subject+'\n\n'+'T'+'-'+ caseDescription + '\n'+c.Solution__c +'\n\n'+ 'S'+'-'+c.Solution__c+ '\n\n' +existingDescription;
                }
                else{
                description = 'R'+'-'+retVal+'\n\n'+'I'+'-'+c.Subject+'\n\n'+'T'+'-'+ caseDescription + '\n'+c.Solution__c +'\n\n'+ 'S'+'-'+c.Solution__c;
                }
                if(description!='')
                {
                    system.debug('Description getting inserted in Case ******' +description);
                    c.Description=description ;
                }
            }
            else
            {
                c.AssetId = null;
                system.debug('****c.AssetId'+c.AssetId);
            }
            caseListUpdate.add(c);  
              //csmap.add(c.Id);
            system.debug('****caseListUpdate'+caseListUpdate);
        try{
            update caseListUpdate;
            //update csmap;
            system.debug('****caseListUpdate'+caseListUpdate);
        }catch(Exception e){
            System.debug('**Exception Occured***'+e);
        }
        
    }
    }
    //Method to get all Complaints related to the Country and Product Category
    @AuraEnabled
    public static String getLegalPolicy(String caseCnt, String prodCat, String complaint)
    {
        String legalPolicy = '';
        for(Trouble_shooting_Tree_XC__c trob: [select Local_Policy_Process_XC__c from Trouble_shooting_Tree_XC__c 
                                               where Country_XC__c =: caseCnt and 
                                               Product_Category_XC__c =: prodCat and
                                               Complaint_XC__c =: complaint])
        {
            legalPolicy = trob.Local_Policy_Process_XC__c;
        }
        return legalPolicy;
    }
    
    //Method to get Product Categories based on Case Country or User Selected country
    @AuraEnabled
    public static List<String> getProdCategories(String CaseCnt)
    {
        List<String> prodCat = new List<String>();
        for(Trouble_shooting_Tree_XC__c trob: [select Product_Category_XC__c from Trouble_shooting_Tree_XC__c 
                                               where Country_XC__c =: CaseCnt order by Product_Category_XC__c])
        {
            prodCat.add(trob.Product_Category_XC__c);
        }
        //system.debug('prodCat'+prodCat);
        return prodCat;
    }
    
    //Method to send Product Category when Component is initialised
    @AuraEnabled
    public static List<String> getIntProdCat(String CaseId)
    {
        System.debug(' CaseId is :- '+CaseId);
        String caseState = [select Country__c from Case where id =: CaseId limit 1].Country__c;
        List<String> prodCat = new List<String>();
        for(Trouble_shooting_Tree_XC__c trob: [select Product_Category_XC__c from Trouble_shooting_Tree_XC__c 
                                               where Country_XC__c =: caseState order by Product_Category_XC__c])
        {
            prodCat.add(trob.Product_Category_XC__c);
        }
         System.debug(' prodCat is :- '+prodCat);
        return prodCat;
    }
    @AuraEnabled
    public static List<String> getIntComp(String CaseId)
    {
        String caseState;
        String caseProdCat;
        for(Case cs: [select Country__c,Product__r.Category__c from Case where id =: CaseId])
        {
            caseState = cs.Country__c;
            caseProdCat = cs.Product__r.Category__c;
        }
        List<String> comp = new List<String>();
        for(Trouble_shooting_Tree_XC__c trob: [select Complaint_XC__c from Trouble_shooting_Tree_XC__c 
                                                where Country_XC__c =: caseState and  Product_Category_XC__c =: caseProdCat
                                               order by Complaint_XC__c])
        {
            comp.add(trob.Complaint_XC__c);
        }
        return comp;
    }
    
    //Method to get trouble shooting question based on the Question number, Country, Product category and Complaint
    @AuraEnabled
    public static Trouble_shooting_Tree_XC__c[] getQuest(String caseCnt, String prodCat, String complaint, Integer qnum)
    {
        return [select Question_Number_XC__c, Diagnostic_Question_XC__c, Answer_XC__c, 
                Final_Solution_XC__c,Solution_For_NBA__c,
                Concat_Ques_Num_and_Resolution_Ans_XC__c,
                Local_Policy_Process_XC__c
                from Trouble_shooting_Tree_XC__c 
                where Country_XC__c =: caseCnt and 
                Product_Category_XC__c =: prodCat and 
                Complaint_XC__c =: complaint
                and Question_Number_XC__c =: qnum limit 49999];
    }
    
    //Method to create Task and send an email based on user selection. 
    @AuraEnabled
    public static void createTask(String CaseId, String complaint, String feedComments, String feedEff, String quest, 
                                  String solution, String lastSelOption, String retailer, String sendMail, String noError,
                                  String localPolicy, String locPolicyapp, String TroNotsuccessful, String caseCnt,
                                  String accntEmail, String TTQuestionAnswersWrapperStr,String caseProdCat, Boolean containsAsPerLocalPolicy,
                                  String nbaSolution, String POP)
    {
    system.debug('POP'+POP);
    system.debug('****solution'+solution);
        Date POP1;
        if(!string.isEmpty(POP))
        {
            POP1 = Date.valueOf(POP);
        }
        
       
        //If there are no errors then only it will create task and send an email
        if(noError == 'Yes')
        {
            Task task = new Task();
            task.WhatId = CaseId;
            task.Trouble_Shoot_Complaint_XC__c = complaint;
            task.Trouble_Shoot_FeedBack_Comments_XC__c = feedComments;
            task.Trouble_Shoot_Feedback_Efectiveness_XC__c = feedEff;
            task.Trouble_Shoot_Question_XC__c = quest;
            task.Trouble_Shoot_Solution_XC__c = solution;
            
            task.Trouble_Shoot_Last_Selected_Option__c = lastSelOption;
            task.Trouble_Shoot_Retailer_XC__c = retailer;
            task.Trouble_Shoot_Local_Policy_Process_XC__c = localPolicy;
            
            task.Trouble_Shoot_Local_Policy_Applied_XC__c = locPolicyapp;
            task.Trouble_Shoot_Not_Successful__c = TroNotsuccessful;
            task.Trouble_Shoot_Need_Mail__c = sendMail;
            task.status = label.TroubleshootStatus;
            task.Type = label.TroubleshootType;
            task.Priority = label.TroubleshootPriority;
            task.Subject = label.TroubleshootSubject;
            task.B2C_Customer_Interaction__c = false;
            task.Trouble_Shoot_Case_Country__c = caseCnt;
            task.Trouble_Shoot_Account_Email__c = accntEmail;
            task.Troubleshoot_POP__c = POP1;
            task.Product_Category__c = caseProdCat;
            
            //Aarti JAgtap - changes for Troubleshoot local policy NBA
            if(containsAsPerLocalPolicy == true && nbaSolution !='' && nbaSolution != 'NA'){
                task.Solution_For_NBA__c = nbaSolution;
            }else{
                task.Solution_For_NBA__c = 'NA';
            }
            
            //to populate questions and respective selected answers
            //Code added by Aarti : 130618 Troubleshoot changes : 3rd Dec 2018
            if(TTQuestionAnswersWrapperStr != null){            
            
                //system.debug('****TTQuestionAnswersWrapperStr in create task :'+TTQuestionAnswersWrapperStr);
                List<TTQuestionAnswersWrapper> listTTQuestionAnswersWrapper = (List<TTQuestionAnswersWrapper>)JSON.deserialize(TTQuestionAnswersWrapperStr,List<TTQuestionAnswersWrapper>.class);
                //system.debug('****listTTQuestionAnswersWrapper in create task :'+listTTQuestionAnswersWrapper );
                if(listTTQuestionAnswersWrapper != null && !listTTQuestionAnswersWrapper.isEmpty()){
                    for(TTQuestionAnswersWrapper ttQuestionAnswersWrapperObj : listTTQuestionAnswersWrapper){
                       if(ttQuestionAnswersWrapperObj.questionNumber == 1){                       
                          task.TT_Question_1__c = ttQuestionAnswersWrapperObj.questionText;
                          task.TT_Answer_1__c = ttQuestionAnswersWrapperObj.answerText;
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 2){                       
                          task.TT_Question_2__c = ttQuestionAnswersWrapperObj.questionText;
                          task.TT_Answer_2__c = ttQuestionAnswersWrapperObj.answerText;
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 3){                       
                          task.TT_Question_3__c = ttQuestionAnswersWrapperObj.questionText;
                          task.TT_Answer_3__c = ttQuestionAnswersWrapperObj.answerText;
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 4){                       
                          task.TT_Question_4__c = ttQuestionAnswersWrapperObj.questionText;
                          task.TT_Answer_4__c = ttQuestionAnswersWrapperObj.answerText;
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 5){                       
                          task.TT_Question_5__c = ttQuestionAnswersWrapperObj.questionText;
                          task.TT_Answer_5__c = ttQuestionAnswersWrapperObj.answerText;
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 6){                       
                          task.TT_Question_6__c = ttQuestionAnswersWrapperObj.questionText;
                          task.TT_Answer_6__c = ttQuestionAnswersWrapperObj.answerText;
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 7){                       
                          task.TT_Question_7__c = ttQuestionAnswersWrapperObj.questionText;
                          task.TT_Answer_7__c = ttQuestionAnswersWrapperObj.answerText;
                       }
                       if(ttQuestionAnswersWrapperObj.questionNumber == 8){                       
                          task.TT_Question_8__c = ttQuestionAnswersWrapperObj.questionText;
                          task.TT_Answer_8__c = ttQuestionAnswersWrapperObj.answerText;
                       }
                    }
                }                
            }//code End          
            
            try
            {
                insert task;
                System.debug('%%% Task Values %%%%' + task);
            }
            catch(exception e)
            {
                system.debug('error'+e);
            }            
            
        }
    }
    /**
     *@Description :Code added by Aarti : 130618 Troubleshoot changes : 3rd Dec 2018
     This is a wrapper class to hold the collection of TT question and answer selection by user 
     **/
    public class TTQuestionAnswersWrapper{
        @AuraEnabled 
        public string questionText;
        
        @AuraEnabled 
        public string answerText;
        
        @AuraEnabled 
        public integer questionNumber;
        
        public TTQuestionAnswersWrapper(String questionText, String answerText, String questionNumber){
            this.questionText = questionText;
            this.answerText = answerText;
            this.questionNumber = Integer.ValueOf(questionNumber);
        }
    }
}