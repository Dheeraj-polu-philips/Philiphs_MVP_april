/****************************************************************************************
* Create Date   :   08-Jul-2025
* Description   :   Test Class to call B2C_BusinessHoursDAO 
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Shanvi         09-Jul-2025       Created  
*****************************************************************************************/
//Test class to call B2C_BusinessHoursDAO

@isTest
private class B2C_BusinessHoursDAOTest {

    @isTest
    static void testGetBusinessHoursbyName() {
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(usr) {
        List<BusinessHours> allBH = [SELECT Id, Name FROM BusinessHours];
        System.assert(allBH.size() > 0, 'There should be at least one BusinessHours record in the test context.');

        Set<String> namesSet = new Set<String>();
        namesSet.add(allBH[0].Name);

        // Call the DAO method
        Test.startTest();
        List<BusinessHours> result = B2C_BusinessHoursDAO.getBusinessHoursbyName(namesSet);
		Test.stopTest();
        // Assert that the result contains the expected record
        System.assertEquals(1, result.size(), 'Should return one BusinessHours record.');
        System.assertEquals(allBH[0].Name, result[0].Name, 'Returned BusinessHours name should match.');
    }
    }
}