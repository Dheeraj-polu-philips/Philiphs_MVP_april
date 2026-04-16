import { api, LightningElement, track, wire } from 'lwc';
import { publish, MessageContext, subscribe, unsubscribe, APPLICATION_SCOPE } from 'lightning/messageService';
import UC1toEmojiPicker from '@salesforce/messageChannel/AIUC1toEmojiPicker__c'; // To receive record Id and status from UC1
import { CurrentPageReference } from 'lightning/navigation';

export default class b2c_AI_emojiPicker extends LightningElement {
    @track isOpen = false;
    disabled=false;
    subscription = null;
    @wire(MessageContext) messageContext;

    // Hold the current record Id resolved from the page state
    currentRecordId;
    
    emojis = {
        smileys: ['😊', '😀', '😁', '😂', '🤣', '😃', '😄', '😅', '😆', '😉', '😇', '🙂', '🙃', '😍', '🥰', '😘', '😗', '😙', '😚', '☺️', '😌'],
        gestures: ['👍', '👎', '👌', '🤝', '🙏', '👏', '💪', '✌️', '🤞', '🤟', '🤘', '👋', '🤚', '🖐️', '✋', '🖖', '👊', '✊'],
        emotions: ['❤️', '💔', '💕', '💖', '💗', '💓', '💞', '💝', '💘', '🔥', '✨', '⭐', '🌟', '💫', '⚡'],
        objects: ['💼', '📱', '💻', '⌚', '📞', '📧', '✉️', '📩', '📝', '📋', '📌', '📍', '🔔', '🔕', '🎉', '🎊']
    };
    
    get allCategories() {
        return [
            { name: 'Smileys', emojis: this.emojis.smileys },
            { name: 'Gestures', emojis: this.emojis.gestures },
            { name: 'Emotions', emojis: this.emojis.emotions },
            { name: 'Objects', emojis: this.emojis.objects }
        ];
    }
    
    togglePicker(event) {
        event.stopPropagation();
        this.isOpen = !this.isOpen;
        
        // Add click-outside listener only when opening
        if (this.isOpen) {
            setTimeout(() => {
                document.addEventListener('click', this.handleClickOutside);
            }, 0);
        } else {
            document.removeEventListener('click', this.handleClickOutside);
        }
    }
    
    selectEmoji(event) {
        event.stopPropagation();
        const emoji = event.currentTarget.dataset.emoji;
        this.dispatchEvent(new CustomEvent('emojiselected', {
            detail: { emoji }
        }));
        this.isOpen = false;
        document.removeEventListener('click', this.handleClickOutside);
    }
    
    handleClickOutside = (event) => {
        const container = this.template.querySelector('.emoji-picker-container');
        if (container && !container.contains(event.target)) {
            this.isOpen = false;
            document.removeEventListener('click', this.handleClickOutside);
        }
    }
    
    // Resolve recordId from the current page reference (works on record pages and within flows with state)
    @wire(CurrentPageReference)
    setCurrentPageRef(pageRef) {
        try {
            // Standard record page: pageRef.attributes.recordId
            // Flexipage/URL state: pageRef.state.recordId (or c__recordId in some custom routes)
            const attrId = pageRef?.attributes?.recordId;
            const stateId = pageRef?.state?.recordId || pageRef?.state?.c__recordId;
            const resolvedId = (typeof attrId === 'string' ? attrId : (typeof stateId === 'string' ? stateId : null));
            this.currentRecordId = resolvedId ? resolvedId.trim() : null;
        } catch (e) {
            this.currentRecordId = null;
        }
    }

    disconnectedCallback() {
        document.removeEventListener('click', this.handleClickOutside);
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
    }
    connectedCallback(){
        // Default to disabled until an 'Active' status is received
        this.disabled = true;
        this.subscribeToEmojiPickerChannel();
    }

    subscribeToEmojiPickerChannel(){
        if (this.subscription || !this.messageContext) return;
        this.subscription = subscribe(
            this.messageContext,
            UC1toEmojiPicker,
            (message) => {
                try {
                    const status = message?.status;
                    const msgRecordId = typeof message?.recordId === 'string' ? message.recordId.trim() : null;

                    const isActive = status === 'Active';
                    const hasRecordId = !!msgRecordId;
                    const matchesCurrent = hasRecordId && !!this.currentRecordId && msgRecordId === this.currentRecordId;

                    // Enable only when:
                    // - status is 'Active'
                    // - message carries a non-empty recordId
                    // - recordId matches the current page's record Id
                    this.disabled = !(isActive && hasRecordId && matchesCurrent);
                } catch (e) {
                    // Fail safe: keep disabled on parsing errors
                    this.disabled = true;
                }
            },
            { scope: APPLICATION_SCOPE }
        );
    }
}