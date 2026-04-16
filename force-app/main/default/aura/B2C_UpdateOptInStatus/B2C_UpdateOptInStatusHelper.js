({
	getDoubleOptInStatus_Helper : function(component, event, helper) {
		var action = component.get('c.updateOptInStatus'); 
        console.log(component.get('v.recordId'));
        component.set("v.spinner", true);
        action.setParams({
            recordIdJS : component.get('v.recordId')
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            var toastEvent = $A.get("e.force:showToast");
            var returnValue = response.getReturnValue();
             console.log('----state--'+ state);
            if(state == 'SUCCESS') {
                console.log('returnValue---'+ returnValue);
                console.log(returnValue);
                if(returnValue != null){
                    if(returnValue.EmailExist == 'True'){
                        if(returnValue.error != undefined){
                            toastEvent.setParams({
                        		title: "Error!",
                        		message: returnValue.error,
                        		type: "error"	
                    		});
                    		toastEvent.fire();
                    		$A.get("e.force:closeQuickAction").fire();
                        }
                        component.set('v.optInStatus',returnValue.DoptinStatus);
                    	component.set('v.lastUpdatedTime',returnValue.lastUpdated);
                    	$A.get('e.force:refreshView').fire(); 
                    	console.log('opt in status updated');
                       component.set("v.spinner", false);
                    }else{
                        toastEvent.setParams({
                        	title: "Error!",
                        	message: "Account email should not be blank.",
                        	type: "error"	
                    	});
                    	toastEvent.fire();
                    	$A.get("e.force:closeQuickAction").fire();
                    }
                }else{
                    toastEvent.setParams({
                        title: "Error!",
                        message: "Something went wrong!",
                        type: "error"
                    });
                    toastEvent.fire();
                    $A.get("e.force:closeQuickAction").fire();
                }
            }else{
                toastEvent.setParams({
                        title: "Error!",
                        message: "Something went wrong!",
                        type: "error"
                    });
                    toastEvent.fire();
                 $A.get("e.force:closeQuickAction").fire();
            }
        });
        $A.enqueueAction(action);
	},
    
    sendConfirmationEmail_helper: function(component, event, helper) {
        var action = component.get('c.sendConfirmationEmailApex'); 
        action.setParams({
            recordIdJS : component.get('v.recordId')
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            var toastEvent = $A.get("e.force:showToast");
            var returnValue = response.getReturnValue();
             console.log('----state--'+ state);
            if(state == 'SUCCESS') {
                component.set('v.displayMessage', 'Sent');
                console.log('sendConfirmationEmailApex Sent');
                //$A.get("e.force:closeQuickAction").fire();
                toastEvent.setParams({
                        title: "SUCCESS!",
                        message: "DOI confirmation email sent.",
                        type: "success"
                    });
                    toastEvent.fire();
                 $A.get("e.force:closeQuickAction").fire();
            }
        });
         $A.enqueueAction(action);
    },
    
    showSpinner: function(component, event, helper) {
        console.log('Spinner started');
        component.set("v.spinner", true); 
    },
     
    hideSpinner : function(component,event,helper){   
        console.log('Spinner end');
        component.set("v.spinner", false);
    }
})