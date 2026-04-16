import { LightningElement, api, wire,track } from 'lwc';
import getSurveyData from '@salesforce/apex/BP_SurveyController.getSurveyData';
import survey1Id from '@salesforce/label/c.BP_CustomerSure_Survey1_Id';
import survey2Id from '@salesforce/label/c.BP_CustomerSure_Survey2_Id';
import lnlSurvey1Id from '@salesforce/label/c.BP_CustomerSure_L_L_Survey1_Id';
import lnlSurvey1Label from '@salesforce/label/c.BP_Customer_Sure_Lunch_N_Learn_Survey1_Name';

export default class Bp_accountSurveyForm extends LightningElement {
    @api recordId; // Account ID
    @api surveyId; //Survey Id
    @api surveyRecId //survey record Id
    @track showSurvey1=false;
    @track showSurvey2=false;
    @track showLnLSurvey1=false;

    @track survey;
    @track showLoading=true;
    npsScore;
    isNpsBlank;

    label={
            lnlSurvey1Label
          };


    @api startNumber=0;
    @api endNumber=10;
    @api endNumber1=100;

    connectedCallback(){
        this.getSurveyData();
        console.log('connectedCallback--->');
    }

    get progressStyle() {
        if(this.survey.BP_NPS_Score__c < 3){
            return `width:${this.npsScore}%;background:red`
         }else if(this.survey.BP_NPS_Score__c > 3 && this.survey.BP_NPS_Score__c < 7){
            return `width:${this.npsScore}%;background:yellow`
        }else if(this.survey.BP_NPS_Score__c > 7){
            return `width:${this.npsScore}%;background:green`
        }   
    }

    get showNpsScore(){
        if(this.survey.BP_NPS_Score__c = 0){
            return `margin-left:${this.npsScore}%;`
        }else if(this.survey.BP_NPS_Score__c > 0 && this.survey.BP_NPS_Score__c < 3){
            return `margin-left:${this.npsScore}%;`
         }else if(this.survey.BP_NPS_Score__c > 3 && this.survey.BP_NPS_Score__c < 7){
            return `margin-left:${this.npsScore}%;`
        }else if(this.survey.BP_NPS_Score__c > 7){
            return `margin-left:${this.npsScore}%;`
        }
    }

    get csat1(){
        if(this.survey.BP_CSAT_Score__c == 'Very dissatisfied'){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;`
        }
    }

    get csat2(){
        if(this.survey.BP_CSAT_Score__c == 'Fairly dissatisfied'){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }
    get csat3(){
        if(this.survey.BP_CSAT_Score__c == 'Neither satisfied nor dissatisfied'){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }
    get csat4(){
        if(this.survey.BP_CSAT_Score__c == 'Fairly satisfied'){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }
    get csat5(){
        if(this.survey.BP_CSAT_Score__c == 'Very satisfied'){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }

    get nps0(){
        if(this.npsScore == 0){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }
    get nps1(){
        if(this.npsScore == 1){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }
    get nps2(){
        if(this.npsScore == 2){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }
    get nps3(){
        if(this.npsScore == 3){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }
    get nps4(){
        if(this.npsScore == 4){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }get nps5(){
        if(this.npsScore == 5){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }get nps6(){
        if(this.npsScore == 6){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }get nps7(){
        if(this.npsScore == 7){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }get nps8(){
        if(this.npsScore == 8){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }get nps9(){
        if(this.npsScore == 9){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }get nps10(){
        if(this.npsScore == 10){
            return `padding:5px;margin:5px;background:lightgreen`
        }else{
            return `padding:5px;margin:5px;`
        }
    }

    getSurveyData(){
        getSurveyData({accountId: this.recordId, surveyId: this.surveyId, surveyRecId: this.surveyRecId})
        .then(result => {
            this.survey = result;
            let nps = this.survey.BP_NPS_Score__c;
            let csat = this.survey.BP_CSAT_Score__c;
            console.log('csat-->'+csat);
            if( isNaN(nps)){
                this.isNpsBlank=true;
            }else{
                this.npsScore = nps;
                this.isNpsBlank=false;
            }
            
            if(this.surveyId == survey1Id){
                this.showSurvey1 = true;
            }
            if(this.surveyId == survey2Id){
                this.showSurvey2 = true;
            }
            if(this.surveyId == lnlSurvey1Id){
                this.showLnLSurvey1 = true;
            }
            window.setTimeout(() => { this.showLoading = false;}, 3000);

        }).catch(error => {
            this.survey = undefined;
            console.error('Error fetching survey data:', error);
            window.setTimeout(() => { this.showLoading = false;}, 3000);
        });
    }
}