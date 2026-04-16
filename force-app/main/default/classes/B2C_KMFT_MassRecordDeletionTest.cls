/**
@Classname        :  B2C_KMFT_MassRecordDeletionTest
@Description      :  This class covers  B2C_KMFT_MassRecordDeletionBatch.
@Author           :  Prasad
@Created:   :  10/28/2020
@Created By :  Prasad         909890-KM::Quarterly Deletion of "KM Features Tracking" Records
**/

@isTest 
public class B2C_KMFT_MassRecordDeletionTest 
{
    static testMethod void testMethod1() 
    {
        List<KM_Feature_Tracking__c> lstKmft= new List<KM_Feature_Tracking__c>();
        for(Integer i=0 ;i <200;i++)
        {
            KM_Feature_Tracking__c kmft = new KM_Feature_Tracking__c();
            kmft.Usability_Status__c ='Visited';
            lstKmft.add(kmft);
        }
        
        insert lstKmft;
        
        Test.startTest();

            B2C_KMFT_MassRecordDeletionBatch cb = new B2C_KMFT_MassRecordDeletionBatch();
            Database.QueryLocator ql = cb.start(null);
            cb.execute(null,lstKmft);
            cb.Finish(null);   
        Test.stopTest();
    }
}