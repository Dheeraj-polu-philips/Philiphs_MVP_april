/**
* @File Name : WCClaimStatusHistory.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : January 8, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | January 8, 2025 |   | Initial Version
**/

public without sharing class WCClaimStatusHistory {
	 @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getHistoryDetails(Id recordId) {
        if (recordId == null) {
            throw new AuraHandledException('Record Id cannot be null');
        }

        List<WC_Claim__History> historyRecords = [
            SELECT Id, OldValue, NewValue, toLabel(Field), CreatedBy.Name, ParentId, CreatedDate,CreatedById
            FROM WC_Claim__History
            WHERE ParentId = :recordId AND Field = 'WC_Status__c'
            ORDER BY CreatedDate DESC
        ];
        
        List<Map<String, Object>> result = new List<Map<String, Object>>();
        for (WC_Claim__History record : historyRecords) {
            Map<String, Object> recordMap = new Map<String, Object>();
            recordMap.put('Id', record.Id);
            recordMap.put('OldValue', record.OldValue);
            recordMap.put('NewValue', record.NewValue);
            recordMap.put('Field', record.Field);
            recordMap.put('CreatedByName', record.CreatedBy.Name);
            recordMap.put('ParentId', record.ParentId);
            recordMap.put('CreatedById', record.CreatedById);
            recordMap.put('CreatedDate', record.CreatedDate.format('MM/dd/yyyy hh:mm a'));
            result.add(recordMap);
        }
		System.debug('## hsitory data ==>'+result);
        
        return result;
    }
}