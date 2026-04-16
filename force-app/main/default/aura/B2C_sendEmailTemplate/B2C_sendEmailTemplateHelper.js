({
    

    getEmailTemplateHelper: function (component, event) {
        console.log('I am in TemplateFolder');
        var action = component.get("c.getEmailTempaltes");
        action.setCallback(this, function (response) {
            var state = response.getState();
            console.log('This is Temaplatehelper '+state );
            if (state === "SUCCESS") {
                component.set("v.emailfolderVSTemplateList", response.getReturnValue());
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        
        $A.enqueueAction(action);
        

    }


        

    
})