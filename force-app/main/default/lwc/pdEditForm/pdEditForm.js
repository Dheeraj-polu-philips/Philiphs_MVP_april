/**
 * Created by jevgenisa on 22.07.2021.
 */

import { LightningElement, wire, track, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getConnection from '@salesforce/apex/AuraPdController.getConnection';

export default class PdEditForm extends LightningElement {

    @api
    defaultFields;

    @api
    objectApiName;

    @api
    recordId;

    onClose(event){
        this.dispatchEvent(new CustomEvent('close', { detail: event.detail }));
    }

    onSubmit(event){
        const fields =event.detail.fields;
        const form =event.detail.form;
        getConnection({recordId: this.recordId, sObjectType: this.objectApiName})
        .then(con=> this.synchronizeToBackend(con, fields))
        .then(fields=>form.submit(fields))
        .catch(error=>{
                 this.template.querySelector('c-field-set-form').cancelSubmission();
                 this.dispatchEvent(
                     new ShowToastEvent({
                             title: 'Error',
                             message: error,
                             variant: "error"
                         }));
             });

    }

    async synchronizeToBackend(con, fields){
        const dto = this.mapSchema(fields, con.externalId);
        fields["Changed_from_PD_form__c"]= true;
        if (!con.externalId)
            fields["PDLocalId__c"]= await this.sendCreateRequest(dto, con);
        else
            await this.sendUpdateRequest(dto, con);
        return fields;
    }

    mapSchema(fields, externalId){
        const dto= {};
        if (this.objectApiName==="Account"){
            if(externalId)
                dto._id=externalId;
            Object.keys(this.accountFieldsMap).forEach(
                k=>{
                    if(fields.hasOwnProperty(k))
                        dto[this.accountFieldsMap[k]]=fields[k];
                }
            );
        }
        return dto;
    }

    accountFieldsMap={
        "FirstName": "FirstName",
        "LastName": "LastName",
        "PersonEmail": "Email",
        "Phone": "Phone"

    };

    async sendUpdateRequest(obj, connection){
        return await this.sendRequest('PATCH', obj, connection);
    }

    async sendCreateRequest(obj, connection){
        return await this.sendRequest('POST', obj, connection);
    }

    async sendRequest(method, obj, connection){
        let id = null;

        const headers = {"authtoken":connection.token,
                     "Content-Type": "application/json; charset=utf-8"
                      };

        await fetch(connection.endpoint, {
            referrerPolicy:"origin-when-cross-origin",
            method: method,
            mode: 'cors',
            headers: headers,
            body: JSON.stringify(obj)
            })
            .then(response => response.text())
              .then(text => {
                try {
                    const data = JSON.parse(text);
                    id=""+data._id;
                } catch(err) {
                   id=null;
                }
              });

            return id;
        }
}