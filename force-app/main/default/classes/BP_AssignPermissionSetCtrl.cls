/**
* @Author  : Sayali J
* @Date : 31/10/2023
* @Project: Oral Health care
* @Description  : Class used to assign permission set to user which calls from flow:BP_Assign_Permission_Set 
* @Test Class : BP_AssignPermissionSetCtrlTest

* */
public class BP_AssignPermissionSetCtrl {
 @InvocableMethod(label='AssignPermissionSet')
  
    public static List<String> assignPermissionSet(List<InputVariables> inputVariables){
        
        //Get the inputs
        List<Id> passedInUserId = inputVariables.get(0).userIdList;
        List<Id> passedInPerSetId = inputVariables.get(0).PerSetIdList;
        List<String> rtnlst = new List<String>();
        
      
        List<PermissionSetAssignment> perSetAssignLst = new List<PermissionSetAssignment>();
        for(Id perId : passedInPerSetId){
            for(Id uId :passedInUserId){
                    PermissionSetAssignment psa = new PermissionSetAssignment();
                    psa.AssigneeId = uId ;
                    psa.PermissionSetId = perId;
                    perSetAssignLst.add(psa);
            }
        }
        try{
            if(!perSetAssignLst.isEmpty()){
                Database.insert(perSetAssignLst, false);
                rtnlst.add('Success');
            }
        }catch(Exception ex){
            rtnlst.add('Error: '+ex.getMessage());
        }
       
        
        return rtnlst;
    }
    
    public class InputVariables{
        @InvocableVariable
        public List<Id> userIdList;
        
        @InvocableVariable
        public List<Id> PerSetIdList;
        
    }

}