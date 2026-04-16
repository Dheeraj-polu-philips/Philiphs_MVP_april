/*
@Classname :       B2C_KM_ImageUploadController 
@Description :     This class is written to rename files and generate the S7 URL and embed on the article.
@Author:           Sujit Nirkhe
@Last Modified:    01/09/2020
@Modified:		   17/11/2021 - Piyush Sharma - US1624113 - KM :: Media Wizard :: Alt Tag UX improvement - Added Alt Tag Image fields on UI to update with Media upload.
*/
public with sharing class B2C_KM_ImageUploadController
{
    Public String KnowledgeId;
    Public String SectionId;
    public string ImgId;
    Public String imagepresent;
    Public String Iframe1Height{get;set;}
    Public String ImageName{get;set;}
    Public List<Knowledge_Article__kav> LstArticle{get;set;}
    public List<ContentDocumentLink> LstContentDocumentLink = new List<ContentDocumentLink>();
    Public static boolean shareDAMFiles = false;
    // US1624113
    Public String altTagImg {get; set;}
    
    public void GenerateKAID()
    {
        try
        {
            KnowledgeId = apexpages.currentpage().getparameters().get('id');
            SectionId = apexpages.currentpage().getparameters().get('SectionId');
            ImgId = apexpages.currentpage().getparameters().get('ImgId');
            System.debug('>>>> ImgId = ' + ImgId);
            imagepresent = apexpages.currentpage().getparameters().get('Img');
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
                          Main_Alt_Tag_Image4__c, Main_Alt_Tag_Image5__c, Image1_1__c, Image1_2__c, Image1_3__c,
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
            if(imagepresent == '1')
            {
                Iframe1Height='0px';
            }
            
            if(SectionId=='0')
            {
                if(ImgId=='1'){
                    ImageName = LstArticle[0].Main_Image1__c;
                    altTagImg = LstArticle[0].Main_Alt_Tag_Image1__c;
                }
                if(ImgId=='2'){
                    ImageName = LstArticle[0].Main_Image2__c;
                    altTagImg = LstArticle[0].Main_Alt_Tag_Image2__c;
                }
                if(ImgId=='3'){
                    ImageName = LstArticle[0].Main_Image3__c;
                    altTagImg = LstArticle[0].Main_Alt_Tag_Image3__c;
                }
                if(ImgId=='4'){
                    ImageName = LstArticle[0].Main_Image4__c;
                    altTagImg = LstArticle[0].Main_Alt_Tag_Image4__c;
                }
                if(ImgId=='5'){
                    ImageName = LstArticle[0].Main_Image5__c;
                    altTagImg = LstArticle[0].Main_Alt_Tag_Image5__c;
                }
            }
            if(SectionId=='1')
            {
                if(ImgId == '1'){
                    ImageName = LstArticle[0].Image1_1__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image1_1__c;
                }
                if(ImgId == '2'){
                    ImageName = LstArticle[0].Image1_2__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image1_2__c;
                }
                if(ImgId == '3'){
                    ImageName = LstArticle[0].Image1_3__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image1_3__c;
                }
                if(ImgId == '4'){
                    ImageName = LstArticle[0].Image1_4__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image1_4__c;
                }
                if(ImgId == '5'){
                    ImageName = LstArticle[0].Image1_5__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image1_5__c;
                }
            }
            if(SectionId=='2')
            {
                if(ImgId=='1'){
                    ImageName = LstArticle[0].Image2_1__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image2_1__c;
                }
                if(ImgId=='2'){
                    ImageName = LstArticle[0].Image2_2__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image2_2__c;
                }
                if(ImgId=='3'){
                    ImageName = LstArticle[0].Image2_3__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image2_3__c;
                }
                if(ImgId=='4'){
                    ImageName = LstArticle[0].Image2_4__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image2_4__c;
                }
                if(ImgId=='5'){
                    ImageName = LstArticle[0].Image2_5__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image2_5__c;
                }
            }
            if(SectionId=='3')
            {
                if(ImgId=='1'){
                    ImageName = LstArticle[0].Image3_1__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image3_1__c;
                }
                if(ImgId=='2'){
                    ImageName = LstArticle[0].Image3_2__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image3_2__c;
                }
                if(ImgId=='3'){
                    ImageName = LstArticle[0].Image3_3__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image3_3__c;
                }
                if(ImgId=='4'){
                    ImageName = LstArticle[0].Image3_4__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image3_4__c;
                }
                if(ImgId=='5'){
                    ImageName = LstArticle[0].Image3_5__c;
                    altTagImg = LstArticle[0].Alt_Tag_Image3_5__c;
                }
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
            User user = [SELECT Id FROM User WHERE user.profile.name =: profilename and isActive= true limit 1];
            system.debug('FILES-->'+LstContentDocument);
            DateTime dt=  DateTime.now();
            Integer year= Date.today().Year();
            Integer month= Date.today().Month();
            Integer DayofMonth= Date.today().Day();
            Integer hours = dt.hour();
            Integer minutes= dt.minute();
            Integer seconds= dt.Second();
            String ImageUrl;

            if(Test.isRunningTest()){
                ImageUrl = 'testImage';
            }
            for(ContentDocument c: LstContentDocument )
            {
                
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            req.setHeader('Authorization', 'OAuth ' + B2C_KM_ImageUploadController.loginIntegrationUser(Label.B2C_KM_IntegrationUsername, Label.B2C_KM_IntegrationPassword));
            
                if(!(c.Title.StartsWith('XC_')))
                {  
                    system.debug('EXTENSION-->'+c.FileExtension);
                    String sfdcurl = Label.B2C_SFDC_Server_URL + 'services/data/v60.0/connect/files/';
                    if(c.FileExtension=='jpg' || c.FileExtension=='jpeg' || c.FileExtension=='png' || c.FileExtension=='gif')
                    {
                        String endpoint = sfdcurl 
                            + c.Id
                            + '?_HttpMethod=PATCH&title=XC_'
                            + LstArticle[0].ArticleNumber+'_'
                            + SectionId+'_FAI_Global_'
                            + year+month+DayofMonth+'_'
                            + c.Id;                        
                        req.setEndpoint(endpoint);
                        ImageUrl =  Label.B2C_S7_Image_EndPoint+LstArticle[0].ArticleNumber+'_'+SectionId+'_FAI_Global_'+year+month+DayofMonth+'_'+c.Id;
                    }
                   
                    
                    req.setMethod('POST');
                    system.debug('REQ IS-->'+req);
                    HttpResponse res = h.send(req);                                       
                    ContentDocumentLink share = new ContentDocumentLink();
                    share.ContentDocumentId = c.Id;
                    share.LinkedEntityId = user.id;
                    share.ShareType = 'C'; 
                    shareDAMFiles = True;
                    LstContentDocumentLink.add(share);                  
                }
            }
             if(LstContentDocumentLink.size()>0)
             {
               Insert LstContentDocumentLink;
             } 
            if(SectionId=='0')
            {
                if(ImageURL!=Null)
                {
                    if(ImgId=='1'){
                        LstArticle[0].Main_Image1__c=ImageUrl;
                        LstArticle[0].Main_Alt_Tag_Image1__c = altTagImg;
                    }
                    if(ImgId=='2'){
                        LstArticle[0].Main_Image2__c=ImageUrl;
                        LstArticle[0].Main_Alt_Tag_Image2__c = altTagImg;
                    }
                    if(ImgId=='3'){
                        LstArticle[0].Main_Image3__c=ImageUrl;
                        LstArticle[0].Main_Alt_Tag_Image3__c = altTagImg;
                    }
                    if(ImgId=='4'){
                        LstArticle[0].Main_Image4__c=ImageUrl;
                        LstArticle[0].Main_Alt_Tag_Image4__c = altTagImg;
                    }
                    if(ImgId=='5'){
                        LstArticle[0].Main_Image5__c=ImageUrl;
                        LstArticle[0].Main_Alt_Tag_Image5__c = altTagImg;
                    }
                }
                
            }
            if(SectionId=='1')
            {
                if(ImageURL!=Null)
                {
                    if(ImgId=='1'){
                        LstArticle[0].Image1_1__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image1_1__c = altTagImg;
                    }
                    if(ImgId=='2'){
                        LstArticle[0].Image1_2__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image1_2__c = altTagImg;
                    }
                    if(ImgId=='3'){
                        LstArticle[0].Image1_3__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image1_3__c = altTagImg;
                    }
                    if(ImgId=='4'){
                        LstArticle[0].Image1_4__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image1_4__c = altTagImg;
                    }
                    if(ImgId=='5'){
                        LstArticle[0].Image1_5__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image1_5__c = altTagImg;
                    }
                }
                            }
            if(SectionId=='2')
            {
                if(ImageURL!=Null)
                {
                   if(ImgId=='1'){
                       LstArticle[0].Image2_1__c=ImageUrl;
                       LstArticle[0].Alt_Tag_Image2_1__c = altTagImg;
                    }
                    if(ImgId=='2'){
                        LstArticle[0].Image2_2__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image2_2__c = altTagImg;
                    }
                    if(ImgId=='3'){
                        LstArticle[0].Image2_3__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image2_3__c = altTagImg;
                    }
                    if(ImgId=='4'){
                        LstArticle[0].Image2_4__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image2_4__c = altTagImg;
                    }
                    if(ImgId=='5'){
                        LstArticle[0].Image2_5__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image2_5__c = altTagImg;
                    }
                }
            }
            if(SectionId=='3')
            {
                if(ImageURL!=Null)
                {
                    if(ImgId=='1'){
                        LstArticle[0].Image3_1__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image3_1__c = altTagImg;
                    }
                    if(ImgId=='2'){
                        LstArticle[0].Image3_2__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image3_2__c = altTagImg;
                    }
                    if(ImgId=='3'){
                        LstArticle[0].Image3_3__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image3_3__c = altTagImg;
                    }
                    if(ImgId=='4'){
                        LstArticle[0].Image3_4__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image3_4__c = altTagImg;
                    }
                    if(ImgId=='5'){
                        LstArticle[0].Image3_5__c=ImageUrl;
                        LstArticle[0].Alt_Tag_Image3_5__c = altTagImg;
                    }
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
            LstArticle = [select Main_Image1__c,Main_Image2__c,Main_Image3__c,Main_Image4__c,Main_Image5__c,Image1_1__c,Image1_2__c,Image1_3__c,Image1_4__c,Image1_5__c,Image2_1__c,Image2_2__c,Image2_3__c,Image2_4__c,Image2_5__c,Image3_1__c,Image3_2__c,Image3_3__c,Image3_4__c,Image3_5__c,Title,KnowledgeArticleId,MasterVersionId,Id,Language,Issue_Type__c,ArticleNumber from Knowledge_Article__kav where Id=: KnowledgeId ];
            String ImageURl;
            if(SectionId=='0')
            {
                if(ImgId=='1'){
                    ImageURl = LstArticle[0].Main_Image1__c;
                    LstArticle[0].Main_Image1__c=NUll;
                }
                if(ImgId=='2'){
                    ImageURl = LstArticle[0].Main_Image2__c;
                    LstArticle[0].Main_Image2__c=NUll;
                }
                if(ImgId=='3'){
                    ImageURl = LstArticle[0].Main_Image3__c;
                    LstArticle[0].Main_Image3__c=NUll;
                }
                if(ImgId=='4'){
                    ImageURl = LstArticle[0].Main_Image4__c;
                    LstArticle[0].Main_Image4__c=NUll;
                }
                if(ImgId=='5'){
                    ImageURl = LstArticle[0].Main_Image4__c;
                    LstArticle[0].Main_Image5__c=NUll;
                }
                
            }
            if(SectionId=='1')
            {
               if(ImgId=='1'){
                    ImageURl = LstArticle[0].Image1_1__c;
                    LstArticle[0].Image1_1__c=NUll;
                }
                if(ImgId=='2'){
                    ImageURl = LstArticle[0].Image1_2__c;
                    LstArticle[0].Image1_2__c=NUll;
                }
                if(ImgId=='3'){
                    ImageURl = LstArticle[0].Image1_3__c;
                    LstArticle[0].Image1_3__c=NUll;
                }
                if(ImgId=='4'){
                    ImageURl = LstArticle[0].Image1_4__c;
                    LstArticle[0].Image1_4__c=NUll;
                }
                if(ImgId=='5'){
                    ImageURl = LstArticle[0].Image1_5__c;
                    LstArticle[0].Image1_5__c=NUll;
                }
            }
            if(SectionId=='2')
            {
                if(ImgId=='1'){
                    ImageURl = LstArticle[0].Image2_1__c;
                    LstArticle[0].Image2_1__c=NUll;
                }
                if(ImgId=='2'){
                    ImageURl = LstArticle[0].Image2_2__c;
                    LstArticle[0].Image2_2__c=NUll;
                }
                if(ImgId=='3'){
                    ImageURl = LstArticle[0].Image2_3__c;
                    LstArticle[0].Image2_3__c=NUll;
                }
                if(ImgId=='4'){
                    ImageURl = LstArticle[0].Image2_4__c;
                    LstArticle[0].Image2_4__c=NUll;
                }
                if(ImgId=='5'){
                    ImageURl = LstArticle[0].Image2_5__c;
                    LstArticle[0].Image2_5__c=NUll;
                }
            }
            if(SectionId=='3')
            {
                if(ImgId=='1'){
                    ImageURl = LstArticle[0].Image3_1__c;
                    LstArticle[0].Image3_1__c=NUll;
                }
                if(ImgId=='2'){
                    ImageURl = LstArticle[0].Image3_2__c;
                    LstArticle[0].Image3_2__c=NUll;
                }
                if(ImgId=='3'){
                    ImageURl = LstArticle[0].Image3_3__c;
                    LstArticle[0].Image3_3__c=NUll;
                }
                if(ImgId=='4'){
                    ImageURl = LstArticle[0].Image3_4__c;
                    LstArticle[0].Image3_4__c=NUll;
                }
                if(ImgId=='5'){
                    ImageURl = LstArticle[0].Image3_5__c;
                    LstArticle[0].Image3_5__c=NUll;
                }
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
    
     public static String loginIntegrationUser(String username, String password){
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setHeader('SOAPAction', '""');
        req.setHeader('Accept', 'text/xml');
        req.setHeader('Content-Type','text/xml;charset=utf-8');
        req.setMethod('POST');
        req.setEndpoint(Label.B2C_SFDC_Server_URL+'services/Soap/u/60.0');
        req.setBody('<Envelope xmlns="http://schemas.xmlsoap.org/soap/envelope/"><Header/><Body><login xmlns="urn:partner.soap.sforce.com"><username>' + username + '</username><password>' + password + '</password></login></Body></Envelope>');
        Dom.XmlNode resultElmt = (h.send(req).getBodyDocument().getRootElement()
            .getChildElement('Body','http://schemas.xmlsoap.org/soap/envelope/')
            .getChildElement('loginResponse','urn:partner.soap.sforce.com')
            .getChildElement('result','urn:partner.soap.sforce.com'));     
         
        return resultElmt.getChildElement('sessionId','urn:partner.soap.sforce.com').getText();
    }
}