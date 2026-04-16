/**
* @Classname : B2C_PTP_HybrisPTRUpdate
* @Description : This class is used to handle hybris response (Soap webservice)
* @Author: Nitesh Mishra
*/
global class B2C_PTP_HybrisPTRUpdate {
    //use to update the Offerlink and status on PTR
    webservice static string getPTRStatusUpdate(String ptrID, string ptrStatus, String Offerlink, String noStatusReason) {
        try{
            string result = 'Fail';
            if(ptrStatus == 'Sent Offerlink' || ptrStatus == 'Product Sent'){
                Product_Test_Registration__c ptrRecord = new Product_Test_Registration__c();
                ptrRecord.id = ptrID;
                ptrRecord.Status__c = ptrstatus;
                 ptrRecord.Country_Admin_Action__c = ptrstatus;
                 ptrRecord.First_Offerlink_Sent_Date__c = system.now();
                if(Offerlink != null & !string.isEmpty(Offerlink))
                {
                ptrRecord.PTP_Hybris_Offer_Link__c = Offerlink;
               // ptrRecord.Country_Admin_Action__c = 'Offerlink Sent';
               // ptrRecord.Offer_link_Assigned__c= true;
                }
                if(ptrStatus == 'Sent Offerlink'){
                     ptrRecord.Country_Admin_Action__c = 'Offerlink Sent';
                }
                update ptrRecord; 
                result = 'success'; 
            }
            else if(noStatusReason != null && !string.isEmpty(noStatusReason) )
                {
                Product_Test_Registration__c ptrRecord = new Product_Test_Registration__c();
                ptrRecord.id = ptrID;
                //ptrRecord.PTP_Hybris_Reason_Field__c= noStatusReason;
                ptrRecord.Country_Admin_Action__c = noStatusReason;
                update ptrRecord; 
                result = 'success';
                }
            else{
                result = 'Status Incorrect';
            }
            
            return result;
        }
        catch (Exception exc)
        {
            system.debug('errorMsg'+exc.getMessage());
            system.debug('errorLine'+exc.getLineNumber());
            system.debug('errorgetCause'+exc.getCause());
            system.debug('exc : '+ exc);       
            string error = 'Error message : '+exc.getMessage()+' Error LineNumber : '+exc.getLineNumber()+' Error TypeName : '+ exc.getTypeName()+' Error Cause : '+exc.getCause() ;            
            Error_Log__c errorLogList = new Error_Log__c ();
            errorLogList.Error_Description__c = error;
            errorLogList.Message_Body__c = 'B2C_PTP_HybrisPTRUpdate :'+exc+'';
            try{
                  insert errorLogList;
            }
            catch (Exception excInsert)
        {
             system.debug('excInsert: '+ excInsert);
        }
            system.debug('errorLogList: '+ errorLogList);
            return exc.getMessage();
            
        }
    }
    
}