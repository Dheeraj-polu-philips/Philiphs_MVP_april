public without sharing class B2C_PTP_AddFilesRecordController {
    
    public list<ContentDocumentLink> contDocumentList {get; set;}
    public string delFileRecord {get; set;}
    public boolean flag {get; set;}
    public String product_test_record;
    //public boolean reloadFlag {get; set;}
    //public boolean errorFlag {get; set;}

    public B2C_PTP_AddFilesRecordController (){
        product_test_record=ApexPages.CurrentPage().getParameters().get('Id');
        system.debug(product_test_record);
        if(product_test_record != null){
        
           contDocumentList = new list<ContentDocumentLink>();
           // contDocumentList = [SELECT ContentType,Description,Id,Name,ParentId FROM Attachment where Description='video/image' and ParentId =:productTest.Id ];
            contDocumentList = [SELECT id, LinkedEntityId, ContentDocument.title,ContentDocument.Description, ContentDocument.Id,ContentDocument.FileType FROM ContentDocumentLink where LinkedEntityId=:product_test_record and (ContentDocument.FileType = 'jpg' or ContentDocument.FileType = 'jpeg' or ContentDocument.FileType = 'png' or ContentDocument.FileType = 'gif' or ContentDocument.FileType = 'bmp' or ContentDocument.FileType = 'mp4')];
            
            if(contDocumentList.size() >0)
                flag =  true;
            else
                flag =  false;
        }
        //reloadFlag = false;
    }
    
    //delete the image/video on VF page and file object
    public PageReference removeFileRecord() {
        try{
            list<FeedItem> deleteFeedItem = new list<FeedItem>();
            system.debug(delFileRecord);
            ContentVersion conVerDelete = [ SELECT id ,ContentDocumentId FROM ContentVersion where ContentDocumentId=:delFileRecord];
            
            
            ContentDocument contDocDelete = new ContentDocument ();
            contDocDelete.id =  delFileRecord;
            
            
            for(FeedItem fItem : [ SELECT Id,RelatedRecordId FROM FeedItem where parentid=:product_test_record ]){
                system.debug(fItem.RelatedRecordId);
                if(fItem.RelatedRecordId == conVerDelete.id){
                    deleteFeedItem.add(fItem);
                    
                }
            }
            delete contDocDelete;
            if(deleteFeedItem.size() > 0){
                delete deleteFeedItem;
            }
            
            // contDocumentList =[SELECT ContentType,Description,Id,Name,ParentId FROM Attachment where Description='video/image' and ParentId =:productTest.Id ];
            contDocumentList = [SELECT id, LinkedEntityId, ContentDocument.title,ContentDocument.Description, ContentDocument.Id,ContentDocument.FileType FROM ContentDocumentLink where LinkedEntityId=:product_test_record and (ContentDocument.FileType = 'jpg' or ContentDocument.FileType = 'jpeg' or ContentDocument.FileType = 'png' or ContentDocument.FileType = 'gif' or ContentDocument.FileType = 'bmp' or ContentDocument.FileType = 'mp4')];
            if(contDocumentList.size() >0)
                flag =  true;
            else
                flag =  false;
                
               // errorFlag = false;
            
        }
        catch(Exception exc){
            //catch any exception 
          
            String exceptionMessage = exc.getMessage();
            system.debug('-----> exceptionMessage  in catch'+exceptionMessage);
            //ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , exceptionMessage ));
        }finally { 
            delFileRecord = null;                                  
            
        }  
        
        return null;
    }
    
    
}