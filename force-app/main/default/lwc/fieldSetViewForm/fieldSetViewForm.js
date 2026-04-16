/**
 * Created by jevgenisa on 23.07.2021.
 */

import { LightningElement,api } from 'lwc';
import { FieldSetFormBase } from 'c/fieldSetFormBase';

export default class FieldSetViewForm extends FieldSetFormBase {

    @api
    readOnly=false;

    fieldChangeClick(){
        this.dispatchEvent(new CustomEvent('formedit'));
    }
}