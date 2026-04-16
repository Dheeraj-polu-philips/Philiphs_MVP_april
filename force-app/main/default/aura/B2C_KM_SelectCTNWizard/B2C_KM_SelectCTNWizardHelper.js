({
	getValidCheck : function(component, event, helper) {
        var action = component.get('c.getValidCheck'); 
        action.setParams({
            "recordId" : component.get('v.recordId') 
        });
        action.setCallback(this, function(a){
            var state = a.getState();
            if(state == 'SUCCESS') {
                if(a.getReturnValue() == true){
                    component.set('v.isValid', true);
                    this.toggleSpinner(component, event);
                }
                else{
                    component.set('v.message', "CTNs/Products can be added to Draft Master versions of Knowledge Articles only");
                    this.toggleSpinner(component, event);
                }
            }
        });
        $A.enqueueAction(action);
	},
    
    getRIValidation : function(component, event, helper) {
        var action = component.get('c.RIValidation'); 
        action.setParams({
            "recordId" : component.get('v.recordId') 
        });
        action.setCallback(this, function(a) {
            var state = a.getState();
            if(state == 'SUCCESS') {
                var result = a.getReturnValue();
                if(result != ""){
                    var resultArr = result.split('-');
                    if(resultArr[0] == "B2C_KM_Modify_Article_Request") {
                        component.set('v.message', "This action is not permitted for Modify Article Request");
                    } else if(resultArr[0] == "B2C_KM_New_Article_Request" && resultArr[1] == "Draft") {
                        component.set('v.isNewDraftIntake', true);
                    } else {
                        component.set('v.message', "This action is permitted only for Draft status");
                    }
                    this.toggleSpinner(component, event);
                } else {
                    this.toggleSpinner(component, event);
                }
            } else {
                console.log('state >> ' + state);
                this.toggleSpinner(component, event);
                console.log(a.getError());
            }
        });
        $A.enqueueAction(action);
	},
    
    toggleSpinner: function (component, event) {
        var spinner = component.find("spinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    
    refreshAndClose: function (component, event) {
        var workspaceAPI = component.find("workspace");
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var focusedTabId = response.tabId;
            workspaceAPI.refreshTab({
                tabId: focusedTabId,
                includeAllSubtabs: true
            });
            $A.get("e.force:closeQuickAction").fire();
        })
        .catch(function(error) {
            console.log(error);
        });
    },
})