public class EmailToCaseMarketplaceHandler {
    Public Static Void emailToCaseAssignment(List<EmailMessage> eMsg) {
    	try {
            List<String> toAddressList = new List<String>();
            for (EmailMessage em : eMsg){
                 toAddressList.add(em.ToAddress);
            }
            List<Case> caseList = new List<Case>();
			
            List<CountrySettings__c> csList = [Select Name, ToAddress__c, Origin__c, Country__c, MarketPlace__c, QueueId__c from CountrySettings__c where ToAddress__c IN: toAddressList];
			
            Map<String,String> queueMap = preProcessQueueMap(csList);
            Map<String,List<CountrySettings__c>> settingsMap = preProcess(csList);
			
			for (EmailMessage em : eMsg) {
				List<CountrySettings__c> settingsList = settingsMap.get(extractDomain(em.FromAddress));
                if(settingsList.size() > 0) {
                   	CountrySettings__c cs = settingsList.get(0);
				
                    Case ca = new Case();
                    ca.Id = em.ParentId;
                    ca.Origin = cs.Origin__c;
                    ca.Marketplace__c = cs.MarketPlace__c;
                    ca.Ship_To_Country__c = cs.Country__c;
                    ca.Case_Domain__c = 'ONLINE SHOP';
                    //ca.OwnerId = '00G7Z000008UyLwUAK';
                    ca.OwnerId = queueMap.get(cs.QueueId__c);
                    caseList.add(ca); 
                }	
			}
            if(caseList.size() > 0) {
                Update caseList;
            }  
    	}
        Catch (Exception ex){
            system.debug('Exception occurred in EmailToCaseMarketplace Trigger, errorMsg='+ex.getMessage()+', errorLine='+ex.getLineNumber());
        }
    }
	
	    
    Private static Map<String,Id> preProcessQueueMap(List<CountrySettings__c> csList) {
		List<String> queueNameList = new List<String>();
		for (CountrySettings__c cs : csList) {
			queueNameList.add(cs.QueueId__c);
		}
        
        Map<String,Id> queueMap = new Map<String,Id>();
		List<Group> groupList =[select Name,Id from Group where Type = 'Queue' AND NAME IN: queueNameList];
        for(Group grp : groupList){
            queueMap.put(grp.Name, grp.Id);
        }
        
		return queueMap;
	}
	
	
	Private static Map<String,List<CountrySettings__c>> preProcess(List<CountrySettings__c> csList) {
		Map<String,List<CountrySettings__c>> settingsMap = new Map<String,List<CountrySettings__c>>();
		
		for (CountrySettings__c countrySettings : csList){
			if(!settingsMap.containsKey(countrySettings.Name)) {
				List<CountrySettings__c> settingsList = new List<CountrySettings__c>();
				settingsList.add(countrySettings);
				settingsMap.put(countrySettings.Name,settingsList);
			}
			else {
				List<CountrySettings__c> settingsList = settingsMap.get(countrySettings.Name);
				settingsList.add(countrySettings);
				settingsMap.put(countrySettings.Name,settingsList);
			}
		}
        
		return settingsMap;
	}
    
    private static string extractDomain(string formAddress){
        String[] arr = formAddress.split('\\@')[1].split('\\.');
        String domain = arr[arr.size()-2] + '.' + arr[arr.size()-1];
        
        return domain;
    }
    
}