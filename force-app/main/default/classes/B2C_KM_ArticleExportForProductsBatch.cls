/**
@Classname        :  B2C_KM_ArticleExportForProductsBatch
@Description      :  This class is written to generate the XML of Articles related to Products which are active from today.
@Author           :  Sujit
@Last Modified:   :  17-12-2020
@Last Modified:   :  05-05-2022 - Piyush Sharma - US 1977004 :KM: PROD Issue: Issue on Automated process for generating the XML.
**/

global class B2C_KM_ArticleExportForProductsBatch implements Schedulable,Database.Batchable<sObject>,Database.Stateful
{
    global static Boolean isInArticleExportForProductsBatch = false;
    global Set<String> ProductActiveFromToday;
    global List<KnowledgeArticle> listKM = new List<KnowledgeArticle>();
    global B2C_KM_ArticleExportForProductsBatch(){  
        ProductActiveFromToday = new Set<String> ();
        List<Product2> activeProdsFromToday = [SELECT Id,Locale__c,Name,StartOfPublication__c,StartOfSales__c FROM Product2 WHERE StartOfPublication__c= TODAY];
        for(Product2 prod : activeProdsFromToday){
            ProductActiveFromToday.add(prod.Name);
        }
    }
    
    global List<KnowledgeArticle> start(Database.BatchableContext BC) 
    {
        if(ProductActiveFromToday.size()>0)
        {
            listKM = [Select Id from KnowledgeArticle where MasterLanguage='en_US']; 
        }
        else
        {
            return NULL;
        }      
       return listKM;
    }
    //Batch Scheduler Execute Method
    global void execute(SchedulableContext SC)
    {
        B2C_KM_ArticleExportForProductsBatch batchInstance = new B2C_KM_ArticleExportForProductsBatch();
        database.executebatch(batchInstance,1);
    }
    
    //Execute method 
    global void execute(Database.BatchableContext BC, List<KnowledgeArticle > scope) 
    {
        List<Id> kaId = new List<Id>();
        Set<Id> validIds = new Set<Id>();
        Map<Id,KnowledgeArticle> kaMap = new Map<Id,KnowledgeArticle>();
        for(KnowledgeArticle rec : scope){
            kaId.Add(rec.Id);
            kaMap.put(rec.Id,rec);
        }   
        List<Knowledge_Article__kav> kavRec = [Select Id, All_CTN_Information__c,KnowledgeArticleId  from Knowledge_Article__kav 
                        where KnowledgeArticleId in: kaId  and PublishStatus=:'Online' and IsVisibleInPkb=:True  AND 
                               (RecordType.Name != 'Work Instructions'AND RecordType.Name != 'Work Instruction' AND RecordType.Name != 'Terminology')];
        Boolean generateXML = false;
        for(Knowledge_Article__kav rec: kavRec){
            for(String prodName : ProductActiveFromToday){
                // US 1977004 - Null check was not exist. Due to this code was failed.
                if(rec.All_CTN_Information__c != null && rec.All_CTN_Information__c.contains(prodName)){
                    generateXML = true;
                    validIds.add(rec.KnowledgeArticleId);
                    break;
                }
            }
        }
        if(validIds !=null && validIds.size()>0){
            List<KnowledgeArticle> kaForXML = new List<KnowledgeArticle>();
            for(Id valId : validIds){
                kaForXML.add(kaMap.get(valId));
            }
            if(generateXML == true && kaForXML!=null && kaForXML.size()>0)
            {
                B2C_KM_ArticleExportForProductsBatch.isInArticleExportForProductsBatch = True;
                B2C_KM_ArticleXMLGeneration XMLgeneration = new B2C_KM_ArticleXMLGeneration();
                XMLgeneration.KMArticleXMLGeneration(kaForXML);
            }
        }
        
        
    }   
    //Finish method  
    global void finish(Database.BatchableContext BC) 
    {
        
        AsyncApexJob AsyncApexJob  = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email,CreatedDate FROM AsyncApexJob WHERE Id =:BC.getJobId()];
        if(AsyncApexJob.NumberOfErrors == 0)
        {
            //Update only when the whole batch runs.
        }
    }
    
}