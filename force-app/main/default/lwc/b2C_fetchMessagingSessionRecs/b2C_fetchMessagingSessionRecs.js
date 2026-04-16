/***************************************************************************************************************************
Name: b2C_fetchMessagingSessionRecs
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display messaging session records.
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       12/02/2025      Initial Creation (US-3597681)
2.0         Vedha S             28/03/2025      Migration from Salesforce Standard to Enhanced Channel (US-3675499)
***************************************************************************************************************************/

import { LightningElement, wire, api, track } from 'lwc';
import CASEID_FIELD from '@salesforce/schema/MessagingSession.CaseId';
import CHANNELTYPE from '@salesforce/schema/MessagingSession.ChannelType';
import { NavigationMixin } from 'lightning/navigation';
import { getRecord } from 'lightning/uiRecordApi';
import getMsgSessionRecords from '@salesforce/apex/B2C_AccountController.getMsgSessionRecords';

const columns = [
    {
        label: 'Name',
        fieldName: 'accLink',
        type: 'url',
        typeAttributes: { label: { fieldName: 'Name' }, target: '_self' }
    }, {
        label: 'Owner',
        fieldName: 'OwnerName',
        type: 'text',
    }, {
        label: 'End Time',
        fieldName: 'EndTime',
        type: 'date',
    }
];

export default class B2C_fetchMessagingSessionRecs extends NavigationMixin(LightningElement) {
    @api recordId;
    columns = columns;
    sessions;
    @track channeltype;
    error;
    @track caseRecId;
    fields = [CASEID_FIELD , CHANNELTYPE];
    showNoData = false;
    // Use the getRecord wire adapter to fetch the record
    @wire(getRecord, { recordId: '$recordId', fields: '$fields' })
    wiredRecord({ error, data }) {
        if (data) {
            this.caseRecId = data.fields.CaseId.value;   
            this.channeltype = data.fields.ChannelType.value;            
            this.fetchSessionsRecords(this.caseRecId, this.recordId,this.channeltype);
        } else if (error) {
            this.caseRecId = undefined;
        }
    }

    fetchSessionsRecords(caseId, recId, channeltype) {
        console.log('channeltype',this.channeltype);
        getMsgSessionRecords({ caseId: caseId, recId: recId, channelType: channeltype})
            .then(data => {
                this.sessions = data;
                if(data!==null){
                    this.sessions = data.map(session => {                                             
                        return { ...session, OwnerName: session.Owner.Name, accLink: '/' + session.Id };                                            
                    });
                    this.error = undefined;
                }
                else{
                    this.showNoData = true;
                }
            })
            .catch(error => {
                this.error = error;
                console.error('ERROR @@@123' + this.error);
                this.sessions = undefined;
            });
    }



}