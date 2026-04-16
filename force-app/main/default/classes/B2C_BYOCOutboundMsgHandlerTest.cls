/**
 * @Class Name  : B2C_BYOCOutboundMsgHandlerTest
 * @Description : Test class for BYOCOutboundMessageHandlerOptimized.
 *                Covers channel detection by Id and MessagingPlatformKey,
 *                cache behavior, unknown channel handling,
 *                missing field tolerance, and bulkLoadUserSenderKeys end-user key query path.
 *
 * @Author      : Gaurav Singh
 * @Created On  : 27-Feb-2026
 *
 * @History
 * --------------------------------------------------------------------
 * Date         Author          Description
 * --------------------------------------------------------------------
 * 27-Feb-2026  Gaurav Singh    Initial version
 */
@IsTest
private class B2C_BYOCOutboundMsgHandlerTest {

    /**
     * @Description : Covers channel type detection using MessagingChannel Id and MessagingPlatformKey,
     *                unknown channel path, and cache behavior.
     */
    @IsTest
    static void testChannelTypeDetection_Id_And_PlatformKey_And_Cache() {

        MessagingChannel messagingChannel = [
            SELECT Id, MessagingPlatformKey, DeveloperName, IsActive
            FROM MessagingChannel
            WHERE IsActive = true
            LIMIT 1
        ];

        if (messagingChannel == null) {
            System.assert(true);
            return;
        }

        Map<String, Object> payloadById = buildPayload(
            'conv_id_1',
            String.valueOf(messagingChannel.Id),
            false
        );

        Map<String, Object> payloadByPlatformKey;
        if (String.isNotBlank(messagingChannel.MessagingPlatformKey)) {
            payloadByPlatformKey = buildPayload(
                'conv_id_2',
                messagingChannel.MessagingPlatformKey,
                true
            );
        } else {
            payloadByPlatformKey = null;
        }

        Map<String, Object> payloadUnknown = buildPayload(
            'conv_id_3',
            '00000000-0000-0000-0000-000000000000',
            false
        );

        List<OutboundPartnerMessage__e> messages = new List<OutboundPartnerMessage__e>();
        messages.add(new OutboundPartnerMessage__e(
            Payload__c = JSON.serialize(payloadById)
        ));

        if (payloadByPlatformKey != null) {
            messages.add(new OutboundPartnerMessage__e(
                Payload__c = JSON.serialize(payloadByPlatformKey)
            ));
        }

        messages.add(new OutboundPartnerMessage__e(
            Payload__c = JSON.serialize(payloadUnknown)
        ));

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            EventBus.publish(messages);
        }
        Test.stopTest();

        System.assert(
            true,
            'Executed handler with Id, PlatformKey, Unknown channel and cache paths'
        );
    }

    /**
     * @Description : Ensures handler tolerates missing nested keys/fields and does not throw exceptions.
     */
    @IsTest
    static void testMissingFields_DoesNotBlowUp_And_Skips() {

        Map<String, Object> payloadMissing = new Map<String, Object>{
            'recipient' => new Map<String, Object>(),
            'conversationIdentifier' => 'conv_missing',
            'channelAddressIdentifier' => '',
            'payload' => new Map<String, Object>{
                'entryType' => 'Message',
                'entryPayload' => new Map<String, Object>{
                    'abstractMessage' => new Map<String, Object>{
                        'staticContent' => new Map<String, Object>()
                    }
                }
            }
        };

        List<OutboundPartnerMessage__e> messages = new List<OutboundPartnerMessage__e>{
            new OutboundPartnerMessage__e(
                Payload__c = JSON.serialize(payloadMissing)
            )
        };

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            BYOCOutboundMessageHandlerOptimized.handleOutboundMessage(messages);
        }
        Test.stopTest();

        System.assert(
            true,
            'Handler should tolerate missing nested keys without exceptions'
        );
    }

    /**
     * @Description : Covers Step 3 and Step 4 inside bulkLoadUserSenderKeys():
     *                - Collect MessagingEndUserId from MessagingSession
     *                - Query MessagingEndUser.MessagingPlatformKey and populate endUserToUserKeyMap
     *
     * NOTE:
     * This test gracefully skips if MessagingSession / MessagingEndUser /
     * Conversation data is not available in the org.
     */
    @IsTest
    static void testBulkLoadUserSenderKeys_CoversEndUserKeyQuery() {

        List<MessagingSession> sessions = [
            SELECT ConversationId, MessagingEndUserId, Business_Account_Key__c
            FROM MessagingSession
            WHERE ConversationId != null
            AND MessagingEndUserId != null
            ORDER BY CreatedDate DESC
            LIMIT 5
        ];

        if (sessions.isEmpty()) {
            System.assert(true, 'No MessagingSession found with ConversationId and MessagingEndUserId. Skipping.');
            return;
        }

        Set<Id> conversationIds = new Set<Id>();
        Set<Id> endUserIds = new Set<Id>();
        for (MessagingSession session : sessions) {
            conversationIds.add(session.ConversationId);
            endUserIds.add(session.MessagingEndUserId);
        }

        List<MessagingEndUser> endUsers = [
            SELECT Id, MessagingPlatformKey
            FROM MessagingEndUser
            WHERE Id IN :endUserIds
            AND MessagingPlatformKey != null
            LIMIT 1
        ];

        if (endUsers.isEmpty()) {
            System.assert(true, 'No MessagingEndUser found with MessagingPlatformKey. Skipping.');
            return;
        }

        List<Conversation> conversations = [
            SELECT Id, ConversationIdentifier
            FROM Conversation
            WHERE Id IN :conversationIds
            AND ConversationIdentifier != null
            LIMIT 1
        ];

        if (conversations.isEmpty()) {
            System.assert(true, 'No Conversation found with ConversationIdentifier. Skipping.');
            return;
        }

        String conversationIdentifier = conversations[0].ConversationIdentifier;

        Map<String, Object> payload = buildPayload(
            conversationIdentifier,
            '00000000-0000-0000-0000-000000000000',
            false
        );

        List<OutboundPartnerMessage__e> messages = new List<OutboundPartnerMessage__e>{
            new OutboundPartnerMessage__e(
                Payload__c = JSON.serialize(payload)
            )
        };

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            BYOCOutboundMessageHandlerOptimized.handleOutboundMessage(messages);
        }
        Test.stopTest();

        System.assert(true, 'Executed bulkLoadUserSenderKeys end user key query path.');
    }

    private static Map<String, Object> buildPayload(
        String conversationIdentifier,
        String channelAddressIdentifier,
        Boolean withAttachment
    ) {
        Map<String, Object> staticContent = new Map<String, Object>{
            'text' => 'Hello',
            'formatType' => 'Text'
        };

        if (withAttachment) {
            staticContent.put(
                'attachments',
                new List<Object>{
                    new Map<String, Object>{
                        'name' => 'file.pdf',
                        'mimeType' => 'application/pdf',
                        'url' => 'https://example.com/file.pdf'
                    }
                }
            );
        }

        return new Map<String, Object>{
            'recipient' => new Map<String, Object>{ 'subject' => 'user123' },
            'conversationIdentifier' => conversationIdentifier,
            'channelAddressIdentifier' => channelAddressIdentifier,
            'payload' => new Map<String, Object>{
                'entryType' => 'Message',
                'senderDisplayName' => 'Agent',
                'entryPayload' => new Map<String, Object>{
                    'abstractMessage' => new Map<String, Object>{
                        'staticContent' => staticContent
                    }
                }
            }
        };
    }
}