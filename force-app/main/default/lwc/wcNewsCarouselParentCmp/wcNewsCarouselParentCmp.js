import { LightningElement } from 'lwc';
import getNews from '@salesforce/apex/WC_CommunityUtility.getNews';

export default class WcNewsCarouselParentCmp extends LightningElement {

   cardSliderData=[];
   cardSlides=[];
    isLoading=false;
    connectedCallback(){
        this.getNewsCarousel();

    }
    getNewsCarousel(event){
		getNews()
        .then(result => {
			this.news = result;
            if(this.news != null && this.news !=undefined ){
                for (let i = 0; i < this.news.length; i++) {
                    const option = {
                        id: this.news[i].Id,
                        title: this.news[i].WC_Subject__c,
                        content: this.news[i].WC_Body__c,
                    };
                    
                    this.cardSlides = [ ...this.cardSlides,option ];
                }
            }

            if(this.cardSlides != null && this.cardSlides.length > 0){
                this.isLoading=true;
            }
            console.log('NEws result : '+JSON.stringify(result));
            })
            .catch(error => {
			this.error = error;
		});
	}
}