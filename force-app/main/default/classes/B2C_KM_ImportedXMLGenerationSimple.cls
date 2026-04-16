/**
@Classname:     B2C_KM_ImportedXMLGenerationSimple
@Description:   This class is written to generate XML in a queueable class for each loacle of an article 
				during Data import for a specific country.
@Author:      	Nithin Vemula - June 24, 2025.
**/
public with sharing class B2C_KM_ImportedXMLGenerationSimple {
	public void generateXML(Knowledge_Article__kav kav, Locale__c loc, Map<String,Set<String>> mapofDGandArticle, Map<ID,Knowledge_Article__KAV> mapofmasterasticle, 
                            map<string,B2C_Article_Category_Ranking__c> articleCategoryMap, map<string,B2C_Issue_Type_Ranking__c> issueTypeMap, 
                            Map<Id, List<Knowledge_Article__DataCategorySelection>> dcMap, Map<String, B2C_Data_Category__c> apiNameToCategory, Map<Id, B2C_Data_Category__c> idToCategory) 
    {
        // XML generation logic
        String localeTrack ;
        String articleNumTrack ;
        String articleIdTrack ;
        String ctnList;
        String onlineShop = 'Online Shop';
        List<String> locale = new List<String>();
        List<Document> lstDocumenttoInsert = new List<Document>();
        List<AEM_Article_Publication_Check__c> lstarticlePubCheckList = new List<AEM_Article_Publication_Check__c>();
        
        Set<String> dataCategoryName = new Set<String>();
        dataCategoryName  = mapofDGandArticle.get(kav.MasterVersionId);
        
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
        for(String st : dcCatList){
            if(idToCategory!=null && idToCategory.containsKey(st)){
                dcSetupList.add(idToCategory.get(st));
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

    
        if(dataCategoryName != Null && kav.Language == loc.SFDC_Language_Id__c
               && (dataCategoryName.contains(loc.DC_Level_1__c)
                   || dataCategoryName.contains(loc.DC_Level_2__c)
                   || dataCategoryName.contains(loc.DC_Level_3__c)
                   || dataCategoryName.contains(loc.DC_Level_4__c))) {
                       
                       List<String> issueTypeSPlit = new List<String>();
                       String issueType = kav.Issue_Type__c;
                       String lastModifiedDate = '';
                       if(issueType != Null) {
                           issueTypeSPlit = issueType.split(';');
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
                       String strLastModifiedDate = kav.B2C_KM_Custom_LastModifiedDate__c != null && kav.B2C_KM_Custom_LastModifiedDate__c != '' ? 
                                                    kav.B2C_KM_Custom_LastModifiedDate__c : (kav.LastModifiedDate).format('dd MMMMM yyyy');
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
                       
                       for(String s: issueTypeSPlit)
                       {
                           String keys = s+kav.Language;
                           xmlW.writeStartElement(null,'IssueType',null);
                           if(issueTypeMap.get(keys)!=Null) {
                               xmlW.writeAttribute(null,null,'code',issueTypeMap.get(keys).Issue_Type_Code__c);
                               if(issueTypeMap.containsKey(keys)) {
                                   String issueTyperank = issueTypeMap.get(keys).Issue_Type_Ranking__c;
                                   if(issueTyperank != Null) {
                                       xmlW.writeAttribute(null,null,'rank',issueTyperank);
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
                       String title0='';
                       if(kav.Title!=Null) {
                           title0=kav.Title;
                           title0 = title0.replaceAll('&','&amp;');
                           title0 = title0.replaceAll('"','&quot;');
                           title0 = title0.replaceAll('\'','&apos;');
                           title0 = title0.replaceAll('<','&lt;');
                           title0 = title0.replaceAll('>','&gt;');
                       }
                       Knowledge_Article__KAV masterarticletitle = mapofmasterasticle.get(kav.KnowledgeArticleID);
                       if(masterarticletitle != null) {
                           xmlW.writeAttribute(null,null,'referenceTitle',masterarticletitle.Title);
                       }
                       xmlW.writeComment(title0 );
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'ArticleBody',null);
                       if(kav.Body0__c!= Null)
                       {
                           String body0 = '';
                           body0 = kav.Body0__c;
                           body0 = body0.replaceAll('&','&amp;');
                           body0 = body0.replaceAll('"','&quot;');
                           body0 = body0.replaceAll('\'','&apos;');
                           body0 = body0.replaceAll('<','&lt;');
                           body0 = body0.replaceAll('>','&gt;');
                           xmlW.writeComment(body0);
                       }
                       xmlW.writeEndElement(); //ArticleBody Ends
                       //Main Body Rich Text starts
                       xmlW.writeStartElement(null,'ArticleBodyRT',null);
                       if(kav.Main_Body__c!= Null)
                       {
                           String body0 = '';
                           body0 = kav.Main_Body__c;
                           body0 = body0.replaceAll('&','&amp;');
                           body0 = body0.replaceAll('"','&quot;');
                           body0 = body0.replaceAll('\'','&apos;');
                           body0 = body0.replaceAll('<','&lt;');
                           body0 = body0.replaceAll('>','&gt;');
                           xmlW.writeComment(body0);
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
                           String title1 = '';
                           title1 = kav.Title1__c;
                           title1 = title1.replaceAll('&','&amp;');
                           title1 = title1.replaceAll('"','&quot;');
                           title1 = title1.replaceAll('\'','&apos;');
                           title1 = title1.replaceAll('<','&lt;');
                           title1 = title1.replaceAll('>','&gt;');
                           xmlW.writeComment(title1);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body1__c!= Null && kav.Title1__c!= Null)
                       {
                           String body1 = '';
                           body1 = kav.Body1__c;
                           body1 = body1.replaceAll('&','&amp;');
                           body1 = body1.replaceAll('"','&quot;');
                           body1 = body1.replaceAll('\'','&apos;');
                           body1 = body1.replaceAll('<','&lt;');
                           body1 = body1.replaceAll('>','&gt;');
                           xmlW.writeComment(body1);
                       }
                       xmlW.writeEndElement(); 
                       //Body 1 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich1__c!= Null && kav.Title1__c!= Null)
                       {
                           String body1 = '';
                           body1 = kav.BodyRich1__c;
                           body1 = body1.replaceAll('&','&amp;');
                           body1 = body1.replaceAll('"','&quot;');
                           body1 = body1.replaceAll('\'','&apos;');
                           body1 = body1.replaceAll('<','&lt;');
                           body1 = body1.replaceAll('>','&gt;');
                           xmlW.writeComment(body1);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement(); //Section1 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_13');
                       xmlW.writeAttribute(null,null,'rank','2');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title2__c!= Null)
                       {
                           String title2 = '';
                           title2 = kav.Title2__c;
                           title2 = title2.replaceAll('&','&amp;');
                           title2 = title2.replaceAll('"','&quot;');
                           title2 = title2.replaceAll('\'','&apos;');
                           title2 = title2.replaceAll('<','&lt;');
                           title2 = title2.replaceAll('>','&gt;');
                           xmlW.writeComment(title2);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body2__c!= Null && kav.Title2__c!= Null)
                       {
                           String body2 = '';
                           body2 = kav.Body2__c;
                           body2 = body2.replaceAll('&','&amp;');
                           body2 = body2.replaceAll('"','&quot;');
                           body2 = body2.replaceAll('\'','&apos;');
                           body2 = body2.replaceAll('<','&lt;');
                           body2 = body2.replaceAll('>','&gt;');
                           xmlW.writeComment(body2);
                       }
                       xmlW.writeEndElement();
                       //Body 2 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich2__c!= Null && kav.Title2__c!= Null)
                       {
                           String body2 = '';
                           body2 = kav.BodyRich2__c;
                           body2 = body2.replaceAll('&','&amp;');
                           body2 = body2.replaceAll('"','&quot;');
                           body2 = body2.replaceAll('\'','&apos;');
                           body2 = body2.replaceAll('<','&lt;');
                           body2 = body2.replaceAll('>','&gt;');
                           xmlW.writeComment(body2);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeEndElement();//Section2 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_14');
                       xmlW.writeAttribute(null,null,'rank','3');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title3__c!= Null)
                       {
                           String title3 ='';
                           title3 = kav.Title3__c;
                           title3 = title3.replaceAll('&','&amp;');
                           title3 = title3.replaceAll('"','&quot;');
                           title3 = title3.replaceAll('\'','&apos;');
                           title3 = title3.replaceAll('<','&lt;');
                           title3 = title3.replaceAll('>','&gt;');
                           xmlW.writeComment(title3);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body3__c!= Null && kav.Title3__c!= Null)
                       {
                           String body3 ='';
                           body3 = kav.Body3__c;
                           body3 = body3.replaceAll('&','&amp;');
                           body3 = body3.replaceAll('"','&quot;');
                           body3 = body3.replaceAll('\'','&apos;');
                           body3 = body3.replaceAll('<','&lt;');
                           body3 = body3.replaceAll('>','&gt;');
                           xmlW.writeComment(body3);
                       }
                       xmlW.writeEndElement();
                       //Body 3 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich3__c!= Null && kav.Title3__c!= Null)
                       {
                           String body3 = '';
                           body3 = kav.BodyRich3__c;
                           body3 = body3.replaceAll('&','&amp;');
                           body3 = body3.replaceAll('"','&quot;');
                           body3 = body3.replaceAll('\'','&apos;');
                           body3 = body3.replaceAll('<','&lt;');
                           body3 = body3.replaceAll('>','&gt;');
                           xmlW.writeComment(body3);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeEndElement();//Section3 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_15');
                       xmlW.writeAttribute(null,null,'rank','4');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title4__c!= Null)
                       {
                           String title4 ='';
                           title4 = kav.Title4__c;
                           title4 = title4.replaceAll('&','&amp;');
                           title4 = title4.replaceAll('"','&quot;');
                           title4 = title4.replaceAll('\'','&apos;');
                           title4 = title4.replaceAll('<','&lt;');
                           title4 = title4.replaceAll('>','&gt;');
                           xmlW.writeComment(title4);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body4__c!= Null && kav.Title4__c!= Null)
                       {
                           String body4 ='';
                           body4 = kav.Body4__c;                               
                           body4 = body4.replaceAll('&','&amp;');
                           body4 = body4.replaceAll('"','&quot;');
                           body4 = body4.replaceAll('\'','&apos;');
                           body4 = body4.replaceAll('<','&lt;');
                           body4 = body4.replaceAll('>','&gt;');
                           xmlW.writeComment(body4);
                       }
                       xmlW.writeEndElement();
                       //Body 4 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich4__c!= Null && kav.Title4__c!= Null)
                       {
                           String body4 = '';
                           body4 = kav.BodyRich4__c;
                           body4 = body4.replaceAll('&','&amp;');
                           body4 = body4.replaceAll('"','&quot;');
                           body4 = body4.replaceAll('\'','&apos;');
                           body4 = body4.replaceAll('<','&lt;');
                           body4 = body4.replaceAll('>','&gt;');
                           xmlW.writeComment(body4);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeEndElement();//Section4 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_16');
                       xmlW.writeAttribute(null,null,'rank','5');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title5__c!= Null)
                       {
                           String title5 ='';
                           title5 = kav.Title5__c;                     
                           title5 = title5.replaceAll('&','&amp;');
                           title5 = title5.replaceAll('"','&quot;');
                           title5 = title5.replaceAll('\'','&apos;');
                           title5 = title5.replaceAll('<','&lt;');
                           title5 = title5.replaceAll('>','&gt;');
                           xmlW.writeComment(title5);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body5__c!= Null && kav.Title5__c!= Null)
                       {
                           String body5 = '';
                           body5 = kav.Body5__c;
                           body5= body5.replaceAll('&','&amp;');
                           body5= body5.replaceAll('"','&quot;');
                           body5= body5.replaceAll('\'','&apos;');
                           body5= body5.replaceAll('<','&lt;');
                           body5= body5.replaceAll('>','&gt;');
                           xmlW.writeComment(body5);
                           
                       }
                       xmlW.writeEndElement();                           
                       //Body 5 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich5__c!= Null && kav.Title5__c!= Null)
                       {
                           String body5 = '';
                           body5 = kav.BodyRich5__c;
                           body5 = body5.replaceAll('&','&amp;');
                           body5 = body5.replaceAll('"','&quot;');
                           body5 = body5.replaceAll('\'','&apos;');
                           body5 = body5.replaceAll('<','&lt;');
                           body5 = body5.replaceAll('>','&gt;');
                           xmlW.writeComment(body5);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeEndElement();//Section5 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_17');
                       xmlW.writeAttribute(null,null,'rank','6');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title6__c!= Null)
                       {
                           String title6 = '';
                           title6 = kav.Title6__c;
                           title6= title6.replaceAll('&','&amp;');
                           title6= title6.replaceAll('"','&quot;');
                           title6= title6.replaceAll('\'','&apos;');
                           title6= title6.replaceAll('<','&lt;');
                           title6= title6.replaceAll('>','&gt;');
                           xmlW.writeComment(title6);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body6__c!= Null && kav.Title6__c!= Null)
                       {
                           String body6 = '';
                           body6 = kav.Body6__c;
                           body6 = body6.replaceAll('&','&amp;');
                           body6 = body6.replaceAll('"','&quot;');
                           body6 = body6.replaceAll('\'','&apos;');
                           body6 = body6.replaceAll('<','&lt;');
                           body6 = body6.replaceAll('>','&gt;');
                           xmlW.writeComment(body6);
                       }
                       xmlW.writeEndElement();
                       //Body 6 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich6__c!= Null && kav.Title6__c!= Null)
                       {
                           String body6 = '';
                           body6 = kav.BodyRich6__c;
                           body6 = body6.replaceAll('&','&amp;');
                           body6 = body6.replaceAll('"','&quot;');
                           body6 = body6.replaceAll('\'','&apos;');
                           body6 = body6.replaceAll('<','&lt;');
                           body6 = body6.replaceAll('>','&gt;');
                           xmlW.writeComment(body6);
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
                           String title7 = '';
                           title7 = kav.Title7__c;
                           title7 = title7.replaceAll('&','&amp;');
                           title7 = title7.replaceAll('"','&quot;');
                           title7 = title7.replaceAll('\'','&apos;');
                           title7 = title7.replaceAll('<','&lt;');
                           title7 = title7.replaceAll('>','&gt;');
                           xmlW.writeComment(title7);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body7__c!= Null && kav.Title7__c!= Null)
                       {
                           String body7 = '';
                           body7 = kav.Body7__c;
                           body7= body7.replaceAll('&','&amp;');
                           body7= body7.replaceAll('"','&quot;');
                           body7= body7.replaceAll('\'','&apos;');
                           body7= body7.replaceAll('<','&lt;');
                           body7= body7.replaceAll('>','&gt;');
                           xmlW.writeComment(body7);
                       }
                       xmlW.writeEndElement();
                       //Body 7 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich7__c!= Null && kav.Title7__c!= Null)
                       {
                           String body7 = '';
                           body7 = kav.BodyRich7__c;
                           body7 = body7.replaceAll('&','&amp;');
                           body7 = body7.replaceAll('"','&quot;');
                           body7 = body7.replaceAll('\'','&apos;');
                           body7 = body7.replaceAll('<','&lt;');
                           body7 = body7.replaceAll('>','&gt;');
                           xmlW.writeComment(body7);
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
                           String title8 = '';
                           title8 = kav.Title8__c;
                           title8 = title8.replaceAll('&','&amp;');
                           title8 = title8.replaceAll('"','&quot;');
                           title8 = title8.replaceAll('\'','&apos;');
                           title8 = title8.replaceAll('<','&lt;');
                           title8 = title8.replaceAll('>','&gt;');
                           xmlW.writeComment(title8);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body8__c!= Null && kav.Title8__c!= Null)
                       {
                           String body8 = '';
                           body8 = kav.Body8__c;
                           body8 = body8.replaceAll('&','&amp;');
                           body8 = body8.replaceAll('"','&quot;');
                           body8 = body8.replaceAll('\'','&apos;');
                           body8 = body8.replaceAll('<','&lt;');
                           body8 = body8.replaceAll('>','&gt;');
                           xmlW.writeComment(body8);
                       }
                       xmlW.writeEndElement();
                       //Body 8 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich8__c!= Null && kav.Title8__c!= Null)
                       {
                           String body8 = '';
                           body8 = kav.BodyRich8__c;
                           body8 = body8.replaceAll('&','&amp;');
                           body8 = body8.replaceAll('"','&quot;');
                           body8 = body8.replaceAll('\'','&apos;');
                           body8 = body8.replaceAll('<','&lt;');
                           body8 = body8.replaceAll('>','&gt;');
                           xmlW.writeComment(body8);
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
                           String title9 = '';
                           title9 = kav.Title9__c;
                           title9 = title9.replaceAll('&','&amp;');
                           title9 = title9.replaceAll('"','&quot;');
                           title9 = title9.replaceAll('\'','&apos;');
                           title9 = title9.replaceAll('<','&lt;');
                           title9 = title9.replaceAll('>','&gt;');
                           xmlW.writeComment(title9);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body9__c!= Null && kav.Title9__c!= Null)
                       {
                           String body9 = '';
                           body9 = kav.Body9__c;                   
                           body9 = body9.replaceAll('&','&amp;');
                           body9 = body9.replaceAll('"','&quot;');
                           body9 = body9.replaceAll('\'','&apos;');
                           body9 = body9.replaceAll('<','&lt;');
                           body9 = body9.replaceAll('>','&gt;');
                           xmlW.writeComment(body9);
                       }
                       xmlW.writeEndElement();
                       //Body 9 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich9__c!= Null && kav.Title9__c!= Null)
                       {
                           String body9 = '';
                           body9 = kav.BodyRich9__c;
                           body9 = body9.replaceAll('&','&amp;');
                           body9 = body9.replaceAll('"','&quot;');
                           body9 = body9.replaceAll('\'','&apos;');
                           body9 = body9.replaceAll('<','&lt;');
                           body9 = body9.replaceAll('>','&gt;');
                           xmlW.writeComment(body9);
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
                           String title10 = '';
                           title10 = kav.Title10__c;
                           title10 = title10.replaceAll('&','&amp;');
                           title10 = title10.replaceAll('"','&quot;');
                           title10 = title10.replaceAll('\'','&apos;');
                           title10 = title10.replaceAll('<','&lt;');
                           title10 = title10.replaceAll('>','&gt;');
                           xmlW.writeComment(title10);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body10__c!= Null && kav.Title10__c!= Null)
                       {
                           String body10 = '';
                           body10 = kav.Body10__c;
                           body10 = body10.replaceAll('&','&amp;');
                           body10 = body10.replaceAll('"','&quot;');
                           body10 = body10.replaceAll('\'','&apos;');
                           body10 = body10.replaceAll('<','&lt;');
                           body10 = body10.replaceAll('>','&gt;');
                           xmlW.writeComment(body10);
                       }
                       xmlW.writeEndElement();
                       //Body 10 Rich test starts
                       xmlW.writeStartElement(null,'BodyRT',null);
                       if(kav.BodyRich10__c!= Null && kav.Title10__c!= Null)
                       {
                           String body10 = '';
                           body10 = kav.BodyRich10__c;
                           body10 = body10.replaceAll('&','&amp;');
                           body10 = body10.replaceAll('"','&quot;');
                           body10 = body10.replaceAll('\'','&apos;');
                           body10 = body10.replaceAll('<','&lt;');
                           body10 = body10.replaceAll('>','&gt;');
                           xmlW.writeComment(body10);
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
                           String title11 = '';
                           title11 = kav.Title11__c;                 
                           title11 = title11.replaceAll('&','&amp;');
                           title11 = title11.replaceAll('"','&quot;');
                           title11 = title11.replaceAll('\'','&apos;');
                           title11 = title11.replaceAll('<','&lt;');
                           title11 = title11.replaceAll('>','&gt;');
                           xmlW.writeComment(title11);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body11__c!= Null && kav.Title11__c!= Null)
                       {
                           String body11 = '';
                           body11 = kav.Body11__c;                    
                           body11 = body11.replaceAll('&','&amp;');
                           body11 = body11.replaceAll('"','&quot;');
                           body11 = body11.replaceAll('\'','&apos;');
                           body11 = body11.replaceAll('<','&lt;');
                           body11 = body11.replaceAll('>','&gt;');
                           xmlW.writeComment(body11);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section11 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_23');
                       xmlW.writeAttribute(null,null,'rank','12');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title12__c!= Null)
                       {
                           String title12 = '';
                           title12 = kav.Title12__c;
                           title12 = title12.replaceAll('&','&amp;');
                           title12 = title12.replaceAll('"','&quot;');
                           title12 = title12.replaceAll('\'','&apos;');
                           title12 = title12.replaceAll('<','&lt;');
                           title12 = title12.replaceAll('>','&gt;');
                           xmlW.writeComment(title12);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body12__c!= Null && kav.Title12__c!= Null)
                       {
                           String body12 = '';
                           body12 = kav.Body12__c;
                           body12 = body12.replaceAll('&','&amp;');
                           body12 = body12.replaceAll('"','&quot;');
                           body12 = body12.replaceAll('\'','&apos;');
                           body12 = body12.replaceAll('<','&lt;');
                           body12 = body12.replaceAll('>','&gt;');
                           xmlW.writeComment(body12);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section12 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_24');
                       xmlW.writeAttribute(null,null,'rank','13');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title13__c!= Null)
                       {
                           String title13 = '';
                           title13 = kav.Title13__c;
                           title13 = title13.replaceAll('&','&amp;');
                           title13 = title13.replaceAll('"','&quot;');
                           title13 = title13.replaceAll('\'','&apos;');
                           title13 = title13.replaceAll('<','&lt;');
                           title13 = title13.replaceAll('>','&gt;');
                           xmlW.writeComment(title13);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body13__c!= Null && kav.Title13__c!= Null)
                       {
                           String body13 = '';
                           body13 = kav.Body13__c;
                           body13 = body13.replaceAll('&','&amp;');
                           body13 = body13.replaceAll('"','&quot;');
                           body13 = body13.replaceAll('\'','&apos;');
                           body13 = body13.replaceAll('<','&lt;');
                           body13 = body13.replaceAll('>','&gt;');
                           xmlW.writeComment(body13);                               
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section13 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_25');
                       xmlW.writeAttribute(null,null,'rank','14');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title14__c!= Null)
                       {
                           String title14 = '';
                           title14 = kav.Title14__c;
                           title14 = title14.replaceAll('&','&amp;');
                           title14 = title14.replaceAll('"','&quot;');
                           title14 = title14.replaceAll('\'','&apos;');
                           title14 = title14.replaceAll('<','&lt;');
                           title14 = title14.replaceAll('>','&gt;');
                           xmlW.writeComment(title14);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body14__c!= Null && kav.Title14__c!= Null)
                       {
                           String body14 = '';
                           body14 = kav.Body14__c;
                           body14 = body14.replaceAll('&','&amp;');
                           body14 = body14.replaceAll('"','&quot;');
                           body14 = body14.replaceAll('\'','&apos;');
                           body14 = body14.replaceAll('<','&lt;');
                           body14 = body14.replaceAll('>','&gt;');
                           xmlW.writeComment(body14);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section14 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_26');
                       xmlW.writeAttribute(null,null,'rank','15');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title15__c!= Null)
                       {
                           String title15 = '';
                           title15 = kav.Title15__c;
                           title15 = title15.replaceAll('&','&amp;');
                           title15 = title15.replaceAll('"','&quot;');
                           title15 = title15.replaceAll('\'','&apos;');
                           title15 = title15.replaceAll('<','&lt;');
                           title15 = title15.replaceAll('>','&gt;');
                           xmlW.writeComment(title15);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body15__c!= Null && kav.Title15__c!= Null)
                       {
                           String body15 = '';
                           body15 = kav.Body15__c;
                           body15 = body15.replaceAll('&','&amp;');
                           body15 = body15.replaceAll('"','&quot;');
                           body15 = body15.replaceAll('\'','&apos;');
                           body15 = body15.replaceAll('<','&lt;');
                           body15 = body15.replaceAll('>','&gt;');
                           xmlW.writeComment(body15);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section15 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_27');
                       xmlW.writeAttribute(null,null,'rank','16');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title16__c!= Null)
                       {
                           String title16 = '';
                           title16 = kav.Title16__c;
                           title16 = title16.replaceAll('&','&amp;');
                           title16 = title16.replaceAll('"','&quot;');
                           title16 = title16.replaceAll('\'','&apos;');
                           title16 = title16.replaceAll('<','&lt;');
                           title16 = title16.replaceAll('>','&gt;');
                           xmlW.writeComment(title16);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body16__c!= Null && kav.Title16__c!= Null)
                       {
                           String body16 = '';
                           body16 = kav.Body16__c;
                           body16 = body16.replaceAll('&','&amp;');
                           body16 = body16.replaceAll('"','&quot;');
                           body16 = body16.replaceAll('\'','&apos;');
                           body16 = body16.replaceAll('<','&lt;');
                           body16 = body16.replaceAll('>','&gt;');
                           xmlW.writeComment(body16);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section16 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_28');
                       xmlW.writeAttribute(null,null,'rank','17');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title17__c!= Null)
                       {
                           String title17 = '';
                           title17 = kav.Title17__c;
                           title17 = title17.replaceAll('&','&amp;');
                           title17 = title17.replaceAll('"','&quot;');
                           title17 = title17.replaceAll('\'','&apos;');
                           title17 = title17.replaceAll('<','&lt;');
                           title17 = title17.replaceAll('>','&gt;');
                           xmlW.writeComment(title17);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body17__c!= Null && kav.Title17__c!= Null)
                       {
                           String body17 = '';
                           body17 = kav.Body17__c;
                           body17 = body17.replaceAll('&','&amp;');
                           body17 = body17.replaceAll('"','&quot;');
                           body17 = body17.replaceAll('\'','&apos;');
                           body17 = body17.replaceAll('<','&lt;');
                           body17 = body17.replaceAll('>','&gt;');
                           xmlW.writeComment(body17);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section17 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_29');
                       xmlW.writeAttribute(null,null,'rank','18');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title18__c!= Null)
                       {
                           String title18 = '';
                           title18 = kav.Title18__c;
                           title18 = title18.replaceAll('&','&amp;');
                           title18 = title18.replaceAll('"','&quot;');
                           title18 = title18.replaceAll('\'','&apos;');
                           title18 = title18.replaceAll('<','&lt;');
                           title18 = title18.replaceAll('>','&gt;');
                           xmlW.writeComment(title18);
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body18__c!= Null && kav.Title18__c!= Null)
                       {
                           String body18 = '';
                           body18 = kav.Body18__c;
                           body18 = body18.replaceAll('&','&amp;');
                           body18 = body18.replaceAll('"','&quot;');
                           body18 = body18.replaceAll('\'','&apos;');
                           body18 = body18.replaceAll('<','&lt;');
                           body18 = body18.replaceAll('>','&gt;');
                           xmlW.writeComment(body18);
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section18 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_30');
                       xmlW.writeAttribute(null,null,'rank','19');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title19__c!= Null)
                       {
                           String title19 = '';
                           title19 = kav.Title19__c;      
                           title19 = title19.replaceAll('&','&amp;');
                           title19 = title19.replaceAll('"','&quot;');
                           title19 = title19.replaceAll('\'','&apos;');
                           title19 = title19.replaceAll('<','&lt;');
                           title19 = title19.replaceAll('>','&gt;');
                           xmlW.writeComment(title19);
                           
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body19__c!= Null && kav.Title19__c!= Null)
                       {
                           String body19 = '';
                           body19 = kav.Body19__c;
                           body19 = body19.replaceAll('&','&amp;');
                           body19 = body19.replaceAll('"','&quot;');
                           body19 = body19.replaceAll('\'','&apos;');
                           body19 = body19.replaceAll('<','&lt;');
                           body19 = body19.replaceAll('>','&gt;');
                           xmlW.writeComment(body19);
                           
                       }
                       xmlW.writeEndElement();
                       xmlW.writeEndElement();//Section19 End
                       xmlW.writeStartElement(null,'ArticleSection',null);
                       xmlW.writeAttribute(null,null,'code','XC'+kav.ArticleNumber+'_31');
                       xmlW.writeAttribute(null,null,'rank','20');
                       xmlW.writeStartElement(null,'Title',null);
                       if(kav.Title20__c!= Null)
                       {
                           String title20 = '';
                           title20 = kav.Title20__c;
                           title20 = title20.replaceAll('&','&amp;');
                           title20 = title20.replaceAll('"','&quot;');
                           title20 = title20.replaceAll('\'','&apos;');
                           title20 = title20.replaceAll('<','&lt;');
                           title20 = title20.replaceAll('>','&gt;');
                           xmlW.writeComment(title20);
                           
                       }
                       xmlW.writeEndElement(); 
                       xmlW.writeStartElement(null,'Body',null);
                       if(kav.Body20__c!= Null && kav.Title20__c!= Null)
                       {
                           String body20 = '';
                           body20 = kav.Body20__c;
                           body20 = body20.replaceAll('&','&amp;');
                           body20 = body20.replaceAll('"','&quot;');
                           body20 = body20.replaceAll('\'','&apos;');
                           body20 = body20.replaceAll('<','&lt;');
                           body20 = body20.replaceAll('>','&gt;');
                           xmlW.writeComment(body20);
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
                       if(kav.Related_Title_1__r.ArticleNumber != null || kav.Related_Title_2__r.ArticleNumber != null || kav.Related_Title_3__r.ArticleNumber != null || 
                                            kav.Related_Title_4__r.ArticleNumber != null || kav.Related_Title_5__r.ArticleNumber != null) {
                       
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
                           if(urlByArticleNumber != null && kav.Related_Title_2__r.ArticleNumber != null && kav.Related_Title_2__r.ArticleNumber != kav.Related_Title_1__r.ArticleNumber &&
                                         urlByArticleNumber.containsKey(kav.Related_Title_2__r.ArticleNumber)) {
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
                           if(urlByArticleNumber != null && kav.Related_Title_3__r.ArticleNumber != null && kav.Related_Title_3__r.ArticleNumber != kav.Related_Title_2__r.ArticleNumber && 
                                        kav.Related_Title_3__r.ArticleNumber != kav.Related_Title_1__r.ArticleNumber && urlByArticleNumber.containsKey(kav.Related_Title_3__r.ArticleNumber)) {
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
                           if(urlByArticleNumber != null && kav.Related_Title_4__r.ArticleNumber != null && kav.Related_Title_4__r.ArticleNumber != kav.Related_Title_3__r.ArticleNumber &&
                                 kav.Related_Title_4__r.ArticleNumber != kav.Related_Title_2__r.ArticleNumber && kav.Related_Title_4__r.ArticleNumber != kav.Related_Title_1__r.ArticleNumber && 
                                 urlByArticleNumber.containsKey(kav.Related_Title_4__r.ArticleNumber)) {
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
                           if(urlByArticleNumber != null && kav.Related_Title_5__r.ArticleNumber != null && kav.Related_Title_5__r.ArticleNumber != kav.Related_Title_4__r.ArticleNumber && 
                                kav.Related_Title_5__r.ArticleNumber != kav.Related_Title_3__r.ArticleNumber && kav.Related_Title_5__r.ArticleNumber != kav.Related_Title_2__r.ArticleNumber && 
                                kav.Related_Title_5__r.ArticleNumber != kav.Related_Title_1__r.ArticleNumber && urlByArticleNumber.containsKey(kav.Related_Title_5__r.ArticleNumber)) {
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
                       String xmlOutput = xmlStringxmlRes;
                       
                       System.debug('The XML :'+xmlOutput );
                       xmlW.close();
                       
                       Document doc = new Document();
                       //Commented below condition to generate XML regardless of CTN's and Article Category
                       //if(Locale.size()>0 || kav.Article_category__c == onlineShop) {

                           String localeLanguage = loc.Language_Name__c != 'undefined' && loc.Language_Name__c != null ? loc.Language_Name__c : '';
                           doc.Body=Blob.ValueOf(xmlOutput);
                           doc.Description=loc.Loacle_Id__c;
                           doc.ContentType='.XML';  
                           doc.FolderId=Label.B2C_KM_CQ5_Folder_Id;
                           doc.IsPublic=True;
                           doc.Name=kav.URLName;
                           lstDocumenttoInsert.add(doc);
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
                       //}
                   }
        

        if(lstDocumenttoInsert.size()>0) {
            Insert lstDocumenttoInsert;
            if(lstarticlePubCheckList.size() > 0) {
                insert lstarticlePubCheckList;
            }
        }
        // End XML generation code
    }
}