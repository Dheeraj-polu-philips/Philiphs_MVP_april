/**
@Classname:        B2C_KM_ArticleAndMediaSections
@Description:      This class is written to return Formula field Hyperlinks on Aura component to call VF Page in Iframe through Quick Action.
@Author:           Piyush Sharma - April 06, 2021.
@Update:           Piyush Sharma - September 15, 2021. US-1536024 (Fetching all title to make dynamic UI.)
**/
public class B2C_KM_ArticleAndMediaSections {
    Public Static boolean shareDAMFiles = false;
    
    @AuraEnabled
    public Static Knowledge_Article__kav ArticleDetails(String knaid) {
        Knowledge_Article__kav knArticle = [SELECT PublishStatus, CreatedById, 
                                            Upload_Digital_Assets__c, Upload_Digital_Assets1__c, Upload_Digital_Assets2__c, Upload_Digital_Assets3__c, Upload_Digital_Assets4__c, Upload_Digital_Assets5__c,
                                            Upload_Digital_Assets6__c, Upload_Digital_Assets7__c, Upload_Digital_Assets8__c, Upload_Digital_Assets9__c, Upload_Digital_Assets10__c,
                                            Upload_Digital_Assets11__c, Upload_Digital_Assets12__c, Upload_Digital_Assets13__c, Upload_Digital_Assets14__c, Upload_Digital_Assets15__c,
                                            Upload_Digital_Assets16__c, Upload_Digital_Assets17__c, Upload_Digital_Assets18__c, Upload_Digital_Assets19__c, Upload_Digital_Assets20__c,
                                            Upload_Main_Image_1__c, Upload_Main_Image_2__c, Upload_Main_Image_3__c, Upload_Main_Image_4__c, Upload_Main_Image_5__c,
                                            Upload_Image1_1__c, Upload_Image1_2__c, Upload_Image1_3__c, Upload_Image1_4__c, Upload_Image1_5__c, 
                                            Upload_Image2_1__c, Upload_Image2_2__c, Upload_Image2_3__c, Upload_Image2_4__c, Upload_Image2_5__c,
                                            Upload_Image3_1__c, Upload_Image3_2__c, Upload_Image3_3__c, Upload_Image3_4__c, Upload_Image3_5__c,
                                            Title, Title1__c, Title10__c, Title11__c, Title12__c, Title13__c, Title14__c,
                                            Title15__c, Title16__c, Title17__c, Title18__c, Title19__c, Title2__c, Title20__c,
                                            Title3__c, Title4__c, Title5__c, Title6__c, Title7__c, Title8__c, Title9__c
                                            FROM Knowledge_Article__kav
                                            WHERE Id = :knaid LIMIT 1
                                           ];
        return knArticle;
    }
    
    @AuraEnabled
    public static Knowledge_Article__kav ArticleRequiredDetails(String knaid) {
        List<ContentDocument> listFiles  = [SELECT Id FROM ContentDocument WHERE OwnerId=:Userinfo.getUserId() AND (Title LIKE 'MW_%')];
        if(listFiles.size()>0 && !(listFiles.IsEmpty())) {
            delete listFiles;
        }
        Knowledge_Article__kav knArticle = [SELECT Id, PublishStatus, KnowledgeArticleId, ArticleNumber,
                                            Title, Title1__c, Title10__c, Title11__c, Title12__c, Title13__c, Title14__c,
                                            Title15__c, Title16__c, Title17__c, Title18__c, Title19__c, Title2__c, Title20__c,
                                            Title3__c, Title4__c, Title5__c, Title6__c, Title7__c, Title8__c, Title9__c,
                                            Video1__c, Video2__c, Video3__c, Video4__c, Video5__c, Video6__c, Video7__c,
                                            Video8__c, Video9__c, Video10__c, Video11__c, Video12__c, Video13__c, Video14__c,
                                            Video15__c, Video16__c, Video17__c, Video18__c, Video19__c,Video20__c,
                                            Main_Image1__c, Main_Image2__c, Main_Image3__c, Main_Image4__c, Main_Image5__c,
                                            Image1__c, Image2__c, Image3__c, Image4__c, Image5__c, Image6__c, Image7__c,
                                            Image8__c, Image9__c, Image10__c, Image11__c, Image12__c, Image13__c, Image14__c,
                                            Image15__c, Image16__c, Image17__c, Image18__c, Image19__c, Image20__c,
                                            Image1_4__c, Image1_5__c,
                                            Attachment1__c, Attachment2__c, Attachment3__c, Attachment4__c, Attachment5__c,
                                            Attachment6__c, Attachment7__c, Attachment8__c, Attachment9__c, Attachment10__c,
                                            Attachment11__c, Attachment12__c, Attachment13__c, Attachment14__c, Attachment15__c,
                                            Attachment16__c, Attachment17__c, Attachment18__c, Attachment19__c, Attachment20__c,
                                            Image2_1__c, Image2_2__c, Image2_3__c, Image2_4__c, Image2_5__c, Image3_1__c,
                                            Image3_2__c, Image3_3__c, Image3_4__c, Image3_5__c,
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
                                            FROM Knowledge_Article__kav
                                            WHERE Id = :knaid
                                            LIMIT 1
                                           ];
        return knArticle;
    }
    
    @AuraEnabled
    public Static void RenameFileandGeneratURL(String knowledgeId, String sectionId, String imgId, String altTagImg, String altTagAttachment) {
        List<Knowledge_Article__kav> LstArticle = [SELECT IsMasterLanguage, Video1__c, Video2__c, Video3__c, Video4__c, Video5__c, Video6__c,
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
                                                   FROM Knowledge_Article__kav WHERE Id=: knowledgeId];
        
        List<ContentDocumentLink> LstContentDocumentLink = new List<ContentDocumentLink>();
        try {
            List<ContentDocument> LstContentDocument = [SELECT Id, FileExtension, Title
                                                        FROM ContentDocument
                                                        WHERE OwnerId=: Userinfo.GetUserId() AND (Title LIKE 'MW_%')
                                                       ];
            String profileName = Label.B2C_Integration_Agent_Profile_Name;
            User user = [SELECT Id FROM User WHERE user.profile.name =: profileName AND isActive= true LIMIT 1];
            System.debug('FILES--> ' + LstContentDocument);
            DateTime dt = DateTime.now();
            Integer year = Date.today().Year();
            Integer month = Date.today().Month();
            Integer DayofMonth = Date.today().Day();
            Integer hours = dt.hour();
            Integer minutes = dt.minute();
            Integer seconds = dt.Second();
            String ImageURL;
            String VideoURL;
            String DocURL;
            String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm();
            System.debug('Before isRunningTest --> ');
            if(Test.isRunningTest()){
                ImageURL = 'testImage';
                VideoURL = 'testVideo';
                DocURL = 'testDoc';
            }
            System.debug('After isRunningTest --> ');
            for(ContentDocument c : LstContentDocument) { 
                System.debug('c--> ' + c);
                Http h = new Http();
                System.debug('h--> ');
                HttpRequest req = new HttpRequest();
                System.debug('req--> ');
                req.setHeader('Authorization', 'OAuth ' + B2C_KM_ArticleAndMediaSections.loginIntegrationUser(Label.B2C_KM_IntegrationUsername, Label.B2C_KM_IntegrationPassword));
                System.debug('headerSet >> ');
                if(c.Title.StartsWith('MW_')) {
                    System.debug('EXTENSION-->' + c.FileExtension);
                    System.debug('LstArticle 0 >> ' + LstArticle[0]);
                    String sfdcurl = Label.B2C_SFDC_Server_URL;
                    if(c.FileExtension == 'jpg' || c.FileExtension == 'jpeg' || c.FileExtension == 'png' || c.FileExtension == 'gif') {
                        req.setEndpoint(sfdcurl+'services/data/v36.0/connect/files/'+c.Id+'?_HttpMethod=PATCH&title=XC_'+LstArticle[0].ArticleNumber+'_'+sectionId+'_FAI_Global_'+year+month+DayofMonth+'_'+c.Id);
                        System.debug('>>> Img upload end point set');
                        System.debug('>>> ' + sfdcurl+'services/data/v36.0/connect/files/'+c.Id+'?_HttpMethod=PATCH&title=XC_'+LstArticle[0].ArticleNumber+'_'+sectionId+'_FAI_Global_'+year+month+DayofMonth+'_'+c.Id);
                        ImageURL =  Label.B2C_S7_Image_EndPoint+LstArticle[0].ArticleNumber+'_'+sectionId+'_FAI_Global_'+year+month+DayofMonth+'_'+c.Id;
                    } else if(c.FileExtension == 'mp4' || c.FileExtension == 'MP4') {
                        req.setEndpoint(sfdcurl+'services/data/v36.0/connect/files/'+c.Id+'?_HttpMethod=PATCH&title=XC_'+LstArticle[0].ArticleNumber+'_'+sectionId+'_FAV_Global_'+year+month+DayofMonth+'_'+c.Id);
                        VideoURL =  Label.B2C_S7_Video_EndPoint+LstArticle[0].ArticleNumber+'_'+sectionId+'_FAV_Global_'+year+month+DayofMonth+'_'+c.Id;
                    } else if(c.FileExtension=='pdf') {
                        req.setEndpoint(sfdcurl+'services/data/v36.0/connect/files/'+c.Id+'?_HttpMethod=PATCH&title=XC_'+LstArticle[0].ArticleNumber+'_'+sectionId+'_FAD_Global_'+year+month+DayofMonth+'_'+c.Id);
                        DocURL =  Label.B2C_S7_Doc_EndPoint+LstArticle[0].ArticleNumber+'_'+sectionId+'_FAD_Global_'+year+month+DayofMonth+'_'+c.Id+'.'+c.FileExtension;
                    }
                    System.debug('ImageURL >>> ' + ImageURL);
                    System.debug('VideoURL >>> ' + VideoURL);
                    System.debug('DocURL >>> ' + DocURL);
                    req.setMethod('POST');
                    // req.setTimeout(120000);
                    System.debug('REQ IS--> ' + req);
                    HttpResponse res = h.send(req);
                    System.debug('HttpResponse >>> ' + res);
                    ContentDocumentLink share = new ContentDocumentLink();
                    share.ContentDocumentId = c.Id;
                    share.LinkedEntityId = user.id;
                    share.ShareType = 'C'; 
                    shareDAMFiles = true;
                    System.debug('share >>> ' + share);
                    LstContentDocumentLink.add(share);                  
                }
            }
            
            System.debug('LstContentDocumentLink >>> ');
            System.debug(LstContentDocumentLink.size());
            
            if(LstContentDocumentLink.size() > 0) {
                Insert LstContentDocumentLink;
            } 
            
            if(sectionId == '0') {
                if(ImageURL != null) {
                    if(imgId == '0') {
                        LstArticle[0].Main_Image__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image__c = altTagImg;
                    }
                    // Below is only to upload additional images
                    if(imgId == '1') {
                        LstArticle[0].Main_Image1__c = ImageURL;
                        LstArticle[0].Main_Alt_Tag_Image1__c = altTagImg;
                    }
                    if(imgId == '2') {
                        LstArticle[0].Main_Image2__c = ImageURL;
                        LstArticle[0].Main_Alt_Tag_Image2__c = altTagImg;
                    }
                    if(imgId == '3') {
                        LstArticle[0].Main_Image3__c = ImageURL;
                        LstArticle[0].Main_Alt_Tag_Image3__c = altTagImg;
                    }
                    if(imgId == '4') {
                        LstArticle[0].Main_Image4__c = ImageURL;
                        LstArticle[0].Main_Alt_Tag_Image4__c = altTagImg;
                    }
                    if(imgId == '5') {
                        LstArticle[0].Main_Image5__c = ImageURL;
                        LstArticle[0].Main_Alt_Tag_Image5__c = altTagImg;
                    }
                }
                if(VideoURL != null) {
                    LstArticle[0].Main_Video__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Main_Atachment__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment__c = altTagAttachment;
                }
            }
            if(sectionId == '1') {
                if(ImageURL != null) {
                    if(imgId == '0') {
                        LstArticle[0].Image1__c = ImageURL ;
                        LstArticle[0].Alt_Tag_Image1__c = altTagImg;
                    }
                    // Below is only to upload additional images
                    if(imgId == '1') {
                        LstArticle[0].Image1_1__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image1_1__c = altTagImg;
                    }
                    if(imgId == '2') {
                        LstArticle[0].Image1_2__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image1_2__c = altTagImg;
                    }
                    if(imgId == '3') {
                        LstArticle[0].Image1_3__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image1_3__c = altTagImg;
                    }
                    if(imgId == '4') {
                        LstArticle[0].Image1_4__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image1_4__c = altTagImg;
                    }
                    if(imgId == '5') {
                        LstArticle[0].Image1_5__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image1_5__c = altTagImg;
                    }
                }
                if(VideoURL != null) {
                    LstArticle[0].Video1__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment1__c = DocURL ;
                    LstArticle[0].Alt_Tag_Attachment1__c = altTagAttachment;
                }
            }
            if(sectionId == '2') {
                if(ImageURL != null) {
                    if(imgId == '0') {
                        LstArticle[0].Image2__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image2__c = altTagImg;
                    }
                    // Below is only to upload additional images
                    if(imgId == '1') {
                        LstArticle[0].Image2_1__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image2_1__c = altTagImg;
                    }
                    if(imgId == '2') {
                        LstArticle[0].Image2_2__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image2_2__c = altTagImg;
                    }
                    if(imgId == '3') {
                        LstArticle[0].Image2_3__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image2_3__c = altTagImg;
                    }
                    if(imgId == '4') {
                        LstArticle[0].Image2_4__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image2_4__c = altTagImg;
                    }
                    if(imgId == '5') {
                        LstArticle[0].Image2_5__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image2_5__c = altTagImg;
                    }
                }
                if(VideoURL != null) {
                    LstArticle[0].Video2__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment2__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment2__c = altTagAttachment;
                }
            }
            if(sectionId == '3') {
                if(ImageURL != null) {
                    if(imgId == '0') {
                        LstArticle[0].Image3__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image3__c = altTagImg;
                    }
                    // Below is only to upload additional images
                    if(imgId == '1') {
                        LstArticle[0].Image3_1__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image3_1__c = altTagImg;
                    }
                    if(imgId == '2') {
                        LstArticle[0].Image3_2__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image3_2__c = altTagImg;
                    }
                    if(imgId == '3') {
                        LstArticle[0].Image3_3__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image3_3__c = altTagImg;
                    }
                    if(imgId == '4') {
                        LstArticle[0].Image3_4__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image3_4__c = altTagImg;
                    }
                    if(imgId == '5') {
                        LstArticle[0].Image3_5__c = ImageURL;
                        LstArticle[0].Alt_Tag_Image3_5__c = altTagImg;
                    }
                }
                if(VideoURL != null) {
                    LstArticle[0].Video3__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment3__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment3__c = altTagAttachment;
                }
            }
            if(sectionId == '4') {
                if(ImageURL != null) {
                    LstArticle[0].Image4__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image4__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video4__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment4__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment4__c = altTagAttachment;
                }
            }
            if(sectionId == '5') {
                if(ImageURL != null) {
                    LstArticle[0].Image5__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image5__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video5__c = VideoURL;
                }
                if(DocURl != null) {
                    LstArticle[0].Attachment5__c = DocUrl;
                    LstArticle[0].Alt_Tag_Attachment5__c = altTagAttachment;
                }
            }
            if(sectionId == '6') {
                if(ImageURL != null) {
                    LstArticle[0].Image6__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image6__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video6__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment6__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment6__c = altTagAttachment;
                }
            }
            if(sectionId == '7') {
                if(ImageURL != null) {
                    LstArticle[0].Image7__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image7__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video7__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment7__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment7__c = altTagAttachment;
                }
            }
            if(sectionId == '8') {
                if(ImageURL != null) {
                    LstArticle[0].Image8__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image8__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video8__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment8__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment8__c = altTagAttachment;
                }
            }
            if(sectionId == '9') {
                if(ImageURL != null) {
                    LstArticle[0].Image9__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image9__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video9__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment9__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment9__c = altTagAttachment;
                }
            }
            if(sectionId == '10') {
                if(ImageURL != null) {
                    LstArticle[0].Image10__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image10__c = altTagImg;
                }
                if(VideoUrl != null) {
                    LstArticle[0].Video10__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment10__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment10__c = altTagAttachment;
                }
            }
            if(sectionId == '11') {
                if(ImageURL != null) {
                    LstArticle[0].Image11__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image11__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video11__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment11__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment11__c = altTagAttachment;
                }
            }   
            if(sectionId == '12') {
                if(ImageURL != null) {
                    LstArticle[0].Image12__c=ImageURL;
                    LstArticle[0].Alt_Tag_Image12__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video12__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment12__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment12__c = altTagAttachment;
                }
            }
            if(sectionId == '13') {
                if(ImageURL != null) {
                    LstArticle[0].Image13__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image13__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video13__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment13__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment13__c = altTagAttachment;
                }
            }
            if(sectionId == '14') {
                if(ImageURL != null) {
                    LstArticle[0].Image14__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image14__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video14__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment14__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment14__c = altTagAttachment;
                }
            }
            if(sectionId == '15') {
                if(ImageURL != null) {
                    LstArticle[0].Image15__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image15__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video15__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment15__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment15__c = altTagAttachment;
                }
            }
            if(sectionId == '16') {
                if(ImageURL != null) {
                    LstArticle[0].Image16__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image16__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video16__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment16__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment16__c = altTagAttachment;
                }
            }
            if(sectionId == '17') {
                if(ImageURL != null) {
                    LstArticle[0].Image17__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image17__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video17__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment17__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment17__c = altTagAttachment;
                }
            }
            if(sectionId == '18') {
                if(ImageURL != null) {
                    LstArticle[0].Image18__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image18__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video18__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment18__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment18__c = altTagAttachment;
                }
            }
            if(sectionId == '19') {
                if(ImageURL != null) {
                    LstArticle[0].Image19__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image19__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video19__c = VideoURL;
                }
                if(DocURL != null) {
                    LstArticle[0].Attachment19__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment19__c = altTagAttachment;
                }
            }
            if(sectionId == '20') {
                if(ImageURL != null) {
                    LstArticle[0].Image20__c = ImageURL;
                    LstArticle[0].Alt_Tag_Image20__c = altTagImg;
                }
                if(VideoURL != null) {
                    LstArticle[0].Video20__c = VideoURL;
                }
                if(DocURl != null) {
                    LstArticle[0].Attachment20__c = DocURL;
                    LstArticle[0].Alt_Tag_Attachment20__c = altTagAttachment;
                }
            }
            
            System.debug(LstArticle[0]);
            Update LstArticle[0];
            
        } catch(Exception e) {
            System.debug('>>> Line - ' + e.getLineNumber());
            System.debug('>>>Error msg - ' + e.getMessage());
            throw new AuraHandledException('Error occured - ' + e.getLineNumber() + ' - ' + e.getMessage() + ' - Please contact your system administrator');
        }
    }
    
    @AuraEnabled
    public Static void RemoveImage(String knowledgeId, String sectionId, String imgId) {
        try {
            LIst<Knowledge_Article__kav> LstArticle = [SELECT Title, KnowledgeArticleId, MasterVersionId, Id, ArticleNumber,
                                                       Main_Image__c, Main_Image1__c, Main_Image2__c, Main_Image3__c, Main_Image4__c, Main_Image5__c,
                                                       Image1__c, Image1_1__c, Image1_2__c, Image1_3__c, Image1_4__c, Image1_5__c,
                                                       Image2__c, Image2_1__c, Image2_2__c, Image2_3__c, Image2_4__c, Image2_5__c,
                                                       Image3__c, Image3_1__c, Image3_2__c, Image3_3__c, Image3_4__c, Image3_5__c,
                                                       Image4__c, Image5__c, Image6__c, Image7__c, Image8__c, Image9__c, Image10__c,
                                                       Image11__c, Image12__c, Image13__c, Image14__c, Image15__c, Image16__c,
                                                       Image17__c, Image18__c, Image19__c, Image20__c
                                                       FROM Knowledge_Article__kav
                                                       WHERE Id=: knowledgeId
                                                      ];
            String imageURL;
            if(sectionId == '0') {
                if(imgId == '0') {
                    imageURL = LstArticle[0].Main_Image__c;
                    LstArticle[0].Main_Image__c = null;
                }
                if(imgId == '1') {
                    imageURL = LstArticle[0].Main_Image1__c;
                    LstArticle[0].Main_Image1__c = null;
                }
                if(imgId == '2') {
                    imageURL = LstArticle[0].Main_Image2__c;
                    LstArticle[0].Main_Image2__c=NUll;
                }
                if(imgId == '3') {
                    imageURL = LstArticle[0].Main_Image3__c;
                    LstArticle[0].Main_Image3__c=NUll;
                }
                if(imgId == '4') {
                    imageURL = LstArticle[0].Main_Image4__c;
                    LstArticle[0].Main_Image4__c=NUll;
                }
                if(imgId == '5') {
                    imageURL = LstArticle[0].Main_Image4__c;
                    LstArticle[0].Main_Image5__c=NUll;
                }
            }
            if(sectionId == '1') {
                if(imgId == '0') {
                    imageURl = LstArticle[0].Image1__c;
                    LstArticle[0].Image1__c = null;
                }
                if(imgId == '1') {
                    imageURL = LstArticle[0].Image1_1__c;
                    LstArticle[0].Image1_1__c = null;
                }
                if(imgId == '2') {
                    imageURL = LstArticle[0].Image1_2__c;
                    LstArticle[0].Image1_2__c = null;
                }
                if(imgId == '3') {
                    imageURL = LstArticle[0].Image1_3__c;
                    LstArticle[0].Image1_3__c = null;
                }
                if(imgId == '4') {
                    imageURL = LstArticle[0].Image1_4__c;
                    LstArticle[0].Image1_4__c = null;
                }
                if(imgId == '5') {
                    imageURL = LstArticle[0].Image1_5__c;
                    LstArticle[0].Image1_5__c = null;
                }
            }
            if(sectionId == '2') {
                if(imgId == '0') {
                    imageURl = LstArticle[0].Image2__c;
                    LstArticle[0].Image2__c = null;
                }
                if(imgId == '1'){
                    imageURL = LstArticle[0].Image2_1__c;
                    LstArticle[0].Image2_1__c = null;
                }
                if(imgId == '2'){
                    imageURL = LstArticle[0].Image2_2__c;
                    LstArticle[0].Image2_2__c = null;
                }
                if(imgId == '3'){
                    imageURL = LstArticle[0].Image2_3__c;
                    LstArticle[0].Image2_3__c = null;
                }
                if(imgId == '4'){
                    imageURL = LstArticle[0].Image2_4__c;
                    LstArticle[0].Image2_4__c = null;
                }
                if(imgId == '5'){
                    imageURL = LstArticle[0].Image2_5__c;
                    LstArticle[0].Image2_5__c = null;
                }
            }
            if(sectionId == '3') {
                if(imgId == '0') {
                    imageURl = LstArticle[0].Image3__c;
                    LstArticle[0].Image3__c = null;
                }
                if(imgId == '1'){
                    imageURL = LstArticle[0].Image3_1__c;
                    LstArticle[0].Image3_1__c = null;
                }
                if(imgId == '2'){
                    imageURL = LstArticle[0].Image3_2__c;
                    LstArticle[0].Image3_2__c = null;
                }
                if(imgId == '3'){
                    imageURL = LstArticle[0].Image3_3__c;
                    LstArticle[0].Image3_3__c = null;
                }
                if(imgId == '4'){
                    imageURL = LstArticle[0].Image3_4__c;
                    LstArticle[0].Image3_4__c = null;
                }
                if(imgId == '5'){
                    imageURL = LstArticle[0].Image3_5__c;
                    LstArticle[0].Image3_5__c = null;
                }
            }
            if(sectionId == '4') {
                imageURl = LstArticle[0].Image4__c;
                LstArticle[0].Image4__c = null;
            }
            if(sectionId == '5') {
                imageURl = LstArticle[0].Image5__c;
                LstArticle[0].Image5__c = null;
            }
            if(sectionId == '6') {
                imageURl = LstArticle[0].Image6__c;
                LstArticle[0].Image6__c = null;
            }
            if(sectionId == '7') {   
                imageURl = LstArticle[0].Image7__c;
                LstArticle[0].Image7__c = null;
            }
            if(sectionId == '8') {
                imageURl = LstArticle[0].Image8__c;
                LstArticle[0].Image8__c = null;
            }
            if(sectionId == '9') {
                imageURl = LstArticle[0].Image9__c;
                LstArticle[0].Image9__c = null;
            }
            if(sectionId == '10') {
                imageURl = LstArticle[0].Image10__c;
                LstArticle[0].Image10__c = null;
            }
            if(sectionId == '11') {
                imageURl = LstArticle[0].Image11__c;
                LstArticle[0].Image11__c = null;
            }
            if(sectionId == '12') {
                imageURl = LstArticle[0].Image12__c;
                LstArticle[0].Image12__c = null;
            }
            if(sectionId == '13') {
                imageURl = LstArticle[0].Image13__c;
                LstArticle[0].Image13__c = null;
            }
            if(sectionId == '14') {
                imageURl = LstArticle[0].Image14__c;
                LstArticle[0].Image14__c = null;
            }
            if(sectionId == '15') {
                imageURl = LstArticle[0].Image15__c;
                LstArticle[0].Image15__c = null;
            }
            if(sectionId == '16') {
                imageURl = LstArticle[0].Image16__c;
                LstArticle[0].Image16__c = null;
            }
            if(sectionId == '17') {
                imageURl = LstArticle[0].Image17__c;
                LstArticle[0].Image17__c = null;
            }
            if(sectionId == '18') {   
                imageURl = LstArticle[0].Image18__c;
                LstArticle[0].Image18__c = null;
            }
            if(sectionId == '19') {
                imageURl = LstArticle[0].Image19__c;
                LstArticle[0].Image19__c = null;
            }
            if(sectionId == '20') {
                imageURl = LstArticle[0].Image20__c;
                LstArticle[0].Image20__c = null;
            }

            if(imageURL != null) {
                imageURL = imageURL.right(18);
                List<ContentDocument> LstDoc = [SELECT Id FROM ContentDocument WHERE Id =:imageURL];
                delete LstDoc;
            }

            List<ContentDocument> LstFiles  = [SELECT Id FROM ContentDocument WHERE OwnerId=:Userinfo.getUserId() AND (Title LIKE 'MW_%')];
            if(LstFiles.size() > 0 && !(LstFiles.IsEmpty())) {
                delete LstFiles;
            }

            Update LstArticle;

        } catch(Exception e) {
            throw new AuraHandledException('Error occured - ' + e.getLineNumber() + ' - ' + e.getMessage() + ' - Please contact your system administrator');
        }
    }
    
    @AuraEnabled
    public Static void RemoveVideo(String knowledgeId, String sectionId) {
        try {
            List<Knowledge_Article__kav> LstArticle = [SELECT Title, KnowledgeArticleId, MasterVersionId, Id, ArticleNumber,
                                                       Main_Video__c, Video1__c, Video2__c, Video3__c, Video4__c, Video5__c,
                                                       Video6__c, Video7__c, Video8__c, Video9__c, Video10__c, Video11__c,
                                                       Video12__c, Video13__c, Video14__c, Video15__c, Video16__c,
                                                       Video17__c, Video18__c, Video19__c, Video20__c
                                                       FROM Knowledge_Article__kav WHERE Id =:knowledgeId
                                                      ];
            String VideoURL;
            if(VideoURL != null) {
                VideoURL = VideoURl.right(18);
                List<ContentDocument> LstDoc = [SELECT Id FROM ContentDocument WHERE Id=:VideoURL];
                delete LstDoc;
            }
            
            List<ContentDocument> LstFiles  = [SELECT Id FROM ContentDocument WHERE OwnerId=:Userinfo.getUserId() AND (Title LIKE 'MW_%')];
            if(LstFiles.size()>0 && !(LstFiles.IsEmpty())) {
                delete LstFiles;
            }
            
            if(sectionId == '0') {
                VideoURL = LstArticle[0].Main_Video__c;
                LstArticle[0].Main_Video__c = null;
                
            }
            if(sectionId == '1') {
                VideoURL = LstArticle[0].Video1__c;
                LstArticle[0].Video1__c = null;
            }
            if(sectionId == '2') {
                VideoURL = LstArticle[0].Video2__c;
                LstArticle[0].Video2__c = null;
            }
            if(sectionId == '3') {
                VideoURL = LstArticle[0].Video3__c;
                LstArticle[0].Video3__c = null;
            }
            if(sectionId == '4') {
                VideoURL = LstArticle[0].Video4__c;
                LstArticle[0].Video4__c = null;
            }
            if(sectionId == '5') {
                VideoURL = LstArticle[0].Video5__c;
                LstArticle[0].Video5__c = null;
            }
            if(sectionId == '6') {
                VideoURL = LstArticle[0].Video6__c;
                LstArticle[0].Video6__c = null;
            }
            if(sectionId == '7') {
                VideoURL = LstArticle[0].Video7__c;
                LstArticle[0].Video7__c = null;
            }
            if(sectionId == '8') {
                VideoURL = LstArticle[0].Video8__c;
                LstArticle[0].Video8__c = null;
            }
            if(sectionId == '9') {
                VideoURL = LstArticle[0].Video9__c;
                LstArticle[0].Video9__c = null;
            }
            if(sectionId == '10') {
                VideoURL = LstArticle[0].Video10__c;
                LstArticle[0].Video10__c = null;
            }
            if(sectionId=='11') {
                VideoURL = LstArticle[0].Video11__c;
                LstArticle[0].Video11__c = null;
            }
            if(sectionId == '12') {
                VideoURL = LstArticle[0].Video12__c;
                LstArticle[0].Video12__c = null;
            }
            if(sectionId == '13') {
                VideoURL = LstArticle[0].Video13__c;
                LstArticle[0].Video13__c = null;
            }
            if(sectionId == '14') {
                VideoURL = LstArticle[0].Video14__c;
                LstArticle[0].Video14__c = null;
            }
            if(sectionId == '15') {
                VideoURL = LstArticle[0].Video15__c;
                LstArticle[0].Video15__c = null;
            }
            if(sectionId == '16') {
                VideoURL = LstArticle[0].Video16__c;
                LstArticle[0].Video16__c = null;
            }
            if(sectionId == '17') {
                VideoURL = LstArticle[0].Video17__c;
                LstArticle[0].Video17__c = null;
            }
            if(sectionId == '18') {
                VideoURL = LstArticle[0].Video18__c;
                LstArticle[0].Video18__c = null;
            }
            if(sectionId == '19') {
                VideoURL = LstArticle[0].Video19__c;
                LstArticle[0].Video19__c = null;
            }
            if(sectionId == '20') {
                VideoURL = LstArticle[0].Video20__c;
                LstArticle[0].Video20__c = null;
            }
            
            Update LstArticle;
            
        } catch(Exception e) {
            throw new AuraHandledException('Error occured - ' + e.getLineNumber() + ' - ' + e.getMessage() + ' - Please contact your system administrator');
        }
    }
    
    @AuraEnabled
    public Static void RemoveAttchment(String knowledgeId, String sectionId) {
        try {
            List<Knowledge_Article__kav> LstArticle = [SELECT Title, KnowledgeArticleId, MasterVersionId, Id, ArticleNumber,
                                                       Attachment1__c, Attachment2__c, Attachment3__c, Attachment4__c, Attachment5__c,
                                                       Attachment6__c, Attachment7__c, Attachment8__c, Attachment9__c, Attachment10__c,
                                                       Attachment11__c, Attachment12__c, Attachment13__c, Attachment14__c, Attachment15__c,
                                                       Attachment16__c, Attachment17__c, Attachment18__c, Attachment19__c, Attachment20__c,
                                                       Main_Image__c, Main_Video__c, Main_Atachment__c
                                                       FROM Knowledge_Article__kav WHERE Id =:knowledgeId
                                                      ];
            String attchmentURL;
            
            if(attchmentURL != null) {
                attchmentURL = attchmentURL.right(22);
                attchmentURL = attchmentURL.remove('.pdf');
                List<ContentDocument> LstDoc = [SELECT Id FROM ContentDocument WHERE Id =:attchmentURL];
                delete LstDoc;
            }
            
            List<ContentDocument> LstFiles  = [SELECT Id FROM ContentDocument WHERE OwnerId =:Userinfo.getUserId() AND (Title LIKE 'MW_%')];
            if(LstFiles.size()>0 && !(LstFiles.IsEmpty())) {
                delete LstFiles;
            }
            
            if(sectionId == '0') {
                attchmentURL = LstArticle[0].Main_Atachment__c;
                LstArticle[0].Main_Atachment__c = null;
            }
            if(sectionId == '1') {
                attchmentURL = LstArticle[0].Attachment1__c;
                LstArticle[0].Attachment1__c = null;
            }
            if(sectionId == '2') {
                attchmentURL = LstArticle[0].Attachment2__c;
                LstArticle[0].Attachment2__c = null;
            }
            if(sectionId == '3') {
                attchmentURL = LstArticle[0].Attachment3__c;
                LstArticle[0].Attachment3__c = null;
            }
            if(sectionId == '4') {
                attchmentURL = LstArticle[0].Attachment4__c;
                LstArticle[0].Attachment4__c = null;
            }
            if(sectionId == '5') {
                attchmentURL = LstArticle[0].Attachment5__c;
                LstArticle[0].Attachment5__c = null;
            }
            if(sectionId == '6') {
                attchmentURL = LstArticle[0].Attachment6__c;
                LstArticle[0].Attachment6__c = null;
            }
            if(sectionId == '7') {
                attchmentURL = LstArticle[0].Attachment7__c;
                LstArticle[0].Attachment7__c = null;
            }
            if(sectionId == '8') {
                attchmentURL = LstArticle[0].Attachment8__c;
                LstArticle[0].Attachment8__c = null;
            }
            if(sectionId == '9') {
                attchmentURL = LstArticle[0].Attachment9__c;
                LstArticle[0].Attachment9__c = null;
            }
            if(sectionId == '10') {
                attchmentURL = LstArticle[0].Attachment10__c;
                LstArticle[0].Attachment10__c = null;
            }
            if(sectionId == '11') {
                attchmentURL = LstArticle[0].Attachment11__c;
                LstArticle[0].Attachment11__c = null;
            }
            if(sectionId == '12') {
                attchmentURL = LstArticle[0].Attachment12__c;
                LstArticle[0].Attachment12__c = null;
            }
            if(sectionId == '13') {
                attchmentURL = LstArticle[0].Attachment13__c;
                LstArticle[0].Attachment13__c = null;
            }
            if(sectionId == '14') {
                attchmentURL = LstArticle[0].Attachment14__c;
                LstArticle[0].Attachment14__c = null;
            }
            if(sectionId == '15') {
                attchmentURL = LstArticle[0].Attachment15__c;
                LstArticle[0].Attachment15__c = null;
            }
            if(sectionId == '16') {
                attchmentURL = LstArticle[0].Attachment16__c;
                LstArticle[0].Attachment16__c = null;
            }
            if(sectionId == '17') {
                attchmentURL = LstArticle[0].Attachment17__c;
                LstArticle[0].Attachment17__c = null;
            }
            if(sectionId == '18') {
                attchmentURL = LstArticle[0].Attachment18__c;
                LstArticle[0].Attachment18__c = null;
            }
            if(sectionId == '19') {
                attchmentURL = LstArticle[0].Attachment19__c;
                LstArticle[0].Attachment19__c = null;
            }
            if(sectionId == '20') {
                attchmentURL = LstArticle[0].Attachment20__c;
                LstArticle[0].Attachment20__c = null;
            }
            
            Update LstArticle;
            
        } catch(Exception e) {
            throw new AuraHandledException('Error occured - ' + e.getLineNumber() + ' - ' + e.getMessage() + ' - Please contact your system administrator');
        }
    }
    
    public Static String loginIntegrationUser(String username, String password){
        System.debug('>> In loginIntegrationUser ');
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
    
    @AuraEnabled  
    public static String UpdateContentTitle(String documentId, String title) {  
        ContentDocument cd = [SELECT Id, Title FROM ContentDocument WHERE Id = :documentId];
        cd.Title = title;
        try {  
            update cd;
            return 'successful';
        }  
        catch(DMLException e) {  
            system.debug('Exception has occurred! >> ' + e.getMessage());
        }
        return 'failed';
    }  
    
}