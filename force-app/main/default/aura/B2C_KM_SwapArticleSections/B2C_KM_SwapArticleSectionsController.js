({
	doInit : function(component, event, helper) {
        helper.getValidCheck(component, event, helper);
	},
    
    executeSwapSections : function(component, event, helper) {
		helper.executeSwap(component, event, helper);
	},
    
    handleChange1 : function(component, event, helper) {
        var value1 = parseInt(event.getParam('value'));
        component.set("v.value1", value1);
		helper.setOption2(component, event, helper, value1);
        helper.handleEnableExecute(component, event, helper);
	},
    
    handleChange2 : function(component, event, helper) {
        var value2 = event.getParam('value');
        component.set("v.value2", parseInt(value2));
        helper.handleEnableExecute(component, event, helper);
	},
})