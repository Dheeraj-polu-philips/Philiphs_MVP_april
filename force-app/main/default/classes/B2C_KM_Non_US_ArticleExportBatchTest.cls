@isTest
public class B2C_KM_Non_US_ArticleExportBatchTest {
    
    
    @isTest
    public static void generateXMLTest() {
        System.runAs(new User(Id = UserInfo.getUserId())){
            // Create a custom setting record for datetime
            B2C_KM_DateTime__c dateTimeVal = new B2C_KM_DateTime__c(
                Name = 'BatchTime',
                B2C_KM_Non_US_Batch_Time__c = System.now().addDays(-1)
            );
            insert dateTimeVal;
        }
            //Added By Nithin
            B2C_Data_Category__c  dc1 = new B2C_Data_Category__c();
            dc1.Name = 'Journey';
            dc1.B2C_KM_XML_Path__c = 'Journey/All';
            dc1.B2C_API_Name__c = 'Journey';
            dc1.B2C_Active__c = true;
            insert dc1;
            
            B2C_Data_Category__c  dc2 = new B2C_Data_Category__c();
            dc2.Name = 'Countries';
            dc2.B2C_KM_XML_Path__c = 'Countries/All';
            dc2.B2C_API_Name__c = 'Countries';
            dc2.B2C_Active__c = true;
            INSERT dc2;
            
            B2C_Data_Category__c  dc3 = new B2C_Data_Category__c();
            dc3.Name = 'Americas';
            dc3.B2C_Parent_Data_Category__c = dc2.Id;
            dc3.B2C_KM_XML_Path__c = 'Countries/AMEC ';
            dc3.B2C_API_Name__c = 'AMEC ';
            dc3.B2C_Active__c = true;
            INSERT dc3; 
            
        //
        
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        Id recordTypeId = [Select Id from RecordType where Name = 'Support Article' AND sObjectType = 'Knowledge_Article__kav' limit 1].Id;
        for(Knowledge_Article__kav ka : kaRecordList){
            ka.RecordTypeId = recordTypeId;
            ka.B2C_Data_Categories__c = dc3.Id;
            ka.language = 'en_GB';
        }
        insert kaRecordList;
        
        Knowledge_Article__kav insertedTestkav = [Select id, KnowledgeArticleId, B2C_Data_Categories__c from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        
        KbManagement.PublishingService.publishArticle(insertedTestkav.KnowledgeArticleId , true);  
        test.startTest();              
        
        B2C_KM_Non_US_ArticleExportBatch batch = new B2C_KM_Non_US_ArticleExportBatch();
        Database.executeBatch(batch, 200);
        
        System.schedule('TestBatchSchedule', '0 0 12 * * ?', new B2C_KM_Non_US_ArticleExportBatch());
        
        test.stopTest();  
    }
    
}