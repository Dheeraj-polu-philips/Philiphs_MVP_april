import { LightningElement ,api, track, wire} from 'lwc';
import getLiveChatTranscriptData from '@salesforce/apex/B2C_DisplayAllWaitingChatTranscript.getLiveChatTranscriptData';

export default class DisplayAllWaitingChatTranscriptLwc extends LightningElement {
    @track columns = [
        {
            label: 'Chat Transcript Name',
            fieldName: 'nameUrl',
            type: 'url',
            typeAttributes: {label: { fieldName: 'chatTranscriptName' }, 
            target: '_blank'},
        },
        {   label: 'Chat Button',
            fieldName: 'chatButtonName'
        },
        { 
            label: 'Request Time', 
            fieldName: 'requestTime',
        },
        { 
            label: 'Range Waiting Name', 
            fieldName: 'rangeWaitingTime'
        }
    ];

    @track chatTransList = []; 
    isLoaded = false;
    /*
    @wire (getLiveChatTranscriptData) 
    wiredOpps(result) {
        const { data, error } = result;
        if(data) {
            let nameUrl;
            let chatButName;
            this.chatTransList = data.map(row => { 
                nameUrl = `/${row.Id}`;
                chatButName = `${row.LiveChatButton.DeveloperName}`;
                return {...row , nameUrl, chatButName} 
            })
            this.error = null;
        }
        if(error) {
            this.error = error;
            this.chatTransList = [];
        }
    }
   
    */

        connectedCallback() {
            this.isLoaded = true;
            getLiveChatTranscriptData()
            .then(result => {
                let nameUrl;
                this.chatTransList  = result.map(row => {
                    nameUrl = `/${row.chatTranscriptId}`;
                    return {...row , nameUrl} 
                })
                console.log('Res',this.chatTransList);
                this.isLoaded = false;
            })
            .catch(error => {
                this.isLoaded = false;
                console.log('Error ',error);
            });
        } 
        


}