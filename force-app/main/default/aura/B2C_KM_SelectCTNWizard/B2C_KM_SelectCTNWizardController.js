({
	doInit : function(component, event, helper) {
        var recordId = component.get('v.recordId');
        if(recordId.startsWith('ka')){
            component.set("v.intakeURL", "&intake=false");
            helper.getValidCheck(component, event, helper);
        } else {
            component.set("v.intakeURL", "&intake=true");
            helper.getRIValidation(component, event, helper);
        }
    },
    
    refreshAndClose : function(component, event, helper) {
        helper.refreshAndClose(component, event, helper);
    }
})