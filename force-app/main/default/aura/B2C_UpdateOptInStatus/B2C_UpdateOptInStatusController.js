({
	doInit : function(component, event, helper) {
        helper.getDoubleOptInStatus_Helper(component, event, helper);
	},
    
    sendConfirmationEmail: function(component, event, helper) {
        helper.sendConfirmationEmail_helper(component, event, helper);
        //alert('Call Web Service');
    },
    
    closeAction: function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
    },
    showSpinner: function(component, event, helper) {
        component.set("v.spinner", true); 
    },
     
    hideSpinner : function(component,event,helper){   
        component.set("v.spinner", false);
    }
})