/**
* Class for interacting with AWS S3 buckets and files. 
* 
* This class provides a method for l
*/
public without sharing class B2C_S3_File_Utility {
    
    private String ACCESS_KEY;
    private String SECRET_KEY;    
    private final String ALGORITHM = 'AWS4-HMAC-SHA256';
    private final String SERVICE = 's3';    
    private final String BASE_URL = 'https://s3.amazonaws.com/';
    private final String EXPIRES = '86400';    
    private final String XML_NAMESPACE = 'http://s3.amazonaws.com/doc/2006-03-01/';
    
    private Map<String, String> parametersMap;
    
    private String region;
    private String bucketName;
    private String fileName;
    private Blob body;
    private String d;
    private String timestamp;
    private String folderName;
    private String resource;
    private String scope;
    private String parameterString;
    private String canonicalRequest;
    private String extension;
    public Set<Id> successDocIds = new Set<Id>();
    
    public void uploadFilesInS3(List<id> recordids) {
        try{
            S3_AWS_configuration__c s3key = S3_AWS_configuration__c.getValues('Data Archival S3 setting');
            
            this.region = s3key.region__c;        
            this.d = this.getDate();
            this.timestamp = this.getTimestamp();        
            this.ACCESS_KEY = s3key.Access_key_ID__c ;
            this.SECRET_KEY = s3key.Secret_access_key__c;
             
            map<Id,Id> mapcontDoc = new map<Id,Id>();
            
            for( ContentDocumentLink conDoc : [select id, LinkedEntityId,ContentDocument.Title,ContentDocumentId from ContentDocumentLink 
                                               where id=:recordids]){
                                                   mapcontDoc.put(conDoc.ContentDocumentId,conDoc.LinkedEntityId);
                                               }
            
            map<Id,case> mapcase = new map<Id,Case>([select id, Archive_Name__c from case where id=: mapcontDoc.values()]);
            
                     
            
            for ( contentversion Cvs: [SELECT VersionData,fileExtension, ContentSize,ContentDocumentId,Title FROM ContentVersion 
                                        WHERE ContentDocumentId = :mapcontDoc.keySet() and islatest=true
                                       ]){            
                body = Cvs.VersionData;            
                folderName =  mapcase.get(mapcontDoc.get(Cvs.ContentDocumentId)).Archive_Name__c;
                filename = cvs.Title; 
                extension = cvs.fileExtension;
                createFilesInS3(folderName, filename, Cvs.ContentDocumentId);
            }
        }
        Catch(Exception e){
           // System.debug('SOQL Query Error:' + e.getMessage()+ ' at '+e.getLineNumber());
            throw new CalloutException('Callout failed with status code: ' + e.getMessage()+ ' at '+e.getLineNumber());
        } 
    }
    
    public void createFilesInS3(String folderName, String fileName, Id docIds) {
        
        S3_AWS_configuration__c s3key=S3_AWS_configuration__c.getValues('Data Archival S3 setting');
        this.bucketName = s3key.Bucket_Name__c;
        this.folderName = folderName;
        this.fileName = fileName;
        this.body = body;
        
        HttpResponse resp = this.putFile();
        
        if(resp.getStatusCode() != 200){            
             throw new CalloutException('Callout failed with status code: ' + resp.getStatusCode() + resp.getbody());           
        }else{  
            successDocIds.add(docIds);
            system.debug('successDocIds'+successDocIds);           
        }
         
    }
    
    private String getDate() {
        return String.valueOf(Datetime.now().yearGmt()) + 
            this.getString(Datetime.now().monthGmt()) + 
            this.getString(Datetime.now().dayGmt());
    }
    
    // Returns the current timestamp in ISO format (YYYYMMDDTHHMMSSZ)
    private String getTimestamp() {
        Datetime dt = Datetime.now();
        return this.getString(dt.year()) + 
            this.getString(dt.monthGmt()) + 
            this.getString(dt.dayGmt()) + 'T' + 
            this.getString(dt.hourGmt()) + 
            this.getString(dt.minuteGmt()) + 
            this.getString(dt.secondGmt()) + 
            'Z';
    }
    
    private HttpResponse putFile() {
        Http http = new Http();
        HttpRequest req = this.getPutRequest();        
        HttpResponse resp = http.send(req);        
        if(resp.getStatusCode() != 200){
            system.debug('resp'+resp.getbody());
            throw new CalloutException('Callout failed with status code: ' + resp.getStatusCode() + resp.getbody());
        }else {
            system.debug('resp'+resp.getbody());
        }
        
        return resp;
    }
    
    private HttpRequest getPutRequest() {
        String url = 'https://' + this.bucketName + '.s3.amazonaws.com/' + this.folderName + '/' + this.fileName.replace(' ','%20')+'.'+extension;
        String contentType = contentType(extension);
        HttpRequest req = new HttpRequest();
        
        req.setEndpoint(url);
        req.setMethod('PUT');
        req.setHeader('X-Amz-Content-SHA256', this.getXAmzContent());
        req.setHeader('X-Amz-Date', this.timestamp);
        req.setHeader('Authorization', this.getPutAuthHeader());
        req.setHeader('Content-Type', contentType);
        req.setHeader('Content-Length', String.valueOf(String.ValueOf(this.body).length()));
        
        system.debug(req.getHeader('X-Amz-Content-SHA256'));
        system.debug(req.getHeader('Authorization'));
        
        req.setBodyAsBlob(body);
        
        return req;
    }
    
    private String getXAmzContent() {
        system.debug('getXAmzContent'+EncodingUtil.convertToHex(Crypto.generateDigest('SHA-256', this.body)));
        return EncodingUtil.convertToHex(Crypto.generateDigest('SHA-256', this.body));
    }
    
    //Generate the authorization header for the list bucket operation.
    
    private String getAuthHeader() {
        String authHeader = this.ALGORITHM + ' ';
        this.scope = this.getScope();
        this.canonicalRequest = this.getFolderCanonicalRequest();
        
        authHeader += 'Credential=' + this.ACCESS_KEY + '/' + this.scope + ', ';
        authHeader += 'SignedHeaders=host;x-amz-content-sha256;x-amz-date, ';
        authHeader += 'Signature=' + this.getSignature();
        
        return authHeader;
    }
    
    
    //Generate the authorization header for the PUT object operation.
    
    private String getPutAuthHeader() {
        String authHeader = this.ALGORITHM + ' ';
        this.scope = this.getScope();
        this.canonicalRequest = this.getPutCanonicalRequest();
        
        authHeader += 'Credential=' + this.ACCESS_KEY + '/' + this.scope + ', ';
        authHeader += 'SignedHeaders=date;host;x-amz-content-sha256;x-amz-date, ';
        authHeader += 'Signature=' + this.getSignature();
        
        system.debug('authHeader ==> ' + '\n' + authHeader);
        return authHeader;
    }
    
    private String getString(Integer comp) {
        String s = String.valueOf(comp);
        if (s.length() == 1) {
            return '0'+s;
        }
        return s;
    }
    
    private String getScope() {
        return this.d + '/' + this.region + '/' + this.SERVICE + '/aws4_request';
    }
    
    private String getSignature() {
        system.debug('getSigningKey'+this.getSigningKey());
        return EncodingUtil.convertToHex(Crypto.generateMac('hmacSHA256', this.getStringToSign(), this.getSigningKey()));
    }
    
    //Generate the string to sign for S3 authorization.
    
    private Blob getStringToSign() {
        String stringToSign = this.ALGORITHM + '\n' + 
            this.timestamp + '\n' + 
            this.scope + '\n' + 
            EncodingUtil.convertToHex(Crypto.generateDigest('SHA-256', Blob.valueOf(this.canonicalRequest)));
        system.debug('string to sign ==> \n' + stringToSign);
        return Blob.valueOf(stringToSign);
    }
    
    private String getFolderCanonicalRequest() {
        String canonicalRequest = 'GET\n' + 
            '//' + this.bucketName + '\n' + 
            this.parameterString + '\n' + 
            'host:s3.amazonaws.com' + '\n' + 
            'x-amz-content-sha256:' + EncodingUtil.convertToHex(Crypto.generateDigest('SHA-256', Blob.valueOf(''))) + '\n' + 
            'x-amz-date:' + this.timestamp + '\n\n' + 
            'host;x-amz-content-sha256;x-amz-date\n' + 
            EncodingUtil.convertToHex(Crypto.generateDigest('SHA-256', Blob.valueOf('')));
        return canonicalRequest;
    }
    
    private String getPutCanonicalRequest() {
        String req = 'PUT\n' + 
            '/' + this.folderName + '/' + this.urlEncode(this.fileName+'.'+extension) + '\n' + 
            '' + '\n' + 
            'date:' + '\n' + 
            'host:' + this.bucketName + '.s3.amazonaws.com' + '\n' + 
            'x-amz-content-sha256:' + this.getXAmzContent() + '\n' + 
            'x-amz-date:' + this.timestamp + '\n\n' + 
            'date;host;x-amz-content-sha256;x-amz-date' + '\n' + 
            this.getXAmzContent();
        system.debug('canonical request ==> \n' + req);
        return req;
    }
    
    private Blob getSigningKey() {
        Blob kDate = Crypto.generateMac('hmacSHA256', Blob.valueOf(this.d), Blob.valueOf('AWS4' +this.SECRET_KEY));
        Blob kRegion = Crypto.generateMac('hmacSHA256', Blob.valueOf(this.region), kDate);
        Blob kService = Crypto.generateMac('hmacSHA256', Blob.valueOf(this.SERVICE), kRegion);
        Blob kSigning = Crypto.generateMac('hmacSHA256', Blob.valueOf('aws4_request'), kService);
        return kSigning;
    }
    
    private String urlEncode(String url) {
        return EncodingUtil.urlEncode(url, 'UTF-8').replace('+', '%20');
    }
    
    public string contentType(string fileType){
        Switch on filetype.tolowercase(){
            when 'csv'{
                return 'text/csv';
            }when 'docx'{
                return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
            }when 'wav'{
                return 'audio/wav';
            }when 'pdf'{
                return 'application/pdf';
            }when else{
                return 'image/jpeg';
            }
        }
    }
}