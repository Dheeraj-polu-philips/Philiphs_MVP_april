/**
@Classname :       B2C_DeleteRecord_ArticleViewTest 
@Description :     This test class is written to cover B2C_KM_ArticleExportBatch. 
@Author:           Meeta Pramanik
@Last Modified:    09/12/2015
**/

@isTest(SeeAllData=false)
public class   B2C_DeleteRecord_ArticleViewTest {
    static TestMethod void getDeleteRecordTest(){
      
        list<Article_View__c> artList = new list<Article_View__c>();
        Article_View__c aview = new Article_View__c();
        //aview.Name = 'Test View';
        insert aview;
        artList.add(aview);    
        
        test.startTest();
        B2C_DeleteRecord_ArticleView  con = new B2C_DeleteRecord_ArticleView();
        Database.BatchableContext BC;       
        con.execute(BC,artList );
        Id batchprocessid = Database.executeBatch(con, 200); 
        SchedulableContext SC;
        con.execute(SC); 
        test.stopTest();
    }
}