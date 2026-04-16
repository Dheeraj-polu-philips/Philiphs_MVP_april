/**
@Classname 		:	B2C_KM_CopyValues_Translation
@Description 	:	This class is written to the mapping between Master and Translated Article for Manual Translation.
@Author			:	Chiranjeeb
@Created on		:	2/15/2016
@Modified 		:	06/12/2019 -  Rahul Gupta - US191703 - Embed YouTube videos in articles
@Last Modified 	:	May 4, 2021 -  Piyush Sharma - US1216238 - KM:: "Copy Data from Master" button Compatible with Knowledge Console UI.
**/
public class B2C_KM_CopyValues_Translation 
{
    public  String KnowledgeId {get;set;}
    Public String KAID{get;set;}
    Public String getUItheme {get;set;}
    Public String Language{get;set;}
    Public Boolean deletetranslation{get;set;}
    Public Boolean isfailure{get;set;}
    Public void B2C_KM_CopyValues_Translation()
    {
        try
        {
            getUItheme = UserInfo.getUiThemeDisplayed();
            KnowledgeId = apexpages.currentpage().getparameters().get('id');
            List<Knowledge_Article__kav> TranslationArticle = new List<Knowledge_Article__kav>();
            TranslationArticle = [select KnowledgeArticleId,Article_category__c,Assigned_Products_Count__c,MasterVersionId,Id,Language,Issue_Type__c from Knowledge_Article__kav where Id=: KnowledgeId ];
            KAID = TranslationArticle[0].KnowledgeArticleId;
            Language =  TranslationArticle[0].Language;
            
            List<Knowledge_Article__kav> MasterArticle = new List<Knowledge_Article__kav>();
            MasterArticle  = [Select  Product_Descriptor_Code__c,Grant_Group__c,Alt_Tag_Image1__c,Alt_Tag_Image2__c,Alt_Tag_Image3__c,Alt_Tag_Image4__c,Alt_Tag_Image5__c,Alt_Tag_Image6__c,Alt_Tag_Image7__c,Alt_Tag_Image8__c,Alt_Tag_Image9__c,Alt_Tag_Image10__c,Alt_Tag_Image11__c,Alt_Tag_Image12__c,Alt_Tag_Image13__c,Alt_Tag_Image14__c,Alt_Tag_Image15__c,Alt_Tag_Image16__c,Alt_Tag_Image17__c,Alt_Tag_Image18__c,Alt_Tag_Image19__c,Alt_Tag_Image20__c
                              ,Issue_Type__c,All_CTN_Information__c,Assigned_Products_Count__c,Article_Ranking__c,Product_Descriptor1__c,Product_Descriptor2__c,Product_Descriptor3__c,Product_Descriptor4__c,Product_Descriptor5__c,Controlled_Content_Ref_No__c,Internal_Comments__c,Article_category__c,Language,ArticleNumber,KnowledgeArticleId ,IsMasterLanguage,MasterVersionId ,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid,title1__c,body1__c,Scene7_Image1__c,Attachment1__c,Image1__c,Video1__c,title2__c,body2__c,Scene7_Image2__c,Attachment2__c,Image2__c,Video2__c,title3__c,body3__c,Scene7_Image3__c,Attachment3__c,Image3__c,Video3__c,title4__c,body4__c,Scene7_Image4__c,Attachment4__c,Image4__c,Video4__c,title5__c,body5__c,Scene7_Image5__c,Attachment5__c,Image5__c,Video5__c,
                              title6__c,body6__c,PublishStatus,Scene7_Image6__c,Attachment6__c,Image6__c,Video6__c,title7__c,body7__c,Scene7_Image7__c,Attachment7__c,Image7__c,Video7__c,title8__c,body8__c,Scene7_Image8__c,Attachment8__c,Image8__c,Video8__c,title9__c,body9__c,Scene7_Image9__c,Attachment9__c,Image9__c,Video9__c,title10__c,body10__c,Scene7_Image10__c,Attachment10__c,Image10__c,Video10__c,
                              title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Image15__c,Video15__c,Business_Group_Code__c,Business_Unit_Code__c,Main_Article_Group_Code__c,
                              title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,Attachment19__c,Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Image20__c,Video20__c,Main_Atachment__c, Body0__c, Main_Image__c, Main_Image_Scene__c, Main_Video__c, Owner__c, Owner_Name__c, YouTube_Video_Main__c, YouTube_Video1__c, YouTube_Video2__c, YouTube_Video3__c, YouTube_Video4__c, YouTube_Video5__c from Knowledge_Article__KAV where Id=: TranslationArticle[0].MasterVersionId];                        
            List<groupmember> lstgroup = [select group.name,group.DeveloperName from groupmember where UserOrGroupid=:UserInfo.getUserId() and Group.DeveloperName='BG_Philips_PHS_Medical_Article'];
            
            deletetranslation = False;
            //if(MasterArticle[0].PublishStatus =='Draft' || (lstgroup.size()==0 && (MasterArticle[0].Article_category__c=='Frequently Asked Question' || MasterArticle[0].Article_category__c=='Troubleshoot' || MasterArticle[0].Article_category__c=='Instructions')))
            if(MasterArticle[0].PublishStatus =='Draft')
            {
                deletetranslation = True;
                KbManagement.PublishingService.deleteDraftTranslation (TranslationArticle[0].Id);
                
            }
            else
            { 
                TranslationArticle[0].Main_Image__c= MasterArticle [0].Main_Image__c;
                TranslationArticle[0].Image1__c= MasterArticle [0].Image1__c;
                TranslationArticle[0].Image2__c= MasterArticle [0].Image2__c;
                TranslationArticle[0].Image3__c= MasterArticle [0].Image3__c;
                TranslationArticle[0].Image4__c= MasterArticle [0].Image4__c;
                TranslationArticle[0].Image5__c= MasterArticle [0].Image5__c;
                TranslationArticle[0].Image6__c= MasterArticle [0].Image6__c;
                TranslationArticle[0].Image7__c= MasterArticle [0].Image7__c;
                TranslationArticle[0].Image8__c= MasterArticle [0].Image8__c;
                TranslationArticle[0].Image9__c= MasterArticle [0].Image9__c;
                TranslationArticle[0].Image10__c= MasterArticle [0].Image10__c;
                TranslationArticle[0].Image11__c= MasterArticle [0].Image11__c;
                TranslationArticle[0].Image12__c= MasterArticle [0].Image12__c;
                TranslationArticle[0].Image13__c= MasterArticle [0].Image13__c;
                TranslationArticle[0].Image14__c= MasterArticle [0].Image14__c;
                TranslationArticle[0].Image15__c= MasterArticle [0].Image15__c;
                TranslationArticle[0].Image16__c= MasterArticle [0].Image16__c;
                TranslationArticle[0].Image17__c= MasterArticle [0].Image17__c;
                TranslationArticle[0].Image18__c= MasterArticle [0].Image18__c;
                TranslationArticle[0].Image19__c= MasterArticle [0].Image19__c;
                TranslationArticle[0].Image20__c= MasterArticle [0].Image20__c;
                //Added as Part of US232506 27/02/2017
                TranslationArticle[0].Main_Atachment__c= MasterArticle [0].Main_Atachment__c;
                TranslationArticle[0].Attachment1__c= MasterArticle [0].Attachment1__c;
                TranslationArticle[0].Attachment2__c= MasterArticle [0].Attachment2__c;
                TranslationArticle[0].Attachment3__c= MasterArticle [0].Attachment3__c;
                TranslationArticle[0].Attachment4__c= MasterArticle [0].Attachment4__c;
                TranslationArticle[0].Attachment5__c= MasterArticle [0].Attachment5__c;
                TranslationArticle[0].Attachment6__c= MasterArticle [0].Attachment6__c;
                TranslationArticle[0].Attachment7__c= MasterArticle [0].Attachment7__c;
                TranslationArticle[0].Attachment8__c= MasterArticle [0].Attachment8__c;
                TranslationArticle[0].Attachment9__c= MasterArticle [0].Attachment9__c;
                TranslationArticle[0].Attachment10__c= MasterArticle [0].Attachment10__c;
                TranslationArticle[0].Attachment11__c= MasterArticle [0].Attachment11__c;
                TranslationArticle[0].Attachment12__c= MasterArticle [0].Attachment12__c;
                TranslationArticle[0].Attachment13__c= MasterArticle [0].Attachment13__c;
                TranslationArticle[0].Attachment14__c= MasterArticle [0].Attachment14__c;
                TranslationArticle[0].Attachment15__c= MasterArticle [0].Attachment15__c;
                TranslationArticle[0].Attachment16__c= MasterArticle [0].Attachment16__c;
                TranslationArticle[0].Attachment17__c= MasterArticle [0].Attachment17__c;
                TranslationArticle[0].Attachment18__c= MasterArticle [0].Attachment18__c;
                TranslationArticle[0].Attachment19__c= MasterArticle [0].Attachment19__c;
                TranslationArticle[0].Attachment20__c= MasterArticle [0].Attachment20__c;
                TranslationArticle[0].Main_Video__c= MasterArticle [0].Main_Video__c;
                TranslationArticle[0].Video1__c= MasterArticle [0].Video1__c;
                TranslationArticle[0].Video2__c= MasterArticle [0].Video2__c;
                TranslationArticle[0].Video3__c= MasterArticle [0].Video3__c;
                TranslationArticle[0].Video4__c= MasterArticle [0].Video4__c;
                TranslationArticle[0].Video5__c= MasterArticle [0].Video5__c;
                TranslationArticle[0].Video6__c= MasterArticle [0].Video6__c;
                TranslationArticle[0].Video7__c= MasterArticle [0].Video7__c;
                TranslationArticle[0].Video8__c= MasterArticle [0].Video8__c;
                TranslationArticle[0].Video9__c= MasterArticle [0].Video9__c;
                TranslationArticle[0].Video10__c= MasterArticle [0].Video10__c;
                TranslationArticle[0].Video11__c= MasterArticle [0].Video11__c;
                TranslationArticle[0].Video12__c= MasterArticle [0].Video12__c;
                TranslationArticle[0].Video13__c= MasterArticle [0].Video13__c;
                TranslationArticle[0].Video14__c= MasterArticle [0].Video14__c;
                TranslationArticle[0].Video15__c= MasterArticle [0].Video15__c;
                TranslationArticle[0].Video16__c= MasterArticle [0].Video16__c;
                TranslationArticle[0].Video17__c= MasterArticle [0].Video17__c;
                TranslationArticle[0].Video18__c= MasterArticle [0].Video18__c;
                TranslationArticle[0].Video19__c= MasterArticle [0].Video19__c;
                TranslationArticle[0].Video20__c= MasterArticle [0].Video20__c;
                //till here
                //Added as Part of US167054 29/03/2016
                TranslationArticle[0].Grant_Group__c=MasterArticle [0].Grant_Group__c;
                //till here
                //TranslationArticle[0].Controlled_Content__c= MasterArticle [0].Controlled_Content__c;
                TranslationArticle[0].Controlled_Content_Ref_No__c=MasterArticle [0].Controlled_Content_Ref_No__c;
                
                TranslationArticle[0].Business_Group_Code__c =  MasterArticle [0].Business_Group_Code__c ;
                TranslationArticle[0].Business_Unit_Code__c=MasterArticle [0].Business_Unit_Code__c;
                TranslationArticle[0].Main_Article_Group_Code__c=MasterArticle [0].Main_Article_Group_Code__c;
                
                TranslationArticle[0].Owner__c=MasterArticle [0].Owner__c;
                
                TranslationArticle[0].Product_Descriptor_Code__c=MasterArticle [0].Product_Descriptor_Code__c;
                TranslationArticle[0].Product_Descriptor1__c=MasterArticle [0].Product_Descriptor1__c;
                TranslationArticle[0].Product_Descriptor2__c=MasterArticle [0].Product_Descriptor2__c;
                TranslationArticle[0].Product_Descriptor3__c=MasterArticle [0].Product_Descriptor3__c;
                TranslationArticle[0].Product_Descriptor4__c=MasterArticle [0].Product_Descriptor4__c;
                TranslationArticle[0].Product_Descriptor5__c=MasterArticle [0].Product_Descriptor5__c;
                TranslationArticle[0].All_CTN_Information__c=MasterArticle [0].All_CTN_Information__c;
                TranslationArticle[0].Assigned_Products_Count__c = MasterArticle [0].Assigned_Products_Count__c;
                TranslationArticle[0].Article_Ranking__c=MasterArticle [0].Article_Ranking__c;
                //Adding new youtube Videos field - start
                TranslationArticle[0].YouTube_Video_Main__c = MasterArticle [0].YouTube_Video_Main__c;
                TranslationArticle[0].YouTube_Video1__c = MasterArticle [0].YouTube_Video1__c;
                TranslationArticle[0].YouTube_Video2__c = MasterArticle [0].YouTube_Video2__c;
                TranslationArticle[0].YouTube_Video3__c = MasterArticle [0].YouTube_Video3__c;
                TranslationArticle[0].YouTube_Video4__c = MasterArticle [0].YouTube_Video4__c;
                TranslationArticle[0].YouTube_Video5__c = MasterArticle [0].YouTube_Video5__c;
                //Adding new youtube Videos field - end
                List<B2C_Article_Category_Ranking__c> ArticleCategoryValue = new List<B2C_Article_Category_Ranking__c>();
                ArticleCategoryValue = [Select Translated_Value__c from B2C_Article_Category_Ranking__c where Language__c=: TranslationArticle[0].Language and Article_Category_Name__c=: MasterArticle [0].Article_Category__c];
                if(ArticleCategoryValue.size()==1)
                {
                    TranslationArticle[0].Article_Category__c = ArticleCategoryValue[0].Translated_Value__c;
                    
                }
                
                List<B2C_Issue_Type_Ranking__c> IssueTypeList = new List<B2C_Issue_Type_Ranking__c>();
                Map<String,B2C_Issue_Type_Ranking__c> MapofIssueType = new Map<String,B2C_Issue_Type_Ranking__c>();
                List<String> TranslatedIssues = new List<String>();
                List<String> LstIssues = new List<String>();
                
                
                
                
                List<String> IssueTypeSPlit = new List<String>();
                String IssueType = MasterArticle[0].Issue_Type__c;
                if(IssueType != Null)
                {
                    IssueTypeSPlit = IssueType.split(';');
                    
                }
                System.debug('**IssueTypeSPlit**'+IssueTypeSPlit);
                IssueTypeList = [Select Issue_Type_Name__c,Language__c,Translated_Value__c from B2C_Issue_Type_Ranking__c where Issue_Type_Name__c in: IssueTypeSPlit];
                for(B2C_Issue_Type_Ranking__c issues : IssueTypeList )
                {
                    String key;
                    key=issues.Issue_Type_Name__c+issues.Language__c;
                    MapofIssueType.put(key,issues);
                    
                }
                
                B2C_Issue_Type_Ranking__c Issuetypes;
                String IssueTypeValues;
                for(String s : IssueTypeSPlit )
                {
                    String newKey;
                    newKey = s+TranslationArticle[0].Language;
                    Issuetypes = new B2C_Issue_Type_Ranking__c();
                    Issuetypes  = MapofIssueType.get(newKey);
                    
                    
                    if(Issuetypes!= Null)
                    {
                        if(s ==Issuetypes.Issue_Type_Name__c && TranslationArticle[0].Language==Issuetypes.Language__c )
                        {
                            IssueTypeValues = ((IssueTypeValues ==null)?'':IssueTypeValues )+';'+Issuetypes.Translated_Value__c;
                            
                        }
                        
                    }
                }
                TranslationArticle[0].Issue_Type__c= IssueTypeValues;
                update TranslationArticle;
            }
        }
        Catch(Exception e)
        {  
            isfailure = True;
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Something went wrong while processing. Please try again or contact IT support.'));
            system.debug('e is'+e);
        }                       
    } 
    
    // US1216238 - New Method Created for Aura Component.
    @AuraEnabled
    public static String getValidCheck(String recordId){
        Knowledge_Article__kav kn = [SELECT Id, IsMasterLanguage,PublishStatus FROM Knowledge_Article__kav WHERE Id = :recordId LIMIT 1];
        if(!kn.IsMasterLanguage && kn.PublishStatus =='Draft') {
            String message = B2C_KM_CopyValues_Translation(recordId);
            return message;
        }
        return 'Invalid';
    }
    
    // US1216238 - New Method Created for Aura Component.
    // Same above method B2C_KM_CopyValues_Translation created for Aura returns String Value
    public static String B2C_KM_CopyValues_Translation(String KnowledgeId) {
        try
        {
            // getUItheme = UserInfo.getUiThemeDisplayed();
            // KnowledgeId = apexpages.currentpage().getparameters().get('id');
            List<Knowledge_Article__kav> TranslationArticle = new List<Knowledge_Article__kav>();
            TranslationArticle = [select KnowledgeArticleId,Article_category__c,Assigned_Products_Count__c,MasterVersionId,Id,Language,Issue_Type__c from Knowledge_Article__kav where Id=: KnowledgeId ];
            
            String KAID = '';
            KAID = TranslationArticle[0].KnowledgeArticleId;
            String Language = '';
            Language =  TranslationArticle[0].Language;
            
            List<Knowledge_Article__kav> MasterArticle = new List<Knowledge_Article__kav>();
            MasterArticle  = [Select  Product_Descriptor_Code__c,Grant_Group__c,Alt_Tag_Image1__c,Alt_Tag_Image2__c,Alt_Tag_Image3__c,Alt_Tag_Image4__c,Alt_Tag_Image5__c,Alt_Tag_Image6__c,Alt_Tag_Image7__c,Alt_Tag_Image8__c,Alt_Tag_Image9__c,Alt_Tag_Image10__c,Alt_Tag_Image11__c,Alt_Tag_Image12__c,Alt_Tag_Image13__c,Alt_Tag_Image14__c,Alt_Tag_Image15__c,Alt_Tag_Image16__c,Alt_Tag_Image17__c,Alt_Tag_Image18__c,Alt_Tag_Image19__c,Alt_Tag_Image20__c
                              ,Issue_Type__c,All_CTN_Information__c,Assigned_Products_Count__c,Article_Ranking__c,Product_Descriptor1__c,Product_Descriptor2__c,Product_Descriptor3__c,Product_Descriptor4__c,Product_Descriptor5__c,Controlled_Content_Ref_No__c,Internal_Comments__c,Article_category__c,Language,ArticleNumber,KnowledgeArticleId ,IsMasterLanguage,MasterVersionId ,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid,title1__c,body1__c,Scene7_Image1__c,Attachment1__c,Image1__c,Video1__c,title2__c,body2__c,Scene7_Image2__c,Attachment2__c,Image2__c,Video2__c,title3__c,body3__c,Scene7_Image3__c,Attachment3__c,Image3__c,Video3__c,title4__c,body4__c,Scene7_Image4__c,Attachment4__c,Image4__c,Video4__c,title5__c,body5__c,Scene7_Image5__c,Attachment5__c,Image5__c,Video5__c,
                              title6__c,body6__c,PublishStatus,Scene7_Image6__c,Attachment6__c,Image6__c,Video6__c,title7__c,body7__c,Scene7_Image7__c,Attachment7__c,Image7__c,Video7__c,title8__c,body8__c,Scene7_Image8__c,Attachment8__c,Image8__c,Video8__c,title9__c,body9__c,Scene7_Image9__c,Attachment9__c,Image9__c,Video9__c,title10__c,body10__c,Scene7_Image10__c,Attachment10__c,Image10__c,Video10__c,
                              title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Image15__c,Video15__c,Business_Group_Code__c,Business_Unit_Code__c,Main_Article_Group_Code__c,
                              title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,Attachment19__c,Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Image20__c,Video20__c,Main_Atachment__c, Body0__c, Main_Image__c, Main_Image_Scene__c, Main_Video__c, Owner__c, Owner_Name__c, YouTube_Video_Main__c, YouTube_Video1__c, YouTube_Video2__c, YouTube_Video3__c, YouTube_Video4__c, YouTube_Video5__c from Knowledge_Article__KAV where Id=: TranslationArticle[0].MasterVersionId];                        
            List<groupmember> lstgroup = [select group.name,group.DeveloperName from groupmember where UserOrGroupid=:UserInfo.getUserId() and Group.DeveloperName='BG_Philips_PHS_Medical_Article'];
            
            Boolean deletetranslation = False;
            if(MasterArticle[0].PublishStatus =='Draft') {
                deletetranslation = True;
                KbManagement.PublishingService.deleteDraftTranslation (TranslationArticle[0].Id);
                return 'DeleteTranslation';
            } else { 
                TranslationArticle[0].Main_Image__c= MasterArticle [0].Main_Image__c;
                TranslationArticle[0].Image1__c= MasterArticle [0].Image1__c;
                TranslationArticle[0].Image2__c= MasterArticle [0].Image2__c;
                TranslationArticle[0].Image3__c= MasterArticle [0].Image3__c;
                TranslationArticle[0].Image4__c= MasterArticle [0].Image4__c;
                TranslationArticle[0].Image5__c= MasterArticle [0].Image5__c;
                TranslationArticle[0].Image6__c= MasterArticle [0].Image6__c;
                TranslationArticle[0].Image7__c= MasterArticle [0].Image7__c;
                TranslationArticle[0].Image8__c= MasterArticle [0].Image8__c;
                TranslationArticle[0].Image9__c= MasterArticle [0].Image9__c;
                TranslationArticle[0].Image10__c= MasterArticle [0].Image10__c;
                TranslationArticle[0].Image11__c= MasterArticle [0].Image11__c;
                TranslationArticle[0].Image12__c= MasterArticle [0].Image12__c;
                TranslationArticle[0].Image13__c= MasterArticle [0].Image13__c;
                TranslationArticle[0].Image14__c= MasterArticle [0].Image14__c;
                TranslationArticle[0].Image15__c= MasterArticle [0].Image15__c;
                TranslationArticle[0].Image16__c= MasterArticle [0].Image16__c;
                TranslationArticle[0].Image17__c= MasterArticle [0].Image17__c;
                TranslationArticle[0].Image18__c= MasterArticle [0].Image18__c;
                TranslationArticle[0].Image19__c= MasterArticle [0].Image19__c;
                TranslationArticle[0].Image20__c= MasterArticle [0].Image20__c;
                //Added as Part of US232506 27/02/2017
                TranslationArticle[0].Main_Atachment__c= MasterArticle [0].Main_Atachment__c;
                TranslationArticle[0].Attachment1__c= MasterArticle [0].Attachment1__c;
                TranslationArticle[0].Attachment2__c= MasterArticle [0].Attachment2__c;
                TranslationArticle[0].Attachment3__c= MasterArticle [0].Attachment3__c;
                TranslationArticle[0].Attachment4__c= MasterArticle [0].Attachment4__c;
                TranslationArticle[0].Attachment5__c= MasterArticle [0].Attachment5__c;
                TranslationArticle[0].Attachment6__c= MasterArticle [0].Attachment6__c;
                TranslationArticle[0].Attachment7__c= MasterArticle [0].Attachment7__c;
                TranslationArticle[0].Attachment8__c= MasterArticle [0].Attachment8__c;
                TranslationArticle[0].Attachment9__c= MasterArticle [0].Attachment9__c;
                TranslationArticle[0].Attachment10__c= MasterArticle [0].Attachment10__c;
                TranslationArticle[0].Attachment11__c= MasterArticle [0].Attachment11__c;
                TranslationArticle[0].Attachment12__c= MasterArticle [0].Attachment12__c;
                TranslationArticle[0].Attachment13__c= MasterArticle [0].Attachment13__c;
                TranslationArticle[0].Attachment14__c= MasterArticle [0].Attachment14__c;
                TranslationArticle[0].Attachment15__c= MasterArticle [0].Attachment15__c;
                TranslationArticle[0].Attachment16__c= MasterArticle [0].Attachment16__c;
                TranslationArticle[0].Attachment17__c= MasterArticle [0].Attachment17__c;
                TranslationArticle[0].Attachment18__c= MasterArticle [0].Attachment18__c;
                TranslationArticle[0].Attachment19__c= MasterArticle [0].Attachment19__c;
                TranslationArticle[0].Attachment20__c= MasterArticle [0].Attachment20__c;
                TranslationArticle[0].Main_Video__c= MasterArticle [0].Main_Video__c;
                TranslationArticle[0].Video1__c= MasterArticle [0].Video1__c;
                TranslationArticle[0].Video2__c= MasterArticle [0].Video2__c;
                TranslationArticle[0].Video3__c= MasterArticle [0].Video3__c;
                TranslationArticle[0].Video4__c= MasterArticle [0].Video4__c;
                TranslationArticle[0].Video5__c= MasterArticle [0].Video5__c;
                TranslationArticle[0].Video6__c= MasterArticle [0].Video6__c;
                TranslationArticle[0].Video7__c= MasterArticle [0].Video7__c;
                TranslationArticle[0].Video8__c= MasterArticle [0].Video8__c;
                TranslationArticle[0].Video9__c= MasterArticle [0].Video9__c;
                TranslationArticle[0].Video10__c= MasterArticle [0].Video10__c;
                TranslationArticle[0].Video11__c= MasterArticle [0].Video11__c;
                TranslationArticle[0].Video12__c= MasterArticle [0].Video12__c;
                TranslationArticle[0].Video13__c= MasterArticle [0].Video13__c;
                TranslationArticle[0].Video14__c= MasterArticle [0].Video14__c;
                TranslationArticle[0].Video15__c= MasterArticle [0].Video15__c;
                TranslationArticle[0].Video16__c= MasterArticle [0].Video16__c;
                TranslationArticle[0].Video17__c= MasterArticle [0].Video17__c;
                TranslationArticle[0].Video18__c= MasterArticle [0].Video18__c;
                TranslationArticle[0].Video19__c= MasterArticle [0].Video19__c;
                TranslationArticle[0].Video20__c= MasterArticle [0].Video20__c;
                //till here
                //Added as Part of US167054 29/03/2016
                TranslationArticle[0].Grant_Group__c=MasterArticle [0].Grant_Group__c;
                //till here
                //TranslationArticle[0].Controlled_Content__c= MasterArticle [0].Controlled_Content__c;
                TranslationArticle[0].Controlled_Content_Ref_No__c=MasterArticle [0].Controlled_Content_Ref_No__c;
                
                TranslationArticle[0].Business_Group_Code__c =  MasterArticle [0].Business_Group_Code__c ;
                TranslationArticle[0].Business_Unit_Code__c=MasterArticle [0].Business_Unit_Code__c;
                TranslationArticle[0].Main_Article_Group_Code__c=MasterArticle [0].Main_Article_Group_Code__c;
                
                TranslationArticle[0].Owner__c=MasterArticle [0].Owner__c;
                
                TranslationArticle[0].Product_Descriptor_Code__c=MasterArticle [0].Product_Descriptor_Code__c;
                TranslationArticle[0].Product_Descriptor1__c=MasterArticle [0].Product_Descriptor1__c;
                TranslationArticle[0].Product_Descriptor2__c=MasterArticle [0].Product_Descriptor2__c;
                TranslationArticle[0].Product_Descriptor3__c=MasterArticle [0].Product_Descriptor3__c;
                TranslationArticle[0].Product_Descriptor4__c=MasterArticle [0].Product_Descriptor4__c;
                TranslationArticle[0].Product_Descriptor5__c=MasterArticle [0].Product_Descriptor5__c;
                TranslationArticle[0].All_CTN_Information__c=MasterArticle [0].All_CTN_Information__c;
                TranslationArticle[0].Assigned_Products_Count__c = MasterArticle [0].Assigned_Products_Count__c;
                TranslationArticle[0].Article_Ranking__c=MasterArticle [0].Article_Ranking__c;
                //Adding new youtube Videos field - start
                TranslationArticle[0].YouTube_Video_Main__c = MasterArticle [0].YouTube_Video_Main__c;
                TranslationArticle[0].YouTube_Video1__c = MasterArticle [0].YouTube_Video1__c;
                TranslationArticle[0].YouTube_Video2__c = MasterArticle [0].YouTube_Video2__c;
                TranslationArticle[0].YouTube_Video3__c = MasterArticle [0].YouTube_Video3__c;
                TranslationArticle[0].YouTube_Video4__c = MasterArticle [0].YouTube_Video4__c;
                TranslationArticle[0].YouTube_Video5__c = MasterArticle [0].YouTube_Video5__c;
                //Adding new youtube Videos field - end
                List<B2C_Article_Category_Ranking__c> ArticleCategoryValue = new List<B2C_Article_Category_Ranking__c>();
                ArticleCategoryValue = [Select Translated_Value__c from B2C_Article_Category_Ranking__c where Language__c=: TranslationArticle[0].Language and Article_Category_Name__c=: MasterArticle [0].Article_Category__c];
                if(ArticleCategoryValue.size()==1) {
                    TranslationArticle[0].Article_Category__c = ArticleCategoryValue[0].Translated_Value__c;
                }
                
                List<B2C_Issue_Type_Ranking__c> IssueTypeList = new List<B2C_Issue_Type_Ranking__c>();
                Map<String,B2C_Issue_Type_Ranking__c> MapofIssueType = new Map<String,B2C_Issue_Type_Ranking__c>();
                List<String> TranslatedIssues = new List<String>();
                List<String> LstIssues = new List<String>();
                
                List<String> IssueTypeSPlit = new List<String>();
                String IssueType = MasterArticle[0].Issue_Type__c;
                if(IssueType != Null) {
                    IssueTypeSPlit = IssueType.split(';');
                }
                
                IssueTypeList = [Select Issue_Type_Name__c,Language__c,Translated_Value__c from B2C_Issue_Type_Ranking__c where Issue_Type_Name__c in: IssueTypeSPlit];
                for(B2C_Issue_Type_Ranking__c issues : IssueTypeList) {
                    String key;
                    key=issues.Issue_Type_Name__c+issues.Language__c;
                    MapofIssueType.put(key,issues);
                }
                
                B2C_Issue_Type_Ranking__c Issuetypes;
                String IssueTypeValues;
                for(String s : IssueTypeSPlit) {
                    String newKey;
                    newKey = s+TranslationArticle[0].Language;
                    Issuetypes = new B2C_Issue_Type_Ranking__c();
                    Issuetypes  = MapofIssueType.get(newKey);
                    
                    if(Issuetypes!= Null) {
                        if(s ==Issuetypes.Issue_Type_Name__c && TranslationArticle[0].Language==Issuetypes.Language__c) {
                            IssueTypeValues = ((IssueTypeValues ==null)?'':IssueTypeValues )+';'+Issuetypes.Translated_Value__c;
                        }
                    }
                }
                TranslationArticle[0].Issue_Type__c= IssueTypeValues;
                update TranslationArticle;
                return 'Copied';
            }
        }
        Catch(Exception e) {  
            String error = String.valueof(e);
            throw new AuraHandledException(error);
        }                       
    }
    
}