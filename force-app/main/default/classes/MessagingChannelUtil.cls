/**
 * @description Utility class for messaging channel operations
 * Provides common functionality for file type detection, MIME type determination, etc.
 * @date 2024
 * Created by Naveen Singhal
 */
public class MessagingChannelUtil {
    
    /**
     * @description Get MIME type based on file extension
     * @param filename The filename to determine MIME type for
     * @return String The appropriate MIME type
     */
    public static String getMimeTypeFromFilename(String filename) {
        if (String.isBlank(filename)) {
            return 'application/octet-stream';
        }
        
        String extension = filename.toLowerCase();
        
        // Image types
        if (extension.endsWith('.jpg') || extension.endsWith('.jpeg')) {
            return 'image/jpeg';
        } else if (extension.endsWith('.png')) {
            return 'image/png';
        } else if (extension.endsWith('.gif')) {
            return 'image/gif';
        } else if (extension.endsWith('.bmp')) {
            return 'image/bmp';
        } else if (extension.endsWith('.webp')) {
            return 'image/webp';
        }
        // Video types
        else if (extension.endsWith('.mp4')) {
            return 'video/mp4';
        } else if (extension.endsWith('.mpeg') || extension.endsWith('.mpg')) {
            return 'video/mpeg';
        } else if (extension.endsWith('.3gp')) {
            return 'video/3gpp';
        } else if (extension.endsWith('.3gpp2')) {
            return 'video/3gpp2';
        } else if (extension.endsWith('.mov')) {
            return 'video/quicktime';
        } else if (extension.endsWith('.avi')) {
            return 'video/x-msvideo';
        }
        // Audio types
        else if (extension.endsWith('.mp3')) {
            return 'audio/mpeg';
        } else if (extension.endsWith('.wav')) {
            return 'audio/wav';
        } else if (extension.endsWith('.ogg')) {
            return 'audio/ogg';
        }
        // Document types
        else if (extension.endsWith('.pdf')) {
            return 'application/pdf';
        } else if (extension.endsWith('.doc') || extension.endsWith('.docx')) {
            return 'application/msword';
        } else if (extension.endsWith('.xls') || extension.endsWith('.xlsx')) {
            return 'application/vnd.ms-excel';
        } else if (extension.endsWith('.ppt') || extension.endsWith('.pptx')) {
            return 'application/vnd.ms-powerpoint';
        } else if (extension.endsWith('.txt')) {
            return 'text/plain';
        } else if (extension.endsWith('.csv')) {
            return 'text/csv';
        }
        // Archive types
        else if (extension.endsWith('.zip')) {
            return 'application/zip';
        } else if (extension.endsWith('.rar')) {
            return 'application/x-rar-compressed';
        } else if (extension.endsWith('.7z')) {
            return 'application/x-7z-compressed';
        }
        // Default
        else {
            return 'application/octet-stream';
        }
    }
    
    /**
     * @description Get file extension from MIME type
     * @param mimeType The MIME type
     * @return String The file extension with dot prefix
     */
    public static String getExtensionFromMimeType(String mimeType) {
        if (String.isBlank(mimeType)) {
            return '';
        }
        
        String type = mimeType.toLowerCase();
        
        // Image types
        if (type.contains('jpeg') || type.contains('jpg')) {
            return '.jpg';
        } else if (type.contains('png')) {
            return '.png';
        } else if (type.contains('gif')) {
            return '.gif';
        } else if (type.contains('bmp')) {
            return '.bmp';
        } else if (type.contains('webp')) {
            return '.webp';
        }
        // Video types
        else if (type.contains('mp4')) {
            return '.mp4';
        } else if (type.contains('mpeg') || type.contains('mpg')) {
            return '.mpg';
        } else if (type.contains('3gpp')) {
            return '.3gp';
        } else if (type.contains('quicktime')) {
            return '.mov';
        } else if (type.contains('avi')) {
            return '.avi';
        }
        // Audio types
        else if (type.contains('mp3') || type.contains('audio/mpeg')) {
            return '.mp3';
        } else if (type.contains('wav')) {
            return '.wav';
        } else if (type.contains('ogg')) {
            return '.ogg';
        }
        // Document types
        else if (type.contains('pdf')) {
            return '.pdf';
        } else if (type.contains('msword') || type.contains('document')) {
            return '.doc';
        } else if (type.contains('excel') || type.contains('spreadsheet')) {
            return '.xls';
        } else if (type.contains('powerpoint') || type.contains('presentation')) {
            return '.ppt';
        } else if (type.contains('text/plain')) {
            return '.txt';
        } else if (type.contains('text/csv')) {
            return '.csv';
        }
        // Archive types
        else if (type.contains('zip')) {
            return '.zip';
        } else if (type.contains('rar')) {
            return '.rar';
        } else if (type.contains('7z')) {
            return '.7z';
        }
        // Default
        else {
            return '';
        }
    }
    
    /**
     * @description Extract filename from URL
     * @param url The URL to extract filename from
     * @return String The extracted filename
     */
    public static String extractFilenameFromUrl(String url) {
        if (String.isBlank(url)) {
            return null;
        }
        
        try {
            // Remove query parameters
            String urlWithoutParams = url.split('\\?')[0];
            
            // Extract last part of path
            String[] pathParts = urlWithoutParams.split('/');
            if (pathParts.size() > 0) {
                String lastPart = pathParts[pathParts.size() - 1];
                if (String.isNotBlank(lastPart) && lastPart.contains('.')) {
                    return lastPart;
                }
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, 'Error extracting filename from URL: ' + e.getMessage());
        }
        
        return null;
    }
    
    /**
     * @description Get messaging channel platform key (UUID) by name
     * This returns the MessagingPlatformKey which is the channel address identifier
     * used in BYOC integrations. Works across all environments without hardcoded values.
     * @param channelName The DeveloperName or MasterLabel of the messaging channel
     * @return String The MessagingPlatformKey (UUID format) for the channel
     */
    public static String getMessagingChannelId(String channelName) {
        try {
            if (String.isBlank(channelName)) {
                System.debug(LoggingLevel.WARN, 'Channel name is blank');
                return null;
            }
            
            // Query for MessagingPlatformKey dynamically - case-insensitive to support orgs with different casing (e.g. kakaotalk vs KakaoTalk)
            String channelLower = channelName.toLowerCase();
            List<MessagingChannel> channels = [
                SELECT Id, DeveloperName, MasterLabel, MessagingPlatformKey 
                FROM MessagingChannel 
                WHERE DeveloperName = :channelName 
                OR MasterLabel = :channelName 
                OR DeveloperName = :channelLower
                LIMIT 1
            ];
            
            if (!channels.isEmpty()) {
                String platformKey = channels[0].MessagingPlatformKey;
                System.debug(LoggingLevel.INFO, 'Retrieved channel: ' + channelName + 
                            ' (DeveloperName: ' + channels[0].DeveloperName + 
                            ', MessagingPlatformKey: ' + platformKey + ')');
                return platformKey; // Return UUID format identifier for BYOC
            } else {
                System.debug(LoggingLevel.WARN, 'No MessagingChannel found for: ' + channelName);
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error retrieving messaging channel: ' + e.getMessage() + 
                        '\nStack Trace: ' + e.getStackTraceString());
        }
        
        return null;
    }

    /**
     * @description Get MessagingChannel DeveloperName for AuthorizationContext header.
     * Queries by DeveloperName or MasterLabel (case-insensitive) to support orgs with different casing.
     * @param channelName The channel type (e.g., KakaoTalk, Zalo) - used for lookup
     * @return String The DeveloperName from MessagingChannel, or channelName if not found
     */
    public static String getMessagingChannelDeveloperName(String channelName) {
        try {
            if (String.isBlank(channelName)) {
                return channelName;
            }
            String channelLower = channelName.toLowerCase();
            List<MessagingChannel> channels = [
                SELECT Id, DeveloperName
                FROM MessagingChannel
                WHERE DeveloperName = :channelName
                OR MasterLabel = :channelName
                OR DeveloperName = :channelLower
                LIMIT 1
            ];
            if (!channels.isEmpty()) {
                return channels[0].DeveloperName;
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error getting DeveloperName for ' + channelName + ': ' + e.getMessage());
        }
        return channelName; // Fallback to input
    }
}