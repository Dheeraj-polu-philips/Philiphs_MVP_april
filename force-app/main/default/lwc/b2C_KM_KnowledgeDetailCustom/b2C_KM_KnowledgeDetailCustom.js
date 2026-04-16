import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue, getRecordNotifyChange} from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getCodeName from '@salesforce/apex/B2C_KM_KnowledgeDetailCustomController.getCodeName';
const FIELDS = ['Knowledge_Article__kav.RecordType.DeveloperName','Knowledge_Article__kav.PublishStatus','Knowledge_Article__kav.Title'];
export default class B2C_KM_KnowledgeDetailCustom extends LightningElement {
  activeOtherSections = ['O1', 'O2', 'O3', 'O4', 'O5'];
  activeArticleAndMediaSections = ['AM0', 'AM1','AM2','AM3','AM4','AM5','AM6','AM7','AM8','AM9','AM10','AM11','AM12','AM13','AM14','AM15','AM16','AM17','AM18','AM19','AM20'];
  isModalOpen = false
  changeSection = false 
  executbutton = true
  isArticleAndMediaModalOpen = false;
  enableSection2 = true
  formats = [
    'font',
        'size',
        'bold',
        'italic',
        'underline',
        'strike',
        'list',
        'indent',
        'align',
        'link',
        'image',
        'clean',
        'table',
        'header',
        'color',
        'background',
];
  magName = '';
  value1 = -1
  value2 = -1
  opt
  @api recordId;
  @wire(getRecord, {
    recordId: "$recordId",
    fields:FIELDS
  })
  record;

  // To show the MAG name on UI
  @wire(getCodeName, {
    recordId: "$recordId"
  })
  masterProductCodeName({error, data}) {
    if(data) {
      console.log(data);
      this.magName = data.Main_Article_Group_Name__c;
    }
  };
  // End - To show the MAG name on UI

  renderedCallback() {
    console.log(this.record.data);
  }

  get isSupportArticle() {
    return getFieldValue(this.record.data, 'Knowledge_Article__kav.RecordType.DeveloperName') == 'B2C_KM_Old';
  }

  get isDraft() {
    console.log('isDraft >> ' + getFieldValue(this.record.data, 'Knowledge_Article__kav.PublishStatus'));
    return getFieldValue(this.record.data, 'Knowledge_Article__kav.PublishStatus') == 'Draft';
  }

  get Title1() {
    return getFieldValue(this.record.data, 'Knowledge_Article__kav.Title');
  }
  openModal() {
    this.isModalOpen = true
  }
  openArticleAndMediaModal() {
    this.isArticleAndMediaModalOpen = true
  }
  closeModal() {
    this.isModalOpen = false
  }
  closeArticleAndMediaModal() {
    this.isArticleAndMediaModalOpen = false
  }
  submitDetails() {
    console.log('Submit clicked');
    // this.isModalOpen = false
  }
  submitArticleAndMediaDetails(){
    console.log('Submit submitArticleAndMediaDetails clicked');
  }

  handlerror(event){
    // var errorMsgLong = JSON.stringify(event.detail["output"].fieldErrors); // .Minutes__c[0].message
    let errorMsg = JSON.stringify(event.detail.output.fieldErrors).split('"message":"')[1].split('"')[0];
    console.log(errorMsg);
    const evt = new ShowToastEvent({
      title: 'Error:-',
      message: errorMsg,
      variant: 'error',
      mode: 'dismissable'
  });
  console.log(evt);
  this.dispatchEvent(evt);
  }

  async handleSuccessOther() {
    console.log('Yes, All good.'); 
    this.isModalOpen = false;

    const evt = new ShowToastEvent({
      title: 'Success:-',
      message: 'Submitted Successfully',
      variant: 'success',
      mode: 'dismissable'
    });
    this.dispatchEvent(evt);
  
    getRecordNotifyChange([{recordId: this.recordId}]);
  }

  async handleSuccessArticleandMedia() {
    console.log('Yes, All good.'); 
    this.isArticleAndMediaModalOpen = false;
    const evt = new ShowToastEvent({
      title: 'Success:-',
      message: 'Submitted Successfully',
      variant: 'success',
      mode: 'dismissable'
    });
    this.dispatchEvent(evt);
    getRecordNotifyChange([{recordId: this.recordId}]);
  }

  async SoftRefresh(){
    getCodeName({recordId:this.recordId})
            .then(result => {console.log('result'+result);
            this.magName = result.Main_Article_Group_Name__c  })
            .catch(error => {console.log(error);this.magName='' })
    getRecordNotifyChange([{recordId: this.recordId}]);
    
  }
  get options() {
    if(this.isSupportArticle == true){
      return [
        { label: 'Article and Media Section 1', value: '1' },
        { label: 'Article and Media Section 2', value: '2' },
        { label: 'Article and Media Section 3', value: '3' },
        { label: 'Article and Media Section 4', value: '4' },
        { label: 'Article and Media Section 5', value: '5' },
        { label: 'Article and Media Section 6', value: '6' },
        { label: 'Article and Media Section 7', value: '7' },
        { label: 'Article and Media Section 8', value: '8' },
        { label: 'Article and Media Section 9', value: '9' },
        { label: 'Article and Media Section 10', value: '10' }  
    ];
    }
    else{
    return [
        { label: 'Article and Media Section 1', value: '1' },
        { label: 'Article and Media Section 2', value: '2' },
        { label: 'Article and Media Section 3', value: '3' },
        { label: 'Article and Media Section 4', value: '4' },
        { label: 'Article and Media Section 5', value: '5' },
        { label: 'Article and Media Section 6', value: '6' },
        { label: 'Article and Media Section 7', value: '7' },
        { label: 'Article and Media Section 8', value: '8' },
        { label: 'Article and Media Section 9', value: '9' },
        { label: 'Article and Media Section 10', value: '10' },
        { label: 'Article and Media Section 11', value: '11' },
        { label: 'Article and Media Section 12', value: '12' },
        { label: 'Article and Media Section 13', value: '13' },
        { label: 'Article and Media Section 14', value: '14' },
        { label: 'Article and Media Section 15', value: '15' },
        { label: 'Article and Media Section 16', value: '16' },
        { label: 'Article and Media Section 17', value: '17' },
        { label: 'Article and Media Section 18', value: '18' },
        { label: 'Article and Media Section 19', value: '19' },
        { label: 'Article and Media Section 20', value: '20' }
        
    ];}
  }
  get options1() {
    return [
        { label: 'Article and Media Section 1', value: '1' },
        { label: 'Article and Media Section 2', value: '2' },
        { label: 'Article and Media Section 3', value: '3' },
         
    ];
  }

  get options2() {
    if(this.isSupportArticle == true){
      return [
        { label: 'Article and Media Section 4', value: '4' },
        { label: 'Article and Media Section 5', value: '5' },
        { label: 'Article and Media Section 6', value: '6' },
        { label: 'Article and Media Section 7', value: '7' },
        { label: 'Article and Media Section 8', value: '8' },
        { label: 'Article and Media Section 9', value: '9' },
        { label: 'Article and Media Section 10', value: '10' }   
    ];
    }else{
    return [
        { label: 'Article and Media Section 4', value: '4' },
        { label: 'Article and Media Section 5', value: '5' },
        { label: 'Article and Media Section 6', value: '6' },
        { label: 'Article and Media Section 7', value: '7' },
        { label: 'Article and Media Section 8', value: '8' },
        { label: 'Article and Media Section 9', value: '9' },
        { label: 'Article and Media Section 10', value: '10' },
        { label: 'Article and Media Section 11', value: '11' },
        { label: 'Article and Media Section 12', value: '12' },
        { label: 'Article and Media Section 13', value: '13' },
        { label: 'Article and Media Section 14', value: '14' },
        { label: 'Article and Media Section 15', value: '15' },
        { label: 'Article and Media Section 16', value: '16' },
        { label: 'Article and Media Section 17', value: '17' },
        { label: 'Article and Media Section 18', value: '18' },
        { label: 'Article and Media Section 19', value: '19' },
        { label: 'Article and Media Section 20', value: '20' }
        
    ];}
  }

  handleChange1(event) {
    this.value1 = event.detail.value;
    this.enableSection2 = false;
    
    if(parseInt(this.value1)<4){
      this.opt = this.options1;
    }else{
      this.opt = this.options2;
    }

    if(parseInt(this.value2) > parseInt(this.value1) ){
      this.executbutton = false;
    }else{
      this.executbutton = true;
    }
  }

  handleChange2(event) {
    this.value2 = event.detail.value;
    if(parseInt(this.value2) > parseInt(this.value1)  ){
      this.executbutton = false;
    }else{
      this.executbutton = true;
    }
    
  }
      
}