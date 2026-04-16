import { LightningElement, api, track } from 'lwc';
import create_AI_Feedback from '@salesforce/apex/B2C_AI_TranslationLanguage.create_AI_Feedback';

export default class B2c_AI_Translation_Feedback extends LightningElement {


     @api messageId;
        @api recordId;
        @api translatedText;
        @api originalText;
        attribute1='';
        attribute2='';
        
        @track feedbackGiven = null; // 'up' or 'down'
        @track showCommentModal = false;
        @track comment = '';
        
        get thumbsUpVariant() {
            return this.feedbackGiven === 'up' ? 'brand' : 'border';
        }
        
        get thumbsDownVariant() {
            return this.feedbackGiven === 'down' ? 'brand' : 'border';
        }
        
        get isFeedbackGiven() {
            return this.feedbackGiven !== null;
        }
        
        handleThumbsUp() {
            if (this.feedbackGiven) return;
            this.feedbackGiven = 'up';
            this.saveFeedback('Thumbs Up', '');
        }
        
        handleThumbsDown() {
            if (this.feedbackGiven) return;
            this.feedbackGiven = 'down';
            this.showCommentModal = true;
        }
        
        handleCommentChange(event) {
            this.comment = event.target.value;
        }
        
        submitComment() {
            this.saveFeedback('Thumbs Down', this.comment);
            this.closeCommentModal();
        }
        
        skipComment() {
            this.saveFeedback('Thumbs Down', '');
            this.closeCommentModal();
        }
        
        closeCommentModal() {
            this.showCommentModal = false;
            this.comment = '';
        }
        
        saveFeedback(rating, comment) {
           this.createJsonFormat(rating);
            create_AI_Feedback({
                recId: this.recordId,
                component: 'Translation',
                feature: 'Quality Feedback',
                attribute1: this.attribute1,
                attribute2: this.attribute2,
                additional:comment
            })
            .then(() => {
                console.log('Feedback saved successfully');
                this.dispatchEvent(new CustomEvent('feedbacksubmitted', {
                    detail: {
                        messageId: this.messageId,
                        rating: rating,
                        comment: comment
                    }
                }));
            })
            .catch(error => {
                console.error('Error saving feedback:', error);
                this.feedbackGiven = null; // Reset on error
            });
        }
 createJsonFormat(rating){
  let jsonData = [];
 jsonData.push({
    field: "customer Message",
    oldValue: this.originalText?.substring(0, 255),
    newValue: this.translatedText?.substring(0, 255),
    isChanged:true
  });
if(jsonData.length>0){
  this.attribute1=JSON.stringify(jsonData);
}
else{
  this.attribute1='';
}
this.attribute2=rating;
 }
}