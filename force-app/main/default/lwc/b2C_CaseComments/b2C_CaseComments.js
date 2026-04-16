import { LightningElement, api, track } from 'lwc';
//import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getCaseComments from '@salesforce/apex/B2C_AI_CaseSummarization.getCaseComments';
import createCaseComment from '@salesforce/apex/B2C_AI_CaseSummarization.createCaseComment';
import updateCaseComment from '@salesforce/apex/B2C_AI_CaseSummarization.updateCaseComment';

export default class b2C_CaseComments extends LightningElement {
    @api recordId; // Messaging Session Id
    @track caseData = {};
    @track comments = [];
    @track isLoading = true;
    @track error;
    @track isCreating = false;
    @track editingCommentId = null;
    
    // New comment form
    @track newCommentBody = '';
    @track showNewCommentForm = false;
    errorMessageCall='';
    
    // Edit comment form
    @track editCommentBody = '';
    visible=false;
    message = '';
    type = '';

    connectedCallback() {
        this.loadCaseComments();
    }

    async loadCaseComments() {
        this.isLoading = true;
        this.error = null;
        
        try {
            const result = await getCaseComments({ messagingSessionId: this.recordId });
            
            if (result.errorMessage) {
                this.error = result.errorMessage;
                this.caseData = {};
                this.comments = [];
            } else {
                this.caseData = result.session || {};
                this.comments = result.comments || [];
            }
        } catch (error) {
            this.error = error.body?.message || 'Error loading case comments';
            console.error('Error loading case comments:', error);
        } finally {
            this.isLoading = false;
        }
    }
    get toastClass() {
        return `toast ${this.type}`;
    }
 
    get iconName() {
        return this.type === 'success' ? 'action:approval' : 'action:reject';
    }
    get iconClass() {
         return  this.type === 'error' ? 'error-icon toast-icon' : 'toast-icon';
    }
    // New Comment Handlers
    handleAddComment() {
        if (!this.hasCase) {
            this.showToast('No case associated with this messaging session', 'error');
            return;
        }
        this.showNewCommentForm = true;
        this.newCommentBody = '';
        
    }

    handleCancelNew() {
        this.showNewCommentForm = false;
        this.newCommentBody = '';
        
    }

    handleNewCommentBodyChange(event) {
        this.newCommentBody = event.target.value;
    }
   
    showToast(message,type){
       this.type = type;
        this.visible = true;
        this.message = message;
        // Hide toast after 4 seconds
       setTimeout(() => {
            this.visible = false;
        }, 4000);
   }
   
   hideToast() {
        this.visible = false;
    }
    

    async handleSaveNew() {
        if (!this.newCommentBody.trim()) {
            this.showToast('Comment body cannot be empty', 'error');
            return;
        }

        if (!this.hasCase) {
            this.showToast('No case associated with this messaging session', 'error');
            return;
        }

        this.isCreating = true;
        try {
            await createCaseComment({
                caseId: this.caseData.CaseId,
                commentBody: this.newCommentBody.trim(),
            });

            this.showToast('Comment created successfully', 'success');
            this.handleCancelNew();
            await this.loadCaseComments();
        } catch (error) {
            this.showToast( error.body?.message || 'Error creating comment', 'error');
        } finally {
            this.isCreating = false;
        }
    }

    // Edit Comment Handlers
    handleEditComment(event) {
        const commentId = event.target.dataset.id;
        const comment = this.comments.find(c => c.Id === commentId);
        
        if (comment) {
            this.editingCommentId = commentId;
            this.editCommentBody = comment.CommentBody;
           
        }
    }

    handleCancelEdit() {
        this.editingCommentId = null;
        this.editCommentBody = '';
        
    }

    handleEditCommentBodyChange(event) {
        this.editCommentBody = event.target.value;
    }

   

    async handleSaveEdit() {
        if (!this.editCommentBody.trim()) {
            this.showToast('Comment body cannot be empty', 'error');
            return;
        }

        if (!this.editingCommentId) {
            this.showToast('No comment selected for editing', 'error');
            return;
        }

        try {
            await updateCaseComment({
                commentId: this.editingCommentId,
                commentBody: this.editCommentBody.trim(),
            });

            this.showToast('Comment updated successfully', 'success');
            this.handleCancelEdit();
            await this.loadCaseComments();
        } catch (error) {
            this.showToast( error.body?.message || 'Error updating comment', 'error');
        }
    }

   

    // Getters
    get hasComments() {
        return this.comments && this.comments.length > 0;
    }

    get hasCase() {
        return this.caseData && this.caseData.CaseId;
    }

    get caseTitle() {
        if (!this.hasCase) return 'No Case Associated';
        return `Case: ${this.caseData.Case?.CaseNumber || 'Unknown'} - ${this.caseData.Case?.Subject || 'No Subject'}`;
    }

    get commentsWithEditFlag() {
        return this.comments.map(comment => ({
            ...comment,
            isEditing: comment.Id === this.editingCommentId
        }));
    }

    get addCommentTitle() {
        return this.hasCase ? 'Add a new comment' : 'No case associated';
    }

    disconnectedCallback() {
    
    this.caseData='';
    this.comments='';
       
    }
        errorCallback(error, stack) {
            this.errorMessageCall =error;
            this.showToast('Error', this.errorMessageCall, 'error');
        }
}