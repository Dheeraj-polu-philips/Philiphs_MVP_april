/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   24-05-2019 
* Description   :  server side class for lightning component change owner
* Modification Log:
*    
*   Developer           Date          Description
*    
*    SKundu         24-05-2019       Created  
*****************************************************************************************/
public class B2C_KM_UpdateChangeOwnerController {
    //to get the selected user
    @AuraEnabled
    public static List < User > fetchUser(String searchKeyWord) {
        String searchKey = searchKeyWord + '%';
        List < User > returnList = new List < User > ();
        List < User > usrLst = [select id, Name from User where Name LIKE: searchKey];
        for (User usr: usrLst) {
            returnList.add(usr);
        }
        return returnList;
    }
    //to invoke the batch for updating the creator field
    @AuraEnabled
    public static void updateRecord(ID OwnerId, Id OldOwnerId) {
        B2C_KM_UpdateOwnerControllerBatch bt = new B2C_KM_UpdateOwnerControllerBatch(OwnerId,OldOwnerId);
        
        If(Test.isRunningTest()){
      		ID batchprocessid = Database.executeBatch(bt,1);
      		System.abortJob(batchprocessid);
		}else{
      		Database.executeBatch(bt,1);
		}
    }
}