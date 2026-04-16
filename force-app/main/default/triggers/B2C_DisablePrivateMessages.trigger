/** * File Name: B2C_disablePrivateMessages
* Description : This trigger disables the functioanlity to send private messages via chatter
* Copyright : Wipro Ltd. 
* * @author : Anjali Shukla
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
       03/22/2017  Anjali Shukla        Added new test methods
	   04/05/2022  Piyush Sharma		Added "If Condition" (Line 12) to bypass trigger when updating media from UI.
* */
trigger B2C_DisablePrivateMessages on ChatterMessage (before insert) {
 ChatterMessage[] messages = Trigger.new;
    if(!B2C_KM_ArticleAndMediaSections.shareDAMFiles)
    {
        for (ChatterMessage currentMessage : messages) {
            currentMessage.addError('Private Messaging is disabled');
        }
    }
}