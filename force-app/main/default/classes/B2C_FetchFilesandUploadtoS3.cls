public class B2C_FetchFilesandUploadtoS3 {
    public static S3_AWS_configuration__c assignAwskeys{get;set;}
    public static String AwsaccessKeyId{get;set;}
    public static String AwssecretAccessKey{get;set;}
    public static String AwsRegion{get;set;}
    public static String AwsBucket{get;set;}    
    public List<String> errorlist { get; set; }
        
    public B2C_FetchFilesandUploadtoS3(){
        assignAwskeys = getAWSkeys();
        AwsaccessKeyId = assignAwskeys.Access_key_ID__c;
        AwssecretAccessKey = assignAwskeys.Secret_access_key__c;
        AwsRegion = assignAwskeys.Region__c;
        AwsBucket = assignAwskeys.Bucket_Name__c;
    }
    
	@ReadOnly
    @RemoteAction
    public static List<ContentDocumentLink> getdocIds(String textValue){
        String Snote='SNOTE';
        List<ContentDocumentLink>  contentDocumentLinks = new List<ContentDocumentLink> ();
        Set<Id> docIds = new Set<Id>();
        String conquery =' SELECT ContentDocumentId, LinkedEntityId,ContentDocument.Title,ContentDocument.ContentSize,ContentDocument.FileType '+
            ' FROM ContentDocumentLink WHERE ContentDocument.FileType !=:Snote  and ' +
            ' ContentDocument.ContentSize > 6291456  AND ContentDocument.ContentSize < 524288000 AND LinkedEntityId in  ' + '(' + textValue + ')';
        contentDocumentLinks=Database.query(conquery);      
        return contentDocumentLinks;
    }
       
    @RemoteAction
    public static S3_AWS_configuration__c getAWSkeys(){ 
        S3_AWS_configuration__c awskeys = S3_AWS_configuration__c.getValues('Data Archival S3 setting');
        return awskeys;
    }
   
}