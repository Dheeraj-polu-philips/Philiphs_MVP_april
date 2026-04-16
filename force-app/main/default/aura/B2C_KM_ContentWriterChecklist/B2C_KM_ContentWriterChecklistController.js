({
    doInit : function(component, event, helper) {
    component.set("v.showSpinner", true); 
    var action = component.get('c.WebsiteArticleCheckList');
    action.setCallback(this, function(response){
    var state = response.getState();
        if(state == 'SUCCESS') {
            var result = response.getReturnValue();
            if(result != null) {
                $A.util.addClass(component.find("showError"), "displayNone"); //Updated to fix the (Bug - 3693718)
                component.set("v.checkLists", result);
            } else {
                $A.util.removeClass(component.find("showError"), "displayNone");
                component.set("v.errorMsg", "Checklist records are not available.");
            }
            //helper.toggleSpinner(component, event);
        } else {
            $A.util.removeClass(component.find("showError"), "displayNone");
            component.set("v.errorMsg", "Something went wrong in check list loading...");
            console.log(' State is >>> ' + state);
            console.log(' Error is >>> ');
            console.log(response.getError());
            //helper.toggleSpinner(component, event);
        }
        component.set("v.showSpinner",false);
        });
        $A.enqueueAction(action);
    },
    })