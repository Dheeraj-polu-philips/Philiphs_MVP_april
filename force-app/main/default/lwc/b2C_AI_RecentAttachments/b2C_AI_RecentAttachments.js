import { LightningElement, api, track } from 'lwc';
import getRecentImages from '@salesforce/apex/B2C_AI_AttachmentController.getRecentImages';
import { NavigationMixin } from 'lightning/navigation';

const POLL_INTERVAL_MS = 10000; // 10s (adjust as needed)

export default class B2C_AI_RecentAttachments extends NavigationMixin(LightningElement) {
    @api recordId;               // MessagingSession Id
    @api maxVisible = 30;
    @track files = [];
    @track loading = false;
    lastFetched;                 // Datetime
    pollHandle;
    error;

    connectedCallback() {
        this.fetchFiles(true);
        this.startPolling();
    }

    disconnectedCallback() {
        this.stopPolling();
    }

    startPolling() {
        this.pollHandle = setInterval(() => {
            this.fetchFiles(false);
        }, POLL_INTERVAL_MS);
    }

    stopPolling() {
        if (this.pollHandle) {
            clearInterval(this.pollHandle);
            this.pollHandle = null;
        }
    }

    get hasFiles() {
        return this.files && this.files.length > 0;
    }

     iconName(ext) {
        switch ((ext || '').toLowerCase()) {
            case 'pdf': return 'doctype:pdf';
            case 'png': case 'jpg': case 'jpeg': case 'gif': case 'bmp': case 'webp': case 'svg': return 'doctype:image';
            case 'xls': case 'xlsx': return 'doctype:excel';
            case 'ppt': case 'pptx': return 'doctype:ppt';
            case 'doc': case 'docx': return 'doctype:word';
            case 'csv': return 'doctype:csv';
            case 'txt': return 'doctype:txt';
            case 'vi': case 'mov': case 'mpeg': case 'mpg': case 'swf': case 'mp4': return 'doctype:video';
            case 'mp4': case 'mov': case 'avi': case 'webm': case 'mkv': case 'm4v': return 'utility:video';
            default: return 'doctype:unknown';
        }
    }


     async fetchFiles(initial) {
        if (!this.recordId) return;
        this.loading = initial;
        try {
            const newList = await getRecentImages({
                sessionId: this.recordId,
                lastFetched: this.lastFetched || null
            });

            if (newList && newList.length) {
                let latest = this.lastFetched;
                newList.forEach(f => {
                    if (!latest || new Date(f.createdDate) > new Date(latest)) {
                        latest = f.createdDate;
                    }
                });
                this.lastFetched = latest;

                // Existing ids BEFORE merge (to identify truly new files)
                const existingIds = new Set(this.files.map(f => f.contentDocumentId));

                // Decorate
                const decorate = f => {
                    const ext = (f.fileExtension || '').toLowerCase();
                    f.iconName = this.iconName(ext);
                    f.isImage = this.isImage(ext);
                    f.isVideo = this.isVideo(ext);
                    return f;
                };
                const decoratedNew = newList.map(decorate);

                // Newly added (not duplicates)
                const newlyAdded = decoratedNew.filter(f => !existingIds.has(f.contentDocumentId));

                // Merge (prepend new ones)
                const merged = [...decoratedNew.filter(f => !existingIds.has(f.contentDocumentId)), ...this.files];

                this.files = merged.length > this.maxVisible ? merged.slice(0, this.maxVisible) : merged;

                // Fire event with only truly new files
                if (newlyAdded.length) {
                    this.dispatchEvent(new CustomEvent('newfiles', {
                        detail: { files: newlyAdded }
                    }));
                }
            } else if (initial && !this.files.length) {
                this.files = [];
            }
            this.error = undefined;
        } catch (e) {
            this.error = e?.body?.message || e.message;
        } finally {
            this.loading = false;
        }
    }

    isImage(ext) {
        return ['png','jpg','jpeg','gif','bmp','webp','svg'].includes((ext||'').toLowerCase());
    }
    isVideo(ext) { // ADDED
        return ['mp4','mov','avi','webm','mkv','m4v'].includes((ext||'').toLowerCase());
    }

    handlePreview(event) {
        const contentDocumentId = event.currentTarget.dataset.docid;
        this[NavigationMixin.Navigate]({
            type: 'standard__namedPage',
            attributes: {
                pageName: 'filePreview'
            },
            state: {
                selectedRecordId: contentDocumentId
            }
        });
    }

    handleRefresh() {
        // Force full reload (reset lastFetched to get newest ordering)
        this.lastFetched = null;
        this.fetchFiles(true);
    }
}