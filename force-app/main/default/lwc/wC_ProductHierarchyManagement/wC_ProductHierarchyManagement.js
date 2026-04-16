import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import processRules from '@salesforce/apex/WC_ProcessProdHierarchyController.processProductHierarchy';
import showDifferences from '@salesforce/apex/WC_ProductHierarchyCompareController.getPHCompareList';

const columns = [
    { fixedWidth: 100, label: 'Cur PD', fieldName: 'CurPD' },
    { fixedWidth: 100, label: 'New PD', fieldName: 'NewPD' },
    { fixedWidth: 100, label: 'Cur BG', fieldName: 'CurBG' },
    { fixedWidth: 100, label: 'New BG', fieldName: 'NewBG' },
    { fixedWidth: 100, label: 'Cur BU', fieldName: 'CurBU' },
    { fixedWidth: 100, label: 'New BU', fieldName: 'NewBU' },
    { fixedWidth: 100, label: 'Cur MAG', fieldName: 'CurMAG' },
    { fixedWidth: 100, label: 'New MAG', fieldName: 'NewMAG' },
    { fixedWidth: 100, label: 'Cur AG', fieldName: 'CurAG' },
    { fixedWidth: 100, label: 'New AG', fieldName: 'NewAG' },
    { fixedWidth: 150, label: 'Cur BG Desc', fieldName: 'CurBGDesc' },
    { fixedWidth: 150, label: 'New BG Desc', fieldName: 'NewBGDesc' },
    { fixedWidth: 150, label: 'Cur BU Desc', fieldName: 'CurBUDesc' },
    { fixedWidth: 150, label: 'New BU Desc', fieldName: 'NewBUDesc' },
    { fixedWidth: 150, label: 'Cur MAG Desc', fieldName: 'CurMAGDesc' },
    { fixedWidth: 150, label: 'New MAG Desc', fieldName: 'NewMAGDesc' },
    { fixedWidth: 150, label: 'Cur AG Desc', fieldName: 'CurAGDesc' },
    { fixedWidth: 150, label: 'New AG Desc', fieldName: 'NewAGDesc' },
    { fixedWidth: 80, label: 'Type', fieldName: 'Type' }
];

export default class WC_ProductHierarchyManagement extends NavigationMixin(LightningElement) {

    showProcessRulesPopup = false;
    yesButtonDisabled = false;
    response;
    showPHDifferences = false;
    data = [];
    columns = columns;
    loading = false;

    navigateToProductHierarchyRule() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'WC_Product_Hierarchy_Rule__c',
                actionName: 'list'
            },
            state: {
                filterName: 'WC_Product_Tree_Rule'
            }
        });

    }

    navigateToProductHierarchy() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'WC_Product_Hierarchy__c',
                actionName: 'list'
            },
            state: {
                filterName: 'WC_Last_Processed_Hierarchy'
            }
        });
    }

     navigateToProductHierarchyUploadList() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'WC_Product_Hierarchy__c',
                actionName: 'list'
            },
            state: {
                filterName: 'WC_Last_Uploaded_Hierarchy'
            }
        });
    }

    navigateToProductHierarchyLog() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'WC_Product_Hierarchy_Log__c',
                actionName: 'list'
            },
            state: {
                filterName: 'WC_Product_Tree_Logs'
            }
        });
    }

    navigateToUploadPage() {
        this[NavigationMixin.Navigate]({
            type: 'standard__navItemPage',
            attributes: {
                apiName: 'standard-IndustriesCsvDataimport'
            }
        });
    }

    handleShowPHDifferences() {
        this.showPHDifferences = true;
        this.loading = true;
        this.data = [];
        showDifferences({})
            .then((result) => {
                console.log('this.response', JSON.stringify(result));
                if (result) {
                    this.data = result;
                }
                else {
                    const e = new ShowToastEvent({
                        title: 'Error!',
                        message: 'Error while fetching differences.',
                        variant: 'error',
                    });
                    this.dispatchEvent(e);
                }
                this.loading = false;
            })
            .catch((error) => {
                this.error = error;
                console.log('this.error', JSON.stringify(this.error));
                const e = new ShowToastEvent({
                    title: 'Error!',
                    message: 'Error ' + error.body.message,
                    variant: 'error',
                });
                this.dispatchEvent(e);
                this.loading = false;
            });
    }

    handleCancelDiffClick() {
        this.showPHDifferences = false;
        this.loading = false;
    }

    showProcessProductTree() {
        this.showProcessRulesPopup = true;
    }

    hideProcessRulesPopup() {
        this.showProcessRulesPopup = false;
    }

    handleYesClick() {
        this.yesButtonDisabled = true;
        const e = new ShowToastEvent({
            title: 'Success!',
            message: 'Processing Rules Please check logs after some time',
            variant: 'success',
        });
        this.dispatchEvent(e);
        this.hideProcessRulesPopup();
        processRules({})
            .then((result) => {
                /*this.response = result;
                console.log('this.response', JSON.stringify(this.response));
                if (this.response == true) {
                    const e = new ShowToastEvent({
                        title: 'Success!',
                        message: 'Processing Completed',
                        variant: 'success',
                    });
                    this.dispatchEvent(e);
                    this.hideProcessRulesPopup();
                }
                else {
                    const e = new ShowToastEvent({
                        title: 'Error!',
                        message: 'Error while processing rules, Please check logs.',
                        variant: 'error',
                    });
                    this.dispatchEvent(e);
                }*/
            })
            .catch((error) => {
                this.error = error;
                console.log('this.error', JSON.stringify(this.error));
                //this.response = result;
                const e = new ShowToastEvent({
                    title: 'Error!',
                    message: 'Error ' + error.body.message,
                    variant: 'error',
                });
                this.dispatchEvent(e);
            });
    }
}