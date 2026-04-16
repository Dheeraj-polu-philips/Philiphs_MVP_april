/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   09-Jul-2018
* Description   :   Class to display agent Name, Philips logo and waiting time details in Chat page
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * SaiHarish          09-Jul-2018       Created  
*****************************************************************************************/
//Class to display agent details in Chat page
global class B2C_CustomChatWindowController {


    @RemoteAction
    global static Integer getwaittime(String buttonId){
       System.debug('@@@buttonId'+buttonId);
      aggregateResult res = [SELECT avg(WaitTime) avgtime1 FROM LiveChatTranscript WHERE CreatedDate = today AND LiveChatButtonId = : buttonId];
         system.debug('@@@res' +res);
         Integer avgtime = integer.valueOf(res.get('avgtime1'));
        System.debug('****avgtime'+avgtime);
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
        string firstName = '';
        User usr = [SELECT FirstName FROM User WHERE Id =: userId];
         system.debug('@@@usr'+usr);
        if(usr.FirstName == null || usr.FirstName == ''){
            firstName = usr.FirstName;
        }
        return firstName;
    }
    
}