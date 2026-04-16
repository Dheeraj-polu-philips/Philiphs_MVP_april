({
    doInit : function(component, event, helper) {
		helper.getRequestIntake(component, event, helper);
        helper.getPiklistValues(component, event, helper);
        var showCTNRows = [
            {"ArticleNumber" : "", "AddCTNs" : "", "RemoveCTNs" : "", "AssignedCTNs" : ""}
        ];
        component.set("v.showCTNRows", showCTNRows);
        
        var showTranslationRows = [
            {"ArticleNumber" : "", "Langauges" : "", "AvailableTranslations" : ""}
        ];
        component.set("v.showTranslationRows", showTranslationRows);
	},
    
	handleComponentEvent : function(component, event, helper) {
        component.set("v.isLoading", true);
        var requestType = component.get("v.requestType");
		var selectedRecordGetFromEvent = event.getParam("recordByEvent");
        var rowNumber = parseInt(selectedRecordGetFromEvent.rowNumber);
        if(selectedRecordGetFromEvent != null && selectedRecordGetFromEvent.Id != null) {
            // handle article number existence.
            var isExists = selectedRecordGetFromEvent.isExists;
            if(isExists) {
                var msg = "Request already available for this article. Please search different article";
                helper.showToast(component, event, "warning", "Alert !!", msg);
                return;
            } else {
                var articleNumbers = component.get("v.articleNumbers");
                var articleNo = selectedRecordGetFromEvent.ArticleNumber;
                if(articleNumbers != null && !articleNumbers.includes(articleNo)) {
                    articleNumbers[(rowNumber)]= articleNo;
                    component.set("v.articleNumbers", articleNumbers);
                }
            }
            
            component.set("v.kavRecordId" , selectedRecordGetFromEvent.Id);
            
            if(requestType == 'Content Modification') {
                component.set("v.articleNumberCM", selectedRecordGetFromEvent.ArticleNumber);
            }
            if(rowNumber != undefined) {
                if(requestType == 'Add or Remove CTNs') {
                    var showCTNRows = component.get("v.showCTNRows");
                    if(selectedRecordGetFromEvent.All_CTN_Information__c != null && selectedRecordGetFromEvent.All_CTN_Information__c != undefined && selectedRecordGetFromEvent.All_CTN_Information__c != "") {
                        showCTNRows[rowNumber]["AssignedCTNs"] = selectedRecordGetFromEvent.All_CTN_Information__c;
                    } else {
                        showCTNRows[rowNumber]["AssignedCTNs"] = "There are no CTNs assigned to this article";
                    }
                    component.set("v.showCTNRows", showCTNRows);
                }
            }
            console.log("rowNumber handleComponentEvent >> " + rowNumber);
            helper.getRecordTypeName(component, event, helper, rowNumber);
        }
	},
    
    handleTranslationNeeded : function (component, event, helper) {
        var isTraslationNeeded = component.get('v.isTraslationNeeded');
        component.set('v.isTraslationNeeded', !isTraslationNeeded);
    },
    
    handleSaveCM : function (component, event, helper) {
        helper.updateRequestIntakeCM(component, event, helper);
    },
    
    handleSaveCTNs : function (component, event, helper) {
        helper.updateRequestIntakeCTNs(component, event, helper);
    },
    
    handleSaveTranslation : function (component, event, helper) {
        helper.updateRequestIntakeTranslations(component, event, helper);
    },
    
    removeRow : function (component, event, helper) {
        // var indexNo = parseInt(event.currentTarget.dataset.record);
        var numberOfCTNRows = parseInt(component.get("v.numberOfCTNRows"));
        if(numberOfCTNRows > 0) {
            var showCTNRows = component.get("v.showCTNRows");
            var articleNumbers = component.get("v.articleNumbers");
            if(numberOfCTNRows != 0) {
                component.set("v.numberOfCTNRows", (numberOfCTNRows-1));
                showCTNRows.pop();
                articleNumbers.pop();
            }
            component.set("v.showCTNRows", showCTNRows);
            component.set("v.articleNumbers", articleNumbers);
        }
        
    },
    
    addRow : function (component, event, helper) {
        var numberOfCTNRows = parseInt(component.get("v.numberOfCTNRows"));
        if(numberOfCTNRows < 19) {
            component.set("v.numberOfCTNRows", (numberOfCTNRows+1));
            var showCTNRows = component.get("v.showCTNRows");
            showCTNRows.push({"ArticleNumber" : "", "AddCTNs" : "", "RemoveCTNs" : "", "AssignedCTNs" : ""});
            component.set("v.showCTNRows", showCTNRows);
        }
    },
    
    addRowTransltion : function (component, event, helper) {
        var numberOfCTNRows = parseInt(component.get("v.numberOfCTNRows"));
        if(numberOfCTNRows < 19) {
            component.set("v.numberOfCTNRows", (numberOfCTNRows+1));
            var showTranslationRows = component.get("v.showTranslationRows");
            showTranslationRows.push({"ArticleNumber" : "", "Langauges" : "", "AvailableTranslations" : ""});
            component.set("v.showTranslationRows", showTranslationRows);
        }
    },
    
    removeRowTransltion : function (component, event, helper) {
        var numberOfCTNRows = parseInt(component.get("v.numberOfCTNRows"));
        if(numberOfCTNRows > 0) {
            var showTranslationRows = component.get("v.showTranslationRows");
            var articleNumbers = component.get("v.articleNumbers");
            if(numberOfCTNRows != 0) {
                component.set("v.numberOfCTNRows", (numberOfCTNRows-1));
                showTranslationRows.pop();
                articleNumbers.pop();
            }
            component.set("v.showTranslationRows", showTranslationRows);
            component.set("v.articleNumbers", articleNumbers);
        }     
    },
    
    handleComponentEventMP : function(component, event, helper) {
        component.set("v.isLoading", true);
		var selectedRecordGetFromEventMP = event.getParam("recordByEventMP");
        if(selectedRecordGetFromEventMP != null && selectedRecordGetFromEventMP.Name != null) {
            var indexVal = parseInt(selectedRecordGetFromEventMP.indexVal);
            var showCTNRows = component.get("v.showCTNRows");
            var alreadyHavingValue = "";
            var newValue = "";
            var requestType = selectedRecordGetFromEventMP.requestType;
            if(requestType == "AddCTNs") {
                alreadyHavingValue = showCTNRows[indexVal]["AddCTNs"];
                if(alreadyHavingValue != undefined && alreadyHavingValue.length > 2) {
                    newValue = alreadyHavingValue + ", " + selectedRecordGetFromEventMP.Name;
                } else {
                    newValue =  selectedRecordGetFromEventMP.Name;
                }
                showCTNRows[indexVal]["AddCTNs"] = newValue;
            }
            if(requestType == "RemoveCTNs") {
                alreadyHavingValue = showCTNRows[indexVal]["RemoveCTNs"];
                if(alreadyHavingValue != undefined && alreadyHavingValue.length > 2) {
                    newValue = alreadyHavingValue + ", " + selectedRecordGetFromEventMP.Name;
                } else {
                    newValue =  selectedRecordGetFromEventMP.Name;
                }
                showCTNRows[indexVal]["RemoveCTNs"] = newValue;
            }
            component.set("v.showCTNRows", showCTNRows);
            console.log(showCTNRows[indexVal]);
        }
        component.set("v.isLoading", false);
	},
    
    handleLanguageChange: function (component, event, helper) {
        //Get the Selected values   
        var selectedValues = event.getParam("value");
        var indexValue = parseInt(event.getSource().get("v.name"));
        var showTranslationRows = component.get("v.showTranslationRows");
        var translations = component.get("v.translations");
        var availableTranslations = [];
        for(var i=0; i <translations; i++) {
            availableTranslations.push(translations[i].Language);
        }
        for(var i = 1; i <= showTranslationRows; i++) {
            if(i == indexValue) {
                showTranslationRows[i].Langauges = selectedValues;
            }
        }
        component.set("v.showTranslationRows", showTranslationRows);
        
    },
})