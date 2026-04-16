({
	retrievefooter: function(component) {
        //current year
        var d = new Date();
		var n = d.getFullYear();
		component.set("v.currentYear",n);
        
        var action = component.get("c.getlocalerecord");
        action.setCallback(this, function(response) {
        var state = response.getState();
            if (state === "SUCCESS") {
                var locrecord = response.getReturnValue();
                component.set("v.generalterms", locrecord);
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
    }
})