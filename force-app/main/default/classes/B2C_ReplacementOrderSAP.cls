/*****
ClassName: B2C_ReplacementOrderSAP
Description: This class is written to receive requests related to Replacement Order from SAP.
Author: Dipali Vijapure
Last Modified: 07 July 2015
*****/
public inherited sharing  class B2C_ReplacementOrderSAP
{
    public static void updateReplacementOrderStatus(B2C_WorkOrderClass.WorkOrderWrapperObject sapInformation)
    {
        try{
         Case existingCase;
         If(sapInformation.mainDataIncidentNumberCall != null && sapInformation.mainDataIncidentNumberCall != ''){
             existingCase= B2C_CaseDAO.getWorkOrderexistingCaseInfo(sapInformation.mainDataIncidentNumberCall);
             system.debug('existingCase......' + existingCase);
         }
          if(existingCase != null)
          {
              if (sapInformation.statusDataDescription != null && sapInformation.statusDataDescription != '')
              {
                  existingCase.Replacement_Order_Status__c = sapInformation.statusDataDescription ;
                  system.debug('statusDataDescription...' + existingCase.Replacement_Order_Status__c);
              }
              if(sapInformation.statusDataTimeStamp != null && sapInformation.statusDataTimeStamp != '')
              {
                  existingCase.RO_Last_Update__c = DateTime.ValueOfGMT(sapInformation.statusDataTimeStamp);
              }
              update existingCase;
          }
          }
       Catch(DmlException e){
            System.debug('An error occurs :- '+ e.getMessage());
           }
        
    }
}