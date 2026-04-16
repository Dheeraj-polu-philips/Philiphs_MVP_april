/**
@Classname :       B2C_PTP_TriggerToFetchAttacmentUrlID
@Description :     This class is the service class for the B2C_AttachmentTrigger which fetches the attachment ID and Attachment URL if uploaded attachment is image
                    and Attachment is child of Product Test.
@author:           Diksha Batra
@Last Modified:    12th Sept 2016
**/
public class B2C_PTP_TriggerToFetchAttacmentUrlID
{
    /**@Description: This method is used to fetch the attachment ID and Attachment URL if uploaded attachment is image
                    and Attachment is child of Product Test.
       @Param1:      List of Attachments.
       @Return:      Void.
    **/
    /*
* Description : Multiple product set up in Creation Page
                Multiple product set up - Creation Page (Known/Private Mode)
* User Story  : US300931 and 334081
* Modified By : Rahul Sharma
*/
    public static void FetchAttacmentUrlID(List<Attachment> attachmentList)
    {
        
        Set<Id> setPTestId = new Set<ID>();
        List<Attachment> attachlist = new List<Attachment>();
        Map<Id,List<Attachment>> mapPtestToAttList = new Map<Id,List<Attachment>>();
        Map<Id,Product_Test__c> mapIDToPtest = new Map<Id,Product_Test__c>();
        Product_Test__c ptestObj = new Product_Test__c();
        
        B2C_PTP_Community_URL__c commurl =B2C_PTP_Community_URL__c.getInstance();
        String attachmentUrl = commurl.Attachment_URL__c ;
        String baseurl = commurl.B2C_PTP_Community_URL_Address__c;
        if(baseurl != null && baseurl.length() >2 ) {
            baseurl = baseurl.substring(0,baseurl.length()-2);
        }
        for(Attachment attObj : attachmentList){
            setPTestId.add(attObj.parentId); 
        }
       attachlist = [select id,name,parentId,Description from Attachment where parentId in :setPTestId];
       for(Attachment att :attachlist ){
            mapPtestToAttList.put(att.parentId,attachlist);
       }

       for(Attachment att :attachlist ){
          if(mapPtestToAttList.containsKey(att.parentId)) {
          if(att.ParentId.getSobjectType() == Product_Test__c.SobjectType){
               ptestObj.ID = att.ParentId;
               if(att.Description == 'Product Image'){
                                               ptestObj.AttachmentID__c = att.Id ;
                                               ptestObj.Product_Imge_URL__c = baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               //Changes done to save multiple product images US300931 and 334081 @ Rahul Sharma
               if(att.Description == 'Product Image 1'){
                                               ptestObj.AttachmentID_1__c = att.Id ;
                                               ptestObj.Product_Image_URL_1__c = baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               if(att.Description == 'Product Image 2'){
                                               ptestObj.AttachmentID_2__c = att.Id ;
                                               ptestObj.Product_Image_URL_2__c = baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               if(att.Description == 'Product Image 3'){
                                               ptestObj.AttachmentID_3__c = att.Id ;
                                               ptestObj.Product_Image_URL_3__c = baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               if(att.Description == 'Product Image 4'){
                                               ptestObj.AttachmentID_4__c = att.Id ;
                                               ptestObj.Product_Image_URL_4__c = baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               //Changes end here US300931 and 334081 @ Rahul Sharma
               if(att.Description == 'Terms and Conditions'){
                                    ptestObj.Product_TermsConditions_URL__c = baseurl + attachmentUrl +  att.Id;           
               }
               if(att.Description == 'Manual'){
                                ptestObj.Product_Manual_URL__c  = baseurl + attachmentUrl +  att.Id;
               }
               //Changes done to save multiple product images US300931 and 334081 @ Rahul Sharma
               if(att.Description == 'Manual 1'){
                                ptestObj.Product_Manual_URL_1__c  = baseurl + attachmentUrl +  att.Id;
               }
               if(att.Description == 'Manual 2'){
                                ptestObj.Product_Manual_URL_2__c  = baseurl + attachmentUrl +  att.Id;
               }
               if(att.Description == 'Manual 3'){
                                ptestObj.Product_Manual_URL_3__c  = baseurl + attachmentUrl +  att.Id;
               }
               if(att.Description == 'Manual 4'){
                                ptestObj.Product_Manual_URL_4__c  = baseurl + attachmentUrl +  att.Id;
               }
               //Changes end here US300931 and 334081 @ Rahul Sharma
               mapIDToPtest.put(att.parentId,ptestObj);
          }
          }
      }
       update mapIDToPtest.values();
    }
    //Below method written to update two custom field for US306755 @Rahul Sharma
    public static void FetchReviewAttacmentUrlID(List<Attachment> attachmentList)
    {
        
        Set<Id> setPTRId = new Set<ID>();
        List<Attachment> attachlist = new List<Attachment>();
        Map<Id,List<Attachment>> mapPTRToAttList = new Map<Id,List<Attachment>>();
        Map<Id,Product_Test_Registration__c> mapIDToPtr = new Map<Id,Product_Test_Registration__c>();
        Product_Test_Registration__c ptrObj = new Product_Test_Registration__c();
        
        B2C_PTP_Community_URL__c commurl =B2C_PTP_Community_URL__c.getInstance();
        String attachmentUrl = commurl.Attachment_URL__c ;
        String baseurl = commurl.B2C_PTP_Community_URL_Address__c;
        if(baseurl != null && baseurl.length() >2 ) {
            baseurl = baseurl.substring(0,baseurl.length()-2);
        }
        for(Attachment attObj : attachmentList){
            setPTRId.add(attObj.parentId); 
        }          
       attachlist = [select id,name,parentId,Description from Attachment where parentId in :setPTRId];
       List<Product_Test_Registration__c > PTR = new List<Product_Test_Registration__c >();
        PTR = [select id,Product_Test__r.Platform_Name_1__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Product_Test__r.Platform_Name_4__c,Product_Test__r.Platform_Name_5__c,Product_Test__r.Platform_Name_6__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c from Product_Test_Registration__c where Id in :setPTRId];
       if(PTR.size() != 0)
       {
       for(Attachment att :attachlist ){
            mapPTRToAttList.put(att.parentId,attachlist);
       }

       for(Attachment att :attachlist ){
          if(mapPTRToAttList.containsKey(att.parentId)) {
          if(att.ParentId.getSobjectType() == Product_Test_Registration__c.SobjectType){
               ptrObj.ID = att.ParentId;
               if(att.Description == PTR[0].Product_Test__r.Platform_Name_2__c){
                                               ptrObj.Review_2_AttachmentId__c= att.Id ;
                                               ptrObj.Review_2_Image_URL__c= baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               
               if(att.Description == PTR[0].Product_Test__r.Platform_Name_3__c){
                                               ptrObj.Review_3_AttachmentId__c= att.Id ;
                                               ptrObj.Review_3_Image_URL__c= baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               if(att.Description == PTR[0].Product_Test__r.Platform_Name_4__c){
                                               ptrObj.Review_4_AttachmentId__c= att.Id ;
                                               ptrObj.Review_4_Image_URL__c= baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               if(att.Description == PTR[0].Product_Test__r.Platform_Name_5__c){
                                               ptrObj.Review_5_AttachmentId__c= att.Id ;
                                               ptrObj.Review_5_Image_URL__c= baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               if(att.Description == PTR[0].Product_Test__r.Platform_Name_6__c){
                                               ptrObj.Review_6_AttachmentId__c= att.Id ;
                                               ptrObj.Review_6_Image_URL__c= baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               if(att.Description == PTR[0].Product_Test__r.Platform_Name_7__c){
                                               ptrObj.Review_7_AttachmentId__c= att.Id ;
                                               ptrObj.Review_7_Image_URL__c= baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               if(att.Description == PTR[0].Product_Test__r.Platform_Name_8__c){
                                               ptrObj.Review_8_AttachmentId__c= att.Id ;
                                               ptrObj.Review_8_Image_URL__c= baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               if(att.Description == PTR[0].Product_Test__r.Platform_Name_9__c){
                                              ptrObj.Review_9_AttachmentId__c= att.Id ;
                                               ptrObj.Review_9_Image_URL__c= baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               if(att.Description == PTR[0].Product_Test__r.Platform_Name_10__c){
                                               ptrObj.Review_10_AttachmentId__c= att.Id ;
                                               ptrObj.Review_10_Image_URL__c= baseurl + attachmentUrl +  att.Id + '&entity=' + System.now();
               }
               
                  mapIDToPtr.put(att.parentId,ptrObj);
          }
          }
      }
      }
       update mapIDToPtr.values();
    }
    
}