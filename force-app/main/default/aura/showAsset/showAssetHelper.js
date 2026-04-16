({
    doInitHelperMethod : function(component, event, helper) {
        component.set("v.message", '');
        var action = component.get("c.getAssetList");
        action.setParams({
            'recordId': component.get("v.recordId"), 
            'objectName': component.get("v.sObjectName")
        });
        console.log(component.get("v.sObjectName"));
        console.log(component.get("v.recordId"));
        action.setCallback(this, function(response) {
            console.log("response :: " + response);
            var state = response.getState();
            if (state === "SUCCESS") {
                var responseValue = response.getReturnValue();
                if (responseValue.length == 0) {
                    component.set("v.message", 'No Asset is tagged to the Account. Please create new Asset.');
                }
                console.log("response value ::" + responseValue);
                component.set("v.assetWrapper",responseValue);
                //$A.get('e.force:refreshView').fire();
            }
            else {
                alert('Error in getting data');
            }
        },'SUCCESS');
        $A.enqueueAction(action, false);
        
    },
    
    newAssetHelper : function(component, event, helper) {
        var evt = $A.get("e.force:navigateToComponent");      
        evt.setParams({
            componentDef:"c:addAsset",
            componentAttributes: {
                RecordId :  component.get("v.recordId") ,
                ObjectName :  component.get("v.sObjectName")   
            }
        });
        evt.fire();
    },
    
    attachCaseHelper : function(component, event, helper) {
        var btnValue = event.getSource().get("v.value");
        console.log(btnValue);
        var action = component.get("c.attachToCase");
        action.setParams({
            'assetNumber': btnValue,
            'recordId': component.get("v.recordId"),
            'objectName': component.get("v.sObjectName")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state='+state);
            
            if (state === "SUCCESS") {
                console.log('success block');
                $A.get('e.force:refreshView').fire();
            }
            else if (state === "ERROR") {
				console.log('error block');
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        // log the error passed in to AuraHandledException
                        console.log("Error message: " + errors[0].message);
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            title : 'Error',
                            message: errors[0].message,
                            type: 'error',
                            mode: 'pester'
                        });
                        toastEvent.fire();
                    }
                } else {
                    console.log("Unknown error");
                }
            }
            else {
                alert('Error in getting data');
            }
        });
        $A.enqueueAction(action, false);
        $A.get('e.force:refreshView').fire();
    }    
})