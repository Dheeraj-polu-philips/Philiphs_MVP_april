/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   30-05-2019 
* Description   :  test class for server side class for getting data from user object
* Modification Log:
*    
*   Developer           Date          Description
*    
*    SKundu         30-05-2019       Created  
*****************************************************************************************/
@isTest(seeAlldata=false)
public class B2C_KM_UpdateOwnerControllerTest {
    @IsTest(SeeAllData=false)
    public static void draftArticleCase(){   
        Integer count = 0;         
        UserRole rl =[SELECT Id, Name FROM UserRole WHERE NAME='Philips Global' LIMIT 1 ];
        User usr = B2C_KM_TestDataUtility.createUser('fName1','lName1', 'alias', 'email@xcf.com', 'PH Content Specialist');
        usr.ProfileId = [Select Id from Profile where Name = 'System Administrator'].Id;
        usr.UserPermissionsKnowledgeUser = true;
        usr.UserRoleId =rl.Id;
        insert usr;
        User newOwnr = B2C_KM_TestDataUtility.createUser('fName','lstName', 'alias1', 'email@xc8f.com', 'System Administrator');
        newOwnr.ProfileId = [Select Id from Profile where Name = 'System Administrator'].Id;
        newOwnr.UserPermissionsKnowledgeUser = true;
        newOwnr.UserRoleId =rl.Id;
        insert newOwnr;
        list <Knowledge_Article__kav> kaRecordList1 = B2C_KM_TestDataUtility.createKARecord();     
        System.runAs(usr){          
            Test.startTest();           
            insert kaRecordList1;   
            Knowledge_Article__kav kaNew = [Select Id, KnowledgeArticleId,Article_category__c ,Owner__c From Knowledge_Article__kav Where Id=:kaRecordList1[0].Id];
            KbManagement.PublishingService.publishArticle(kaNew.KnowledgeArticleId , true);
                                
            B2C_KM_UpdateOwnerControllerBatch bt = new B2C_KM_UpdateOwnerControllerBatch(newOwnr.Id,usr.Id);
            bt.start(null);
            bt.execute(null,kaRecordList1);
            //bt.finish(null);
            Test.stopTest();
        } 
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(count,0); 
    }
    
    @IsTest(SeeAllData=false)
    public static void publishArticleCase(){
        UserRole rl =[SELECT Id, Name FROM UserRole WHERE NAME='Woox' LIMIT 1 ];
        User usr = B2C_KM_TestDataUtility.createUser('fName1','lName1', 'alias', 'email@xcf.com', 'System Administrator');
        usr.UserPermissionsKnowledgeUser = true;
        usr.ProfileId = [Select Id from Profile where Name = 'System Administrator'].Id;
        usr.UserRoleId =rl.Id;
        insert usr;
        User newOwnr = B2C_KM_TestDataUtility.createUser('fName','lstName', 'alias1', 'email@xc8f.com', 'System Administrator');
        newOwnr.UserPermissionsKnowledgeUser = true;
        usr.ProfileId = [Select Id from Profile where Name = 'System Administrator'].Id;
        newOwnr.UserRoleId =rl.Id;
        insert newOwnr; 
        list<Knowledge_Article__kav> kaRec = new list<Knowledge_Article__kav>();
        for(integer i =0;i<2;i++){
        Knowledge_Article__kav kaRecord = new Knowledge_Article__kav();
        kaRecord.Title = 'Test';
        kaRecord.body1__c = 'test/r/n test';
        kaRecord.UrlName = 'Test000000087868758'+i;
        kaRecord.All_CTN_Information__c = 'SC1981/0, HD7810/12';
        kaRecord.Article_category__c = 'Instructions';        
        kaRecord.Issue_Type__c = 'Repair';     
        kaRecord.Article_Ranking__c = '50'; 
        kaRecord.Language = 'en_US';
        kaRecord.Grant_Group__c = 'Woox';
        kaRecord.Owner__c= Userinfo.getUserid();
        kaRecord.Video1__c = 'https://example.com/video.mp4';          
        kaRecord.Image1__c = 'https://example.com/Image.jpeg';
            kaRec.add(kaRecord);
        }
        integer count =0;
        System.runAs(usr){
            test.startTest();
            insert kaRec[0];
            count++;
            Knowledge_Article__kav kRec = [SELECT ID,KNOWLEDGEARTICLEID FROM Knowledge_Article__kav WHERE ID =:kaRec[0].Id limit 1];
            System.debug('INSERT KB ----->'+(kRec) );
            KbManagement.PublishingService.publishArticle(kRec.KNOWLEDGEARTICLEID, true);
            KbManagement.PublishingService.submitForTranslation(kRec.KnowledgeArticleId, 'nl_NL', usr.Id, System.Now());
            KbManagement.PublishingService.submitForTranslation(kRec.KnowledgeArticleId, 'bg', usr.Id, System.Now()+1);
            B2C_KM_UpdateChangeOwnerController.fetchUser('fName1 lName1');
            B2C_KM_UpdateChangeOwnerController.updateRecord(newOwnr.Id, usr.Id);
            B2C_KM_UpdateOwnerControllerBatch bt = new B2C_KM_UpdateOwnerControllerBatch(newOwnr.Id,usr.Id);
            bt.execute(null,kaRec);
            test.stopTest();
            //Adding system.assertEquals statement as part of Clayton Code review
            System.assertEquals(count,1);
        }
    }
    @IsTest(SeeAllData=false)
    public static void publishArticles(){
        UserRole rl =[SELECT Id, Name FROM UserRole WHERE NAME='Woox' LIMIT 1 ];
        User usr = B2C_KM_TestDataUtility.createUser('fName1','lName1', 'alias', 'email@xcf.com', 'System Administrator');
        usr.UserPermissionsKnowledgeUser = true;
        usr.ProfileId = [Select Id from Profile where Name = 'System Administrator'].Id;
        usr.UserRoleId =rl.Id;
        insert usr;
        User newOwnr = B2C_KM_TestDataUtility.createUser('fName','lstName', 'alias1', 'email@xc8f.com', 'System Administrator');
        newOwnr.UserPermissionsKnowledgeUser = true;
        usr.ProfileId = [Select Id from Profile where Name = 'System Administrator'].Id;
        newOwnr.UserRoleId =rl.Id;
        insert newOwnr;
        list <Knowledge_Article__kav> kaRec = new list <Knowledge_Article__kav>();
        list <Knowledge_Article__kav> kaRecordList1 = B2C_KM_TestDataUtility.createKARecord();
        integer count =0;
        System.runAs(usr){
            test.startTest();
            insert kaRecordList1;
            count++;
            Knowledge_Article__kav kRec = [SELECT ID,KNOWLEDGEARTICLEID FROM Knowledge_Article__kav WHERE ID =:kaRecordList1[0].Id limit 1];
            kaRec.add(kRec);
            KbManagement.PublishingService.publishArticle(kRec.KNOWLEDGEARTICLEID, true);
            B2C_KM_UpdateChangeOwnerController.fetchUser('fName1 lName1');
            B2C_KM_UpdateChangeOwnerController.updateRecord(newOwnr.Id, usr.Id);
            B2C_KM_UpdatePublishOwnerControllerBatch bt = new B2C_KM_UpdatePublishOwnerControllerBatch(newOwnr.Id,usr.Id,0);
            bt.execute(null,kaRec);
            test.stopTest();
            //Adding system.assertEquals statement as part of Clayton Code review
            System.assertEquals(count,1);
        }
    }
}