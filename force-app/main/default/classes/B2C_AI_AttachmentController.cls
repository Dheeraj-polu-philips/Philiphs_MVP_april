/**
@Class Name:       B2C_AI_AttachmentController 
@Description :     This class used for UC1 AI translation.
@Author:           Shrivatsa
@Last Modified:    02/Oct/2025   
**/
public with sharing class B2C_AI_AttachmentController {

    public class ImageDTO {
        @AuraEnabled public String contentVersionId;
        @AuraEnabled public String contentDocumentId;
        @AuraEnabled public String title;
        @AuraEnabled public Datetime createdDate;
        @AuraEnabled public String downloadUrl;
        @AuraEnabled public String thumbUrl;
        @AuraEnabled public String fullUrl;
        @AuraEnabled public String createdById;
        @AuraEnabled public String fileExtension;
        @AuraEnabled public Integer contentSize; // bytes
        @AuraEnabled public String createdByName;
    }

    @AuraEnabled(cacheable=false)
    public static List<ImageDTO> getRecentImages(Id sessionId, Datetime lastFetched) {
        if (sessionId == null) return new List<ImageDTO>();

        // Allowed extensions
        Set<String> allowed = new Set<String>{
            'jpg','jpeg','png','gif','bmp','webp','svg',
            'pdf','txt','doc','docx','ppt','pptx','xls','xlsx','csv'
        };

        // Build SOQL with proper spaces
        String soql =
            'SELECT Id, ContentDocumentId, ' +
            'ContentDocument.FileExtension, ' +
            'ContentDocument.LatestPublishedVersionId, ' +
            'ContentDocument.LatestPublishedVersion.Title, ' +
            'ContentDocument.LatestPublishedVersion.CreatedDate, ' +
            'ContentDocument.LatestPublishedVersion.ContentSize, ' +
            'ContentDocument.CreatedById, ' +
            'ContentDocument.CreatedBy.Name ' +
            'FROM ContentDocumentLink ' +
            'WHERE LinkedEntityId = :sessionId ' +
            'AND ContentDocument.FileExtension IN :allowed';

        if (lastFetched != null) {
            // Include records with the same timestamp and prefer the newest by tie-breaker
            soql += ' AND ContentDocument.LatestPublishedVersion.CreatedDate >= :lastFetched';
            soql += ' ORDER BY ContentDocument.LatestPublishedVersion.CreatedDate DESC, ContentDocument.LatestPublishedVersionId DESC LIMIT 50';
        } else {
            soql += ' ORDER BY ContentDocument.LatestPublishedVersion.CreatedDate DESC LIMIT 25';
        }

        // Execute
        List<ContentDocumentLink> links = Database.query(soql);
 		List<ImageDTO> outList = new List<ImageDTO>();

   if(!links.isEmpty() && links != null){
       
        for (ContentDocumentLink cdl : links) {
            ImageDTO dto = new ImageDTO();
            dto.contentVersionId  = cdl.ContentDocument.LatestPublishedVersionId;
            dto.contentDocumentId = cdl.ContentDocumentId;
            dto.title             = cdl.ContentDocument.LatestPublishedVersion.Title;
            dto.createdDate       = cdl.ContentDocument.LatestPublishedVersion.CreatedDate;
            dto.createdById       = cdl.ContentDocument.CreatedById;
            dto.fileExtension     = cdl.ContentDocument.FileExtension != null
                ? cdl.ContentDocument.FileExtension.toLowerCase() : '';
            dto.contentSize       = (Integer) cdl.ContentDocument.LatestPublishedVersion.ContentSize;
            dto.createdByName     = cdl.ContentDocument.CreatedBy.Name;
            dto.downloadUrl       = '/sfc/servlet.shepherd/version/download/' + dto.contentVersionId;
            dto.thumbUrl          = '/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB120BY90&versionId=' + dto.contentVersionId;
            dto.fullUrl           = dto.downloadUrl;
            outList.add(dto);
        }
   }
        return outList;
    }
}