import { LightningElement,api,wire,track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getPriceSalesAreas from "@salesforce/apex/WC_claimscreen_utlityClass.getPriceSalesAreas";
import editClaim from "@salesforce/apex/WC_claimscreen_utlityClass.editClaim";
import deleteClaimRepairDataRecord from '@salesforce/apex/WC_claimscreen_utlityClass.deleteClaimRepairDataRecord';
import getIRISCode from '@salesforce/apex/WC_CommunityUtility.getIRISCode';
import SparePartError from '@salesforce/label/c.SparePartError';
import CLAIM_OBJECT from '@salesforce/schema/WC_Claim_Repair_Data__c';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import lookupError from '@salesforce/label/c.lookupError';


export default class WcClaimRepairSparePartDetails2 extends LightningElement {
    label = {
        Part_Number: '',
        Quantity: '',
        Position: '',
        RSection: '',
        RDefect: '',
        RRepair: '',
        SparePartError: '',
        lookupError : lookupError,
    };
    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimInfo({ data, error }) {
        if (data){
            this.label = {
                Part_Number: data.fields.WC_Spare_Part_Number__c.label,
                Quantity: data.fields.WC_Quantity__c.label,
                Position: data.fields.WC_Position_Identification__c.label,
                RSection: data.fields.WC_Section__c.label,
                RDefect: data.fields.WC_Defect__c.label,
                RRepair: data.fields.WC_Repair__c.label,
                SparePartError: SparePartError,
                lookupError : lookupError,
                
            };
        }
    }
    @api fetchSelectedValues;
    // @api IRISCodes;
    @api claimerCountry;
    @track claimOriginCountry;
    @api claimType;
    @api editClaim;
    @api repairSection;
    isListening = false;

    claimRepairSpareParts = {};
    deleteclaimRepairData =[];
   
    @track sectionCodeOptions = [];
    @track repairCodeOptions = [];
    @track defectCodeOptions = [];
    @track codeComments =[];
    @track IRISCodes =[];
  
    pickListOrdered = [];
    searchResults;

    @track listOfSpareParts =[];
    @track priceSalesAreaList =[];
    @api
    checkValidity() {
        const allInputs = this.template.querySelectorAll('lightning-input');
        const allRecordPickers = this.template.querySelectorAll('lightning-combobox');

        let isValid = true;
        allInputs.forEach(input => {
            const index = input.dataset.index;
            if (input.required && this.listOfSpareParts[index].PartNumber != null && !input.reportValidity()) {
                isValid = false;
            }
        });
        this.listOfSpareParts.forEach(input => {
            if (input.lookupError1) {
                isValid = false;
            }
        });
        allRecordPickers.forEach(input => {
            const index = input.dataset.index;
            if (input.required && this.listOfSpareParts[index].PartNumber != null && !input.reportValidity()) {
                isValid = false;
            }
        });
        return isValid;
        // return true;
    }
    connectedCallback() {

        this.getIRISCodes();
        this.getPriceSalesAreas('');
        
    }
    @api
    getPriceSalesAreasOnchange(claimOriginCountry , searchKey){
        this.claimOriginCountry = claimOriginCountry;
        this.getPriceSalesAreas(searchKey);
    }
   
    getPriceSalesAreas(searchKey){
        console.log('method called==>');
        this.claimOriginCountry = this.claimOriginCountry == null || this.claimOriginCountry == undefined || this.claimOriginCountry == '' 
                                    ? this.claimerCountry : this.claimOriginCountry;
		getPriceSalesAreas({ claimOriginCountry: this.claimOriginCountry, searchKey : searchKey})
		.then(result => {
            const data = result;
            //  if (data) {
                this.priceSalesAreaList = data;
                let uniqueCodesList = [];
                
                this.pickListOrdered = data;
                console.log('pricesaesarea data==>'+JSON.stringify(data));
               
                    this.searchResults = this.pickListOrdered;
              
        })
		.catch(error => {
			this.error = error;
			this.IRISCodes = undefined;
		})
	}
    getIRISCodes(){
		const searchKey = 'en';
		getIRISCode({ claimerLanguage: searchKey })
		.then(result => {
			this.IRISCodes =result;
            
            if (this.IRISCodes != null && this.IRISCodes != undefined) {
                this.codeComments = this.IRISCodes.map(code => ({
                    label: code.Id,
                    value: code.WC_Comments__c,
                    description: `${code.WC_Code__c}-${code.WC_Code_Description__c}`,
                    code: code.WC_Code__c
                }));

                this.sectionCodeOptions = [];
                this.defectCodeOptions = [];
                this.repairCodeOptions = [];

                this.IRISCodes.map(code => {
                    const option = {
                        label: `${code.WC_Code__c}-${code.WC_Code_Description__c}`,
                        value: code.Id,
                        description: code.WC_Comments__c,
                        code: code.WC_Code__c
                    };

                    if (code.WC_Code_Type__c === 'Section Code') {
                        this.sectionCodeOptions.push(option);
                    } else if (code.WC_Code_Type__c === 'Defect Code') {
                        this.defectCodeOptions.push(option);
                    } else if (code.WC_Code_Type__c === 'Repair Code') {
                        this.repairCodeOptions.push(option);
                    }
                });
            }

			this.error = undefined;
            if (this.editClaim != null ) {
                // this.getSparePartsData(this.editClaim.WC_Dealer_Ship_To_Identification__c);
                // this.getSparePartsData(this.claimerId);
                if(this.editClaim.Claim_Repair_Data__r !=null){
                    this.listOfSpareParts = this.editClaim.Claim_Repair_Data__r.map(record => ({
                        ClaimRepairId: record.Id,
                        PartNumber: record.WC_Spare_Part__r?.Name || '',
                        PartNumberAPI: record.WC_Spare_Part__c || '',
                        Quantity: record.WC_Quantity__c || 0,
                        Position: record.WC_Position_Identification__c || '',
                        Section: record.WC_Section__c,
                        Defect: record.WC_Defect__c,
                        Repair: record.WC_Repair__c,
                        claimable: record.WC_Claimable__c,
                        sectionId: this.getCommentsOnEdit(record.WC_Section__c,'id','Section'),
                        defectId: this.getCommentsOnEdit(record.WC_Defect__c,'id','Defect'),
                        repairId: this.getCommentsOnEdit(record.WC_Repair__c,'id','Repair'),
                        sectionLabel: this.getCommentsOnEdit(record.WC_Section__c,'label','Section'),
                        defectLabel: this.getCommentsOnEdit(record.WC_Defect__c,'label','Defect'),
                        repairLabel: this.getCommentsOnEdit(record.WC_Repair__c,'label','Repair'),
                        showDropDown: false,
                        isSectionComment: true,
                        sectionComment: this.getCommentsOnEdit(record.WC_Section__c,'comment','Section'),
                        isDefectComment: true,
                        defectComment: this.getCommentsOnEdit(record.WC_Defect__c,'comment','Defect'),
                        isRepairComment: true,
                        repairComment: this.getCommentsOnEdit(record.WC_Repair__c,'comment','Repair'),
                        showDescription : true,
                        isPartComment: true,
                        PartNumberDes: record.WC_Price_Sales_Area__c ? record.WC_Price_Sales_Area__r.WC_Description__c : '',
                        PriceSalesArea: record.WC_Price_Sales_Area__c
                    }));
                    
                    this.listOfSpareParts = [...this.listOfSpareParts];
                }else{
                        this.listOfSpareParts.push(
                            {
                                ClaimRepairId : null,
                                PartNumber : null,
                                PartNumberAPI : null,
                                PriceSalesArea : null,
                                CurrencyIsoCode : null,
                                Quantity : 1,
                                Position : null,
                                Section: null,
                                claimable: false,
                                isSectionComment: false,
                                sectionComment: null,
                                Defect: null,
                                isDefectComment: false,
                                defectComment: null,
                                Repair: null,
                                isRepairComment: false,
                                repairComment: null,
                                showDropDown: false,
                                errorMessage: false,
                                isPartComment: false,
                                PartNumberDes: null
                            }
                        );
                        this.listOfSpareParts = [...this.listOfSpareParts];
                        
                }
                
            } 

            if(this.listOfSpareParts.length == 0 && this.editClaim == null) {
                this.listOfSpareParts.push(
                    {
                        ClaimRepairId : null,
                        PartNumber : null,
                        PartNumberAPI : null,
                        PriceSalesArea : null,
                        CurrencyIsoCode : null,
                        Quantity : 1,
                        Position : null,
                        Section: null,
                        claimable: false,
                        isSectionComment: false,
                        sectionComment: null,
                        Defect: null,
                        isDefectComment: false,
                        defectComment: null,
                        Repair: null,
                        isRepairComment: false,
                        repairComment: null,
                        showDropDown: false,
                        errorMessage: false,
                        lookupError1: false
                    }
                );
                this.listOfSpareParts = [...this.listOfSpareParts];
            }
            

		})
		.catch(error => {
			this.error = error;
			this.IRISCodes = undefined;
		})
	}
    getCommentsOnEdit(value,position,code){
        this.listOfSpareParts = [...this.listOfSpareParts];
        // const targetObj= null; 
        if(code == 'Section'){
            const targetObj = this.sectionCodeOptions.find(obj => obj.code == value); 
            return this.getdata(targetObj,position);
        }else if(code == 'Defect'){
            const targetObj = this.defectCodeOptions.find(obj => obj.code == value); 
            return this.getdata(targetObj,position);
        }else if(code == 'Repair'){
            const targetObj = this.repairCodeOptions.find(obj => obj.code == value);
            return this.getdata(targetObj,position);
        }
        return null;
        
    }
    getdata(targetObj,position){
        if(position == 'label' && targetObj != null){
            return targetObj.label;
        }
        else if(position == 'comment' && targetObj != null){
            return targetObj.description;
        }
        else if(position == 'id' && targetObj != null){
            return targetObj.value;
        }
        else
            return null;
    }
    getSparePartsData(claimerId){
        getPriceSalesAreas({
                    claimerId: claimerId
                }).then((result) => {
                   
                    this.pickListOrdered = result;
                    if (!this.searchResults) {
                        this.searchResults = this.pickListOrdered;
                    }
                })
    }
    @api
    getUpdatedRecords(claimId){
        editClaim({
            cid: claimId
        }).then((result) => {
           if(result.Claim_Repair_Data__r !=null){
                this.listOfSpareParts = [];
                this.listOfSpareParts = result.Claim_Repair_Data__r
                                        .filter(record => !this.deleteclaimRepairData.includes(record.Id))
                                        .map(record => ({
                                            ClaimRepairId: record.Id,
                                            PartNumber: record.WC_Spare_Part__r?.Name || '',
                                            PartNumberAPI: record.WC_Spare_Part__c || '',
                                            Quantity: record.WC_Quantity__c || 0,
                                            Position: record.WC_Position_Identification__c || '',
                                            Section: record.WC_Section__c,
                                            Defect: record.WC_Defect__c,
                                            Repair: record.WC_Repair__c,
                                            claimable: record.WC_Claimable__c,
                                            sectionId: this.getCommentsOnEdit(record.WC_Section__c,'id','Section'),
                                            defectId: this.getCommentsOnEdit(record.WC_Defect__c,'id','Defect'),
                                            repairId: this.getCommentsOnEdit(record.WC_Repair__c,'id','Repair'),
                                            sectionLabel: this.getCommentsOnEdit(record.WC_Section__c,'label','Section'),
                                            defectLabel: this.getCommentsOnEdit(record.WC_Defect__c,'label','Defect'),
                                            repairLabel: this.getCommentsOnEdit(record.WC_Repair__c,'label','Repair'),
                                            showDropDown: false,
                                            isSectionComment: true,
                                            sectionComment: this.getCommentsOnEdit(record.WC_Section__c,'comment','Section'),
                                            isDefectComment: true,
                                            defectComment: this.getCommentsOnEdit(record.WC_Defect__c,'comment','Defect'),
                                            isRepairComment: true,
                                            repairComment: this.getCommentsOnEdit(record.WC_Repair__c,'comment','Repair'),
                                            showDescription : true,
                                            isPartComment: true,
                                            PartNumberDes: record.WC_Price_Sales_Area__c ? record.WC_Price_Sales_Area__r.WC_Description__c : '',
                                            PriceSalesArea: record.WC_Price_Sales_Area__c 
                                        }));
                
                this.listOfSpareParts = [...this.listOfSpareParts];
                this.deleteClaimRepairData();
            }
        })
    }

    // @api 
    deleteClaimRepairData(){
        if(this.deleteclaimRepairData.length >0){
            deleteClaimRepairDataRecord({ recordIds: this.deleteclaimRepairData }).then((result) => {
                if(this.listOfSpareParts.length == 0){
                    const newRow = {
                        ClaimRepairId: null,
                        PartNumber: null,
                        PartNumberAPI : null,
                        PriceSalesArea : null,
                        Quantity: 1,
                        Position: null,
                        Section: null,
                        claimable: false,
                        isSectionComment: false,
                        sectionComment: null,
                        Defect: null,
                        isDefectComment: false,
                        defectComment: null,
                        Repair: null,
                        isRepairComment: false,
                        repairComment: null,
                        showDropDown : false,
                        errorMessage: false,
                        showDescription : false,
                        lookupError1: false
                    };
                    this.listOfSpareParts.push(newRow);
                    this.listOfSpareParts = [...this.listOfSpareParts];

                }
            })
        }
        
    }
    // @description: get related dropdown values based on input
    search(event) {
        const input = event.detail.value.toLowerCase();
        const index = event.currentTarget.dataset.index;
        console.log('input in search==>'+input);
        this.getPriceSalesAreas(input);
        this.listOfSpareParts = [...this.listOfSpareParts];
        this.listOfSpareParts[index] = {
            ...this.listOfSpareParts[index],
            'PartNumber':null,
            'PartNumberAPI': null,
            'PartNumberDes': null,
            'PriceSalesArea': null,
            'claimable': false,
            'isPartComment': false,
            'showDescription' : false,
            'showDropDown': true,
            'errorMessage' : false,
            'searchInput': input,
        };
    }

    selectSearchResult(event) {
        const selectedValue = event.currentTarget.dataset.value;
        const index = event.currentTarget.dataset.index;
        const selectedSearchResult = this.pickListOrdered.find(
            (pickListOption) => pickListOption.WC_Spare_Part__r.Name == selectedValue
        );
        const duplicates = this.listOfSpareParts.filter(
            (listOfSparePart, i) => 
                listOfSparePart.PartNumber === selectedValue
        );
        if(duplicates.length > 0){
            console.error('Error: The selected PartNumber is already assigned to another spare part.');
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.label.SparePartError,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return;
        }
        this.listOfSpareParts = [...this.listOfSpareParts];
        this.listOfSpareParts[index] = {
            ...this.listOfSpareParts[index],
            'PartNumber': selectedSearchResult.WC_Spare_Part__r.Name,
            'PartNumberAPI': selectedSearchResult.WC_Spare_Part__r.Id,
            'PartNumberDes': selectedSearchResult.WC_Description__c,
            'PriceSalesArea': selectedSearchResult.Id,
            'claimable': selectedSearchResult.WC_Claimable__c,
            'CurrencyIsoCode': selectedSearchResult.CurrencyIsoCode,
            'isPartComment': true,
            'showDescription' : true,
            'showDropDown': false,
            'errorMessage' : true,
            'lookupError1' : false,
        };
        this.callSpareParts();
    }
    handleMouseout(){
        this.listOfSpareParts.forEach(record => {
            record.showDropDown = false;
            record.lookupError1 = record.searchInput.length > 0 && record.PartNumberAPI == null;
        });
    }
   
    
    createRow(event) {
        const index = event.target.dataset.index;
        const newArray =[];
        const newRow = {
            ClaimRepairId: null,
            PartNumber: null,
            PartNumberAPI : null,
            PriceSalesArea : null,
            Quantity: 1,
            Position: null,
            Section: null,
            claimable: false,
            isSectionComment: false,
            sectionComment: null,
            Defect: null,
            isDefectComment: false,
            defectComment: null,
            Repair: null,
            isRepairComment: false,
            repairComment: null,
            showDropDown : false,
            errorMessage: false,
            showDescription : false,
            lookupError1 : false,
        };
        for (let i = 0; i < this.listOfSpareParts.length; i++) { 
            newArray.push(this.listOfSpareParts[i]);
            if (i == index) {
                newArray.push(newRow); 
            }
        }
        this.listOfSpareParts = newArray; 
    }
    
    removeRow(event) {
        const index = event.target.dataset.index;
        console.log('## index==> '+index);
            if (this.listOfSpareParts[index].ClaimRepairId) {
                
                this.deleteclaimRepairData = [...this.deleteclaimRepairData,this.listOfSpareParts[index].ClaimRepairId];
            }
            this.listOfSpareParts = this.listOfSpareParts.filter((acc, i) => i != index);
            if(this.listOfSpareParts.length == 0){
                const newRow = {
                    ClaimRepairId: null,
                    PartNumber: null,
                    PartNumberAPI : null,
                    PriceSalesArea : null,
                    Quantity: 1,
                    Position: null,
                    Section: null,
                    claimable: false,
                    isSectionComment: false,
                    sectionComment: null,
                    Defect: null,
                    isDefectComment: false,
                    defectComment: null,
                    Repair: null,
                    isRepairComment: false,
                    repairComment: null,
                    showDropDown : false,
                    errorMessage: false
                };
                this.listOfSpareParts.push(newRow);
                this.listOfSpareParts = [...this.listOfSpareParts];
                this.callSpareParts();

            }else{
                this.callSpareParts();
            }
    }
    
    handleInputChange(event) {
        let fieldName = event.target.name;
        let value = event.target.value;
        const accessKey = event.target.dataset.index;
        this.listOfSpareParts = [...this.listOfSpareParts];
        const targetObj = this.codeComments.find(obj => obj.label === value); 

        if(fieldName == 'Section'){
            this.listOfSpareParts[accessKey] = {
                ...this.listOfSpareParts[accessKey],
                [fieldName]: targetObj.code,
                isSectionComment: true,
                sectionComment: targetObj.value,
                sectionId: value,
                sectionLabel: targetObj.description,
                showDescription : true
            };
        }
        else if(fieldName == 'Defect'){
            this.listOfSpareParts[accessKey] = {
                ...this.listOfSpareParts[accessKey],
                [fieldName]: targetObj.code,
                isDefectComment: true,
                defectComment: targetObj.value,
                defectId: value,
                defectLabel:targetObj.description,
                showDescription : true
            };
        }
        else if(fieldName == 'Repair'){
            this.listOfSpareParts[accessKey] = {
                ...this.listOfSpareParts[accessKey],
                [fieldName]: targetObj.code,
                isRepairComment: true,
                repairComment: targetObj.value,
                repairId: value,
                repairLabel:targetObj.description,
                showDescription : true
            };
        }else{
            this.listOfSpareParts[accessKey] = {
                ...this.listOfSpareParts[accessKey],
                [fieldName]: value
            };
        }
        

        this.listOfSpareParts.forEach(record => {
            record.errorMessage = record.PartNumber != null ? true: false;
        });
        this.callSpareParts();
    }
    
    

    callSpareParts() {
        const newArray = [];
        for (let i = 0; i < this.listOfSpareParts.length; i++) { 
            if(this.listOfSpareParts[i].PartNumber){
                newArray.push(this.listOfSpareParts[i]);
            }
            if(!this.listOfSpareParts[i].PartNumber && this.listOfSpareParts[i].ClaimRepairId){
                this.deleteclaimRepairData.push(this.listOfSpareParts[i].ClaimRepairId);
            }
        }
        const oEvent = new CustomEvent('listofsparesarts',
            {
                'detail': { sp: newArray ,priceSalesAreaList :this.priceSalesAreaList}
            }
        );
        this.dispatchEvent(oEvent);
    }
    
}