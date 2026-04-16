/*****
ClassName:     B2C_ReprocessOutboundErrorLogsBatchTest 
Description:   This class is written for test coverage on B2C_ReprocessOutboundErrorLogsBatchClass class
Author:        Amarnath Mishra
Last Modified: 28st Jan 2016
*****/

@isTest
private class B2C_ReprocessOutboundErrorLogsBatchTest {

    //To Test B2C_ReprocessOutboundErrorLogsBatch based on Replacement Order Status values
    static testMethod void workOrderTest() {
    Account pAcc = B2C_TestDataUtility.getPersonAcc();
	Account workShop = B2C_TestDataUtility.getWorkShop();
    product2 prod = B2C_TestDataUtility.getWOProd();
    Asset pAsset = B2C_TestDataUtility.getWOAsset(pAcc, prod);
    Contact contacts = B2C_TestDataUtility.upadteSMSContact();	
    list<Case> lstROCases =  B2C_TestDataUtility.getROCase(prod,pAcc,workShop,pAsset);
    list<Case> toUpdateROCases =new list<Case>();
    Integer  i=0;
    	for(Case toUpdateCases :[SELECT Replacement_Order_Status__c,Work_Order_Status__c,External_Work_Order_Number__c FROM Case LIMIT 10]){
	    	if(i==0){
	    		toUpdateCases.Replacement_Order_Status__c = '111 - Order Sent to Supplier';
	    		toUpdateROCases.add(toUpdateCases);
	    	}
	    	else if(i==1){
	    		toUpdateCases.Work_Order_Status__c = '111 - Order created partly';
	    		toUpdateROCases.add(toUpdateCases);
	    	}
	    	else if(i==2){
	    		toUpdateCases.External_Work_Order_Number__c = 'A08372';
	    		toUpdateCases.Replacement_Order_Status__c = B2C_ReprocessOutboundErrorLogsBatch.ROS_000_STATUS;
	    		toUpdateROCases.add(toUpdateCases);
	    	}
	    	else if(i==3){
	    		toUpdateCases.Replacement_Order_Status__c = B2C_ReprocessOutboundErrorLogsBatch.ROS_R55_STATUS;
	    		toUpdateROCases.add(toUpdateCases);
	    	}
	    	else if(i==4){
	    		toUpdateCases.Work_Order_Status__c = '345 - Set delivered';
	    		toUpdateROCases.add(toUpdateCases);
	    	}
	    	i++;
   		 }
    update toUpdateROCases;
    
    	list<Case> toUpdateWithFinalValue = new list<Case>();
    	i=0;
    	for(Case caseValue:[SELECT Replacement_Order_Status__c,Work_Order_Status__c,External_Work_Order_Number__c FROM Case LIMIT 5]){
    			if(i==0){
    			caseValue.Replacement_Order_Status__c =B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
    			toUpdateWithFinalValue.add(caseValue);
    			}
            	else if(i==1 || i==2){
                caseValue.Work_Order_Status__c ='231 - Fault Not Observed';
    			caseValue.Replacement_Order_Status__c ='127 - Acknowledgement Received';
    			toUpdateWithFinalValue.add(caseValue);
           		 }
            	else {
    			caseValue.Work_Order_Status__c =B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
    			toUpdateWithFinalValue.add(caseValue);	
    			}
    			i++;
    	}
    	
    	update toUpdateWithFinalValue;
    	
    	list<Case> lstCases =  [SELECT id, CaseNumber, External_Work_Order_Number__c FROM Case];
    	list<Error_Log__c> lstErrorlogc = new list<Error_Log__c>();
    	
        Error_Log__c errorlog1 = new Error_Log__c ();
        errorlog1.Direction__c='Outbound';
        errorlog1.Country_Code__c ='NL';
        errorlog1.Error_Status__c ='New';
        errorlog1.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog1.Internal_ID__c =lstCases[0].CaseNumber;
        errorlog1.Operation_Type__c ='ORU';
        errorlog1.Source__c = 'E-care';
        
        Error_Log__c errorlog2 = new Error_Log__c ();
        errorlog2.Direction__c='Outbound';
        errorlog2.Country_Code__c ='NL';
        errorlog2.Error_Status__c ='New';
        errorlog2.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog2.External_ID__c =lstCases[1].CaseNumber ;
        errorlog2.Operation_Type__c ='ORU';
        errorlog2.Source__c = 'E-care';
            
        Error_Log__c errorlog3 = new Error_Log__c ();
        errorlog3.Direction__c='Outbound';
        errorlog3.Country_Code__c ='NL';
        errorlog3.Error_Status__c ='New';
        errorlog3.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog3.Internal_ID__c =lstCases[2].CaseNumber;
        errorlog3.Operation_Type__c ='ORU';
        errorlog3.Source__c = 'E-care'; 
            
        Error_Log__c errorlog4 = new Error_Log__c ();
        errorlog4.Direction__c='Outbound';
        errorlog4.Country_Code__c ='NL';
        errorlog4.Error_Status__c ='New';
        errorlog4.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog4.Internal_ID__c =lstCases[2].CaseNumber;
        errorlog4.Operation_Type__c ='ORU';
        errorlog4.Source__c = 'E-care';
            
        Error_Log__c errorlog5 = new Error_Log__c ();
        errorlog5.Direction__c='Outbound';
        errorlog5.Country_Code__c ='NL';
        errorlog5.Error_Status__c ='New';
        errorlog5.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog5.Internal_ID__c =lstCases[3].CaseNumber;
        errorlog5.Operation_Type__c ='ORU';
        errorlog5.Source__c = 'E-care';
        
        Error_Log__c errorlog6 = new Error_Log__c ();
        errorlog6.Direction__c='Outbound';
        errorlog6.Country_Code__c ='NL';
        errorlog6.Error_Status__c ='New';
        errorlog6.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog6.Internal_ID__c =lstCases[3].CaseNumber;
        errorlog6.Operation_Type__c ='ORU';
        errorlog6.Source__c = 'E-care';
        
        Error_Log__c errorlog7 = new Error_Log__c ();
        errorlog7.Direction__c='Outbound';
        errorlog7.Country_Code__c ='NL';
        errorlog7.Error_Status__c ='New';
        errorlog7.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog7.Internal_ID__c =lstCases[3].CaseNumber;
        errorlog7.Operation_Type__c ='ORU';
        errorlog7.Source__c = 'E-care';
        
        Error_Log__c errorlog8 = new Error_Log__c ();
        errorlog8.Direction__c='Outbound';
        errorlog8.Country_Code__c ='NL';
        errorlog8.Error_Status__c ='New';
        errorlog8.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog8.Internal_ID__c =lstCases[4].CaseNumber;
        errorlog8.Operation_Type__c ='ORU';
        errorlog8.Source__c = 'E-care';
        
        Error_Log__c errorlog9 = new Error_Log__c ();
        errorlog9.Direction__c='Outbound';
        errorlog9.Country_Code__c ='NL';
        errorlog9.Error_Status__c ='New';
        errorlog9.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog9.Internal_ID__c =lstCases[4].CaseNumber;
        errorlog9.Operation_Type__c ='ORU';
        errorlog9.Source__c = 'E-care';
        
        Error_Log__c errorlog10 = new Error_Log__c ();
        errorlog10.Direction__c='Outbound';
        errorlog10.Country_Code__c ='NL';
        errorlog10.Error_Status__c ='New';
        errorlog10.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog10.Internal_ID__c =lstCases[4].CaseNumber;
        errorlog10.Operation_Type__c ='ORU';
        errorlog10.Source__c = 'E-care';
        
        lstErrorlogc.add(errorlog1); 
        lstErrorlogc.add(errorlog2); 
        lstErrorlogc.add(errorlog3);    
        lstErrorlogc.add(errorlog4);
        lstErrorlogc.add(errorlog5);  
        lstErrorlogc.add(errorlog6);
        lstErrorlogc.add(errorlog7); 
        lstErrorlogc.add(errorlog8); 
        lstErrorlogc.add(errorlog9);    
        lstErrorlogc.add(errorlog10);
        
        insert lstErrorlogc;
    
    User integrationUser = B2C_TestDataUtility.getUser();
    insert integrationUser;
    System.runAs(integrationUser){
		test.startTest();	
		
	    B2C_ReprocessOutboundErrorLogsBatch batch = new B2C_ReprocessOutboundErrorLogsBatch();
	    ID batchprocessid = Database.executeBatch(batch);
	    test.stopTest();
    	}
    list<Error_Log__c> updatedErrorLogRecords =[SELECT id,Error_Status__c FROM Error_Log__c WHERE id in:lstErrorlogc];
	   for(Error_Log__c updatedCaseRecord :[SELECT id,Error_Status__c FROM Error_Log__c WHERE id in:lstErrorlogc]){
	   if(updatedCaseRecord.id == errorlog4.id){
               System.assertEquals('Closed', updatedCaseRecord.Error_Status__c); 
            }	
	   }
    }
    
    //To test Schedulable method.
    public static testMethod void scheduleBatchTest()
    {
    	Test.StartTest();
        B2C_ReprocessOutboundErrorLogsBatch batch = new B2C_ReprocessOutboundErrorLogsBatch();
        ID schId = system.schedule('TesTJobs'+System.now(), '0 0 0 1 4 ?', batch);
        Test.stopTest();
        System.assertNotEquals(null, schId);                     
    }
    
    //To Test B2C_ReprocessOutboundErrorLogsBatch based on Work Order status values
    static testMethod void replacementOrderTest() {
    	Account pAcc = B2C_TestDataUtility.getPersonAcc();
		Account workShop = B2C_TestDataUtility.getWorkShop();
    	product2 prod = B2C_TestDataUtility.getWOProd();
    	Asset pAsset = B2C_TestDataUtility.getWOAsset(pAcc, prod);
    	Contact contacts = B2C_TestDataUtility.upadteSMSContact();
        list<Case> lstROCases =  B2C_TestDataUtility.getROCase(prod,pAcc,workShop,pAsset);
    	list<Case> toUpdateROCases =new list<Case>();
    	Integer  i=0;
    	for(Case toUpdateCases :[SELECT Replacement_Order_Status__c,Work_Order_Status__c,External_Work_Order_Number__c FROM Case]){
	    	if(i==0){
	    		toUpdateCases.Replacement_Order_Status__c = '111 - Order Sent to Supplier';
	    		toUpdateROCases.add(toUpdateCases);
	    	}
	    	else if(i==1){
	    		toUpdateCases.Work_Order_Status__c = '315 - Replacement set shipped';
	    		toUpdateROCases.add(toUpdateCases);
	    	}
	    	else if(i==2){
	    		toUpdateCases.External_Work_Order_Number__c = 'A08372';
	    		toUpdateCases.Work_Order_Status__c = 'XX3 - Product send to consumer by Central Repair workshop';
	    		toUpdateROCases.add(toUpdateCases);
	    	} 
	    	else if(i==3){
	    		toUpdateCases.Work_Order_Status__c = '315 - Replacement set shipped';
	    		toUpdateROCases.add(toUpdateCases);
	    	}
	    	else if(i==4){
	    		toUpdateCases.Work_Order_Status__c = '345 - Set delivered';
	    		toUpdateROCases.add(toUpdateCases);
	    	}
	    	i++;
   		 }
	update toUpdateROCases;
    list<Case> toUpdateWithFinalValue = new list<Case>();
    	i=0;
    	for(Case caseValue:[SELECT Replacement_Order_Status__c,Work_Order_Status__c,External_Work_Order_Number__c FROM Case LIMIT 5]){
    			if(i==0){
    			caseValue.Replacement_Order_Status__c =B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
    			toUpdateWithFinalValue.add(caseValue);
    			}
            	else if(i==1 || i==2){
                caseValue.Work_Order_Status__c ='231 - Fault Not Observed';
    			caseValue.Replacement_Order_Status__c ='127 - Acknowledgement Received';
    			toUpdateWithFinalValue.add(caseValue);
           		 }
            	else  {
    			caseValue.Work_Order_Status__c =B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
    			toUpdateWithFinalValue.add(caseValue);	
    			}
    			i++;
    	}
    	
    	update toUpdateWithFinalValue;
    	
    	list<Case> lstCases =  [SELECT id, CaseNumber, External_Work_Order_Number__c FROM Case LIMIT 5];
    	list<Error_Log__c> lstErrorlogc = new list<Error_Log__c>();
    	
        Error_Log__c errorlog1 = new Error_Log__c ();
        errorlog1.Direction__c='Outbound';
        errorlog1.Country_Code__c ='NL';
        errorlog1.Error_Status__c ='New';
        errorlog1.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog1.Internal_ID__c =lstCases[0].CaseNumber;
        errorlog1.Operation_Type__c ='ORU';
        errorlog1.Source__c = 'E-care';
        
        Error_Log__c errorlog2 = new Error_Log__c ();
        errorlog2.Direction__c='Outbound';
        errorlog2.Country_Code__c ='NL';
        errorlog2.Error_Status__c ='New';
        errorlog2.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog2.External_ID__c =lstCases[1].CaseNumber ;
        errorlog2.Operation_Type__c ='ORU';
        errorlog2.Source__c = 'E-care';
            
        Error_Log__c errorlog3 = new Error_Log__c ();
        errorlog3.Direction__c='Outbound';
        errorlog3.Country_Code__c ='NL';
        errorlog3.Error_Status__c ='New';
        errorlog3.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog3.Internal_ID__c =lstCases[2].CaseNumber;
        errorlog3.Operation_Type__c ='ORU';
        errorlog3.Source__c = 'E-care'; 
            
        Error_Log__c errorlog4 = new Error_Log__c ();
        errorlog4.Direction__c='Outbound';
        errorlog4.Country_Code__c ='NL';
        errorlog4.Error_Status__c ='New';
        errorlog4.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog4.Internal_ID__c =lstCases[2].CaseNumber;
        errorlog4.Operation_Type__c ='ORU';
        errorlog4.Source__c = 'E-care';
            
        Error_Log__c errorlog5 = new Error_Log__c ();
        errorlog5.Direction__c='Outbound';
        errorlog5.Country_Code__c ='NL';
        errorlog5.Error_Status__c ='New';
        errorlog5.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog5.Internal_ID__c =lstCases[3].CaseNumber;
        errorlog5.Operation_Type__c ='ORU';
        errorlog5.Source__c = 'E-care';
        
        Error_Log__c errorlog6 = new Error_Log__c ();
        errorlog6.Direction__c='Outbound';
        errorlog6.Country_Code__c ='NL';
        errorlog6.Error_Status__c ='New';
        errorlog6.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog6.Internal_ID__c =lstCases[3].CaseNumber;
        errorlog6.Operation_Type__c ='ORU';
        errorlog6.Source__c = 'E-care';
        
        Error_Log__c errorlog7 = new Error_Log__c ();
        errorlog7.Direction__c='Outbound';
        errorlog7.Country_Code__c ='NL';
        errorlog7.Error_Status__c ='New';
        errorlog7.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog7.Internal_ID__c =lstCases[3].CaseNumber;
        errorlog7.Operation_Type__c ='ORU';
        errorlog7.Source__c = 'E-care';
        
        Error_Log__c errorlog8 = new Error_Log__c ();
        errorlog8.Direction__c='Outbound';
        errorlog8.Country_Code__c ='NL';
        errorlog8.Error_Status__c ='New';
        errorlog8.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog8.Internal_ID__c =lstCases[4].CaseNumber;
        errorlog8.Operation_Type__c ='ORU';
        errorlog8.Source__c = 'E-care';
        
        Error_Log__c errorlog9 = new Error_Log__c ();
        errorlog9.Direction__c='Outbound';
        errorlog9.Country_Code__c ='NL';
        errorlog9.Error_Status__c ='New';
        errorlog9.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog9.Internal_ID__c =lstCases[4].CaseNumber;
        errorlog9.Operation_Type__c ='ORU';
        errorlog9.Source__c = 'E-care';
        
        Error_Log__c errorlog10 = new Error_Log__c ();
        errorlog10.Direction__c='Outbound';
        errorlog10.Country_Code__c ='NL';
        errorlog10.Error_Status__c ='New';
        errorlog10.External_Status__c=B2C_ReprocessOutboundErrorLogsBatch.I12_STATUS;
        errorlog10.Internal_ID__c =lstCases[4].CaseNumber;
        errorlog10.Operation_Type__c ='ORU';
        errorlog10.Source__c = 'E-care';
        
        lstErrorlogc.add(errorlog1); 
        lstErrorlogc.add(errorlog2); 
        lstErrorlogc.add(errorlog3);    
        lstErrorlogc.add(errorlog4);
        lstErrorlogc.add(errorlog5);  
        lstErrorlogc.add(errorlog6);
        lstErrorlogc.add(errorlog7); 
        lstErrorlogc.add(errorlog8); 
        lstErrorlogc.add(errorlog9);    
        lstErrorlogc.add(errorlog10);
        
        insert lstErrorlogc;
    
		User integrationUser = B2C_TestDataUtility.getUser();         
	    insert integrationUser;
	    System.runAs(integrationUser){
		test.startTest();	
	    B2C_ReprocessOutboundErrorLogsBatch batch = new B2C_ReprocessOutboundErrorLogsBatch();
	    ID batchprocessid = Database.executeBatch(batch);
	    test.stopTest();
    	}
    	list<Error_Log__c> updatedErrorLogRecords =[SELECT id,Error_Status__c FROM Error_Log__c WHERE id in:lstErrorlogc];
	   	for(Error_Log__c updatedCaseRecord :[SELECT id,Error_Status__c FROM Error_Log__c WHERE id in:lstErrorlogc]){
		   if(updatedCaseRecord.id == errorlog4.id){
	               System.assertEquals('Closed', updatedCaseRecord.Error_Status__c);
	            }	
	   }
    }
    
    
    
}