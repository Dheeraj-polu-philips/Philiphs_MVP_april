({
	casehistorycom : function(component, event, helper) 
    {
        console.log('*** case history');
		var accountid = component.get("v.subscriberId");
        console.log('***accountid:'+accountid);
        var action = component.get("c.casehistory");
        action.setParams({ Accountid : accountid});
        action.setCallback(this, function(response) {
        var state = response.getState();
            if (state === "SUCCESS") {
                console.log("Inside success");
                var gethisres = response.getReturnValue();
                console.log('response-->'+gethisres);
                component.set("v.casehisresponse",gethisres);
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
            
        });
        $A.enqueueAction(action);
	},
    modalOpen: function(component, event, helper) {
        console.log('heree');
        component.set("v.showmodal",true);
        var modalContent = component.find("modalContent");
        var modalBg = component.find("modalBg");
        
        $A.util.removeClass(modalContent, "slds-fade-in-close");
        $A.util.addClass(modalContent, "slds-fade-in-open");
        $A.util.removeClass(modalBg, "slds-backdrop--close");
        $A.util.addClass(modalBg, "slds-backdrop--open");
    },
})