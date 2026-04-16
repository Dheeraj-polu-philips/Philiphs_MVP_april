/**
@Classname :      B2C_KM_MassOperationController
@Description :    This class is written for adding new CTN's to an existing master article.
@Author:          Subhrajyoti
@Created Date :   15/1/2016
@Modified by:    Anjali shukla     
@modified on:    5/22/2017
---------------------------Modification Log---------------------------
Sujit Nirkhe        04/07/2017      US255118-Mass Ops issue when CTN is in text and not in Assigned Products
Sujit Nirkhe        17/04/2020      Bug 671165 - KM:: Fix Master Product to Knowledge Articles assignment
Piyush Sharma		18/10/2021		US1608980 - Message updated
Nandan S 			12/11/2023 		US 2738343 : Removed unnecessary SOQL Query. 

**/

public With Sharing class B2C_KM_MassOperationController 
{
    Public string CTN{get;set;}
    public List<B2C_KM_ArticleWrapper> ArticleWrapperList{get;set;}
    public Boolean showtable{get;set;}
    public Boolean showRefNo{get;set;}
    // US1608980
    public Boolean isErrorNoRecord{get;set;}
    Public String refNo{get;set;}
    public Master_Product__c selectedprod{get;set;}
    Public integer searchArticleSize{get;set;}
    public List<Master_Product__c> searchedprod{get;set;}
    public Boolean showsearchprod{get;set;}
    public List<Knowledge_Article__KAV> updatelistArticle;
    public String isFailure{get;set;}
    public Map<Id,Id> DraftVerPublished = new Map<Id,Id>();
    Public Set<ID> setofKMArticleID = new Set<ID>();
    Public Set<String> KMID1= new Set<String>();
    public static Boolean bypassTriggerValidation;
    Public String kfid{get;set;}
    public String MasterId{get;set;}
    public Map<Id,Decimal> masterVerCountMap = new Map<Id,Decimal>();

    public B2C_KM_MassOperationController() 
    {
        
        //select the new master product 
        showtable = false;
                showRefNo = false;
        If(apexpages.currentpage().getparameters().get(Label.B2C_KM_ProdSearch_Id)!=null) 
        {
            selectedprod = [Select id,Name,IsMedicalDevice__c, Assigned_Article_Count__c from Master_Product__c where id =:apexpages.currentpage().getparameters().get(Label.B2C_KM_ProdSearch_Id)];
        }
        
        
        
    }
    
    public void CreateMethod()
    
    {
    
    
    MasterId = apexpages.currentpage().getparameters().get('id');
        B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
       //feature.CreateFeature(); 
       
       kfid=feature.CreateFeatureMaster('Master Product Wizard','Started',MasterId);
       
     }
    
    public void searchArticles()
    {
        searchArticleSize = 0;
        // US1608980
        isErrorNoRecord = false;
        ArticleWrapperList = new List<B2C_KM_ArticleWrapper>();
        if(CTN != null && CTN !='')
        {
            //search master articles which are published based on the CTN of an older product
            searchedprod = [Select id,Name,Article_Group_Name__c,Main_Article_Group_Name__c,Business_Group_Name__c from Master_Product__c where Name =:CTN limit 1];
            if(searchedprod != null && !searchedprod.isempty())
            {
                showsearchprod = true;    
                //Added criteria to not include Call Center Tips in search - US255118-Mass Ops issue when CTN is in text and not in Assigned Products
                List<List<sObject>> searchList = [FIND: CTN RETURNING Knowledge_Article__KAV(Id,ArticleNumber,LastModifiedDate,LastPublishedDate,Main_Article_Group_Code__c,Lightning_Record_URL__c, Publishstatus, KnowledgeArticleId, Title, Owner_Name__c, Article_category__c,All_CTN_Information__c,Assigned_Products_Count__c,Controlled_Content_Ref_No__c WHERE PublishStatus='Online' and ismasterlanguage=true and language= 'en_US' limit 50)];
                
                showtable = true;
                for(List<Knowledge_Article__KAV> articlelistalias:searchList)

                {
                 
                    for(Knowledge_Article__KAV articlealias:articlelistalias)
                    {
                        if(articlealias.KnowledgeArticleId != null)
                        {
                            setofKMArticleID.add(articlealias.KnowledgeArticleId);
                        }
                    }
                }
                Map<Id,Knowledge_Article__KAV>  MapofIdandStatus = new Map<Id,Knowledge_Article__KAV>();
                Set<Id> SetofID = new Set<Id>();
                //Commented for Bug 671165 - KM:: Fix Master Product to Knowledge Articles assignment
                /*List<ProcessInstanceWorkitem> QueueName = [SELECT Id,ProcessInstance.targetObjectid,ActorId,Actor.Name FROM ProcessInstanceWorkitem where Actor.Name='Archive Translation queue'];
                for(ProcessInstanceWorkitem instancealias :QueueName )
                {
                  SetofID.add(instancealias.ProcessInstance.targetObjectid);
                }
                List<Knowledge_Article__KAV> LstTranslations = [Select Id,PublishStatus,KnowledgeArticleId,language,title from Knowledge_Article__KAv where KnowledgeArticleId in:setofKMArticleID and Id Not in:SetofID  and PublishStatus ='Draft' and IsMasterLanguage =:False];
                */
                //Search for Draft Versions of Published articles
                List<Knowledge_Article__KAV> lstTranslations = new List<Knowledge_Article__KAV>();
                lstTranslations = [Select Id,ArticleNumber,LastModifiedDate,LastPublishedDate,Main_Article_Group_Code__c,PublishStatus,KnowledgeArticleId,language,title,IsMasterLanguage from Knowledge_Article__KAV where KnowledgeArticleId in:setofKMArticleID and PublishStatus ='Draft'];
                for(Knowledge_Article__KAV draftArticle: lstTranslations)
                {
                    //Reduced SOQL and handled in a Single Query US-2738343
                    if(draftArticle.IsMasterLanguage){
                        DraftVerPublished.put(draftArticle.KnowledgeArticleId, draftArticle.id);
                    }else{
                        MapofIdandStatus.put(draftArticle.KnowledgeArticleId,draftArticle);
                    }
                }
                
                for(List<Knowledge_Article__KAV> articlelistalias:searchList)
                {
                    if(articlelistalias != null && !articlelistalias.isempty())
                    {
                        for(Knowledge_Article__KAV articlealias:articlelistalias)
                        {
                                         
                            //Extra Null Check added - US255118-Mass Ops issue when CTN is in text and not in Assigned Products
                            if(articlealias.All_CTN_Information__c != null && !articlealias.All_CTN_Information__c.contains(selectedprod.name))
                            {
                                Id DraftverID = DraftVerPublished.get(articlealias.KnowledgeArticleId);
                                
                                B2C_KM_ArticleWrapper wrapalias;
                                //US221327 - Code for Controlled Products
                                if(selectedprod.IsMedicalDevice__c)
                                {
                                    
                                    showRefNo = true;
                                    searchArticleSize = searchArticleSize+1;
                                    if(DraftverID != null)
                                    {
                                        wrapalias= new B2C_KM_ArticleWrapper(false,false,articlealias,articlealias.Publishstatus);
                                    }  
                                    else
                                    {
                                        wrapalias= new B2C_KM_ArticleWrapper(false,true,articlealias,'');
                                    } 
                                    ArticleWrapperList.add(wrapalias); 
                                    if(searchArticleSize >=50)
                                    {                                                          
                                        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'The Search returned more than 50 results not all results will be displayed'));
                                    }
                                }
                                else
                                {
                                    
                                    searchArticleSize = searchArticleSize+1;      
                                    Knowledge_Article__KAV kavalias = new Knowledge_Article__KAV();
                                    kavalias = MapofIdandStatus.get(articlealias.KnowledgeArticleId); 
                                    
                                    if(DraftverID != null)
                                    {
                                        if(kavalias!= Null && kavalias.PublishStatus=='Draft')
                                        {
                                            wrapalias= new B2C_KM_ArticleWrapper(false,false,articlealias,kavalias.Publishstatus);
                                        }
                                        else
                                        {
                                            
                                            wrapalias= new B2C_KM_ArticleWrapper(false,false,articlealias,'');
                                        }
                                    }  
                                    else
                                    {  
                                        if(kavalias!= Null && kavalias.PublishStatus=='Draft')
                                        {
                                            wrapalias= new B2C_KM_ArticleWrapper(false,true,articlealias,kavalias.Publishstatus);
                                        }
                                        else
                                        {
                                            wrapalias= new B2C_KM_ArticleWrapper(false,true,articlealias,'');
                                        }
                                    } 
                                    
                                    ArticleWrapperList.add(wrapalias); 
                                    
                                    if(searchArticleSize >=50)
                                    {                                                          
                                        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'The Search returned more than 50 results not all results will be displayed'));
                                    }
                                }
                            }
                        }
                    }
                    else
                    {
                        showtable = false;
                        showRefNo =false;
                        // US1608980
                        isErrorNoRecord = true;
                        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO,'No records found'));
                    }
                }
                  
                if(ArticleWrapperList.isEmpty() || ArticleWrapperList == null)
                {
                    showtable = false;
                    showRefNo = false;
                    // US1608980
                    if(!isErrorNoRecord) {
                        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO,'All articles are already assigned to this product.'));
                    }
                }
            }  
            else
            {
                showsearchprod = false;
                showtable = false;
                showRefNo = false;
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO,'No Master Product found.'));
            }           
        }
        else
        {
            showtable = false;
            showRefNo = false;
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Please enter at least one value before searching'));
        }
        
        B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
        feature.UpdateFeature(kfid,'Searched'); 
        
    }
    
    public void addproduct()
    {
        //Add the new CTN to those selected published articles. There are 4 steps to re-publish the article all over again.
        B2C_KM_MassOperationController.bypassTriggerValidation = True;
        if(showRefNo == true && (refNo == Null || refNo == ''))
        {
         ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Please enter Controlled Content Ref. No. before assigning articles'));
         isFailure = 'true';
        }
           else{
            Savepoint savePoint = Database.setSavepoint();
            isFailure = 'false';
            updatelistArticle = new List<Knowledge_Article__KAV>();
            List<Knowledge_Article__KAV> LstArticle = new List<Knowledge_Article__KAV>();
            Boolean selectedarticle = false;
            Set<String> ArticleId = new Set<String>();
            Integer productcount = 0;
            try
            {
                isFailure = 'false';
                for(B2C_KM_ArticleWrapper alias:ArticleWrapperList)
                {
                    if(alias.checked == true)
                    {
                        //STEP 1 - Make all the selected articles draft
                        
                        selectedarticle = true; 
                        productcount = productcount +1;              
                        Knowledge_Article__kav newversion = new Knowledge_Article__kav() ; 
                        newversion.Controlled_Content_Ref_No__c = refNo;
                        newversion.Id= KbManagement.PublishingService.editOnlineArticle(alias.Articlever.KnowledgeArticleId , true);
                        newversion.All_CTN_Information__c = alias.Articlever.All_CTN_Information__c + ', '+ selectedprod.name;
                        newversion.Assigned_Products_Count__c = (alias.Articlever.Assigned_Products_Count__c == null ? alias.Articlever.Assigned_Products_Count__c = 1 : alias.Articlever.Assigned_Products_Count__c + 1);
                                           
                        updatelistArticle.add(newversion);
                    }          
                }            
               
                if(updatelistArticle !=null && !updatelistArticle.isEmpty())
                {
                    //STEP 2 - Update the draft articles appending the new CTN and also increasing the count of the # of products on the article.
                    update updatelistArticle;
                   
                    for(Knowledge_Article__KAV articlelalias :updatelistArticle)
                    {
                      ArticleId.add(articlelalias.Id);
                    } 
                    
                    LstArticle = [Select Id,KnowledgeArticleId,Title,Assigned_Products_Count__c from Knowledge_Article__KAV where Id in: ArticleId];
                    for(Knowledge_Article__KAV articlelalias : LstArticle)
                    { 
                        if(articlelalias.KnowledgeArticleId != NULL){
                            //STEP 3 - republishing the articles with the updated CTN
                            KbManagement.PublishingService.publishArticle(articlelalias.KnowledgeArticleId,false);
                            KMID1.add(articlelalias.KnowledgeArticleId);  
                            masterVerCountMap.put(articlelalias.knowledgearticleID,articlelalias.Assigned_Products_Count__c); //BUG FIX: 2881303 
                        }
                    }
                    
                        
                    //STEP 4 - Increasing the count of the new master product with the # of artcles assigned  
                    //Commented as this is not needed
                    //selectedprod.Assigned_Article_Count__c = (selectedprod.Assigned_Article_Count__c == null ? productcount: selectedprod.Assigned_Article_Count__c + productcount);
                    //update  selectedprod;
                    
                    //STEP 5 - Select all the translation articles that needs the CTN to be updated
                    List<Knowledge_Article__kav> translationOnlineList= new List<Knowledge_Article__kav>();
                    translationOnlineList= [select id,article_Category__c,PublishStatus,language,knowledgearticleID,title,All_CTN_Information__c,FirstPublishedDate,Assigned_Products_Count__c from Knowledge_Article__kav where PublishStatus=:'Online' and knowledgearticleID in : KMID1 and ismasterlanguage=false]; 
                    List<Knowledge_Article__kav> translationDraftList= new List<Knowledge_Article__kav>();
                    translationDraftList= [select id,article_Category__c,PublishStatus,language,knowledgearticleID,title,All_CTN_Information__c,FirstPublishedDate,Assigned_Products_Count__c from Knowledge_Article__kav where PublishStatus=:'Draft' and knowledgearticleID in : KMID1 and ismasterlanguage=false];
                    List<Knowledge_Article__kav> translationAllList= new List<Knowledge_Article__kav>();
                    translationAllList.addAll(translationOnlineList);
                    translationAllList.addAll(translationDraftList);
                    Integer translatedlistsize = translationAllList.size();
                    List<Knowledge_Article__kav> deltalist = new List<Knowledge_Article__kav>();
                    for(Integer i=0;i< (translatedlistsize/50)+1;i++)
                    {
                        
                         for(Integer j=(i*50);(j<(i*50)+50) && j<translatedlistsize ; j++)
                         {
                            deltalist.add(translationAllList.get(j)); 
                         }
                         
                         // Call the queueable apex with delta records of 50 for adding the CTN's to the translated articles.
                    }                
                    System.enqueueJob(new B2C_KM_MassOperationTranslationSchedule(deltalist,selectedprod.name,masterVerCountMap)); //BUG FIX: 2881303 Added masterVerCountMap   
                } 
                if(selectedarticle == false)
                {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Please select at least one article'));
                    isFailure = 'true';
                } 
            }  
            catch(Exception e)
            {
                
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
                Database.rollback(savePoint);
                isFailure = 'true';
            } 
           
           }
           
            B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
            feature.UpdateFeature(kfid,'Assign Articles'); 
            
    }
    
    
     public void Close()
    {
     B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
            feature.UpdateFeature(kfid,'Cancelled');
     }
     
    public class B2C_KM_ArticleWrapper
    {
        public boolean checked{get;set;}
        public boolean disablecheckbox{get;set;}
        public boolean controlledRefNo{get;set;}
        public Knowledge_Article__KAV Articlever{get;set;}
        public String Translationstatus{get;set;}
        public B2C_KM_ArticleWrapper(boolean b,boolean d,Knowledge_Article__KAV alias,String status)
        {
            checked=b;
            disablecheckbox = d;
            Articlever=alias;
            Translationstatus=status;
        }
    }
    
}