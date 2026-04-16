import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getSocialPostsByCase from '@salesforce/apex/B2C_SocialConversationController.getSocialPostsByCase';
import hasCustomPerm from '@salesforce/customPermission/SocialChannels';
import showMsg from '@salesforce/label/c.B2C_showMessage';

export default class B2cSocialConversationViewer extends LightningElement {
    @api recordId; // Case Id
    
    // Permission and labels (static - no @track needed)
    hasPermission = hasCustomPerm;
    showMessage = showMsg;
    
    // Component state (only track what needs reactivity)
    @track socialPosts = [];
    @track isLoading = false;
    @track isLoadingMore = false;
    @track isError = false;
    @track errorMessage = '';
    @track hasMorePosts = false; // Needs to be tracked for template reactivity
    
    // Non-reactive state (better performance)
    lastPostDate = null;
    pageSize = 50;
    scrollListenerAdded = false;
    
    get noMessages() {
        return !this.isLoading && !this.isError && this.socialPosts.length === 0;
    }
    
    get messageCount() {
        return this.socialPosts.length;
    }
    
    get platformsUsed() {
        const platforms = [...new Set(this.socialPosts.map(post => post.platform))];
        return platforms.length > 0 ? platforms.join(', ') : 'No platforms';
    }
    
    get lastUpdated() {
        if (this.socialPosts.length > 0) {
            const latestPost = this.socialPosts[this.socialPosts.length - 1];
            return latestPost.formattedTime || 'Unknown';
        }
        return 'No messages';
    }
    
    // Lifecycle hooks
    connectedCallback() {
        if (this.recordId) {
            this.loadInitialPosts();
        }
    }
    
    renderedCallback() {
        this.setupScrollListener();
    }
    
    disconnectedCallback() {
        this.cleanupScrollListener();
    }
    
    // Data loading methods
    async loadInitialPosts() {
        this.isLoading = true;
        this.socialPosts = [];
        this.lastPostDate = null;
        this.hasMorePosts = false;
        
        try {
            await this.loadPosts(false);
            // Auto-scroll to bottom after initial load
            this.scheduleScrollToBottom();
        } catch (error) {
            this.handleError(error);
        } finally {
            this.isLoading = false;
        }
    }
    
    async loadMorePosts() {
        if (this.isLoadingMore || !this.hasMorePosts) return;
        
        this.isLoadingMore = true;
        const currentScrollHeight = this.getScrollContainer()?.scrollHeight || 0;
        
        try {
            await this.loadPosts(true);
            // Maintain scroll position after loading older posts
            this.maintainScrollPosition(currentScrollHeight);
        } catch (error) {
            this.handleError(error);
        } finally {
            this.isLoadingMore = false;
        }
    }
    
    async loadPosts(isLoadMore) {
        const response = await getSocialPostsByCase({
            caseId: this.recordId,
            pageSize: this.pageSize,
            lastPostDate: isLoadMore ? this.lastPostDate : null
        });
        
        if (response?.posts) {
            const newPosts = this.processPostsForDisplay(response.posts);
            
            if (isLoadMore) {
                // Prepend older posts (they come in DESC order, so reverse to get oldest first)
                this.socialPosts = [...newPosts.reverse(), ...this.socialPosts];
            } else {
                // Initial load: posts come DESC, reverse to show oldest first
                this.socialPosts = newPosts.reverse();
            }
            
            this.hasMorePosts = response.hasMore || false;
            this.lastPostDate = response.lastPostDate || null;
        }
    }
    
    // Post processing
    processPostsForDisplay(rawPosts) {
        return rawPosts?.map(post => ({
            Id: post.Id,
            content: post.SproutSocialApp__Content__c || post.Name || 'No content available',
            platform: post.SproutSocialApp__Provider__c || 'Unknown',
            messageClass: this.getMessageClass(post.SproutSocialApp__IsOutbound__c),
            formattedTime: this.formatDateTime(post.CreatedDate),
            personaName: '',
            postType: this.getPostType(post.SproutSocialApp__Message_Type__c),
            CreatedDate: post.CreatedDate
        })) || [];
    }
    
    getMessageClass(isOutbound) {
        return `message-item slds-m-bottom_medium ${isOutbound ? 'message-outbound' : 'message-inbound'}`;
    }
    
    formatDateTime(dateTimeString) {
        if (!dateTimeString) return 'No date';
        try {
            const date = new Date(dateTimeString);
            return isNaN(date.getTime()) ? 'Invalid date' : 
                   `${date.toLocaleDateString()} ${date.toLocaleTimeString()}`;
        } catch {
            return 'Date error';
        }
    }
    //identifying public & private messages
    getPostType(messageType) {
    if (!messageType) return 'Public';
    const type = messageType.toLowerCase();
    if (type.includes('private') || type.includes('direct')) {
        return 'Private';
    }
    return 'Public';
}
    
    // Scroll management
    setupScrollListener() {
        const container = this.getScrollContainer();
        
        if (container && !this.scrollListenerAdded) {
            container.addEventListener('scroll', this.handleScroll, { passive: true });
            this.scrollListenerAdded = true;
        }
    }
    
    cleanupScrollListener() {
        const container = this.getScrollContainer();
        if (container && this.scrollListenerAdded) {
            container.removeEventListener('scroll', this.handleScroll);
            this.scrollListenerAdded = false;
        }
    }
    
    handleScroll = (event) => {
        const container = event.target;
        const threshold = 5; // pixels from top to trigger load
        
        if (container.scrollTop <= threshold && this.hasMorePosts && !this.isLoadingMore) {
            this.loadMorePosts();
        }
    }
    
    getScrollContainer() {
        return this.template.querySelector('.conversation-container');
    }
    
    scheduleScrollToBottom() {
        // Use requestAnimationFrame for better performance
        requestAnimationFrame(() => {
            const container = this.getScrollContainer();
            if (container) {
                container.scrollTop = container.scrollHeight;
            }
        });
    }
    
    maintainScrollPosition(previousScrollHeight) {
        requestAnimationFrame(() => {
            const container = this.getScrollContainer();
            if (container) {
                const newScrollHeight = container.scrollHeight;
                const heightDifference = newScrollHeight - previousScrollHeight;
                container.scrollTop = container.scrollTop + heightDifference;
            }
        });
    }
    
    // Public methods
    refreshConversation() {
        if (!this.recordId) {
            this.showToast('Error', 'No case record to refresh', 'error');
            return;
        }
        
        this.isError = false;
        this.errorMessage = '';
        this.loadInitialPosts()
            .then(() => this.showToast('Success', 'Conversation refreshed successfully', 'success'))
            .catch(() => this.showToast('Error', 'Failed to refresh conversation', 'error'));
    }
    
    // Error handling
    handleError(error) {
        this.isError = true;
        this.socialPosts = [];
        
        const errorMsg = error?.body?.message || 
                        error?.message || 
                        'An unexpected error occurred while loading the conversation';
        this.errorMessage = errorMsg;
    }
    
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant,
            mode: 'dismissable'
        }));
    }
    
    errorCallback(error) {
        this.handleError(error);
        this.showToast('Error', 'Component error occurred. Please refresh the page.', 'error');
    }
}