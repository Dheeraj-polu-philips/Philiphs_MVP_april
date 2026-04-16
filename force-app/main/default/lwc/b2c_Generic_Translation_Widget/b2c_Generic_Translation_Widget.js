import { LightningElement,api } from 'lwc';
import getLanguages from '@salesforce/apex/B2C_AI_TranslationLanguage.getLanguages';
import getAPILanguageCode from '@salesforce/apex/B2C_AI_TranslationLanguage.getAPILanguageCode';
import languageTranslate from '@salesforce/apex/B2C_AI_TranslationLanguage.languageTranslate';
import getErrorMetadata from '@salesforce/apex/B2C_AI_TranslationLanguage.getErrorMetadata';
import sourceLength from '@salesforce/label/c.B2C_SourceLanguage';
import noteText from '@salesforce/label/c.B2C_Note';
import genericName from '@salesforce/label/c.B2C_GenericName';
import copyText from '@salesforce/label/c.B2C_Copy';
import translatedText from '@salesforce/label/c.B2C_Translated_Message';
import sourceLangError from '@salesforce/label/c.B2C_SourceLanguageError';
import destError from '@salesforce/label/c.B2C_DestinationLanguageError';
import errorMsg from '@salesforce/label/c.B2C_Translate_Error';
import mandatoryText from '@salesforce/label/c.B2C_Text_Mandatory';
import transText from '@salesforce/label/c.B2C_Translate_Message';
import select_lang from '@salesforce/label/c.B2C_SelectLanguage';
import dest_lang from '@salesforce/label/c.B2C_DestinationLanguage';
import source_lang from '@salesforce/label/c.B2C_Source_Language';
import showMsg from '@salesforce/label/c.B2C_showMessage';
import hasCustomPerm from '@salesforce/customPermission/B2C_View_Translation_Tab';  
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class B2c_Generic_Translation_Widget extends LightningElement {
    @api recordId;
    selectlang=select_lang;
    showMessage=showMsg;
    sourceLang=source_lang;
    destLang=dest_lang;
    hasPermission=hasCustomPerm;
    optionsNew;
    ChatConfig;
    sourceLanguage='';
    destLanguage='';
    inputText='';
    outputText='';
    errorMessage = '';
    errorSafety='';
    errorDesc = '';
    sendButtonDisabled=false;
    CopyDisabled=false;
    isLoading = false;
    issourceError=false;
    issafetyError=false;
    safetyError='';
    sourceError='';
    issourceSuccess=false;
    sourceSuccess='';
    maxLength=sourceLength;
    Name=genericName;
    note=noteText;
    messageText=transText;
    safetyMessage = '';
    namedCredential = 'Chat_Translation';
    identifiedLanguage = '';
 
 connectedCallback(){
         this.ChatConfig = {
            "sourceLocale": "", 
            "targetLocale": "",
            "author": "user",
            "sentenceToTranslate": "",
            "mode": "Medium",
            "numberOfMessages": 0,
            "streaming": false,
            "sessionContext": ""
        };
       
       this.fetchLanguages();
       this.outputText=translatedText;
       this.CopyDisabled=true;
    }
  
   fetchLanguages() {
      getLanguages()
        .then((data) => {
            // Populate the combobox options
            this.optionsNew = data.map((language) => ({
                label: language.B2C_Language__c,
                value: language.B2C_language_code__c
            }));
             this.optionsNew.sort((a, b) => a.label.localeCompare(b.label));
        })
        .catch((error) => {
            // Handle errors when fetching languages
            console.error('Error fetching languages:', error);
        });

}




    handleSourceChange(event) {
        this.sourceLanguage = event.detail.value;
         this.issourceSuccess=false;
        this.sourceSuccess='';
        if(this.sourceLanguage){
           this.sendButtonDisabled=false;
        }
        getAPILanguageCode({languageCode: this.sourceLanguage})
        .then(result => {
            this.ChatConfig.sourceLocale=result;
        })
        .catch((error) => {
            // Handle errors when fetching languages
            console.error('Error fetching language code', error);
        });
    }
 
    handleDestChange(event) {
        this.destLanguage = event.detail.value;
        this.issourceSuccess=false;
        this.sourceSuccess='';
        if(this.destLanguage){
           this.sendButtonDisabled=false;
        }
        // Find the corresponding language code in optionsNew
    getAPILanguageCode({languageCode: this.destLanguage})
        .then(result => {
         this.ChatConfig.targetLocale=result;
         this.agentCode=result.split('-')[0];
        })
        .catch((error) => {
            // Handle errors when fetching languages
            console.error('Error fetching language code', error);
        });
    }

    handleInputChange(event) {
        this.inputText = event.target.value;
        this.issourceSuccess=false;
        this.sourceSuccess='';
     if(this.inputText){
            this.sendButtonDisabled=false;
            this.CopyDisabled=false;
            
        }
     if(this.inputText && this.outputText==translatedText){
             this.CopyDisabled=true;
             this.sendButtonDisabled=false;
        }
     
    if(this.inputText==''){
            this.outputText=translatedText;
            this.CopyDisabled=true;
        }
       
    } 

translateText() {
    this.fetchErrorMessage();    
    this.sendButtonDisabled=true;
  if(!this.sourceLanguage){ 
        this.sendButtonDisabled=true;
        this.issourceError=true;
        this.sourceError=sourceLangError;      
        return;
    }
    else if(!this.destLanguage){ 
        this.sendButtonDisabled=true;
        this.issourceError=true;
        this.sourceError=destError;
        return;
    }
    else if(!this.inputText){
        this.sendButtonDisabled=true;
        this.issourceError=true;
        this.sourceError=mandatoryText;

        return;
    }

    if(this.sourceLanguage==this.destLanguage){ 
        this.sendButtonDisabled=true;
        this.issourceError=true;
        this.sourceError=errorMsg;
        return;
    }
 
    if(this.inputText.length>0){
      this.ChatConfig.sentenceToTranslate=this.inputText;
      this.isLoading = true; 
        languageTranslate({requestBody:JSON.stringify(this.ChatConfig),namedCredential: this.namedCredential})
          .then(result => {
            console.log('result from languagetranslate'+result);
            let message = JSON.parse(result);
            this.outputText=message.translatedText.translation;
            if(this.outputText.length>0){
                this.sendButtonDisabled=false;
                this.CopyDisabled=false;
            }

            let msgIssues = message.translatedText.issues;
                if (msgIssues && msgIssues.length > 0) {
                msgIssues.forEach(issue=>{
                this.errorMessage = this.errorMap[issue.issueCode];
               if(this.errorMessage)
                {
                this.sourceError=this.errorMessage ;
                this.issourceError=true;
                }
                
            }); 
            } else {
                
                 this.issourceError=false;
            }  
              // Check for safety words in the response
            if (message.translatedText.safetyWords && message.translatedText.safetyWords.length > 0) {
                
                   this.errorSafety = this.errorMap['Safety'];
                 
                // Extract safetyWordSourceLocale values and join them
                this.safetyMessage = message.translatedText.safetyWords
                    .map(word => {
                        return word.safetyWordTargetLocale;
                    })
                    .join(', ');
                 // Add a system message for the safety alert
                 if(this.errorSafety){
                this.safetyError=this.errorSafety+this.safetyMessage;
                this.issafetyError=true;
                 }
                            
            } else {
                //no safety error
                this.issafetyError=false;
            }
             

        })
        .catch(error=>{
           
            this.sourceError='Transalation issue :Error in Translation';
            this.issourceError=true;
            
            console.error(JSON.stringify(error));
        })
        
        .finally(() => {
                this.isLoading = false; // Hide spinner
            });

    }
       
    }
copyToClipboard() {
    const text = this.outputText || '';
    if (!text || text === translatedText) {
        this.CopyDisabled = true;
        return;
    }

    // Prefer Clipboard API
    if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text)
            .then(() => {
                this.issourceSuccess = true;
                this.sourceSuccess = copyText;
            })
            .catch(() => {
                // Fallback to selecting the destination textarea
                this.copyUsingFallback(text);
            });
    } else {
        this.copyUsingFallback(text);
    }
}

copyUsingFallback(text) {
    try {
        // Try selecting the readonly destination textarea and copy
        const dest = this.template.querySelector('#destinationText');
        if (dest) {
            dest.focus();
            dest.select(); // select its content
            const ok = document.execCommand('copy');
            if (ok) {
                this.issourceSuccess = true;
                this.sourceSuccess = copyText;
                return;
            }
        }

        // Hidden textarea fallback
        const ta = document.createElement('textarea');
        ta.value = text;
        ta.setAttribute('readonly', '');
        ta.style.position = 'fixed';
        ta.style.top = '0';
        ta.style.left = '0';
        ta.style.width = '1px';
        ta.style.height = '1px';
        ta.style.padding = '0';
        ta.style.border = 'none';
        ta.style.outline = 'none';
        ta.style.boxShadow = 'none';
        ta.style.background = 'transparent';

        document.body.appendChild(ta);
        ta.focus();
        ta.select();

        const ok2 = document.execCommand('copy');
        document.body.removeChild(ta);

        if (ok2) {
            this.issourceSuccess = true;
            this.sourceSuccess = copyText;
        } else {
            this.showToast('Error', 'Copy failed', 'error');
        }
    } catch (e) {
        console.error('Copy fallback error:', e);
        this.showToast('Error', 'Copy failed', 'error');
    }
}

 

fetchErrorMessage(){
    getErrorMetadata({agentLanguage : this.agentCode})
    .then(result =>{
        this.errorMap = result;
    }).
    catch(error => {
        console.error('Error in fetchErrorMessage:', error);
    });
}

errorCallback(error, stack) {
    // Log the error and stack trace for debugging
    console.error('Component error:', error);
    // Reset component to a safe state
    this.errorMessageCall = 'Something went wrong. Please refresh the page.';
    this.showToast('Error', this.errorMessageCall, 'error');
    
}
 showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: 'dismissable'
        });
        this.dispatchEvent(event);
    }
}