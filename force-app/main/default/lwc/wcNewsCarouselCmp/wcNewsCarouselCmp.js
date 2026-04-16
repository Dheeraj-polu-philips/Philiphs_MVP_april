import { LightningElement, wire, track,api } from 'lwc';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';
import { RefreshEvent } from 'lightning/refresh';

const CARD_VISIBLE = 'slds-show'
const CARD_HIDDEN = 'slds-hide'

const DOT_VISIBLE = 'dot active'
const DOT_HIDDEN = 'dot'


export default class WcNewsCarouselCmp extends LightningElement {
    @api autoScroll=false;
    scrollDuration=100000;
    slides=[]
    slideIndex=1;
    timer;
    enableAutoScroll= false;
   // linkName = 'View More';
    loadData = false;
    newslabel;
    checklabel = false;
    connectedCallback(){

        if(this.enableAutoScroll){
            this.timer = window.setInterval(() => {
                this.slideSelectionHandler(this.slideIndex+1)
            }, Number(this.scrollDuration));
        }
    
    }
    @api
    set isLoading(data){
          this.loadData=data;
        console.log('this.loadData---'+this.loadData);
    }
    get isLoading(){
        console.log('this.loadData in get---'+this.loadData);
        return this.loadData;
    }
    disconnectedCallback(){
        window.clearInterval(this.timer)
    }
    @api 
    get slidesData(){
        return this.slides;
    }

    set slidesData(data){
        this.slides = data.map((slide ,i)=>{
            return i===0 ? {
                ...slide,
                index: i+1,
                cardClasses: CARD_VISIBLE,
                dotClasses:DOT_VISIBLE
            }:{
                ...slide,
                index:i+1,
                cardClasses: CARD_HIDDEN,
                dotClasses: DOT_HIDDEN
            }
        })

    }

    
    backSlide(){
       let slideIndex=this.slideIndex-1;
       this.slideSelectionHandler(slideIndex);
    }
    forwardSlide(){
        let slideIndex=this.slideIndex+1;
        this.slideSelectionHandler(slideIndex);
    }
    slideSelectionHandler(id){
        if(id>this.slides.length){
            this.slideIndex=1;
        }else if(id<1){
           this.slideIndex=this.slides.length;
        }else {
            this.slideIndex=id;
        }

        this.slides = this.slides.map((slide)=>{
            return this.slideIndex === slide.index ? {
                ...slide,
                cardClasses: CARD_VISIBLE,
                dotClasses:DOT_VISIBLE
            }:{
                ...slide,
                cardClasses: CARD_HIDDEN,
                dotClasses: DOT_HIDDEN
            }
        })
        
    }
    currentSlide(event){
        let slideIndex=Number(event.target.dataset.id);
        this.slideSelectionHandler(slideIndex);
    }
    renderedCallback() {
        if (this.slidesData && this.slidesData.length) {
            this.slidesData.forEach(card => {
                const container = this.template.querySelector(`[data-id="${card.index}"]`);
                if (container) {
                    container.innerHTML = card.content; // Convert and inject HTML content
                }
            });
        }
    }

    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Section_Names__c', picklistValues: ['News'] })
            wiredButtonLabels({ error, data }) {
                if (data) {
                    this.newslabel = data['News'];
                     this.checklabel = true;
                } else if (error) {
                    console.error('Error:', error);
                }
    }


}