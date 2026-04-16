/*===================================================================================
* Class :          	B2C_LiveChatBotController_GetName 
* Author :          Balaji G 
* Version :         1.0
* Description :     B2C_LiveChatBotController_GetName handle the operations to return Account name related to live chat bot for Inida
* Created Date :    04-May-2021
* Iteration :       1
* Date Modified             Modified By             Description of the update

==================================================================================*/
public class B2C_LiveChatBotController_GetName {
    
    public class chatBotOutput{
        @InvocableVariable (required=true)
        public String FirstName;  
        
        @InvocableVariable (required=false)
        public String LastName;
    }
    
    public class chatBotInput{
        @InvocableVariable(label='Live Case Id' required=true)
        public Id bliveCaseId;
        
    }
   /*
*param:List <chatBotInput>
*Description: update existing Case which is created from Live chat and associating product with case
*Return:List.
*/ 
    @InvocableMethod(label='Get FirstName')    
    public static List<chatBotOutput> GetFirstName(List<chatBotInput> details){
        
        chatBotInput od = new chatBotInput();
        
        if(details.size() > 0){
            od = details[0];
        }
        Case cs = [SELECT Id, AccountId 
                   FROM Case WHERE Id=: od.bliveCaseId];
        
        String Fname =[select id,Firstname from account where id =: cs.AccountId].Firstname;
        String Lname =[select id,Lastname from account where id =: cs.AccountId].Lastname;
        
        try{
            Update cs;
            List<chatBotOutput> copList = new List<chatBotOutput>();
            chatBotOutput cop = new chatBotOutput();
            cop.FirstName = Fname;
            cop.LastName = Lname;
            copList.add(cop);
            return copList;
        }Catch(Exception e){
            System.debug('Exception in line : '+e.getLineNumber());
            System.debug('Exception Message : '+e.getMessage());
            List<chatBotOutput> copList = new List<chatBotOutput>();
            chatBotOutput cop = new chatBotOutput();
            cop.FirstName ='User';
            cop.LastName ='User';
            copList.add(cop);
            return copList;
        }
        
    }
    
}