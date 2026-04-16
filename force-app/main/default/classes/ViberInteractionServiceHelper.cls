/**
 * @description Helper class for managing Interaction Service API authentication using JWT Bearer Flow
 * @created by Naveen Singhal
 * @date 2024
 */
public class ViberInteractionServiceHelper {
    
    private static final String NAMED_CREDENTIAL_API = 'Viber';

    /**
     * @description Create Interaction Event (overload for backward compatibility)
     * @param interactionData The data for the Interaction Event
     * @return String The created Interaction Event ID
     */
    public static String createInteractionEvent(Map<String, Object> interactionData) {
        // Call the main method with default 'Messaggio' for backward compatibility
        return createInteractionEvent(interactionData, 'Messaggio');
    }
    
    /**
     * @description Create Interaction Event using the Interaction Service API with JWT authentication
     * @param interactionData The data for the Interaction Event
     * @param authorizationContext The channel name for AuthorizationContext header (e.g., 'Zalo', 'Viber', 'Messaggio')
     * @return String The created Interaction Event ID
     */
    public static String createInteractionEvent(Map<String, Object> interactionData, String authorizationContext) {
        try {
            // Default to 'Messaggio' if not provided for backward compatibility
            String authContext = String.isNotBlank(authorizationContext) ? authorizationContext : 'Messaggio';
            
            // Make callout to Interaction Service API using Named Credential with JWT authentication
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:' + NAMED_CREDENTIAL_API + '/api/v1/interactions');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'multipart/form-data');
            req.setHeader('Accept', 'application/json');
            
            // Add required headers for Interaction Service API - use 15-char OrgId (Interaction Service expects 15-char)
            String orgId = UserInfo.getOrganizationId();
            String orgId15 = orgId.length() >= 15 ? orgId.substring(0, 15) : orgId;
            req.setHeader('OrgId', orgId15);
            req.setHeader('AuthorizationContext', authContext);
            req.setHeader('RequestId', String.valueOf(System.currentTimeMillis()));
            
            // Create multipart form data
            String boundary = '----WebKitFormBoundary' + String.valueOf(System.currentTimeMillis());
            req.setHeader('Content-Type', 'multipart/form-data; boundary=' + boundary);
            
            String formData = '--' + boundary + '\r\n';
            formData += 'Content-Disposition: form-data; name="json"\r\n';
            formData += 'Content-Type: application/json\r\n\r\n';
            formData += JSON.serialize(interactionData) + '\r\n';
            formData += '--' + boundary + '--\r\n';
            
            req.setBody(formData);
            req.setTimeout(120000);
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            System.debug('Interaction Event creation response status: ' + res.getStatusCode());
            System.debug('Interaction Event creation response body: ' + res.getBody());
            
            if (res.getStatusCode() == 201 || res.getStatusCode() == 202) {
                // Parse response to get the created record ID
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                String interactionEventId = (String) responseData.get('id');
                
                System.debug('Successfully created Interaction Event with ID: ' + interactionEventId);
                return interactionEventId;
                
            } else {
                System.debug('Failed to create Interaction Event. Status: ' + res.getStatusCode() + ', Body: ' + res.getBody());
                throw new ViberIntegrationException('Interaction Service API call failed with status: ' + res.getStatusCode() + ', Body: ' + res.getBody());
            }
            
        } catch (Exception e) {
            System.debug('Error creating Interaction Event: ' + e.getMessage());
            throw e;
        }
    }
    
    /**
     * @description Create Interaction Event with file attachment (overload for backward compatibility)
     * @param interactionData The interaction data
     * @param mediaInfo Media information for file attachment
     * @return String The created Interaction Event ID
     */
    public static String createInteractionEventWithAttachment(Map<String, Object> interactionData, ViberWebhookHandler.MediaInfo mediaInfo) {
        // Call the main method with default 'Messaggio' for backward compatibility
        return createInteractionEventWithAttachment(interactionData, mediaInfo, 'Messaggio');
    }
    
    /**
     * @description Create Interaction Event with file attachment
     * Routes to async Queueable if file size > 3MB to leverage higher governor limits
     * @param interactionData The interaction data
     * @param mediaInfo Media information for file attachment
     * @param authorizationContext The channel name for AuthorizationContext header (e.g., 'Zalo', 'Viber', 'Messaggio')
     * @return String The created Interaction Event ID (null if queued for async processing)
     */
    public static String createInteractionEventWithAttachment(Map<String, Object> interactionData, ViberWebhookHandler.MediaInfo mediaInfo, String authorizationContext) {
        // Check file size - if > 3MB, route to async processing
        Integer fileSizeThreshold = 3145728; // 3MB in bytes
        
        // Check if we have file size info (from mediaInfo.fileSize)
        Integer fileSize = null;
        if (mediaInfo != null && mediaInfo.fileSize != null) {
            fileSize = mediaInfo.fileSize;
        }
        
        // If file size is known from payload and > 3MB, route to async immediately
        if (fileSize != null && fileSize > fileSizeThreshold) {
            System.debug('File size (' + fileSize + ' bytes) exceeds threshold (' + fileSizeThreshold + ' bytes). Routing to async processing.');
            
            // Queue for async processing
            AttachmentInteractionQueueable queueable = new AttachmentInteractionQueueable(interactionData, mediaInfo, authorizationContext);
            System.enqueueJob(queueable);
            
            // Return null since we can't get the ID immediately in async
            return null;
        }
        
        // For files with unknown size, download first to check size
        // If > 3MB after download, route to async
        if (mediaInfo != null && String.isNotBlank(mediaInfo.url) && fileSize == null) {
            try {
                // Download file to check size
                Blob fileData = downloadFileFromUrl(mediaInfo.url);
                if (fileData != null && fileData.size() > fileSizeThreshold) {
                    System.debug('File size (' + fileData.size() + ' bytes) exceeds threshold (' + fileSizeThreshold + ' bytes). Routing to async processing.');
                    
                    // Set fileSize in mediaInfo for async processing
                    mediaInfo.fileSize = fileData.size();
                    
                    // Queue for async processing
                    AttachmentInteractionQueueable queueable = new AttachmentInteractionQueueable(interactionData, mediaInfo, authorizationContext);
                    System.enqueueJob(queueable);
                    
                    // Return null since we can't get the ID immediately in async
                    return null;
                }
            } catch (Exception e) {
                System.debug('Error checking file size, proceeding with sync: ' + e.getMessage());
                // Continue with sync processing if download fails
            }
        }
        
        // For files <= 3MB or if size check failed, process synchronously
        return createInteractionEventWithAttachmentInternal(interactionData, mediaInfo, authorizationContext);
    }
    
    /**
     * @description Internal method that performs the actual API call for attachment processing
     * Made public so it can be called from AttachmentInteractionQueueable
     * @param interactionData The interaction data
     * @param mediaInfo Media information for file attachment
     * @param authorizationContext The channel name for AuthorizationContext header
     * @return String The created Interaction Event ID
     */
    public static String createInteractionEventWithAttachmentInternal(Map<String, Object> interactionData, ViberWebhookHandler.MediaInfo mediaInfo, String authorizationContext) {
        try {
            // Default to 'Messaggio' if not provided for backward compatibility
            String authContext = String.isNotBlank(authorizationContext) ? authorizationContext : 'Messaggio';
            
            // Make callout to Interaction Service API using Named Credential with JWT authentication
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:' + NAMED_CREDENTIAL_API + '/api/v1/interactions');
            req.setMethod('POST');
            req.setHeader('Accept', 'application/json');
            
            // Add required headers for Interaction Service API - use 15-char OrgId (Interaction Service expects 15-char)
            String orgId = UserInfo.getOrganizationId();
            String orgId15 = orgId.length() >= 15 ? orgId.substring(0, 15) : orgId;
            req.setHeader('OrgId', orgId15);
            req.setHeader('AuthorizationContext', authContext);
            req.setHeader('RequestId', String.valueOf(System.currentTimeMillis()));
            
            // Download file and add to multipart if we have file information
            Blob fileData = null;
            Integer contentLength = 10000; // Default content length
            
            if (mediaInfo != null && String.isNotBlank(mediaInfo.url)) {
                try {
                    // Download file from URL
                    fileData = downloadFileFromUrl(mediaInfo.url);
                    
                    if (fileData != null) {
                        contentLength = fileData.size();
                        System.debug('Downloaded file: ' + mediaInfo.filename + ' (' + fileData.size() + ' bytes)');
                    } else {
                        System.debug('Failed to download file: ' + mediaInfo.url);
                        throw new ViberIntegrationException('Unable to download file from URL: ' + mediaInfo.url);
                    }
                } catch (Exception e) {
                    System.debug('Error downloading file: ' + e.getMessage());
                    throw new ViberIntegrationException('Error downloading file from URL: ' + mediaInfo.url + '. Error: ' + e.getMessage());
                }
            }
            
            // Always set content length (either actual file size or default)
            List<Map<String, Object>> interactions = (List<Map<String, Object>>) interactionData.get('interactions');
            for (Map<String, Object> interaction : interactions) {
                if (interaction.get('interactionType') == 'AttachmentInteraction') {
                    // Update contentLength to match original binary size (since we send raw binary data now)
                    if (fileData != null) {
                        interaction.put('contentLength', fileData.size());
                        System.debug('Set contentLength to original binary size: ' + fileData.size());
                    } else {
                        interaction.put('contentLength', contentLength);
                    }
                    break;
                }
            }
            
            // Create multipart form data for attachments using proper binary handling
            String boundary = '----WebKitFormBoundary' + String.valueOf(System.currentTimeMillis());
            req.setHeader('Content-Type', 'multipart/form-data; boundary=' + boundary);
            
            // Build multipart form data with proper binary handling
            String mimeType = getMimeTypeFromFilename(mediaInfo.filename);
            
            // Build the text + headers part
            String preamble = '--' + boundary + '\r\n' +
                'Content-Disposition: form-data; name="json"\r\n' +
                'Content-Type: application/json\r\n\r\n' +
                JSON.serialize(interactionData) + '\r\n' +
                '--' + boundary + '\r\n' +
                'Content-Disposition: form-data; name="attachments"; filename="' + mediaInfo.filename + '"\r\n' +
                'Content-Type: ' + mimeType + '\r\n\r\n';
            
            // Closing boundary
            String closing = '\r\n--' + boundary + '--\r\n';
            
            // Convert the text sections to Blob
            Blob preambleBlob = Blob.valueOf(preamble);
            Blob closingBlob = Blob.valueOf(closing);
            
            // Concatenate: text + binary file + closing using manual concatenation
            // Since Blob.concat() is not available, we'll use a different approach
            String preambleHex = EncodingUtil.convertToHex(preambleBlob);
            String fileHex = EncodingUtil.convertToHex(fileData);
            String closingHex = EncodingUtil.convertToHex(closingBlob);
            
            String combinedHex = preambleHex + fileHex + closingHex;
            Blob multipartBody = EncodingUtil.convertFromHex(combinedHex);
            
            // Send the request with binary body
            req.setBodyAsBlob(multipartBody);
            
            System.debug('Added file attachment to multipart (binary): ' + mediaInfo.filename + ' (' + (fileData != null ? fileData.size() : 0) + ' bytes)');
            req.setTimeout(120000);
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            System.debug('Interaction Event creation response status: ' + res.getStatusCode());
            System.debug('Interaction Event creation response body: ' + res.getBody());
            
            if (res.getStatusCode() == 201 || res.getStatusCode() == 202) {
                // Parse response to get the created record ID
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                String interactionEventId = (String) responseData.get('id');
                
                System.debug('Successfully created Interaction Event with attachment. ID: ' + interactionEventId);
                return interactionEventId;
                
            } else {
                System.debug('Failed to create Interaction Event with attachment. Status: ' + res.getStatusCode() + ', Body: ' + res.getBody());
                throw new ViberIntegrationException('Interaction Service API call failed with status: ' + res.getStatusCode() + ', Body: ' + res.getBody());
            }
            
        } catch (Exception e) {
            System.debug('Error creating Interaction Event with attachment: ' + e.getMessage());
            throw e;
        }
    }
    
    /**
     * @description Download file from URL
     * @param fileUrl The URL to download the file from
     * @return Blob The file data
     */
    private static Blob downloadFileFromUrl(String fileUrl) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(fileUrl);
            req.setMethod('GET');
            req.setTimeout(30000);
            
            // Add headers that might be needed for Salesforce file downloads
            req.setHeader('Accept', '*/*');
            req.setHeader('User-Agent', 'Salesforce-Apex');
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            System.debug('File download attempt - URL: ' + fileUrl);
            System.debug('File download response status: ' + res.getStatusCode());
            System.debug('File download response headers: ' + res.getHeaderKeys());
            System.debug('File download response body size: ' + (res.getBodyAsBlob() != null ? String.valueOf(res.getBodyAsBlob().size()) : 'null'));
            
            if (res.getStatusCode() == 200) {
                Blob fileData = res.getBodyAsBlob();
                System.debug('Successfully downloaded file: ' + fileData.size() + ' bytes');
                return fileData;
            } else {
                System.debug('Failed to download file. Status: ' + res.getStatusCode() + ', Body: ' + res.getBody());
                return null;
            }
            
        } catch (Exception e) {
            System.debug('Error downloading file from URL: ' + e.getMessage());
            System.debug('Exception type: ' + e.getTypeName());
            return null;
        }
    }
    
    /**
     * @description Validate if the JWT authentication is working by making a test call
     * @return Boolean True if authentication is valid
     */
    public static Boolean validateAuthentication() {
        try {
            // Make a test call to Interaction Service API to validate JWT authentication
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:' + NAMED_CREDENTIAL_API + '/api/v1/interactions');
            req.setMethod('GET');
            
            // Add required headers for Interaction Service API - use 15-char OrgId
            String orgId = UserInfo.getOrganizationId();
            String orgId15 = orgId.length() >= 15 ? orgId.substring(0, 15) : orgId;
            req.setHeader('OrgId', orgId15);
            req.setHeader('AuthorizationContext', 'Messaggio');
            req.setHeader('RequestId', String.valueOf(System.currentTimeMillis()));
            
            req.setTimeout(30000);
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            return res.getStatusCode() == 200;
            
        } catch (Exception e) {
            System.debug('Error validating JWT authentication: ' + e.getMessage());
            return false;
        }
    }
    
    /**
     * @description Test JWT token with basic Salesforce API to isolate the issue
     * @return String Test result
     */
    public static String testJWTWithBasicAPI() {
        try {
            // Test with basic Salesforce API (not Interaction Service)
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:' + NAMED_CREDENTIAL_API + '/sobjects/User/describe');
            req.setMethod('GET');
            req.setTimeout(30000);

            Http http = new Http();
            HttpResponse res = http.send(req);

            System.debug('Basic API Test - Status: ' + res.getStatusCode());
            System.debug('Basic API Test - Body: ' + res.getBody());
            
            // Log the actual Authorization header to see what token is being sent
            System.debug('Request Headers: ' + req.getHeader('Authorization'));
            System.debug('Request Endpoint: ' + req.getEndpoint());

            if (res.getStatusCode() == 200) {
                return 'JWT token works with basic Salesforce API';
            } else {
                return 'JWT token failed with basic Salesforce API - Status: ' + res.getStatusCode() + ', Body: ' + res.getBody();
            }

        } catch (Exception e) {
            System.debug('Error testing JWT with basic API: ' + e.getMessage());
            return 'JWT token test failed: ' + e.getMessage();
        }
    }
    
    /**
     * @description Get MIME type based on file extension
     * @param filename The filename to determine MIME type for
     * @return String The appropriate MIME type
     */
    private static String getMimeTypeFromFilename(String filename) {
        if (String.isBlank(filename)) {
            return 'application/octet-stream';
        }
        
        String extension = filename.toLowerCase();
        if (extension.endsWith('.jpg') || extension.endsWith('.jpeg')) {
            return 'image/jpeg';
        } else if (extension.endsWith('.gif')) {
            return 'image/gif';
        } else if (extension.endsWith('.bmp')) {
            return 'image/bmp';
        } else if (extension.endsWith('.png')) {
            return 'image/png';
        } else if (extension.endsWith('.pdf')) {
            return 'application/pdf';
        } else if (extension.endsWith('.3gpp2')) {
            return 'video/3gpp2'; // Could be audio/3gpp2, but defaulting to video
        } else if (extension.endsWith('.3gp')) {
            return 'video/3gpp'; // Could be audio/3gpp, but defaulting to video
        } else if (extension.endsWith('.mpeg') || extension.endsWith('.mpg')) {
            return 'video/mpeg'; // Could be audio/mpeg, but defaulting to video
        } else if (extension.endsWith('.mp4')) {
            return 'video/mp4'; // Could be audio/mp4, but defaulting to video
        } else {
            return 'application/octet-stream';
        }
    }
}