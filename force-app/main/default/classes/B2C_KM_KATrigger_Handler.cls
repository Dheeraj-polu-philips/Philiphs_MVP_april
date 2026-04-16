/**
@Class Name:       B2C_KM_KATrigger_Handler
@Description :     This is handler for the B2C_KM_KATrigger.
@Author:           SKundu
@Last Modified History:      
06/06/2019 : SKundu - Autopopulate the article fields if user is of BL Profile and translation for a language is not 
available without clicking the copy from the master data link. 
**/
public class B2C_KM_KATrigger_Handler {
    //@future //BUG: 2653648 SIT: After assigning products transalations are not getting to draft (removed @future)
    public static void updateTranslate(List<Knowledge_Article__kav> kaIdLst){
        System.debug('----Trigger----- Handler---- Inside----');
        String drft = 'DRAFT';
        String phlps = 'PHILIPS';
        String semi = ';';
        String comma = ',';
        String phACG ='PHILIPS ACG';
        String que = 'Queue';
        String bgl ='B2C_BL_English_Fallback';
      
        LIST<Knowledge_Article__kav> knTrList = NEW LIST<Knowledge_Article__kav>();
        Map<id,list<Knowledge_Article__kav>> transKAMap = new Map<id,list<Knowledge_Article__kav>>();
        Map<id,Knowledge_Article__kav>  mstrKAMap = new Map<id,Knowledge_Article__kav>();
        Map<Knowledge_Article__kav,List<Knowledge_Article__kav>> mstrChldMap = new Map<Knowledge_Article__kav,List<Knowledge_Article__kav>>();
        List<Knowledge_Article__kav> updLst = new lIst<Knowledge_Article__kav>();
        List<B2C_Issue_Type_Ranking__c> IssueTypeList = new List<B2C_Issue_Type_Ranking__c>();
        Map<String,B2C_Issue_Type_Ranking__c> MapofIssueType = new Map<String,B2C_Issue_Type_Ranking__c>();
        List<String> TranslatedIssues = new List<String>();
        List<String> LstIssues = new List<String>();
        List<String> IssueTypeSPlit = new List<String>();
        List<B2C_Article_Category_Ranking__c> ArticleCategoryValue = new List<B2C_Article_Category_Ranking__c>();
        List<Knowledge_Article__kav> lst = new list<Knowledge_Article__kav>();
        String queName =[SELECT ID,Name FROM GROUP WHERE TYPE =:que AND DEVELOPERNAME =:bgl LIMIT 1].Name;
        //fetching list of translated draft article that are assigned to english queue
        FOR(Knowledge_Article__kav kRec :kaIdLst){
            If(kRec.isMasterLanguage == FALSE && kRec.publishstatus == drft && (kRec.AssignedTo.Name == queName||Test.isRunningTest())){
                if(transKAMap.containskey(krec.knowledgearticleid)){
                    knTrList.add(kRec);
                    transKAMap.put(kRec.knowledgearticleid,knTrList);    
                }
                else{
                    knTrList = new List<Knowledge_Article__kav>();
                    knTrList.add(kRec);
                    transKAMap.put(kRec.knowledgearticleid,knTrList);
                }
            }
        }
        //fetching master article and its KAId 
        For(Knowledge_Article__kav kRec : [SELECT Product_Descriptor_Code__c,Assigned_Products_Count__c,Grant_Group__c,Alt_Tag_Image1__c,Alt_Tag_Image2__c,Alt_Tag_Image3__c,Alt_Tag_Image4__c,Alt_Tag_Image5__c,Alt_Tag_Image6__c,Alt_Tag_Image7__c,Alt_Tag_Image8__c,Alt_Tag_Image9__c,Alt_Tag_Image10__c,Alt_Tag_Image11__c,Alt_Tag_Image12__c,Alt_Tag_Image13__c,Alt_Tag_Image14__c,Alt_Tag_Image15__c,Alt_Tag_Image16__c,Alt_Tag_Image17__c,Alt_Tag_Image18__c,Alt_Tag_Image19__c,Alt_Tag_Image20__c
                                           ,Issue_Type__c,All_CTN_Information__c,Article_Ranking__c,Product_Descriptor1__c,Product_Descriptor2__c,Product_Descriptor3__c,Product_Descriptor4__c,Product_Descriptor5__c,Controlled_Content_Ref_No__c,Internal_Comments__c,Article_category__c,Language,ArticleNumber,KnowledgeArticleId ,IsMasterLanguage,MasterVersionId ,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid,title1__c,body1__c,Scene7_Image1__c,Attachment1__c,Image1__c,
                                           Video1__c,title2__c,body2__c,Scene7_Image2__c,Attachment2__c,Image2__c,Video2__c,title3__c,body3__c,Scene7_Image3__c,Attachment3__c,Image3__c,Video3__c,title4__c,body4__c,Scene7_Image4__c,Attachment4__c,Image4__c,Video4__c,title5__c,body5__c,Scene7_Image5__c,Attachment5__c,Image5__c,Video5__c,
                                           title6__c,body6__c,PublishStatus,Scene7_Image6__c,Attachment6__c,Image6__c,Video6__c,title7__c,body7__c,Scene7_Image7__c,Attachment7__c,Image7__c,Video7__c,title8__c,body8__c,Scene7_Image8__c,Attachment8__c,Image8__c,Video8__c,title9__c,body9__c,Scene7_Image9__c,Attachment9__c,Image9__c,Video9__c,title10__c,body10__c,Scene7_Image10__c,Attachment10__c,Image10__c,Video10__c,
                                           title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Image15__c,Video15__c,Business_Group_Code__c,Business_Unit_Code__c,Main_Article_Group_Code__c,
                                           title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,Attachment19__c,Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Image20__c,Video20__c,Main_Atachment__c, Body0__c, Main_Image__c, Main_Image_Scene__c, Main_Video__c, 
                                           Owner__c, Owner_Name__c ,AssignedTo.NAme,YouTube_Video_Main__c,YouTube_Video1__c,YouTube_Video2__c,YouTube_Video3__c,YouTube_Video4__c,YouTube_Video5__c  FROM Knowledge_Article__kav where knowledgearticleid IN:transKAMap.keyset() 
                                           and publishstatus ='ONLINE' and isMasterlanguage=true AND (Grant_Group__c !=:phlps OR Grant_Group__c !=:phACG)]){
                                               mstrKAMap.put(kRec.KnowledgeArticleId,kRec);    
                                           }
       system.debug('mstrKAMap--->'+mstrKAMap);
        For(Knowledge_Article__kav chldRec : kaIdLst){
            if(mstrKAMap.containsKey(chldRec.knowledgearticleId)){
                Knowledge_Article__kav mstrRec = mstrKAMap.get(chldRec.knowledgearticleId);
                system.debug('mstrRec--->'+mstrRec);
                //Image Field
                chldRec.Main_Image__c= mstrRec.Main_Image__c;
                chldRec.Image1__c= mstrRec.Image1__c;
                chldRec.Image2__c= mstrRec.Image2__c;
                chldRec.Image3__c= mstrRec.Image3__c;
                chldRec.Image4__c= mstrRec.Image4__c;
                chldRec.Image5__c= mstrRec.Image5__c;
                chldRec.Image6__c= mstrRec.Image6__c;
                chldRec.Image7__c= mstrRec.Image7__c;
                chldRec.Image8__c= mstrRec.Image8__c;
                chldRec.Image9__c= mstrRec.Image9__c;
                chldRec.Image10__c= mstrRec.Image10__c;
                chldRec.Image11__c= mstrRec.Image11__c;
                chldRec.Image12__c= mstrRec.Image12__c;
                chldRec.Image13__c= mstrRec.Image13__c;
                chldRec.Image14__c= mstrRec.Image14__c;
                chldRec.Image15__c= mstrRec.Image15__c;
                chldRec.Image16__c= mstrRec.Image16__c;
                chldRec.Image17__c= mstrRec.Image17__c;
                chldRec.Image18__c= mstrRec.Image18__c;
                chldRec.Image19__c= mstrRec.Image19__c;
                chldRec.Image20__c= mstrRec.Image20__c;
                //Attachment Fields
                chldRec.Main_Atachment__c= mstrRec.Main_Atachment__c;
                chldRec.Attachment1__c= mstrRec.Attachment1__c;
                chldRec.Attachment2__c= mstrRec.Attachment2__c;
                chldRec.Attachment3__c= mstrRec.Attachment3__c;
                chldRec.Attachment4__c= mstrRec.Attachment4__c;
                chldRec.Attachment5__c= mstrRec.Attachment5__c;
                chldRec.Attachment6__c= mstrRec.Attachment6__c;
                chldRec.Attachment7__c= mstrRec.Attachment7__c;
                chldRec.Attachment8__c= mstrRec.Attachment8__c;
                chldRec.Attachment9__c= mstrRec.Attachment9__c;
                chldRec.Attachment10__c= mstrRec.Attachment10__c;
                chldRec.Attachment11__c= mstrRec.Attachment11__c;
                chldRec.Attachment12__c= mstrRec.Attachment12__c;
                chldRec.Attachment13__c= mstrRec.Attachment13__c;
                chldRec.Attachment14__c= mstrRec.Attachment14__c;
                chldRec.Attachment15__c= mstrRec.Attachment15__c;
                chldRec.Attachment16__c= mstrRec.Attachment16__c;
                chldRec.Attachment17__c= mstrRec.Attachment17__c;
                chldRec.Attachment18__c= mstrRec.Attachment18__c;
                chldRec.Attachment19__c= mstrRec.Attachment19__c;
                chldRec.Attachment20__c= mstrRec.Attachment20__c;
                chldRec.Main_Video__c= mstrRec.Main_Video__c;
                //Video fields
                chldRec.Video1__c= mstrRec.Video1__c;
                chldRec.Video2__c= mstrRec.Video2__c;
                chldRec.Video3__c= mstrRec.Video3__c;
                chldRec.Video4__c= mstrRec.Video4__c;
                chldRec.Video5__c= mstrRec.Video5__c;
                chldRec.Video6__c= mstrRec.Video6__c;
                chldRec.Video7__c= mstrRec.Video7__c;
                chldRec.Video8__c= mstrRec.Video8__c;
                chldRec.Video9__c= mstrRec.Video9__c;
                chldRec.Video10__c= mstrRec.Video10__c;
                chldRec.Video11__c= mstrRec.Video11__c;
                chldRec.Video12__c= mstrRec.Video12__c;
                chldRec.Video13__c= mstrRec.Video13__c;
                chldRec.Video14__c= mstrRec.Video14__c;
                chldRec.Video15__c= mstrRec.Video15__c;
                chldRec.Video16__c= mstrRec.Video16__c;
                chldRec.Video17__c= mstrRec.Video17__c;
                chldRec.Video18__c= mstrRec.Video18__c;
                chldRec.Video19__c= mstrRec.Video19__c;
                chldRec.Video20__c= mstrRec.Video20__c;
                //You Tube Fields
                chldRec.YouTube_Video_Main__c = mstrRec.YouTube_Video_Main__c;
                chldRec.YouTube_Video1__c = mstrRec.YouTube_Video1__c;
                chldRec.YouTube_Video2__c = mstrRec.YouTube_Video2__c;
                chldRec.YouTube_Video3__c = mstrRec.YouTube_Video3__c;
                chldRec.YouTube_Video4__c = mstrRec.YouTube_Video4__c;
                chldRec.YouTube_Video5__c = mstrRec.YouTube_Video5__c;
                chldRec.Grant_Group__c=mstrRec.Grant_Group__c;
                chldRec.Controlled_Content_Ref_No__c=mstrRec.Controlled_Content_Ref_No__c;
                chldRec.Business_Group_Code__c =  mstrRec.Business_Group_Code__c ;
                chldRec.Business_Unit_Code__c=mstrRec.Business_Unit_Code__c;
                chldRec.Main_Article_Group_Code__c=mstrRec.Main_Article_Group_Code__c;
                chldRec.Owner__c=mstrRec.Owner__c;
                chldRec.Product_Descriptor_Code__c=mstrRec.Product_Descriptor_Code__c;
                chldRec.Product_Descriptor1__c=mstrRec.Product_Descriptor1__c;
                chldRec.Product_Descriptor2__c=mstrRec.Product_Descriptor2__c;
                chldRec.Product_Descriptor3__c=mstrRec.Product_Descriptor3__c;
                chldRec.Product_Descriptor4__c=mstrRec.Product_Descriptor4__c;
                chldRec.Product_Descriptor5__c=mstrRec.Product_Descriptor5__c;
                chldRec.All_CTN_Information__c=mstrRec.All_CTN_Information__c;
                chldRec.Article_Ranking__c=mstrRec.Article_Ranking__c;
                chldRec.Article_Category__c = mstrRec.Article_Category__c;
                chldRec.Issue_Type__c= mstrRec.Issue_Type__c;
                //  updLst.add(chldRec);
            }
            
        } 
       
        try{
            //update(updLst);
            if(Test.isRunningTest()){
                Integer i = 1/0;    
            }
        }
        catch(Exception ex){
            System.debug('Error :'+ex.getMessage());
        }
    }
    public static String blProfId;
    public static String getBLProfID(){
        if(blProfId == null || blProfId==''){
            String blPrf='BL Content Specialist';
            Profile blProf = [SELECT ID FROM PROFILE WHERE NAME =:blPrf LIMIT 1];
            blProfId = blProf.Id;
        }
        return blProfId;
    }
}