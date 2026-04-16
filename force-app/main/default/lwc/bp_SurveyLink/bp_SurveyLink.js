import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getAllSurvey from '@salesforce/apex/BP_SurveyController.getAllSurvey';
import survey1Id from '@salesforce/label/c.BP_CustomerSure_Survey1_Id';
import survey2Id from '@salesforce/label/c.BP_CustomerSure_Survey2_Id';
import lnlSurvey1Id from '@salesforce/label/c.BP_CustomerSure_L_L_Survey1_Id';
import lnlSurvey1_CanadaId from '@salesforce/label/c.BP_CustomerSure_L_L_Survey1_Canada_Id';
import lnlSurvey1Label from '@salesforce/label/c.BP_Customer_Sure_Lunch_N_Learn_Survey1_Name';

import getAllSignUpData from '@salesforce/apex/BP_SurveyController.getAllSignUpData';
import lnlSignUpLabel from '@salesforce/label/c.BP_CustomerSure_Lunch_Learn_SignUp_Name';

export default class Bp_SurveyLink extends NavigationMixin(LightningElement) {
    @api recordId;
    @track surveys;
    @track isSurveyExist;
    @track showSurvey1 = false;
    @track showSurvey2 = false;
    @track showLnLSurvey1 = false;

    @track lnl_1st_Surveys = [];
    lnLSurveyEle;
    surveyRecId;

    @track signUpRec;
    @track isLnLExist;
    sampleRecId;
    
    label={
            lnlSurvey1Label,
            lnlSignUpLabel
        };

        
    @wire(getAllSurvey, { accountId: '$recordId'})
    wiredSurvey({ error, data }) {
        if (data) {
            this.processData(data);
            if(this.surveys.length > 0){
                this.isSurveyExist = true;
            }else{
                this.isSurveyExist = false;
            }
        } else if (error) {
            console.error('Error fetching survey data:', error);
        }
    } 

    

    processData(dataToProcess){
        let lnl_Survey1 = [];
        let reformedData = dataToProcess.map(element => {
            if(element.BP_Survey_Id__c == survey1Id){
                this.showSurvey1 = true;
            }else if(element.BP_Survey_Id__c == survey2Id){
                this.showSurvey2 = true;
            }else if(element.BP_Survey_Id__c == lnlSurvey1Id || element.BP_Survey_Id__c == lnlSurvey1_CanadaId){
                this.showLnLSurvey1 = true;
                let ele = {
                    "Id": element.Id,
                    "BP_Account__c": element.BP_Account__c,
                    "suveyName": element.BP_ContactName__c+' - '+ this.label.lnlSurvey1Label,
                    "BP_Survey_Id__c": element.BP_Survey_Id__c
                    };
                lnl_Survey1.push(ele);
            }
        });
        this.surveys =  reformedData;
        this.lnl_1st_Surveys = [...lnl_Survey1];
        if(!this.showSurvey1 && !this.showSurvey2 && !this.showLnLSurvey1){
            this.isSurveyExist = false;
        }
    }

     openSurvey1() {
        let compDefinition = {
            componentDef: "c:bp_accountSurveyForm",
            attributes: {
                recordId: this.recordId,
                surveyId: survey1Id,
                surveyRecId: ''
            }
        };
        // Base64 encode the compDefinition JS object
        let encodedCompDef = btoa(JSON.stringify(compDefinition));
        this[NavigationMixin.GenerateUrl]({
            type: 'standard__webPage',
            attributes: {
                url: '/one/one.app#' + encodedCompDef
            }
        }).then(url => {
            window.open(url, "_blank");
        });
    }
    
    openSurvey2() {
        let compDefinition = {
            componentDef: "c:bp_accountSurveyForm",
            attributes: {
                recordId: this.recordId,
                surveyId: survey2Id,
                surveyRecId: ''
            }
        };
        // Base64 encode the compDefinition JS object
        let encodedCompDef = btoa(JSON.stringify(compDefinition));
        this[NavigationMixin.GenerateUrl]({
            type: 'standard__webPage',
            attributes: {
                url: '/one/one.app#' + encodedCompDef
            }
        }).then(url => {
            window.open(url, "_blank");
        });
    }

    openLnLSurvey1(event){
        this.surveyRecId = event.target.dataset.id;
        let compDefinition = {
            componentDef: "c:bp_accountSurveyForm",
            attributes: {
                recordId: this.recordId,
                surveyId: lnlSurvey1Id,
                surveyRecId: this.surveyRecId
            }
        };
        // Base64 encode the compDefinition JS object
        let encodedCompDef = btoa(JSON.stringify(compDefinition));
        this[NavigationMixin.GenerateUrl]({
            type: 'standard__webPage',
            attributes: {
                url: '/one/one.app#' + encodedCompDef
            }
        }).then(url => {
            window.open(url, "_blank");
        });
    }


    //Get all Lunch & Learn Sign Up data
    @wire(getAllSignUpData, { accountId: '$recordId'})
    wiredSample({ error, data }) {
        if (data) {
            this.processSignUpData(data);
            
                if(this.signUpRec.length > 0){
                    this.isLnLExist = true;
                   
                }else{
                    this.isLnLExist = false;
                }
        } else if (error) {
            console.error('Error fetching survey data:', error);
            this.isLnLExist = false;
        }
    }

    processSignUpData(dataToProc){
        let lnl_SignUp = [];
        let reformedData = dataToProc.map(element => {
        let ele = {
                "Id": element.Id,
                "BP_AccountDetail__c": element.BP_AccountDetail__c,
                "name": element.BP_FirstName__c+ ' ' +element.BP_LastName__c+ ' - '+ this.label.lnlSignUpLabel,
                "BP_Survey__c": element.BP_Survey__c
                };
                lnl_SignUp.push(ele);
            
        });
        this.signUpRec =  reformedData;
        this.lnl_SignUps = [...lnl_SignUp];        
    }

    openLnLSignUp(event){
        this.sampleRecId = event.target.dataset.id;
        let compDefinition = {
            componentDef: "c:bp_lnlSignUpForm",
            attributes: {
                recordId: this.recordId,
                sampleRecId: this.sampleRecId
            }
        };
        // Base64 encode the compDefinition JS object
        let encodedCompDef = btoa(JSON.stringify(compDefinition));
        this[NavigationMixin.GenerateUrl]({
            type: 'standard__webPage',
            attributes: {
                url: '/one/one.app#' + encodedCompDef
            }
        }).then(url => {
            window.open(url, "_blank");
        });
    }
}