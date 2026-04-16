/**
@Classname:			B2C_KM_SelectCTNWizardControllerTest
@Description:		This test class is written to cover B2C_KM_SelectCTNWizardController. 
@Author:			Sujit Nirkhe - 19 March 2021
@Modified:			Piyush Sharma - September 21, 2022 - Added ne method - intakeRequestRecord
**/

@isTest(SeeAllData=false)
public class   B2C_KM_SelectCTNWizardControllerTest{
    private static void createTestdata(){
        B2C_KM_DateTime__c cs = new B2C_KM_DateTime__c();
        cs.Batch_DateTime__c=system.now();
        cs.Name = 'Batch Class Last Run Time';
        insert cs;  
    }
    
    @isTest
    static void getKMExportTestSchedule(){          
        
        createTestdata();
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
        list <Knowledge_Article__kav> kaRecordList1 = new list<Knowledge_Article__kav>();
        
        kaRecordList1 = B2C_KM_TestDataUtility.KARecordList();
        kaRecordList.add(kaRecordList1[0]);
        insert kaRecordList;
        B2C_KM_SelectCTNWizardController.getValidCheck(kaRecordList[0].Id);   
    }
    
    @isTest
    static void intakeRequestModifyRecord(){   
        List<RecordType> rtypes = [SELECT Name, Id
                                   FROM RecordType
                                   WHERE sObjectType = 'B2C_KM_Request_Intake__c'
                                   AND DeveloperName = 'B2C_KM_Modify_Article_Request'
                                   AND isActive=true
                                  ];
        Id modifyIntakeRT = rtypes[0].Id;
        B2C_KM_Request_Intake__c ri = new B2C_KM_Request_Intake__c();
        ri.Title_of_Content__c = 'Test';
        ri.RecordTypeId = modifyIntakeRT;
        insert ri;
        B2C_KM_SelectCTNWizardController.RIValidation(ri.Id);
    }
    
    @isTest
    static void intakeRequestNewRecord(){   
        List<RecordType> rtypes = [SELECT Name, Id
                                   FROM RecordType
                                   WHERE sObjectType = 'B2C_KM_Request_Intake__c'
                                   AND DeveloperName = 'B2C_KM_New_Article_Request'
                                   AND isActive=true
                                  ];
        Id modifyIntakeRT = rtypes[0].Id;
        B2C_KM_Request_Intake__c ri = new B2C_KM_Request_Intake__c();
        ri.Title_of_Content__c = 'Test';
        ri.RecordTypeId = modifyIntakeRT;
        insert ri;
        B2C_KM_SelectCTNWizardController.RIValidation(ri.Id);
    }
}