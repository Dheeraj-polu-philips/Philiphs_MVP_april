trigger OutboundPartnerMessageTrigger on OutboundPartnerMessage__e (after insert) {
    // Telegram POC handler - commented out for now, can be uncommented for Telegram testing
    // OutboundMessageHandler.handleOutboundMessage(Trigger.new);
    
    // BYOC Optimized handler for Zalo, KakaoTalk, Viber, and other BYOC channels
    // Optimization: Bulk SOQL queries (90-99% reduction), static caching, reduced code duplication
    BYOCOutboundMessageHandlerOptimized.handleOutboundMessage(Trigger.new);
    
    // Original BYOC handler (deprecated - kept for reference)
    // BYOCOutboundMessageHandler.handleOutboundMessage(Trigger.new);
}