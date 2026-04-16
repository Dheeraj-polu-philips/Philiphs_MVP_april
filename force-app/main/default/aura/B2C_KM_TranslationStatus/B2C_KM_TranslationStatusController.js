({
	init : function(component, event, helper) {
        var recordId = component.get("v.recordId");
		helper.getTranslationData(component, recordId);
	},
    
    refresh : function(component, event, helper) {
        var recordId = component.get("v.recordId");
		helper.getTranslationData(component, recordId);
	},
})