({
    doInit: function(component, event, helper) {
        recordId: component.get("v.recordId")
        if(component.get("v.fireOnInit")){
			helper.increaseCount(component, event, helper);
        }
     },
    
    increaseCount: function(component, event, helper) {
		helper.increaseCount(component, event, helper);
     },    
})