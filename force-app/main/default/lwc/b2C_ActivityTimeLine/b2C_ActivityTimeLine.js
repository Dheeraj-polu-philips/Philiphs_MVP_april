import { LightningElement, api, wire } from 'lwc';
import getActivities from '@salesforce/apex/B2C_ActivityTimeLineController.getActivities';
import { NavigationMixin } from 'lightning/navigation';

export default class B2C_ActivityTimeLine extends NavigationMixin(LightningElement) {

    @api recordId;
    @api objectApiName;
    activities = []; 
    allActivities = []; 
    showAllActivities = false;
    topActivitiesCount = 5;
    noActivities = false; 
    isLoading = false;

    connectedCallback() {
        this.loadTopActivities(); 
    }

    // Method to load top activities
    loadTopActivities() {
        this.isLoading = true; 
        getActivities({ recordId: this.recordId, objectType: this.objectApiName })
            .then(data => {
                
                if(data){
                    this.isLoading = false;
                }
                this.activities = data;
                this.allActivities=data;
                
                // Showing only top activities initially
                if (!this.showAllActivities) {
                    this.activities = this.activities.slice(0, this.topActivitiesCount);
                }

                // Check if there are no activities
                this.noActivities = this.activities.length === 0;
            })
            .catch(error => {
                console.error('Error loading activities:', error);
            });
           
             
    }
    // Method to reload the component
    refreshActivities() {
        this.showAllActivities = false;
        this.loadTopActivities();
    }


    // Method to navigate to a Task record
    navigateToRecord(event) {
        const recordId = event.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                actionName: 'view'
            }
        });
    }

    
    // Method to navigate to a Case record
    navigateCaseToRecord(event) {
        const recordId = event.currentTarget.dataset.id;
        console.log('records id ' +recordId);
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                actionName: 'view'
            }
        });
    }

    // Method to handle "View All" click
    handleViewAllClick() {
        this.showAllActivities = true;
        this.activities=this.allActivities;
    }

    
}