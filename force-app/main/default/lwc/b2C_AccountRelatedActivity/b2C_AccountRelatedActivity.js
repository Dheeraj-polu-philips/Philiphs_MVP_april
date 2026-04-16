import { LightningElement, api,wire, track } from 'lwc';
import getAccountCaseDetails from '@salesforce/apex/B2C_AccountCaseController.getAccountCaseDetails';
import { NavigationMixin } from 'lightning/navigation';

export default class B2C_AccountRelatedActivity extends NavigationMixin(LightningElement) {
    @api recordId;
    accountCaseDetails = [];
    @track taskList = []; 
    @track columns = [
        { label: 'Type', fieldName: 'taskType', type: 'text' },
        { label: 'Activity Type Date', fieldName: 'activityDate', type: 'text' },
        {
            label: 'Case Number',
            fieldName: 'caseUrl',
            type: 'url',
            typeAttributes: {label: { fieldName: 'caseNumber' }, 
            target: '_self'},
        },
        {
            label: 'Ambassador Agent',
            fieldName: 'ownerUrl',
            type: 'url',
            typeAttributes: {label: { fieldName: 'ownerName' }, 
            target: '_self'},
        },
        {
            label: 'Subject',
            fieldName: 'subjectUrl',
            type: 'url',
            typeAttributes: {label: { fieldName: 'subject' }, 
            target: '_self'},
        }
    ];

    @wire(getAccountCaseDetails, { accountId: '$recordId' })
    wiredAccountCaseDetails({ error, data }) {
        if (data) {
            let caseUrl;
            let ownerUrl;
            let subjectUrl;
                this.taskList  = data.map(row => {
                    caseUrl = `/${row.caseId}`;
                    ownerUrl = `/${row.ownerId}`;
                    subjectUrl = `/${row.taskId}`;
                    return {...row , caseUrl, ownerUrl, subjectUrl}
            })
        } else if (error) {
            console.error('Error fetching account case details:', error);
        }
    }
}