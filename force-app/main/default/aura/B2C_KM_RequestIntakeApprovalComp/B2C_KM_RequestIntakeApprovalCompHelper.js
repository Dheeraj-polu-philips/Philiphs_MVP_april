({
	checkFiles : function(component, event, helper) {
        component.set("v.message", "");
		var action = component.get('c.CheckFilesAvailability'); 
        
        action.setParams({
            "recordId" : component.get('v.recordId') 
        });
        action.setCallback(this, function(a){
            var state = a.getState();
            console.log(state);
            if(state == 'SUCCESS') {
                let resultMessage = a.getReturnValue();
                component.set("v.message", resultMessage);
            } else {
                let errors = a.getError();
                console.log('Request intake submit for translation error see below:- ');
                console.log(errors);
                let message = 'You do not have permission to perform this action!'; // Default error message
                
                if(message == 'Error:- ') {
                    message += 'Something went wrong, please contact to your system administrator.'
                }
                // Display the message
                component.set("v.message", message);
            }
        });
        $A.enqueueAction(action);
	}
})