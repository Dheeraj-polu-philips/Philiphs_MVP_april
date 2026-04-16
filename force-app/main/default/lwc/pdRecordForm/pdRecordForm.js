/**
 * Created by jevgenisa on 23.07.2021.
 */

import { LightningElement, api } from 'lwc';

export default class PdRecordForm extends LightningElement {
    @api
    recordId;

    showEditForm=false;

    @api
    objectApiName;

    edit(event){
        this.showEditForm=true;
    }

    close(event){
        this.showEditForm=false;
    }
}