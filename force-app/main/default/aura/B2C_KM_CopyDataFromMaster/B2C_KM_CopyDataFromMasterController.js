({
    doInit : function(component, event, helper) {
        var action = component.get("c.getValidCheck"); 
        action.setParams({
            "recordId" : component.get("v.recordId") 
        });
        action.setCallback(this, function(response){
            var state = response.getState(); 
            if(state == "SUCCESS") {
                let result = response.getReturnValue();
                component.set("v.message", result);
                helper.toggleSpinner(component, event, helper);
            } else {
                console.log(response.getError());
                component.set("v.message", "Error");
                helper.toggleSpinner(component, event, helper);
                console.log(response.getError()[0]);
                console.log(response.getError()[0].message);
            }
        });
        $A.enqueueAction(action);
    }
})