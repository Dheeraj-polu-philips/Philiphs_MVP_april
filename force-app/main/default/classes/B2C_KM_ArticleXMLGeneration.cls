/**
@Classname:		B2C_KM_ArticleXMLGeneration
@Description:	This class is written to add locale logic and generate XML.
@Author:		Chiranjeeb Dhar
@Modified:		06/12/2019 -  Rahul Gupta - US191703 - Embed YouTube videos in articles
@Modified:		07/18/2019 -  Rahul Gupta - US374173 - Include Youtube videos field in XML only when Custom Label B2C_KM_EnableYoutubeFields value is True
@Modified: 		18/03/2021 -  Piyush Sharma - US1237492 - KM:: Public Knowledge Base History - Logic Upgrade - added track status New.
@Modified: 		26/03/2021 -  Piyush Sharma - 1221286 - KM:: (Re)generate XMLs via the master article UI  (Development) - XML generation for particular Article.
@Modified: 		10/12/2021 -  Piyush Sharma	- 1708507 - Bifuracted XML creation in Simple and queueable class based on the Limit Query Rows. 
@Modified:		28/04/2022 -  Piyush Sharma	- Added field to implement Related Aticle Logic
@Modified:		07/07/2023 -  Nandan S - US - 2595784 Removed unnecessary System.Debug statements to improve the performance of the execution time.
@Modified		04/04/2025 -  Nithin Vemula - Added Country check to Custom Data Categories Logic (US-3664245)
@Modified:      30/05/2025 -  Nithin Vemula - Prod fix for the 201-SOQL error.
@Modified       08/07/2025 -  Shanvi Kayal  - SOQL in negative expressions fix.(US-3775402) 
**/
public with sharing class B2C_KM_ArticleXMLGeneration
{
    
    Public void KMArticleXMLGeneration(List<KnowledgeArticle> LstKMArticle)
    {
        List<Knowledge_Article__KAV> LstArticle = new List<Knowledge_Article__KAV>();
        List<Knowledge_Article__KAV> LstArchivedArticle = new List<Knowledge_Article__KAV>();
        try
        {
            //Variables to hold locale and article number information for AEM tracking object
            String localeTrack ;
            String articleNumTrack ;
            String articleIdTrack ;
            String ctnList;
            List<AEM_Article_Publication_Check__c> lstarticlePubCheckList = new List<AEM_Article_Publication_Check__c>();
            Set<Id> SetofKnowledgeArticleId = new Set<Id>();
            Set<Id> SetofArticleId = new Set<Id>();
            Set<Id> SetofMasterArticleId = new Set<Id>();
            Set<Id> SetofMasterArticleId1 = new Set<Id>();
            Set<String> LanguageISO= new Set<String>();
            Set<String> LanguageISO1= new Set<String>();
            Map<String,List<Locale__c>> MapofLanguageandLocale = new Map<String,List<Locale__c>>();
            Map<String,Set<String>> MapofDGandArticle = new Map<String,Set<String>>();
            List<Document> LstDocumenttoInsert = new List<Document>();
            Map<ID,Knowledge_Article__KAV> mapofmasterasticle = new Map<ID,Knowledge_Article__KAV>();
            map<string,B2C_Article_Category_Ranking__c> articleCategoryMap = B2C_Article_Category_Ranking__c.getall();
            //Added By Nithin
            List<Knowledge_Article__KAV> masterArticles = new List<Knowledge_Article__KAV>();
            Map<Id, List<Knowledge_Article__DataCategorySelection>> dcMap = new Map<Id, List<Knowledge_Article__DataCategorySelection>>();
            //Subhro - US239433
            String RunBatchORArticleId = Label.B2C_KM_Batch_Article_ID;
            
            for(KnowledgeArticle kav : LstKMArticle)
            {
                SetofKnowledgeArticleId.add(kav.Id);
            } 
            B2C_KM_DateTime__c dateTimeVal = new B2C_KM_DateTime__c ();
            dateTimeVal = [Select Id, Name, Batch_DateTime__c from B2C_KM_DateTime__c limit 1];
            //Line 55 to 60 added- Using RecordType Ids from custom label to avoid negative filter (NOT IN) on RecordType.Name in SOQL given below (Shanvi)-US3775402
            Set<Id> excludedRecordTypeIds = new Set<Id>();
            List<String> idList = Label.B2C_KM_RecordTypes.split(',');
            
            for (String idVal : idList) {
                if (!String.isBlank(idVal)) {
                    excludedRecordTypeIds.add(idVal.trim());
                }
            }

            // 1221286 added line 51 to 61 (if changes as else if at 62) - to generate xml's via generate xml button from knowledge articles.
            List<Knowledge_Article__DataCategorySelection> dataCategoryList = new List<Knowledge_Article__DataCategorySelection>();
            if(B2C_KM_XMLGenerator.isCustomGenerate == True && B2C_KM_XMLGenerator.KAId!=null && B2C_KM_XMLGenerator.KAId!='' ){
                LstArticle = [Select RecordType.Name,Main_Body__c,B2C_Data_Categories__c, Business_Group_Code__c,Business_Unit_Code__c,VersionNumber,PublishStatus,Internal_Comments__c,URLName,
                              Main_Article_Group_Code__c,Summary,Issue_Type__c,Article_Ranking__c,Article_Category__c,IsMasterLanguage ,KnowledgeArticleId ,ArticleNumber,MasterVersionId,
                              Language,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid,YouTube_Video_Main__c,YouTube_Video1__c, YouTube_Video2__c,YouTube_Video3__c,YouTube_Video4__c, 
                              YouTube_Video5__c, title1__c,body1__c,BodyRich1__c,Scene7_Image1__c,Attachment1__c,Alt_Tag_Attachment1__c,Image1__c,Alt_Tag_Image1__c,Video1__c,title2__c,
                              body2__c,BodyRich2__c,Scene7_Image2__c,Attachment2__c,Alt_Tag_Attachment2__c,Image2__c,Alt_Tag_Image2__c,Video2__c,title3__c,body3__c,BodyRich3__c,
                              Scene7_Image3__c,Attachment3__c,Alt_Tag_Attachment3__c,Image3__c,Alt_Tag_Image3__c,Video3__c,title4__c,body4__c,BodyRich4__c,Scene7_Image4__c,Attachment4__c,
                              Alt_Tag_Attachment4__c,Image4__c,Alt_Tag_Image4__c,Video4__c,title5__c,body5__c,BodyRich5__c,Scene7_Image5__c,Attachment5__c,Alt_Tag_Attachment5__c,
                              Image5__c,Alt_Tag_Image5__c,Video5__c,title6__c,Body0__c,body6__c,BodyRich6__c,Scene7_Image6__c,Attachment6__c,Alt_Tag_Attachment6__c,Image6__c,
                              Alt_Tag_Image6__c,Video6__c,title7__c,body7__c,BodyRich7__c,Scene7_Image7__c,Attachment7__c,Alt_Tag_Attachment7__c,Image7__c,Alt_Tag_Image7__c,Video7__c,
                              title8__c,body8__c,BodyRich8__c,Scene7_Image8__c,Attachment8__c,Alt_Tag_Attachment8__c,Image8__c,Alt_Tag_Image8__c,Video8__c,title9__c,body9__c,
                              BodyRich9__c,Scene7_Image9__c,Attachment9__c,Alt_Tag_Attachment9__c,Image9__c,Alt_Tag_Image9__c,Video9__c,title10__c,body10__c,BodyRich10__c,
                              Scene7_Image10__c,Attachment10__c,Alt_Tag_Attachment10__c,Image10__c,Alt_Tag_Image10__c,Video10__c,title11__c,body11__c,Scene7_Image11__c,Attachment11__c,
                              Alt_Tag_Attachment11__c,Image11__c,Alt_Tag_Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,Alt_Tag_Attachment12__c,
                              Image12__c,Alt_Tag_Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Alt_Tag_Attachment13__c,
                              Image13__c,Alt_Tag_Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Alt_Tag_Attachment14__c,
                              Image14__c,Alt_Tag_Image14__c,Video14__c,title15__c,body15__c,
                              Scene7_Image15__c,Attachment15__c,Alt_Tag_Attachment15__c,Image15__c,Alt_Tag_Image15__c,Video15__c,
                              B2C_KM_Custom_LastModifiedDate__c, title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Alt_Tag_Attachment16__c,
                              Image16__c,Alt_Tag_Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Alt_Tag_Attachment17__c,
                              Image17__c,Alt_Tag_Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Alt_Tag_Attachment18__c,
                              Image18__c,Alt_Tag_Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,Attachment19__c,Alt_Tag_Attachment19__c,
                              Image19__c,Alt_Tag_Image19__c,Video19__c, title20__c,body20__c,
                              Scene7_Image20__c,Attachment20__c,Alt_Tag_Attachment20__c,Image20__c,Alt_Tag_Image20__c,Video20__c,Main_Atachment__c,
                              Alt_Tag_Attachment__c,Alt_Tag_Image__c,Main_Image__c,Main_Image_Scene__c,Main_Video__c,All_CTN_Information__c,Main_Image1__c,Main_Image2__c,
                              Main_Image3__c,Main_Image4__c,Main_Image5__c,Image1_1__c,Image1_2__c,Image1_3__c,Image1_4__c,Image1_5__c,Image2_1__c,Image2_2__c,Image2_3__c,
                              Image2_4__c,Image2_5__c,Image3_1__c,Image3_2__c,Image3_3__c,Image3_4__c,Image3_5__c,Main_Alt_Tag_Image1__c,
                              Main_Alt_Tag_Image2__c,Main_Alt_Tag_Image3__c,
                              Main_Alt_Tag_Image4__c,Main_Alt_Tag_Image5__c,Alt_Tag_Image1_1__c,Alt_Tag_Image1_2__c,Alt_Tag_Image1_3__c,Alt_Tag_Image1_4__c,Alt_Tag_Image1_5__c,
                              Alt_Tag_Image2_1__c,Alt_Tag_Image2_2__c,Alt_Tag_Image2_3__c,Alt_Tag_Image2_4__c,Alt_Tag_Image2_5__c, Alt_Tag_Image3_1__c,Alt_Tag_Image3_2__c,
                              Alt_Tag_Image3_3__c,Alt_Tag_Image3_4__c,
                              Alt_Tag_Image3_5__c,Article_Number_1__c, Article_Number_2__c, Article_Number_3__c, Article_Number_4__c, Article_Number_5__c,
                              Related_Title_1__r.title, Related_Title_2__r.title, Related_Title_3__r.title, Related_Title_4__r.title, Related_Title_5__r.title,  Related_Title_1__r.LastModifiedDate,
                              Related_Title_2__r.LastModifiedDate, Related_Title_3__r.LastModifiedDate, Related_Title_4__r.LastModifiedDate, Related_Title_5__r.LastModifiedDate,
                              Related_Title_1__r.KnowledgeArticleID, Related_Title_2__r.KnowledgeArticleID, Related_Title_3__r.KnowledgeArticleID,
                              Related_Title_4__r.KnowledgeArticleID, Related_Title_5__r.KnowledgeArticleID,
                              Related_Title_1__r.Article_Category__c, Related_Title_2__r.Article_Category__c,
                              Related_Title_3__r.Article_Category__c, Related_Title_4__r.Article_Category__c, Related_Title_5__r.Article_Category__c ,Related_Title_1__r.ArticleNumber,
                              Related_Title_2__r.ArticleNumber, Related_Title_3__r.ArticleNumber, Related_Title_4__r.ArticleNumber, Related_Title_5__r.ArticleNumber
                              from Knowledge_Article__kav 
                              where KnowledgeArticleId in: SetofKnowledgeArticleId  
                              and PublishStatus=:'Online'
                              and IsVisibleInPkb=:True 
                              AND RecordTypeId NOT IN :excludedRecordTypeIds];
                
                LstArchivedArticle = [Select RecordType.Name,B2C_Data_Categories__c,Main_Body__c,Business_Group_Code__c,Business_Unit_Code__c,VersionNumber,PublishStatus,Internal_Comments__c,URLName, Main_Article_Group_Code__c,Summary,Issue_Type__c,Article_Ranking__c,Article_Category__c,IsMasterLanguage ,KnowledgeArticleId ,ArticleNumber,MasterVersionId,Language,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid, YouTube_Video_Main__c,YouTube_Video1__c, YouTube_Video2__c,YouTube_Video3__c,YouTube_Video4__c, YouTube_Video5__c, title1__c,body1__c,BodyRich1__c,Scene7_Image1__c,Attachment1__c,Alt_Tag_Attachment1__c,Image1__c,Alt_Tag_Image1__c,Video1__c,title2__c,body2__c,BodyRich2__c,Scene7_Image2__c,Attachment2__c,Alt_Tag_Attachment2__c,Image2__c,Alt_Tag_Image2__c,Video2__c,title3__c,body3__c,BodyRich3__c,Scene7_Image3__c,Attachment3__c,Alt_Tag_Attachment3__c,Image3__c,Alt_Tag_Image3__c,Video3__c,title4__c,body4__c,BodyRich4__c,Scene7_Image4__c,Attachment4__c,Alt_Tag_Attachment4__c,Image4__c,Alt_Tag_Image4__c,Video4__c,title5__c,body5__c,BodyRich5__c,Scene7_Image5__c,Attachment5__c,Alt_Tag_Attachment5__c,Image5__c,Alt_Tag_Image5__c,Video5__c,title6__c,Body0__c,body6__c,BodyRich6__c,Scene7_Image6__c,Attachment6__c,Alt_Tag_Attachment6__c,Image6__c,Alt_Tag_Image6__c,Video6__c,title7__c,body7__c,BodyRich7__c,Scene7_Image7__c,Attachment7__c,Alt_Tag_Attachment7__c,Image7__c,Alt_Tag_Image7__c,Video7__c,title8__c,body8__c,BodyRich8__c,Scene7_Image8__c,Attachment8__c,Alt_Tag_Attachment8__c,Image8__c,Alt_Tag_Image8__c,Video8__c,title9__c,body9__c,BodyRich9__c,Scene7_Image9__c,Attachment9__c,Alt_Tag_Attachment9__c,Image9__c,Alt_Tag_Image9__c,Video9__c,title10__c,body10__c,BodyRich10__c,Scene7_Image10__c,Attachment10__c,Alt_Tag_Attachment10__c,Image10__c,Alt_Tag_Image10__c,Video10__c,title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Alt_Tag_Attachment11__c,Image11__c,Alt_Tag_Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,Alt_Tag_Attachment12__c,Image12__c,Alt_Tag_Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Alt_Tag_Attachment13__c,Image13__c,Alt_Tag_Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Alt_Tag_Attachment14__c,Image14__c,Alt_Tag_Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Alt_Tag_Attachment15__c,Image15__c,Alt_Tag_Image15__c,Video15__c,
                                      title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Alt_Tag_Attachment16__c,Image16__c,Alt_Tag_Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Alt_Tag_Attachment17__c,Image17__c,Alt_Tag_Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Alt_Tag_Attachment18__c,Image18__c,Alt_Tag_Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,Attachment19__c,Alt_Tag_Attachment19__c,Image19__c,Alt_Tag_Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Alt_Tag_Attachment20__c,Image20__c,Alt_Tag_Image20__c,Video20__c,Main_Atachment__c,Alt_Tag_Attachment__c,Alt_Tag_Image__c,Main_Image__c,Main_Image_Scene__c,Main_Video__c,All_CTN_Information__c,Main_Image1__c,Main_Image2__c,Main_Image3__c,Main_Image4__c,Main_Image5__c,Image1_1__c,Image1_2__c,Image1_3__c,Image1_4__c,Image1_5__c,Image2_1__c,Image2_2__c,Image2_3__c,Image2_4__c,Image2_5__c,Image3_1__c,Image3_2__c,Image3_3__c,Image3_4__c,Image3_5__c,Main_Alt_Tag_Image1__c,Main_Alt_Tag_Image2__c,Main_Alt_Tag_Image3__c,Main_Alt_Tag_Image4__c,Main_Alt_Tag_Image5__c,Alt_Tag_Image1_1__c,Alt_Tag_Image1_2__c,Alt_Tag_Image1_3__c,Alt_Tag_Image1_4__c,Alt_Tag_Image1_5__c,Alt_Tag_Image2_1__c,Alt_Tag_Image2_2__c,Alt_Tag_Image2_3__c,Alt_Tag_Image2_4__c,Alt_Tag_Image2_5__c,Alt_Tag_Image3_1__c,Alt_Tag_Image3_2__c,Alt_Tag_Image3_3__c,Alt_Tag_Image3_4__c,Alt_Tag_Image3_5__c from Knowledge_Article__kav where KnowledgeArticleId in: SetofKnowledgeArticleId  and PublishStatus=:'Archived' and IsVisibleInPkb=:True
                                      AND RecordTypeId NOT IN :excludedRecordTypeIds];
                
            } 
            else if(RunBatchORArticleId == 'batch')
            {
                LstArticle = [Select RecordType.Name,Main_Body__c,B2C_Data_Categories__c,Business_Group_Code__c,Business_Unit_Code__c,VersionNumber,
                              PublishStatus,Internal_Comments__c,URLName, Main_Article_Group_Code__c,Summary,Issue_Type__c,Article_Ranking__c,
                              Article_Category__c,IsMasterLanguage ,KnowledgeArticleId ,ArticleNumber,MasterVersionId,Language,LastModifiedDate,
                              LastModifiedBy.Name, id,Title,ownerid,YouTube_Video_Main__c,YouTube_Video1__c, YouTube_Video2__c,YouTube_Video3__c,
                              YouTube_Video4__c, YouTube_Video5__c,title1__c,body1__c,BodyRich1__c,Scene7_Image1__c,Attachment1__c,
                              Alt_Tag_Attachment1__c,Image1__c,Alt_Tag_Image1__c,Video1__c,title2__c,body2__c,BodyRich2__c,Scene7_Image2__c,
                              Attachment2__c,Alt_Tag_Attachment2__c,Image2__c,Alt_Tag_Image2__c,Video2__c,title3__c,body3__c,BodyRich3__c,
                              Scene7_Image3__c,Attachment3__c,Alt_Tag_Attachment3__c,Image3__c,Alt_Tag_Image3__c,Video3__c,title4__c,body4__c,BodyRich4__c,
                              Scene7_Image4__c,Attachment4__c,Alt_Tag_Attachment4__c,Image4__c,Alt_Tag_Image4__c,Video4__c,
                              title5__c,body5__c,BodyRich5__c,Scene7_Image5__c,Attachment5__c,Alt_Tag_Attachment5__c,Image5__c,
                              Alt_Tag_Image5__c,Video5__c, title6__c,Body0__c,body6__c,BodyRich6__c,Scene7_Image6__c,Attachment6__c,
                              Alt_Tag_Attachment6__c,Image6__c,Alt_Tag_Image6__c,Video6__c,title7__c,body7__c,BodyRich7__c,Scene7_Image7__c,
                              Attachment7__c,Alt_Tag_Attachment7__c,Image7__c,Alt_Tag_Image7__c,Video7__c,title8__c,body8__c,BodyRich8__c,
                              Scene7_Image8__c,Attachment8__c,Alt_Tag_Attachment8__c,Image8__c,Alt_Tag_Image8__c,Video8__c,title9__c,
                              body9__c,BodyRich9__c,Scene7_Image9__c,Attachment9__c,Alt_Tag_Attachment9__c,Image9__c,Alt_Tag_Image9__c,
                              Video9__c,title10__c,body10__c,BodyRich10__c,Scene7_Image10__c,Attachment10__c,Alt_Tag_Attachment10__c,Image10__c,
                              Alt_Tag_Image10__c,Video10__c,title11__c,body11__c,Scene7_Image11__c,Attachment11__c,
                              Alt_Tag_Attachment11__c,Image11__c,Alt_Tag_Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,
                              Attachment12__c,Alt_Tag_Attachment12__c,Image12__c,Alt_Tag_Image12__c,Video12__c,title13__c,body13__c,
                              Scene7_Image13__c,Attachment13__c,Alt_Tag_Attachment13__c,Image13__c,Alt_Tag_Image13__c,Video13__c,title14__c,
                              body14__c,Scene7_Image14__c,Attachment14__c,Alt_Tag_Attachment14__c,Image14__c,Alt_Tag_Image14__c,Video14__c,
                              title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Alt_Tag_Attachment15__c,Image15__c,Alt_Tag_Image15__c,
                              Video15__c,title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Alt_Tag_Attachment16__c,Image16__c,
                              Alt_Tag_Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Alt_Tag_Attachment17__c,
                              Image17__c,Alt_Tag_Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,
                              Alt_Tag_Attachment18__c,Image18__c,Alt_Tag_Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,
                              Attachment19__c,Alt_Tag_Attachment19__c,Image19__c,Alt_Tag_Image19__c,Video19__c,title20__c,body20__c,
                              Scene7_Image20__c,Attachment20__c,Alt_Tag_Attachment20__c,Image20__c,Alt_Tag_Image20__c,Video20__c,                                     
                              B2C_KM_Custom_LastModifiedDate__c, Main_Atachment__c,Alt_Tag_Attachment__c,Alt_Tag_Image__c,Main_Image__c,
                              Main_Image_Scene__c,Main_Video__c,All_CTN_Information__c,Main_Image1__c,Main_Image2__c,Main_Image3__c,
                              Main_Image4__c,Main_Image5__c,Image1_1__c,Image1_2__c,Image1_3__c,Image1_4__c,Image1_5__c,Image2_1__c,
                              Image2_2__c,Image2_3__c,Image2_4__c,Image2_5__c,Image3_1__c,Image3_2__c,Image3_3__c,Image3_4__c,Image3_5__c,
                              Main_Alt_Tag_Image1__c,Main_Alt_Tag_Image2__c,Main_Alt_Tag_Image3__c,Main_Alt_Tag_Image4__c,Main_Alt_Tag_Image5__c,
                              Alt_Tag_Image1_1__c,Alt_Tag_Image1_2__c,Alt_Tag_Image1_3__c,Alt_Tag_Image1_4__c,Alt_Tag_Image1_5__c,
                              Alt_Tag_Image2_1__c,Alt_Tag_Image2_2__c,Alt_Tag_Image2_3__c,Alt_Tag_Image2_4__c,Alt_Tag_Image2_5__c,
                              Alt_Tag_Image3_1__c,Alt_Tag_Image3_2__c,Alt_Tag_Image3_3__c,Alt_Tag_Image3_4__c,Alt_Tag_Image3_5__c,
                              Article_Number_1__c, Article_Number_2__c, Article_Number_3__c, Article_Number_4__c, Article_Number_5__c,
                              Related_Title_1__r.title, Related_Title_2__r.title, Related_Title_3__r.title, Related_Title_4__r.title, 
                              Related_Title_5__r.title,Related_Title_1__r.LastModifiedDate, Related_Title_2__r.LastModifiedDate,
                              Related_Title_3__r.LastModifiedDate, Related_Title_4__r.LastModifiedDate, Related_Title_5__r.LastModifiedDate,
                              Related_Title_1__r.KnowledgeArticleID, Related_Title_2__r.KnowledgeArticleID, Related_Title_3__r.KnowledgeArticleID, 
                              Related_Title_4__r.KnowledgeArticleID, Related_Title_5__r.KnowledgeArticleID,
                              Related_Title_1__r.Article_Category__c, Related_Title_2__r.Article_Category__c,
                              Related_Title_3__r.Article_Category__c, Related_Title_4__r.Article_Category__c, 
                              Related_Title_5__r.Article_Category__c ,
                              Related_Title_1__r.ArticleNumber, Related_Title_2__r.ArticleNumber,
                              Related_Title_3__r.ArticleNumber, Related_Title_4__r.ArticleNumber, Related_Title_5__r.ArticleNumber
                              from Knowledge_Article__kav 
                              where KnowledgeArticleId in: SetofKnowledgeArticleId  
                              and PublishStatus=:'Online'
                              and IsVisibleInPkb=:True 
                              and LastModifiedDate >=:dateTimeVal.Batch_DateTime__c 
                              AND RecordTypeId NOT IN :excludedRecordTypeIds];
                
                LstArchivedArticle = [Select RecordType.Name,B2C_Data_Categories__c,Main_Body__c,Business_Group_Code__c,Business_Unit_Code__c,VersionNumber,PublishStatus,Internal_Comments__c,URLName, Main_Article_Group_Code__c,Summary,Issue_Type__c,Article_Ranking__c,Article_Category__c,IsMasterLanguage ,KnowledgeArticleId ,ArticleNumber,MasterVersionId,Language,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid,YouTube_Video_Main__c,YouTube_Video1__c, YouTube_Video2__c,YouTube_Video3__c,YouTube_Video4__c, YouTube_Video5__c,title1__c,body1__c,BodyRich1__c,Scene7_Image1__c,Attachment1__c,Alt_Tag_Attachment1__c,Image1__c,Alt_Tag_Image1__c,Video1__c,title2__c,body2__c,BodyRich2__c,Scene7_Image2__c,Attachment2__c,Alt_Tag_Attachment2__c,Image2__c,Alt_Tag_Image2__c,Video2__c,title3__c,body3__c,BodyRich3__c,Scene7_Image3__c,Attachment3__c,Alt_Tag_Attachment3__c,Image3__c,Alt_Tag_Image3__c,Video3__c,title4__c,body4__c,BodyRich4__c,Scene7_Image4__c,Attachment4__c,Alt_Tag_Attachment4__c,Image4__c,Alt_Tag_Image4__c,Video4__c,title5__c,body5__c,BodyRich5__c,Scene7_Image5__c,Attachment5__c,Alt_Tag_Attachment5__c,Image5__c,Alt_Tag_Image5__c,Video5__c,title6__c,Body0__c,body6__c,BodyRich6__c,Scene7_Image6__c,Attachment6__c,Alt_Tag_Attachment6__c,Image6__c,Alt_Tag_Image6__c,Video6__c,title7__c,body7__c,BodyRich7__c,Scene7_Image7__c,Attachment7__c,Alt_Tag_Attachment7__c,Image7__c,Alt_Tag_Image7__c,Video7__c,title8__c,body8__c,BodyRich8__c,Scene7_Image8__c,Attachment8__c,Alt_Tag_Attachment8__c,Image8__c,Alt_Tag_Image8__c,Video8__c,title9__c,body9__c,BodyRich9__c,Scene7_Image9__c,Attachment9__c,Alt_Tag_Attachment9__c,Image9__c,Alt_Tag_Image9__c,Video9__c,title10__c,body10__c,BodyRich10__c,Scene7_Image10__c,Attachment10__c,Alt_Tag_Attachment10__c,Image10__c,Alt_Tag_Image10__c,Video10__c,
                                      title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Alt_Tag_Attachment11__c,Image11__c,Alt_Tag_Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,Alt_Tag_Attachment12__c,Image12__c,Alt_Tag_Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Alt_Tag_Attachment13__c,Image13__c,Alt_Tag_Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Alt_Tag_Attachment14__c,Image14__c,Alt_Tag_Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Alt_Tag_Attachment15__c,Image15__c,Alt_Tag_Image15__c,Video15__c,
                                      title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Alt_Tag_Attachment16__c,Image16__c,Alt_Tag_Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Alt_Tag_Attachment17__c,Image17__c,Alt_Tag_Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Alt_Tag_Attachment18__c,Image18__c,Alt_Tag_Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,Attachment19__c,Alt_Tag_Attachment19__c,Image19__c,Alt_Tag_Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Alt_Tag_Attachment20__c,Image20__c,Alt_Tag_Image20__c,Video20__c,Main_Atachment__c,Alt_Tag_Attachment__c,Alt_Tag_Image__c,Main_Image__c,Main_Image_Scene__c,Main_Video__c,All_CTN_Information__c,
                                      Main_Image1__c,Main_Image2__c,Main_Image3__c,Main_Image4__c,Main_Image5__c,Image1_1__c,Image1_2__c,Image1_3__c,Image1_4__c,Image1_5__c,Image2_1__c,Image2_2__c,Image2_3__c,Image2_4__c,Image2_5__c,Image3_1__c,Image3_2__c,Image3_3__c,Image3_4__c,Image3_5__c,Main_Alt_Tag_Image1__c,Main_Alt_Tag_Image2__c,Main_Alt_Tag_Image3__c,Main_Alt_Tag_Image4__c,Main_Alt_Tag_Image5__c,Alt_Tag_Image1_1__c,Alt_Tag_Image1_2__c,Alt_Tag_Image1_3__c,Alt_Tag_Image1_4__c,Alt_Tag_Image1_5__c,Alt_Tag_Image2_1__c,Alt_Tag_Image2_2__c,Alt_Tag_Image2_3__c,Alt_Tag_Image2_4__c,Alt_Tag_Image2_5__c,Alt_Tag_Image3_1__c,Alt_Tag_Image3_2__c,Alt_Tag_Image3_3__c,Alt_Tag_Image3_4__c,Alt_Tag_Image3_5__c
                                      from Knowledge_Article__kav 
                                      where KnowledgeArticleId in: SetofKnowledgeArticleId  and PublishStatus=:'Archived' and IsVisibleInPkb=:True and 
                                      LastModifiedDate >=:dateTimeVal.Batch_DateTime__c AND RecordTypeId NOT IN :excludedRecordTypeIds];
            }  
            else
            {
                LstArticle = [Select RecordType.Name,B2C_Data_Categories__c,Main_Body__c,Business_Group_Code__c,Business_Unit_Code__c,VersionNumber,PublishStatus,Internal_Comments__c,URLName, Main_Article_Group_Code__c,Summary,Issue_Type__c,Article_Ranking__c,Article_Category__c,IsMasterLanguage ,KnowledgeArticleId ,ArticleNumber,MasterVersionId,Language,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid, YouTube_Video_Main__c,YouTube_Video1__c, YouTube_Video2__c,YouTube_Video3__c,YouTube_Video4__c, YouTube_Video5__c, title1__c,body1__c,BodyRich1__c,Scene7_Image1__c,Attachment1__c,Alt_Tag_Attachment1__c,Image1__c,Alt_Tag_Image1__c,Video1__c,title2__c,body2__c,BodyRich2__c,Scene7_Image2__c,Attachment2__c,Alt_Tag_Attachment2__c,Image2__c,Alt_Tag_Image2__c,Video2__c,title3__c,body3__c,BodyRich3__c,Scene7_Image3__c,Attachment3__c,Alt_Tag_Attachment3__c,Image3__c,Alt_Tag_Image3__c,Video3__c,title4__c,body4__c,BodyRich4__c,Scene7_Image4__c,Attachment4__c,Alt_Tag_Attachment4__c,Image4__c,Alt_Tag_Image4__c,Video4__c,title5__c,body5__c,BodyRich5__c,Scene7_Image5__c,Attachment5__c,Alt_Tag_Attachment5__c,Image5__c,Alt_Tag_Image5__c,Video5__c,title6__c,Body0__c,body6__c,BodyRich6__c,Scene7_Image6__c,Attachment6__c,Alt_Tag_Attachment6__c,Image6__c,Alt_Tag_Image6__c,Video6__c,title7__c,body7__c,BodyRich7__c,Scene7_Image7__c,Attachment7__c,Alt_Tag_Attachment7__c,Image7__c,Alt_Tag_Image7__c,Video7__c,title8__c,body8__c,BodyRich8__c,Scene7_Image8__c,Attachment8__c,Alt_Tag_Attachment8__c,Image8__c,Alt_Tag_Image8__c,Video8__c,title9__c,body9__c,BodyRich9__c,Scene7_Image9__c,Attachment9__c,Alt_Tag_Attachment9__c,Image9__c,Alt_Tag_Image9__c,Video9__c,title10__c,body10__c,BodyRich10__c,Scene7_Image10__c,Attachment10__c,Alt_Tag_Attachment10__c,Image10__c,Alt_Tag_Image10__c,Video10__c,
                              title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Alt_Tag_Attachment11__c,Image11__c,Alt_Tag_Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,Alt_Tag_Attachment12__c,Image12__c,Alt_Tag_Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Alt_Tag_Attachment13__c,Image13__c,Alt_Tag_Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Alt_Tag_Attachment14__c,Image14__c,Alt_Tag_Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Alt_Tag_Attachment15__c,Image15__c,Alt_Tag_Image15__c,Video15__c,
                              B2C_KM_Custom_LastModifiedDate__c, title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Alt_Tag_Attachment16__c,Image16__c,Alt_Tag_Image16__c,Video16__c,
                              title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Alt_Tag_Attachment17__c,Image17__c,Alt_Tag_Image17__c,Video17__c,
                              title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Alt_Tag_Attachment18__c,Image18__c,Alt_Tag_Image18__c,Video18__c,
                              title19__c,body19__c,Scene7_Image19__c,Attachment19__c,Alt_Tag_Attachment19__c,Image19__c,Alt_Tag_Image19__c,Video19__c,
                              title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Alt_Tag_Attachment20__c,Image20__c,Alt_Tag_Image20__c,Video20__c,
                              Main_Atachment__c,Alt_Tag_Attachment__c,Alt_Tag_Image__c,Main_Image__c,Main_Image_Scene__c,Main_Video__c,All_CTN_Information__c,
                              Main_Image1__c,Main_Image2__c,Main_Image3__c,Main_Image4__c,Main_Image5__c,
                              Image1_1__c,Image1_2__c,Image1_3__c,Image1_4__c,Image1_5__c,Image2_1__c,Image2_2__c,Image2_3__c,Image2_4__c,Image2_5__c,
                              Image3_1__c,Image3_2__c,Image3_3__c,Image3_4__c,Image3_5__c,
                              Main_Alt_Tag_Image1__c,Main_Alt_Tag_Image2__c,Main_Alt_Tag_Image3__c,Main_Alt_Tag_Image4__c,Main_Alt_Tag_Image5__c,
                              Alt_Tag_Image1_1__c,Alt_Tag_Image1_2__c,Alt_Tag_Image1_3__c,Alt_Tag_Image1_4__c,Alt_Tag_Image1_5__c,
                              Alt_Tag_Image2_1__c,Alt_Tag_Image2_2__c,Alt_Tag_Image2_3__c,Alt_Tag_Image2_4__c,Alt_Tag_Image2_5__c,
                              Alt_Tag_Image3_1__c,Alt_Tag_Image3_2__c,Alt_Tag_Image3_3__c,Alt_Tag_Image3_4__c,Alt_Tag_Image3_5__c,
                              Article_Number_1__c, Article_Number_2__c, Article_Number_3__c, Article_Number_4__c, Article_Number_5__c, 
                              Related_Title_1__r.title, Related_Title_2__r.title, Related_Title_3__r.title, Related_Title_4__r.title, Related_Title_5__r.title,
                              Related_Title_1__r.LastModifiedDate, Related_Title_2__r.LastModifiedDate, Related_Title_3__r.LastModifiedDate,
                              Related_Title_4__r.LastModifiedDate, Related_Title_5__r.LastModifiedDate, 
                              Related_Title_1__r.KnowledgeArticleID, Related_Title_2__r.KnowledgeArticleID, Related_Title_3__r.KnowledgeArticleID, 
                              Related_Title_4__r.KnowledgeArticleID, Related_Title_5__r.KnowledgeArticleID,
                              Related_Title_1__r.Article_Category__c, Related_Title_2__r.Article_Category__c, Related_Title_3__r.Article_Category__c, 
                              Related_Title_4__r.Article_Category__c, Related_Title_5__r.Article_Category__c,
                              Related_Title_1__r.ArticleNumber, Related_Title_2__r.ArticleNumber, Related_Title_3__r.ArticleNumber, 
                              Related_Title_4__r.ArticleNumber, 
                              Related_Title_5__r.ArticleNumber
                              from Knowledge_Article__kav where KnowledgeArticleId in: SetofKnowledgeArticleId  
                              and PublishStatus=:'Online' 
                              and IsVisibleInPkb=:True 
                              AND RecordTypeId NOT IN :excludedRecordTypeIds];
                
                LstArchivedArticle = [Select RecordType.Name,B2C_Data_Categories__c,Main_Body__c,Business_Group_Code__c,Business_Unit_Code__c,VersionNumber,PublishStatus,Internal_Comments__c,URLName, Main_Article_Group_Code__c,Summary,Issue_Type__c,Article_Ranking__c,Article_Category__c,IsMasterLanguage ,KnowledgeArticleId ,ArticleNumber,MasterVersionId,Language,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid, YouTube_Video_Main__c,YouTube_Video1__c, YouTube_Video2__c,YouTube_Video3__c,YouTube_Video4__c, YouTube_Video5__c, title1__c,body1__c,BodyRich1__c,Scene7_Image1__c,Attachment1__c,Alt_Tag_Attachment1__c,Image1__c,Alt_Tag_Image1__c,Video1__c,title2__c,body2__c,BodyRich2__c,Scene7_Image2__c,Attachment2__c,Alt_Tag_Attachment2__c,Image2__c,Alt_Tag_Image2__c,Video2__c,title3__c,body3__c,BodyRich3__c,Scene7_Image3__c,Attachment3__c,Alt_Tag_Attachment3__c,Image3__c,Alt_Tag_Image3__c,Video3__c,title4__c,body4__c,BodyRich4__c,Scene7_Image4__c,Attachment4__c,Alt_Tag_Attachment4__c,Image4__c,Alt_Tag_Image4__c,Video4__c,title5__c,body5__c,BodyRich5__c,Scene7_Image5__c,Attachment5__c,Alt_Tag_Attachment5__c,Image5__c,Alt_Tag_Image5__c,Video5__c,title6__c,Body0__c,body6__c,BodyRich6__c,Scene7_Image6__c,Attachment6__c,Alt_Tag_Attachment6__c,Image6__c,Alt_Tag_Image6__c,Video6__c,title7__c,body7__c,BodyRich7__c,Scene7_Image7__c,Attachment7__c,Alt_Tag_Attachment7__c,Image7__c,Alt_Tag_Image7__c,Video7__c,title8__c,body8__c,BodyRich8__c,Scene7_Image8__c,Attachment8__c,Alt_Tag_Attachment8__c,Image8__c,Alt_Tag_Image8__c,Video8__c,title9__c,body9__c,BodyRich9__c,Scene7_Image9__c,Attachment9__c,Alt_Tag_Attachment9__c,Image9__c,Alt_Tag_Image9__c,Video9__c,title10__c,body10__c,BodyRich10__c,Scene7_Image10__c,Attachment10__c,Alt_Tag_Attachment10__c,Image10__c,Alt_Tag_Image10__c,Video10__c,title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Alt_Tag_Attachment11__c,Image11__c,Alt_Tag_Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,Alt_Tag_Attachment12__c,Image12__c,Alt_Tag_Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Alt_Tag_Attachment13__c,Image13__c,Alt_Tag_Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Alt_Tag_Attachment14__c,Image14__c,Alt_Tag_Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Alt_Tag_Attachment15__c,Image15__c,Alt_Tag_Image15__c,Video15__c,
                                      title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Alt_Tag_Attachment16__c,Image16__c,Alt_Tag_Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Alt_Tag_Attachment17__c,Image17__c,Alt_Tag_Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Alt_Tag_Attachment18__c,Image18__c,Alt_Tag_Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,Attachment19__c,Alt_Tag_Attachment19__c,Image19__c,Alt_Tag_Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Alt_Tag_Attachment20__c,Image20__c,Alt_Tag_Image20__c,Video20__c,Main_Atachment__c,Alt_Tag_Attachment__c,Alt_Tag_Image__c,Main_Image__c,Main_Image_Scene__c,Main_Video__c,All_CTN_Information__c,Main_Image1__c,Main_Image2__c,Main_Image3__c,Main_Image4__c,Main_Image5__c,Image1_1__c,Image1_2__c,Image1_3__c,Image1_4__c,Image1_5__c,Image2_1__c,Image2_2__c,Image2_3__c,Image2_4__c,Image2_5__c,Image3_1__c,Image3_2__c,Image3_3__c,Image3_4__c,Image3_5__c,Main_Alt_Tag_Image1__c,Main_Alt_Tag_Image2__c,Main_Alt_Tag_Image3__c,Main_Alt_Tag_Image4__c,Main_Alt_Tag_Image5__c,Alt_Tag_Image1_1__c,Alt_Tag_Image1_2__c,Alt_Tag_Image1_3__c,Alt_Tag_Image1_4__c,Alt_Tag_Image1_5__c,Alt_Tag_Image2_1__c,Alt_Tag_Image2_2__c,Alt_Tag_Image2_3__c,Alt_Tag_Image2_4__c,Alt_Tag_Image2_5__c,Alt_Tag_Image3_1__c,Alt_Tag_Image3_2__c,Alt_Tag_Image3_3__c,Alt_Tag_Image3_4__c,Alt_Tag_Image3_5__c from Knowledge_Article__kav where KnowledgeArticleId in: SetofKnowledgeArticleId  and PublishStatus=:'Archived' and IsVisibleInPkb=:True
                                      AND RecordTypeId NOT IN :excludedRecordTypeIds];
            }             
            // Locale__c loca = [Select id from Locale__c where id=:'abcd'];               
            for(Knowledge_Article__KAV kav : LstArticle)
            {        
                LanguageISO.add(kav.Language);
                SetofArticleId.add(kav.Id);
                SetofMasterArticleId.add(kav.MasterVersionId);
                //added By Nithin
                if(kav.IsMasterLanguage){
                    masterArticles.add(kav);
                }
            }   
            for(Knowledge_Article__KAV kav : LstArchivedArticle)
            { 
                LanguageISO1.add(kav.Language);
                SetofMasterArticleId1.add(kav.MasterVersionId);
                //added By Nithin
                if(kav.IsMasterLanguage){
                    masterArticles.add(kav);
                }
            }
            map<string,B2C_Issue_Type_Ranking__c> IssueTypeMap = new Map<String,B2C_Issue_Type_Ranking__c>();
            List<B2C_Issue_Type_Ranking__c> LstIssueTypeTank = [Select Name,Issue_Type_Code__c,Issue_Type_Ranking__c,Language__c,Translated_Value__c from B2C_Issue_Type_Ranking__c where Language__c IN : LanguageISO];
            for(B2C_Issue_Type_Ranking__c alias :LstIssueTypeTank)
            {
                String Key=alias.Translated_Value__c+alias.Language__c;
                IssueTypeMap.put(Key,alias);
            }
            
            for(Knowledge_Article__KAV masterarticlealias:[Select id, KnowledgeArticleId,B2C_Data_Categories__c, Title,Article_category__c,Issue_Type__c from Knowledge_Article__KAV where KnowledgeArticleId in: SetofKnowledgeArticleId  and PublishStatus=:'Online' and Language =: 'en_US'])
            {
                mapofmasterasticle.put(masterarticlealias.KnowledgeArticleId,masterarticlealias);
            }
            dataCategoryList  = [SELECT ParentId,DataCategoryName,DataCategoryGroupName FROM Knowledge_Article__DataCategorySelection where (ParentId in:SetofMasterArticleId  OR ParentId in:SetofMasterArticleId1)];
            Set<String> dcLabelList = new Set<String>();
            //Added Null Check
            if(!dataCategoryList.isEmpty()){
                for(Knowledge_Article__DataCategorySelection dcs:dataCategoryList)
                {
                    
                    If(dcs.DataCategoryGroupName == 'Countries')
                    {
                        Set<String> DGName = new Set<String>();
                        if(MapofDGandArticle.containskey(dcs.ParentId))
                        {
                            DGName = MapofDGandArticle.get(dcs.ParentId);
                            MapofDGandArticle.remove(dcs.ParentId);
                            DGName.add(dcs.DataCategoryName);
                            MapofDGandArticle.put(dcs.ParentId,DGName);
                        }
                        else
                        {
                            DGName.add(dcs.DataCategoryName);
                            MapofDGandArticle.put(dcs.ParentId,DGName);
                        }
                    }
                    //Added By Nithin
                    if(dcs.DataCategoryName == 'All'){
                        dcLabelList.add(dcs.DataCategoryGroupName);
                    }
                    else{
                        dcLabelList.add(dcs.DataCategoryName);
                    }
                    if(!dcMap.containsKey(dcs.ParentId)){
                        dcMap.put(dcs.ParentId, new List<Knowledge_Article__DataCategorySelection>());
                    }
                    dcMap.get(dcs.ParentId).add(dcs);
                } 
            }
            

            //Changes done by Nithin Vemula (US-3664245) on April 04, 2025
            Map<Id, Set<Id>> existingMasterDc = new Map<Id, Set<Id>>();
            
            // Collect all unique B2C category IDs from articles
            for (Knowledge_Article__KAV article : masterArticles) {
                Set<Id> categorySet = new Set<Id>();
                if (article.B2C_Data_Categories__c != null) {
                    for (String categoryId : article.B2C_Data_Categories__c.split(';')) {
                        Id cleanId = categoryId.trim();
                        if (cleanId != null) {
                            categorySet.add(cleanId);
                        }
                    } 
                }
                existingMasterDc.put(article.MasterVersionId, categorySet); 
                
            }

            Map<String, B2C_Data_Category__c> apiNameToCategory = new Map<String, B2C_Data_Category__c>();
            Map<Id, B2C_Data_Category__c> idToCategory = new Map<Id, B2C_Data_Category__c>();
            Map<Id, B2C_Data_Category__c> countryCategoriesMap = new Map<Id, B2C_Data_Category__c>();
            
            Set<Id> allCategoryIds = new Set<Id>();
            for (Set<Id> categorySet : existingMasterDc.values()) {
                allCategoryIds.addAll(categorySet);
            }

            for (B2C_Data_Category__c cat : [
                SELECT Id, B2C_API_Name__c, B2C_Top_Level_Category__c, B2C_KM_XML_Path__c
                FROM B2C_Data_Category__c WHERE (Id IN : allCategoryIds OR B2C_API_Name__c IN: dcLabelList)
                
            ]) {
                apiNameToCategory.put(cat.B2C_API_Name__c, cat);
                idToCategory.put(cat.Id, cat);
                if(cat.B2C_Top_Level_Category__c == 'Countries'){
                    countryCategoriesMap.put(cat.Id, cat);
                }
            }
           
            // Process each Knowledge Article to build country-specific map
            for (Knowledge_Article__KAV article : masterArticles) {
                Set<String> countryCodes = new Set<String>();
                
                for (String categoryId : article.B2C_Data_Categories__c.split(';')) {
                    Id cleanId = categoryId.trim();
                    if (countryCategoriesMap.containsKey(cleanId)) {
                        B2C_Data_Category__c country = countryCategoriesMap.get(cleanId);
                        // Handle special "All" case
                        if (country.B2C_API_Name__c == 'Countries') {
                            countryCodes.clear();
                            countryCodes.add('All');
                            break; // No need to check other categories if "All" is found
                        }
                        // Add normal country code
                        else {
                            String code = country.B2C_API_Name__c;
                            countryCodes.add(code);
                        }
                    }
                }
                
                if (!countryCodes.isEmpty()) {
                    if(mapofDGandArticle.containsKey(article.Id)){
                        Set<String> oldDc = mapofDGandArticle.get(article.Id);
                        countryCodes.addAll(oldDc);
                    }
                    mapofDGandArticle.put(article.Id, countryCodes);
                }
            }

            //End of changes done by Nithin
            system.debug('Data Category Map is-->'+MapofDGandArticle);
            List<Locale__c> LstLocale = [Select Language__c,Language_Family__c,Language_Name__c,Loacle_ID__c,SFDC_Language_ID__c,Country_Code__c,DC_Level_1__c,DC_Level_2__c,DC_Level_3__c,DC_Level_4__c,DC_Level_5__c from Locale__c where (SFDC_Language_Id__c in: LanguageISO OR SFDC_Language_ID__c in: LanguageISO1 )];  
            for(Locale__c loc : LstLocale)
            {
                List<Locale__c> LstLocales = new List<Locale__c>();
                if(MapofLanguageandLocale.containskey(loc.SFDC_Language_ID__c))
                {                                     
                    LstLocales = MapofLanguageandLocale.get(loc.SFDC_Language_ID__c);
                    MapofLanguageandLocale.remove(loc.SFDC_Language_ID__c);
                    LstLocales.add(loc);
                    MapofLanguageandLocale.put(loc.SFDC_Language_ID__c,LstLocales);
                }
                else
                {
                    LstLocales.add(loc);
                    MapofLanguageandLocale.put(loc.SFDC_Language_ID__c,LstLocales);
                }    
                
            }
            List<String> localeAndkavIds = new List<String>();
            String LocaleIdForTestClass;
            for(Knowledge_Article__KAV kav : LstArticle) {
                List<Locale__c> LstofLocale = new List<Locale__c>();
                LstofLocale = MapofLanguageandLocale.get(kav.Language);
                if(LstofLocale!=Null) {
                    LocaleIdForTestClass = LstofLocale[0].Id;
                    for(Locale__c loc: LstofLocale) {
                        // 1708507 - Adding list to call Quesueable class - B2C_KM_XMLGenerationQueueable
                        if(Limits.getDMLStatements() > Integer.valueOf((System.Label.B2C_KM_XMLGenerationDML_Limit )) ||
                           Limits.getQueries() > Integer.valueOf((System.Label.B2C_KM_XMLGenerationSOQL_Limit))
                           || Limits.getQueryRows() > Integer.valueOf((System.Label.B2C_KM_XMLGenerationQueryRowsLimit)))  {
                            // Adding to generate XML in Queueable class
                            String locAndkav = loc.Id + '##' + kav.Id;
                            localeAndkavIds.add(locAndkav);
                        } else {
                            // 1708507 - Simple XML Gemeration - B2C_KM_XMLGenerationSimple
                            B2C_KM_XMLGenerationSimple xmlSimple = new B2C_KM_XMLGenerationSimple();
                            xmlSimple.GenerateXML(kav, loc, MapofDGandArticle, mapofmasterasticle, articleCategoryMap, IssueTypeMap, dcMap, apiNameToCategory, idToCategory);
                        }
                    }
                }
            }
            if(!localeAndkavIds.isEmpty()) {
                System.enqueueJob(new B2C_KM_XMLGenerationQueueable(localeAndkavIds, MapofDGandArticle, mapofmasterasticle, articleCategoryMap, IssueTypeMap, dcMap, apiNameToCategory, idToCategory));
            }
            if(Test.isRunningTest()) {
                String locAndkav = LocaleIdForTestClass + '##' + LstArticle[0].Id;
                localeAndkavIds.add(locAndkav);
                System.enqueueJob(new B2C_KM_XMLGenerationQueueable(localeAndkavIds, MapofDGandArticle, mapofmasterasticle, articleCategoryMap, IssueTypeMap, dcMap, apiNameToCategory, idToCategory));
            }
            
            for(Knowledge_Article__KAV kav : LstArchivedArticle)
            {
                List<Locale__c> LstofLocale1 = new List<Locale__c>();
                List<String> locale = new List<String>();
                LstofLocale1 = MapofLanguageandLocale.get(kav.Language);
                Set<String> DataCategoryName1 = new Set<String>();
                DataCategoryName1  = MapofDGandArticle.get(kav.MasterVersionId);
                if(LstofLocale1!=Null)
                {
                    for(Locale__c loc: LstofLocale1 )
                    {
                        String LstofMasterProdCTNs=Null; 
                        if(DataCategoryName1 != Null)
                        {
                           
                            if(kav.Language == loc.SFDC_Language_Id__c && (DataCategoryName1.contains(loc.DC_Level_1__c)|| DataCategoryName1.contains(loc.DC_Level_2__c) || DataCategoryName1.contains(loc.DC_Level_3__c) || DataCategoryName1.contains(loc.DC_Level_4__c)))
                            {
                                Xmlstreamwriter xmlW = new Xmlstreamwriter();
                                xmlW.writeStartDocument('UTF-8','1.0');
                                xmlW.writeStartElement(null,'Articles', null);
                                xmlW.writeAttribute(null,null,'xmlns:xsi','http://www.w3.org/2001/XMLSchema-instance');
                                xmlW.writeAttribute(null,null,'xsi:noNamespaceSchemaLocation','article_xml.xsd');
                                xmlW.writeStartElement(null,'Article',null);
                                xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber);
                                articleNumTrack = kav.ArticleNumber;
                                articleIdTrack = kav.MasterVersionId;
                                xmlW.writeAttribute(null,null,'country',loc.Country_Code__c);
                                xmlW.writeAttribute(null,null,'language',loc.Language__c);
                                xmlW.writeAttribute(null,null,'locale',loc.Loacle_Id__c);
                                localeTrack = loc.Loacle_Id__c;
                                xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                                xmlW.writeAttribute(null,null,'status','DELETED');
                                xmlW.writeAttribute(null,null,'sourceRefLocale',kav.KnowledgeArticleId);
                                if(kav.MasterVersionId != Null && kav.IsMasterLanguage == False)
                                {
                                    xmlW.writeAttribute(null,null,'sourceRefMaster',kav.MasterVersionId );
                                }
                                else
                                {
                                    xmlW.writeAttribute(null,null,'sourceRefMaster','' );
                                }
                                xmlW.writeAttribute(null,null,'bodyContainsMarkdown','true' );
                                if(kav.Article_Ranking__c!= Null)
                                {
                                    xmlW.writeAttribute(null,null,'rank',kav.Article_Ranking__c);
                                }
                                else
                                {
                                    xmlW.writeAttribute(null,null,'rank','');
                                } 
                                xmlW.writeAttribute(null,null,'sourceSystem','XC_SFDC');
                                xmlW.writeAttribute(null,null,'sourceOrganization','PHILIPS');
                                xmlW.writeEndElement();
                                xmlW.writeEndElement();
                                
                                xmlW.writeEndDocument(); //Close XML document
                                String xmlStringxmlRes = xmlW.getXmlString();
                                xmlStringxmlRes = xmlStringxmlRes .replaceAll('<!--', '');
                                xmlStringxmlRes = xmlStringxmlRes .replaceAll('-->', '');
                                String XMLOutput = xmlStringxmlRes;
                                
                                xmlW.close();
                                Document doc = new Document();
                                doc.Body=Blob.ValueOf(XMLOutput);
                                doc.ContentType='.XML';  
                                doc.FolderId=Label.B2C_KM_CQ5_Folder_Id;
                                doc.IsPublic=True;
                                doc.Description=loc.Loacle_Id__c;
                                doc.Name=kav.URLName;
                                //Changed name and description for US239433(Should be uncommented when Informatica and CQ makes changes for De-Duplication)
                                //doc.Name=kav.Title;
                                //doc.Description=kav.ArticleNumber+'_'+loc.Loacle_Id__c;
                                LstDocumenttoInsert.add(doc); 
                                AEM_Article_Publication_Check__c trackRec = new AEM_Article_Publication_Check__c(); 
                                trackRec.Article_Number__c = articleNumTrack;
                                trackRec.Knowledge_Article__c = articleIdTrack;
                                trackRec.Locale__c = localeTrack;
                                trackRec.Type__c = 'Archival'; 
                                // US1237492 - status added as new.
                                trackRec.status__c = 'New';
                                lstarticlePubCheckList.add(trackRec);
                            }
                            
                        }
                    }
                }
            }
            if(LstDocumenttoInsert.size()>0)
                
            {
                Insert LstDocumenttoInsert;
                if(lstarticlePubCheckList.size() > 0)
                {
                    insert lstarticlePubCheckList;
                }
            }
            
        }
        Catch(Exception e)
        {
            system.debug('Error is->'+e);
            // US243160 - KM Error Logging & Alerting
            if(LstArticle != null)
                B2C_ErrorLogUtility.KMXMLerrors(LstArticle,e.getMessage());
            else if(LstArchivedArticle != null)
                B2C_ErrorLogUtility.KMXMLerrors(LstArchivedArticle,e.getMessage());  
        }
        
    }
    
    
}