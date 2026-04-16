/**
@Classname :       B2C_PTP_Product_Test_TriggerHandler
@Description :     This class is the service class for the B2C_PTP_Product_Test_Trigger.
@author:           Diksha Batra
@Last Modified:    12th Sept 2016
**/
public class B2C_PTP_Product_Test_TriggerHandler {
    /**@Description: This method is used to delete the image attachment (Child object) if either record type is changed or
                        if product is changed.
       @Param1:      List of Product Test.
       @Return:      Void.
    **/
    
    public static void DeleteImageAttachment(List<Product_Test__c> ProductTestList)
    {
    system.debug('---ProductTestList'+ProductTestList);
         Set<ID> PtestIds = new Set<ID>();
        for (Product_Test__c ptest : ProductTestList) {
        Product_Test__c oldptest = (Product_Test__c)Trigger.oldMap.get(ptest.Id);
            if (oldptest.RecordTypeID <> ptest.RecordTypeID || oldptest.Product__c <> ptest.Product__c) {
               PtestIds.add(ptest.ID);
           }
         }
        List<Attachment> attachmentListManual = new List<Attachment>([Select id ,ParentId ,ContentType, Description from  Attachment WHERE Description = 'Product Image' AND parentId IN: PtestIds LIMIT 1]);        
             if(attachmentListManual.size() > 0 ){
                delete attachmentListManual;
                B2C_PTP_checkRecursiveExecution.isFirstExecution = false;
            }
            
        List<Attachment> attachmentList = new List<Attachment>([Select id ,ParentId ,ContentType, Description from  Attachment WHERE Description = 'Manual' AND parentId IN: PtestIds LIMIT 1]);        
             if(attachmentList.size() > 0 ){
                 delete attachmentList;
                 B2C_PTP_checkRecursiveExecution.isFirstExecution = false;
            }
        
        }
        
         /**@Description: This method is used to update ReviewLink in bv preview
       @Param1:      List of Product Test.
       @Return:      Void.
    **/
    public static void removeBVPreviewLink(List<Product_Test__c> ProductTestList){
        for (Product_Test__c ptest : ProductTestList) {
            if(ptest.No_Philips_Review__c){
                
                 ptest.Product_Review_links_for_retailers__c = null;
                 ptest.Platform_Name_1__c = null;
            }
            
        }
        
        
    }
    public static void updateBVPreviewLink(List<Product_Test__c> ProductTestList)
    {
    List<Product_Test__c> ProductTestListForLink= new List<Product_Test__c>();
    for (Product_Test__c ptest : ProductTestList) {
        Product_Test__c oldptest = (Product_Test__c)Trigger.oldMap.get(ptest.Id);
         if ((oldptest.Campaign_ID__c<> ptest.Campaign_ID__c || ptest.Campaign_ID__c != null) && (!ptest.No_Philips_Review__c)) {
            if (oldptest.Preview_Link__c<> ptest.Preview_Link__c|| oldptest.Product_Review_links_for_retailers__c<> ptest.Product_Review_links_for_retailers__c) {
                ptest.Product_Review_links_for_retailers__c = ptest.Preview_Link__c ;
            }
         }
       }
    }
    
         /**@Description: This method is used to update BV User token
       @Param1:      List of Product Test.
       @Return:      Void.
    **/
   /*public static void updateBVUserToken(List<Product_Test__c> ProductTestList)
    {
      
      for(Product_Test__c ptr : ProductTestList)
      {
         if(ptr.Id != Null)
        {
            string MD5string = 'date='+ptr.CreatedDate.year()+ptr.CreatedDate.month()+ptr.CreatedDate.day()+'&MaxAge=365&IncentivizedReview=True';
            Blob targetBlob = Blob.valueOf(MD5string);
            String hashkey = Label.B2C_PTP_BV_hashkey;
            String Finalresult = hashkey+MD5string;
            Blob hashfinal = Blob.Valueof(Finalresult);
            Blob hash = Crypto.generateDigest('MD5', hashfinal );
            String md5Hashcode =EncodingUtil.convertToHex(hash);
            ptr.BV_User_Token__c= md5Hashcode+EncodingUtil.convertToHex(targetBlob);
        }
        else
        {
          string MD5string = 'date='+date.today().year()+date.today().month()+date.today().day()+'&MaxAge=365&IncentivizedReview=True';
            Blob targetBlob = Blob.valueOf(MD5string);
            String hashkey = Label.B2C_PTP_BV_hashkey;
            String Finalresult = hashkey+MD5string;
            Blob hashfinal = Blob.Valueof(Finalresult);
            Blob hash = Crypto.generateDigest('MD5', hashfinal );
            String md5Hashcode =EncodingUtil.convertToHex(hash);
            ptr.BV_User_Token__c= md5Hashcode+EncodingUtil.convertToHex(targetBlob);
        }
      }
    
    } */

}