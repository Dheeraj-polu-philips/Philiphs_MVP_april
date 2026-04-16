import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue, updateRecord } from 'lightning/uiRecordApi';
import erroCallback_Message from '@salesforce/label/c.B2C_AI_ErrorCallback';
import SYSTEM_MESSAGE_FIELD from '@salesforce/schema/MessagingSession.B2C_System_Message__c';
import CREATED_DATE_FIELD from '@salesforce/schema/MessagingSession.CreatedDate';
import STATUS from '@salesforce/schema/MessagingSession.Status';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getOwnerName from '@salesforce/apex/B2C_AI_TranslationLanguage.getOwnerName';


export default class b2C_LogConversation extends LightningElement {
    @api recordId;
    recordCreatedDateMs = null; 

    rendered = false;
    pollingStarted = false; // Flag to prevent multiple polling starts
    attempt = 0;
    maxAttempts = 15;
    retryDelayMs = 1500;
    hasDispatched = false;
    errorMessageCall = '';

    operationComplete = false;
    StatusCheck = '';
    OwnerName = '';

     @wire(getRecord, { recordId: '$recordId', fields: [SYSTEM_MESSAGE_FIELD, CREATED_DATE_FIELD, STATUS] }) // Added CreatedDate
    wiredRecord({ error, data }) {
        if (data) {
            const operationValue = getFieldValue(data, SYSTEM_MESSAGE_FIELD);
            const createdDateVal = getFieldValue(data, CREATED_DATE_FIELD);
            this.StatusCheck = getFieldValue(data, STATUS);
            this.recordCreatedDateMs = createdDateVal ? new Date(createdDateVal).getTime() : null;
            this.operationComplete = operationValue ? false : true;
            if (this.operationComplete && !this.pollingStarted) {
                this.startPolling();
            }
        } else if (error) {
            this.operationComplete = true;
            if (!this.pollingStarted) {
                this.startPolling();
            }
        }
    }

     connectedCallback() {
        getOwnerName({ recId: this.recordId })
            .then(ownerData => {
                if (ownerData) {
                    this.OwnerName = ownerData;
                }
            })
            .catch(error => {
                console.error('Error fetching OwnerName', error);
            });
    }

    renderedCallback() {
        if (this.rendered) return;
        this.rendered = true;
    }

    startPolling() {
        this.pollingStarted = true;
        if(this.StatusCheck === 'Active' && this.OwnerName !== 'Automated Process'){
        this.fetchConversationLog();
        }
    }

    retryLater() {
        if (this.hasDispatched) return;
        if (this.attempt >= this.maxAttempts) {
           return;
        }
        this.attempt++;
        setTimeout(() => this.fetchConversationLog(), this.retryDelayMs);
    }

    async fetchConversationLog() {
        if (this.hasDispatched) return;
        if (!this.operationComplete) return;
        if (!this.refs?.lwcToolKitApi || !this.recordId) {
            this.retryLater();
            return;
        }
        try {
            const result = await this.refs.lwcToolKitApi.getConversationLog(this.recordId);
            console.log('result conversation'+JSON.stringify(result));
            const messages = result?.messages || [];
            if (!messages.length) {
                this.retryLater();
                return;
            }
            const cutoff = this.recordCreatedDateMs;
            const filtered = cutoff
                ? messages.filter(m => {
                    let ts = m?.timestamp;
                    if (ts == null) return false;
                    if (ts < 1000000000000) ts = ts * 1000;
                    return ts >= cutoff;
                })
                : messages;
            this.processMessages(filtered);
        } catch (e) {
            this.retryLater();
        }
    }
     
    processMessages(messages) {
        if (this.hasDispatched) return;
        this.hasDispatched = true;
        console.log('Messages Loaded'+JSON.stringify(messages));
        this.dispatchEvent(new CustomEvent('messagesloaded', { detail: { userMessages: messages } }));
    }

    disconnectedCallback() {
        this.isDisconnected = true;
        if (this.retryHandle) {
            clearTimeout(this.retryHandle);
            this.retryHandle = null;
        }
    }

    errorCallback(error, stack) {
        this.errorMessageCall = erroCallback_Message;
        this.showToast('Error', this.errorMessageCall, 'error');
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }
}