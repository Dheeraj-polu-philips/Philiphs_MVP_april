import { LightningElement, api, track } from 'lwc';

export default class CustomTextInput extends LightningElement {
    @api label = 'Input';
    @api value = '';
    @api required = false;
    @api errorMessageToShow = '';

    renderedCallback(){
        const inputElem = this.template.querySelector('lightning-input');
        if (this.required && !this.value) {
            inputElem.setCustomValidity(this.errorMessageToShow);
            inputElem.reportValidity();

            // Notify the flow about the change
            const valueChangedEvent = new CustomEvent('valuechange', {
                detail: { value: this.value, isvalid: inputElem.checkValidity() }
            });
            this.dispatchEvent(valueChangedEvent);
        }
        else {
            inputElem.setCustomValidity('');
        }
    }

    handleChange(event) {
        this.value = event.target.value;

        const inputElem = this.template.querySelector('lightning-input');

        // simple required validation
        if (this.required && !this.value) {
            inputElem.setCustomValidity(this.errorMessageToShow);
        }
        else {
            inputElem.setCustomValidity('');
        }
        
        inputElem.reportValidity();

        // Notify the flow about the change
        const valueChangedEvent = new CustomEvent('valuechange', {
            detail: { value: this.value, isvalid: inputElem.checkValidity() }
        });
        this.dispatchEvent(valueChangedEvent);
    }

}