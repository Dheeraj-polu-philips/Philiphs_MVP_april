/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   20-Jul-2018
* Description   :  class to update case contact.
* Modification Log:
*    
*   Developer           Date          Description
*    
*    Pavan ME         20-Jul-2018       Created  
----------------------------------------------------------------------------------------
*  US 928538 : Added logic for updating the Business Type field at case level for chat originating from DA chat buttons
*   Developer           Date            Description
*    
*   Anustup Biswal      15-Oct-2020     Updated  Business Type field to DA when chat created from DA- chat buttons
*****************************************************************************************/


public inherited sharing class B2C_OmniChan_UpdateCaseContact {
    //@InvocableMethod(label='B2C_OmniChan_UpdateCaseContact' description='Update field on account:Permission Granted')

  public static void OmniChan_UpdateCaseContact(List<Id> livechatId) 
  {
      List<Case> caseConList = new List<Case>();
      for(LiveChatTranscript lct : [Select case.account.PersonContactId, case.Id,LiveChatButton.DeveloperName,case.isD2BCase__c from LiveChatTranscript where  
                                    id IN: livechatId and status = 'Completed'])
     {
         Case cas = new Case();
         
         cas.Id = lct.case.Id;
         if(lct.case.isD2BCase__c != 'Yes'){
             cas.contactId = lct.case.account.PersonContactId;
         }
         
         //For cases created from DA chat buttons, the Business Type field is updated to DA
         if(!Test.isRunningTest())
         if(lct.LiveChatButton.DeveloperName.startsWith('DA_'))
         {
             cas.Business_Type__c = 'DA';
         }
         caseConList.add(cas);
     }
      
      if(caseConList.size()>0)
      {
          try{
          update caseConList;
          }catch(Exception e){
            System.debug('***Exception occurs while updating case owner****'+e.getMessage());              
          }
      }
  }
    
    //Assign Case owner as Transcript Owner->Anustup
    @future
    public static void updateD2Bowner(map<id,id> owncase)
    {
        //added FOR UPDATE key word by Nithin Vemula as part of US-3179823
        List<Case> caseList = [select id,ownerId from Case where id in:owncase.keyset() FOR UPDATE];
        List<Case> updatedList = new List<Case>();
        for(case c : caseList)
        {
            c.ownerId = owncase.get(c.id);
            updatedList.add(c);
        }
        //Empty check added as a part of US-2596081
        if(!updatedList.isEmpty()){
            update updatedList;  
        }
    } 
}