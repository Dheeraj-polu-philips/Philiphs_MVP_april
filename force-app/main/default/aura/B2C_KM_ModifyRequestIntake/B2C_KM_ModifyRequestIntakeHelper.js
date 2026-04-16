({
	getRecordTypeName : function(component, event, helper, rowNumber) {
        
		var action = component.get("c.GetRecordTypeName");
        action.setParams({
            'recordId': component.get("v.kavRecordId"),
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                if(storeResponse == null) {
                    component.set("v.isBlankRT" , true);
                } else {
                    component.set("v.isBlankRT" , false);
                }
                setTimeout(function(){
                    component.set("v.isLoading", false);
                }, 2000);
                var recordDetialRI = component.get("v.recordDetialRI");
                if(recordDetialRI.B2C_KM_Request_Type__c == 'Request Translations') {
                    this.getArticleTranslations(component, event, rowNumber);
                }
            } else {
                component.set("v.isLoading", false);
                console.log('>>> ' + state);
                console.log(response.getError());
            }
        }); 
        $A.enqueueAction(action);
	},
    
    updateRequestIntakeCM : function(component, event, helper) {
        if(component.get("v.ModificationText") == null || component.get("v.ModificationText") == '' ) {
            var msg = 'Provide modification details to complete this request.';
            this.showToast(component, event, "warning", "Alert !!", msg);
            return;
        }
        var recordDetialRI = component.get("v.recordDetialRI");
        recordDetialRI.B2C_KM_Modification_details__c = component.get("v.ModificationText");
        recordDetialRI.B2C_KM_Knowledge_Article_Id__c = component.get("v.kavRecordId");
        recordDetialRI.B2C_KM_Article_Number_1__c = component.get("v.articleNumberCM");	
        component.set("v.recordDetialRI", recordDetialRI);
        this.updateRequestIntake(component, event);
	},
    
    updateRequestIntakeCTNs : function(component, event, helper) {
        // SET values for each field.
        var showCTNRows = component.get("v.showCTNRows");
        for(var i=0; i<showCTNRows.length; i++) {
            if(showCTNRows[i].ArticleNumber == null || showCTNRows[i].ArticleNumber == '' || showCTNRows[i].ArticleNumber == undefined) {
                var msg = 'Select an article in all the rows.';
                this.showToast(component, event, "warning", "Alert !!", msg);
                return;
            }
            
            var isCTNsAvailable = false;
            if(showCTNRows[i].AddCTNs != null && showCTNRows[i].AddCTNs != '' && showCTNRows[i].AddCTNs != undefined) {
                isCTNsAvailable = true;
            }
            if(showCTNRows[i].RemoveCTNs != null && showCTNRows[i].RemoveCTNs != '' && showCTNRows[i].RemoveCTNs != undefined) {
                isCTNsAvailable = true;
            }
            
            if(!isCTNsAvailable) {
                var msg = 'It seems it is incomplete request, please Add/Remove CTNs at row number ' + (i+1) + '.';
                this.showToast(component, event, "warning", "Alert !!", msg);
                return;
            }
        }
        this.blankAllCTNs(component, event);
        var recordDetialRI = component.get("v.recordDetialRI");
        for(var i=0; i<showCTNRows.length; i++) {
            if(i == 0) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_1__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_1__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_1__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_1__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_1__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_1__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_1__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_1__c = "";
                }
            }
            if(i == 1) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_2__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_2__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_2__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_2__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_2__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_2__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_2__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_2__c = "";
                }
            }
            if(i == 2) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_3__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_3__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_3__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_3__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_3__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_3__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_3__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_3__c = "";
                }
            }
            if(i == 3) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_4__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_4__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_4__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_4__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_4__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_4__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_4__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_4__c = "";
                }
            }
            if(i == 4) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_5__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_5__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_5__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_5__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_5__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_5__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_5__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_5__c = "";
                }
            }
            if(i == 5) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_6__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_6__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_6__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_6__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_6__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_6__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_6__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_6__c = "";
                }
            }
            if(i == 6) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_7__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_7__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_7__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_7__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_7__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_7__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_7__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_7__c = "";
                }
            }
            if(i == 7) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_8__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_8__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_8__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_8__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_8__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_8__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_8__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_8__c = "";
                }
            }
            if(i == 8) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_9__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_9__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_9__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_9__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_9__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_9__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_9__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_9__c = "";
                }
            }
            if(i == 9) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_10__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_10__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_10__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_10__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_10__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_10__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_10__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_10__c = "";
                }
            }
            if(i == 10) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_11__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_11__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_11__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_11__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_11__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_11__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_11__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_11__c = "";
                }
            }
            if(i == 11) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_12__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_12__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_12__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_12__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_12__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_12__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_12__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_12__c = "";
                }
            }
            if(i == 12) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_13__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_13__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_13__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_13__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_13__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_13__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_13__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_13__c = "";
                }
            }
            if(i == 13) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_14__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_14__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_14__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_14__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_14__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_14__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_14__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_14__c = "";
                }
            }
            if(i == 14) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_15__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_15__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_15__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_15__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_15__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_15__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_15__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_15__c = "";
                }
            }
            if(i == 15) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_16__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_16__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_16__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_16__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_16__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_16__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_16__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_16__c = "";
                }
            }
            if(i == 16) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_17__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_17__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_17__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_17__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_17__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_17__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_17__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_17__c = "";
                }
            }
            if(i == 17) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_18__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_18__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_18__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_18__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_18__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_18__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_18__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_18__c = "";
                }
            }
            if(i == 18) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_19__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_19__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_19__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_19__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_19__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_19__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_19__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_19__c = "";
                }
            }
            if(i == 19) {
                if(showCTNRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Article_Number_20__c = showCTNRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Add_CTNs_20__c = showCTNRows[i].AddCTNs;
                    recordDetialRI.B2C_KM_Remove_CTNs_20__c = showCTNRows[i].RemoveCTNs;
                    recordDetialRI.B2C_KM_Assigned_CTNs_20__c = showCTNRows[i].AssignedCTNs;
                } else {
                    recordDetialRI.B2C_KM_Article_Number_20__c = "";
                    recordDetialRI.B2C_KM_Add_CTNs_20__c = "";
                    recordDetialRI.B2C_KM_Remove_CTNs_20__c = "";
                    recordDetialRI.B2C_KM_Assigned_CTNs_20__c = "";
                }
            }
            
        }
        component.set("v.recordDetialRI", recordDetialRI);
        this.updateRequestIntake(component, event);
	},
    
    blankAllCTNs : function(component, event, helper) {
        // SET values for each field.
        var recordDetialRI = component.get("v.recordDetialRI");
        
        recordDetialRI.B2C_KM_Article_Number_1__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_1__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_1__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_2__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_2__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_2__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_3__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_3__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_3__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_4__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_4__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_4__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_5__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_5__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_5__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_6__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_6__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_6__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_7__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_7__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_7__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_8__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_8__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_8__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_9__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_9__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_9__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_10__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_10__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_10__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_11__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_11__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_11__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_12__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_12__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_12__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_13__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_13__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_13__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_14__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_14__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_14__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_15__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_15__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_15__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_16__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_16__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_16__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_17__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_17__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_17__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_18__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_18__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_18__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_19__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_19__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_19__c = "";
        
        recordDetialRI.B2C_KM_Article_Number_20__c = "";
        recordDetialRI.B2C_KM_Add_CTNs_20__c = "";
        recordDetialRI.B2C_KM_Remove_CTNs_20__c = "";
        
        component.set("v.recordDetialRI", recordDetialRI);
	},
    
    updateRequestIntakeTranslations : function(component, event, helper) {
        // SET values for each field.
        var showTranslationRows = component.get("v.showTranslationRows");
        for(var i=0; i<showTranslationRows.length; i++) {
            if(showTranslationRows[i].ArticleNumber == null || showTranslationRows[i].ArticleNumber == '' || showTranslationRows[i].ArticleNumber == undefined) {
                var msg = 'Select an article in all the rows.';
                this.showToast(component, event, "warning", "Alert !!", msg);
                return;
            }
            if(showTranslationRows[i].Langauges == null || showTranslationRows[i].Langauges == '' || showTranslationRows[i].Langauges == undefined) {
                var msg = 'Select translation languages for each article.';
                this.showToast(component, event, "warning", "Alert !!", msg);
                return;
            }
        }
        this.blankAllTranslation(component, event);
        var recordDetialRI = component.get("v.recordDetialRI");
        for(var i=0; i<showTranslationRows.length; i++) {
            if(i == 0) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_1__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_1__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_1__c = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_1__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_1__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_1__c = "";
                }
            } 
            if(i == 1) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_2__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_2__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_2__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_2__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_2__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_2__c = "";
                }
            } 
            if(i == 2) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_3__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_3__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_3__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_3__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_3__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_3__c = "";
                }
            }
            if(i == 3) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_4__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_4__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_4__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_4__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_4__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_4__c = "";
                }
            }
            if(i == 4) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_5__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_5__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_5__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_5__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_5__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_5__c = "";
                }
            }
            if(i == 5) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_6__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_6__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_6__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_6__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_6__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_6__c = "";
                }
            }
            if(i == 6) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_7__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_7__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_7__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_7__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_7__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_7__c = "";
                }
            }
            if(i == 7) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_8__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_8__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_8__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_8__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_8__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_8__c = "";
                }
            }
            if(i == 8) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_9__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_9__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_9__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_9__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_9__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_9__c = "";
                }
            }
            if(i == 9) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_10__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_10__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_10__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_10__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_10__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_10__c = "";
                }
            }
            if(i == 10) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_11__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_11__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_11__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_11__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_11__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_11__c = "";
                }
            }
            if(i == 11) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_12__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_12__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_12__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_12__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_12__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_12__c = "";
                }
            }
            if(i == 12) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_13__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_13__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_13__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_13__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_13__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_13__c = "";
                }
            }
            if(i == 13) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_14__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_14__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_14__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_14__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_14__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_14__c = "";
                }
            }
            if(i == 14) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_15__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_15__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_15__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_15__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_15__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_15__c = "";
                }
            }
            if(i == 15) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_16__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_16__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_16__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_16__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_16__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_16__c = "";
                }
            }
            if(i == 16) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_17__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_17__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_17__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_17__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_17__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_17__c = "";
                }
            }
            if(i == 17) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_18__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_18__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_18__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_18__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_18__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_18__c = "";
                }
            }
            if(i == 18) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_19__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_19__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_19__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_19__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_19__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_19__c = "";
                }
            }
            if(i == 19) {
                if(showTranslationRows[i].ArticleNumber != '') {
                    recordDetialRI.B2C_KM_Translation_Article_Number_20__c = showTranslationRows[i].ArticleNumber;
                    recordDetialRI.B2C_KM_Translation_Language_20__c = (showTranslationRows[i].Langauges).join(";");
                    recordDetialRI.B2C_KM_Available_Translations_20__c  = showTranslationRows[i].AvailableTranslations;
                } else {
                    recordDetialRI.B2C_KM_Translation_Article_Number_20__c = "";
                    recordDetialRI.B2C_KM_Translation_Language_20__c = "";
                    recordDetialRI.B2C_KM_Available_Translations_20__c = "";
                }
            }
            
        }
        component.set("v.recordDetialRI", recordDetialRI);
        this.updateRequestIntake(component, event);
        
	},
    
    blankAllTranslation : function(component, event, helper) {
        // SET values for each field.
        var recordDetialRI = component.get("v.recordDetialRI");
        
        recordDetialRI.B2C_KM_Translation_Article_Number_1__c = "";
        recordDetialRI.B2C_KM_Translation_Language_1__c = "";
        recordDetialRI.B2C_KM_Available_Translations_1__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_2__c = "";
        recordDetialRI.B2C_KM_Translation_Language_2__c = "";
        recordDetialRI.B2C_KM_Available_Translations_2__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_3__c = "";
        recordDetialRI.B2C_KM_Translation_Language_3__c = "";
        recordDetialRI.B2C_KM_Available_Translations_3__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_4__c = "";
        recordDetialRI.B2C_KM_Translation_Language_4__c = "";
        recordDetialRI.B2C_KM_Available_Translations_4__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_5__c = "";
        recordDetialRI.B2C_KM_Translation_Language_5__c = "";
        recordDetialRI.B2C_KM_Available_Translations_5__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_6__c = "";
        recordDetialRI.B2C_KM_Translation_Language_6__c = "";
        recordDetialRI.B2C_KM_Available_Translations_6__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_7__c = "";
        recordDetialRI.B2C_KM_Translation_Language_7__c = "";
        recordDetialRI.B2C_KM_Available_Translations_7__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_8__c = "";
        recordDetialRI.B2C_KM_Translation_Language_8__c = "";
        recordDetialRI.B2C_KM_Available_Translations_8__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_9__c = "";
        recordDetialRI.B2C_KM_Translation_Language_9__c = "";
        recordDetialRI.B2C_KM_Available_Translations_9__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_10__c = "";
        recordDetialRI.B2C_KM_Translation_Language_10__c = "";
        recordDetialRI.B2C_KM_Available_Translations_10__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_11__c = "";
        recordDetialRI.B2C_KM_Translation_Language_11__c = "";
        recordDetialRI.B2C_KM_Available_Translations_11__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_12__c = "";
        recordDetialRI.B2C_KM_Translation_Language_12__c = "";
        recordDetialRI.B2C_KM_Available_Translations_12__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_13__c = "";
        recordDetialRI.B2C_KM_Translation_Language_13__c = "";
        recordDetialRI.B2C_KM_Available_Translations_13__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_14__c = "";
        recordDetialRI.B2C_KM_Translation_Language_14__c = "";
        recordDetialRI.B2C_KM_Available_Translations_14__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_15__c = "";
        recordDetialRI.B2C_KM_Translation_Language_15__c = "";
        recordDetialRI.B2C_KM_Available_Translations_15__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_16__c = "";
        recordDetialRI.B2C_KM_Translation_Language_16__c = "";
        recordDetialRI.B2C_KM_Available_Translations_16__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_17__c = "";
        recordDetialRI.B2C_KM_Translation_Language_17__c = "";
        recordDetialRI.B2C_KM_Available_Translations_17__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_18__c = "";
        recordDetialRI.B2C_KM_Translation_Language_18__c = "";
        recordDetialRI.B2C_KM_Available_Translations_18__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_19__c = "";
        recordDetialRI.B2C_KM_Translation_Language_19__c = "";
        recordDetialRI.B2C_KM_Available_Translations_19__c = "";
        
        recordDetialRI.B2C_KM_Translation_Article_Number_20__c = "";
        recordDetialRI.B2C_KM_Translation_Language_20__c = "";
        recordDetialRI.B2C_KM_Available_Translations_20__c = "";
                
        component.set("v.recordDetialRI", recordDetialRI);
        
	},
    
    updateRequestIntake : function(component, event) {
        component.set("v.isLoading", true);
        var action = component.get("c.UpdateRequestIntake");
        action.setParams({
            "recordDetails": component.get("v.recordDetialRI")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                if(storeResponse == 'success') {
                    this.showToast(component, event, "success", "Success!", "Record updated successfully");
                } else {
                    console.log(storeResponse);
                    this.showToast(component, event, "error", "Error!", storeResponse);
                }
                component.set("v.isLoading", false);
            } else {
                component.set("v.isLoading", false);
                this.showToast(component, event, "error", "Error!", "Something went wrong. Please contact to your system admin !!");
                console.log('>>> ' + state);
                console.log(response.getError());
            }
        }); 
        $A.enqueueAction(action);
    },
    
    getPiklistValues : function(component, event, helper) {
        var action = component.get("c.getPiklistValues");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS"){
                var result = response.getReturnValue();
                var plValues = [];
                for (var i = 0; i < result.length; i++) {
                    if(result[i] != 'English') {
                        plValues.push({
                            label: result[i],
                            value: result[i]
                        });
                    }
                }
                component.set("v.languageList", plValues);
            }
        });
        $A.enqueueAction(action);
    },
    
    getRequestIntake : function(component, event, helper) {
        component.set("v.isLoading", true);
        var action = component.get("c.GetRequestIntake");
        action.setParams({
            'recordId': component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                component.set("v.requestType", storeResponse.B2C_KM_Request_Type__c);
                component.set("v.statusRI", storeResponse.B2C_KM_Status__c);
                
                if(storeResponse.B2C_KM_Request_Type__c == 'Content Modification') {
                    component.set("v.ModificationText", storeResponse.B2C_KM_Modification_details__c);
                    component.set("v.kavRecordId", storeResponse.B2C_KM_Knowledge_Article_Id__c);
                    component.set("v.articleNumberCM", storeResponse.B2C_KM_Article_Number_1__c);
                    component.set("v.recordDetialRI", storeResponse);
                }
                
                if(storeResponse.B2C_KM_Request_Type__c == 'Add or Remove CTNs') {
                    component.set("v.recordDetialRI", storeResponse);
                    this.setRICTNsValue(component, event);
                }
                
                if(storeResponse.B2C_KM_Request_Type__c == 'Request Translations') {
                    component.set("v.isTraslationNeeded", true);
                    storeResponse.B2C_KM_Translations_Needed__c = true;
                    component.set("v.recordDetialRI", storeResponse);
                    this.setRITranslationValue(component, event);
                }
                
            } else {
                component.set("v.isLoading", false);
                component.set("v.recordDetialRI", null);
                component.set("v.requestType", "");
                console.log('>>> ' + state);
                console.log(response.getError());
            }
        }); 
        $A.enqueueAction(action);
	},
    
    setRICTNsValue : function(component, event) {
        // SET values for each field.
        var recordDetialRI = component.get("v.recordDetialRI");
        var showCTNRows = component.get("v.showCTNRows");
        
        if(recordDetialRI.B2C_KM_Article_Number_1__c != null && recordDetialRI.B2C_KM_Article_Number_1__c != '') {
            showCTNRows[0].ArticleNumber = recordDetialRI.B2C_KM_Article_Number_1__c;
            showCTNRows[0].AddCTNs = recordDetialRI.B2C_KM_Add_CTNs_1__c;
            showCTNRows[0].RemoveCTNs = recordDetialRI.B2C_KM_Remove_CTNs_1__c;
            showCTNRows[0].AssignedCTNs = recordDetialRI.B2C_KM_Assigned_CTNs_1__c;
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_2__c != null && recordDetialRI.B2C_KM_Article_Number_2__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_2__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_2__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_2__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_2__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_3__c != null && recordDetialRI.B2C_KM_Article_Number_3__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_3__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_3__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_3__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_3__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_4__c != null && recordDetialRI.B2C_KM_Article_Number_4__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_4__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_4__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_4__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_4__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_5__c != null && recordDetialRI.B2C_KM_Article_Number_5__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_5__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_5__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_5__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_5__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_6__c != null && recordDetialRI.B2C_KM_Article_Number_6__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_6__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_6__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_6__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_6__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_7__c != null && recordDetialRI.B2C_KM_Article_Number_7__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_7__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_7__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_7__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_7__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_8__c != null && recordDetialRI.B2C_KM_Article_Number_8__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_8__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_8__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_8__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_8__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_9__c != null && recordDetialRI.B2C_KM_Article_Number_9__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_9__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_9__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_9__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_9__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_10__c != null && recordDetialRI.B2C_KM_Article_Number_10__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_10__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_10__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_10__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_10__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_11__c != null && recordDetialRI.B2C_KM_Article_Number_11__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_11__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_11__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_11__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_11__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_12__c != null && recordDetialRI.B2C_KM_Article_Number_12__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_12__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_12__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_12__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_12__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_13__c != null && recordDetialRI.B2C_KM_Article_Number_13__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_13__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_13__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_13__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_13__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_14__c != null && recordDetialRI.B2C_KM_Article_Number_14__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_14__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_14__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_14__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_14__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_15__c != null && recordDetialRI.B2C_KM_Article_Number_15__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_15__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_15__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_15__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_15__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_16__c != null && recordDetialRI.B2C_KM_Article_Number_16__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_16__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_16__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_16__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_16__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_17__c != null && recordDetialRI.B2C_KM_Article_Number_17__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_17__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_17__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_17__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_17__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_18__c != null && recordDetialRI.B2C_KM_Article_Number_18__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_18__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_18__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_18__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_18__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_19__c != null && recordDetialRI.B2C_KM_Article_Number_19__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_19__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_19__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_19__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_19__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Article_Number_20__c != null && recordDetialRI.B2C_KM_Article_Number_20__c != '') {
            showCTNRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Article_Number_20__c,
                "AddCTNs" : recordDetialRI.B2C_KM_Add_CTNs_20__c,
                "RemoveCTNs" : recordDetialRI.B2C_KM_Remove_CTNs_20__c,
                "AssignedCTNs" : recordDetialRI.B2C_KM_Assigned_CTNs_20__c
            });
        }
        component.set("v.showCTNRows", showCTNRows);
        
        var articleNumbers = component.get("v.articleNumbers");
        for(var i=0; i<showCTNRows.length; i++) {
            articleNumbers.push(showCTNRows[i].ArticleNumber);
        }
        component.set("v.articleNumbers", articleNumbers);
        
	},
    
    setRITranslationValue : function(component, event) {
        // SET values for each field.
        var recordDetialRI = component.get("v.recordDetialRI");
        var showTranslationRows = component.get("v.showTranslationRows");
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_1__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_1__c != '') {
            showTranslationRows[0].ArticleNumber = recordDetialRI.B2C_KM_Translation_Article_Number_1__c;
            showTranslationRows[0].Langauges = (recordDetialRI.B2C_KM_Translation_Language_1__c).split(";");
            showTranslationRows[0].AvailableTranslations = recordDetialRI.B2C_KM_Available_Translations_1__c ;
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_2__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_2__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_2__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_2__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_2__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_3__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_3__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_3__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_3__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_3__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_4__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_4__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_4__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_4__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_4__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_5__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_5__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_5__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_5__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_5__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_6__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_6__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_6__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_6__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_6__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_7__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_7__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_7__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_7__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_7__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_8__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_8__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_8__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_8__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_8__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_9__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_9__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_9__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_9__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_9__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_10__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_10__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_10__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_10__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_10__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_11__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_11__c != '') {
            showTranslationRows[0].ArticleNumber = recordDetialRI.B2C_KM_Translation_Article_Number_11__c;
            showTranslationRows[0].Langauges = (recordDetialRI.B2C_KM_Translation_Language_11__c).split(";");
            showTranslationRows[0].AvailableTranslations = recordDetialRI.B2C_KM_Available_Translations_11__c ;
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_12__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_12__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_12__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_12__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_12__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_13__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_13__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_13__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_13__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_13__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_14__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_14__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_14__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_14__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_14__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_15__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_15__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_15__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_15__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_15__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_16__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_16__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_16__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_16__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_16__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_17__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_17__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_17__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_17__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_17__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_18__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_18__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_18__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_18__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_18__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_19__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_19__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_19__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_19__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_19__c
            });
        }
        
        if(recordDetialRI.B2C_KM_Translation_Article_Number_20__c != null && recordDetialRI.B2C_KM_Translation_Article_Number_20__c != '') {
            showTranslationRows.push({
                "ArticleNumber" : recordDetialRI.B2C_KM_Translation_Article_Number_20__c,
                "Langauges" : (recordDetialRI.B2C_KM_Translation_Language_20__c).split(";"),
                "AvailableTranslations" : recordDetialRI.B2C_KM_Available_Translations_20__c
            });
        }
        component.set("v.showTranslationRows", showTranslationRows);
        
        var articleNumbers = component.get("v.articleNumbers");
        for(var i=0; i<showTranslationRows.length; i++) {
            articleNumbers.push(showTranslationRows[i].ArticleNumber);
        }
        component.set("v.articleNumbers", articleNumbers);
	},
    
    getArticleTranslations : function(component, event, indexValue) {
        component.set("v.isLoading", true);
		var action = component.get("c.GetArticleTranslations");
        action.setParams({
            'recordId': component.get("v.kavRecordId"),
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                if(storeResponse == null) {
                    component.set("v.isTranslationAvailable" , false);
                    var showTranslationRows = component.get("v.showTranslationRows");
                    showTranslationRows[indexValue]["AvailableTranslations"] = "There are no translations for this article";
                    component.set("v.showTranslationRows", showTranslationRows);
                    return;
                } else {
                    component.set("v.isTranslationAvailable" , true);
                }
                for(var i=0;i<storeResponse.length;i++) {
                    if(storeResponse[i].PublishStatus == 'Draft') {
                        storeResponse[i].Language = storeResponse[i].Language + "(D)";
                    }
                }
                component.set("v.translations", storeResponse);
                
                //Get the Selected values   
                var showTranslationRows = component.get("v.showTranslationRows");
                var translations = component.get("v.translations");
                if(translations == null || translations == undefined) {
                    component.set("v.isLoading", false);
                    return;
                }
                var availableTranslations = [];
                for(var i=0; i<translations.length; i++) {
                    availableTranslations.push(translations[i].Language);
                }
                for(var i = 0; i < showTranslationRows.length; i++) {
                    if(i == indexValue) {
                        showTranslationRows[i]["AvailableTranslations"] = availableTranslations.join(", ");
                    }
                }
                component.set("v.showTranslationRows", showTranslationRows);
                
                component.set("v.isLoading", false);
            } else {
                component.set("v.translations", "[]");
                component.set("v.isLoading", false);
                console.log('>>> ' + state);
                console.log(response.getError());
            }
        }); 
        $A.enqueueAction(action);
	},
    
    showToast : function(component, event, variantType, titleText, messageText) {
        component.find('notifyId').showToast({
            "variant": variantType,
            "title": titleText,
            "message": messageText
        });
	},
    
})