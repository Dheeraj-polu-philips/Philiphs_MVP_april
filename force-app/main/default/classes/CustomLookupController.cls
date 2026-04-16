/**@Last Modified By : Anshuman Pratap Singh ((US3361046) ST Issues Implementation)
**/
public with sharing class CustomLookupController {
    
    @AuraEnabled
    public static List<RecordsData> fetchRecords(String objectName, String filterField, String searchString, String value) {
        try {
            List<RecordsData> recordsDataList = new List<RecordsData>();
            String query = 'SELECT Id,isPersonAccount, ' + filterField + '  FROM '+objectName;
            if(String.isNotBlank(value)) {
                query += ' WHERE Id = \''+ String.escapeSingleQuotes(value) + '\' LIMIT 5';
            } else {
                query += ' WHERE '+filterField+
                    ' LIKE ' + '\'' + String.escapeSingleQuotes(searchString.trim()) + '%\' LIMIT 5';
            }
            system.debug('query'+query);
            for(SObject s : Database.query(query)) {
                recordsDataList.add( new RecordsData((String)s.get(filterField), (String)s.get('id'),(boolean)s.get('IsPersonAccount')) );
            }
            return recordsDataList;
        } catch (Exception err) {
            if ( String.isNotBlank( err.getMessage() ) && err.getMessage().contains( 'error:' ) ) {
                throw new AuraHandledException(err.getMessage().split('error:')[1].split(':')[0] + '.');
            } else {
                throw new AuraHandledException(err.getMessage());
            }
        }
    }
    
    public class RecordsData {
        @AuraEnabled public String label;
        @AuraEnabled public String value;
        @AuraEnabled public boolean isPersonAccount;
        public RecordsData(String label, String value,boolean isPersonAccount) {
            this.label = label;
            this.value = value;
            this.isPersonAccount = isPersonAccount;
        }
    }
}