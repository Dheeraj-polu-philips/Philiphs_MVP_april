import { LightningElement } from 'lwc';
import { subscribe, unsubscribe, onError, isEmpEnabled } from 'lightning/empApi';
import { IsConsoleNavigation, getAllTabInfo, setTabHighlighted, getFocusedTabInfo } from 'lightning/platformWorkspaceApi';
import hasSocialChannelsPermission from '@salesforce/customPermission/SocialChannels';

export default class SocialPostTabHighlighter extends LightningElement {
    channelName = '/event/b2csocial_Post__e';
    subscription = null;
    isConsoleApp = false;
    hasRequiredPermission = hasSocialChannelsPermission;
    
    // Track highlighted tabs and focus monitoring
    highlightedTabs = new Set();
    focusCheckInterval = null;

    async connectedCallback() {
        this.isConsoleApp = IsConsoleNavigation;
        
        // Only run if we have permission and are in console
        if (!this.hasRequiredPermission || !this.isConsoleApp) {
            return;
        }
        
        if (isEmpEnabled) {
            await this.handleSubscribe();
        }
        
        // Start monitoring tab focus changes
        this.startFocusMonitoring();
        this.registerErrorListener();
    }

    disconnectedCallback() {
        this.handleUnsubscribe();
        this.stopFocusMonitoring();
    }

    async handleSubscribe() {
        try {
            const messageCallback = (response) => {
                this.handlePlatformEvent(response);
            };
            
            const response = await subscribe(this.channelName, -1, messageCallback);
            this.subscription = response;
        } catch (error) {
            console.error('❌ SocialPostTabHighlighter: Subscription error:', error);
        }
    }

    handleUnsubscribe() {
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
    }

    startFocusMonitoring() {
        // Check for tab focus changes every 1 second
        this.focusCheckInterval = setInterval(() => {
            this.checkFocusedTab();
        }, 1000);
    }

    stopFocusMonitoring() {
        if (this.focusCheckInterval) {
            clearInterval(this.focusCheckInterval);
            this.focusCheckInterval = null;
        }
    }

    async checkFocusedTab() {
        try {
            const focusedTab = await getFocusedTabInfo();
            
            if (focusedTab && this.highlightedTabs.has(focusedTab.tabId)) {
                this.removeHighlight(focusedTab.tabId);
            }
        } catch (error) {
            // Silently handle errors to avoid console spam
        }
    }

    removeHighlight(tabId) {
        try {
            setTabHighlighted(tabId, false);
            this.highlightedTabs.delete(tabId);
        } catch (error) {
            console.error('❌ SocialPostTabHighlighter: Error removing highlight:', error);
        }
    }

    async handlePlatformEvent(response) {
        try {
            const eventCaseId = response?.data?.payload?.caseId__c;
            
            if (!eventCaseId) {
                return;
            }
            
            await this.highlightCaseTab(eventCaseId);
            
        } catch (error) {
            console.error('❌ SocialPostTabHighlighter: Error processing event:', error);
        }
    }

    async highlightCaseTab(caseId) {
        try {
            const allTabs = await getAllTabInfo();
            
            if (!allTabs || allTabs.length === 0) {
                return;
            }

            // Find matching case tab and highlight it
            for (const tab of allTabs) {
                if (tab.recordId === caseId) {
                    setTabHighlighted(tab.tabId, true, {
                        pulse: true,
                        state: 'warning'  // Orange color
                    });
                    
                    // Track this tab as highlighted
                    this.highlightedTabs.add(tab.tabId);
                    break; // Only highlight first match
                }
            }
            
        } catch (error) {
            console.error('❌ SocialPostTabHighlighter: Error highlighting tab:', error);
        }
    }

    registerErrorListener() {
        onError(error => {
            console.error('❌ SocialPostTabHighlighter: EMP API error:', error);
        });
    }
}