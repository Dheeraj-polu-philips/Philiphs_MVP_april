@isTest
private class B2C_QnRDAO_Test {
    public static String details =  'no further details';
    @testSetup
    static void setupData() {
        List<Q_R_Symptom_Coding__c> recordsToInsert = new List<Q_R_Symptom_Coding__c>();

        // Sample-like data (similar to production patterns) but created in-test.
        recordsToInsert.add(buildSymptom('F02', 'F02-0801', 'F02', '08-Quality is', '01-Device does', details));
        recordsToInsert.add(buildSymptom('F02', 'F02-0802', 'F02', '08-Quality is', '02-Setting li', details));
        recordsToInsert.add(buildSymptom('F03', 'F03-0901', 'F03', '09-Attachment', '01-Attachment', details));

        insert recordsToInsert;
    }

    @isTest
    static void testGetSymptomCoding_FiltersByMainArticleGroupCode() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
        {
        Test.startTest();
        List<Q_R_Symptom_Coding__c> results = B2C_QnRDAO.getSymptomCoding(new Set<String>{ 'F02' });
        Test.stopTest();

        System.assertEquals(2, results.size(), 'Expected only F02 records');
        for (Q_R_Symptom_Coding__c row : results) {
            System.assertEquals('F02', row.Main_Article_Group_Code__c, 'DAO should filter by Main_Article_Group_Code__c');
            System.assertNotEquals(null, row.Id, 'Query should return persisted records');
        }
        }
    }

    @isTest
    static void testGetSymptomCoding_EmptyInputReturnsEmpty() {
          User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
        {
        Test.startTest();
        List<Q_R_Symptom_Coding__c> results = B2C_QnRDAO.getSymptomCoding(new Set<String>());
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Empty input set should return no records');
    }
    }

    private static Q_R_Symptom_Coding__c buildSymptom(
        String mainArticleGroupCode,
        String name,
        String productCategory,
        String code1,
        String code2,
        String code3
    ) {
        Q_R_Symptom_Coding__c row = new Q_R_Symptom_Coding__c();
        row.Name = name;
        row.Main_Article_Group_Code__c = mainArticleGroupCode;
        row.Product_Category_Name__c = productCategory;
        // Restricted picklist in this org; sample data uses en_US.
        row.Language__c = 'en_US';
        row.Code_1__c = code1;
        row.Code_2__c = code2;
        row.Code_3__c = code3;
        return row;
    }
}