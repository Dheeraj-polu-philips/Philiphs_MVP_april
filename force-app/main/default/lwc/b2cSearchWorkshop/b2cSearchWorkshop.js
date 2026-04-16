/***************************************************************************************************************************
Name: b2cSearchWorkshop
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display workshop information on Case Page based on pincode & MAG code
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       19/02/2025     Initial Creation (US-3596849)
 
***************************************************************************************************************************/

import { LightningElement, track, api } from 'lwc';
import getPincodeMatcherRecs from '@salesforce/apex/B2C_AccountController.getPincodeMatcherRecs';
const COLUMNS = [
    { label: 'Workshop', fieldName: 'accountName' },
    { label: 'Phone', fieldName: 'phone' },
    { label: 'Geography', fieldName: 'claimName' },
    { label: 'Address', fieldName: 'billingAddress', wrapText: true },
];
export default class B2cSearchWorkshop extends LightningElement {

    @api recordId;
    @track data = [];
    @track columns = COLUMNS;
    @api pinCode;
    @api magCode;
    showPincodeError = false;
    showMagCodeError = false;
    showAttachCase = false;
    showNoRecordsError = false;
    showTable = false;
    accountId;
    mandatoryError;
    showSelectOne = false;
    @track activeSections = ['woInfo'];
    @track pincodeMatcherList;

    connectedCallback() {
        setTimeout(()=>{
            console.log('Running SearchWorkShop @ Connected callback');
            if(this.pinCode && this.magCode){
                this.getRecords(this.pinCode.trim(), this.magCode.trim());
            }
            else{
                this.showSelectOne = true;
            }
        },1000)
    }

    getRecords(pincode, magCode){
        getPincodeMatcherRecs({postalCode:pincode, magCode:magCode})
                .then((result) => {
                    this.pincodeMatcherList = result;
                    if (this.pincodeMatcherList && this.pincodeMatcherList.length > 0) {
                        this.showTable = true;
                        this.showNoRecordsError = false;
                        this.showSelectOne = false;
                        this.data = this.pincodeMatcherList.map(record => {
                            let address = (record.billingStreet && record.billingStreet !== 'null' ? record.billingStreet : '') +
                                          (record.billingCity && record.billingCity !== 'null' ? '\n' + record.billingCity : '') +
                                          (record.billingState && record.billingState !== 'null' ? ',' + record.billingState : '') +
                                          (record.billingPostalCode && record.billingPostalCode !== 'null' ? ' ' + record.billingPostalCode : '') +
                                          (record.billingCountry && record.billingCountry !== 'null' ? '\n' + record.billingCountry : '');
                            
                            return {
                                ...record,
                                billingAddress: address
                            };
                        });
                    }
                    else{
                        this.showNoRecordsError = true;
                        this.showTable = false;
                        this.showSelectOne = false;
                    }
                    
                    
                })
              .catch((error) => {
                console.log('error --> '+JSON.stringify(error));
                    this.error = error;
                    this.pincodeMatcherList = undefined;
              });
    }


}