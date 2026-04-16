({
	doInit : function(component, event, helper) {
        var action = component.get('c.InternalArticleCheckList');
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                var result = response.getReturnValue();
                if(result != null) {
                    document.getElementById("showError").classList.add("displayNone");
                    component.set("v.checkLists", result);
                } else {
                    document.getElementById("showError").classList.remove("displayNone");
                    component.set("v.errorMsg", "Checklist records are not available.");
                }
                helper.toggleSpinner(component, event);
            } else {
                document.getElementById("showError").classList.remove("displayNone");
                component.set("v.errorMsg", "Something went wrong in check list loading...");
                console.log(' State is >>> ' + state);
                console.log(' Error is >>> ');
                console.log(response.getError());
                helper.toggleSpinner(component, event);
            }
        });
        $A.enqueueAction(action);
	},
})