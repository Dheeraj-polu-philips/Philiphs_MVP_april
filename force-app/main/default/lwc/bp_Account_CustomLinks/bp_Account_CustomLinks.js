import { LightningElement, api,wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getRecord } from "lightning/uiRecordApi";

export default class Bp_Account_CustomLinks extends NavigationMixin(LightningElement) {
    @api recordId;
    parentId;
    
    @api open;
    @api label;

    get sectionClass() {
        return this.open ? 'slds-section slds-is-open' : 'slds-section';
    }

    connectedCallback() {
        if (typeof this.open === 'undefined') this.open = true;
    }

    handleClick() {
        this.open = !this.open;
    }

    // get the AccountId for the current record
        @wire(getRecord, { recordId: "$recordId", fields: 'Account.ParentId' })
        wiredRecord({ error, data }) {
            if (data) {
                this.parentId = data.fields.ParentId.value;
            } else if (error) {
                console.log(JSON.stringify(error));
            }
        }
    

    openLink1() {
        this[NavigationMixin.GenerateUrl]({
            type: "standard__recordPage",
            attributes: {
                recordId: '00O5I000001vSGkUAM',
                objectApiName: 'Report',
                actionName: 'view'
            },state:{
                fv0:this.recordId
            }
        }).then(url => {
            window.open(url, "_blank");
        });
    }
    openLink2() {
        this[NavigationMixin.GenerateUrl]({
            type: "standard__recordPage",
            attributes: {
                recordId: '00O5I000001vSGyUAM',
                objectApiName: 'Report',
                actionName: 'view'
            },state:{
                fv0:this.recordId
            }
        }).then(url => {
            window.open(url, "_blank");
        });

    }

    openLink3() {
        let parentId;
        let recordId;

        recordId=this.recordId;
        if(this.parentId != '' && this.parentId != null){
            parentId=this.parentId;   
        }else{
            parentId = this.recordId;            
        }
        this[NavigationMixin.GenerateUrl]({
            type: "standard__recordPage",
            attributes: {
                recordId: '00O5I000001vSGvUAM',
                objectApiName: 'Report',
                actionName: 'view'
            },state:{
                fv0:parentId,
                fv1:recordId
            }
        }).then(url => {
            window.open(url, "_blank");
        });
    }
}