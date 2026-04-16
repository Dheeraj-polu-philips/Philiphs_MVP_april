/****************************************************************************************
* Create By     :   Sujit
* Create Date   :   16-Jul-2018
* Description   :   Batch Class to update Article category and Product category data categories on existing articles
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Sujit          16-Jul-2018       Created  
*****************************************************************************************/

global class B2c_Batch_Upd_KM_Article_Product_Cat_XC implements Database.Batchable<sObject>{
 global List<KnowledgeArticle> listKM = new List<KnowledgeArticle>();
 global List<KnowledgeArticle> start(Database.BatchableContext BC)
    {        
        listKM = [Select Id from KnowledgeArticle where MasterLanguage='en_US']; 
        return listKM;
    }
   
    global void execute(Database.BatchableContext BC, List<KnowledgeArticle> scope)
    {              
        List<Knowledge_Article__KAV> LstArticle = new List<Knowledge_Article__KAV>(); 
        Set<Id> SetofKnowledgeArticleId = new Set<Id>();
        for(KnowledgeArticle kav : scope)
        {
          SetofKnowledgeArticleId.add(kav.Id );
          
        }       
         LstArticle = [Select VersionNumber,PublishStatus,Internal_Comments__c,URLName,Business_Group_Code__c, Business_Unit_Code__c, Main_Article_Group_Code__c,Summary,Issue_Type__c,Article_Ranking__c,Article_Category__c,IsMasterLanguage ,KnowledgeArticleId ,ArticleNumber,MasterVersionId,Language,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid,title1__c,body1__c,Scene7_Image1__c,Attachment1__c,Alt_Tag_Attachment1__c,Image1__c,Alt_Tag_Image1__c,Video1__c,title2__c,body2__c,Scene7_Image2__c,Attachment2__c,Alt_Tag_Attachment2__c,Image2__c,Alt_Tag_Image2__c,Video2__c,title3__c,body3__c,Scene7_Image3__c,Attachment3__c,Alt_Tag_Attachment3__c,Image3__c,Alt_Tag_Image3__c,Video3__c,title4__c,body4__c,Scene7_Image4__c,Attachment4__c,Alt_Tag_Attachment4__c,Image4__c,Alt_Tag_Image4__c,Video4__c,title5__c,body5__c,Scene7_Image5__c,Attachment5__c,Alt_Tag_Attachment5__c,Image5__c,Alt_Tag_Image5__c,Video5__c,
                        title6__c,Body0__c,body6__c,Scene7_Image6__c,Attachment6__c,Alt_Tag_Attachment6__c,Image6__c,Alt_Tag_Image6__c,Video6__c,title7__c,body7__c,Scene7_Image7__c,Attachment7__c,Alt_Tag_Attachment7__c,Image7__c,Alt_Tag_Image7__c,Video7__c,title8__c,body8__c,Scene7_Image8__c,Attachment8__c,Alt_Tag_Attachment8__c,Image8__c,Alt_Tag_Image8__c,Video8__c,title9__c,body9__c,Scene7_Image9__c,Attachment9__c,Alt_Tag_Attachment9__c,Image9__c,Alt_Tag_Image9__c,Video9__c,title10__c,body10__c,Scene7_Image10__c,Attachment10__c,Alt_Tag_Attachment10__c,Image10__c,Alt_Tag_Image10__c,Video10__c,
                        title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Alt_Tag_Attachment11__c,Image11__c,Alt_Tag_Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,Alt_Tag_Attachment12__c,Image12__c,Alt_Tag_Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Alt_Tag_Attachment13__c,Image13__c,Alt_Tag_Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Alt_Tag_Attachment14__c,Image14__c,Alt_Tag_Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Alt_Tag_Attachment15__c,Image15__c,Alt_Tag_Image15__c,Video15__c,
                        title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Alt_Tag_Attachment16__c,Image16__c,Alt_Tag_Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Alt_Tag_Attachment17__c,Image17__c,Alt_Tag_Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Alt_Tag_Attachment18__c,Image18__c,Alt_Tag_Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,Attachment19__c,Alt_Tag_Attachment19__c,Image19__c,Alt_Tag_Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Alt_Tag_Attachment20__c,Image20__c,Alt_Tag_Image20__c,Video20__c,                                     
                        Main_Atachment__c,Alt_Tag_Attachment__c,Alt_Tag_Image__c,Main_Image__c,Main_Image_Scene__c,Main_Video__c,All_CTN_Information__c,Product_Descriptor1__r.Descriptor_Code__c,Product_Descriptor1__c,Product_Descriptor2__c,Product_Descriptor3__c,Product_Descriptor4__c,Product_Descriptor5__c,Product_Descriptor2__r.Descriptor_Code__c,Product_Descriptor3__r.Descriptor_Code__c,Product_Descriptor4__r.Descriptor_Code__c,Product_Descriptor5__r.Descriptor_Code__c from Knowledge_Article__kav where KnowledgeArticleId in: SetofKnowledgeArticleId  and PublishStatus=:'Online' and IsMasterLanguage=true ];
        List<Id> idLst = new List<Id>();
        for(Knowledge_Article__kav kk: LstArticle)
        {
            idLst.add(kk.id);
        }
        system.debug('Ids are ******'+idLst);
        Boolean isValid = false;
        for(Knowledge_Article__DataCategorySelection dks: [SELECT id,DataCategoryGroupName,DataCategoryName FROM Knowledge_Article__DataCategorySelection 
                                                           WHERE ParentId in: idLst])
        {
            //checking for the data category group. 
            if(dks.DataCategoryGroupName == 'Grant_Group')
            {
                if(dks.DataCategoryName == 'Philips_PH')
                {
                    isValid = true;
                }
            }
        }
        if(isValid == false)
            return;
        List<Knowledge_Article__DataCategorySelection> kADCSLst = new List<Knowledge_Article__DataCategorySelection>();
        //List<String> delRecs = new List<String>();
        //List<Knowledge_Article__kav> kArticle = [SELECT ID,Article_category__c,ArticleType FROM Knowledge_Article__kav 
                                       //WHERE Id IN: kMA];
       
         //logic to prepare create data category list                       
        for(Knowledge_Article__kav kak: [SELECT ID,Article_category__c FROM Knowledge_Article__kav 
                                       WHERE Id IN: idLst])
        {
            if(kak.Article_category__c != null)
            {
                Knowledge_Article__DataCategorySelection kADCS = new Knowledge_Article__DataCategorySelection();
                kADCS.ParentId = kak.Id;
                kADCS.DataCategoryGroupName = 'Article_Category';
                //converting label into api name 
                String artType = kak.Article_category__c.replace(' ','_');
                kADCS.DataCategoryName = artType;
                
                kADCSLst.add(kADCS);
            }
        }
        List<Knowledge_Article__DataCategorySelection> delRecords = new List<Knowledge_Article__DataCategorySelection>();
        //logic to prepare delete records
        for(Knowledge_Article__DataCategorySelection dks: [SELECT id,DataCategoryGroupName FROM Knowledge_Article__DataCategorySelection 
                                                           WHERE ParentId in: idLst])
        {
            //checking for the data category group. 
            if(dks.DataCategoryGroupName == 'Article_Category')
            {
                delRecords.add(dks);
            }
        }
        //system.debug('dks**'+delRecords);
        //logic to insert/delete records based on size
        try
        {
            if(delRecords.size()>0)
            {
                database.DeleteResult[] rrr = database.delete(delRecords);
            }        
            
          if(kADCSLst.size()>0)
            {
                 database.SaveResult[] res = database.insert(kADCSLst);
            }
        }
        catch(exception e)
        {
            system.debug('error'+e);
        }
        
        
        //For Prod Category
        //system.debug('kMA***'+kMA);
        List<Knowledge_Article__DataCategorySelection> kADCSLst1 = new List<Knowledge_Article__DataCategorySelection>();
        //List<String> delRecs = new List<String>();
        List<String> magCodeLst = new List<String>();
        for(Knowledge_Article__kav kak: [SELECT Main_Article_Group_Code__c FROM Knowledge_Article__kav 
                                       WHERE Id IN: idLst])
        {
          magCodeLst.add(kak.Main_Article_Group_Code__c);
        }
        
        map<String,String> magCodeMap = new map<String,String>();
        for(MAG_Product_Category_Mapping__c pcm: [select Product_Group__c,MAG_Code__c from 
                                                  MAG_Product_Category_Mapping__c  where 
                                                  MAG_Code__c in: magCodeLst])
        {
            magCodeMap.put(pcm.MAG_Code__c, pcm.Product_Group__c);
        }
           
        //logic to prepare create data category list                                     
        for(Knowledge_Article__kav kak: [SELECT ID,Article_category__c,Main_Article_Group_Code__c 
                                         FROM Knowledge_Article__kav WHERE Id IN: idLst])
        {
            if(kak.Main_Article_Group_Code__c!=null)
            {
                Knowledge_Article__DataCategorySelection kADCS = new Knowledge_Article__DataCategorySelection();
                kADCS.ParentId = kak.Id;
                kADCS.DataCategoryGroupName = 'Product_Category';
                String artType;
                if(magCodeMap.containsKey(kak.Main_Article_Group_Code__c))                
                    artType = magCodeMap.get(kak.Main_Article_Group_Code__c).replace(' ','_');
                else
                    continue;
                kADCS.DataCategoryName = artType;
                system.debug('**kak**'+kak.Article_category__c);
              
                kADCSLst1.add(kADCS);
                //delRecs.add(kak.Id);
            }
        }
        //system.debug('kADCSLst1'+kADCSLst1);
        List<Knowledge_Article__DataCategorySelection> delRecords1 = new List<Knowledge_Article__DataCategorySelection>();
        //logic to prepare delete records
        for(Knowledge_Article__DataCategorySelection dks: [SELECT id,DataCategoryGroupName FROM Knowledge_Article__DataCategorySelection 
                                                           WHERE ParentId in: idLst])
        {
            if(dks.DataCategoryGroupName == 'Product_Category')
            {
                delRecords1.add(dks);
            }
        }
        //system.debug('dks**'+delRecords1);
        //logic to insert/delete records based on size
        try
        {
            if(delRecords1.size()>0)
            {
                database.DeleteResult[] rrr = database.delete(delRecords1);
            }        
            
          if(kADCSLst1.size()>0)
            {
                
                 database.SaveResult[] res = database.insert(kADCSLst1);
                system.debug('res**'+kADCSLst1);
                
            }
        }
        catch(exception e)
        {
            system.debug('error'+e);
        }
    }

    global void finish(Database.BatchableContext BC){}    
}