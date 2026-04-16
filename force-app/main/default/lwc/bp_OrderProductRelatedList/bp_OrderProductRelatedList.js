import { LightningElement, wire,api } from 'lwc';
import getOrderProductDetails from '@salesforce/apex/BP_OrderProductRelatedList.getOrderProductDetails';
import { NavigationMixin } from 'lightning/navigation';

export default class Bp_OrderProductRelatedList extends NavigationMixin(LightningElement) {
    columns = [{
        label: 'Order Product Number',
        fieldName: 'OrderItemNumber',
        type: 'text',
        sortable: false
    },
    {
        label: 'Line Number',
        fieldName: 'BP_Line_No__c',
        type: 'text',
        sortable: false
    },
    {
        label: 'Part Description',
        fieldName: 'BP_Part_Description__c',
        type: 'text',
        sortable: false
    },
    {
        label: 'Quantity',
        fieldName: 'BP_Qty__c',
        type: 'number',
        sortable: false
    },
    {
        label: 'Line Status',
        fieldName: 'BP_Line_Status__c',
        type: 'text',
        sortable: false
    },
    {
        label: 'Entered Date',
        fieldName: 'BP_Entered_Dt__c',
        type: 'text', 
        sortable: false
    }
    ,
    {
        label: 'Shipped Date',
        fieldName: 'BP_Shipped_Dt__c',
        type: 'text', 
        sortable: false
 
    },
    {
        label: 'Ext Price',
        fieldName: 'BP_Ext_Price__c',
        type: 'Currency', typeAttributes: { currencyCode: { fieldName: 'BP_Ext_Price__c' }, currencyDisplayAs: "code" },
        sortable: false
    },
    {
        label: 'Net Ext',
        fieldName: 'BP_Net_Ext__c',
        type: 'Currency', typeAttributes: { currencyCode: { fieldName: 'BP_Ext_Price__c' }, currencyDisplayAs: "code" },
        sortable: false
    }
];
orderProduct = [];
error = [];
@api recordId;
sobjectApiName = 'Account';
relationApiName = 'Order_Products__r';
orderProductCount = 0;
handleGotoRelatedList() {
    this[NavigationMixin.Navigate]({
        type: "standard__recordRelationshipPage",
        attributes: {
            recordId: this.recordId,
            relationshipApiName: this.relationApiName,
            actionName: "view",
            objectApiName: this.sobjectApiName
        }
    });
}
connectedCallback(){
    getOrderProductDetails({accountId: this.recordId })
            .then(result => {
                var orderProductRec = [];
                if(result != null) {
                    this.orderProduct = result;
                    if(this.orderProduct.length <= 3) {
                        this.orderProductCount = this.orderProduct.length;
                    }
                    else {
                        this.orderProductCount = '3+';
                    }
                    
                    for(let i=0 ; i< this.orderProduct.length;i++) {
                        if(this.orderProduct[i].BP_Net_Ext__c) {
                            this.orderProduct[i].BP_Net_Ext__c = '$'+this.orderProduct[i].BP_Net_Ext__c;
                        }
                        if(this.orderProduct[i].BP_Ext_Price__c) {
                            this.orderProduct[i].BP_Ext_Price__c  = '$'+this.orderProduct[i].BP_Ext_Price__c;
                        }
                        if(this.orderProduct[i].BP_Shipped_Dt__c) {
                            this.orderProduct[i].BP_Shipped_Dt__c = this.getFormattedDate(this.orderProduct[i].BP_Shipped_Dt__c)
    
                        }
                        if(this.orderProduct[i].BP_Entered_Dt__c) {
                            this.orderProduct[i].BP_Entered_Dt__c = this.getFormattedDate(this.orderProduct[i].BP_Entered_Dt__c)

                        }
                        if(i < 3) {
                            orderProductRec.push(this.orderProduct[i]);
                        }
    
    
                    }
                }
               
                this.orderProduct = orderProductRec;
                console.log('this.orderProduct',this.orderProduct);
            })
            .catch(error => {
                this.error = error;
                console.log('this.error',this.error);

            });
} 

getFormattedDate(dateValue) {
    var date = new Date(dateValue);
    var dd = String(date.getDate()).padStart(2,'0');
    var mm = String(date.getMonth() + 1).padStart(2,'0');
    var yyyy = date.getFullYear();
    return mm + "/" + dd + "/" + yyyy;

}
}