/****************************************************************************************
* Create By     :   Wipro
* Create Date   :   10-March-2020
* Description   :   Class to display agent Name, Philips logo and waiting time details in Chat page
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Pushkar          10-March-2020       Created  
*****************************************************************************************/
//Class to display agent details in Chat page
global class D2B_CustomChatWindowController {


    @RemoteAction
    global static Integer getwaittime(String buttonId){
       //System.debug(''+buttonId);
      aggregateResult res = [SELECT avg(WaitTime) avgtime1 FROM LiveChatTranscript WHERE CreatedDate = today AND LiveChatButtonId = : buttonId];
         Integer avgtime = integer.valueOf(res.get('avgtime1'));
        //System.debug('****'+avgtime);
        return avgtime;
    }
    
    
    //Method to get philips logo for agent in chat page
    @RemoteAction
    global static String getImage(String userId){
        User usr = [SELECT SmallPhotoUrl FROM User WHERE Id =: userId];

        return usr.SmallPhotoUrl;
    }
    
    //Method to get and display First Name of the user in chat page
    @RemoteAction
    global static String getName(String userId){
        System.debug('@@@'+userId);
        User usr = [SELECT FirstName FROM User WHERE Id =: userId];
         
        return usr.FirstName;
    }
    
}