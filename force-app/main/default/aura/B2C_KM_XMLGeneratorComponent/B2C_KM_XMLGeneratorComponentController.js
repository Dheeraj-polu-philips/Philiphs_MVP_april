({
	doInit : function(component, event, helper) {
		var action = component.get('c.GenerateXML'); 
        action.setParams({
            "knaid" : component.get('v.recordId')  
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                var result = response.getReturnValue();
                component.set("v.screenMessage", result);
                helper.toggleSpinner(component, event, helper);
            } else {
                console.log(' State is >>> ' + state);
                console.log(response.getError());
                component.set("v.screenMessage", "XML Generation failed !!");
                helper.toggleSpinner(component, event, helper);
            }
        });
        $A.enqueueAction(action);
	}
})