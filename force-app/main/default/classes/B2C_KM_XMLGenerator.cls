/**
@Classname:        B2C_KM_XMLGenerator
@Description:      This class is written to generate XML for Knowledge Article.
@Author:           Piyush Sharma - March 22, 2021
@Updated:		   Piyush Sharma - July 21, 2021 - US-1466491- Update last modified date and Re-generate XML with new version creation.
@Updated:		   Piyush Sharma - September 09, 2021 - US-1532766 - Added future method due to Salesforce SOQL Limits crossing while calling the Batch. 
**/
public class B2C_KM_XMLGenerator {
	public static boolean isCustomGenerate=false;
    public static String KAId;
    @AuraEnabled
    public static String GenerateXML(String knaid) {
        Id profileId=userinfo.getProfileId();
       
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        if(profileName !='System Administrator'){
            return 'Only System Administrators can use this feature.';
        }
        if(knaid != null && knaid != '' ) {
            Knowledge_Article__kav kaKav = [SELECT KnowledgeArticleId,Id, IsMasterLanguage,PublishStatus,Version_Change__c FROM Knowledge_Article__kav WHERE Id = :knaid LIMIT 1];
            if(kaKav!=null) {
                if(kaKav.IsMasterLanguage == TRUE && kaKav.PublishStatus =='Online') {
                    // Logic to update last modified date for master article and translations.
                    List<Knowledge_Article__kav> kaKavAll = [SELECT KnowledgeArticleId,Id,PublishStatus,IsMasterLanguage,Language,Version_Change__c FROM Knowledge_Article__kav WHERE KnowledgeArticleId = :kaKav.KnowledgeArticleId LIMIT 5000];
                    
                    
                    // US-1466491 - Logic to check either this article have any translation in draft state or not.
                    for(Knowledge_Article__kav kavAll : kaKavAll) {
                        if(kavAll.PublishStatus == 'Draft') {
                            return 'Check with business and publish or delete the draft translations, then try again.'; 
                        }
                    }
                    
                    // US-1466491 - Logic to create a new version of article and generate XML file.
                    String masterNewId; //added for ATHR report
                    for(Knowledge_Article__kav kavAll : kaKavAll) {
                        if(kavAll.PublishStatus == 'Online') {
                            if(kavAll.IsMasterLanguage) {
                                // Logic to update last modified date for master article.
                                masterNewId = KbManagement.PublishingService.editOnlineArticle(kavAll.KnowledgeArticleId, false);
                                
                            } 
                        } 
                    }
                    // added for ATHR report
                    if(masterNewId!=null){
                       Knowledge_Article__kav newTranMaster = [Select Id,KnowledgeArticleId,Version_Change__c From Knowledge_Article__kav WHERE Id =: masterNewId];
                       KbManagement.PublishingService.publishArticle(newTranMaster.KnowledgeArticleId, true); 
                    }
                    KAId = kaKav.knowledgeArticleId;
                    // Call future method to Generate XML Batch
                    ExecuteKMArticleXMLGeneration(KAId);
                    
					return 'XML generated successfully. This article version is archived now, soft refresh your tab and for the latest published version open a new tab.';
                }
                else{
                    return 'XML can only be published from published master articles.';
                }
            }
        } 
        return 'XML generation failed !!';
    }
    
    @future
    public static void ExecuteKMArticleXMLGeneration(ID KAId) {   
        // Get those records based on the IDs
        try {
            isCustomGenerate=true;
            List<KnowledgeArticle> listKM = [Select Id from KnowledgeArticle where MasterLanguage='en_US' and id=:KAId LIMIT 1];
            //Added By Nithin
            if(!listKM.isEmpty()){
                B2C_KM_ArticleXMLGeneration XMLgeneration = new B2C_KM_ArticleXMLGeneration();
            	XMLgeneration.KMArticleXMLGeneration(listKM);
            }
            else{
                Set<Id> kmSet = new Set<Id>();
                kmSet.add(KAId);
                B2C_KM_ArticleImportXMLGeneration gen = new B2C_KM_ArticleImportXMLGeneration();
                gen.kmArticleXMLGeneration(kmSet);
            }
            //End of changes.
        } catch(Exception e) {
            System.debug('Failed - ' + e);
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'SFKM', Message_Body__c = 'Admin attempt, XML Generation failed !!', Error_Status__c = 'New', Error_Description__c = e.getMessage(), Internal_ID__c =KAId , Interface_Field_1__c = '', Interface_Field_2__c = '', Interface_Field_3__c = '', Interface_Field_4__c = '');
        }
    }
}