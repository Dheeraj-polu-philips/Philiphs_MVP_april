/**
@Classname :       B2C_TriggerToStopMaliciousFilesService
@Description :     This class is the service class for the B2C_TriggerToStopMaliciousFiles trigger which stops a file from getting uploaded
if it has malicious extension or file name contains special characters or it has double extension or no extension.
@author:           Jairaj Jadhav
@Last Modified:    20th May 2015
**/
public inherited sharing class B2C_TriggerToStopMaliciousFilesService
{
    /**@Description: This method is used to any malicious attachment to get uploaded
@Param1:      List of Attachments.
@Return:      Void.
**/
    public static void stopMaliciousFileUpload (List<Attachment> attachmentList)
    {
        map<String, boolean> fileExtMap = new map<String, boolean>();
        list<B2C_MalaciousFileExtensionValues__c> extnList = B2C_MalaciousFileExtensionValues__c.getall().values();
        for(B2C_MalaciousFileExtensionValues__c loopVar: extnList)
        {
            fileExtMap.put(loopVar.Name, loopVar.Allowed_for_Integration_Agent__c);
        }
        map<attachment, string> mapOfAttchWdExtn = new map<attachment, string>();
        map<attachment, string> mapOfAttchWdError = new map<attachment, string>();
        map<attachment, integer> mapOfAttchWdCountOfSubStr = new map<attachment, integer>();
        if(attachmentList!= null){
            for(attachment attch: attachmentList)
            {
                List<String> splitByDot = attch.name.split('\\.');
                mapOfAttchWdCountOfSubStr.put(attch, attch.name.split('\\.').size());
                if(!attch.name.containsAny(label.B2C_SpecialChars_for_MaliciousFileUpload))
                {
                    if(mapOfAttchWdCountOfSubStr.get(attch) == 1)
                    {
                        if(attch.ContentType != label.B2C_ContentType_Text_HTML)
                        {
                            mapOfAttchWdError.put(attch, 'File cannot be uploaded because it has no extensions.');
                        }
                    }
                    /*  else if(mapOfAttchWdCountOfSubStr.get(attch) > 2)
{
mapOfAttchWdError.put(attch, 'File cannot be uploaded because it has multiple extensions. Please use another file.');
}*/
                    else if(mapOfAttchWdCountOfSubStr.get(attch) == 2)
                    {
                        User currentuser = B2C_UserDAO.getcurrentuser();
                        mapOfAttchWdExtn.put(attch, splitByDot[1]);
                        if(fileExtMap.containsKey(mapOfAttchWdExtn.get(attch)))
                        {
                            if(fileExtMap.get(mapOfAttchWdExtn.get(attch)) == true)
                            {
                                if(currentuser.profile.name != Label.B2C_Integration_Agent_Profile_Name)
                                {
                                    mapOfAttchWdError.put(attch, 'File Cannot be uploaded. Please try some other type of file or contact your administrator.');
                                }
                            }
                        }
                        else if(!fileExtMap.containsKey(mapOfAttchWdExtn.get(attch)))
                        {
                            mapOfAttchWdError.put(attch, 'File Cannot be uploaded. Please try some other type of file or contact your administrator.');
                        }
                    }
                }
                /* else
{
mapOfAttchWdError.put(attch, 'File cannot be uploaded becuase the filename contains special characters. Please use another file. Special Characters not allowed are : , < , > , ^ , % , $ , # , @ , ! , * , ~');
}*/
            }
        }
        if(mapOfAttchWdError.values() != null && !mapOfAttchWdError.values().isEmpty())
        {
            for(attachment attchError: mapOfAttchWdError.keySet())
            {
                if(!Test.IsRunningTest())
                {
                    attchError.addError(mapOfAttchWdError.get(attchError));
                }
            }
        }
    }
    
    //Method to restrict from Chatter files
    public static void stopMaliciousChatterFileUpload(List<FeedItem> feedItemList){
        map<String, boolean> fileExtMap = new map<String, boolean>();
        list<B2C_MalaciousFileExtensionValues__c> extnList = B2C_MalaciousFileExtensionValues__c.getall().values();
        for(B2C_MalaciousFileExtensionValues__c loopVar: extnList)
        {
            fileExtMap.put(loopVar.Name, loopVar.Allowed_for_Integration_Agent__c);
        }
        Set<String> relatedContentIds = new Set<String>();
        for(FeedItem fi: feedItemList)
        {
            relatedContentIds.add(fi.RelatedRecordId);
        }
        Map<Id,ContentVersion> cvlist = new Map<Id,ContentVersion>([Select id,Title,FileType , FileExtension from ContentVersion where id IN: relatedContentIds]);   
        map<FeedItem, string> mapOfContentWdExtn = new map<FeedItem, string>();
        map<FeedItem, string> mapOfContentWdError = new map<FeedItem, string>();
        map<FeedItem, integer> mapOfContentWdCountOfSubStr = new map<FeedItem, integer>();
        for(FeedItem fi: feedItemList){
            if(cvlist.containsKey(fi.RelatedRecordId))
            {
                ContentVersion c =  cvlist.get(fi.RelatedRecordId); 
                mapOfContentWdCountOfSubStr.put(fi, c.Title.split('\\.').size());
                if(!c.Title.containsAny(label.B2C_SpecialChars_for_MaliciousFileUpload))
                {
                    if((c.FileExtension == null || c.FileExtension == ''))
                    {
                        if(c.FileType != label.B2C_ContentType_Text_HTML)
                        {                           
                            mapOfContentWdError.put(fi, 'File cannot be uploaded because it has no extensions.');
                        }
                    }
                    /* else if(mapOfContentWdCountOfSubStr.get(fi) > 1 && c.FileExtension != null)
{                        
mapOfContentWdError.put(fi, 'File cannot be uploaded because it has multiple extensions. Please use another file.');
}*/
                    else if(c.FileExtension != null && mapOfContentWdCountOfSubStr.get(fi) == 1)
                    {                        
                        User currentuser = B2C_UserDAO.getcurrentuser();
                        if(fileExtMap.containsKey(c.FileExtension))
                        {
                            if(fileExtMap.get(c.FileExtension) == true)
                            {
                                if(currentuser.profile.name != Label.B2C_Integration_Agent_Profile_Name)
                                {
                                    mapOfContentWdError.put(fi, 'File Cannot be uploaded. Please try some other type of file or contact your administrator.');
                                }
                            }
                        }
                        else if(!fileExtMap.containsKey(mapOfContentWdExtn.get(fi)))
                        {
                            mapOfContentWdError.put(fi, 'File Cannot be uploaded. Please try some other type of file or contact your administrator.');
                        }
                    }
                }
                /*   else
{
mapOfContentWdError.put(fi, 'File cannot be uploaded becuase the filename contains special characters. Please use another file. Special Characters not allowed are : , < , > , ^ , % , $ , # , @ , ! , * , ~');
}*/
            }
        }
        if(mapOfContentWdError.values() != null && !mapOfContentWdError.values().isEmpty())
        {
            for(FeedItem c: mapOfContentWdError.keySet())
            {
                if(!Test.IsRunningTest())
                {
                    c.addError(mapOfContentWdError.get(c));
                }
            }
        }
    }
    /*
//Method to restrict from ContentDocument
public static void stopMaliciousContentDocumentUpload(List<ContentDocument> conDocList){
map<String, boolean> fileExtMap = new map<String, boolean>();
list<B2C_MalaciousFileExtensionValues__c> extnList = B2C_MalaciousFileExtensionValues__c.getall().values();
for(B2C_MalaciousFileExtensionValues__c loopVar: extnList)
{
fileExtMap.put(loopVar.Name, loopVar.Allowed_for_Integration_Agent__c);
}
map<ContentDocument, string> mapOfContentWdExtn = new map<ContentDocument, string>();
map<ContentDocument, string> mapOfContentWdError = new map<ContentDocument, string>();
map<ContentDocument, integer> mapOfContentWdCountOfSubStr = new map<ContentDocument, integer>();
for(ContentDocument c: conDocList){
mapOfContentWdCountOfSubStr.put(c, c.Title.split('\\.').size());
if(!c.Title.containsAny(label.B2C_SpecialChars_for_MaliciousFileUpload))
{
if((c.FileExtension == null || c.FileExtension == ''))
{
if(c.FileType != label.B2C_ContentType_Text_HTML)
{
mapOfContentWdError.put(c, 'File cannot be uploaded because it has no extensions.');
}
}
else if(mapOfContentWdCountOfSubStr.get(c) > 1 && c.FileExtension != null)
{
mapOfContentWdError.put(c, 'File cannot be uploaded because it has multiple extensions. Please use another file.');
}
else if(c.FileExtension != null && mapOfContentWdCountOfSubStr.get(c) == 1)
{
User currentuser = B2C_UserDAO.getcurrentuser();
if(fileExtMap.containsKey(c.FileExtension))
{
if(fileExtMap.get(c.FileExtension) == true)
{
if(currentuser.profile.name != Label.B2C_Integration_Agent_Profile_Name)
{
mapOfContentWdError.put(c, 'File Cannot be uploaded. Please try some other type of file or contact your administrator.');
}
}
}
else if(!fileExtMap.containsKey(mapOfContentWdExtn.get(c)))
{
mapOfContentWdError.put(c, 'File Cannot be uploaded. Please try some other type of file or contact your administrator.');
}
}
}
else
{
mapOfContentWdError.put(c, 'File cannot be uploaded becuase the filename contains special characters. Please use another file. Special Characters not allowed are : , < , > , ^ , % , $ , # , @ , ! , * , ~');
}
}

if(mapOfContentWdError.values() != null && !mapOfContentWdError.values().isEmpty())
{
for(ContentDocument c: mapOfContentWdError.keySet())
{
if(!Test.IsRunningTest())
{
c.addError(mapOfContentWdError.get(c));
}
}
}
}*/
    
    
    //Method to restrict from ContentVersion
    public static void stopMaliciousContentVersionUpload(List<Contentversion> conVerList){
        map<String, boolean> fileExtMap = new map<String, boolean>();
        list<B2C_MalaciousFileExtensionValues__c> extnList = B2C_MalaciousFileExtensionValues__c.getall().values();
        for(B2C_MalaciousFileExtensionValues__c loopVar: extnList)
        {
            fileExtMap.put(loopVar.Name, loopVar.Allowed_for_Integration_Agent__c);
        }
        map<ContentVersion, string> mapOfContentWdExtn = new map<ContentVersion, string>();
        map<ContentVersion, string> mapOfContentWdError = new map<ContentVersion, string>();
        map<ContentVersion, integer> mapOfContentWdCountOfSubStr = new map<ContentVersion, integer>();
        for(ContentVersion c: conVerList){
            List<String> splitByDot = c.PathOnClient.split('\\.');
            mapOfContentWdCountOfSubStr.put(c, c.Title.split('\\.').size());   
            if(!c.Title.containsAny(label.B2C_SpecialChars_for_MaliciousFileUpload))
            {
                if(splitByDot.size()<=1)
                {
                    if(c.FileType != label.B2C_ContentType_Text_HTML)
                    {
                        mapOfContentWdError.put(c, 'File cannot be uploaded because it has no extensions.');
                    }
                }
                /* else if(mapOfContentWdCountOfSubStr.get(c) > 1 )
{
mapOfContentWdError.put(c, 'File cannot be uploaded because it has multiple extensions. Please use another file.');
}*/
                else if(splitByDot.size()==2) 
                {   
                    if(mapOfContentWdCountOfSubStr.get(c) == 1)
                    {
                        User currentuser = B2C_UserDAO.getcurrentuser();
                        mapOfContentWdExtn.put(c, splitByDot[1]);

                        if(fileExtMap.containsKey(mapOfContentWdExtn.get(c)))
                        { 

                            if(fileExtMap.get(mapOfContentWdExtn.get(c)) == true)
                            {
                                if(currentuser.profile.name != Label.B2C_Integration_Agent_Profile_Name)
                                {

                                    mapOfContentWdError.put(c, 'File Cannot be uploaded. Please try some other type of file or contact your administrator.');
                                }
                            }
                        }
                        else if(!fileExtMap.containsKey(mapOfContentWdExtn.get(c)))
                        {

                            mapOfContentWdError.put(c, 'File Cannot be uploaded. Please try some other type of file or contact your administrator.');
                        }
                    }
                }
            }
            /* else
{
mapOfContentWdError.put(c, 'File cannot be uploaded becuase the filename contains special characters. Please use another file. Special Characters not allowed are : , < , > , ^ , % , $ , # , @ , ! , * , ~');
}*/
        }
        
        if(mapOfContentWdError.values() != null && !mapOfContentWdError.values().isEmpty())
        {
            for(ContentVersion c: mapOfContentWdError.keySet())
            {
                if(!Test.IsRunningTest())
                {
                    c.addError(mapOfContentWdError.get(c));
                }
            }
        }
    }
}