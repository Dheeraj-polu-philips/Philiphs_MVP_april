/**********************************************************************
Author : Sameer Rath
Project: Oral Health care
Sprint: SP_2040, 7:30:1 OHC
Description: This is the test class for BP_SegmentationAnalysis class where 
Account Segmentation based on the revenue filteration set up by business owners. 
*************************************************************************/
@istest
public with sharing class BP_SegmentationAnalysis_Test {
    
    public static final String salesGrp = 'Discus Domestic';

    
    @testSetup static void setup() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcUser=BP_TestSetup.createUser('OHC', 'Integration User', pf.Id);
        ohcUser.BP_Market__c='NAM';
        insert ohcUser;
        
        System.runAs(ohcUser)
        {
            //insert Account
            List<Account> accList=BP_TestSetup.ohcAccount();
            accList[0].BP_Market__c='NAM';
            accList[1].BP_Market__c='NAM';
            accList[2].BP_Market__c='NAM';
            accList[3].BP_Market__c='NAM';
            accList[0].BP_Sales_Group__c = salesGrp;
            accList[0].BP_Customer_Type__c = 'Domestic Dentist';
            accList[1].BP_Sales_Group__c = salesGrp;
            accList[1].BP_Customer_Type__c='Lecturer';
            accList[2].BP_DSO_ID__c='111001';
            insert accList;   
            
            // insert pricebook
            Pricebook2 pb = new Pricebook2(name='BP_PriceBook',isActive=true); 
            insert pb;
            
            //insert orders
            List<order> ordList = new List<order>();
            ordList.add(BP_TestSetup.ohcOrder(accList[2].id,'0001',pb.id));
            ordList.add(BP_TestSetup.ohcOrder(accList[2].id,'0002',pb.id));
            ordList.add(BP_TestSetup.ohcOrder(accList[0].id,'0003',pb.id));
            ordList.add(BP_TestSetup.ohcOrder(accList[0].id,'0004',pb.id));
            insert ordList;
            
            //insert product
            Id pricebookId = Test.getStandardPricebookId();
            product2 pr = BP_TestSetup.ohcProduct('7504257');
            insert pr;
            
            // insert PricebookEntry
            List<PricebookEntry> priceList = new list<PricebookEntry>();
            priceList.add(new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = pr.Id,UnitPrice = 10000, IsActive = true));
            priceList.add(new PricebookEntry(Pricebook2Id = pb.Id, Product2Id = pr.Id,UnitPrice = 10000, IsActive = true));
            insert priceList;
            
            List<PricebookEntry> tempPBE = [SELECT id FROM PricebookEntry where Product2.BP_Part_No__c = '7504257' and Pricebook2.Name = 'BP_PriceBook'];
            
            // insert order item
            list<orderItem> orlList = new list<orderItem>();
            DateTime dt= Datetime.now().addDays(-120);
            DateTime dt1= dt.addDays(-365);
            orlList.add(BP_TestSetup.ohcOrderItem(dateMakerSeg(dt,true),dateMakerSeg(dt,false),tempPBE[0].id,'10001-1',pr.Id,ordList[0].Id));
            orlList.add(BP_TestSetup.ohcOrderItem(dateMakerSeg(dt,true),dateMakerSeg(dt,false),tempPBE[0].id,'10002-1',pr.id,ordList[2].id));
            orlList.add(BP_TestSetup.ohcOrderItem(dateMakerSeg(dt1,true),dateMakerSeg(dt1,false),tempPBE[0].id,'10001-1',pr.id,ordList[1].id));
            orlList.add(BP_TestSetup.ohcOrderItem(dateMakerSeg(dt1,true),dateMakerSeg(dt1,false),tempPBE[0].id,'10002-1',pr.id,ordList[3].id));
            orlList[0].BP_Net_Ext__c = 800;  
            orlList[1].BP_Net_Ext__c = 1500; 
            orlList[2].BP_Net_Ext__c = 1000;
            orlList[3].BP_Net_Ext__c = 500;
            insert orlList;
            
            list<BP_Segmentation__c> segList = new list<BP_Segmentation__c>();
            segList.add(new BP_Segmentation__c(BP_Execution_Order__c=1,BP_Type__c='DSO', BP_Tier__c='Tier 1', BP_Market__c='NAM', BP_CY_Low__c=700,BP_Growth_Low__c=60));
            segList.add(new BP_Segmentation__c(BP_Execution_Order__c=1,BP_Type__c='Speciality', BP_Tier__c='Tier 2', BP_Market__c='NAM', BP_CY_Low__c=1000,BP_Growth_Low__c=60));
            insert segList;
        }
    }     
    
    // this method will preapre a dates
    static string dateMakerSeg(DateTime dt, boolean flag)
    {
        if(flag){
            return dt.year()+'-'+dt.month()+'-'+dt.day()+' '+dt.hour()+':'+dt.minute()+':'+dt.second();
        }
        else{
            return dt.year()+'-'+dt.month()+'-'+dt.day()+'-'+dt.hour()+'-'+dt.minute()+'-'+dt.second();
        }
    }
    @isTest
    static void segmentationTest()
    {
        Test.startTest();
        database.executeBatch(new BP_SegmentationBatchProcess('NAM','All'));        
        Test.stopTest();
        for(account acc:[select BP_Segmentation__c from account where bp_is_ohc_account__c = true]){
            system.debug(acc.BP_Segmentation__c);
        }
    }
    
    
    //US 3548457 Start
    @isTest
    static void segmentationTesting()
    {
         List<Account> accList=BP_TestSetup.ohcAccount();
            accList[0].BP_Market__c='NAM';
            accList[1].BP_Market__c='NAM';
            accList[2].BP_Market__c='NAM';
            accList[3].BP_Market__c='NAM';
            accList[0].BP_Sales_Group__c = salesGrp;
            accList[0].BP_Customer_Type__c = 'Domestic Dentist';
            accList[1].BP_Sales_Group__c = salesGrp;
            accList[1].BP_Customer_Type__c='Lecturer';
            accList[2].BP_DSO_ID__c='111001';
            insert accList;   
            
            Set<id> accIdSet = new Set<Id>();
            for(Account ac :accList){
                accIdSet.add(ac.id); 
            } 
        
        list<BP_Segmentation__c> segList = new list<BP_Segmentation__c>();
        segList.add(new BP_Segmentation__c(BP_Execution_Order__c=1,BP_Type__c='DSO', BP_Tier__c='Tier 1', BP_Market__c='NAM', BP_CY_Low__c=700,BP_Growth_Low__c=60));
        segList.add(new BP_Segmentation__c(BP_Execution_Order__c=1,BP_Type__c='Speciality', BP_Tier__c='Tier 2', BP_Market__c='NAM', BP_CY_Low__c=1000,BP_Growth_Low__c=60));
        insert segList;
        
        Test.startTest();     
        BP_SegmentationAnalysis batchProcess = new BP_SegmentationAnalysis('NAM');   
        batchProcess.calculateAccountSegemenation(accList,'NAM');
        batchProcess.accountSegementaion(accIdSet,'Speciality');
        Test.stopTest();
    }//US 3548457 END
    

}