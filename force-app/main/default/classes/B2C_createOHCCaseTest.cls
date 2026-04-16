@isTest(SeeAllData=false)
public class B2C_createOHCCaseTest {

public static String requestURI = '/v1/createOHCCase';
public static String symptompName = 'E10-010107'; 
public static String timeZone = 'test2@testorg.com'; 
public static String country = 'America/Los_Angeles';
public static String email = 'standarduser@testorg.com'; 
public static String productCode = 'SPT6234/00';    
    
	@isTest
    public static void testProcessPostReq1() {
         Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
         User u = new User(Alias = 'standt', Email=email, 
         EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
         LocaleSidKey='en_US',ProfileId = p.Id,
         TimeZoneSidKey=country, Username = System.now().millisecond() + timeZone); //UserName='usertest1@testorg.com12345'
         
		RestRequest req = new RestRequest();
        req.requestURI = requestURI;
		req.httpMethod = 'POST';
		req.requestBody = Blob.valueOf(buildOHCWrapper_forUseCase1());
    	    
        RestContext.request = req;
		RestContext.response = new RestResponse();
        
        product2 prd = new product2();
        prd.name = productCode;
        prd.Product_Country__c ='CL';
        prd.IsActive = true;
        prd.ProductCode =productCode;    
        insert prd;
        

        
        system.runas(u){
        Q_R_Symptom_Coding__c symptomp = new Q_R_Symptom_Coding__c();
        symptomp.name = symptompName;
        symptomp.Language__c = 'en_US';
        symptomp.IsActive__c = true;
        insert symptomp; 
     
        B2C_createOHCCase.processPostReq();
          
        }
    }
    
    @isTest
    public static void testProcessPostReq2() {
         Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
         User u = new User(Alias = 'standt', Email=email, 
         EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
         LocaleSidKey='en_US',ProfileId = p.Id,
         TimeZoneSidKey=country, Username = System.now().millisecond() + timeZone); //UserName='usertest1@testorg.com12345'
		
        RecordType rt = [Select Id,Name,DeveloperName from RecordType Where DeveloperName = 'PersonAccount'];
        
		RestRequest req = new RestRequest();
        req.requestURI = requestURI;
		req.httpMethod = 'POST';
		req.requestBody = Blob.valueOf(buildOHCWrapper_forUseCase2());
    	    
        RestContext.request = req;
		RestContext.response = new RestResponse();
        
        system.runas(u){
		
        
        product2 prd = new product2();
        prd.name = productCode;
        prd.Product_Country__c ='CL';
        prd.IsActive = true;
        prd.ProductCode =productCode;    
        insert prd;
        
         Account acc = new Account();
        acc.LastName = 'SW_1234';
        acc.RecordTypeId = rt.Id;    
        insert acc;
            
        Case cs = new Case();
        cs.Last_Name__c = 'SW_1234';
        cs.accountId = acc.id;
		insert cs;
        
        Q_R_Symptom_Coding__c symptomp = new Q_R_Symptom_Coding__c();
        symptomp.name = symptompName;
        symptomp.Language__c = 'en_US';
        symptomp.IsActive__c = true;
        insert symptomp; 
        
        Task tsk = new Task();
        tsk.WhatId = cs.id;
        tsk.Subject = 'Good Faith Attempt Week 1';
        insert tsk;
        
        B2C_createOHCCase.processPostReq();
       // B2C_createOHCCase.updateAsset(buildOHCWrapper_forUseCase2 wrap,wrap.XC_Case.Asset);    
        }
    }
    
    @isTest
    public static void testProcessPostReq3() {
         Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
         User u = new User(Alias = 'standt', Email=email, 
         EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
         LocaleSidKey='en_US',ProfileId = p.Id,
         TimeZoneSidKey=country, Username = System.now().millisecond() + timeZone); //UserName='usertest1@testorg.com12345'
         
        
		RestRequest req = new RestRequest();
        req.requestURI = requestURI;
		req.httpMethod = 'POST';
		req.requestBody = Blob.valueOf(buildOHCWrapper_forUseCase3());
    	    
        RestContext.request = req;
		RestContext.response = new RestResponse();        
        
        system.runas(u){                    
            Q_R_Symptom_Coding__c symptomp = new Q_R_Symptom_Coding__c();
            symptomp.name = symptompName;
            symptomp.Language__c = 'en_US';
            symptomp.IsActive__c = true;
            insert symptomp; 
        
            B2C_createOHCCase.processPostReq();
            
        }
    }
    
    /**
	 * Utility methods
	 */
    private static String buildOHCWrapper_forUseCase1() {
        String str = '{'
        +'	\"XC_Case\": {'
        +'		\"Operation\": \"CREATE\",'
        +'		\"CaseId\": \"\",'
        +'		\"IncidentID\": \"\",'
        +'		\"CaseNumber\": \"\",'
        +'		\"CasePriority\": \"\",'
        +'		\"LoggedByUser\": \"\",'
        +'		\"LoggedByLocation\": \"\",'
        +'		\"UserLanguage\": \"\",'
        +'		\"RecordTypeId\": \"\",'
        +'		\"RecordDescription\": \"\",'
        +'		\"TrackingNumber\": \"123456789\",'
        +'		\"CaseOrigin\": \"Sedgwick\",'
        +'		\"CaseDomain\": \"CARE\",'
        +'	    \"GoodFaithEffort\":  true,'
        +'		\"CloseGoodFaithEffort\":  true,'
        +'		\"Subject\": \"Test Subject\",'
        +'		\"Description\": \"Description Test\",'
        +'		\"AttachmentAvailableInSourceCode\":  true,'
        +'		\"goodFaithEffortTask\": {'
        +'			\"MethodOfContact\": \"Verbal\",'
        +'			\"ProductReturnExpected\": \"Unable to contact consumer\",'
        +'			\"ClosedTaskSubject\": \"Good Faith Attempt Week 2\"'
        +'		},'
        +'		\"CaseStatus\": {'
        +'			\"Code\": \"\",'
        +'			\"Description\": \"\"'
        +'		},'
        +'		\"CaseReason\": {'
        +'			\"Code\": \"\",'
        +'			\"Description\": \"Device related\"'
        +'		},'
        +'		\"CaseType\": {'
        +'			\"Code\": \"\",'
        +'			\"Description\": \"SAFETY ISSUE\"'
        +'		},'
        +'		\"Asset\": {'
        +'			\"AssetID\": \"\",'
        +'			\"Name\": \"\",'
        +'			\"Contact\": \"\",'
        +'			\"SerialNumber\": \"123456\",'
        +'			\"Description\": \"\",'
        +'			\"Status\": \"\",'
        +'			\"ProductCode\": \"SPT6234/00\",'
        +'			\"ProductID\": \"\",'
        +'			\"Price\": \"\",'
        +'			\"Quantity\": 0,'
        +'			\"InstalledDate\": \"\",'
        +'			\"PurchaseDate\": \"\",'
        +'			\"UsuageEndDate\": \"\",'
        +'			\"LastViewedDate\": \"\",'
        +'			\"PrdCountryCode\": \"\"'
        +'		},'
        +'		\"Account\": {'
        +'			\"AccountID\": \"\",'
        +'			\"LastName\": \"SW_1234\",'
        +'			\"Name\": \"\",'
        +'			\"Type\": \"\",'
        +'			\"Description\": \"\",'
        +'			\"Division\": \"\",'
        +'			\"CreatedDate\": \"\",'   
        +'			\"personOtherCountry\": \"\"'
        +'		},'
        +'		\"VersionNumber\": 0,'
        +'		\"LastUpdatedDateTime\": \"\",'
        +'		\"CaseCreatedDateTime\": \"\",'
        +'		\"CaseClosedDateTime\": \"\",'
        +'		\"TechnicalReportNumber\": 0,'
        +'		\"Incidents\": ['
        +'			{'
        +'				\"IncidentID\": \"\",'
        +'				\"IncidentNumber\": \"\",'
        +'				\"IncidentDescription\": \"\",'
        +'				\"IncidentParentNumber\": \"\",'
        +'				\"IncidentSeverity\": \"\",'
        +'				\"IncidentType\": \"\",'
        +'				\"IncidentDateTime\": \"\",'
        +'				\"IncidentLocation\": \"\",'
        +'				\"IncidentDetails\": \"\",'
        +'				\"Status\": \"\",'
        +'				\"LastUpdateDateTime\": \"\",'
        +'				\"InitialFailure\": \"\",'
        +'				\"ProductionFailure\": \"\",'
        +'				\"ErrorSymptomCode\": \"\",'
        +'				\"ErrorConditionCode\": \"\",'
        +'				\"ErrorDescription\": \"\",'
        +'				\"ErrorCode\": \"\",'
        +'				\"IncidentSystem\": \"\"'
        +'			}'
        +'		],'
        +'		\"CaseExtensions\": ['
        +'			{'
        +'				\"ConditionCode\": \"\",'
        +'				\"Description\": \"\",'
        +'				\"Extensions\": \"\"'
        +'			}'
        +'		],'
        +'		\"CaseSymptoms\": ['
        +'			{'
        +'				\"CaseSymptonID\": \"\",'
        +'				\"SymptomCode\": \"01-Fire/Hot (overheating, fire, smoke, hot, arcing, sparking)\",'
        +'				\"Description\": \"\",'
        +'				\"Extensions\": \"\",'
        +'				\"SymptomIndicator\": \"\",'
        +'				\"IsSymptomCodeRequired\": true,'
        +'				\"IsQRSymptomCode\": true,'
        +'				\"QRSymptomCode\": \"E10-010107\"'
        +'			},'
        +'		'
        +'			{		'
        +'				\"SymptomCode\": \"01-Fire, visible flames\"'
        +'			},'
        +'			{'
        +'				\"SymptomCode\": \"07-Burns, blistering\"'
        +'			}'
        +'		],'
        +'		\"CaseComments\": ['
        +'			{'
        +'				\"CommentBody\":  \"comment 11\"'
        +'			},'
        +'			{'
        +'				\"CommentBody\":  \"comment 22\"'
        +'			}'
        +'		]'
        +'	}'
        +'}';
        return str;
    }
    
    private static String buildOHCWrapper_forUseCase2() {
       
        String str = '{'
        +'	\"XC_Case\": {'
        +'		\"Operation\": \"UPDATE\",'
        +'		\"CaseId\": \"\",'
        +'		\"IncidentID\": \"\",'
        +'		\"CaseNumber\": \"60-0028417226\",'
        +'		\"CasePriority\": \"\",'
        +'		\"LoggedByUser\": \"\",'
        +'		\"LoggedByLocation\": \"\",'
        +'		\"UserLanguage\": \"\",'
        +'		\"RecordTypeId\": \"\",'
        +'		\"RecordDescription\": \"\",'
        +'		\"TrackingNumber\": \"123456789\",'
        +'		\"CaseOrigin\": \"Sedgwick\",'
        +'		\"CaseDomain\": \"CARE\",'
        +'	    \"GoodFaithEffort\":  true,'
        +'		\"CloseGoodFaithEffort\":  true,'
        +'		\"Subject\": \"Test Subject\",'
        +'		\"Description\": \"Description Test\",'
        +'		\"AttachmentAvailableInSourceCode\":  true,'
        +'		\"goodFaithEffortTask\": {'
        +'			\"MethodOfContact\": \"Verbal\",'
        +'			\"ProductReturnExpected\": \"Unable to contact consumer\",'
        +'			\"ClosedTaskSubject\": \"Good Faith Attempt Week 1\"'
        +'		},'
        +'		\"CaseStatus\": {'
        +'			\"Code\": \"\",'
        +'			\"Description\": \"\"'
        +'		},'
        +'		\"CaseReason\": {'
        +'			\"Code\": \"\",'
        +'			\"Description\": \"Device related\"'
        +'		},'
        +'		\"CaseType\": {'
        +'			\"Code\": \"\",'
        +'			\"Description\": \"SAFETY ISSUE\"'
        +'		},'
        +'		\"Asset\": {'
        +'			\"AssetID\": \"\",'
        +'			\"Name\": \"\",'
        +'			\"Contact\": \"\",'
        +'			\"SerialNumber\": \"123456\",'
        +'			\"Description\": \"\",'
        +'			\"Status\": \"\",'
        +'			\"ProductCode\": \"SPT6234/00\",'
        +'			\"ProductID\": \"\",'
        +'			\"Price\": \"\",'
        +'			\"Quantity\": 0,'
        +'			\"InstalledDate\": \"\",'
        +'			\"PurchaseDate\": \"\",'
        +'			\"UsuageEndDate\": \"\",'
        +'			\"LastViewedDate\": \"\",'
        +'			\"PrdCountryCode\": \"\"'
        +'                },'
        +'		\"Account\": {'
        +'			\"AccountID\": \"\",'
        +'			\"LastName\": \"SW_1234\",'
        +'			\"Name\": \"\",'
        +'			\"Type\": \"\",'
        +'			\"Description\": \"\",'
        +'			\"Division\": \"\",'
        +'			\"CreatedDate\": \"\",'
        +'			\"personOtherCountry\": \"\"'
        +'		},'
        +'		\"VersionNumber\": 0,'
        +'		\"LastUpdatedDateTime\": \"\",'
        +'		\"CaseCreatedDateTime\": \"\",'
        +'		\"CaseClosedDateTime\": \"\",'
        +'		\"TechnicalReportNumber\": 0,'
        +'		\"Incidents\": ['
        +'			{'
        +'				\"IncidentID\": \"\",'
        +'				\"IncidentNumber\": \"\",'
        +'				\"IncidentDescription\": \"\",'
        +'				\"IncidentParentNumber\": \"\",'
        +'				\"IncidentSeverity\": \"\",'
        +'				\"IncidentType\": \"\",'
        +'				\"IncidentDateTime\": \"\",'
        +'				\"IncidentLocation\": \"\",'
        +'				\"IncidentDetails\": \"\",'
        +'				\"Status\": \"\",'
        +'				\"LastUpdateDateTime\": \"\",'
        +'				\"InitialFailure\": \"\",'
        +'				\"ProductionFailure\": \"\",'
        +'				\"ErrorSymptomCode\": \"\",'
        +'				\"ErrorConditionCode\": \"\",'
        +'				\"ErrorDescription\": \"\",'
        +'				\"ErrorCode\": \"\",'
        +'				\"IncidentSystem\": \"\"'
        +'			}'
        +'		],'
        +'		\"CaseExtensions\": ['
        +'			{'
        +'				\"ConditionCode\": \"\",'
        +'				\"Description\": \"\",'
        +'				\"Extensions\": \"\"'
        +'			}'
        +'		],'
        +'		\"CaseSymptoms\": ['
        +'			{'
        +'				\"CaseSymptonID\": \"\",'
        +'				\"SymptomCode\": \"01-Fire/Hot (overheating, fire, smoke, hot, arcing, sparking)\",'
        +'				\"Description\": \"\",'
        +'				\"Extensions\": \"\",'
        +'				\"SymptomIndicator\": \"\",'
        +'				\"IsSymptomCodeRequired\": true,'
        +'				\"IsQRSymptomCode\": true,'
        +'				\"QRSymptomCode\": \"E10-010107\"'
        +'			},'
        +'		'
        +'			{		'
        +'				\"SymptomCode\": \"01-Fire, visible flames\"'
        +'			},'
        +'			{'
        +'				\"SymptomCode\": \"07-Burns, blistering\"'
        +'			}'
        +'		],'
        +'		\"CaseComments\": ['
        +'			{'
        +'				\"CommentBody\":  \"comment 11\"'
        +'			},'
        +'			{'
        +'				\"CommentBody\":  \"comment 22\"'
        +'			}'
        +'		]'
        +'	}'
        +'}';
        return str;
    }
    
    private static String buildOHCWrapper_forUseCase3() {
        //60-0023895748
        String str = '{'
        +'	\"XC_Case\": {'
        +'		\"Operation\": \"CREATE\",'
        +'		\"CaseId\": \"\",'
        +'		\"IncidentID\": \"\",'
        +'		\"CaseNumber\": \"60-0028417138\",'
        +'		\"CasePriority\": \"\",'
        +'		\"LoggedByUser\": \"\",'
        +'		\"LoggedByLocation\": \"\",'
        +'		\"UserLanguage\": \"\",'
        +'		\"RecordTypeId\": \"\",'
        +'		\"RecordDescription\": \"\",'
        +'		\"TrackingNumber\": \"123456789\",'
        +'		\"CaseOrigin\": \"\",'
        +'		\"CaseDomain\": \"\",'
        +'	    \"GoodFaithEffort\":  true,'
        +'		\"CloseGoodFaithEffort\":  true,'
        +'		\"CaseStatus\": {'
        +'			\"Code\": \"\",'
        +'			\"Description\": \"\"'
        +'		},'
        +'		\"CaseReason\": {'
        +'			\"Code\": \"\",'
        +'			\"Description\": \"\"'
        +'		},'
        +'		\"CaseType\": {'
        +'			\"Code\": \"\",'
        +'			\"Description\": \"SAFETY ISSUE\"'
        +'		},'
        +'		\"Asset\": {'
        +'			\"AssetID\": \"\",'
        +'			\"Name\": \"\",'
        +'			\"Contact\": \"\",'
        +'			\"SerialNumber\": \"\",'
        +'			\"Description\": \"\",'
        +'			\"Status\": \"\",'
        +'			\"ProductCode\": \"\",'
        +'			\"ProductID\": \"\",'
        +'			\"Price\": \"\",'
        +'			\"Quantity\": 0,'
        +'			\"InstalledDate\": \"\",'
        +'			\"PurchaseDate\": \"\",'
        +'			\"UsuageEndDate\": \"\",'
        +'			\"LastViewedDate\": \"\",'
        +'			\"PrdCountryCode\": \"\"'
        +'		},'
        +'		\"Account\": {'
        +'			\"AccountID\": \"\",'
        +'			\"LastName\": \"\",'
        +'			\"Name\": \"\",'
        +'			\"Type\": \"\",'
        +'			\"Description\": \"\",'
        +'			\"Division\": \"\",'
        +'			\"CreatedDate\": \"\"'
        +'		},'
        +'		\"VersionNumber\": 0,'
        +'		\"LastUpdatedDateTime\": \"\",'
        +'		\"CaseCreatedDateTime\": \"\",'
        +'		\"CaseClosedDateTime\": \"\",'
        +'		\"TechnicalReportNumber\": 0,'
        +'		\"Incidents\": ['
        +'			{'
        +'				\"IncidentID\": \"\",'
        +'				\"IncidentNumber\": \"\",'
        +'				\"IncidentDescription\": \"\",'
        +'				\"IncidentParentNumber\": \"\",'
        +'				\"IncidentSeverity\": \"\",'
        +'				\"IncidentType\": \"\",'
        +'				\"IncidentDateTime\": \"\",'
        +'				\"IncidentLocation\": \"\",'
        +'				\"IncidentDetails\": \"\",'
        +'				\"Status\": \"\",'
        +'				\"LastUpdateDateTime\": \"\",'
        +'				\"InitialFailure\": \"\",'
        +'				\"ProductionFailure\": \"\",'
        +'				\"ErrorSymptomCode\": \"\",'
        +'				\"ErrorConditionCode\": \"\",'
        +'				\"ErrorDescription\": \"\",'
        +'				\"ErrorCode\": \"\",'
        +'				\"IncidentSystem\": \"\"'
        +'			}'
        +'		],'
        +'		\"CaseExtensions\": ['
        +'			{'
        +'				\"ConditionCode\": \"\",'
        +'				\"Description\": \"\",'
        +'				\"Extensions\": \"\"'
        +'			}'
        +'		],'
        +'		\"CaseSymptoms\": ['
        +'			{'
        +'				\"CaseSymptonID\": \"\",'
        +'				\"SymptomCode\": \"\",'
        +'				\"Description\": \"\",'
        +'				\"Extensions\": \"\",'
        +'				\"SymptomIndicator\": \"\",'
        +'				\"IsSymptomCodeRequired\": true,'
        +'				\"IsQRSymptomCode\": true,'
        +'				\"QRSymptomCode\": \"E10-010107\"'
        +'			},'
        +'		'
        +'			{		'
        +'				\"SymptomCode\": \"\"'
        +'			},'
        +'			{'
        +'				\"SymptomCode\": \"\"'
        +'			}'
        +'		],'
        +'		\"CaseComments\": ['
        +'			{'
        +'				\"CommentBody\":  \"comment 11\"'
        +'			},'
        +'			{'
        +'				\"CommentBody\":  \"comment 22\"'
        +'			}'
        +'		]'
        +'	}'
        +'}';
        return str;
    }
}