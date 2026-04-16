import { LightningElement, wire, track, api } from 'lwc';
import { EnclosingUtilityId, onUtilityClick, getInfo , minimize } from 'lightning/platformUtilityBarApi';
import { NavigationMixin } from 'lightning/navigation';
export default class B2c_atYourService extends NavigationMixin(LightningElement) {

    @wire(EnclosingUtilityId) utilityId;

    connectedCallback(){
        this.handleGetUtilityInfo();
        this.handleUtilityClick();
    }

    async handleUtilityClick() {
        minimize(this.utilityId).then((isMinimized) => {
            console.log(`Minimize utilty ${isMinimized ? 'successfully1' : 'failed'}`);
        });
        if (!this.utilityId) {
            return;
        }
        onUtilityClick(this.utilityId, () => {
        this.handleRedirect();
        });
         
    }

    async handleGetUtilityInfo() {
        try {
            minimize(this.utilityId).then((isMinimized) => {
            console.log(`Minimize utilty ${isMinimized ? 'successfully2' : 'failed'}`);
        });
            if (!this.utilityId) {
                return;
            }
            const utilityInfo = await getInfo(this.utilityId);
            console.log(utilityInfo);
            setTimeout(()=>{
                this.handleRedirect();
            },1000)
             workspaceAPI.closeUtility({ utilityId });
        }
        catch (error) {
            console.log(error);
        }
    }

    handleRedirect(){
        const orgUrl = window.location.origin + '/lightning/cmp/c__customer360Search';
        
        console.log('Org URL:', orgUrl);

        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                //url: 'https://www.atyourservice.philips.com/Pages/Help-And-Support/Search360/default.aspx'
                //url: 'https://philipsb2c--sit.sandbox.lightning.force.com/lightning/cmp/c__wcB2cMyPhilipsAssetSimplification'
                url : orgUrl
            }
        });

    }
}