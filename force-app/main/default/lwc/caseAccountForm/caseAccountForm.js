/**
 * Created by jevgenisa on 25.03.2021.
 */

import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import updateCaseWithAccountId from '@salesforce/apex/CaseAccountFormController.updateCaseWithAccountId';

export default class CaseAccountForm extends LightningElement {

    @api
    recordId;

    @api
    accountId;

    loaded;

    @wire(getRecord, { recordId: '$recordId', fields: ['Case.AccountId'] })
    wiredOptions({ error, data }) {
        if (data) {
            this.loaded=true;
            this.accountId = data.fields.AccountId.value;
        } else if (error) {
            console.log(error);
        }
    }

    onClose(event) {
        if (event.detail && event.detail.id) {
            updateCaseWithAccountId({accountId: event.detail.id, caseId: this.recordId})
                .then((result) => {
                    console.log(result);
                    this.accountId = event.detail.id;
                    this.contactId = result;
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: 'Account updated',
                            variant: 'success'
                        })
                    );
                })
                .catch(error => {
                    this.loaded = true;
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error updating record',
                            message: error.body.message,
                            variant: 'error'
                        })
                    );
                });
        }
    }
}