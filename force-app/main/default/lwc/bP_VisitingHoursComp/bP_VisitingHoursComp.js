import { LightningElement, wire, api, track } from 'lwc';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import userId from '@salesforce/user/Id';
import VisitingHoursUpdateSuccessMsg from '@salesforce/label/c.BP_VisitingHoursUpdateSuccessMsg';
import vButtonName from '@salesforce/label/c.BP_VisitingHoursButtonName';
import getVisitingValues from '@salesforce/apex/BP_VisitingHoursService.getVisitingValues';
import upsertVisitHours from '@salesforce/apex/BP_VisitingHoursService.upsertVisitHours';
import getUpdatedVisitingHours from '@salesforce/apex/BP_VisitingHoursService.getUpdatedVisitingHours';
import PROFILE_NAME_FIELD from '@salesforce/schema/User.Profile.Name';
import USER_OHC_MARKET from '@salesforce/schema/User.BP_Market__c';
import readOnlyProfile from '@salesforce/label/c.BP_ReadOnly_Profiles';
import { refreshApex } from '@salesforce/apex';

export default class BP_VisitingHoursComp extends LightningElement {
    @api recordId;
    @api objectApiName;
    @track hours = [];
    @track mapDaysHours = [];
    @track selectedDayTimes = [];
    @track visitingHoursButtonName = vButtonName;
    @track isLoaded = false;
    @track showVisitingHours = false;
    isReadOnlyuser = true;
    wiredVisitingHours;
    @wire(getVisitingValues, { recordId: "$recordId", objectApiName: "$objectApiName", userId: userId })
    daysHours(value) {
        this.isLoaded = true;
        this.wiredVisitingHours = value;
        const { data, error } = value;
        if (error) {
            this.isLoaded = false;
            let message = "Unknown error";
            if (Array.isArray(error.body)) {
                message = error.body.map((e) => e.message).join(", ");
            } else if (typeof error.body.message === "string") {
                message = error.body.message;
            }
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Error loading in Visiting Hours",
                    message,
                    variant: "error",
                }),
            );
        } else if (data) {
            console.log(JSON.stringify(data));
            let hoursData = JSON.parse(JSON.stringify(data.weekLabels));
            hoursData.unshift('');
            this.weekLabels= hoursData;
            this.mapDaysHours = data.DaysHours;
            this.selectedDayTimes = data.selectedDayTimes;            
            this.isLoaded = false;    
            this.showVisitingHours = true;                    
        } else if (data === null){
            this.isLoaded = false;
        }
    }
    @wire(getRecord, { recordId: userId, fields:[PROFILE_NAME_FIELD, USER_OHC_MARKET]})
    currentUserinfo({ error, data }){
        if (data) {
            let currUserProfileName = getFieldValue(data,PROFILE_NAME_FIELD);
            let currUserOHCMarket = getFieldValue(data,USER_OHC_MARKET);
            if(!readOnlyProfile.includes(currUserProfileName) && !(currUserOHCMarket == 'NAM' && currUserProfileName == 'BP Support Agent')){
                this.isReadOnlyuser = false;
            }
            //this.isReadOnlyuser = readOnlyProfile.includes(currUserProfileName);           
        }
    }
    handleChange(event) {        
        console.log(event.target.name);
        if (event.target.checked) {
            let selectedDayTimesTemp = JSON.parse(JSON.stringify(this.selectedDayTimes));
            selectedDayTimesTemp.push(event.target.name);
            this.selectedDayTimes = selectedDayTimesTemp;
            console.log('after select *******' +JSON.stringify(this.selectedDayTimes));
        } else {
            let selectedDayTimesTemp = JSON.parse(JSON.stringify(this.selectedDayTimes));
            this.selectedDayTimes = selectedDayTimesTemp.filter(item => (item != event.target.name));
            console.log('after unselect *******' +JSON.stringify(this.selectedDayTimes));
        }
        
        this.isLoaded = true;        
        let isdayselected =event.target.checked;    
        let selectedday = event.target.name;                      
        let selectedDayTimesTemp = JSON.parse(JSON.stringify(this.selectedDayTimes));
        let selectedSlots = selectedDayTimesTemp.join(';');               
        getUpdatedVisitingHours({
            selectedDay: selectedday,
            isDaySelected: isdayselected,
            slots:selectedSlots,
            objectApiName:this.objectApiName
        }).then(data=>{            
            console.log(JSON.stringify(data));
            let hoursData = JSON.parse(JSON.stringify(data.weekLabels));
            hoursData.unshift('');            
            this.weekLabels= hoursData;
            this.mapDaysHours = data.DaysHours;
            this.selectedDayTimes = data.selectedDayTimes;            
            this.isLoaded = false;            
        }).catch(error=>{
            this.isLoaded = false;            
            let message = "Unknown error";
            if (Array.isArray(error.body)) {
                message = error.body.map((e) => e.message).join(", ");
            } else if (typeof error.body.message === "string") {
                message = error.body.message;
            }
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Error loading in Visiting Hours",
                    message,
                    variant: "error",
                }),
            );            
        })            
    }

    handleDaySelectChange(event){
        console.log(event.target.name);
        let isdayselected =event.target.checked;        
        this.isLoaded = true;                
        let selectedday = event.target.name;                       
        let selectedDayTimesTemp = JSON.parse(JSON.stringify(this.selectedDayTimes));
        let selectedSlots = selectedDayTimesTemp.join(';');       
        getUpdatedVisitingHours({
            selectedDay: selectedday,
            isDaySelected: isdayselected,
            slots:selectedSlots,
            objectApiName:this.objectApiName
        }).then(data=>{            
            console.log(JSON.stringify(data));
            let hoursData = JSON.parse(JSON.stringify(data.weekLabels));
            hoursData.unshift('');            
            this.weekLabels= hoursData;
            this.mapDaysHours = data.DaysHours;
            this.selectedDayTimes = data.selectedDayTimes;            
            this.isLoaded = false;            
        }).catch(error=>{
            this.isLoaded = false;            
            let message = "Unknown error";
            if (Array.isArray(error.body)) {
                message = error.body.map((e) => e.message).join(", ");
            } else if (typeof error.body.message === "string") {
                message = error.body.message;
            }
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Error loading in Visiting Hours",
                    message,
                    variant: "error",
                }),
            );            
        })        
    }

    async handleHoursUpdate() {
        this.isLoaded = true;
        let selectedDayTimesTemp = JSON.parse(JSON.stringify(this.selectedDayTimes));
        let selectedSlots = selectedDayTimesTemp.join(';');
        console.log('******selectedSlots' + selectedSlots);
        const result = await upsertVisitHours({
            recordId: this.recordId,
            slots: selectedSlots,
            objectApiName:this.objectApiName
        });
        console.log('Method result: ' + result);
        this.isLoaded = false;
        if (result == 'success' ) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Success",
                    message: VisitingHoursUpdateSuccessMsg,
                    variant: "success"
                })
            );    
        } else {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Error",
                    message: result,
                    variant: "error"
                })
            );
        }        
        this.updateRecordView();
    }
    updateRecordView() {
        setTimeout(() => {
            //eval("$A.get('e.force:refreshView').fire();");
            return refreshApex(this.wiredVisitingHours);
        }, 1000);
    }
}