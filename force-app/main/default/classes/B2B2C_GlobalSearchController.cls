/**
 * @Description : This apex class is a controller for the B2B2C_GlobalSearchComponent lightning component
 * @Author : Preeti Khond
 * @ User Story :US266243:Custom Components into XCellentCare Partner Portal - Search
 * Change History: US270598: Extended search functionality for objects Contacts,Assets and Article
 */
public with sharing class B2B2C_GlobalSearchController {
 @AuraEnabled
    public static List<SearchListWrapper> searchResult(String searchText){
		List<Account> accList = new List<Account>();
		List<Case> caseList = new List<Case>();
		List<Knowledge_Article__kav> articleList = new List<Knowledge_Article__kav>();
		List<Asset> assetList = new List<Asset>();
		List<Contact> contactList = new List<Contact>();
		String errorMessage,searchExceedNotification;
        Integer accountCount,caseCount,articlesCount,assetCount,contactCount;
		List<SearchListWrapper> searchResult= new List<SearchListWrapper>();
        try{
            if(searchText !='' && searchText !=null){
			String searchStr1 = '*'+searchText+'*';
			String searchQuery = 'FIND \'' + searchStr1 + '\' IN ALL FIELDS RETURNING  Account (Id,Name,Customer_ID__c,Phone,PersonHomePhone,PersonMobilePhone,RecordType.Name Limit 51),Case(Id,CaseNumber,Account.Name,Case_Type__c,Case_Reason__c,Case_Detail__c,Case_Action_Resolution__c Limit 51),Knowledge_Article__kav(Id,Title,Summary Limit 51), Asset(Id,Name,Account.Name,SerialNumber,Status,Auxillary_Status__c,Account.Id where Account.Id !=null Limit 51),Contact(Id,Name,Phone,MobilePhone where IsPersonAccount !=true Limit 51)'; 
            List<List <sObject>> searchList = search.query(searchQuery);
            
            //Account result logic
            accList = ((List<Account>)searchList[0]);
            accountCount = accList.size();
            SearchListWrapper slWraperAccCount= new SearchListWrapper('Account',accountCount);
			searchResult.add(slWraperAccCount);
			if(accList.size()>50){
				searchExceedNotification = Label.B2B2C_GlobalSearch_ResultLimitExceed_Notification;//'Your search returned more than 50 results. Please refine your search criteria';
				SearchListWrapper slWraper= new SearchListWrapper('Account',searchExceedNotification);
				searchResult.add(slWraper);
			}
            if(accList.size()>0){
                for(Integer accIndex =0;(accIndex<50 && accIndex < accList.size());accIndex++){
            	//for(Account a:accList){
                    SearchListWrapper slWraper= new SearchListWrapper('Account',accList[accIndex].Id,accList[accIndex].Customer_ID__c,accList[accIndex].Name,accList[accIndex].Phone,accList[accIndex].PersonHomePhone,accList[accIndex].PersonMobilePhone,'',accList[accIndex].RecordType.Name);
                    searchResult.add(slWraper);
           		}
            }
            //Case result logic
          	caseList  = ((List<Case>)searchList[1]);
            caseCount = caseList.size();
            SearchListWrapper slWraperCaseCount= new SearchListWrapper('Case',caseCount);
			searchResult.add(slWraperCaseCount);
			if(caseList.size()>50){
				searchExceedNotification = Label.B2B2C_GlobalSearch_ResultLimitExceed_Notification;//'Your search returned more than 50 results. Please refine your search criteria';
				SearchListWrapper slWraper= new SearchListWrapper('Case',searchExceedNotification);
				searchResult.add(slWraper);
			}
            if(caseList.size()>0){
                for(Integer caseIndex =0;(caseIndex<50 && caseIndex < caseList.size());caseIndex++){
                    SearchListWrapper slWraper= new SearchListWrapper('Case',caseList[caseIndex].Id,caseList[caseIndex].CaseNumber,caseList[caseIndex].Account.Name,caseList[caseIndex].Case_Type__c,caseList[caseIndex].Case_Reason__c,caseList[caseIndex].Case_Detail__c,caseList[caseIndex].Case_Action_Resolution__c,'');
                    searchResult.add(slWraper);
            	}
            }
            //Articles result logic
            articleList = ((List<Knowledge_Article__kav>)searchList[2]);
			System.debug('.......articleList::'+articleList);
            articlesCount = articleList.size();
            SearchListWrapper slWraperArticleCount= new SearchListWrapper('Article',articlesCount);
			searchResult.add(slWraperArticleCount);
			if(articleList.size()>50){
				searchExceedNotification = Label.B2B2C_GlobalSearch_ResultLimitExceed_Notification;
				SearchListWrapper slWraper= new SearchListWrapper('Article',searchExceedNotification);
				searchResult.add(slWraper);
			}
            if(articleList.size()>0){
                for(Integer artIndex =0;(artIndex<50 && artIndex < articleList.size());artIndex++){
                    SearchListWrapper slWraper= new SearchListWrapper('Article',articleList[artIndex].Id,articleList[artIndex].Title,articleList[artIndex].Summary,'','','','','');
                    searchResult.add(slWraper);
            	}
            }
			
            //Assets result logic
			assetList= ((List<Asset>)searchList[3]);
			System.debug('.......assetList::'+assetList);
            assetCount = assetList.size();
            SearchListWrapper slWraperAssetCount= new SearchListWrapper('Asset',assetCount);
			searchResult.add(slWraperAssetCount);
			if(assetList.size()>50){
				searchExceedNotification = Label.B2B2C_GlobalSearch_ResultLimitExceed_Notification;
				SearchListWrapper slWraper= new SearchListWrapper('Asset',searchExceedNotification);
				searchResult.add(slWraper);
			}
            if(assetList.size()>0){
                for(Integer artIndex =0;(artIndex<50 && artIndex < assetList.size());artIndex++){
                    SearchListWrapper slWraper= new SearchListWrapper('Asset',assetList[artIndex].Account.Id,assetList[artIndex].Account.Name,assetList[artIndex].SerialNumber,assetList[artIndex].Status,assetList[artIndex].Auxillary_Status__c,'','','');
                    searchResult.add(slWraper);
            	}
            }
			
            //Contact result logic
			contactList = ((List<Contact>)searchList[4]);
			System.debug('.......contactList::'+contactList);
			contactCount = contactList.size();
            SearchListWrapper slWraperContactCount= new SearchListWrapper('Contact',contactCount);
			searchResult.add(slWraperContactCount);
			if(contactList.size()>50){
				searchExceedNotification = Label.B2B2C_GlobalSearch_ResultLimitExceed_Notification;
				SearchListWrapper slWraper= new SearchListWrapper('Contact',searchExceedNotification);
				searchResult.add(slWraper);
			}
            if(contactList.size()>0){
                for(Integer artIndex =0;(artIndex<50 && artIndex < contactList.size());artIndex++){
                    SearchListWrapper slWraper= new SearchListWrapper('Contact',contactList[artIndex].Id,contactList[artIndex].Name,contactList[artIndex].Phone,contactList[artIndex].MobilePhone,'','','','');
                    searchResult.add(slWraper);
            	}
            }
        }	   
        return searchResult;
            
        }
        catch(Exception e){
            System.debug('Exception msg*********'+e.getMessage());
            SearchListWrapper slWraper= new SearchListWrapper(e.getMessage());
			searchResult.add(slWraper);
            return searchResult;
                
        }
		
	}
	
	 /**
     * @Description : This is a wrapper class for the search Objects details
     * used in Global search lightning components
     * @Author : Preeti
     * @User Story : US266243 : Custom Components into XCellentCare Partner Portal - Search
     */
	public class SearchListWrapper{
		@AuraEnabled 
		public String objectName;
        @AuraEnabled 
		public String recordId;
		@AuraEnabled 
		public String displayField1;
		@AuraEnabled 
		public String displayField2;
		@AuraEnabled 
		public String displayField3;
		@AuraEnabled 
		public String displayField4;
		@AuraEnabled 
		public String displayField5;
		@AuraEnabled 
		public String displayField6;
		@AuraEnabled 
		public String searchExceedNotification;
		@AuraEnabled 
		public String searchErrorMsg;
		@AuraEnabled 
        public Integer recordsCount;
        @AuraEnabled 
		public String recordTypeName;
        @AuraEnabled 
		public String exceptionMsg;
        
		public SearchListWrapper(String objectName, String recordId,String displayField1,String displayField2,String displayField3,String displayField4,String displayField5,String displayField6,String recordTypeName){		   
			this.objectName = objectName;
            this.recordId = recordId;
			this.displayField1 = displayField1;
			this.displayField2 = displayField2;
			this.displayField3 = displayField3;	
			this.displayField4 = displayField4;
			this.displayField5 = displayField5;
			this.displayField6 = displayField6;			
            this.recordTypeName = recordTypeName;
		}
		public SearchListWrapper(String objectName, String searchExceedNotification){		   
			this.objectName = objectName;
			this.searchExceedNotification = searchExceedNotification;	   
		}
        public SearchListWrapper(String objectName, Integer recordsCount){		   
			this.objectName = objectName;
			this.recordsCount = recordsCount;	   
		}
        public SearchListWrapper(String exceptionMsg){		   
			this.exceptionMsg = exceptionMsg;	   
		}

	}
}