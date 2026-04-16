/**
 * Created by jevgenisa on 16.09.2021.
 */

import { LightningElement,api } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class AccountEditForm extends LightningElement {
    @api recordId;

    onClose(){
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}