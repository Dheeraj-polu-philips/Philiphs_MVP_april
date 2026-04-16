/**
@Classname:			B2C_KM_XMLGenerationQueueable
@Description:		This class is written to generate XML in a queueable class for each loacle of an article.
@Author:			Piyush Sharma - December 10, 2021.
@Modified:          Nithin Vemula - May 30, 2025, Prod fix for the 201-SOQL error.
**/
public class B2C_KM_XMLGenerationQueueable implements Queueable {
    Private List<String> localeAndkavIds;
    Private Map<String,Set<String>> MapofDGandArticle = new Map<String,Set<String>>();
    Private Map<ID,Knowledge_Article__KAV> mapofmasterasticle = new Map<ID,Knowledge_Article__KAV>();
    Private map<string,B2C_Article_Category_Ranking__c> articleCategoryMap = new map<string,B2C_Article_Category_Ranking__c>();
    Private map<string,B2C_Issue_Type_Ranking__c> IssueTypeMap = new Map<String,B2C_Issue_Type_Ranking__c>();
    Private Map<Id, List<Knowledge_Article__DataCategorySelection>> dcMap = new Map<Id, List<Knowledge_Article__DataCategorySelection>>();//Added By Nithin
    Private Map<String, B2C_Data_Category__c> apiNameToCategory = new Map<String, B2C_Data_Category__c>();
    Private Map<Id, B2C_Data_Category__c> idToCategory = new Map<Id, B2C_Data_Category__c>();
    public B2C_KM_XMLGenerationQueueable(List<String> localeAndkavIds, Map<String,Set<String>> MapofDGandArticle, Map<ID,Knowledge_Article__KAV> mapofmasterasticle, map<string,B2C_Article_Category_Ranking__c> articleCategoryMap, map<string,B2C_Issue_Type_Ranking__c> IssueTypeMap, Map<Id, List<Knowledge_Article__DataCategorySelection>> dcMap, Map<String, B2C_Data_Category__c> apiNameToCategory,Map<Id, B2C_Data_Category__c> idToCategory ) {
        this.localeAndkavIds = localeAndkavIds;
        this.MapofDGandArticle = MapofDGandArticle;
        this.mapofmasterasticle = mapofmasterasticle;
        this.articleCategoryMap = articleCategoryMap;
        this.IssueTypeMap = IssueTypeMap;
        this.dcMap = dcMap;//Added By Nithin
        this.apiNameToCategory = apiNameToCategory;
        this.idToCategory = idToCategory;
    }
    public void execute(QueueableContext context) {
        if(localeAndkavIds !=null && localeAndkavIds.size() > 0) {
            String localeAndKavId = localeAndkavIds[0];
            String localeId = localeAndKavId.split('##')[0];      
            String kavId = localeAndKavId.split('##')[1];
            
            // XML generation logic in Queueable class.
            List<Locale__c> locales = [SELECT Id, SFDC_Language_ID__c, Country_Code__c, Language__c, Loacle_Id__c,
                                       DC_Level_1__c, DC_Level_2__c, DC_Level_3__c, DC_Level_4__c, Language_Name__c  
                                       FROM Locale__c
                                       WHERE Id = :localeId LIMIT 1
                                      ];
            if(locales.isEmpty()) {
                return;
            }
            List<Knowledge_Article__kav> kavs = [SELECT RecordType.Name, B2C_Data_Categories__c,Main_Body__c, Business_Group_Code__c,
                                                 Business_Unit_Code__c, VersionNumber, PublishStatus, Internal_Comments__c,
                                                 URLName, Main_Article_Group_Code__c, Summary,Issue_Type__c,
                                                 Article_Ranking__c, Article_Category__c, IsMasterLanguage,
                                                 KnowledgeArticleId, ArticleNumber, MasterVersionId, Language,
                                                 LastModifiedDate, LastModifiedBy.Name, id, Title, ownerid,
                                                 YouTube_Video_Main__c, YouTube_Video1__c, YouTube_Video2__c,
                                                 YouTube_Video3__c, YouTube_Video4__c, YouTube_Video5__c, title1__c,
                                                 body1__c, BodyRich1__c, Scene7_Image1__c, Attachment1__c,
                                                 Alt_Tag_Attachment1__c, Image1__c, Alt_Tag_Image1__c, Video1__c, title2__c,
                                                 body2__c, BodyRich2__c, Scene7_Image2__c, Attachment2__c,
                                                 Alt_Tag_Attachment2__c, Image2__c, Alt_Tag_Image2__c, Video2__c, title3__c,
                                                 body3__c, BodyRich3__c, Scene7_Image3__c, Attachment3__c,
                                                 Alt_Tag_Attachment3__c, Image3__c, Alt_Tag_Image3__c, Video3__c, title4__c,
                                                 body4__c, BodyRich4__c, Scene7_Image4__c, Attachment4__c,
                                                 Alt_Tag_Attachment4__c, Image4__c, Alt_Tag_Image4__c, Video4__c, title5__c,
                                                 body5__c, BodyRich5__c, Scene7_Image5__c, Attachment5__c, Alt_Tag_Attachment5__c,
                                                 Image5__c, Alt_Tag_Image5__c, Video5__c, title6__c, Body0__c, body6__c, BodyRich6__c,
                                                 Scene7_Image6__c, Attachment6__c, Alt_Tag_Attachment6__c, Image6__c, Alt_Tag_Image6__c,
                                                 Video6__c, title7__c, body7__c, BodyRich7__c, Scene7_Image7__c, Attachment7__c,
                                                 Alt_Tag_Attachment7__c, Image7__c, Alt_Tag_Image7__c, Video7__c, title8__c,
                                                 body8__c, BodyRich8__c, Scene7_Image8__c, Attachment8__c, Alt_Tag_Attachment8__c,
                                                 Image8__c, Alt_Tag_Image8__c, Video8__c, title9__c, body9__c, BodyRich9__c,
                                                 Scene7_Image9__c, Attachment9__c, Alt_Tag_Attachment9__c, Image9__c,
                                                 Alt_Tag_Image9__c, Video9__c, title10__c, body10__c, BodyRich10__c, Scene7_Image10__c,
                                                 Attachment10__c, Alt_Tag_Attachment10__c, Image10__c, Alt_Tag_Image10__c, Video10__c,
                                                 title11__c, body11__c, Scene7_Image11__c, Attachment11__c, Alt_Tag_Attachment11__c,
                                                 Image11__c, Alt_Tag_Image11__c, Video11__c, title12__c, body12__c, Scene7_Image12__c,
                                                 Attachment12__c, Alt_Tag_Attachment12__c, Image12__c, Alt_Tag_Image12__c, Video12__c,
                                                 title13__c, body13__c, Scene7_Image13__c, Attachment13__c, Alt_Tag_Attachment13__c,
                                                 Image13__c, Alt_Tag_Image13__c, Video13__c, title14__c, body14__c, Scene7_Image14__c,
                                                 Attachment14__c, Alt_Tag_Attachment14__c, Image14__c, Alt_Tag_Image14__c, Video14__c,
                                                 title15__c, body15__c, Scene7_Image15__c, Attachment15__c, Alt_Tag_Attachment15__c,
                                                 Image15__c, Alt_Tag_Image15__c, Video15__c, title16__c, body16__c, Scene7_Image16__c,
                                                 Attachment16__c, Alt_Tag_Attachment16__c, Image16__c, Alt_Tag_Image16__c, Video16__c,
                                                 title17__c, body17__c, Scene7_Image17__c, Attachment17__c, Alt_Tag_Attachment17__c,
                                                 Image17__c, Alt_Tag_Image17__c, Video17__c, title18__c, body18__c, Scene7_Image18__c,
                                                 Attachment18__c, Alt_Tag_Attachment18__c, Image18__c, Alt_Tag_Image18__c, Video18__c,
                                                 title19__c, body19__c, Scene7_Image19__c, Attachment19__c, Alt_Tag_Attachment19__c,
                                                 Image19__c, Alt_Tag_Image19__c, Video19__c, title20__c, body20__c, Scene7_Image20__c,
                                                 Attachment20__c, Alt_Tag_Attachment20__c, Image20__c, Alt_Tag_Image20__c, Video20__c,
                                                 Main_Atachment__c, Alt_Tag_Attachment__c, Alt_Tag_Image__c, Main_Image__c,
                                                 Main_Image_Scene__c, Main_Video__c, All_CTN_Information__c, Main_Image1__c,
                                                 Main_Image2__c, Main_Image3__c, Main_Image4__c, Main_Image5__c, Image1_1__c,
                                                 Image1_2__c, Image1_3__c, Image1_4__c, Image1_5__c, Image2_1__c, Image2_2__c,
                                                 Image2_3__c, Image2_4__c, Image2_5__c, Image3_1__c, Image3_2__c, Image3_3__c,
                                                 Image3_4__c, Image3_5__c, Main_Alt_Tag_Image1__c, Main_Alt_Tag_Image2__c,
                                                 Main_Alt_Tag_Image3__c, Main_Alt_Tag_Image4__c, Main_Alt_Tag_Image5__c,
                                                 Alt_Tag_Image1_1__c, Alt_Tag_Image1_2__c, Alt_Tag_Image1_3__c,
                                                 Alt_Tag_Image1_4__c, Alt_Tag_Image1_5__c, Alt_Tag_Image2_1__c,
                                                 Alt_Tag_Image2_2__c, Alt_Tag_Image2_3__c, Alt_Tag_Image2_4__c,
                                                 Alt_Tag_Image2_5__c, Alt_Tag_Image3_1__c, Alt_Tag_Image3_2__c,
                                                 Alt_Tag_Image3_3__c, Alt_Tag_Image3_4__c, Alt_Tag_Image3_5__c,
                                                 Related_Title_1__r.title, Related_Title_2__r.title,
                                                 Related_Title_3__r.title, Related_Title_4__r.title,
                                                 Related_Title_5__r.title, Related_Title_1__r.LastModifiedDate,
                                                 Related_Title_2__r.LastModifiedDate, Related_Title_3__r.LastModifiedDate,
                                                 Related_Title_4__r.LastModifiedDate, Related_Title_5__r.LastModifiedDate,
                                                 Related_Title_1__r.KnowledgeArticleID, Related_Title_2__r.KnowledgeArticleID,
                                                 Related_Title_3__r.KnowledgeArticleID, Related_Title_4__r.KnowledgeArticleID,
                                                 Related_Title_5__r.KnowledgeArticleID, Related_Title_1__r.Article_Category__c,
                                                 Related_Title_2__r.Article_Category__c, Related_Title_3__r.Article_Category__c,
                                                 Related_Title_4__r.Article_Category__c, Related_Title_5__r.Article_Category__c,
                                                 Related_Title_1__r.ArticleNumber, Related_Title_2__r.ArticleNumber,
                                                 Related_Title_3__r.ArticleNumber, Related_Title_4__r.ArticleNumber,
                                                 Related_Title_5__r.ArticleNumber, B2C_KM_Custom_LastModifiedDate__c/*,
                                                 B2C_KM_Issue_Group__c, B2C_KM_Issue_Section__c,
                                                 B2C_KM_Issue_Group_Key__c, B2C_KM_Issue_Section_Key__c*/
                                                 FROM Knowledge_Article__kav
                                                 WHERE Id =:kavId LIMIT 1
                                                ];
            if(kavs.isEmpty()) { 
                return;
            }
            Knowledge_Article__kav kav = kavs[0];
            Locale__c loc = locales[0];
            
            // Call the Simple XML Generation call insilde Queueable (Class- B2C_KM_XMLGenerationSimple)
            B2C_KM_XMLGenerationSimple xmlSimple = new B2C_KM_XMLGenerationSimple();
            xmlSimple.GenerateXML(kav, loc, MapofDGandArticle, mapofmasterasticle, articleCategoryMap, IssueTypeMap, dcMap,apiNameToCategory, idToCategory );
            
            // Remove localeAndkavIds for which we have initiated the XML Generation logic and call queueable again if more XML creation is pending.
            localeAndkavIds.remove(0);
            if(localeAndkavIds !=null && localeAndkavIds.Size() > 0) {
                System.enqueueJob(new B2C_KM_XMLGenerationQueueable(localeAndkavIds, MapofDGandArticle, mapofmasterasticle, articleCategoryMap, IssueTypeMap, dcMap, apiNameToCategory, idToCategory));
            }
        }
    }
}