/***************************************************************************************************************************
Name: HybrisOrderSimplification
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display hybris order information.
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       25/02/2024          Initial Creation (US-3008500)
 
***************************************************************************************************************************/

import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin} from 'lightning/navigation';
import { getRecordNotifyChange } from "lightning/uiRecordApi";
import getOrderOverview from '@salesforce/apex/B2C_Search_Hybris_Orders_Class.getOrderOverview';
import getOrderNumberOverview from '@salesforce/apex/B2C_Search_Hybris_Orders_Class.getOrderNumberOverview';
import checkEmail from '@salesforce/apex/B2C_Search_Hybris_Orders_Class.checkEmail';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import associateCaseNew from '@salesforce/apex/B2C_AccountController.associateCaseNew';
const columns = [
    { label: 'Order Number', fieldName: 'OrderNumber' },
    { label: 'Date Placed', fieldName: 'DatePlaced' },
    { label: 'Order Status', fieldName: 'OrderStatus' },
    { label: 'Order Amount', fieldName: 'OrderAmount' },
    { label: 'Store', fieldName: 'Store'},
    { label: 'Site', fieldName: 'Site'},
];

const productColumns = [
    { label: 'Product Code', fieldName: 'prodName' },
    { label: 'Quantity', fieldName: 'quantity' },
    { label: 'Status', fieldName: 'Status' },
    { label: 'Status Date', fieldName: 'statusDate' },
    { label: 'Track-n-Trace', fieldName: 'track' },
];
export default class HybrisOrderSimplification extends NavigationMixin(LightningElement) {
    productColumns=productColumns;
    @track activeSections = [];
    showServerError = false;
    @api caseId;
    @api recordId;
    selectedProdCode;
    @api objectApiName;
    emailValue = '';
    orderValue = '';
    orderNumber;
    datePlaced;
    orderStatus;
    orderAmount;
    orderDiscount;
    showSpinner = false;
    store;
    site;
    @track discounts = [];
    @track discountValues = '';
    @track voucherValues = '';
    @track vouchers = [];
    delStatusNew;
    columns = columns;
    selectedOrderNumber;
    showOrderDetails=false;
    @api email;
    @api phone;
    orders=[];
    @track caseUpdate = [];
    @track orderDetail = [];
    orderNumberResults = [];
    @track data = [];
    @track products = [];
    @api selectedProduct = [];
    error;
    showEmailSection = false
    standardQuickAction = false;
    delName;
    delAddress;
    delCode;
    delCity;
    uEmail;
    delUUID;
    delPhone;
    delCountry;
    delMode;
    showSelectOne = false;
    showAssociateToCase = false;
    showAssociateToAccount = false;
    displayNoOrderError = false;
    jsonOrderInfo;
    errormessage = ''; 
    showError = false;
    @track showOrderDataTable = false;
    @track showOrderDelProdSec = false;
    @track targetElementRef;
    accountId;
    accountData;
    hybrisAddress;
    prodTrack;
    showPickList = false;
   systemDown = false;
   SysDown = 'Hybris system is currently down. Please try after some time.';
    connectedCallback() {
            if(this.email === null || this.email === '' || this.email === undefined){
            this.showEmailSection = true;
            this.activeSections = ['Search'];
        }
        else if(this.objectApiName == 'Account'){
            this.activeSections = ['Search'];
            this.showEmailSection = true;
            this.emailValue = this.email;
        }
        else{
            this.activeSections = ['SearchResults'];
            this.showOrderDataTable = true;
            this.showSpinner = true;
            this.emailValue = this.email;
            this.callOrderResult(this.email);
        }
    }

    handleEmailChange(event){
        let mail = event.target.value;
        this.emailValue = mail.trim();
        
    }

    handleOrderChange(event){
        this.orderValue = event.target.value;
        
    }

    //calling this method on click of Search button
    handleSearchHybris(){
        this.showOrderDelProdSec = false;
        if((this.emailValue === null || this.emailValue === undefined || this.emailValue === '') && 
        (this.orderValue === null || this.orderValue === undefined || this.orderValue === '')){
            this.showSelectOne = true;
            
        }
        else if(this.emailValue !== null && this.emailValue !== undefined && this.emailValue !== ''){
            checkEmail({emailCheck:this.emailValue})
            .then(result=>{
              this.validEmail = result;
                if(this.validEmail){
                    this.showSpinner = true;
                    this.showSelectOne = false;
                    this.showEmailSection = false;
                    this.showOrderDetails = false;
                    this.showOrderDataTable = false;
                    this.callOrderResult(this.emailValue);
                }
                else{
                  this.activeSections = ['Search'];
                  this.showSpinner = false;
                }
            })
            .catch(err=>{
                console.log('error while validating email'+JSON.stringify(err));
            })
            
        }
        else if(this.orderValue !== null && this.orderValue !== undefined && this.orderValue !== ''){
            this.showSpinner = true;
            this.showSelectOne = false;
            this.showEmailSection = false;
            this.showOrderDetails = false;
            this.showOrderDataTable = false;
            this.showOrderDelProdSec = true;
            this.getOrderDelDetails(this.orderValue);
        }
    }

    //displaying orders data table
    callOrderResult(emailValue){
        getOrderOverview({enteredEmail:emailValue})
        .then((result) => {
            this.orders = result;
            this.displayNoOrderError = (this.orders.length === 0) ? true:false;
            this.showOrderDataTable = true;
            this.data = this.orders.map((item,index)=>({id:index,...item}));
            this.activeSections = ['SearchResults'];
            this.error = undefined;
            this.showSpinner = false;
            
        })
      .catch((error) => {
            this.showSpinner = false;
            this.systemDown = true;
            this.error = error;
            this.orders = undefined;
      });
    }

     //Orders row selection handler
    handleRowSelection(event){
        this.showOrderDelProdSec = false;
        this.showPickList = false;
        this.showSpinner = true;
        this.showError = false;
        const selectedRow = event.detail.selectedRows;
        this.selectedOrderNumber = selectedRow[0].OrderNumber;
        this.getOrderDelDetails(this.selectedOrderNumber);

    }

    // product selection handler
    handleProductRowSelection(event){
            const selectedProdRow = event.detail.selectedRows;
            this.selectedProduct = selectedProdRow;
            this.jsonOrderInfo = JSON.stringify(selectedProdRow);
            this.selectedProdCode = selectedProdRow[0].prodName;
            this.prodTrack = (selectedProdRow[0].track === undefined || selectedProdRow[0].track == null) ? '':selectedProdRow[0].track;
            this.showAssociateToCase = (this.objectApiName == 'Case' || this.objectApiName == 'LiveChatTranscript' || this.objectApiName == 'MessagingSession') ? true : false;
            this.showAssociateToAccount = (this.objectApiName == 'Account') ? true : false;
            setTimeout( ()=>{
                const topDiv = this.template.querySelector('[data-id="redDiv"]');
                topDiv.scrollIntoView({behavior: "smooth", block: "center", inline: "nearest"});
            }, 500)
			
        
    }

    // Handle Case to Order
    handleOrderToCase(){
        this.showSpinner = true;
        const jsonOrderDetail = JSON.stringify(this.orderDetail);
        this.updateCase(this.caseId, jsonOrderDetail, this.selectedProdCode);
    }

    //updating case and account records
    updateCase(caseId, jsonOrderInfo, prodCode){
        associateCaseNew({caseId:caseId, jsonOrderInfo:jsonOrderInfo, prodCode:prodCode})
        .then((result) => {
            this.caseUpdate = result;
            this.errormessage = this.caseUpdate[0].exceptionMessage;
            if(this.errormessage !== null && this.errormessage !== '' && typeof(this.errormessage) !== "undefined")
            {
                this.showError = true;
                this.showSpinner = false;
            }
            else{
                this.error = undefined;
                this.showSpinner = false;
                getRecordNotifyChange([{ recordId: this.recordId }]);
                this.closeModal();
            }
            
        })
        .catch((error) => {
            this.error = error;
            this.caseUpdate = undefined;
        });
    }

    //get Order & Address details
    getOrderDelDetails(orderNumber){
        getOrderNumberOverview({enteredOrder:orderNumber})
        .then((result) => {
            this.showOrderDetails = true;
            this.showAssociateToCase = false;
            this.showOrderDelProdSec = true;
            this.orderDetail = result;
            console.log('order details --> '+JSON.stringify(this.orderDetail));
            this.orderNumber = this.orderDetail[0].OrderNumber;
            if(this.orderNumber === undefined){
                this.showSpinner = false;
                this.activeSections = ['Search','SearchResults'];
                this.displayNoOrderError= true;
                this.showOrderDataTable = false;
                this.showOrderDelProdSec = false;
                
            }else{
            this.orderStatus = this.orderDetail[0].OrderStatus;
            this.datePlaced = this.orderDetail[0].DatePlaced;
            this.store = this.orderDetail[0].Store;
            this.orderAmount = this.orderDetail[0].OrderAmount;
            this.site = this.orderDetail[0].Site;
            this.orderDiscount = this.orderDetail[0].OrderDiscount;
            this.delStatusNew = this.orderDetail[0].DelStatusNew;
            this.discountValues = (typeof(this.orderDetail[0].promotions) === "undefined" || this.orderDetail[0].promotions === null || this.orderDetail[0].promotions.length === 0)?'NA':this.orderDetail[0].promotions.join(); 
            this.voucherValues = (typeof(this.orderDetail[0].vouchers) === "undefined" || this.orderDetail[0].vouchers === null || this.orderDetail[0].vouchers.length === 0)?'NA':this.orderDetail[0].vouchers.join(); 
            this.delName = this.orderDetail[0].DelName;
            this.delAddress = this.orderDetail[0].DelAddress;
            this.delCode = (typeof(this.orderDetail[0].DelCode) === "undefined" || this.orderDetail[0].DelCode === '' || this.orderDetail[0].DelCode === null)? "NA":this.orderDetail[0].DelCode;
            this.delCity = this.orderDetail[0].DelCity
            this.uEmail = this.orderDetail[0].uEmail;
            this.delUUID = (this.orderDetail[0].DelUUID == '')? "NA" : this.orderDetail[0].DelUUID;
            this.delPhone = this.orderDetail[0].DelPhone;
            this.delCountry = this.orderDetail[0].DelCountry;
            this.delMode = this.orderDetail[0].DelMode;
            this.products = this.orderDetail[0].prodDetailsList;
            this.activeSections = (this.showOrderDataTable == true)?['SearchResults', 'OrderDetails', 'DeliveryDetails', 'ProductDetails']:['OrderDetails', 'DeliveryDetails', 'ProductDetails'];
            this.error = undefined;
            this.showSpinner = false;
            this.hybrisAddress = this.delAddress + (this.delCity != null ? ', '+this.delCity: '') + (this.delCountry !=null?', '+this.delCountry:'');
            //scroll
            setTimeout( ()=>{
                const topDiv = this.template.querySelector('[data-id="redDiv"]');
                topDiv.scrollIntoView({behavior: "smooth", block: "center", inline: "nearest"});
            }, 500)
            
            }
        })
      .catch((error) => {
            this.error = error;
            this.showSpinner = false;
            this.showSpinner = false;
            this.systemDown = true;
            this.orders = undefined;
      });
    }
    
   closeModal(){
       const selectedEvent = new CustomEvent("closewindow", { 
           detail: false
           });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
   }

   //Passing hybris order data to Create Case Component
   handleCreateCase(){
       const evnt = new CustomEvent("createcase", {
           detail: {
               product : this.selectedProduct, country:this.delCountry, hybrisAddress: this.hybrisAddress, ordernumber: this.orderNumber, orderstatus: this.delStatusNew, site: this.site, store: this.store, prodTrack:this.prodTrack
           }
       });
       this.dispatchEvent(evnt);
   }

   showWarningToast(message){
       const evt = new ShowToastEvent({
      title: 'Warning',
      message: message,
      variant: 'warning',
    });
    this.dispatchEvent(evt);
   }

   handleEnter(event){
    if(event.key === 'Enter'){
      this.handleSearchHybris();
    }
  }

}