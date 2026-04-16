@isTest
public class B2C_KM_UpdateOwnerControllerTestNew
{
 static testMethod void TestDraftArticle()
  
  {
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
        
         
          list <Knowledge_Article__kav> kaRecordList1 = new list <Knowledge_Article__kav>(); 
    Knowledge_Article__kav kaRecord = new Knowledge_Article__kav();
            kaRecord.Title = 'Testarticle9985';
            kaRecord.body1__c = 'Testarticle9985';
            kaRecord.UrlName = 'Testarticle9985';
            kaRecord.All_CTN_Information__c = 'SC1981/0, HD7810/12';
            kaRecord.Article_category__c = 'Instructions';        
            kaRecord.Issue_Type__c = 'Repair';     
            kaRecord.Article_Ranking__c = '50'; 
            kaRecord.Language = 'en_US';
            kaRecord.Grant_Group__c = 'Woox';
            kaRecord.Owner__c= Userinfo.getUserid();
            kaRecord.Video1__c = 'https://example.com/video.mp4';          
            kaRecord.Image1__c = 'https://example.com/Image.jpeg';  
            kaRecordList1.add(kaRecord);
             System.runAs(usr){
             //Test.startTest();  
            insert kaRecordList1; 
             Knowledge_Article__kav kaNew = [Select Id, KnowledgeArticleId,Article_category__c ,Owner__c From Knowledge_Article__kav Where Id=:kaRecordList1[0].Id];
            KbManagement.PublishingService.publishArticle(kaNew.KnowledgeArticleId , true);
             B2C_KM_UpdateOwnerControllerBatch bt = new B2C_KM_UpdateOwnerControllerBatch(newOwnr.Id,usr.Id);
            //bt.start(null);
            //bt.execute(null,kaRecordList1);
            database.executeBatch(bt,1);
            //bt.finish(null);
            //Test.stopTest();
            }
            
            }
           }