/**
@Classname :       B2C_KnowledgeArticleController
@Description :     This class is written to display knowledge article on case.
@Author       :    Riddhi
@Last Modified:    03/20/2017
**/
/** Modification Log ===================================================================================================
   Date                       Author                           Modification description 
20 March 2017                  RIDDHI      US232503: Logic to Store Article type fields and Current User detail on “Article View” object.
16 June 2017                  SUJIT        DE44260 : Custom Attach Article To Case links the Source Article instead of the Translation Article
**/
public with sharing class B2C_KnowledgeArticleController
{
    
    public Knowledge_Article__KAV articleID {get; set;}
    public List<Knowledge_Article__kav> kbArticle {get; set;}
    public Knowledge_Article__kav article {get; set;}
    Public String kAId {get;set;}
    Public List<String> bodyList {get;set;}
    Public String knwldgeArea {get;set;}
    Public String grantGrp {get;set;}
    Public String KAVLanguage {get;set;}
    Public String countries {get;set;}
    public String htmlstring{get;set;}
    public String callfunc{get;set;}
    Public String XMLOutput{get;set;}
    Public List<String> XMLLst{get;set;}
    Public String Feedback{get;set;}
    public string callfunc1{get;set;}
    public string callfunc2{get;set;}
    Public Boolean Visible{get;set;}
    Public string caseID{get;set;}
    Public string kwaID{get;set;}
    Public CaseArticle ca {get;set;}
    Public string usrID{get;set;}
    Public Boolean IsValid{get;set;}
    
    public B2C_KnowledgeArticleController(ApexPages.StandardController controller)
    {
    ca = new CaseArticle();
    caseID = ApexPages.currentPage().getParameters().get('caseid');
    kwaId = ApexPages.currentPage().getParameters().get('id');
           IsValid=false;
           Feedback=Null;
           Visible=true;
           articleID = (Knowledge_Article__KAV) controller.getRecord();
           KAId = articleID.Id;
           system.debug('Article ID-->'+articleID );
           kbArticle = new List<Knowledge_Article__kav>();
           article = new Knowledge_Article__kav();
           XMLLst = new List<String>();
           kbArticle = [select
                            Internal_Comments__c,Article_category__c,Language,ArticleNumber,KnowledgeArticleId ,IsMasterLanguage,MasterVersionId ,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid,title1__c,body1__c,Scene7_Image1__c,Attachment1__c,Image1__c,Video1__c,title2__c,body2__c,Scene7_Image2__c,Attachment2__c,Image2__c,Video2__c,title3__c,body3__c,Scene7_Image3__c,Attachment3__c,Image3__c,Video3__c,title4__c,body4__c,Scene7_Image4__c,Attachment4__c,Image4__c,Video4__c,title5__c,body5__c,Scene7_Image5__c,Attachment5__c,Image5__c,Video5__c,
                            title6__c,body6__c,Scene7_Image6__c,Attachment6__c,Image6__c,Video6__c,title7__c,body7__c,Scene7_Image7__c,Attachment7__c,Image7__c,Video7__c,title8__c,body8__c,Scene7_Image8__c,Attachment8__c,Image8__c,Video8__c,title9__c,body9__c,Scene7_Image9__c,Attachment9__c,Image9__c,Video9__c,title10__c,body10__c,Scene7_Image10__c,Attachment10__c,Image10__c,Video10__c,
                            title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Image15__c,Video15__c,
                            title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,Attachment19__c,Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Image20__c,Video20__c,Main_Atachment__c, Body0__c, Main_Image__c, Main_Image_Scene__c, Main_Video__c, Owner__c, Owner_Name__c,
                            (SELECT DataCategoryName,DataCategoryGroupName FROM DataCategorySelections)
                        from Knowledge_Article__kav where Id=: KAId];
           system.debug('Rich Text'+kbArticle[0].MasterVersionId );             
           article = kbArticle[0];           
           bodyList = new List<String>();
           for(integer i = 0; i < 21; i++)
           {
               string bodyStr = 'body'+i+'__c';
               bodyStr = string.valueOf(article.get(bodyStr));
               if(bodyStr != null && bodyStr != '')
               {
                   system.debug('bodyStr after strip html-->'+bodyStr);
                   bodyStr = string.escapeSingleQuotes(bodyStr);

                    if(bodyStr.contains('\r\n'))
                   {
                       bodyStr = bodyStr.replace('\r\n', '\\n');
                   }
                   else if(bodyStr.contains('\n'))
                   {
                       bodyStr = bodyStr.replace('\n', '\\n');
                       
                   } 
                   bodyStr= bodyStr.stripHtmlTags();
                   bodyList.add(bodyStr);
               }
               else
               {
                   bodyList.add('');
               }
           }
           List<Knowledge_Article__DataCategorySelection> dataCategoryList = new List<Knowledge_Article__DataCategorySelection>();
           dataCategoryList = article.DataCategorySelections;
           system.debug('dataCategory-->'+dataCategoryList);
           if(dataCategoryList != null && !dataCategoryList.isEmpty())
           {
               knwldgeArea = null;
               grantGrp = null;
               countries = null;
               for(Knowledge_Article__DataCategorySelection dcs:dataCategoryList)
               {
                   /* if(dcs.DataCategoryGroupName == 'Knowledge_Area')
                    {
                        string kaStr = dcs.DataCategoryName;
                        if(kaStr.contains('_'))
                        {
                           kaStr = kaStr.replace('_', ' ');
                        }
                        if(knwldgeArea != null)
                        {
                           knwldgeArea = knwldgeArea + ', ' + kaStr;
                        }
                        else
                        {
                           knwldgeArea = kaStr;
                        }
                    }
                    else */
                    if(dcs.DataCategoryGroupName == 'Grant_Group')
                    {
                        string ggStr = dcs.DataCategoryName;
                        if(ggStr.contains('_'))
                        {
                           ggStr = ggStr.replace('_', ' ');
                        }
                        if(grantGrp != null)
                        {
                           grantGrp = grantGrp + ', ' + ggStr;
                        }
                        else
                        {
                           grantGrp = ggStr;
                        }
                    }
                    else if(dcs.DataCategoryGroupName == 'Countries')
                    {
                        string countryStr = dcs.DataCategoryName;
                        if(countryStr.contains('_'))
                        {
                           countryStr = countryStr.replace('_', ' ');
                        }
                        if(countries != null)
                        {
                           countries = countries + ', ' + countryStr;
                        }
                        else
                        {
                           countries = countryStr;
                        }
                    }
               }
           }
           system.debug('knwldgeArea-->'+knwldgeArea);
           
           //@Ashish Gajbhiye--03/24/2016: The below code for mapping language name instead of Language ISO code.
           List<Locale__c> LocaleRecord = new List<Locale__c>();
           LocaleRecord = [ select Language_Name__c from Locale__c where SFDC_Language_ID__c=:kbArticle[0].Language limit 1 ];
           if(LocaleRecord.size()>0)
           {
                KAVLanguage = LocaleRecord[0].Language_Name__c;
           }
    }
    
    Public Pagereference CreateFeedback()
    {
    
     try
     {
     if(FeedBack == Null || FeedBack=='')
     {
       callfunc2 ='<script> func1(); </script>';
       //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please enter something for the Feedback.'));
     }
     
     else
     {
     User useralis = [Select Id,Country,Name from User where Id=:Userinfo.getUserId()];
     Group queuealias = [select Id from Group where Name = 'KM Feedback Queue' and Type = 'Queue'];
     List<Knowledge_Article__KAV> MasterArticle = new List<Knowledge_Article__KAV>();
     Case casealias = new Case();
     casealias.RecordTypeId=Label.B2C_KMFeedback_RecordTypeId;
     casealias.Description=Feedback;
     casealias.Origin='Internal Department';
     casealias.OwnerId=queuealias.Id;
     casealias.Article_Number__c=kbArticle[0].ArticleNumber;
     if(kbArticle[0].MasterVersionId == Null && kbArticle[0].IsMasterLanguage == True)
     {
     casealias.Subject ='Feedback for:'+kbArticle[0].Title;
     }
     else
     {
      
      MasterArticle = [Select Id,Title,ArticleNumber,Language,KnowledgeArticleId,Article_Category__c,Owner_Name__c from Knowledge_Article__KAV where Id =:kbArticle[0].MasterVersionId];
      if(MasterArticle.size()>0)
      {
        casealias.Subject ='Feedback for: '+MasterArticle[0].Title;
      }
     } 
      String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm();
      if( kbArticle[0].IsMasterLanguage == True)
       {
         
          fullRecordURL= fullRecordURL +'/knowledge/publishing/articleOnlineDetail.apexp?id='+ kbArticle[0].KnowledgeArticleId+'&lang='+kbArticle[0].Language ;
          system.debug('URL is'+fullRecordURL );
          casealias.Article__c='<a href="'+fullRecordURL +'">'+kbArticle[0].Title+'</a>';
       }
       if(kbArticle[0].IsMasterLanguage == False)
       {
         fullRecordURL= fullRecordURL +'/knowledge/publishing/articleTranslationPublishedDetail.apexp?id='+ kbArticle[0].KnowledgeArticleId+'&lang='+kbArticle[0].Language ;
         system.debug('URL is'+fullRecordURL );
         casealias.Article__c='<a href="'+fullRecordURL +'">'+kbArticle[0].Title+'</a>';
         
         if(MasterArticle.size()>0)
        {
          fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm();
          fullRecordURL= fullRecordURL +'/knowledge/publishing/articleOnlineDetail.apexp?id='+ MasterArticle[0].KnowledgeArticleId+'&lang='+MasterArticle[0].Language ;
          system.debug('URL is'+fullRecordURL );
          casealias.Source_Article__c='<a href="'+fullRecordURL +'">'+MasterArticle[0].Title+'</a>';
        }  
       }
       if(MasterArticle.size()>0)
       {
           casealias.Article_Owner__c=MasterArticle[0].Owner_Name__c;
           //casealias.Controlled_Content__c=MasterArticle[0].Controlled_Content__c;
       }
       else
       { 
          casealias.Article_Owner__c=kbArticle[0].Owner_Name__c;
          //casealias.Controlled_Content__c=kbArticle[0].Controlled_Content__c;
       }
       if(kbArticle[0].IsMasterLanguage == True)
       {
        casealias.Type_Of_Article__c = kbArticle[0].Article_Category__c;
       }
       else
       {
         if(MasterArticle.size()>0)
         {
           casealias.Type_Of_Article__c = MasterArticle[0].Article_Category__c;
         }  
       }
     Insert casealias ;
     //fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm();
     //fullRecordURL= fullRecordURL +'/knowledge/publishing/articlePreview.apexp?id='+kbArticle[0].Id+'&popup=true&pubstatus=o&preview=true';

     //PageReference pg = new PageReference(fullRecordURL);
     //pg.setRedirect(false);
     //ApexPages.AddMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM,'Your feedback was processed successfully. Thank you for taking the time!'));
      callfunc1 ='<script> func(); </script>';
      Visible=False;
      return null;
     }
     }
     Catch(Exception e)
     {
       ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Something went wrong while processing your feedback. Please try again or contact IT support.'));
       return null;
     }
     return null;
    }
//US232503: Method is written for Attach to case button on Article
    public void attachToCase(){
     try{
  
     if(caseID!=null  && kwaID!=null){
     ca.CaseID = caseID;
     ca.KnowledgeArticleId = kwaId;
     //Added language to link it with translations - As R9 warranty defect 
     ca.ArticleLanguage = kbArticle[0].Language;
     insert ca;
     
     }
    }
      Catch(Exception e)
     {
      IsValid = true;
     }
               
  }

//US232503: Logic to Store Article type fields and Current User detail on “Article View” object.
    public void insertArticle(){
    
     usrID = Userinfo.getUserId();
     User usr = [Select Id, Username, Country, Profile.Name, UserRoleId,  Name, Vendor_Location__c, Locale__c from User where Id=:usrID];
   
     Knowledge_Article__kav kArt = [Select Id, KnowledgeArticleId, Article_category__c, Title, ArticleNumber, Main_Article_Group_Code__c, Issue_Type__c, Business_Unit_Code__c, Business_Group_Code__c, VersionNumber, Language from Knowledge_Article__kav where Id= :KAId];
     
     Article_View__c arview = new Article_View__c();     
     arview.User_Locale_Name__c = usr.Locale__c;
     arview.User_Vendor_Location__c = usr.Vendor_Location__c;
     arview.User__c = usr.Id;
     arview.User_Country__c= usr.Country; 
     arview.User_Profile_Name__c = usr.Profile.Name ;
     
    if(usr.UserRoleId != null){
       UserRole usrrole = [Select Name from UserRole where Id=:usr.UserRoleId];
       arview.User_Role_Name__c = usrrole.Name;  
    } 
  
     arview.Case__c = caseID;
     arview.Article_BU_Code__c = kArt.Business_Unit_Code__c;
     arview.Article_BG_Code__c = kArt.Business_Group_Code__c;
     arview.Article_Language__c = kArt.Language;
     arview.Article_MAG_Code__c = kArt.Main_Article_Group_Code__c;
     arview.Article_Issue_Type__c = kArt.Issue_Type__c;
     arview.Article_Category__c = kArt.Article_category__c;
     arview.Article_Number__c = kArt.ArticleNumber;
     arview.Article_Title__c = kArt.Title;
     arview.Article_Version_Id__c = kArt.Id;  
     arview.Created_Date_Time__c = system.now();
     arview.Article_Id__c = kArt.KnowledgeArticleId;
        try{            
            insert arview;
        }
        catch(Exception e){
            system.debug('Exception: '+e.getMessage());
        }
    }
}