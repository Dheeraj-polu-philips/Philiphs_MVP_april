/***************************************************************************************************************************
Name: B2c_MessagingDashboard_Countrywise
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display messaging session object data based on channels
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       25/01/2025      Initial Creation (US-3557426)
 
***************************************************************************************************************************/

import { LightningElement, track, wire } from 'lwc';
import getCountries from '@salesforce/apex/B2C_OmniSLADashboardServer_VT.getCountries';
import getMesDashboardRec from '@salesforce/apex/B2C_MessagingDashboard.getMesDashboardRec';

export default class B2c_MessagingDashboard extends LightningElement {

    @track countryOptions = [];
    @track selectedCountry = 'GB';
    @track mdtRec ={};
    @track firstRowCollection = [];
    @track secondRowCollection = [];
    showFirstRow = false;
    showSecondRow = false;


    @wire(getCountries)
    wiredCountryCodes({ error, data }) {
        if (data) {
            this.countryOptions = data.map(code => {
                return { label: code, value: code };
            });
            this.fetchMdtRec(this.selectedCountry);
            console.log('channel Type main---> '+this.channelType);

        } else if (error) {
            console.error('Error fetching country codes:', JSON.stringify(error));
        }
    }

    handleCountryChange(event) {
        this.selectedCountry = event.detail.value;
        this.mdtRec ={};
        this.firstRowCollection = [];
        this.secondRowCollection = [];
        this.showFirstRow = false;
        this.showSecondRow = false;
        this.fetchMdtRec(this.selectedCountry);
    }

    fetchMdtRec(country){
        getMesDashboardRec({countryCode:country})
        .then(result=>{
            this.mdtRec = result;
            if(this.mdtRec !== null){
                if(this.mdtRec.length <=3){
                    this.showFirstRow = true;
                    this.firstRowCollection = this.mdtRec;
                }
                else{
                    this.showSecondRow = true;
                    this.secondRowCollection = this.mdtRec.slice(3);
                }
               
                
            }
        })
        .catch(error=>{
            console.log('error --> '+JSON.stringify(error));
        })
    }
}