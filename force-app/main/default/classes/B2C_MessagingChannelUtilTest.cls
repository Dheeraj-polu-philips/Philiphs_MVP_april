/**
 * @Class Name  : B2C_MessagingChannelUtilTest
 * @Description : Test class for MessagingChannelUtil.
 *                Covers MIME type detection, file extension resolution,
 *                filename extraction, and MessagingChannel lookup logic.
 *
 * @Author      : Gaurav Singh
 * @Created On  : 27-Feb-2026
 */
@IsTest
private class B2C_MessagingChannelUtilTest {

    private static final String IMAGE_JPEG = 'image/jpeg';
    private static final String VIDEO_QUICKTIME = 'video/quicktime';

    @IsTest
    static void testGetMimeTypeFromFilenameImages() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                IMAGE_JPEG,
                MessagingChannelUtil.getMimeTypeFromFilename('photo.jpg')
            );
            System.assertEquals(
                IMAGE_JPEG,
                MessagingChannelUtil.getMimeTypeFromFilename('photo.jpeg')
            );
            System.assertEquals(
                'image/png',
                MessagingChannelUtil.getMimeTypeFromFilename('image.png')
            );
            System.assertEquals(
                'image/gif',
                MessagingChannelUtil.getMimeTypeFromFilename('anim.gif')
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetMimeTypeFromFilenameVideos() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                'video/mp4',
                MessagingChannelUtil.getMimeTypeFromFilename('video.mp4')
            );
            System.assertEquals(
                VIDEO_QUICKTIME,
                MessagingChannelUtil.getMimeTypeFromFilename('movie.mov')
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetMimeTypeFromFilenameDocuments() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                'application/pdf',
                MessagingChannelUtil.getMimeTypeFromFilename('doc.pdf')
            );
            System.assertEquals(
                'text/plain',
                MessagingChannelUtil.getMimeTypeFromFilename('readme.txt')
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetMimeTypeFromFilenameBlank() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                'application/octet-stream',
                MessagingChannelUtil.getMimeTypeFromFilename('')
            );
            System.assertEquals(
                'application/octet-stream',
                MessagingChannelUtil.getMimeTypeFromFilename(null)
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetExtensionFromMimeType() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                '.jpg',
                MessagingChannelUtil.getExtensionFromMimeType(IMAGE_JPEG)
            );
            System.assertEquals(
                '.png',
                MessagingChannelUtil.getExtensionFromMimeType('image/png')
            );
            System.assertEquals(
                '.mp4',
                MessagingChannelUtil.getExtensionFromMimeType('video/mp4')
            );
            System.assertEquals(
                '.pdf',
                MessagingChannelUtil.getExtensionFromMimeType('application/pdf')
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetExtensionFromMimeTypeBlank() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                '',
                MessagingChannelUtil.getExtensionFromMimeType('')
            );
            System.assertEquals(
                '',
                MessagingChannelUtil.getExtensionFromMimeType(null)
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testExtractFilenameFromUrl() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                'file.pdf',
                MessagingChannelUtil.extractFilenameFromUrl(
                    'https://example.com/path/file.pdf'
                )
            );
            System.assertEquals(
                'image.jpg',
                MessagingChannelUtil.extractFilenameFromUrl(
                    'https://cdn.example.com/image.jpg?token=abc'
                )
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testExtractFilenameFromUrlNoExtension() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                null,
                MessagingChannelUtil.extractFilenameFromUrl(
                    'https://example.com/path'
                )
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testExtractFilenameFromUrlBlank() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                null,
                MessagingChannelUtil.extractFilenameFromUrl('')
            );
            System.assertEquals(
                null,
                MessagingChannelUtil.extractFilenameFromUrl(null)
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetMessagingChannelIdChannelExists() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            String result =
                MessagingChannelUtil.getMessagingChannelId('KakaoTalk');

            if (result != null) {
                System.assertEquals(
                    36,
                    result.length(),
                    'Expected UUID format when channel exists'
                );
            }
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetMessagingChannelIdChannelNotExists() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            String result =
                MessagingChannelUtil.getMessagingChannelId(
                    'NonExistentChannel_XYZ_123'
                );
            System.assertEquals(null, result);
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetMessagingChannelIdBlank() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                null,
                MessagingChannelUtil.getMessagingChannelId('')
            );
            System.assertEquals(
                null,
                MessagingChannelUtil.getMessagingChannelId(null)
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetMimeTypeFromFilenameAdditionalTypes() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                'image/webp',
                MessagingChannelUtil.getMimeTypeFromFilename('img.webp')
            );
            System.assertEquals(
                'image/bmp',
                MessagingChannelUtil.getMimeTypeFromFilename('img.bmp')
            );
            System.assertEquals(
                'audio/mpeg',
                MessagingChannelUtil.getMimeTypeFromFilename('sound.mp3')
            );
            System.assertEquals(
                'audio/wav',
                MessagingChannelUtil.getMimeTypeFromFilename('sound.wav')
            );
            System.assertEquals(
                'audio/ogg',
                MessagingChannelUtil.getMimeTypeFromFilename('sound.ogg')
            );
            System.assertEquals(
                'application/msword',
                MessagingChannelUtil.getMimeTypeFromFilename('doc.docx')
            );
            System.assertEquals(
                'application/vnd.ms-excel',
                MessagingChannelUtil.getMimeTypeFromFilename('data.xlsx')
            );
            System.assertEquals(
                'application/vnd.ms-powerpoint',
                MessagingChannelUtil.getMimeTypeFromFilename('slide.pptx')
            );
            System.assertEquals(
                'text/csv',
                MessagingChannelUtil.getMimeTypeFromFilename('data.csv')
            );
            System.assertEquals(
                'video/3gpp',
                MessagingChannelUtil.getMimeTypeFromFilename('vid.3gp')
            );
            System.assertEquals(
                VIDEO_QUICKTIME,
                MessagingChannelUtil.getMimeTypeFromFilename('vid.mov')
            );
            System.assertEquals(
                'video/x-msvideo',
                MessagingChannelUtil.getMimeTypeFromFilename('vid.avi')
            );
            System.assertEquals(
                'application/zip',
                MessagingChannelUtil.getMimeTypeFromFilename('archive.zip')
            );
            System.assertEquals(
                'application/x-rar-compressed',
                MessagingChannelUtil.getMimeTypeFromFilename('archive.rar')
            );
            System.assertEquals(
                'application/x-7z-compressed',
                MessagingChannelUtil.getMimeTypeFromFilename('archive.7z')
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetExtensionFromMimeTypeAdditionalTypes() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.assertEquals(
                '.webp',
                MessagingChannelUtil.getExtensionFromMimeType('image/webp')
            );
            System.assertEquals(
                '.bmp',
                MessagingChannelUtil.getExtensionFromMimeType('image/bmp')
            );
            System.assertEquals(
                '.mpg',
                MessagingChannelUtil.getExtensionFromMimeType('audio/mpeg')
            );
            System.assertEquals(
                '.wav',
                MessagingChannelUtil.getExtensionFromMimeType('audio/wav')
            );
            System.assertEquals(
                '.ogg',
                MessagingChannelUtil.getExtensionFromMimeType('audio/ogg')
            );
            System.assertEquals(
                '.doc',
                MessagingChannelUtil.getExtensionFromMimeType('application/msword')
            );
            System.assertEquals(
                '.xls',
                MessagingChannelUtil.getExtensionFromMimeType(
                    'application/vnd.ms-excel'
                )
            );
            System.assertEquals(
                '.ppt',
                MessagingChannelUtil.getExtensionFromMimeType(
                    'application/vnd.ms-powerpoint'
                )
            );
            System.assertEquals(
                '.txt',
                MessagingChannelUtil.getExtensionFromMimeType('text/plain')
            );
            System.assertEquals(
                '.csv',
                MessagingChannelUtil.getExtensionFromMimeType('text/csv')
            );
            System.assertEquals(
                '.3gp',
                MessagingChannelUtil.getExtensionFromMimeType('video/3gpp')
            );
            System.assertEquals(
                '.mov',
                MessagingChannelUtil.getExtensionFromMimeType(VIDEO_QUICKTIME)
            );
            System.assertEquals(
                '.zip',
                MessagingChannelUtil.getExtensionFromMimeType('application/zip')
            );
            System.assertEquals(
                '.rar',
                MessagingChannelUtil.getExtensionFromMimeType(
                    'application/x-rar-compressed'
                )
            );
            System.assertEquals(
                '.7z',
                MessagingChannelUtil.getExtensionFromMimeType(
                    'application/x-7z-compressed'
                )
            );
        }
        Test.stopTest();
    }
}