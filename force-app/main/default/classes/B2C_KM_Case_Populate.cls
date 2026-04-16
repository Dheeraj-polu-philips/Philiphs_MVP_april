/**
@Classname :      B2C_KM_Case_Populate
@Description :    This class is written for Trigger on KM Feedback Case Record Type.
@Author:          Karan Arora
@Created Date :   08/4/2016
@Modified by:      
@modified on:    
**/

Public Class B2C_KM_Case_Populate {
    /* Missing SR Number : Aarti Jagtap : PopulateCaseData
        1.for the argument collectArtnumbersList, now KM Feedback record type filtered case list will be passed
        2.Commenting schema describe calls(line 20) as we are already passing KM Feedback record type filtered case list
        3.Removeing/commenting recordType check line 23,25
    */
    Public Static Void PopulateCaseData(List<Case> collectArtnumbersList,Map<id,case> oldcollectArtnumbersMap){ 
           List<Knowledge_Article__kav> Ktranslist = new List<Knowledge_Article__kav>();                         
           Set<String> artnnumberSet = new Set<String>();
           
           //Id feedbackRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('KM Feedback').getRecordTypeId();
           if(collectArtnumbersList.size()==1) {
            for (Case collectArtnum : collectArtnumbersList){
                    //if(collectArtnum.RecordTypeID == feedbackRecordTypeId){ 
                    artnnumberSet.add(collectArtnum.Article_Number__c);
                    //}
            }
            Map<Id,String> mapOfProdctName = new Map<Id,String>();
            
            List<locale__c > localeList= new List<locale__c >([SELECT Id,Name, SFDC_Language_ID__c FROM locale__c WHERE Id=:collectArtnumbersList[0].Product_CTN__c limit 50000]);
               
            if(artnnumberSet!=null && !artnnumberSet.IsEmpty()) {
            List<Knowledge_Article__kav> Klist;
            try {    
            Klist =Database.query('Select id, knowledgearticleID, ArticleNumber, Owner_Name__c, Controlled_Content__c, Article_category__c, Title, Language From Knowledge_Article__kav where Language = '+'\''+label.B2C_KM_ArticleLanguage+'\''+' AND PublishStatus ='+'\''+Label.B2C_KM_ArticlePublishStatus+'\''+' AND ArticleNumber IN: artnnumberSet');
            } catch(exception invalidLanguage){
                System.debug('Invalid Language Code or article Number'+invalidLanguage);
                }  
            if(collectArtnumbersList[0].Product_CTN__c!=null) {
                try {                 
                Ktranslist = Database.query('Select id, knowledgearticleID, ArticleNumber, Owner_Name__c, Controlled_Content__c, Article_category__c, Title, Language  From Knowledge_Article__kav where Language ='+'\''+localeList[0].SFDC_Language_ID__c +'\'' +' AND PublishStatus='+'\''+'Online'+'\''+' AND ArticleNumber IN: artnnumberSet');    
                } catch(exception invalidLanguage){
                System.debug('Invalid Language Code Please enter a valid language Code'+invalidLanguage);
                }           
            }
            Map<String, Knowledge_Article__kav> ArticleToCaseMap = new Map<String, Knowledge_Article__kav>();

            IF(Klist!=null && !Klist.isEmpty()) {
                for (Knowledge_Article__kav KnowArt : Klist) {
                        ArticleToCaseMap.put(KnowArt.ArticleNumber , KnowArt);
                }
            }
      

            for (Case FeedbackCase : collectArtnumbersList){
                if (FeedbackCase.Article_Number__c != null && ArticleToCaseMap!=null && !ArticleToCaseMap.keyset().isEmpty()){    
                        if(ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Title!= null)
                            if((FeedbackCase.Subject!=null && oldcollectArtnumbersMap!=null && oldcollectArtnumbersMap.get(FeedbackCase.id)==null) || (FeedbackCase.Subject!=null && oldcollectArtnumbersMap!=null  && oldcollectArtnumbersMap.get(FeedbackCase.id)!=null && oldcollectArtnumbersMap.get(FeedbackCase.id).subject!=FeedbackCase.Subject)) {
                                FeedbackCase.Subject+=' Feedback for: ' + ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Title;
                            } else { 
                                FeedbackCase.Subject = ' Feedback for: ' + ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Title;
                            }                            
                        if(ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Owner_Name__c!=null)
                            FeedbackCase.Article_Owner__c = ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Owner_Name__c;
                        if(ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Controlled_Content__c!=null)
                            FeedbackCase.Controlled_Content__c = ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Controlled_Content__c;
                        if(ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Article_category__c!=null)
                            FeedbackCase.Type_of_Article__c = ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Article_category__c;
                        if(ArticleToCaseMap.get(FeedbackCase.Article_Number__c).ArticleNumber!=null && ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Language!=null) {
                            String Km_URL = System.URL.getSalesforceBaseUrl().toExternalForm()+ Label.B2C_PublishUrl + ArticleToCaseMap.get(FeedbackCase.Article_Number__c).knowledgearticleID;
                            FeedbackCase.Source_Article__c = '<a href='+Km_URL+'>'+ ArticleToCaseMap.get(FeedbackCase.Article_Number__c).Title +'</a>';
                            if(localeList!=null && !localeList.isEmpty() && localeList[0].SFDC_Language_ID__c!=Null && localeList[0].SFDC_Language_ID__c!='en_US'){
                            String KM_TranURL = System.URL.getSalesforceBaseUrl().toExternalForm()+ Label.B2C_TransUrl + ArticleToCaseMap.get(FeedbackCase.Article_Number__c).knowledgearticleID+ '&lang=' + localeList[0].SFDC_Language_ID__c ;
                            if(Ktranslist!=null && !Ktranslist.isEmpty()) {
                                FeedbackCase.Article__c = '<a href='+KM_TranURL+'>'+ Ktranslist[0].Title +'</a>';
                            }
                            }
                        }    
                    }   
                }

        
     }                                             
    }  
    }         

}