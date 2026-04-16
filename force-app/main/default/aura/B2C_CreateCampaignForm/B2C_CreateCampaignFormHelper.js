({
    insertCampaign : function(component,event,helper) {
        try{
            var waitingPanel = component.find('submitBtnSpinner');
            $A.util.addClass(waitingPanel, 'd-show');
            $A.util.removeClass(waitingPanel, 'd-none');
            component.set("v.isCampaignValid",true);
            
            var campaignName =component.get("v.campaignName");
            var countryCode=component.get("v.acc.BillingCountryCode");
            var prodSubCategory=component.get("v.selectRecordNameSubCat");
            if(prodSubCategory=='' || prodSubCategory==null || prodSubCategory=='Undefined')
            {
                prodSubCategory =component.get("v.ctnSubCategory");
            }
            console.log('Product Sub Category -->' +prodSubCategory);
            var prodCategory=component.get("v.ctnCategory");
            var campCategory= component.get("v.campCat.Campaign_Category__c");
            var prodCtn=component.get("v.selectRecordName");
            var voucherPercent=component.get("v.voucher.Country_Code__c");
            var description =component.get("v.description");
            var validFrom=component.get("v.validfrom");
            var validTill=component.get("v.validtill");
            var voucherMsg=component.get("v.voucherMsg");
            
            var campaignLabel = $A.get("$Label.c.B2C_Camapaign_Category");
            var successLabel = $A.get("$Label.c.B2C_Campaign_Success");
            var requiredLabel = $A.get("$Label.c.B2C_Fill_Required_Fields");
            var ctnRequiredLabel = $A.get("$Label.c.B2C_Fill_CTN_Msg");
            
            
            /* Evaluating all the fields before calling controller method */
            if(campCategory===campaignLabel) 
            {
                if((campaignName=='' ||campaignName==null) || (countryCode=='' ||countryCode==null) 
                   || (campCategory=='' ||campCategory==null)
                   || (voucherPercent=='' ||voucherPercent==null && voucherMsg =='')
                   || (description=='' ||description==null) || (validFrom=='' ||validFrom==null)
                   || (validTill=='' ||validTill==null))
                {
                    var waitingPanel = component.find('submitBtnSpinner');
                    $A.util.removeClass(waitingPanel, 'd-show');
                    $A.util.addClass(waitingPanel, 'd-none');
                    component.set("v.status", requiredLabel);
                    component.set("v.isCampaignValid",false);
                    //Newly Added
                    component.set("v.SuccessMsg",'');
                }
                else if((prodCategory=='' || prodCategory==null || prodCategory=='Undefined')&& (prodSubCategory=='' || prodSubCategory==null || prodSubCategory=='Undefined'))
                {
                    var waitingPanel = component.find('submitBtnSpinner');
                    $A.util.removeClass(waitingPanel, 'd-show');
                    $A.util.addClass(waitingPanel, 'd-none');
                    component.set("v.status", ctnRequiredLabel);
                    component.set("v.isCampaignValid",false);
                    //Newly Added
                    component.set("v.SuccessMsg",'');
                }
                    else{
                        
                        var action = component.get('c.insertCampaignforNBA');
                        action.setParams({
                            "CampaignName" :component.get("v.campaignName"),
                            "countryCode" :component.get("v.acc.BillingCountryCode"), 
                            "campaignCategory":component.get("v.campCat.Campaign_Category__c"), 
                            "productSubCategory":prodSubCategory, 
                            "productCategory":component.get("v.ctnCategory"),
                            "productCTN":component.get("v.selectRecordName"), 
                            "voucherPercent":component.get("v.voucher.Country_Code__c"), 
                            "validFrom":component.get("v.validfrom"), 
                            "validTill":component.get("v.validtill"),
                            "description":component.get("v.description"),
                        });
                        action.setCallback(this, function(response){
                            var state = response.getState();
                            if(component.isValid() && state==="SUCCESS"){ 
                                $A.util.addClass(waitingPanel, 'd-none');
                                $A.util.removeClass(waitingPanel, 'd-show'); 
                                var responseObj =response.getReturnValue();   
                                console.log('in helper responseObj:'+JSON.stringify(responseObj));
                                if(responseObj===successLabel)
                                {
                                    component.set("v.SuccessMsg",successLabel);
                                    component.set("v.campaignName",'');
                                    component.set("v.acc.BillingCountryCode",'');
                                    component.set("v.campCat.Campaign_Category__c",''); 
                                    component.set("v.selectRecordNameSubCat",''); 
                                    component.set("v.selectRecordName",'');
                                    component.set("v.voucher.Country_Code__c",'');
                                    component.set("v.validfrom",null); 
                                    component.set("v.validtill",null);
                                    component.set("v.description",'');
                                    component.set("v.status", '');
                                    component.set("v.hasCategory",false);
                                    //---- Newly Added to reset CTN data
                                    this.resetCTNData(component,event,helper);
                                    component.set("v.remainingChrName",255);
                                    component.set("v.remainingChrDescription",255);
                                    
                                }else{
                                    component.set("v.status", responseObj);
                                    component.set("v.SuccessMsg",'');
                                    $A.util.addClass(waitingPanel, 'd-none');
                                    $A.util.removeClass(waitingPanel, 'd-show'); 
                                }
                            }
                        })
                        $A.enqueueAction(action);
                    }
            }else if(campCategory!=campaignLabel)
            {
                if((campaignName=='' ||campaignName==null) || (countryCode=='' ||countryCode==null) 
                   || (campCategory=='' ||campCategory==null)
                   || (description=='' ||description==null))
                {
                    var waitingPanel = component.find('submitBtnSpinner');
                    $A.util.removeClass(waitingPanel, 'd-show');
                    $A.util.addClass(waitingPanel, 'd-none');
                    component.set("v.status", requiredLabel);
                    component.set("v.isCampaignValid",false);
                    //Newly Added
                    component.set("v.SuccessMsg",'');
                }
                else if((prodCategory=='' || prodCategory==null || prodCategory=='Undefined')&& (prodSubCategory=='' || prodSubCategory==null || prodSubCategory=='Undefined'))
                {
                    var waitingPanel = component.find('submitBtnSpinner');
                    $A.util.removeClass(waitingPanel, 'd-show');
                    $A.util.addClass(waitingPanel, 'd-none');
                    component.set("v.status", ctnRequiredLabel);
                    component.set("v.isCampaignValid",false);
                }
                    else{
                        var action = component.get('c.insertCampaignforNBA');
                        action.setParams({
                            "CampaignName" :component.get("v.campaignName"),
                            "countryCode" :component.get("v.acc.BillingCountryCode"), 
                            "campaignCategory":component.get("v.campCat.Campaign_Category__c"), 
                            "productSubCategory":prodSubCategory, 
                            "productCategory":component.get("v.ctnCategory"),
                            "productCTN":component.get("v.selectRecordName"), 
                            "voucherPercent":component.get("v.voucher.Country_Code__c"), 
                            "validFrom":component.get("v.validfrom"), 
                            "validTill":component.get("v.validtill"),
                            "description":component.get("v.description"),
                        });
                        action.setCallback(this, function(response){
                            var state = response.getState();
                            console.log('state****'+state);
                            if(component.isValid() && state==="SUCCESS"){ 
                                $A.util.addClass(waitingPanel, 'd-none');
                                $A.util.removeClass(waitingPanel, 'd-show'); 
                                var responseObj =response.getReturnValue();   
                                console.log('in helper responseObj:'+JSON.stringify(responseObj));
                                if(responseObj==successLabel)
                                {
                                    component.set("v.SuccessMsg",successLabel);
                                    component.set("v.campaignName",'');
                                    component.set("v.acc.BillingCountryCode",'');
                                    component.set("v.campCat.Campaign_Category__c",''); 
                                    component.set("v.selectRecordNameSubCat",''); 
                                    component.set("v.selectRecordName",'');
                                    component.set("v.voucher.Country_Code__c",'');
                                    component.set("v.validfrom",null); 
                                    component.set("v.validtill",null);
                                    component.set("v.description",'');
                                    component.set("v.status", '');
                                    component.set("v.hasCategory",false);
                                    //---- Newly Added to reset CTN data
                                    this.resetCTNData(component,event,helper);
                                    component.set("v.remainingChrName",255);
                                    component.set("v.remainingChrDescription",255);
                                    
                                }else{
                                    var selectedSubCat = component.get("v.selectRecordNameSubCat");
                                    if((selectedSubCat=='' || selectedSubCat==null || selectedSubCat=='Undefined') && ((prodCtn!='' && prodCtn!=null && prodCtn!='Undefined')))
                                    {
                                         component.set("v.subCatDisabled",true);
                                    }
                                    console.log('went to else condition');
                                    console.log(responseObj);
                                    component.set("v.status", responseObj);
                                    component.set("v.SuccessMsg",'');
                                    $A.util.addClass(waitingPanel, 'd-none');
                                    $A.util.removeClass(waitingPanel, 'd-show'); 
                                }
                            }
                        })
                        $A.enqueueAction(action);
                    }
            }
        }
        catch(e){
            console.log('e.message:'+e.message);
        }
    },
    fetchAllOptions :function(component,event,helper){
        try{
            console.log('In NBA Campaign Helper');
            var action = component.get("c.fetchPicklistOptions");
             action.setParams({
                 "objectName":"Account",
                 "fieldName":"BillingCountryCode",
             });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var result = response.getReturnValue();
                    var industryMap = [];
                    for(var key in result){
                        industryMap.push({key: key, value: result[key]});
                    }
                    component.set("v.industryMap", industryMap);
                }
            });
            $A.enqueueAction(action);
            
        }catch(e)
        {
            console.log('Exception on Load of Countries from Account Object',e.message);
        }
    },
    fetchCamapignCategory:function(component,event,helper)
    {
        try{
            console.log('In NBA Campaign Helper');
             var action = component.get("c.fetchPicklistOptions");
             action.setParams({
                 "objectName":"Recommendation",
                 "fieldName":"Campaign_Category__c",
             });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var result = response.getReturnValue();
                    var campCat = [];
                    for(var key in result){
                        campCat.push({key: key, value: result[key]});
                    }
                    component.set("v.campaignCategoryOption", campCat);
                }
            });
            $A.enqueueAction(action);
            
        }catch(e)
        {
            console.log('Exception at loading Campaign Category from Recommendation Object',e.message);
        }
    },
    otherCategorySelected:function(component,event,helper)
    {
        var campaignCategory = component.get("v.campCat.Campaign_Category__c");
        var voucher = component.find("voucherOptions");
        var validtill = component.find("validTill");
        var validfrom = component.find("validFrom");
        var country=component.find("CountryOption");
        var campaignLabel = $A.get("$Label.c.B2C_Camapaign_Category");
        if(campaignCategory !=campaignLabel)
        {
            component.set('v.setFieldsRequired',false);
            $A.util.removeClass(voucher, 'd-show');
            $A.util.addClass(voucher, 'd-none');
            $A.util.removeClass(validtill, 'd-show');
            $A.util.addClass(validtill, 'd-none');
            $A.util.removeClass(validfrom, 'd-show');
            $A.util.addClass(validfrom, 'd-none');
            $A.util.removeClass(country,'slds-col--padded slds-size_1-of-2');
            $A.util.addClass(country,'slds-col--padded slds-size_1-of-1');
            
        }else if(campaignCategory ==campaignLabel)
        {
            component.set('v.setFieldsRequired',true);
            component.set('v.validfrom','');
            component.set('v.validtill','');
            component.set('v.voucher.Country_Code__c','');
            $A.util.addClass(voucher, 'd-show');
            $A.util.removeClass(voucher, 'd-none');
            $A.util.addClass(validtill, 'd-show');
            $A.util.removeClass(validtill, 'd-none');
            $A.util.addClass(validfrom, 'd-show');
            $A.util.removeClass(validfrom, 'd-none');
            $A.util.addClass(country,'slds-col--padded slds-size_1-of-2');
            $A.util.removeClass(country,'slds-col--padded slds-size_1-of-1');
        }
    },
    
    loadVouchers :function(component,event,helper)
    {
         var validFrom=component.get("v.validfrom");
        var validTill=component.get("v.validtill");
        component.set("v.voucherDisabled",false);
        component.set("v.subCatDisabled",false);
        var country = component.get("v.acc.BillingCountryCode");
        var validVoucherLabel = $A.get("$Label.c.B2C_Valid_Voucher_Msg");
        var noVoucherFoundLabel = $A.get("$Label.c.B2C_Voucher_Not_Found");
        var dateValidationLabel =$A.get("$Label.c.B2C_ValidTill_Date_Validation");
        console.log('Date Validation-->'+dateValidationLabel);
        console.log('on change of picklist-->',country);
        component.set("v.selectedCountry",country);
        if((country!='' && country!=null) && (validFrom!=null && validFrom!='') && (validTill!='' && validTill!=null))
        {
                if(validTill>=validFrom)
                {
                var action = component.get("c.fetchVoucherCode");
                action.setParams({
                    "selectedCountry" : country,
                    "voucherFrom" : component.get("v.validfrom"),
                    "voucherTill" : component.get("v.validtill"),
                });
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var result = response.getReturnValue();
                        console.log("Result voucher load-->"+result);
                        var voucherMap =  response.getReturnValue();
                        console.log("Voucher Map2->"+voucherMap.length);
                        if(voucherMap.length===0)
                        {
                            component.set("v.voucherMsg",noVoucherFoundLabel);
                            component.set("v.voucherList", "");
                        }
                        else{ 	
                            component.set("v.voucherList", voucherMap);
                            component.set("v.voucherMsg","");
                            component.set("v.dateValidation","");
                        }
                    }
                });
                $A.enqueueAction(action);
                }else{
                    component.set("v.dateValidation",dateValidationLabel);
                    console.log('Till date should be greater than from date');
                }     
       }else
       {
           component.set("v.voucherMsg",validVoucherLabel);
           component.set("v.voucherList", "");
       }
    },
    handleVoucherDateChange :function(component,event,helper)
    {
        var country = component.get("v.acc.BillingCountryCode");
        var validFrom=component.get("v.validfrom");
        var validTill=component.get("v.validtill");
        if((validFrom!=null && validFrom!='') && (validTill!='' && validTill!=null) && (country!='' && country!=null && country!='None'))
        {
            this.loadVouchers(component, event, helper);  
        }
    },
    searchCTN : function(component,event,helper)
    {
        var searchText = document.getElementById(component.getGlobalId() + "_myctninput").value;
        var resultBox = component.find('resultBox');
        var country = component.get("v.acc.BillingCountryCode");
        component.set("v.LoadingText", true);
        if(searchText.length > 0) {
            $A.util.addClass(resultBox, 'slds-is-open');
            console.log('Open AddClass');
        }
        else {
            $A.util.removeClass(resultBox, 'slds-is-open');
            console.log('Open removeclass');
        }
        var action = component.get("c.getResults");
        action.setParams({
            "value" : searchText,
            "ObjectName" : component.get("v.objectName"),
            "fieldName" : component.get("v.fieldName"),
            "selectedCountry" :country,
            "searchedFor":"ProductCTN",
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS") {
                console.log('--> CTN');
                console.log(response.getReturnValue());
                component.set("v.searchRecords", response.getReturnValue());
                
                if(component.get("v.searchRecords").length == 0) {
                    console.log('000000');
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                    errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
            component.set("v.LoadingText", false);
        });
        $A.enqueueAction(action);
    },
    setSelectedCTN : function(component,event,helper)
    {
        component.set("v.subCatDisabled",true);
        var currentText = event.currentTarget.id;
        console.log('currentText CTN-->'+currentText);
        var lookupIcon = component.find("ctnLookupIcon");
        $A.util.removeClass(lookupIcon, 'lookupIcon');
        $A.util.addClass(lookupIcon, 'd-none');
        var country = component.get("v.acc.BillingCountryCode");
        var resultBox = component.find('resultBox');
        $A.util.removeClass(resultBox, 'slds-is-open');
        component.set("v.selectRecordName", event.currentTarget.dataset.name);
        component.set("v.hasCategory",true);
        component.set("v.ctnSubCategory",event.currentTarget.dataset.subcat);
        component.set("v.ctnCategory",event.currentTarget.dataset.cat);
        component.set("v.selectRecordId", currentText);
    },
    setSelectedSubCat : function(component,event,helper)
    {
        var currentText = event.currentTarget.id;
        var resultBox = component.find('resultBoxSubCat');
        $A.util.removeClass(resultBox, 'slds-is-open');
        //component.set("v.selectRecordName", currentText);
        component.set("v.selectRecordNameSubCat", event.currentTarget.dataset.name);
        component.set("v.selectRecordIdSubCat", currentText);
        component.find('userinputSubCat').set("v.readonly", true);
    },
    searchSubCategory : function(component,event,helper)
    {
        var currentText = event.getSource().get("v.value");
        console.log('currentText -->' +currentText);
        var resultBox = component.find('resultBoxSubCat');
        var country = component.get("v.acc.BillingCountryCode");
        console.log('Country in SubCategory -->' +country);
        component.set("v.LoadingTexSubtCat", true);
        if(currentText.length > 0) {
            $A.util.addClass(resultBox, 'slds-is-open');
        }
        else {
            $A.util.removeClass(resultBox, 'slds-is-open');
        }
        var action = component.get("c.getResults");
        action.setParams({
            "value" : currentText,
            "ObjectName" : component.get("v.objectNameSubCat"),
            "fieldName" : component.get("v.fieldNameSubCat"),
            "selectedCountry" :country, 
             "searchedFor":"ProductSubCategory",
        });
        
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS") {
                component.set("v.searchRecordsSubCat", response.getReturnValue());
                if(component.get("v.searchRecordsSubCat").length == 0) {
                    console.log('000000');
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                    errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
            component.set("v.LoadingTextSubCat", false);
        });
        
        $A.enqueueAction(action);
    },
    
    resetCTNData : function(component,event,helper){
        var lookupIcon = component.find("ctnLookupIcon");
        $A.util.addClass(lookupIcon, 'lookupIcon');
        $A.util.removeClass(lookupIcon, 'd-none');
        component.set("v.selectRecordName", "");
        component.set("v.selectRecordId", "");
        component.set("v.hasCategory",false);
        component.set("v.ctnSubCategory","");
        component.set("v.ctnCategory","");
        component.set("v.subCatDisabled",false);
    },
    resetSubCategoryData :function(component,event,helper){
        var lookupIcon = component.find("subCategoryLookupIcon");
        $A.util.addClass(lookupIcon, 'lookupIcon');
        $A.util.removeClass(lookupIcon, 'd-none');
        component.set("v.selectRecordNameSubCat", "");
        component.set("v.selectRecordIdSubCat", "");
        component.set("v.subCatDisabled",false);
       
    },
    calculateNameLength :function(component,event,helper){
        var val = component.find("campName").get('v.value');
        component.set("v.remainingChrName", 255-val.length);
    },
    calculateDescriptionLength :function(component,event,helper){
        var val = component.find("campDescription").get('v.value');
        component.set("v.remainingChrDescription", 255-val.length);
    }
})