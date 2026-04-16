/**
@Classname:      B2C_KM_XMLGenerationSimple
@Description:    This class is written to generate XML in a queueable class for each loacle of an article.
@Author:      Piyush Sharma - December 10, 2021.
@Modified:      Piyush Sharma - May 06, 2022. US1948303:- Added Related Aticle Logic
@Modified:      Nandan S - July 07, 2023. US-2595784:- Removed Unnecessary debug statements to improve the performance.
@Modified:          Nithin Vemula - Sept 18, 2024, (US-3373288) - Added logic to Dynamically add Data Categories to XML.
@Modified:          Nithin Vemula - May 30, 2025, Prod fix for the 201-SOQL error.
@Modified:      Nithin Vemula - June 24, 2025, Added null check for dcLabelList & dcMap
**/
public without sharing class B2C_KM_XMLGenerationSimple {
    public void GenerateXML(Knowledge_Article__kav kav, Locale__c loc, Map<String,Set<String>> MapofDGandArticle, Map<ID,Knowledge_Article__KAV> mapofmasterasticle, map<string,B2C_Article_Category_Ranking__c> articleCategoryMap, map<string,B2C_Issue_Type_Ranking__c> IssueTypeMap, Map<Id, List<Knowledge_Article__DataCategorySelection>> dcMap, Map<String, B2C_Data_Category__c> apiNameToCategory, Map<Id, B2C_Data_Category__c> idToCategory) {
        // XML generation logic
        String localeTrack ;
        String articleNumTrack ;
        String articleIdTrack ;
        String ctnList;
        String onlineShop = 'Online Shop';
        List<String> locale = new List<String>();
        List<Document> LstDocumenttoInsert = new List<Document>();
        List<AEM_Article_Publication_Check__c> lstarticlePubCheckList = new List<AEM_Article_Publication_Check__c>();
        
        Set<String> DataCategoryName = new Set<String>();
        DataCategoryName  = MapofDGandArticle.get(kav.MasterVersionId);
        //Added by Nithin Vemula
        //Fetching Knowledge article Data Categories based on parentId and storing the DC names in dcLabelList.
        Set<String> finalDCPathList = new Set<String>();
        List<String> dcLabelList = new List<String>();
        List<B2C_Data_Category__c> dcSetupList = new List<B2C_Data_Category__c>();
        List<Knowledge_Article__DataCategorySelection> dataCategoryList = new List<Knowledge_Article__DataCategorySelection>();
        if(!dcMap.isEmpty()){
             dataCategoryList = dcMap.get(kav.MasterVersionId);                                                                  
        }
        List<String> dcCatList = new List<String>();
        if(kav.B2C_Data_Categories__c !=null){
            for(String st : kav.B2C_Data_Categories__c.split(';')){
                dcCatList.add(st.trim());
            }
        }
        if(!dcCatList.isEmpty()){
            for(String st : dcCatList){
                if(idToCategory!=null && idToCategory.containsKey(st)){
                    dcSetupList.add(idToCategory.get(st));
                }
            }
        }
        
        if(!dataCategoryList.isEmpty() && dataCategoryList.size()>0){
            for(Knowledge_Article__DataCategorySelection dc : dataCategoryList){
                if(dc.DataCategoryName == 'All'){
                    dcLabelList.add(dc.DataCategoryGroupName);
                }
                else{
                    dcLabelList.add(dc.DataCategoryName);
                }
            }
        }
        //Adding existing legacy data categories into dcSetupList
        if(!dcLabelList.isEmpty()){
            for(String st: dcLabelList){
                if(apiNameToCategory!=null && apiNameToCategory.containsKey(st)){
                    dcSetupList.add(apiNameToCategory.get(st));
                }
            }
        }
       if(!dcSetupList.isEmpty() && dcSetupList.size()>0){
            for(B2C_Data_Category__c dc: dcSetupList){
                if(dc.B2C_KM_XML_Path__c  != null){
                    finalDCPathList.add(dc.B2C_KM_XML_Path__c );
                }
            }
        }
         System.debug('finalDCPathList --> '+finalDCPathList);
       //END of changes done by Nithin Vemula

        String LstofMasterProdCTNs=Null; 
        if(DataCategoryName != Null) {
            if(kav.Language == loc.SFDC_Language_Id__c
               && (DataCategoryName.contains(loc.DC_Level_1__c)
                   || DataCategoryName.contains(loc.DC_Level_2__c)
                   || DataCategoryName.contains(loc.DC_Level_3__c)
                   || DataCategoryName.contains(loc.DC_Level_4__c))) {
                       List<String> IssueTypeSPlit = new List<String>();
                       String IssueType = kav.Issue_Type__c;
                       String lastModifiedDate = '';
                       if(IssueType != Null) {
                           IssueTypeSPlit = IssueType.split(';');
                       }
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
                       String strLastModifiedDate = kav.B2C_KM_Custom_LastModifiedDate__c != null && kav.B2C_KM_Custom_LastModifiedDate__c != '' ? kav.B2C_KM_Custom_LastModifiedDate__c : (kav.LastModifiedDate).format('dd MMMMM yyyy');
                       xmlW.writeAttribute(null,null,'lastModified', strLastModifiedDate);
                       xmlW.writeAttribute(null,null,'status','APPROVED');
                       xmlW.writeAttribute(null,null,'sourceRefLocale',kav.KnowledgeArticleId);
                       if(kav.MasterVersionId != Null && kav.IsMasterLanguage == False) {
                           xmlW.writeAttribute(null,null,'sourceRefMaster',kav.MasterVersionId );
                       } else {
                           xmlW.writeAttribute(null,null,'sourceRefMaster','' );
                       }
                       xmlW.writeAttribute(null,null,'bodyContainsMarkdown','true' );
                       if(kav.Article_Ranking__c!= Null) {
                           xmlW.writeAttribute(null,null,'rank',kav.Article_Ranking__c);
                       } else {
                           xmlW.writeAttribute(null,null,'rank','');
                       }
                       Knowledge_Article__KAV masterarticle1 = mapofmasterasticle.get(kav.KnowledgeArticleID); 
                       if(kav.Article_Category__c!= Null) {
                           if(masterarticle1 != null) {
                               if(articleCategoryMap.containsKey(masterarticle1.Article_Category__c)) {
                                   string articleCategorycode = articleCategoryMap.get(masterarticle1.Article_Category__c).Article_Category_Code__c;
                                   xmlW.writeAttribute(null,null,'type',articleCategorycode);
                               } else {
                                   xmlW.writeAttribute(null,null,'type','');
                               }
                           }  else {
                               xmlW.writeAttribute(null,null,'type','');
                           }                   
                       } else {
                           xmlW.writeAttribute(null,null,'type','');
                       }
                       xmlW.writeAttribute(null,null,'sourceSystem','XC_SFDC');
                       xmlW.writeAttribute(null,null,'sourceOrganization','PHILIPS');
                       xmlW.writeStartElement(null,'Assets',null);//Assets Tag Start
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber);
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Main_Image__c!= Null) {
                           xmlW.writeComment(kav.Main_Image__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset Image Main Section Ends
                       //Main Image1 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber);
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','002');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Main_Alt_Tag_Image1__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Main_Alt_Tag_Image1__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Main_Image1__c!= Null) {
                           xmlW.writeComment(kav.Main_Image1__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset Image Main1 Section Ends
                       //Main Image2 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber);
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','003');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Main_Alt_Tag_Image2__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Main_Alt_Tag_Image2__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Main_Image2__c!= Null) {
                           xmlW.writeComment(kav.Main_Image2__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset Image Main2 Section Ends
                       //Main Image3 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber);
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','004');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Main_Alt_Tag_Image3__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Main_Alt_Tag_Image3__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Main_Image3__c!= Null) {
                           xmlW.writeComment(kav.Main_Image3__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset Image Main3 Section Ends
                       //Main Image4 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber);
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','005');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Main_Alt_Tag_Image4__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Main_Alt_Tag_Image4__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Main_Image4__c!= Null) {
                           xmlW.writeComment(kav.Main_Image4__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset Image Main4 Section Ends
                       //Main Image5 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber);
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','006');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Main_Alt_Tag_Image5__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Main_Alt_Tag_Image5__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Main_Image5__c!= Null) {
                           xmlW.writeComment(kav.Main_Image5__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset Image Main5 Section Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber);
                       xmlW.writeAttribute(null,null,'description','Section Video');                                              
                       xmlW.writeAttribute(null,null,'number','001');  
                       xmlW.writeAttribute(null,null,'type','FAV'); 
                       xmlW.writeAttribute(null,null,'locale','global');  
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));            
                       if(kav.Main_Video__c!= Null) {
                           xmlW.writeComment(kav.Main_Video__c);
                       }                                                
                       xmlW.writeEndElement(); //Asset Video Main Section Ends
                       //Asset - Youtube Video Main Section -start
                       if(Label.B2C_KM_EnableYoutubeFields == 'True') {
                           xmlW.writeStartElement(null,'Asset',null);
                           xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber);
                           xmlW.writeAttribute(null,null,'description','Section Youtube Video');                                              
                           xmlW.writeAttribute(null,null,'number','001');  
                           xmlW.writeAttribute(null,null,'type','FAV'); 
                           xmlW.writeAttribute(null,null,'locale','global');  
                           xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));            
                           if(kav.YouTube_Video_Main__c!= Null) {
                               xmlW.writeComment(kav.YouTube_Video_Main__c);
                           }                                                
                           xmlW.writeEndElement(); 
                       }
                       //Asset - Youtube Video Main Section -End
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber);
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Main_Atachment__c!= Null) {
                           xmlW.writeComment(kav.Main_Atachment__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset Attachment Main Section Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_12');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image1__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image1__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image1__c!= Null) {
                           xmlW.writeComment(kav.Image1__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset1 Image Ends
                       //Section1 Image1 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_12');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','002');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image1_1__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image1_1__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image1_1__c!= Null) {
                           xmlW.writeComment(kav.Image1_1__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section1 Image1 Ends
                       //Section1 Image2 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_12');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','003');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image1_2__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image1_2__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image1_2__c!= Null) {
                           xmlW.writeComment(kav.Image1_2__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section1 Image2 Ends
                       //Section1 Image3 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_12');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','004');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image1_3__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image1_3__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image1_3__c!= Null) {
                           xmlW.writeComment(kav.Image1_3__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section1 Image3 Ends
                       //Section1 Image4 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_12');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','005');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image1_4__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image1_4__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image1_4__c!= Null) {
                           xmlW.writeComment(kav.Image1_4__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section1 Image4 Ends
                       //Section1 Image5 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_12');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','006');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image1_5__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image1_5__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image1_5__c!= Null) {
                           xmlW.writeComment(kav.Image1_5__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section1 Image5 Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_12');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                
                       if(kav.Video1__c!= Null) {
                           xmlW.writeComment(kav.Video1__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset1 Video Ends
                       //Asset - Youtube Video Section 1 -start
                       if(Label.B2C_KM_EnableYoutubeFields == 'True') {
                           xmlW.writeStartElement(null,'Asset',null);
                           xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_12');
                           xmlW.writeAttribute(null,null,'description','Section Youtube Video');
                           xmlW.writeAttribute(null,null,'type','FAV');                                
                           xmlW.writeAttribute(null,null,'number','001');
                           xmlW.writeAttribute(null,null,'locale','global'); 
                           xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));             
                           if(kav.YouTube_Video1__c!= Null) {
                               xmlW.writeComment(kav.YouTube_Video1__c);
                           }                                                
                           xmlW.writeEndElement(); 
                       }
                       //Asset - Youtube Video Section 1 -End
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_12');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment1__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment1__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment1__c!= Null) {
                           xmlW.writeComment(kav.Attachment1__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset1 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI'); 
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                               
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image2__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image2__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image2__c!= Null) {
                           xmlW.writeComment(kav.Image2__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset2 Image Ends
                       //Section2 Image1 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','002');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image2_1__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image2_1__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image2_1__c!= Null) {
                           xmlW.writeComment(kav.Image2_1__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section2 Image1 Ends
                       //Section2 Image2 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','003');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image2_2__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image2_2__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image2_2__c!= Null) {
                           xmlW.writeComment(kav.Image2_2__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section2 Image2 Ends
                       //Section2 Image3 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','004');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image2_3__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image2_3__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image2_3__c!= Null) {
                           xmlW.writeComment(kav.Image2_3__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section2 Image3 Ends
                       //Section2 Image4 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','005');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image2_4__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image2_4__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image2_4__c!= Null) {
                           xmlW.writeComment(kav.Image2_4__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section2 Image4 Ends
                       //Section2 Image5 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','006');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image2_5__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image2_5__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image2_5__c!= Null) {
                           xmlW.writeComment(kav.Image2_5__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section2 Image5 Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV'); 
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                            
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video2__c!= Null) {
                           xmlW.writeComment(kav.Video2__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset2 Video Ends
                       //Asset - Youtube Video Section 2 -start
                       if(Label.B2C_KM_EnableYoutubeFields == 'True') {
                           xmlW.writeStartElement(null,'Asset',null);
                           xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                           xmlW.writeAttribute(null,null,'description','Section Youtube Video');
                           xmlW.writeAttribute(null,null,'type','FAV'); 
                           xmlW.writeAttribute(null,null,'locale','global'); 
                           xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                            
                           xmlW.writeAttribute(null,null,'number','001');                             
                           if(kav.YouTube_Video2__c!= Null) {
                               xmlW.writeComment(kav.YouTube_Video2__c);
                           }                                                
                           xmlW.writeEndElement(); 
                       }
                       //Asset - Youtube Video Section 2 -End
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment2__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment2__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment2__c!= Null) {
                           xmlW.writeComment(kav.Attachment2__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset2 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI'); 
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image3__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image3__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image3__c!= Null) {
                           xmlW.writeComment(kav.Image3__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset3 Image Ends
                       //Section3 Image1 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','002');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image3_1__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image3_1__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image3_1__c!= Null) {
                           xmlW.writeComment(kav.Image3_1__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section3 Image1 Ends
                       //Section3 Image2 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','003');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image3_2__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image3_2__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image3_2__c!= Null) {
                           xmlW.writeComment(kav.Image3_2__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section3 Image2 Ends
                       //Section3 Image3 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','004');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image3_3__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image3_3__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image3_3__c!= Null) {
                           xmlW.writeComment(kav.Image3_3__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section3 Image3 Ends
                       //Section3 Image4 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','005');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image3_4__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image3_4__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image3_4__c!= Null) {
                           xmlW.writeComment(kav.Image3_4__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section3 Image4 Ends
                       //Section3 Image5 starts
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                       xmlW.writeAttribute(null,null,'description','Section Image');                                                 
                       xmlW.writeAttribute(null,null,'number','006');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Image3_5__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image3_5__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image3_5__c!= Null) {
                           xmlW.writeComment(kav.Image3_5__c);
                       }                                                  
                       xmlW.writeEndElement(); //Section3 Image5 Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV'); 
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                               
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video3__c!= Null) {
                           xmlW.writeComment(kav.Video3__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset3 Video Ends
                       //Asset - Youtube Video Section 3 -start
                       if(Label.B2C_KM_EnableYoutubeFields == 'True') {
                           xmlW.writeStartElement(null,'Asset',null);
                           xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                           xmlW.writeAttribute(null,null,'description','Section Youtube Video');
                           xmlW.writeAttribute(null,null,'type','FAV'); 
                           xmlW.writeAttribute(null,null,'locale','global');
                           xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                               
                           xmlW.writeAttribute(null,null,'number','001');                             
                           if(kav.YouTube_Video3__c!= Null) {
                               xmlW.writeComment(kav.YouTube_Video3__c);
                           }                                                
                           xmlW.writeEndElement(); 
                       }
                       //Asset - Youtube Video Section 3 -End
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment3__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment3__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment3__c!= Null) {
                           xmlW.writeComment(kav.Attachment3__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset3 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_15');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI'); 
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                               
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image4__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image4__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image4__c!= Null) {
                           xmlW.writeComment(kav.Image4__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset4 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_15');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV'); 
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                             
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video4__c!= Null) {
                           xmlW.writeComment(kav.Video4__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset4 Video Ends
                       //Asset - Youtube Video Section 4 -start
                       if(Label.B2C_KM_EnableYoutubeFields == 'True') {
                           xmlW.writeStartElement(null,'Asset',null);
                           xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_15');
                           xmlW.writeAttribute(null,null,'description','Section Youtube Video');
                           xmlW.writeAttribute(null,null,'type','FAV'); 
                           xmlW.writeAttribute(null,null,'locale','global'); 
                           xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                             
                           xmlW.writeAttribute(null,null,'number','001');                                  
                           if(kav.YouTube_Video4__c!= Null) {
                               xmlW.writeComment(kav.YouTube_Video4__c);
                           }                                                
                           xmlW.writeEndElement(); 
                       }
                       //Asset - Youtube Video Section 4 -End
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_15');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment4__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment4__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment4__c!= Null) {
                           xmlW.writeComment(kav.Attachment4__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset4 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_16');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI');  
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                             
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image5__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image5__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image5__c!= Null) {
                           xmlW.writeComment(kav.Image5__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset5 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_16');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV'); 
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video5__c!= Null) {
                           xmlW.writeComment(kav.Video5__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset5 Video Ends                           
                       //Asset - Youtube Video Section 5 -start
                       if(Label.B2C_KM_EnableYoutubeFields == 'True') {
                           xmlW.writeStartElement(null,'Asset',null);
                           xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_16');
                           xmlW.writeAttribute(null,null,'description','Section Youtube Video');
                           xmlW.writeAttribute(null,null,'type','FAV'); 
                           xmlW.writeAttribute(null,null,'locale','global'); 
                           xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                           xmlW.writeAttribute(null,null,'number','001');                                   
                           if(kav.YouTube_Video5__c!= Null) {
                               xmlW.writeComment(kav.YouTube_Video5__c);
                           }                                                
                           xmlW.writeEndElement(); 
                       }
                       //Asset - Youtube Video Section 5 -End
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_16');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment5__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment5__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment5__c!= Null) {
                           xmlW.writeComment(kav.Attachment5__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset5 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_17');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI'); 
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                               
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image6__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image6__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image6__c!= Null) {
                           xmlW.writeComment(kav.Image6__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset6 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_17');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video6__c!= Null) {
                           xmlW.writeComment(kav.Video6__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset6 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_17');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment6__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment6__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment6__c!= Null) {
                           xmlW.writeComment(kav.Attachment6__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset6 Attachment End
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_18');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI');  
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image7__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image7__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image7__c!= Null) {
                           xmlW.writeComment(kav.Image7__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset7 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_18');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video7__c!= Null) {
                           xmlW.writeComment(kav.Video7__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset7 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_18');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment7__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment7__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment7__c!= Null) {
                           xmlW.writeComment(kav.Attachment7__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset7 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_19');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI');  
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image8__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image8__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image8__c!= Null) {
                           xmlW.writeComment(kav.Image8__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset8 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_19');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');  
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                            
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video8__c!= Null) {
                           xmlW.writeComment(kav.Video8__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset8 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_19');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment8__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment8__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment8__c!= Null) {
                           xmlW.writeComment(kav.Attachment8__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset8 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_20');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI'); 
                       xmlW.writeAttribute(null,null,'locale','global');  
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                             
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image9__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image9__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image9__c!= Null) {
                           xmlW.writeComment(kav.Image9__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset9 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_20');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video9__c!= Null) {
                           xmlW.writeComment(kav.Video9__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset9 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_20');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment9__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment9__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment9__c!= Null) {
                           xmlW.writeComment(kav.Attachment9__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset9 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_21');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI');   
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                            
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image10__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image10__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image10__c!= Null) {
                           xmlW.writeComment(kav.Image10__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset10 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_21');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video10__c!= Null) {
                           xmlW.writeComment(kav.Video10__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset10 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_21');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment10__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment10__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment10__c!= Null) {
                           xmlW.writeComment(kav.Attachment10__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset10 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_22');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI'); 
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                               
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image11__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image11__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image11__c!= Null) {
                           xmlW.writeComment(kav.Image11__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset11 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_22');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video11__c!= Null) {
                           xmlW.writeComment(kav.Video11__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset11 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_22');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment11__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment11__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment11__c!= Null) {
                           xmlW.writeComment(kav.Attachment11__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset11 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_23');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI'); 
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image12__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image12__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image12__c!= Null) {
                           xmlW.writeComment(kav.Image12__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset12 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_23');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video12__c!= Null) {
                           xmlW.writeComment(kav.Video12__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset12 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_23');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment12__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment12__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment12__c!= Null) {
                           xmlW.writeComment(kav.Attachment12__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset12 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_24');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                               
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image13__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image13__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image13__c!= Null) {
                           xmlW.writeComment(kav.Image13__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset13 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_24');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV'); 
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                  
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video13__c!= Null) {
                           xmlW.writeComment(kav.Video13__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset13 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_24');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment13__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment13__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment13__c!= Null) {
                           xmlW.writeComment(kav.Attachment13__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset13 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_25');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                                
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image14__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image14__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image14__c!= Null) {
                           xmlW.writeComment(kav.Image14__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset14 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_25');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video14__c!= Null) {
                           xmlW.writeComment(kav.Video14__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset14 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_25');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment14__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment14__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment14__c!= Null) {
                           xmlW.writeComment(kav.Attachment14__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset14 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_26');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global');  
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                             
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image15__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image15__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image15__c!= Null) {
                           xmlW.writeComment(kav.Image15__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset15 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_26');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV'); 
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                             
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video15__c!= Null) {
                           xmlW.writeComment(kav.Video15__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset15 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_26');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment15__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment15__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment15__c!= Null) {
                           xmlW.writeComment(kav.Attachment15__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset15 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_27');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI');  
                       xmlW.writeAttribute(null,null,'locale','global');  
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                            
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image16__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image16__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image16__c!= Null) {
                           xmlW.writeComment(kav.Image16__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset16 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_27');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV'); 
                       xmlW.writeAttribute(null,null,'locale','global');  
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                            
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video16__c!= Null) {
                           xmlW.writeComment(kav.Video16__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset16 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_27');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment16__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment16__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment16__c!= Null) {
                           xmlW.writeComment(kav.Attachment16__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset16 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_28');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI');
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image17__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image17__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image17__c!= Null) {
                           xmlW.writeComment(kav.Image17__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset17 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_28');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video17__c!= Null) {
                           xmlW.writeComment(kav.Video17__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset17 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_28');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment17__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment17__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment17__c!= Null) {
                           xmlW.writeComment(kav.Attachment17__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset17 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_29');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI'); 
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image18__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image18__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image18__c!= Null) {
                           xmlW.writeComment(kav.Image18__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset18 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_29');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV'); 
                       xmlW.writeAttribute(null,null,'locale','global');  
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                            
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video18__c!= Null) {
                           xmlW.writeComment(kav.Video18__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset18 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_29');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment18__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment18__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment18__c!= Null) {
                           xmlW.writeComment(kav.Attachment18__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset18 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_30');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI'); 
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                              
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image19__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image19__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image19__c!= Null) {
                           xmlW.writeComment(kav.Image19__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset19 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_30');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                               
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video19__c!= Null) {
                           xmlW.writeComment(kav.Video19__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset19 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_30');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment19__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment19__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment19__c!= Null) {
                           xmlW.writeComment(kav.Attachment19__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset19 Attachment Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_31');
                       xmlW.writeAttribute(null,null,'description','Section Image');
                       xmlW.writeAttribute(null,null,'type','FAI'); 
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                             
                       xmlW.writeAttribute(null,null,'number','001');
                       if(kav.Alt_Tag_Image20__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Image20__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Image20__c!= Null) {
                           xmlW.writeComment(kav.Image20__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset20 Image Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_31');
                       xmlW.writeAttribute(null,null,'description','Section Video');
                       xmlW.writeAttribute(null,null,'type','FAV');  
                       xmlW.writeAttribute(null,null,'locale','global'); 
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));                           
                       xmlW.writeAttribute(null,null,'number','001');                 
                       if(kav.Video20__c!= Null) {
                           xmlW.writeComment(kav.Video20__c);
                       }                                                 
                       xmlW.writeEndElement(); //Asset20 Video Ends
                       xmlW.writeStartElement(null,'Asset',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_31');
                       xmlW.writeAttribute(null,null,'description','Section Attachment');
                       xmlW.writeAttribute(null,null,'extension','pdf');                                
                       xmlW.writeAttribute(null,null,'number','001');
                       xmlW.writeAttribute(null,null,'type','FAD');
                       xmlW.writeAttribute(null,null,'locale','global');
                       xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.LastModifiedDate)));
                       if(kav.Alt_Tag_Attachment20__c!= Null) {
                           xmlW.writeAttribute(null,null,'caption',kav.Alt_Tag_Attachment20__c);
                       } else {
                           xmlW.writeAttribute(null,null,'caption','');
                       }           
                       if(kav.Attachment20__c!= Null) {
                           xmlW.writeComment(kav.Attachment20__c);
                       }                                                  
                       xmlW.writeEndElement(); //Asset20 Attachment Ends
                       xmlW.writeEndElement(); //Assets Tag End                 
                       Knowledge_Article__KAV masterarticle = mapofmasterasticle.get(kav.KnowledgeArticleID); 
                       xmlW.writeStartElement(null,'ArticleCategory',null);
                       if(articleCategoryMap != null) { 
                           if(articleCategoryMap.containsKey(masterarticle.Article_Category__c)){
                               xmlW.writeAttribute(null,null,'code',articleCategoryMap.get(masterarticle.Article_Category__c).Article_Category_Code__c);
                               string articleCategoryrank = articleCategoryMap.get(masterarticle.Article_Category__c).Article_Category_Ranking__c;
                               if(articleCategoryrank != Null) {
                                   xmlW.writeAttribute(null,null,'rank',articleCategoryrank);
                               }
                           }
                       }
                       
                       if(kav.Article_Category__c!= Null)
                       {
                           xmlW.writeComment(kav.Article_Category__c);
                       }
                       xmlW.writeEndElement(); //Article Category Tag End
                       
                       
                       xmlW.writeStartElement(null,'IssueTypes',null);
                       
                       for(String s: IssueTypeSplit)
                       {
                           String keys = s+kav.Language;
                           xmlW.writeStartElement(null,'IssueType',null);
                           if(IssueTypeMap.get(keys)!=Null) {
                               xmlW.writeAttribute(null,null,'code',IssueTypeMap.get(keys).Issue_Type_Code__c);
                               if(IssueTypeMap.containsKey(keys)) {
                                   String IssueTyperank = IssueTypeMap.get(keys).Issue_Type_Ranking__c;
                                   if(IssueTyperank != Null) {
                                       xmlW.writeAttribute(null,null,'rank',IssueTyperank);
                                   }
                               }
                           }
                           if(s.contains('&')) {
                               s= s.replaceAll('&','and');
                               xmlW.writeComment(s);
                           } else {
                               xmlW.writeComment(s);
                           }
                           xmlW.writeEndElement(); //Issue Type Tag End
                       } 
                       xmlW.writeEndElement(); //Issue Types Tag End
                       
                       //Added By Nithin Vemula for data categories
                       xmlW.writeStartElement(null,'DataCategories',null); //DataCategories start
                       if(!finalDCPathList.isEmpty() && finalDCPathList.size()>0){
                            for(String path : finalDCPathList){
                                xmlW.writeStartElement(null,'DataCategory',null);
                                xmlW.writeComment(path);
                                xmlW.writeEndElement();
                            }
                       }
                       xmlW.writeEndElement(); //DataCategories Tag End
                       
                       //Product Assignment
                       B2C_KM_ArticleProductContext classalias = new B2C_KM_ArticleProductContext();
                       locale=classalias.ProductContext(loc.Loacle_Id__c,kav.All_CTN_Information__c);
                       system.debug('Product Context is-->'+locale);
                       xmlW.writeStartElement(null,'ProductRefs',null);
                       xmlW.writeStartElement(null,'ProductReference',null);
                       xmlW.writeAttribute(null,null,'ProductReferenceType','PRODUCT');
                       ctnList = '';
                       if(locale!=Null && kav.Article_category__c != onlineShop) {
                           if(kav.Article_category__c == onlineShop) { //added
                               xmlW.writeStartElement(null,'CTN',null);
                               xmlW.writeEndElement();
                           } else{
                               for(String s: locale) {
                                   xmlW.writeStartElement(null,'CTN',null);
                                   xmlW.writeComment(s);
                                   xmlW.writeEndElement();
                                   if(ctnList!=null && ctnList!='') {
                                       ctnList = ctnList + ',' + s;
                                   } else {
                                       ctnList = '' + s;
                                   }
                               }
                           }
                       } else {
                           xmlW.writeStartElement(null,'CTN',null);
                           xmlW.writeEndElement();
                       }
                       xmlW.writeEndElement();
                       xmlW.writeStartElement(null,'ProductReference',null);
                       xmlW.writeAttribute(null,null,'ProductReferenceType','CONTEXT');
                       xmlW.writeStartElement(null,'CTN',null);
                       if(locale.size() >0 ) {
                           if(Locale[0] != 'null') {
                               xmlW.writeComment(locale[0]);
                           } 
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();
                       //Added to display Financial Categorization values
                       xmlW.writeStartElement(null,'FinancialCategorization',null);
                       xmlW.writeStartElement(null,'BG',null);
                       if(kav.Business_Group_Code__c!= Null) {
                           xmlW.writeComment(kav.Business_Group_Code__c);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeStartElement(null,'BU',null);
                       if(kav.Business_Unit_Code__c!= Null) {
                           xmlW.writeComment(kav.Business_Unit_Code__c);
                       } 
                       xmlW.writeEndElement();
                       xmlW.writeStartElement(null,'MAG',null);
                       if(kav.Main_Article_Group_Code__c!= Null) {
                           xmlW.writeComment(kav.Main_Article_Group_Code__c);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();
                       xmlW.writeStartElement(null,'ArticleTitle',null);
                       String Title0='';
                       if(kav.Title!=Null) {
                           Title0=kav.Title;
                           Title0 = Title0.replaceAll('&','&amp;');
                           Title0 = Title0.replaceAll('"','&quot;');
                           Title0 = Title0.replaceAll('\'','&apos;');
                           Title0 = Title0.replaceAll('<','&lt;');
                           Title0 = Title0.replaceAll('>','&gt;');
                       }
                       Knowledge_Article__KAV masterarticletitle = mapofmasterasticle.get(kav.KnowledgeArticleID);
                       if(masterarticletitle != null) {
                           xmlW.writeAttribute(null,null,'referenceTitle',masterarticletitle.Title);
                       }
                       xmlW.writeComment(Title0 );
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'ArticleBody',null);
                       if(kav.Body0__c!= Null)
                       {
                           String Body0 = '';
                           Body0 = kav.Body0__c;
                           Body0 = Body0.replaceAll('&','&amp;');
                           Body0 = Body0.replaceAll('"','&quot;');
                           Body0 = Body0.replaceAll('\'','&apos;');
                           Body0 = Body0.replaceAll('<','&lt;');
                           Body0 = Body0.replaceAll('>','&gt;');
                           xmlW.writeComment(Body0);
                       }
                       xmlW.writeEndElement(); //ArticleBody Ends
                       //Main Body Rich Text starts
                       xmlW.writeStartElement(null,'ArticleBodyRT',null);
                       if(kav.Main_Body__c!= Null)
                       {
                           String Body0 = '';
                           Body0 = kav.Main_Body__c;
                           Body0 = Body0.replaceAll('&','&amp;');
                           Body0 = Body0.replaceAll('"','&quot;');
                           Body0 = Body0.replaceAll('\'','&apos;');
                           Body0 = Body0.replaceAll('<','&lt;');
                           Body0 = Body0.replaceAll('>','&gt;');
                           xmlW.writeComment(Body0);
                       }
                       xmlW.writeEndElement(); //ArticleBody Ends
                       //Main body rich text ends
                       xmlW.writeStartElement(null,'ArticleSections',null);
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_12');
                       xmlW.writeAttribute(null,null,'rank','1');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title1__c!= Null)
                       {
                           String Title1 = '';
                           Title1 = kav.Title1__c;
                           Title1 = Title1.replaceAll('&','&amp;');
                           Title1 = Title1.replaceAll('"','&quot;');
                           Title1 = Title1.replaceAll('\'','&apos;');
                           Title1 = Title1.replaceAll('<','&lt;');
                           Title1 = Title1.replaceAll('>','&gt;');
                           xmlW.writeComment(Title1);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body1__c!= Null && kav.Title1__c!= Null)
                       {
                           String Body1 = '';
                           Body1 = kav.Body1__c;
                           Body1 = Body1.replaceAll('&','&amp;');
                           Body1 = Body1.replaceAll('"','&quot;');
                           Body1 = Body1.replaceAll('\'','&apos;');
                           Body1 = Body1.replaceAll('<','&lt;');
                           Body1 = Body1.replaceAll('>','&gt;');
                           xmlW.writeComment(Body1);
                       }
                       xmlW.writeEndElement(); 
                       //Body 1 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich1__c!= Null && kav.Title1__c!= Null)
                       {
                           String Body1 = '';
                           Body1 = kav.BodyRich1__c;
                           Body1 = Body1.replaceAll('&','&amp;');
                           Body1 = Body1.replaceAll('"','&quot;');
                           Body1 = Body1.replaceAll('\'','&apos;');
                           Body1 = Body1.replaceAll('<','&lt;');
                           Body1 = Body1.replaceAll('>','&gt;');
                           xmlW.writeComment(Body1);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement(); //Section1 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                       xmlW.writeAttribute(null,null,'rank','2');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title2__c!= Null)
                       {
                           String Title2 = '';
                           Title2 = kav.Title2__c;
                           Title2 = Title2.replaceAll('&','&amp;');
                           Title2 = Title2.replaceAll('"','&quot;');
                           Title2 = Title2.replaceAll('\'','&apos;');
                           Title2 = Title2.replaceAll('<','&lt;');
                           Title2 = Title2.replaceAll('>','&gt;');
                           xmlW.writeComment(Title2);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body2__c!= Null && kav.Title2__c!= Null)
                       {
                           String Body2 = '';
                           Body2 = kav.Body2__c;
                           Body2 = Body2.replaceAll('&','&amp;');
                           Body2 = Body2.replaceAll('"','&quot;');
                           Body2 = Body2.replaceAll('\'','&apos;');
                           Body2 = Body2.replaceAll('<','&lt;');
                           Body2 = Body2.replaceAll('>','&gt;');
                           xmlW.writeComment(Body2);
                       }
                       xmlW.writeEndElement();
                       //Body 2 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich2__c!= Null && kav.Title2__c!= Null)
                       {
                           String Body2 = '';
                           Body2 = kav.BodyRich2__c;
                           Body2 = Body2.replaceAll('&','&amp;');
                           Body2 = Body2.replaceAll('"','&quot;');
                           Body2 = Body2.replaceAll('\'','&apos;');
                           Body2 = Body2.replaceAll('<','&lt;');
                           Body2 = Body2.replaceAll('>','&gt;');
                           xmlW.writeComment(Body2);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeEndElement();//Section2 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                       xmlW.writeAttribute(null,null,'rank','3');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title3__c!= Null)
                       {
                           String Title3 ='';
                           Title3 = kav.Title3__c;
                           Title3 = Title3.replaceAll('&','&amp;');
                           Title3 = Title3.replaceAll('"','&quot;');
                           Title3 = Title3.replaceAll('\'','&apos;');
                           Title3 = Title3.replaceAll('<','&lt;');
                           Title3 = Title3.replaceAll('>','&gt;');
                           xmlW.writeComment(Title3);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body3__c!= Null && kav.Title3__c!= Null)
                       {
                           String Body3 ='';
                           Body3 = kav.Body3__c;
                           Body3 = Body3.replaceAll('&','&amp;');
                           Body3 = Body3.replaceAll('"','&quot;');
                           Body3 = Body3.replaceAll('\'','&apos;');
                           Body3 = Body3.replaceAll('<','&lt;');
                           Body3 = Body3.replaceAll('>','&gt;');
                           xmlW.writeComment(Body3);
                       }
                       xmlW.writeEndElement();
                       //Body 3 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich3__c!= Null && kav.Title3__c!= Null)
                       {
                           String Body3 = '';
                           Body3 = kav.BodyRich3__c;
                           Body3 = Body3.replaceAll('&','&amp;');
                           Body3 = Body3.replaceAll('"','&quot;');
                           Body3 = Body3.replaceAll('\'','&apos;');
                           Body3 = Body3.replaceAll('<','&lt;');
                           Body3 = Body3.replaceAll('>','&gt;');
                           xmlW.writeComment(Body3);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeEndElement();//Section3 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_15');
                       xmlW.writeAttribute(null,null,'rank','4');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title4__c!= Null)
                       {
                           String Title4 ='';
                           Title4 = kav.Title4__c;
                           Title4 = Title4.replaceAll('&','&amp;');
                           Title4 = Title4.replaceAll('"','&quot;');
                           Title4 = Title4.replaceAll('\'','&apos;');
                           Title4 = Title4.replaceAll('<','&lt;');
                           Title4 = Title4.replaceAll('>','&gt;');
                           xmlW.writeComment(Title4);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body4__c!= Null && kav.Title4__c!= Null)
                       {
                           String Body4 ='';
                           Body4 = kav.Body4__c;                               
                           Body4 = Body4.replaceAll('&','&amp;');
                           Body4 = Body4.replaceAll('"','&quot;');
                           Body4 = Body4.replaceAll('\'','&apos;');
                           Body4 = Body4.replaceAll('<','&lt;');
                           Body4 = Body4.replaceAll('>','&gt;');
                           xmlW.writeComment(Body4);
                       }
                       xmlW.writeEndElement();
                       //Body 4 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich4__c!= Null && kav.Title4__c!= Null)
                       {
                           String Body4 = '';
                           Body4 = kav.BodyRich4__c;
                           Body4 = Body4.replaceAll('&','&amp;');
                           Body4 = Body4.replaceAll('"','&quot;');
                           Body4 = Body4.replaceAll('\'','&apos;');
                           Body4 = Body4.replaceAll('<','&lt;');
                           Body4 = Body4.replaceAll('>','&gt;');
                           xmlW.writeComment(Body4);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeEndElement();//Section4 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_16');
                       xmlW.writeAttribute(null,null,'rank','5');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title5__c!= Null)
                       {
                           String Title5 ='';
                           Title5 = kav.Title5__c;                     
                           Title5 = Title5.replaceAll('&','&amp;');
                           Title5 = Title5.replaceAll('"','&quot;');
                           Title5 = Title5.replaceAll('\'','&apos;');
                           Title5 = Title5.replaceAll('<','&lt;');
                           Title5 = Title5.replaceAll('>','&gt;');
                           xmlW.writeComment(Title5);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body5__c!= Null && kav.Title5__c!= Null)
                       {
                           String Body5 = '';
                           Body5 = kav.Body5__c;
                           Body5= Body5.replaceAll('&','&amp;');
                           Body5= Body5.replaceAll('"','&quot;');
                           Body5= Body5.replaceAll('\'','&apos;');
                           Body5= Body5.replaceAll('<','&lt;');
                           Body5= Body5.replaceAll('>','&gt;');
                           xmlW.writeComment(Body5);
                           
                       }
                       xmlW.writeEndElement();                           
                       //Body 5 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich5__c!= Null && kav.Title5__c!= Null)
                       {
                           String Body5 = '';
                           Body5 = kav.BodyRich5__c;
                           Body5 = Body5.replaceAll('&','&amp;');
                           Body5 = Body5.replaceAll('"','&quot;');
                           Body5 = Body5.replaceAll('\'','&apos;');
                           Body5 = Body5.replaceAll('<','&lt;');
                           Body5 = Body5.replaceAll('>','&gt;');
                           xmlW.writeComment(Body5);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeEndElement();//Section5 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_17');
                       xmlW.writeAttribute(null,null,'rank','6');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title6__c!= Null)
                       {
                           String Title6 = '';
                           Title6 = kav.Title6__c;
                           Title6= Title6.replaceAll('&','&amp;');
                           Title6= Title6.replaceAll('"','&quot;');
                           Title6= Title6.replaceAll('\'','&apos;');
                           Title6= Title6.replaceAll('<','&lt;');
                           Title6= Title6.replaceAll('>','&gt;');
                           xmlW.writeComment(Title6);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body6__c!= Null && kav.Title6__c!= Null)
                       {
                           String Body6 = '';
                           Body6 = kav.Body6__c;
                           Body6 = Body6.replaceAll('&','&amp;');
                           Body6 = Body6.replaceAll('"','&quot;');
                           Body6 = Body6.replaceAll('\'','&apos;');
                           Body6 = Body6.replaceAll('<','&lt;');
                           Body6 = Body6.replaceAll('>','&gt;');
                           xmlW.writeComment(Body6);
                       }
                       xmlW.writeEndElement();
                       //Body 6 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich6__c!= Null && kav.Title6__c!= Null)
                       {
                           String Body6 = '';
                           Body6 = kav.BodyRich6__c;
                           Body6 = Body6.replaceAll('&','&amp;');
                           Body6 = Body6.replaceAll('"','&quot;');
                           Body6 = Body6.replaceAll('\'','&apos;');
                           Body6 = Body6.replaceAll('<','&lt;');
                           Body6 = Body6.replaceAll('>','&gt;');
                           xmlW.writeComment(Body6);
                       }
                       xmlW.writeEndElement(); 
                       //Body 6 Rich text ends 
                       xmlW.writeEndElement();//Section6 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_18');
                       xmlW.writeAttribute(null,null,'rank','7');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title7__c!= Null)
                       {
                           String Title7 = '';
                           Title7 = kav.Title7__c;
                           Title7 = Title7.replaceAll('&','&amp;');
                           Title7 = Title7.replaceAll('"','&quot;');
                           Title7 = Title7.replaceAll('\'','&apos;');
                           Title7 = Title7.replaceAll('<','&lt;');
                           Title7 = Title7.replaceAll('>','&gt;');
                           xmlW.writeComment(Title7);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body7__c!= Null && kav.Title7__c!= Null)
                       {
                           String Body7 = '';
                           Body7 = kav.Body7__c;
                           Body7= Body7.replaceAll('&','&amp;');
                           Body7= Body7.replaceAll('"','&quot;');
                           Body7= Body7.replaceAll('\'','&apos;');
                           Body7= Body7.replaceAll('<','&lt;');
                           Body7= Body7.replaceAll('>','&gt;');
                           xmlW.writeComment(Body7);
                       }
                       xmlW.writeEndElement();
                       //Body 7 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich7__c!= Null && kav.Title7__c!= Null)
                       {
                           String Body7 = '';
                           Body7 = kav.BodyRich7__c;
                           Body7 = Body7.replaceAll('&','&amp;');
                           Body7 = Body7.replaceAll('"','&quot;');
                           Body7 = Body7.replaceAll('\'','&apos;');
                           Body7 = Body7.replaceAll('<','&lt;');
                           Body7 = Body7.replaceAll('>','&gt;');
                           xmlW.writeComment(Body7);
                       }
                       xmlW.writeEndElement(); 
                       //Body 7 Rich text ends 
                       xmlW.writeEndElement();//Section7 End                           
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_19');
                       xmlW.writeAttribute(null,null,'rank','8');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title8__c!= Null)
                       {
                           String Title8 = '';
                           Title8 = kav.Title8__c;
                           Title8 = Title8.replaceAll('&','&amp;');
                           Title8 = Title8.replaceAll('"','&quot;');
                           Title8 = Title8.replaceAll('\'','&apos;');
                           Title8 = Title8.replaceAll('<','&lt;');
                           Title8 = Title8.replaceAll('>','&gt;');
                           xmlW.writeComment(Title8);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body8__c!= Null && kav.Title8__c!= Null)
                       {
                           String Body8 = '';
                           Body8 = kav.Body8__c;
                           Body8 = Body8.replaceAll('&','&amp;');
                           Body8 = Body8.replaceAll('"','&quot;');
                           Body8 = Body8.replaceAll('\'','&apos;');
                           Body8 = Body8.replaceAll('<','&lt;');
                           Body8 = Body8.replaceAll('>','&gt;');
                           xmlW.writeComment(Body8);
                       }
                       xmlW.writeEndElement();
                       //Body 8 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich8__c!= Null && kav.Title8__c!= Null)
                       {
                           String Body8 = '';
                           Body8 = kav.BodyRich8__c;
                           Body8 = Body8.replaceAll('&','&amp;');
                           Body8 = Body8.replaceAll('"','&quot;');
                           Body8 = Body8.replaceAll('\'','&apos;');
                           Body8 = Body8.replaceAll('<','&lt;');
                           Body8 = Body8.replaceAll('>','&gt;');
                           xmlW.writeComment(Body8);
                       }
                       xmlW.writeEndElement(); 
                       //Body 8 Rich text ends 
                       xmlW.writeEndElement();//Section8 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_20');
                       xmlW.writeAttribute(null,null,'rank','9');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title9__c!= Null)
                       {
                           String Title9 = '';
                           Title9 = kav.Title9__c;
                           Title9 = Title9.replaceAll('&','&amp;');
                           Title9 = Title9.replaceAll('"','&quot;');
                           Title9 = Title9.replaceAll('\'','&apos;');
                           Title9 = Title9.replaceAll('<','&lt;');
                           Title9 = Title9.replaceAll('>','&gt;');
                           xmlW.writeComment(Title9);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body9__c!= Null && kav.Title9__c!= Null)
                       {
                           String Body9 = '';
                           Body9 = kav.Body9__c;                   
                           Body9 = Body9.replaceAll('&','&amp;');
                           Body9 = Body9.replaceAll('"','&quot;');
                           Body9 = Body9.replaceAll('\'','&apos;');
                           Body9 = Body9.replaceAll('<','&lt;');
                           Body9 = Body9.replaceAll('>','&gt;');
                           xmlW.writeComment(Body9);
                       }
                       xmlW.writeEndElement();
                       //Body 9 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich9__c!= Null && kav.Title9__c!= Null)
                       {
                           String Body9 = '';
                           Body9 = kav.BodyRich9__c;
                           Body9 = Body9.replaceAll('&','&amp;');
                           Body9 = Body9.replaceAll('"','&quot;');
                           Body9 = Body9.replaceAll('\'','&apos;');
                           Body9 = Body9.replaceAll('<','&lt;');
                           Body9 = Body9.replaceAll('>','&gt;');
                           xmlW.writeComment(Body9);
                       }
                       xmlW.writeEndElement(); 
                       //Body 9 Rich text ends 
                       xmlW.writeEndElement();//Section9 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_21');
                       xmlW.writeAttribute(null,null,'rank','10');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title10__c!= Null)
                       {
                           String Title10 = '';
                           Title10 = kav.Title10__c;
                           Title10 = Title10.replaceAll('&','&amp;');
                           Title10 = Title10.replaceAll('"','&quot;');
                           Title10 = Title10.replaceAll('\'','&apos;');
                           Title10 = Title10.replaceAll('<','&lt;');
                           Title10 = Title10.replaceAll('>','&gt;');
                           xmlW.writeComment(Title10);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body10__c!= Null && kav.Title10__c!= Null)
                       {
                           String Body10 = '';
                           Body10 = kav.Body10__c;
                           Body10 = Body10.replaceAll('&','&amp;');
                           Body10 = Body10.replaceAll('"','&quot;');
                           Body10 = Body10.replaceAll('\'','&apos;');
                           Body10 = Body10.replaceAll('<','&lt;');
                           Body10 = Body10.replaceAll('>','&gt;');
                           xmlW.writeComment(Body10);
                       }
                       xmlW.writeEndElement();
                       //Body 10 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich10__c!= Null && kav.Title10__c!= Null)
                       {
                           String Body10 = '';
                           Body10 = kav.BodyRich10__c;
                           Body10 = Body10.replaceAll('&','&amp;');
                           Body10 = Body10.replaceAll('"','&quot;');
                           Body10 = Body10.replaceAll('\'','&apos;');
                           Body10 = Body10.replaceAll('<','&lt;');
                           Body10 = Body10.replaceAll('>','&gt;');
                           xmlW.writeComment(Body10);
                       }
                       xmlW.writeEndElement(); 
                       //Body 10 Rich text ends 
                       xmlW.writeEndElement();//Section10 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_22');
                       xmlW.writeAttribute(null,null,'rank','11');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title11__c!= Null)
                       {
                           String Title11 = '';
                           Title11 = kav.Title11__c;                 
                           Title11 = Title11.replaceAll('&','&amp;');
                           Title11 = Title11.replaceAll('"','&quot;');
                           Title11 = Title11.replaceAll('\'','&apos;');
                           Title11 = Title11.replaceAll('<','&lt;');
                           Title11 = Title11.replaceAll('>','&gt;');
                           xmlW.writeComment(Title11);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body11__c!= Null && kav.Title11__c!= Null)
                       {
                           String Body11 = '';
                           Body11 = kav.Body11__c;                    
                           Body11 = Body11.replaceAll('&','&amp;');
                           Body11 = Body11.replaceAll('"','&quot;');
                           Body11 = Body11.replaceAll('\'','&apos;');
                           Body11 = Body11.replaceAll('<','&lt;');
                           Body11 = Body11.replaceAll('>','&gt;');
                           xmlW.writeComment(Body11);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section11 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_23');
                       xmlW.writeAttribute(null,null,'rank','12');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title12__c!= Null)
                       {
                           String Title12 = '';
                           Title12 = kav.Title12__c;
                           Title12 = Title12.replaceAll('&','&amp;');
                           Title12 = Title12.replaceAll('"','&quot;');
                           Title12 = Title12.replaceAll('\'','&apos;');
                           Title12 = Title12.replaceAll('<','&lt;');
                           Title12 = Title12.replaceAll('>','&gt;');
                           xmlW.writeComment(Title12);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body12__c!= Null && kav.Title12__c!= Null)
                       {
                           String Body12 = '';
                           Body12 = kav.Body12__c;
                           Body12 = Body12.replaceAll('&','&amp;');
                           Body12 = Body12.replaceAll('"','&quot;');
                           Body12 = Body12.replaceAll('\'','&apos;');
                           Body12 = Body12.replaceAll('<','&lt;');
                           Body12 = Body12.replaceAll('>','&gt;');
                           xmlW.writeComment(Body12);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section12 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_24');
                       xmlW.writeAttribute(null,null,'rank','13');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title13__c!= Null)
                       {
                           String Title13 = '';
                           Title13 = kav.Title13__c;
                           Title13 = Title13.replaceAll('&','&amp;');
                           Title13 = Title13.replaceAll('"','&quot;');
                           Title13 = Title13.replaceAll('\'','&apos;');
                           Title13 = Title13.replaceAll('<','&lt;');
                           Title13 = Title13.replaceAll('>','&gt;');
                           xmlW.writeComment(Title13);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body13__c!= Null && kav.Title13__c!= Null)
                       {
                           String Body13 = '';
                           Body13 = kav.Body13__c;
                           Body13 = Body13.replaceAll('&','&amp;');
                           Body13 = Body13.replaceAll('"','&quot;');
                           Body13 = Body13.replaceAll('\'','&apos;');
                           Body13 = Body13.replaceAll('<','&lt;');
                           Body13 = Body13.replaceAll('>','&gt;');
                           xmlW.writeComment(Body13);                               
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section13 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_25');
                       xmlW.writeAttribute(null,null,'rank','14');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title14__c!= Null)
                       {
                           String Title14 = '';
                           Title14 = kav.Title14__c;
                           Title14 = Title14.replaceAll('&','&amp;');
                           Title14 = Title14.replaceAll('"','&quot;');
                           Title14 = Title14.replaceAll('\'','&apos;');
                           Title14 = Title14.replaceAll('<','&lt;');
                           Title14 = Title14.replaceAll('>','&gt;');
                           xmlW.writeComment(Title14);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body14__c!= Null && kav.Title14__c!= Null)
                       {
                           String Body14 = '';
                           Body14 = kav.Body14__c;
                           Body14 = Body14.replaceAll('&','&amp;');
                           Body14 = Body14.replaceAll('"','&quot;');
                           Body14 = Body14.replaceAll('\'','&apos;');
                           Body14 = Body14.replaceAll('<','&lt;');
                           Body14 = Body14.replaceAll('>','&gt;');
                           xmlW.writeComment(Body14);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section14 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_26');
                       xmlW.writeAttribute(null,null,'rank','15');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title15__c!= Null)
                       {
                           String Title15 = '';
                           Title15 = kav.Title15__c;
                           Title15 = Title15.replaceAll('&','&amp;');
                           Title15 = Title15.replaceAll('"','&quot;');
                           Title15 = Title15.replaceAll('\'','&apos;');
                           Title15 = Title15.replaceAll('<','&lt;');
                           Title15 = Title15.replaceAll('>','&gt;');
                           xmlW.writeComment(Title15);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body15__c!= Null && kav.Title15__c!= Null)
                       {
                           String Body15 = '';
                           Body15 = kav.Body15__c;
                           Body15 = Body15.replaceAll('&','&amp;');
                           Body15 = Body15.replaceAll('"','&quot;');
                           Body15 = Body15.replaceAll('\'','&apos;');
                           Body15 = Body15.replaceAll('<','&lt;');
                           Body15 = Body15.replaceAll('>','&gt;');
                           xmlW.writeComment(Body15);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section15 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_27');
                       xmlW.writeAttribute(null,null,'rank','16');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title16__c!= Null)
                       {
                           String Title16 = '';
                           Title16 = kav.Title16__c;
                           Title16 = Title16.replaceAll('&','&amp;');
                           Title16 = Title16.replaceAll('"','&quot;');
                           Title16 = Title16.replaceAll('\'','&apos;');
                           Title16 = Title16.replaceAll('<','&lt;');
                           Title16 = Title16.replaceAll('>','&gt;');
                           xmlW.writeComment(Title16);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body16__c!= Null && kav.Title16__c!= Null)
                       {
                           String Body16 = '';
                           Body16 = kav.Body16__c;
                           Body16 = Body16.replaceAll('&','&amp;');
                           Body16 = Body16.replaceAll('"','&quot;');
                           Body16 = Body16.replaceAll('\'','&apos;');
                           Body16 = Body16.replaceAll('<','&lt;');
                           Body16 = Body16.replaceAll('>','&gt;');
                           xmlW.writeComment(Body16);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section16 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_28');
                       xmlW.writeAttribute(null,null,'rank','17');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title17__c!= Null)
                       {
                           String Title17 = '';
                           Title17 = kav.Title17__c;
                           Title17 = Title17.replaceAll('&','&amp;');
                           Title17 = Title17.replaceAll('"','&quot;');
                           Title17 = Title17.replaceAll('\'','&apos;');
                           Title17 = Title17.replaceAll('<','&lt;');
                           Title17 = Title17.replaceAll('>','&gt;');
                           xmlW.writeComment(Title17);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body17__c!= Null && kav.Title17__c!= Null)
                       {
                           String Body17 = '';
                           Body17 = kav.Body17__c;
                           Body17 = Body17.replaceAll('&','&amp;');
                           Body17 = Body17.replaceAll('"','&quot;');
                           Body17 = Body17.replaceAll('\'','&apos;');
                           Body17 = Body17.replaceAll('<','&lt;');
                           Body17 = Body17.replaceAll('>','&gt;');
                           xmlW.writeComment(Body17);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section17 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_29');
                       xmlW.writeAttribute(null,null,'rank','18');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title18__c!= Null)
                       {
                           String Title18 = '';
                           Title18 = kav.Title18__c;
                           Title18 = Title18.replaceAll('&','&amp;');
                           Title18 = Title18.replaceAll('"','&quot;');
                           Title18 = Title18.replaceAll('\'','&apos;');
                           Title18 = Title18.replaceAll('<','&lt;');
                           Title18 = Title18.replaceAll('>','&gt;');
                           xmlW.writeComment(Title18);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body18__c!= Null && kav.Title18__c!= Null)
                       {
                           String Body18 = '';
                           Body18 = kav.Body18__c;
                           Body18 = Body18.replaceAll('&','&amp;');
                           Body18 = Body18.replaceAll('"','&quot;');
                           Body18 = Body18.replaceAll('\'','&apos;');
                           Body18 = Body18.replaceAll('<','&lt;');
                           Body18 = Body18.replaceAll('>','&gt;');
                           xmlW.writeComment(Body18);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section18 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_30');
                       xmlW.writeAttribute(null,null,'rank','19');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title19__c!= Null)
                       {
                           String Title19 = '';
                           Title19 = kav.Title19__c;      
                           Title19 = Title19.replaceAll('&','&amp;');
                           Title19 = Title19.replaceAll('"','&quot;');
                           Title19 = Title19.replaceAll('\'','&apos;');
                           Title19 = Title19.replaceAll('<','&lt;');
                           Title19 = Title19.replaceAll('>','&gt;');
                           xmlW.writeComment(Title19);
                           
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body19__c!= Null && kav.Title19__c!= Null)
                       {
                           String Body19 = '';
                           Body19 = kav.Body19__c;
                           Body19 = Body19.replaceAll('&','&amp;');
                           Body19 = Body19.replaceAll('"','&quot;');
                           Body19 = Body19.replaceAll('\'','&apos;');
                           Body19 = Body19.replaceAll('<','&lt;');
                           Body19 = Body19.replaceAll('>','&gt;');
                           xmlW.writeComment(Body19);
                           
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section19 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_31');
                       xmlW.writeAttribute(null,null,'rank','20');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title20__c!= Null)
                       {
                           String Title20 = '';
                           Title20 = kav.Title20__c;
                           Title20 = Title20.replaceAll('&','&amp;');
                           Title20 = Title20.replaceAll('"','&quot;');
                           Title20 = Title20.replaceAll('\'','&apos;');
                           Title20 = Title20.replaceAll('<','&lt;');
                           Title20 = Title20.replaceAll('>','&gt;');
                           xmlW.writeComment(Title20);
                           
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body20__c!= Null && kav.Title20__c!= Null)
                       {
                           String Body20 = '';
                           Body20 = kav.Body20__c;
                           Body20 = Body20.replaceAll('&','&amp;');
                           Body20 = Body20.replaceAll('"','&quot;');
                           Body20 = Body20.replaceAll('\'','&apos;');
                           Body20 = Body20.replaceAll('<','&lt;');
                           Body20 = Body20.replaceAll('>','&gt;');
                           xmlW.writeComment(Body20);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section20 End
                       xmlW.writeEndElement(); //ArticleSections End
                       
                       // US1948303 - Added Related Aticle Logic
                       Set<String> articleNumbers = new Set<String>();
                       if(kav.Related_Title_1__r.ArticleNumber != null) {
                           articleNumbers.add(kav.Related_Title_1__r.ArticleNumber);
                       }
                       if(kav.Related_Title_2__r.ArticleNumber != null) {
                           articleNumbers.add(kav.Related_Title_2__r.ArticleNumber);
                       }
                       if(kav.Related_Title_3__r.ArticleNumber != null) {
                           articleNumbers.add(kav.Related_Title_3__r.ArticleNumber);
                       }
                       if(kav.Related_Title_4__r.ArticleNumber != null) {
                           articleNumbers.add(kav.Related_Title_4__r.ArticleNumber);
                       }
                       if(kav.Related_Title_5__r.ArticleNumber != null) {
                           articleNumbers.add(kav.Related_Title_5__r.ArticleNumber);
                       }
                       
                       Map<String, String> urlByArticleNumber = new Map<String, String>();
                       Map<String, String> localTitleByArticleNumber = new Map<String, String>();
                       List<AEM_Article_Publication_Check__c> relatedPKBH = [SELECT Id, Article_Number__c, Article_URL__c, Status__c, B2C_KM_Local_Language_Title__c,
                                                                             Knowledge_Article__c, Locale__c, Publication_Date__c
                                                                             FROM AEM_Article_Publication_Check__c
                                                                             WHERE Publication_Date__c != null
                                                                             AND Article_Number__c =: articleNumbers
                                                                             AND Knowledge_Article__r.IsLatestVersion = true
                                                                             AND Locale__c =: localeTrack 
                                                                             ORDER BY CreatedDate DESC 
                                                                            ];
                       if(relatedPKBH != null) {
                           for(AEM_Article_Publication_Check__c pkbhRelated : relatedPKBH) {
                               if((urlByArticleNumber != null && urlByArticleNumber.containsKey(pkbhRelated.Article_Number__c) || pkbhRelated.Status__c == 'Archival')) {
                                   // do nothing
                               } else {
                                   urlByArticleNumber.put(pkbhRelated.Article_Number__c, 'https://' + pkbhRelated.Article_URL__c);
                                   String localTitle = pkbhRelated.B2C_KM_Local_Language_Title__c != null ? pkbhRelated.B2C_KM_Local_Language_Title__c : '';
                                   localTitleByArticleNumber.put(pkbhRelated.Article_Number__c, localTitle);
                               }
                           }
                       }
                       
                       // Check if we have related section Blank
                       if(kav.Related_Title_1__r.ArticleNumber != null || kav.Related_Title_2__r.ArticleNumber != null || kav.Related_Title_3__r.ArticleNumber != null || kav.Related_Title_4__r.ArticleNumber != null || kav.Related_Title_5__r.ArticleNumber != null) {
                       
                           xmlW.writeStartElement(null,'ArticleReferences',null);
                           
                           // Feed for related article link 1
                           if(urlByArticleNumber != null && kav.Related_Title_1__r.ArticleNumber != null && urlByArticleNumber.containsKey(kav.Related_Title_1__r.ArticleNumber)) {
                               xmlW.writeStartElement(null,'ArticleReference',null);
                               xmlW.writeAttribute(null,null,'description','References');
                               
                               if(kav.Related_Title_1__r.Article_Category__c!= Null) {
                                   if(articleCategoryMap.containsKey(kav.Related_Title_1__r.Article_Category__c)) {
                                       string relatedarticleCategorycode = articleCategoryMap.get(kav.Related_Title_1__r.Article_Category__c).Article_Category_Code__c;
                                       xmlW.writeAttribute(null,null,'type',relatedarticleCategorycode);
                                   } else {
                                       xmlW.writeAttribute(null,null,'type','');
                                   }                 
                               } else {
                                   xmlW.writeAttribute(null,null,'type','');
                               }
                               
                               xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.Related_Title_1__r.LastModifiedDate)));
                               xmlW.writeAttribute(null,null,'caption', localTitleByArticleNumber.get(kav.Related_Title_1__r.ArticleNumber));
                               xmlW.writeAttribute(null,null,'url', urlByArticleNumber.get(kav.Related_Title_1__r.ArticleNumber));
                               xmlW.writeComment(kav.Related_Title_1__r.ArticleNumber);
                               xmlW.writeEndElement(); 
                               
                           }
                           
                           // Feed for related article link 2
                           if(urlByArticleNumber != null && kav.Related_Title_2__r.ArticleNumber != null && kav.Related_Title_2__r.ArticleNumber != kav.Related_Title_1__r.ArticleNumber && urlByArticleNumber.containsKey(kav.Related_Title_2__r.ArticleNumber)) {
                               xmlW.writeStartElement(null,'ArticleReference',null);
                               xmlW.writeAttribute(null,null,'description','References');
                               
                               if(kav.Related_Title_2__r.Article_Category__c!= Null) {
                                   if(articleCategoryMap.containsKey(kav.Related_Title_2__r.Article_Category__c)) {
                                       string relatedarticleCategorycode = articleCategoryMap.get(kav.Related_Title_2__r.Article_Category__c).Article_Category_Code__c;
                                       xmlW.writeAttribute(null,null,'type',relatedarticleCategorycode);
                                   } else {
                                       xmlW.writeAttribute(null,null,'type','');
                                   }                 
                               } else {
                                   xmlW.writeAttribute(null,null,'type','');
                               }
                               
                               xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.Related_Title_2__r.LastModifiedDate)));
                               xmlW.writeAttribute(null,null,'caption', localTitleByArticleNumber.get(kav.Related_Title_2__r.ArticleNumber));
                               xmlW.writeAttribute(null,null,'url', urlByArticleNumber.get(kav.Related_Title_2__r.ArticleNumber));
                               xmlW.writeComment(kav.Related_Title_2__r.ArticleNumber);
                               xmlW.writeEndElement(); 
                           }
                           
                           // Feed for related article link 3
                           if(urlByArticleNumber != null && kav.Related_Title_3__r.ArticleNumber != null && kav.Related_Title_3__r.ArticleNumber != kav.Related_Title_2__r.ArticleNumber && kav.Related_Title_3__r.ArticleNumber != kav.Related_Title_1__r.ArticleNumber && urlByArticleNumber.containsKey(kav.Related_Title_3__r.ArticleNumber)) {
                               xmlW.writeStartElement(null,'ArticleReference',null);
                               xmlW.writeAttribute(null,null,'description','References');
                               
                               if(kav.Related_Title_3__r.Article_Category__c!= Null) {
                                   if(articleCategoryMap.containsKey(kav.Related_Title_3__r.Article_Category__c)) {
                                       string relatedarticleCategorycode = articleCategoryMap.get(kav.Related_Title_3__r.Article_Category__c).Article_Category_Code__c;
                                       xmlW.writeAttribute(null,null,'type',relatedarticleCategorycode);
                                   } else {
                                       xmlW.writeAttribute(null,null,'type','');
                                   }                 
                               } else {
                                   xmlW.writeAttribute(null,null,'type','');
                               }
                               
                               xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.Related_Title_3__r.LastModifiedDate)));
                               xmlW.writeAttribute(null,null,'caption', localTitleByArticleNumber.get(kav.Related_Title_3__r.ArticleNumber));
                               xmlW.writeAttribute(null,null,'url', urlByArticleNumber.get(kav.Related_Title_3__r.ArticleNumber));
                               xmlW.writeComment(kav.Related_Title_3__r.ArticleNumber);
                               xmlW.writeEndElement(); 
                           }
                           
                           // Feed for related article link 4
                           if(urlByArticleNumber != null && kav.Related_Title_4__r.ArticleNumber != null && kav.Related_Title_4__r.ArticleNumber != kav.Related_Title_3__r.ArticleNumber && kav.Related_Title_4__r.ArticleNumber != kav.Related_Title_2__r.ArticleNumber && kav.Related_Title_4__r.ArticleNumber != kav.Related_Title_1__r.ArticleNumber && urlByArticleNumber.containsKey(kav.Related_Title_4__r.ArticleNumber)) {
                               xmlW.writeStartElement(null,'ArticleReference',null);
                               xmlW.writeAttribute(null,null,'description','References');
                               
                               if(kav.Related_Title_4__r.Article_Category__c!= Null) {
                                   if(articleCategoryMap.containsKey(kav.Related_Title_4__r.Article_Category__c)) {
                                       string relatedarticleCategorycode = articleCategoryMap.get(kav.Related_Title_4__r.Article_Category__c).Article_Category_Code__c;
                                       xmlW.writeAttribute(null,null,'type',relatedarticleCategorycode);
                                   } else {
                                       xmlW.writeAttribute(null,null,'type','');
                                   }                  
                               } else {
                                   xmlW.writeAttribute(null,null,'type','');
                               }
                               
                               xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.Related_Title_4__r.LastModifiedDate)));
                               xmlW.writeAttribute(null,null,'caption', localTitleByArticleNumber.get(kav.Related_Title_4__r.ArticleNumber));
                               xmlW.writeAttribute(null,null,'url', urlByArticleNumber.get(kav.Related_Title_4__r.ArticleNumber));
                               xmlW.writeComment(kav.Related_Title_4__r.ArticleNumber);
                               xmlW.writeEndElement(); 
                           }
                           
                           // Feed for related article link 5
                           if(urlByArticleNumber != null && kav.Related_Title_5__r.ArticleNumber != null && kav.Related_Title_5__r.ArticleNumber != kav.Related_Title_4__r.ArticleNumber && kav.Related_Title_5__r.ArticleNumber != kav.Related_Title_3__r.ArticleNumber && kav.Related_Title_5__r.ArticleNumber != kav.Related_Title_2__r.ArticleNumber && kav.Related_Title_5__r.ArticleNumber != kav.Related_Title_1__r.ArticleNumber && urlByArticleNumber.containsKey(kav.Related_Title_5__r.ArticleNumber)) {
                               xmlW.writeStartElement(null,'ArticleReference',null);
                               xmlW.writeAttribute(null,null,'description','References');
                               
                               if(kav.Related_Title_5__r.Article_Category__c!= Null) {
                                   if(articleCategoryMap.containsKey(kav.Related_Title_5__r.Article_Category__c)) {
                                       string relatedarticleCategorycode = articleCategoryMap.get(kav.Related_Title_5__r.Article_Category__c).Article_Category_Code__c;
                                       xmlW.writeAttribute(null,null,'type',relatedarticleCategorycode);
                                   } else {
                                       xmlW.writeAttribute(null,null,'type','');
                                   }                 
                               } else {
                                   xmlW.writeAttribute(null,null,'type','');
                               }
                               
                               xmlW.writeAttribute(null,null,'lastModified',String.ValueOf(Date.ValueOf(kav.Related_Title_5__r.LastModifiedDate)));
                               xmlW.writeAttribute(null,null,'caption', localTitleByArticleNumber.get(kav.Related_Title_5__r.ArticleNumber));
                               xmlW.writeAttribute(null,null,'url', urlByArticleNumber.get(kav.Related_Title_5__r.ArticleNumber));
                               xmlW.writeComment(kav.Related_Title_5__r.ArticleNumber);
                               xmlW.writeEndElement(); 
                           }
                           
                           xmlW.writeEndElement(); // end ArticleReferences
                       }
                       // End Related article logic
                       
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();
                       xmlW.writeEndDocument(); //Close XML document
                       System.debug('xmlW---------->'+xmlW);
                       String xmlStringxmlRes = xmlW.getXmlString();
                       System.debug('xmlStringxmlRes---------->'+xmlStringxmlRes);
                       xmlStringxmlRes = xmlStringxmlRes .replaceAll('<!--', '');
                       xmlStringxmlRes = xmlStringxmlRes .replaceAll('-->', '');
                       String XMLOutput = xmlStringxmlRes;
                       
                       System.debug('The XML :'+XMLOutput );
                       xmlW.close();
                       
                       Document doc = new Document();
                       System.debug('****Locale is ***'+Locale);
                       if(Locale.size()>0 || kav.Article_category__c == onlineShop || kav.Article_category__c == 'Core Service Operations') {
                           String localeLanguage = loc.Language_Name__c != 'undefined' && loc.Language_Name__c != null ? loc.Language_Name__c : '';
                           doc.Body=Blob.ValueOf(XMLOutput);
                           doc.Description=loc.Loacle_Id__c;
                           doc.ContentType='.XML';  
                           doc.FolderId=Label.B2C_KM_CQ5_Folder_Id;
                           doc.IsPublic=True;
                           doc.Name=kav.URLName;
                           LstDocumenttoInsert.add(doc);
                           //Adding tracking record to insert
                           AEM_Article_Publication_Check__c trackRec = new AEM_Article_Publication_Check__c();
                           trackRec.Article_Number__c = articleNumTrack;
                           trackRec.Knowledge_Article__c = articleIdTrack;
                           trackRec.Locale__c = localeTrack;
                           trackRec.Type__c = 'Publication'; 
                           trackRec.CTNs__c = ctnList;
                           trackRec.status__c = 'New';
                           trackRec.Language__c = localeLanguage;
                           trackRec.B2C_KM_Local_Language_Title__c = kav.Title;
                           lstarticlePubCheckList.add(trackRec);
                       }
                   }
        }
        
        if(LstDocumenttoInsert.size()>0) {
            Insert LstDocumenttoInsert;
            if(lstarticlePubCheckList.size() > 0) {
                insert lstarticlePubCheckList;
            }
        }
        // End XML generation code
    }

}