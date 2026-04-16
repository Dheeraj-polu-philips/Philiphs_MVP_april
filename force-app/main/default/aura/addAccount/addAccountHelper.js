({
	handleCancelHelper : function(component, event, helper) {
		var workspaceAPI = component.find("workspace");
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var focusedTabId = response.tabId;
            workspaceAPI.closeTab({tabId: focusedTabId});
        })
        .catch(function(error) {
            console.log(error);
        }); 
	},
    
    attachAccountToCase : function(component, event, helper) {
        var params = event.getParams(); 
        var accRecordId = params.response.id;

        var action = component.get("c.associateAccountToCase");
        action.setParams({
            'recordId': component.get("v.RecordId"), 
            'objectName': component.get("v.ObjectName"),
            'accountId': accRecordId
        });
        action.setCallback(this, function(response) {
            console.log('inside callback');
            var state = response.getState();
            if(state === "SUCCESS") {
                //this.handleSuccessHelper(component, event, helper);
				console.log('success block');
                var toastEvent = $A.get("e.force:showToast");
                var payload = event.getParams().response;
                var navService = component.find("navService");
                
                toastEvent.setParams({
                    "title": "Success",
                    "type": 'success',
                    "message": "Account is created & attached to Case"
                });
                toastEvent.fire();
                this.handleCancelHelper(component, event, helper);
            }
            else {
                console.log('Error in getting salesforce data');
            }
        });
        $A.enqueueAction(action, false);
        //this.handleSuccessHelper(component, event, helper);
    },
    
    handleSuccessHelper : function(component, event, helper) {
        var toastEvent = $A.get("e.force:showToast");
        var payload = event.getParams().response;
        var navService = component.find("navService");
        
        toastEvent.setParams({
            "title": "Success",
            "type": 'success',
            "message": "Account is created & attached to Case"
        });
        toastEvent.fire();
        this.handleCancelHelper(component, event, helper);
	}
})