/**
 * @description         : This class is created for LWC component b2C_KM_KnowledgeDetailCustom and Aura component B2C_KM_SwapArticleSections . 
 * @author              : Piyush Sharma
 * @created on          : 31-5-2022
 * @modified on			: 27-9-2022
**/
public with sharing class B2C_KM_KnowledgeDetailCustomController {
    @AuraEnabled(cacheable=true)
    public static Master_Product__c getCodeName(String recordId){
        System.debug(recordId);
        Knowledge_Article__kav kavArticle = [SELECT Id, Main_Article_Group_Code__c FROM Knowledge_Article__kav WHERE Id =: recordId LIMIT 1];
        List<Master_Product__c> masterProducts = [SELECT Id, Business_Group_Code__c,Business_Group_Name__c,Business_Unit_Code__c,Business_Unit_Name__c,Main_Article_Group_Code__c,Main_Article_Group_Name__c,Name FROM Master_Product__c where Main_Article_Group_Code__c =: kavArticle.Main_Article_Group_Code__c And Main_Article_Group_Code__c != NULL LIMIT 1]; 
        if(!masterProducts.isEmpty() && masterProducts.size() > 0) {
            return masterProducts[0];
        }
        return null;
    }

    @AuraEnabled()
    public static Master_Product__c getCodeNameonSoftRefresh(String recordId){
        System.debug(recordId);
        Knowledge_Article__kav kavArticle = [SELECT Id, Main_Article_Group_Code__c FROM Knowledge_Article__kav WHERE Id =: recordId LIMIT 1];
        Master_Product__c masterProductCodeName = [SELECT Id, Business_Group_Code__c,Business_Group_Name__c,Business_Unit_Code__c,Business_Unit_Name__c,Main_Article_Group_Code__c,Main_Article_Group_Name__c,Name FROM Master_Product__c where Main_Article_Group_Code__c =: kavArticle.Main_Article_Group_Code__c And Main_Article_Group_Code__c != NULL LIMIT 1]; 
        System.debug(masterProductCodeName);
        return masterProductCodeName;
    }

    @AuraEnabled()
    public static void swapSection(Integer startPoint, Integer endPoint, String recordId){
        System.debug(startPoint);System.debug(endPoint);System.debug(recordId);
        String TempTitle1 = '';String TempTitle2 = '';
        String TempBodydepricated1 = '';String TempBodydepricated2 = '';
        String TempBody1 = '';String TempBody2 = '';
        String TempImage1 = '';String TempImage2 = '';
        String TempAltImage1 = '';String TempAltImage2 = '';
        String TempVideo1 = '';String TempVideo2 = '';
        String TempYouVideo1 = '';String TempYouVideo2 = '';
        String TempAttachment1 = '';String TempAttachment2 = '';
        String TempAltAttachment1 = '';String TempAltAttachment2 = '';
        String TempMain1Image2 = '';String TempMain2Image2 = '';
        String TempMain1AltTagImage2 = '';String TempMain2AltTagImage2 = '';
        String TempMain1Image3 = '';String TempMain2Image3 = '';
        String TempMain1AltTagImage3 = '';String TempMain2AltTagImage3 = '';
        String TempMain1Image4 = '';String TempMain2Image4 = '';
        String TempMain1AltTagImage4 = '';String TempMain2AltTagImage4 = '';
        String TempMain1Image5 = '';String TempMain2Image5 = '';
        String TempMain1AltTagImage5 = '';String TempMain2AltTagImage5 = '';
        String TempMain1Image6 = '';String TempMain2Image6 = '';
        String TempMain1AltTagImage6 = '';String TempMain2AltTagImage6   = '';
        Knowledge_Article__kav kav1 = new Knowledge_Article__kav();
        Knowledge_Article__kav kav2 = new Knowledge_Article__kav();
        List<Knowledge_Article__kav> kavList = new List<Knowledge_Article__kav>();
        
        if(startPoint == 1) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title1__c,BodyRich1__c,Body1__c,Image1__c,Alt_Tag_Image1__c,Video1__c,Attachment1__c,Alt_Tag_Attachment1__c,YouTube_Video1__c,Image1_1__c,Alt_Tag_Image1_1__c,Image1_2__c,Alt_Tag_Image1_2__c,Image1_3__c,Alt_Tag_Image1_3__c,Image1_4__c,Alt_Tag_Image1_4__c,Image1_5__c,Alt_Tag_Image1_5__c FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempBodydepricated1 = kav1.Body1__c;
            TempTitle1 = kav1.Title1__c; 
            TempBody1 = kav1.BodyRich1__c; 
            TempImage1 = kav1.Image1__c;
            TempAltImage1 = kav1.Alt_Tag_Image1__c;
            TempVideo1 = kav1.Video1__c;
            TempYouVideo1 = kav1.YouTube_Video1__c;
            TempAttachment1 = kav1.Attachment1__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment1__c;
            TempMain1Image2 = kav1.Image1_1__c;
            TempMain1AltTagImage2 =kav1.Alt_Tag_Image1_1__c;
            TempMain1Image3 = kav1.Image1_2__c;
            TempMain1AltTagImage3 =kav1.Alt_Tag_Image1_2__c;
            TempMain1Image4 = kav1.Image1_3__c;
            TempMain1AltTagImage4 =kav1.Alt_Tag_Image1_3__c;
            TempMain1Image5 = kav1.Image1_4__c;
            TempMain1AltTagImage5 =kav1.Alt_Tag_Image1_4__c;
            TempMain1Image6 = kav1.Image1_5__c;
            TempMain1AltTagImage6 =kav1.Alt_Tag_Image1_5__c;
            
        }
        if(startPoint == 2) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title2__c,BodyRich2__c,Body2__c,Image2__c,Alt_Tag_Image2__c,Video2__c,Attachment2__c,Alt_Tag_Attachment2__c,YouTube_Video2__c,Image2_1__c,Alt_Tag_Image2_1__c,Image2_2__c,Alt_Tag_Image2_2__c,Image2_3__c,Alt_Tag_Image2_3__c,Image2_4__c,Alt_Tag_Image2_4__c,Image2_5__c,Alt_Tag_Image2_5__c FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempBodydepricated1 = kav1.Body2__c;
            TempTitle1 = kav1.Title2__c; 
            TempBody1 = kav1.BodyRich2__c; 
            TempImage1 = kav1.Image2__c;
            TempAltImage1 = kav1.Alt_Tag_Image2__c;
            TempVideo1 = kav1.Video2__c;
            TempYouVideo1 = kav1.YouTube_Video2__c;
            TempAttachment1 = kav1.Attachment2__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment2__c;
            TempMain1Image2 = kav1.Image2_1__c;
            TempMain1AltTagImage2 =kav1.Alt_Tag_Image2_1__c;
            TempMain1Image3 = kav1.Image2_2__c;
            TempMain1AltTagImage3 =kav1.Alt_Tag_Image2_2__c;
            TempMain1Image4 = kav1.Image2_3__c;
            TempMain1AltTagImage4 =kav1.Alt_Tag_Image2_3__c;
            TempMain1Image5 = kav1.Image2_4__c;
            TempMain1AltTagImage5 =kav1.Alt_Tag_Image2_4__c;
            TempMain1Image6 = kav1.Image2_5__c;
            TempMain1AltTagImage6 =kav1.Alt_Tag_Image2_5__c;
            
        }
        
        if(startPoint == 4) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title4__c,BodyRich4__c,Body4__c,Image4__c,Alt_Tag_Image4__c,Video4__c,Attachment4__c,Alt_Tag_Attachment4__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempBodydepricated1 = kav1.Body4__c;
            TempTitle1 = kav1.Title4__c; 
            TempBody1 = kav1.BodyRich4__c; 
            TempImage1 = kav1.Image4__c;
            TempAltImage1 = kav1.Alt_Tag_Image4__c;
            TempVideo1 = kav1.Video4__c;
            TempAttachment1 = kav1.Attachment4__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment4__c;
            
        }
        
        if(startPoint == 5) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title5__c,BodyRich5__c,Body5__c,Image5__c,Alt_Tag_Image5__c,Video5__c,Attachment5__c,Alt_Tag_Attachment5__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempBodydepricated1 = kav1.Body5__c;
            TempTitle1 = kav1.Title5__c; 
            TempBody1 = kav1.BodyRich5__c; 
            TempImage1 = kav1.Image5__c;
            TempAltImage1 = kav1.Alt_Tag_Image5__c;
            TempVideo1 = kav1.Video5__c;
            TempAttachment1 = kav1.Attachment5__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment5__c;
            
        }
        if(startPoint == 6) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title6__c,BodyRich6__c,Body6__c,Image6__c,Alt_Tag_Image6__c,Video6__c,Attachment6__c,Alt_Tag_Attachment6__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempBodydepricated1 = kav1.Body6__c;
            TempTitle1 = kav1.Title6__c; 
            TempBody1 = kav1.BodyRich6__c; 
            TempImage1 = kav1.Image6__c;
            TempAltImage1 = kav1.Alt_Tag_Image6__c;
            TempVideo1 = kav1.Video6__c;
            TempAttachment1 = kav1.Attachment6__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment6__c;
            
        }  
        if(startPoint == 7) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title7__c,BodyRich7__c,Body7__c,Image7__c,Alt_Tag_Image7__c,Video7__c,Attachment7__c,Alt_Tag_Attachment7__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempBodydepricated1 = kav1.Body7__c;
            TempTitle1 = kav1.Title7__c; 
            TempBody1 = kav1.BodyRich7__c; 
            TempImage1 = kav1.Image7__c;
            TempAltImage1 = kav1.Alt_Tag_Image7__c;
            TempVideo1 = kav1.Video7__c;
            TempAttachment1 = kav1.Attachment7__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment7__c;
            
        }
        
        if(startPoint == 8) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title8__c,BodyRich8__c,Body8__c,Image8__c,Alt_Tag_Image8__c,Video8__c,Attachment8__c,Alt_Tag_Attachment8__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempBodydepricated1 = kav1.Body8__c;
            TempTitle1 = kav1.Title8__c; 
            TempBody1 = kav1.BodyRich8__c; 
            TempImage1 = kav1.Image8__c;
            TempAltImage1 = kav1.Alt_Tag_Image8__c;
            TempVideo1 = kav1.Video8__c;
            TempAttachment1 = kav1.Attachment8__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment8__c;
            
        } 
        
        if(startPoint == 9) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title9__c,BodyRich9__c,Body9__c,Image9__c,Alt_Tag_Image9__c,Video9__c,Attachment9__c,Alt_Tag_Attachment9__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempBodydepricated1 = kav1.Body9__c;
            TempTitle1 = kav1.Title9__c; 
            TempBody1 = kav1.BodyRich9__c; 
            TempImage1 = kav1.Image9__c;
            TempAltImage1 = kav1.Alt_Tag_Image9__c;
            TempVideo1 = kav1.Video9__c;
            TempAttachment1 = kav1.Attachment9__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment9__c;
            
        }
        if(startPoint == 10) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title10__c,BodyRich10__c,Body10__c,Image10__c,Alt_Tag_Image10__c,Video10__c,Attachment10__c,Alt_Tag_Attachment10__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempBodydepricated1 = kav1.Body10__c;
            TempTitle1 = kav1.Title10__c; 
            TempBody1 = kav1.BodyRich10__c; 
            TempImage1 = kav1.Image10__c;
            TempAltImage1 = kav1.Alt_Tag_Image10__c;
            TempVideo1 = kav1.Video10__c;
            TempAttachment1 = kav1.Attachment10__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment10__c;
            
        }
        if(startPoint == 11) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title11__c,Body11__c,Image11__c,Alt_Tag_Image11__c,Video11__c,Attachment11__c,Alt_Tag_Attachment11__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempTitle1 = kav1.Title11__c; 
            TempBody1 = kav1.Body11__c; 
            TempImage1 = kav1.Image11__c;
            TempAltImage1 = kav1.Alt_Tag_Image11__c;
            TempVideo1 = kav1.Video11__c;
            TempAttachment1 = kav1.Attachment11__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment11__c;
            
        }
        if(startPoint == 12) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title12__c,Body12__c,Image12__c,Alt_Tag_Image12__c,Video12__c,Attachment12__c,Alt_Tag_Attachment12__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempTitle1 = kav1.Title12__c; 
            TempBody1 = kav1.Body12__c; 
            TempImage1 = kav1.Image12__c;
            TempAltImage1 = kav1.Alt_Tag_Image12__c;
            TempVideo1 = kav1.Video12__c;
            TempAttachment1 = kav1.Attachment12__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment12__c;
            
        }
        if(startPoint == 13) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title13__c,Body13__c,Image13__c,Alt_Tag_Image13__c,Video13__c,Attachment13__c,Alt_Tag_Attachment13__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempTitle1 = kav1.Title13__c; 
            TempBody1 = kav1.Body13__c; 
            TempImage1 = kav1.Image13__c;
            TempAltImage1 = kav1.Alt_Tag_Image13__c;
            TempVideo1 = kav1.Video13__c;
            TempAttachment1 = kav1.Attachment13__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment13__c;
            
        }
        if(startPoint == 14) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title14__c,Body14__c,Image14__c,Alt_Tag_Image14__c,Video14__c,Attachment14__c,Alt_Tag_Attachment14__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempTitle1 = kav1.Title14__c; 
            TempBody1 = kav1.Body14__c; 
            TempImage1 = kav1.Image14__c;
            TempAltImage1 = kav1.Alt_Tag_Image14__c;
            TempVideo1 = kav1.Video14__c;
            TempAttachment1 = kav1.Attachment14__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment14__c;
            
        }
        if(startPoint == 15) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title15__c,Body15__c,Image15__c,Alt_Tag_Image15__c,Video15__c,Attachment15__c,Alt_Tag_Attachment15__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempTitle1 = kav1.Title15__c; 
            TempBody1 = kav1.Body15__c; 
            TempImage1 = kav1.Image15__c;
            TempAltImage1 = kav1.Alt_Tag_Image15__c;
            TempVideo1 = kav1.Video15__c;
            TempAttachment1 = kav1.Attachment15__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment15__c;
            
        }
        if(startPoint == 16) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title16__c,Body16__c,Image16__c,Alt_Tag_Image16__c,Video16__c,Attachment16__c,Alt_Tag_Attachment16__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempTitle1 = kav1.Title16__c; 
            TempBody1 = kav1.Body16__c; 
            TempImage1 = kav1.Image16__c;
            TempAltImage1 = kav1.Alt_Tag_Image16__c;
            TempVideo1 = kav1.Video16__c;
            TempAttachment1 = kav1.Attachment16__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment16__c;
            
        }
        if(startPoint == 17) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title17__c,Body17__c,Image17__c,Alt_Tag_Image17__c,Video17__c,Attachment17__c,Alt_Tag_Attachment17__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempTitle1 = kav1.Title17__c; 
            TempBody1 = kav1.Body17__c; 
            TempImage1 = kav1.Image17__c;
            TempAltImage1 = kav1.Alt_Tag_Image17__c;
            TempVideo1 = kav1.Video17__c;
            TempAttachment1 = kav1.Attachment17__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment17__c;
            
        }
        if(startPoint == 18) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title18__c,Body18__c,Image18__c,Alt_Tag_Image18__c,Video18__c,Attachment18__c,Alt_Tag_Attachment18__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempTitle1 = kav1.Title18__c; 
            TempBody1 = kav1.Body18__c; 
            TempImage1 = kav1.Image18__c;
            TempAltImage1 = kav1.Alt_Tag_Image18__c;
            TempVideo1 = kav1.Video18__c;
            TempAttachment1 = kav1.Attachment18__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment18__c;
            
        }
        if(startPoint == 19) {
            System.debug('enter in startPoint '+startPoint);
            kav1 = [Select Title19__c,Body19__c,Image19__c,Alt_Tag_Image19__c,Video19__c,Attachment19__c,Alt_Tag_Attachment19__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav1 '+kav1);
            TempTitle1 = kav1.Title19__c; 
            TempBody1 = kav1.Body19__c; 
            TempImage1 = kav1.Image19__c;
            TempAltImage1 = kav1.Alt_Tag_Image19__c;
            TempVideo1 = kav1.Video19__c;
            TempAttachment1 = kav1.Attachment19__c;
            TempAltAttachment1= kav1.Alt_Tag_Attachment19__c;
            
        }
           
        if(endPoint == 2) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title2__c,Body2__c,BodyRich2__c,Image2__c,Alt_Tag_Image2__c,Video2__c,Attachment2__c,Alt_Tag_Attachment2__c,YouTube_Video2__c,Image2_1__c,Alt_Tag_Image2_1__c,Image2_2__c,Alt_Tag_Image2_2__c,Image2_3__c,Alt_Tag_Image2_3__c,Image2_4__c,Alt_Tag_Image2_4__c,Image2_5__c,Alt_Tag_Image2_5__c FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title2__c;
            TempBodydepricated2 = kav2.Body2__c;
            TempBody2 = kav2.BodyRich2__c; 
            TempImage2 = kav2.Image2__c;
            TempAltImage2 = kav2.Alt_Tag_Image2__c;
            TempVideo2 = kav2.Video2__c;
            TempYouVideo2 = kav2.YouTube_Video2__c;
            TempAttachment2 = kav2.Attachment2__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment2__c;
            TempMain2Image2 = kav2.Image2_1__c;
            TempMain2AltTagImage2 =kav2.Alt_Tag_Image2_1__c;
            TempMain2Image3 = kav2.Image2_2__c;
            TempMain2AltTagImage3 =kav2.Alt_Tag_Image2_2__c;
            TempMain2Image4 = kav2.Image2_3__c;
            TempMain2AltTagImage4 =kav2.Alt_Tag_Image2_3__c;
            TempMain2Image5 = kav2.Image2_4__c;
            TempMain2AltTagImage5 =kav2.Alt_Tag_Image2_4__c;
            TempMain2Image6 = kav2.Image2_5__c;
            TempMain2AltTagImage6 =kav2.Alt_Tag_Image2_5__c;
            
        }
        
        if(endPoint == 3) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title3__c,Body3__c,BodyRich3__c,Image3__c,Alt_Tag_Image3__c,Video3__c,Attachment3__c,Alt_Tag_Attachment3__c,YouTube_Video3__c,Image3_1__c,Alt_Tag_Image3_1__c,Image3_2__c,Alt_Tag_Image3_2__c,Image3_3__c,Alt_Tag_Image3_3__c,Image3_4__c,Alt_Tag_Image3_4__c,Image3_5__c,Alt_Tag_Image3_5__c FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title3__c;
            TempBodydepricated2 = kav2.Body3__c;
            TempBody2 = kav2.BodyRich3__c; 
            TempImage2 = kav2.Image3__c;
            TempAltImage2 = kav2.Alt_Tag_Image3__c;
            TempVideo2 = kav2.Video3__c;
            TempYouVideo2 = kav2.YouTube_Video3__c;
            TempAttachment2 = kav2.Attachment3__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment3__c;
            TempMain2Image2 = kav2.Image3_1__c;
            TempMain2AltTagImage2 =kav2.Alt_Tag_Image3_1__c;
            TempMain2Image3 = kav2.Image3_2__c;
            TempMain2AltTagImage3 =kav2.Alt_Tag_Image3_2__c;
            TempMain2Image4 = kav2.Image3_3__c;
            TempMain2AltTagImage4 =kav2.Alt_Tag_Image3_3__c;
            TempMain2Image5 = kav2.Image3_4__c;
            TempMain2AltTagImage5 =kav2.Alt_Tag_Image3_4__c;
            TempMain2Image6 = kav2.Image3_5__c;
            TempMain2AltTagImage6 =kav2.Alt_Tag_Image3_5__c;
            
        }
        
        if(endPoint == 5) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title5__c,Body5__c,BodyRich5__c,Image5__c,Alt_Tag_Image5__c,Video5__c,Attachment5__c,Alt_Tag_Attachment5__c FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title5__c;
            TempBodydepricated2 = kav2.Body5__c;
            TempBody2 = kav2.BodyRich5__c; 
            TempImage2 = kav2.Image5__c;
            TempAltImage2 = kav2.Alt_Tag_Image5__c;
            TempVideo2 = kav2.Video5__c;
            TempAttachment2 = kav2.Attachment5__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment5__c;
            
        }
        
        if(endPoint == 6) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title6__c,Body6__c,BodyRich6__c,Image6__c,Alt_Tag_Image6__c,Video6__c,Attachment6__c,Alt_Tag_Attachment6__c FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title6__c;
            TempBodydepricated2 = kav2.Body6__c;
            TempBody2 = kav2.BodyRich6__c; 
            TempImage2 = kav2.Image6__c;
            TempAltImage2 = kav2.Alt_Tag_Image6__c;
            TempVideo2 = kav2.Video6__c;
            TempAttachment2 = kav2.Attachment6__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment6__c;
            
        }
        
        if(endPoint == 7) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title7__c,Body7__c,BodyRich7__c,Image7__c,Alt_Tag_Image7__c,Video7__c,Attachment7__c,Alt_Tag_Attachment7__c FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title7__c;
            TempBodydepricated2 = kav2.Body7__c;
            TempBody2 = kav2.BodyRich7__c; 
            TempImage2 = kav2.Image7__c;
            TempAltImage2 = kav2.Alt_Tag_Image7__c;
            TempVideo2 = kav2.Video7__c;
            TempAttachment2 = kav2.Attachment7__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment7__c;
            
        }
        
        if(endPoint == 8) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title8__c,Body8__c,BodyRich8__c,Image8__c,Alt_Tag_Image8__c,Video8__c,Attachment8__c,Alt_Tag_Attachment8__c FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title8__c;
            TempBodydepricated2 = kav2.Body8__c;
            TempBody2 = kav2.BodyRich8__c; 
            TempImage2 = kav2.Image8__c;
            TempAltImage2 = kav2.Alt_Tag_Image8__c;
            TempVideo2 = kav2.Video8__c;
            TempAttachment2 = kav2.Attachment8__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment8__c;
            
        }
        
        if(endPoint == 9) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title9__c,Body9__c,BodyRich9__c,Image9__c,Alt_Tag_Image9__c,Video9__c,Attachment9__c,Alt_Tag_Attachment9__c FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title9__c;
            TempBodydepricated2 = kav2.Body9__c;
            TempBody2 = kav2.BodyRich9__c; 
            TempImage2 = kav2.Image9__c;
            TempAltImage2 = kav2.Alt_Tag_Image9__c;
            TempVideo2 = kav2.Video9__c;
            TempAttachment2 = kav2.Attachment9__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment9__c;
            
        }  
        
        if(endPoint == 10) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title10__c,Body10__c,BodyRich10__c,Image10__c,Alt_Tag_Image10__c,Video10__c,Attachment10__c,Alt_Tag_Attachment10__c FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title10__c;
            TempBodydepricated2 = kav2.Body10__c;
            TempBody2 = kav2.BodyRich10__c; 
            TempImage2 = kav2.Image10__c;
            TempAltImage2 = kav2.Alt_Tag_Image10__c;
            TempVideo2 = kav2.Video10__c;
            TempAttachment2 = kav2.Attachment10__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment10__c;
            
        }
        if(endPoint == 11) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title11__c,Body11__c,Image11__c,Alt_Tag_Image11__c,Video11__c,Attachment11__c,Alt_Tag_Attachment11__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title11__c; 
            TempBody2 = kav2.Body11__c; 
            TempImage2 = kav2.Image11__c;
            TempAltImage2 = kav2.Alt_Tag_Image11__c;
            TempVideo2 = kav2.Video11__c;
            TempAttachment2 = kav2.Attachment11__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment11__c;
            
        }
        if(endPoint == 12) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title12__c,Body12__c,Image12__c,Alt_Tag_Image12__c,Video12__c,Attachment12__c,Alt_Tag_Attachment12__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title12__c; 
            TempBody2 = kav2.Body12__c; 
            TempImage2 = kav2.Image12__c;
            TempAltImage2 = kav2.Alt_Tag_Image12__c;
            TempVideo2 = kav2.Video12__c;
            TempAttachment2 = kav2.Attachment12__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment12__c;
            
        }
        if(endPoint == 13) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title13__c,Body13__c,Image13__c,Alt_Tag_Image13__c,Video13__c,Attachment13__c,Alt_Tag_Attachment13__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title13__c; 
            TempBody2 = kav2.Body13__c; 
            TempImage2 = kav2.Image13__c;
            TempAltImage2 = kav2.Alt_Tag_Image13__c;
            TempVideo2 = kav2.Video13__c;
            TempAttachment2 = kav2.Attachment13__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment13__c;
            
        }
        if(endPoint == 14) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title14__c,Body14__c,Image14__c,Alt_Tag_Image14__c,Video14__c,Attachment14__c,Alt_Tag_Attachment14__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title14__c; 
            TempBody2 = kav2.Body14__c; 
            TempImage2 = kav2.Image14__c;
            TempAltImage2 = kav2.Alt_Tag_Image14__c;
            TempVideo2 = kav2.Video14__c;
            TempAttachment2 = kav2.Attachment14__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment14__c;
            
        }
        if(endPoint == 15) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title15__c,Body15__c,Image15__c,Alt_Tag_Image15__c,Video15__c,Attachment15__c,Alt_Tag_Attachment15__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title15__c; 
            TempBody2 = kav2.Body15__c; 
            TempImage2 = kav2.Image15__c;
            TempAltImage2 = kav2.Alt_Tag_Image15__c;
            TempVideo2 = kav2.Video15__c;
            TempAttachment2 = kav2.Attachment15__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment15__c;
            
        }
        if(endPoint == 16) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title16__c,Body16__c,Image16__c,Alt_Tag_Image16__c,Video16__c,Attachment16__c,Alt_Tag_Attachment16__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title16__c; 
            TempBody2 = kav2.Body16__c; 
            TempImage2 = kav2.Image16__c;
            TempAltImage2 = kav2.Alt_Tag_Image16__c;
            TempVideo2 = kav2.Video16__c;
            TempAttachment2 = kav2.Attachment16__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment16__c;
            
        }
        if(endPoint == 17) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title17__c,Body17__c,Image17__c,Alt_Tag_Image17__c,Video17__c,Attachment17__c,Alt_Tag_Attachment17__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title17__c; 
            TempBody2 = kav2.Body17__c; 
            TempImage2 = kav2.Image17__c;
            TempAltImage2 = kav2.Alt_Tag_Image17__c;
            TempVideo2 = kav2.Video17__c;
            TempAttachment2 = kav2.Attachment17__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment17__c;
            
        }
        if(endPoint == 18) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title18__c,Body18__c,Image18__c,Alt_Tag_Image18__c,Video18__c,Attachment18__c,Alt_Tag_Attachment18__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title18__c; 
            TempBody2 = kav2.Body18__c; 
            TempImage2 = kav2.Image18__c;
            TempAltImage2 = kav2.Alt_Tag_Image18__c;
            TempVideo2 = kav2.Video18__c;
            TempAttachment2 = kav2.Attachment18__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment18__c;
            
        }
        if(endPoint == 19) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title19__c,Body19__c,Image19__c,Alt_Tag_Image19__c,Video19__c,Attachment19__c,Alt_Tag_Attachment19__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title19__c; 
            TempBody2 = kav2.Body19__c; 
            TempImage2 = kav2.Image19__c;
            TempAltImage2 = kav2.Alt_Tag_Image19__c;
            TempVideo2 = kav2.Video19__c;
            TempAttachment2 = kav2.Attachment19__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment19__c;
            
        }
        if(endPoint == 20) {
            System.debug('enter in endPoint '+endPoint);
            kav2 = [Select Title20__c,Body20__c,Image20__c,Alt_Tag_Image20__c,Video20__c,Attachment20__c,Alt_Tag_Attachment20__c  FROM Knowledge_Article__kav where Id =: recordId];
            System.debug('kav2 '+kav2);
            TempTitle2 = kav2.Title20__c; 
            TempBody2 = kav2.Body20__c; 
            TempImage2 = kav2.Image20__c;
            TempAltImage2 = kav2.Alt_Tag_Image20__c;
            TempVideo2 = kav2.Video20__c;
            TempAttachment2 = kav2.Attachment20__c;
            TempAltAttachment2= kav2.Alt_Tag_Attachment20__c;
            
        }
        
        
        if(startPoint == 1){
            kav1.Title1__c = TempTitle2; 
            kav1.Body1__c = TempBodydepricated2;
            kav1.BodyRich1__c = TempBody2; 
            kav1.Image1__c = TempImage2;
            kav1.Alt_Tag_Image1__c = TempAltImage2;
            kav1.Video1__c = TempVideo2;
            kav1.YouTube_Video1__c = TempYouVideo2;
            kav1.Attachment1__c = TempAttachment2;
            kav1.Alt_Tag_Attachment1__c = TempAltAttachment2;
            kav1.Image1_1__c = TempMain2Image2;
            kav1.Alt_Tag_Image1_1__c = TempMain2AltTagImage2;
            kav1.Image1_2__c = TempMain2Image3;
            kav1.Alt_Tag_Image1_2__c = TempMain2AltTagImage3;
            kav1.Image1_3__c = TempMain2Image4;
            kav1.Alt_Tag_Image1_3__c = TempMain2AltTagImage4;
            kav1.Image1_4__c = TempMain2Image5;
            kav1.Alt_Tag_Image1_4__c = TempMain2AltTagImage5;
            kav1.Image1_5__c = TempMain2Image6;
            kav1.Alt_Tag_Image1_5__c = TempMain2AltTagImage6;
            
            
        }
        
        if(startPoint == 2){
            kav1.Title2__c = TempTitle2; 
            kav1.Body2__c = TempBodydepricated2;
            kav1.BodyRich2__c = TempBody2; 
            kav1.Image2__c = TempImage2;
            kav1.Alt_Tag_Image2__c = TempAltImage2;
            kav1.Video2__c = TempVideo2;
            kav1.YouTube_Video2__c = TempYouVideo2;
            kav1.Attachment2__c = TempAttachment2;
            kav1.Alt_Tag_Attachment2__c = TempAltAttachment2;
            kav1.Image2_1__c = TempMain2Image2;
            kav1.Alt_Tag_Image2_1__c = TempMain2AltTagImage2;
            kav1.Image2_2__c = TempMain2Image3;
            kav1.Alt_Tag_Image2_2__c = TempMain2AltTagImage3;
            kav1.Image2_3__c = TempMain2Image4;
            kav1.Alt_Tag_Image2_3__c = TempMain2AltTagImage4;
            kav1.Image2_4__c = TempMain2Image5;
            kav1.Alt_Tag_Image2_4__c = TempMain2AltTagImage5;
            kav1.Image2_5__c = TempMain2Image6;
            kav1.Alt_Tag_Image2_5__c = TempMain2AltTagImage6;
            
            
        }
        
        if(startPoint == 4){
            kav1.Title4__c = TempTitle2; 
            kav1.Body4__c = TempBodydepricated2;
            kav1.BodyRich4__c = TempBody2; 
            kav1.Image4__c = TempImage2;
            kav1.Alt_Tag_Image4__c = TempAltImage2;
            kav1.Video4__c = TempVideo2;
            kav1.Attachment4__c = TempAttachment2;
            kav1.Alt_Tag_Attachment4__c = TempAltAttachment2;
        }
        
        if(startPoint == 5){
            kav1.Title5__c = TempTitle2; 
            kav1.Body5__c = TempBodydepricated2;
            kav1.BodyRich5__c = TempBody2; 
            kav1.Image5__c = TempImage2;
            kav1.Alt_Tag_Image5__c = TempAltImage2;
            kav1.Video5__c = TempVideo2;
            kav1.Attachment5__c = TempAttachment2;
            kav1.Alt_Tag_Attachment5__c = TempAltAttachment2;
        }
        if(startPoint == 6){
            kav1.Title6__c = TempTitle2; 
            kav1.Body6__c = TempBodydepricated2;
            kav1.BodyRich6__c = TempBody2; 
            kav1.Image6__c = TempImage2;
            kav1.Alt_Tag_Image6__c = TempAltImage2;
            kav1.Video6__c = TempVideo2;
            kav1.Attachment6__c = TempAttachment2;
            kav1.Alt_Tag_Attachment6__c = TempAltAttachment2;
        }
        if(startPoint == 7){
            kav1.Title7__c = TempTitle2; 
            kav1.Body7__c = TempBodydepricated2;
            kav1.BodyRich7__c = TempBody2; 
            kav1.Image7__c = TempImage2;
            kav1.Alt_Tag_Image7__c = TempAltImage2;
            kav1.Video7__c = TempVideo2;
            kav1.Attachment7__c = TempAttachment2;
            kav1.Alt_Tag_Attachment7__c = TempAltAttachment2;
        }
        if(startPoint == 8){
            kav1.Title8__c = TempTitle2; 
            kav1.Body8__c = TempBodydepricated2;
            kav1.BodyRich8__c = TempBody2; 
            kav1.Image8__c = TempImage2;
            kav1.Alt_Tag_Image8__c = TempAltImage2;
            kav1.Video8__c = TempVideo2;
            kav1.Attachment8__c = TempAttachment2;
            kav1.Alt_Tag_Attachment8__c = TempAltAttachment2;
        }
        if(startPoint == 9){
            kav1.Title9__c = TempTitle2; 
            kav1.Body9__c = TempBodydepricated2;
            kav1.BodyRich9__c = TempBody2; 
            kav1.Image9__c = TempImage2;
            kav1.Alt_Tag_Image9__c = TempAltImage2;
            kav1.Video9__c = TempVideo2;
            kav1.Attachment9__c = TempAttachment2;
            kav1.Alt_Tag_Attachment9__c = TempAltAttachment2;
        }
        if(startPoint == 10){
            kav1.Title10__c = TempTitle2; 
            kav1.Body10__c = TempBodydepricated2;
            kav1.BodyRich10__c = TempBody2; 
            kav1.Image10__c = TempImage2;
            kav1.Alt_Tag_Image10__c = TempAltImage2;
            kav1.Video10__c = TempVideo2;
            kav1.Attachment10__c = TempAttachment2;
            kav1.Alt_Tag_Attachment10__c = TempAltAttachment2;
        }
        if(startPoint == 11){
            kav1.Title11__c = TempTitle2; 
            kav1.Body11__c = TempBody2; 
            kav1.Image11__c = TempImage2;
            kav1.Alt_Tag_Image11__c = TempAltImage2;
            kav1.Video11__c = TempVideo2;
            kav1.Attachment11__c = TempAttachment2;
            kav1.Alt_Tag_Attachment11__c = TempAltAttachment2;
        }
        if(startPoint == 12){
            kav1.Title12__c = TempTitle2; 
            kav1.Body12__c = TempBody2; 
            kav1.Image12__c = TempImage2;
            kav1.Alt_Tag_Image12__c = TempAltImage2;
            kav1.Video12__c = TempVideo2;
            kav1.Attachment12__c = TempAttachment2;
            kav1.Alt_Tag_Attachment12__c = TempAltAttachment2;
        }
        if(startPoint == 13){
            kav1.Title13__c = TempTitle2; 
            kav1.Body13__c = TempBody2; 
            kav1.Image13__c = TempImage2;
            kav1.Alt_Tag_Image13__c = TempAltImage2;
            kav1.Video13__c = TempVideo2;
            kav1.Attachment13__c = TempAttachment2;
            kav1.Alt_Tag_Attachment13__c = TempAltAttachment2;
        }
        if(startPoint == 14){
            kav1.Title14__c = TempTitle2; 
            kav1.Body14__c = TempBody2; 
            kav1.Image14__c = TempImage2;
            kav1.Alt_Tag_Image14__c = TempAltImage2;
            kav1.Video14__c = TempVideo2;
            kav1.Attachment14__c = TempAttachment2;
            kav1.Alt_Tag_Attachment14__c = TempAltAttachment2;
        }
        if(startPoint == 15){
            kav1.Title15__c = TempTitle2; 
            kav1.Body15__c = TempBody2; 
            kav1.Image15__c = TempImage2;
            kav1.Alt_Tag_Image15__c = TempAltImage2;
            kav1.Video15__c = TempVideo2;
            kav1.Attachment15__c = TempAttachment2;
            kav1.Alt_Tag_Attachment15__c = TempAltAttachment2;
        }
        if(startPoint == 16){
            kav1.Title16__c = TempTitle2; 
            kav1.Body16__c = TempBody2; 
            kav1.Image16__c = TempImage2;
            kav1.Alt_Tag_Image16__c = TempAltImage2;
            kav1.Video16__c = TempVideo2;
            kav1.Attachment16__c = TempAttachment2;
            kav1.Alt_Tag_Attachment16__c = TempAltAttachment2;
        }
        if(startPoint == 17){
            kav1.Title17__c = TempTitle2; 
            kav1.Body17__c = TempBody2; 
            kav1.Image17__c = TempImage2;
            kav1.Alt_Tag_Image17__c = TempAltImage2;
            kav1.Video17__c = TempVideo2;
            kav1.Attachment17__c = TempAttachment2;
            kav1.Alt_Tag_Attachment17__c = TempAltAttachment2;
        }
        if(startPoint == 18){
            kav1.Title18__c = TempTitle2; 
            kav1.Body18__c = TempBody2; 
            kav1.Image18__c = TempImage2;
            kav1.Alt_Tag_Image18__c = TempAltImage2;
            kav1.Video18__c = TempVideo2;
            kav1.Attachment18__c = TempAttachment2;
            kav1.Alt_Tag_Attachment18__c = TempAltAttachment2;
        }
        if(startPoint == 19){
            kav1.Title19__c = TempTitle2; 
            kav1.Body19__c = TempBody2; 
            kav1.Image19__c = TempImage2;
            kav1.Alt_Tag_Image19__c = TempAltImage2;
            kav1.Video19__c = TempVideo2;
            kav1.Attachment19__c = TempAttachment2;
            kav1.Alt_Tag_Attachment19__c = TempAltAttachment2;
        }
        
        if(endPoint == 2){
            kav2.Title2__c = TempTitle1; 
            kav2.Body2__c = TempBodydepricated1;
            kav2.BodyRich2__c = TempBody1; 
            kav2.Image2__c = TempImage1;
            kav2.Alt_Tag_Image2__c = TempAltImage1;
            kav2.Video2__c = TempVideo1;
            kav2.YouTube_Video2__c = TempYouVideo1;
            kav2.Attachment2__c = TempAttachment1;
            kav2.Alt_Tag_Attachment2__c = TempAltAttachment1;
            kav2.Image2_1__c = TempMain1Image2;
            kav2.Alt_Tag_Image2_1__c = TempMain1AltTagImage2;
            kav2.Image2_2__c = TempMain1Image3;
            kav2.Alt_Tag_Image2_2__c = TempMain1AltTagImage3;
            kav2.Image2_3__c = TempMain1Image4;
            kav2.Alt_Tag_Image2_3__c = TempMain1AltTagImage4;
            kav2.Image2_4__c = TempMain1Image5;
            kav2.Alt_Tag_Image2_4__c = TempMain1AltTagImage5;
            kav2.Image2_5__c = TempMain1Image6;
            kav2.Alt_Tag_Image2_5__c = TempMain1AltTagImage6;
        }
        if(endPoint == 3){
            kav2.Title3__c = TempTitle1; 
            kav2.Body3__c = TempBodydepricated1;
            kav2.BodyRich3__c = TempBody1; 
            kav2.Image3__c = TempImage1;
            kav2.Alt_Tag_Image3__c = TempAltImage1;
            kav2.Video3__c = TempVideo1;
            kav2.YouTube_Video3__c = TempYouVideo1;
            kav2.Attachment3__c = TempAttachment1;
            kav2.Alt_Tag_Attachment3__c = TempAltAttachment1;
            kav2.Image3_1__c = TempMain1Image2;
            kav2.Alt_Tag_Image3_1__c = TempMain1AltTagImage2;
            kav2.Image3_2__c = TempMain1Image3;
            kav2.Alt_Tag_Image3_2__c = TempMain1AltTagImage3;
            kav2.Image3_3__c = TempMain1Image4;
            kav2.Alt_Tag_Image3_3__c = TempMain1AltTagImage4;
            kav2.Image3_4__c = TempMain1Image5;
            kav2.Alt_Tag_Image3_4__c = TempMain1AltTagImage5;
            kav2.Image3_5__c = TempMain1Image6;
            kav2.Alt_Tag_Image3_5__c = TempMain1AltTagImage6;
        }
        
        if(endPoint == 5){
            kav2.Title5__c = TempTitle1; 
            kav2.Body5__c = TempBodydepricated1;
            kav2.BodyRich5__c = TempBody1; 
            kav2.Image5__c = TempImage1;
            kav2.Alt_Tag_Image5__c = TempAltImage1;
            kav2.Video5__c = TempVideo1;
            kav2.Attachment5__c = TempAttachment1;
            kav2.Alt_Tag_Attachment5__c = TempAltAttachment1;
        }
        if(endPoint == 6){
            kav2.Title6__c = TempTitle1; 
            kav2.Body6__c = TempBodydepricated1;
            kav2.BodyRich6__c = TempBody1; 
            kav2.Image6__c = TempImage1;
            kav2.Alt_Tag_Image6__c = TempAltImage1;
            kav2.Video6__c = TempVideo1;
            kav2.Attachment6__c = TempAttachment1;
            kav2.Alt_Tag_Attachment6__c = TempAltAttachment1;
        }
        if(endPoint == 7){
            kav2.Title7__c = TempTitle1; 
            kav2.Body7__c = TempBodydepricated1;
            kav2.BodyRich7__c = TempBody1; 
            kav2.Image7__c = TempImage1;
            kav2.Alt_Tag_Image7__c = TempAltImage1;
            kav2.Video7__c = TempVideo1;
            kav2.Attachment7__c = TempAttachment1;
            kav2.Alt_Tag_Attachment7__c = TempAltAttachment1;
        }
        if(endPoint == 8){
            kav2.Title8__c = TempTitle1; 
            kav2.Body8__c = TempBodydepricated1;
            kav2.BodyRich8__c = TempBody1; 
            kav2.Image8__c = TempImage1;
            kav2.Alt_Tag_Image8__c = TempAltImage1;
            kav2.Video8__c = TempVideo1;
            kav2.Attachment8__c = TempAttachment1;
            kav2.Alt_Tag_Attachment8__c = TempAltAttachment1;
        }
        
        if(endPoint == 9){
            kav2.Title9__c = TempTitle1; 
            kav2.Body9__c = TempBodydepricated1;
            kav2.BodyRich9__c = TempBody1; 
            kav2.Image9__c = TempImage1;
            kav2.Alt_Tag_Image9__c = TempAltImage1;
            kav2.Video9__c = TempVideo1;
            kav2.Attachment9__c = TempAttachment1;
            kav2.Alt_Tag_Attachment9__c = TempAltAttachment1;
        }
        if(endPoint == 10){
            kav2.Title10__c = TempTitle1; 
            kav2.Body10__c = TempBodydepricated1;
            kav2.BodyRich10__c = TempBody1; 
            kav2.Image10__c = TempImage1;
            kav2.Alt_Tag_Image10__c = TempAltImage1;
            kav2.Video10__c = TempVideo1;
            kav2.Attachment10__c = TempAttachment1;
            kav2.Alt_Tag_Attachment10__c = TempAltAttachment1;
        }
        if(endPoint == 11){
            kav2.Title11__c = TempTitle1; 
            kav2.Body11__c = TempBody1; 
            kav2.Image11__c = TempImage1;
            kav2.Alt_Tag_Image11__c = TempAltImage1;
            kav2.Video11__c = TempVideo1;
            kav2.Attachment11__c = TempAttachment1;
            kav2.Alt_Tag_Attachment11__c = TempAltAttachment1;
        }
        if(endPoint == 12){
            kav2.Title12__c = TempTitle1; 
            kav2.Body12__c = TempBody1; 
            kav2.Image12__c = TempImage1;
            kav2.Alt_Tag_Image12__c = TempAltImage1;
            kav2.Video12__c = TempVideo1;
            kav2.Attachment12__c = TempAttachment1;
            kav2.Alt_Tag_Attachment12__c = TempAltAttachment1;
        }
        if(endPoint == 13){
            kav2.Title13__c = TempTitle1; 
            kav2.Body13__c = TempBody1; 
            kav2.Image13__c = TempImage1;
            kav2.Alt_Tag_Image13__c = TempAltImage1;
            kav2.Video13__c = TempVideo1;
            kav2.Attachment13__c = TempAttachment1;
            kav2.Alt_Tag_Attachment13__c = TempAltAttachment1;
        }
        if(endPoint == 14){
            kav2.Title14__c = TempTitle1; 
            kav2.Body14__c = TempBody1; 
            kav2.Image14__c = TempImage1;
            kav2.Alt_Tag_Image14__c = TempAltImage1;
            kav2.Video14__c = TempVideo1;
            kav2.Attachment14__c = TempAttachment1;
            kav2.Alt_Tag_Attachment14__c = TempAltAttachment1;
        }
        if(endPoint == 15){
            kav2.Title15__c = TempTitle1; 
            kav2.Body15__c = TempBody1; 
            kav2.Image15__c = TempImage1;
            kav2.Alt_Tag_Image15__c = TempAltImage1;
            kav2.Video15__c = TempVideo1;
            kav2.Attachment15__c = TempAttachment1;
            kav2.Alt_Tag_Attachment15__c = TempAltAttachment1;
        }
        if(endPoint == 16){
            kav2.Title16__c = TempTitle1; 
            kav2.Body16__c = TempBody1; 
            kav2.Image16__c = TempImage1;
            kav2.Alt_Tag_Image16__c = TempAltImage1;
            kav2.Video16__c = TempVideo1;
            kav2.Attachment16__c = TempAttachment1;
            kav2.Alt_Tag_Attachment16__c = TempAltAttachment1;
        }
        if(endPoint == 17){
            kav2.Title17__c = TempTitle1; 
            kav2.Body17__c = TempBody1; 
            kav2.Image17__c = TempImage1;
            kav2.Alt_Tag_Image17__c = TempAltImage1;
            kav2.Video17__c = TempVideo1;
            kav2.Attachment17__c = TempAttachment1;
            kav2.Alt_Tag_Attachment17__c = TempAltAttachment1;
        }
        if(endPoint == 18){
            kav2.Title18__c = TempTitle1; 
            kav2.Body18__c = TempBody1; 
            kav2.Image18__c = TempImage1;
            kav2.Alt_Tag_Image18__c = TempAltImage1;
            kav2.Video18__c = TempVideo1;
            kav2.Attachment18__c = TempAttachment1;
            kav2.Alt_Tag_Attachment18__c = TempAltAttachment1;
        }
        if(endPoint == 19){
            kav2.Title19__c = TempTitle1; 
            kav2.Body19__c = TempBody1; 
            kav2.Image19__c = TempImage1;
            kav2.Alt_Tag_Image19__c = TempAltImage1;
            kav2.Video19__c = TempVideo1;
            kav2.Attachment19__c = TempAttachment1;
            kav2.Alt_Tag_Attachment19__c = TempAltAttachment1;
        }
        if(endPoint == 20){
            kav2.Title20__c = TempTitle1; 
            kav2.Body20__c = TempBody1; 
            kav2.Image20__c = TempImage1;
            kav2.Alt_Tag_Image20__c = TempAltImage1;
            kav2.Video20__c = TempVideo1;
            kav2.Attachment20__c = TempAttachment1;
            kav2.Alt_Tag_Attachment20__c = TempAltAttachment1;
        }
        
        update kav1;
        update kav2;
        
    }
    
    @AuraEnabled
    public static Boolean GetValidCheck(String recordId){
        List<Knowledge_Article__kav> kn = [Select Id, IsMasterLanguage,PublishStatus FROM Knowledge_Article__kav WHERE Id =:recordId LIMIT 1];
        if(!kn.isEmpty() && kn[0].IsMasterLanguage == TRUE && kn[0].PublishStatus =='Draft') {
            return true;
        }
        return false;
    }
    
    @AuraEnabled
    public static String GetRecordTypeName(String recordId) {
        List<Knowledge_Article__kav> kavs = [SELECT RecordType.DeveloperName FROM Knowledge_Article__kav WHERE Id=:recordId LIMIT 1];
        if(!kavs.isEmpty()) {
            String recordTypeName = kavs[0].RecordType.DeveloperName;
            return recordTypeName;
        }
        return '';
    }
    
}