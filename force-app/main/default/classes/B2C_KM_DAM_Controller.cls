/*
@Classname :       B2C_KM_DAM_Controller 
@Description :     This class is written to rename files and generate the S7 URL and embed on the article.
@Author:           Chiranjeeb Dhar
@Last Modified:    31/03/2016
@Modified:		   17/11/2021 - Piyush Sharma - US1624113 - KM :: Media Wizard :: Alt Tag UX improvement - Added Alt Tag Image fields on UI to update with Media upload.
*/
public class B2C_KM_DAM_Controller 
{
    Public String KnowledgeId;
    Public String SectionId;
    Public String imagepresent,vidpresent,atchmntpresent;
    Public String Iframe1Height{get;set;}
    Public String Iframe2Height{get;set;}
    Public String Iframe3Height{get;set;}
    Public String ImageName{get;set;}
    Public String VideoName{get;set;}
    Public String AttchName{get;set;}
    Public List<Knowledge_Article__kav> LstArticle{get;set;}
    public List<ContentDocumentLink> LstContentDocumentLink = new List<ContentDocumentLink>();
    Public static boolean shareDAMFiles = false;
    // US1624113
    Public String altTagImg {get; set;}
    Public String altTagAttachment {get; set;}
    
    public void GenerateKAID()
    {
        try
        {
            KnowledgeId = apexpages.currentpage().getparameters().get('id');
            SectionId = apexpages.currentpage().getparameters().get('SectionId');
            imagepresent = apexpages.currentpage().getparameters().get('Img');
            vidpresent= apexpages.currentpage().getparameters().get('Vid');
            atchmntpresent= apexpages.currentpage().getparameters().get('Attach');
            LstArticle = new List<Knowledge_Article__kav>();
            LstArticle = [SELECT IsMasterLanguage, Video1__c, Video2__c, Video3__c, Video4__c, Video5__c, Video6__c,
                          Video7__c, Video8__c, Video9__c, Video10__c, Video11__c, Video12__c, Video13__c,
                          Video14__c, Video15__c, Video16__c, Video17__c, Video18__c, Video19__c, Video20__c,
                          Main_Image1__c, Main_Image2__c, Main_Image3__c, Main_Image4__c, Main_Image5__c,
                          Image1__c, Image2__c, Image3__c, Image4__c, Image5__c, Image6__c, Image7__c, Image8__c,
                          Image9__c, Image10__c, Image11__c, Image12__c, Image13__c, Image14__c, Image15__c,
                          Image16__c, Image17__c, Image18__c, Image19__c, Image20__c, Image1_4__c, Image1_5__c,
                          Attachment1__c, Attachment2__c, Attachment3__c, Attachment4__c, Attachment5__c, Attachment6__c,
                          Attachment7__c, Attachment8__c, Attachment9__c, Attachment10__c, Attachment11__c,
                          Attachment12__c, Attachment13__c, Attachment14__c, Attachment15__c, Attachment16__c,
                          Attachment17__c, Attachment18__c, Attachment19__c, Attachment20__c,
                          Image2_1__c, Image2_2__c, Image2_3__c, Image2_4__c, Image2_5__c, Image3_1__c,
                          Image3_2__c, Image3_3__c, Image3_4__c, Image3_5__c, 
                          Title, KnowledgeArticleId, MasterVersionId, Id, Language, Issue_Type__c, ArticleNumber,
                          Main_Image__c, Main_Video__c, Main_Atachment__c, Alt_Tag_Image__c, Alt_Tag_Attachment__c,
                          Main_Alt_Tag_Image1__c, Main_Alt_Tag_Image2__c, Main_Alt_Tag_Image3__c,
                          Main_Alt_Tag_Image4__c, Main_Alt_Tag_Image5__c, Image1_1__c, Image1_2__c,
                          Alt_Tag_Image1__c, Alt_Tag_Attachment1__c, Alt_Tag_Image1_1__c, Alt_Tag_Image1_2__c,
                          Alt_Tag_Image1_3__c, Alt_Tag_Image1_4__c, Alt_Tag_Image1_5__c, Alt_Tag_Image2__c,
                          Alt_Tag_Attachment2__c, Alt_Tag_Image2_1__c, Alt_Tag_Image2_2__c, Alt_Tag_Image2_3__c,
                          Alt_Tag_Image2_4__c, Alt_Tag_Image2_5__c, Alt_Tag_Image3__c, Alt_Tag_Attachment3__c,
                          Alt_Tag_Image3_1__c, Alt_Tag_Image3_2__c, Alt_Tag_Image3_3__c, Alt_Tag_Image3_4__c,
                          Alt_Tag_Image3_5__c, Alt_Tag_Image4__c, Alt_Tag_Attachment4__c, Alt_Tag_Image5__c,
                          Alt_Tag_Attachment5__c, Alt_Tag_Image6__c, Alt_Tag_Attachment6__c, Alt_Tag_Image7__c,
                          Alt_Tag_Attachment7__c, Alt_Tag_Image8__c, Alt_Tag_Attachment8__c, Alt_Tag_Image9__c,
                          Alt_Tag_Attachment9__c, Alt_Tag_Image10__c, Alt_Tag_Attachment10__c, Alt_Tag_Image11__c,
                          Alt_Tag_Attachment11__c, Alt_Tag_Image12__c, Alt_Tag_Attachment12__c, Alt_Tag_Image13__c,
                          Alt_Tag_Attachment13__c, Alt_Tag_Image14__c, Alt_Tag_Attachment14__c, Alt_Tag_Image15__c,
                          Alt_Tag_Attachment15__c, Alt_Tag_Image16__c, Alt_Tag_Attachment16__c, Alt_Tag_Image17__c,
                          Alt_Tag_Attachment17__c, Alt_Tag_Image18__c, Alt_Tag_Attachment18__c, Alt_Tag_Image19__c,
                          Alt_Tag_Attachment19__c, Alt_Tag_Image20__c, Alt_Tag_Attachment20__c
                          FROM Knowledge_Article__kav WHERE Id=: KnowledgeId];
            Iframe1Height='130px';
            Iframe2Height='130px';
            Iframe3Height='130px';
            if(imagepresent == '1')
            {
                Iframe1Height = '0px';
            }
            if(vidpresent == '1')
            {
                Iframe2Height = '0px';
            }
            if(atchmntpresent == '1')
            {
                Iframe3Height = '0px';
            }
            if(SectionId == '0')
            {
                ImageName = LstArticle[0].Main_Image__c;
                VideoName = LstArticle[0].Main_Video__c;
                AttchName = LstArticle[0].Main_Atachment__c;
                altTagImg = LstArticle[0].Alt_Tag_Image__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment__c;
            }
            if(SectionId == '1')
            {
                ImageName = LstArticle[0].Image1__c;
                VideoName = LstArticle[0].Video1__c;
                AttchName = LstArticle[0].Attachment1__c;
                altTagImg = LstArticle[0].Alt_Tag_Image1__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment1__c;
            }
            if(SectionId == '2')
            {
                ImageName = LstArticle[0].Image2__c;
                VideoName = LstArticle[0].Video2__c;
                AttchName = LstArticle[0].Attachment2__c;
                altTagImg = LstArticle[0].Alt_Tag_Image2__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment2__c;
            }
            if(SectionId == '3')
            {
                ImageName = LstArticle[0].Image3__c;
                VideoName = LstArticle[0].Video3__c;
                AttchName = LstArticle[0].Attachment3__c;
                altTagImg = LstArticle[0].Alt_Tag_Image3__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment3__c;
            }
            if(SectionId == '4')
            {
                ImageName = LstArticle[0].Image4__c;
                VideoName = LstArticle[0].Video4__c;
                AttchName = LstArticle[0].Attachment4__c;
                altTagImg = LstArticle[0].Alt_Tag_Image4__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment4__c;
            }
            if(SectionId == '5')
            {
                ImageName = LstArticle[0].Image5__c;
                VideoName = LstArticle[0].Video5__c;
                AttchName = LstArticle[0].Attachment5__c;
                altTagImg = LstArticle[0].Alt_Tag_Image5__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment5__c;
            }
            if(SectionId == '6')
            {
                ImageName = LstArticle[0].Image6__c;
                VideoName = LstArticle[0].Video6__c;
                AttchName = LstArticle[0].Attachment6__c;
                altTagImg = LstArticle[0].Alt_Tag_Image6__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment6__c;
            }
            if(SectionId == '7')
            {
                ImageName = LstArticle[0].Image7__c;
                VideoName = LstArticle[0].Video7__c;
                AttchName = LstArticle[0].Attachment7__c;
                altTagImg = LstArticle[0].Alt_Tag_Image7__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment7__c;
            }
            if(SectionId == '8')
            {
                ImageName = LstArticle[0].Image8__c;
                VideoName = LstArticle[0].Video8__c;
                AttchName = LstArticle[0].Attachment8__c;
                altTagImg = LstArticle[0].Alt_Tag_Image8__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment8__c;
            }
            if(SectionId == '9')
            {
                ImageName = LstArticle[0].Image9__c;
                VideoName = LstArticle[0].Video9__c;
                AttchName = LstArticle[0].Attachment9__c;
                altTagImg = LstArticle[0].Alt_Tag_Image9__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment9__c;
            }
            if(SectionId == '10')
            {
                ImageName = LstArticle[0].Image10__c;
                VideoName = LstArticle[0].Video10__c;
                AttchName = LstArticle[0].Attachment10__c;
                altTagImg = LstArticle[0].Alt_Tag_Image10__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment10__c;
            }
            if(SectionId == '11')
            {
                ImageName = LstArticle[0].Image11__c;
                VideoName = LstArticle[0].Video11__c;
                AttchName = LstArticle[0].Attachment11__c;
                altTagImg = LstArticle[0].Alt_Tag_Image11__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment11__c;
            }   
            if(SectionId == '12')
            {
                ImageName = LstArticle[0].Image12__c;
                VideoName = LstArticle[0].Video12__c;
                AttchName = LstArticle[0].Attachment12__c;
                altTagImg = LstArticle[0].Alt_Tag_Image12__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment12__c;
            }
            if(SectionId == '13')
            {
                ImageName = LstArticle[0].Image13__c;
                VideoName = LstArticle[0].Video13__c;
                AttchName = LstArticle[0].Attachment13__c;
                altTagImg = LstArticle[0].Alt_Tag_Image13__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment13__c;
            }
            if(SectionId == '14')
            {
                ImageName = LstArticle[0].Image14__c;
                VideoName = LstArticle[0].Video14__c;
                AttchName = LstArticle[0].Attachment14__c;
                altTagImg = LstArticle[0].Alt_Tag_Image14__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment14__c;
            }
            if(SectionId == '15')
            {
                ImageName = LstArticle[0].Image15__c;
                VideoName = LstArticle[0].Video15__c;
                AttchName = LstArticle[0].Attachment15__c;
                altTagImg = LstArticle[0].Alt_Tag_Image15__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment15__c;
            }
            if(SectionId == '16')
            {
                ImageName=LstArticle[0].Image16__c;
                VideoName=LstArticle[0].Video16__c;
                AttchName=LstArticle[0].Attachment16__c;
                altTagImg = LstArticle[0].Alt_Tag_Image16__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment16__c;
            }
            if(SectionId == '17')
            {
                ImageName = LstArticle[0].Image17__c;
                VideoName = LstArticle[0].Video17__c;
                AttchName = LstArticle[0].Attachment17__c;
                altTagImg = LstArticle[0].Alt_Tag_Image17__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment17__c;
            }
            if(SectionId == '18')
            {
                ImageName = LstArticle[0].Image18__c;
                VideoName = LstArticle[0].Video18__c;
                AttchName = LstArticle[0].Attachment18__c;
                altTagImg = LstArticle[0].Alt_Tag_Image18__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment18__c;
            }
            if(SectionId == '19')
            {
                ImageName = LstArticle[0].Image19__c;
                VideoName = LstArticle[0].Video19__c;
                AttchName = LstArticle[0].Attachment19__c;
                altTagImg = LstArticle[0].Alt_Tag_Image19__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment19__c;
            }
            if(SectionId == '20')
            {
                ImageName = LstArticle[0].Image20__c;
                VideoName = LstArticle[0].Video20__c;
                AttchName = LstArticle[0].Attachment20__c;
                altTagImg = LstArticle[0].Alt_Tag_Image20__c;
                altTagAttachment = LstArticle[0].Alt_Tag_Attachment20__c;
            }
            system.debug('Image Name'+ImageName);
            List<ContentDocument> LstFiles  = [Select Id from ContentDocument where OwnerId=:Userinfo.getUserId() and (NOT Title Like 'XC_%')];
            if(LstFiles.size()>0 && !(LstFiles.IsEmpty()))
            {
                Delete LstFiles;
            }
        }
        Catch(Exception e)
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
        }
    }
    public void RenameFileandGeneratURL()
    {
        try
        {
            List<ContentDocument> LstContentDocument = new List<ContentDocument>();
            LstContentDocument =[Select Title,Id,FileExtension from ContentDocument where OwnerId=: Userinfo.GetUserId() and (NOT Title Like 'XC_%')];
            string profilename = label.B2C_Integration_Agent_Profile_Name;
            User user = [SELECT Id FROM User WHERE user.profile.name =: profilename];
            system.debug('FILES-->'+LstContentDocument);
            DateTime dt=  DateTime.now();
            Integer year= Date.today().Year();
            Integer month= Date.today().Month();
            Integer DayofMonth= Date.today().Day();
            Integer hours = dt.hour();
            Integer minutes= dt.minute();
            Integer seconds= dt.Second();
            String ImageUrl;
            String VideoUrl;
            String DocUrl;
            String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm();
            if(Test.isRunningTest()){
                ImageUrl = 'testImage';
                VideoUrl = 'testVideo';
                DocURl = 'testDoc';
            }
            for(ContentDocument c: LstContentDocument )
            {   
                Http h = new Http();
                HttpRequest req = new HttpRequest();
                req.setHeader('Authorization', 'OAuth ' + B2C_KM_DAM_Controller.loginIntegrationUser(Label.B2C_KM_IntegrationUsername, Label.B2C_KM_IntegrationPassword));
                
                if(!(c.Title.StartsWith('XC_')))
                {  
                    system.debug('EXTENSION-->'+c.FileExtension);
                    String sfdcurl = Label.B2C_SFDC_Server_URL;
                    if(c.FileExtension=='jpg' || c.FileExtension=='jpeg' || c.FileExtension=='png' || c.FileExtension=='gif')
                    {
                        req.setEndpoint(sfdcurl+'services/data/v36.0/connect/files/'+c.Id+'?_HttpMethod=PATCH&title=XC_'+LstArticle[0].ArticleNumber+'_'+SectionId+'_FAI_Global_'+year+month+DayofMonth+'_'+c.Id);
                        ImageUrl =  Label.B2C_S7_Image_EndPoint+LstArticle[0].ArticleNumber+'_'+SectionId+'_FAI_Global_'+year+month+DayofMonth+'_'+c.Id;
                    }
                    else if(c.FileExtension=='mp4' || c.FileExtension=='MP4')
                    {
                        req.setEndpoint(sfdcurl+'services/data/v36.0/connect/files/'+c.Id+'?_HttpMethod=PATCH&title=XC_'+LstArticle[0].ArticleNumber+'_'+SectionId+'_FAV_Global_'+year+month+DayofMonth+'_'+c.Id);
                        VideoUrl =  Label.B2C_S7_Video_EndPoint+LstArticle[0].ArticleNumber+'_'+SectionId+'_FAV_Global_'+year+month+DayofMonth+'_'+c.Id;
                    }
                    else if(c.FileExtension=='pdf')
                    {
                        req.setEndpoint(sfdcurl+'services/data/v36.0/connect/files/'+c.Id+'?_HttpMethod=PATCH&title=XC_'+LstArticle[0].ArticleNumber+'_'+SectionId+'_FAD_Global_'+year+month+DayofMonth+'_'+c.Id);
                        DocUrl =  Label.B2C_S7_Doc_EndPoint+LstArticle[0].ArticleNumber+'_'+SectionId+'_FAD_Global_'+year+month+DayofMonth+'_'+c.Id+'.'+c.FileExtension;
                    }
                    
                    req.setMethod('POST');
                    System.debug('REQ IS-->'+req);
                    HttpResponse res = h.send(req);                                       
                    ContentDocumentLink share = new ContentDocumentLink();
                    share.ContentDocumentId = c.Id;
                    share.LinkedEntityId = user.id;
                    share.ShareType = 'C'; 
                    shareDAMFiles = True;
                    LstContentDocumentLink.add(share);                  
                }
            }
            if(LstContentDocumentLink.size()>0) {
                Insert LstContentDocumentLink;
            } 
            if(SectionId == '0')
            {
                if(ImageURL != Null) {
                    LstArticle[0].Main_Image__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image__c = altTagImg;
                
                }
                if(VideoUrl != Null) {
                    LstArticle[0].Main_Video__c = VideoUrl;
                }
                if(DocURl != Null) {
                    LstArticle[0].Main_Atachment__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment__c = altTagAttachment;
                }
            }
            if(SectionId == '1')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image1__c = ImageUrl ;
                    LstArticle[0].Alt_Tag_Image1__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video1__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment1__c = DocUrl ;
                    LstArticle[0].Alt_Tag_Attachment1__c = altTagAttachment;
                }
            }
            if(SectionId == '2')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image2__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image2__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video2__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment2__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment2__c = altTagAttachment;
                }
            }
            if(SectionId == '3')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image3__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image3__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video3__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment3__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment3__c = altTagAttachment;
                }
            }
            if(SectionId == '4')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image4__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image4__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video4__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment4__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment4__c = altTagAttachment;
                }
            }
            if(SectionId == '5')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image5__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image5__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video5__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment5__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment5__c = altTagAttachment;
                }
            }
            if(SectionId == '6')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image6__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image6__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video6__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment6__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment6__c = altTagAttachment;
                }
            }
            if(SectionId == '7')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image7__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image7__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video7__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment7__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment7__c = altTagAttachment;
                }
            }
            if(SectionId == '8')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image8__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image8__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video8__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment8__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment8__c = altTagAttachment;
                }
            }
            if(SectionId == '9')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image9__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image9__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video9__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment9__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment9__c = altTagAttachment;
                }
            }
            if(SectionId == '10')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image10__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image10__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video10__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment10__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment10__c = altTagAttachment;
                }
            }
            if(SectionId == '11')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image11__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image11__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video11__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment11__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment11__c = altTagAttachment;
                }
            }   
            if(SectionId == '12')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image12__c=ImageUrl;
                    LstArticle[0].Alt_Tag_Image12__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video12__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment12__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment12__c = altTagAttachment;
                }
            }
            if(SectionId == '13')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image13__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image13__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video13__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment13__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment13__c = altTagAttachment;
                }
            }
            if(SectionId == '14')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image14__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image14__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video14__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment14__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment14__c = altTagAttachment;
                }
            }
            if(SectionId == '15')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image15__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image15__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video15__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment15__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment15__c = altTagAttachment;
                }
            }
            if(SectionId == '16')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image16__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image16__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video16__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment16__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment16__c = altTagAttachment;
                }
            }
            if(SectionId == '17')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image17__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image17__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video17__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment17__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment17__c = altTagAttachment;
                }
            }
            if(SectionId == '18')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image18__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image18__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video18__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment18__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment18__c = altTagAttachment;
                }
            }
            if(SectionId == '19')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image19__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image19__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video19__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment19__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment19__c = altTagAttachment;
                }
            }
            if(SectionId == '20')
            {
                if(ImageURL != Null)
                {
                    LstArticle[0].Image20__c = ImageUrl;
                    LstArticle[0].Alt_Tag_Image20__c = altTagImg;
                }
                if(VideoUrl != Null)
                {
                    LstArticle[0].Video20__c = VideoUrl;
                }
                if(DocURl != Null)
                {
                    LstArticle[0].Attachment20__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment20__c = altTagAttachment;
                }
            }
            Update LstArticle[0];
        }
        Catch(Exception e)
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
        }
    }
    public void removeimage()
    {
        try
        {
            LstArticle = [select Image1__c,Image2__c,Image3__c,Image4__c,Image5__c,Image6__c,Image7__c,Image8__c,Image9__c,Image10__c,Image11__c,Image12__c,Image13__c,Image14__c,Image15__c,Image16__c,Image17__c,Image18__c,Image19__c,Image20__c,Title,KnowledgeArticleId,MasterVersionId,Id,Language,Issue_Type__c,ArticleNumber,Main_Image__c,Main_Video__c,Main_Atachment__c from Knowledge_Article__kav where Id=: KnowledgeId ];
            String ImageURl;
            if(SectionId=='0')
            {
                
                ImageURl = LstArticle[0].Main_Image__c;
                LstArticle[0].Main_Image__c=NUll;
            }
            if(SectionId=='1')
            {
                
                ImageURl = LstArticle[0].Image1__c;
                LstArticle[0].Image1__c=NUll;
            }
            if(SectionId=='2')
            {
                
                ImageURl = LstArticle[0].Image2__c;
                LstArticle[0].Image2__c=NUll;
            }
            if(SectionId=='3')
            {
                
                ImageURl = LstArticle[0].Image3__c;
                LstArticle[0].Image3__c=NUll;
            }
            if(SectionId=='4')
            {
                
                ImageURl = LstArticle[0].Image4__c;
                LstArticle[0].Image4__c=NUll;
            }
            if(SectionId=='5')
            {
                
                ImageURl = LstArticle[0].Image5__c;
                LstArticle[0].Image5__c=NUll;
            }
            if(SectionId=='6')
            {
                
                ImageURl = LstArticle[0].Image6__c;
                LstArticle[0].Image6__c=NUll;
            }
            if(SectionId=='7')
            {
                
                ImageURl = LstArticle[0].Image7__c;
                LstArticle[0].Image7__c=NUll;
            }
            if(SectionId=='8')
            {
                
                ImageURl = LstArticle[0].Image8__c;
                LstArticle[0].Image8__c=NUll;
            }
            if(SectionId=='9')
            {
                
                ImageURl = LstArticle[0].Image9__c;
                LstArticle[0].Image9__c=NUll;
            }
            if(SectionId=='10')
            {
                
                ImageURl = LstArticle[0].Image10__c;
                LstArticle[0].Image10__c=NUll;
            }
            if(SectionId=='11')
            {
                
                ImageURl = LstArticle[0].Image11__c;
                LstArticle[0].Image11__c=NUll;
            }
            if(SectionId=='12')
            {
                
                ImageURl = LstArticle[0].Image12__c;
                LstArticle[0].Image12__c=NUll;
            }
            if(SectionId=='13')
            {
                
                ImageURl = LstArticle[0].Image13__c;
                LstArticle[0].Image13__c=NUll;
            }
            if(SectionId=='14')
            {
                
                ImageURl = LstArticle[0].Image14__c;
                LstArticle[0].Image14__c=NUll;
            }
            if(SectionId=='15')
            {
                
                ImageURl = LstArticle[0].Image15__c;
                LstArticle[0].Image15__c=NUll;
            }
            if(SectionId=='16')
            {
                
                ImageURl = LstArticle[0].Image16__c;
                LstArticle[0].Image16__c=NUll;
            }
            if(SectionId=='17')
            {
                
                ImageURl = LstArticle[0].Image17__c;
                LstArticle[0].Image17__c=NUll;
            }
            if(SectionId=='18')
            {
                
                ImageURl = LstArticle[0].Image18__c;
                LstArticle[0].Image18__c=NUll;
            }
            if(SectionId=='19')
            {
                
                ImageURl = LstArticle[0].Image19__c;
                LstArticle[0].Image19__c=NUll;
            }
            if(SectionId=='20')
            {
                
                ImageURl = LstArticle[0].Image20__c;
                LstArticle[0].Image20__c=NUll;
            }
            
            
            if(ImageURl != Null)
            {
                ImageURl = ImageURl.right(18);
                List<ContentDocument> LstDoc = [Select Id from ContentDocument where Id=:ImageURl ];
                delete LstDoc;
            }
            List<ContentDocument> LstFiles  = [Select Id from ContentDocument where OwnerId=:Userinfo.getUserId() and (NOT Title Like 'XC_%')];
            if(LstFiles.size()>0 && !(LstFiles.IsEmpty()))
            {
                Delete LstFiles;
            }
            Update LstArticle;
            Iframe1Height ='130px';
            ImageName=Null;
        }
        Catch(Exception e)
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
        }
    }
    public void removevideo()
    {
        try
        {
            LstArticle = [select Video1__c,Video2__c,Video3__c,Video4__c,Video5__c,Video6__c,Video7__c,Video8__c,Video9__c,Video10__c,Video11__c,Video12__c,Video13__c,Video14__c,Video15__c,Video16__c,Video17__c,Video18__c,Video19__c,Video20__c,Title,KnowledgeArticleId,MasterVersionId,Id,Language,Issue_Type__c,ArticleNumber,Main_Image__c,Main_Video__c,Main_Atachment__c from Knowledge_Article__kav where Id=: KnowledgeId ];
            String VideoURl;
            
            if(VideoURl != Null)
            {
                VideoURl = VideoURl.right(18);
                List<ContentDocument> LstDoc = [Select Id from ContentDocument where Id=:VideoURl ];
                delete LstDoc;
            }
            List<ContentDocument> LstFiles  = [Select Id from ContentDocument where OwnerId=:Userinfo.getUserId() and (NOT Title Like 'XC_%')];
            if(LstFiles.size()>0 && !(LstFiles.IsEmpty()))
            {
                Delete LstFiles;
            }
            if(SectionId=='0')
            {
                VideoURl = LstArticle[0].Main_Video__c;
                LstArticle[0].Main_Video__c=NUll;
                
            }
            if(SectionId=='1')
            {
                VideoURl = LstArticle[0].Video1__c;
                LstArticle[0].Video1__c=NUll;
            }
            if(SectionId=='2')
            {
                VideoURl = LstArticle[0].Video2__c;
                LstArticle[0].Video2__c=NUll;
            }
            if(SectionId=='3')
            {
                VideoURl = LstArticle[0].Video3__c;
                LstArticle[0].Video3__c=NUll;
            }
            if(SectionId=='4')
            {
                VideoURl = LstArticle[0].Video4__c;
                LstArticle[0].Video4__c=NUll;
            }
            if(SectionId=='5')
            {
                VideoURl = LstArticle[0].Video5__c;
                LstArticle[0].Video5__c=NUll;
            }
            if(SectionId=='6')
            {
                VideoURl = LstArticle[0].Video6__c;
                LstArticle[0].Video6__c=NUll;
            }
            if(SectionId=='7')
            {
                VideoURl = LstArticle[0].Video7__c;
                LstArticle[0].Video7__c=NUll;
            }
            if(SectionId=='8')
            {
                VideoURl = LstArticle[0].Video8__c;
                LstArticle[0].Video8__c=NUll;
            }
            if(SectionId=='9')
            {
                VideoURl = LstArticle[0].Video9__c;
                LstArticle[0].Video9__c=NUll;
            }
            if(SectionId=='10')
            {
                VideoURl = LstArticle[0].Video10__c;
                LstArticle[0].Video10__c=NUll;
            }
            if(SectionId=='11')
            {
                VideoURl = LstArticle[0].Video11__c;
                LstArticle[0].Video11__c=NUll;
            }
            if(SectionId=='12')
            {
                VideoURl = LstArticle[0].Video12__c;
                LstArticle[0].Video12__c=NUll;
            }
            if(SectionId=='13')
            {
                VideoURl = LstArticle[0].Video13__c;
                LstArticle[0].Video13__c=NUll;
            }
            if(SectionId=='14')
            {
                VideoURl = LstArticle[0].Video14__c;
                LstArticle[0].Video14__c=NUll;
            }
            if(SectionId=='15')
            {
                VideoURl = LstArticle[0].Video15__c;
                LstArticle[0].Video15__c=NUll;
            }
            if(SectionId=='16')
            {
                VideoURl = LstArticle[0].Video16__c;
                LstArticle[0].Video16__c=NUll;
            }
            if(SectionId=='17')
            {
                VideoURl = LstArticle[0].Video17__c;
                LstArticle[0].Video17__c=NUll;
            }
            if(SectionId=='18')
            {
                VideoURl = LstArticle[0].Video18__c;
                LstArticle[0].Video18__c=NUll;
            }
            if(SectionId=='19')
            {
                VideoURl = LstArticle[0].Video19__c;
                LstArticle[0].Video19__c=NUll;
            }
            if(SectionId=='20')
            {
                VideoURl = LstArticle[0].Video20__c;
                LstArticle[0].Video20__c=NUll;
            }
            Update LstArticle;
            Iframe2Height ='130px';
            VideoName=Null;
        }
        Catch(Exception e)
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
        }
    }
    public void removeattchmnt()
    {
        try
        {
            LstArticle = [select Attachment1__c,Attachment2__c,Attachment3__c,Attachment4__c,Attachment5__c,Attachment6__c,Attachment7__c,Attachment8__c,Attachment9__c,Attachment10__c,Attachment11__c,Attachment12__c,Attachment13__c,Attachment14__c,Attachment15__c,Attachment16__c,Attachment17__c,Attachment18__c,Attachment19__c,Attachment20__c,Title,KnowledgeArticleId,MasterVersionId,Id,Language,Issue_Type__c,ArticleNumber,Main_Image__c,Main_Video__c,Main_Atachment__c from Knowledge_Article__kav where Id=: KnowledgeId ];
            String attchmntURL;
            
            if(attchmntURL != Null)
            {
                attchmntURL = attchmntURL.right(22);
                attchmntURL = attchmntURL.remove('.pdf');
                List<ContentDocument> LstDoc = [Select Id from ContentDocument where Id=:attchmntURL ];
                delete LstDoc;
            }
            List<ContentDocument> LstFiles  = [Select Id from ContentDocument where OwnerId=:Userinfo.getUserId() and (NOT Title Like 'XC_%')];
            if(LstFiles.size()>0 && !(LstFiles.IsEmpty()))
            {
                Delete LstFiles;
            }
            if(SectionId=='0')
            {
                attchmntURL = LstArticle[0].Main_Atachment__c;
                LstArticle[0].Main_Atachment__c=NUll;
            }
            if(SectionId=='1')
            {
                attchmntURL = LstArticle[0].Attachment1__c;
                LstArticle[0].Attachment1__c=NUll;
            }
            if(SectionId=='2')
            {
                attchmntURL = LstArticle[0].Attachment2__c;
                LstArticle[0].Attachment2__c=NUll;
            }
            if(SectionId=='3')
            {
                attchmntURL = LstArticle[0].Attachment3__c;
                LstArticle[0].Attachment3__c=NUll;
            }
            if(SectionId=='4')
            {
                attchmntURL = LstArticle[0].Attachment4__c;
                LstArticle[0].Attachment4__c=NUll;
            }
            if(SectionId=='5')
            {
                attchmntURL = LstArticle[0].Attachment5__c;
                LstArticle[0].Attachment5__c=NUll;
            }
            if(SectionId=='6')
            {
                attchmntURL = LstArticle[0].Attachment6__c;
                LstArticle[0].Attachment6__c=NUll;
            }
            if(SectionId=='7')
            {
                attchmntURL = LstArticle[0].Attachment7__c;
                LstArticle[0].Attachment7__c=NUll;
            }
            if(SectionId=='8')
            {
                attchmntURL = LstArticle[0].Attachment8__c;
                LstArticle[0].Attachment8__c=NUll;
            }
            if(SectionId=='9')
            {
                attchmntURL = LstArticle[0].Attachment9__c;
                LstArticle[0].Attachment9__c=NUll;
            }
            if(SectionId=='10')
            {
                attchmntURL = LstArticle[0].Attachment10__c;
                LstArticle[0].Attachment10__c=NUll;
            }
            if(SectionId=='11')
            {
                attchmntURL = LstArticle[0].Attachment11__c;
                LstArticle[0].Attachment11__c=NUll;
            }
            if(SectionId=='12')
            {
                attchmntURL = LstArticle[0].Attachment12__c;
                LstArticle[0].Attachment12__c=NUll;
            }
            if(SectionId=='13')
            {
                attchmntURL = LstArticle[0].Attachment13__c;
                LstArticle[0].Attachment13__c=NUll;
            }
            if(SectionId=='14')
            {
                attchmntURL = LstArticle[0].Attachment14__c;
                LstArticle[0].Attachment14__c=NUll;
            }
            if(SectionId=='15')
            {
                attchmntURL = LstArticle[0].Attachment15__c;
                LstArticle[0].Attachment15__c=NUll;
            }
            if(SectionId=='16')
            {
                attchmntURL = LstArticle[0].Attachment16__c;
                LstArticle[0].Attachment16__c=NUll;
            }
            if(SectionId=='17')
            {
                attchmntURL = LstArticle[0].Attachment17__c;
                LstArticle[0].Attachment17__c=NUll;
            }
            if(SectionId=='18')
            {
                attchmntURL = LstArticle[0].Attachment18__c;
                LstArticle[0].Attachment18__c=NUll;
            }
            if(SectionId=='19')
            {
                attchmntURL = LstArticle[0].Attachment19__c;
                LstArticle[0].Attachment19__c=NUll;
            }
            if(SectionId=='20')
            {
                attchmntURL = LstArticle[0].Attachment20__c;
                LstArticle[0].Attachment20__c=NUll;
            }
            Update LstArticle;
            Iframe3Height ='130px';
            AttchName=Null;
            
        }
        Catch(Exception e)
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Error occured - '+ e + '- Please contact your system administrator'));
        }
    }
    
     public static String loginIntegrationUser(String username, String password){
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setHeader('SOAPAction', '""');
        req.setHeader('Accept', 'text/xml');
        req.setHeader('Content-Type','text/xml;charset=utf-8');
        req.setMethod('POST');
        req.setEndpoint(Label.B2C_SFDC_Server_URL+'services/Soap/u/37.0');
        req.setBody('<Envelope xmlns="http://schemas.xmlsoap.org/soap/envelope/"><Header/><Body><login xmlns="urn:partner.soap.sforce.com"><username>' + username + '</username><password>' + password + '</password></login></Body></Envelope>');
        Dom.XmlNode resultElmt = (h.send(req).getBodyDocument().getRootElement()
            .getChildElement('Body','http://schemas.xmlsoap.org/soap/envelope/')
            .getChildElement('loginResponse','urn:partner.soap.sforce.com')
            .getChildElement('result','urn:partner.soap.sforce.com'));     
         
        return resultElmt.getChildElement('sessionId','urn:partner.soap.sforce.com').getText();
    }
}