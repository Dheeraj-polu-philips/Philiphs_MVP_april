import { LightningElement, wire } from 'lwc';
import getMD5Hash from '@salesforce/apex/WC_ServiceNetworkSupport.getMD5Hash';
import { EnclosingUtilityId, onUtilityClick, getInfo } from 'lightning/platformUtilityBarApi';
import { NavigationMixin } from 'lightning/navigation';

export default class WcServiceNetworkSupportCmp extends NavigationMixin(LightningElement) {
    hashKey;

    @wire(EnclosingUtilityId) utilityId;
    
        connectedCallback(){
            this.fetchMD5Hash();
            //Added below methods by Nithin Vemula as part of US-3583519
            this.handleGetUtilityInfo();
            this.handleUtilityClick();
            
        }
        fetchMD5Hash(){
                getMD5Hash().then(data => {
                    this.hashKey=data;
                    console.log('hashKey --> '+this.hashKey); 
                });
        }

        async handleGetUtilityInfo() {
            try {
                if (!this.utilityId) {
                    return;
                }
                const utilityInfo = await getInfo(this.utilityId);
                console.log(utilityInfo);
                setTimeout(()=>{
                    this.handleRedirect();
                },1000)
                
            }
            catch (error) {
                console.log(error);
            }
        }

        async handleUtilityClick() {
            if (!this.utilityId) {
                return;
            }
            onUtilityClick(this.utilityId, () => {
            this.handleRedirect();
            });
        }


        handleRedirect(){
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: 'https://www.p4c.philips.com/cgi-bin/set_scookie?h='+this.hashKey+'&link=https://www.p4c.philips.com/cgi-bin/cpproduct_selector.pl?slg=ENG'
                }
            });
    }

}