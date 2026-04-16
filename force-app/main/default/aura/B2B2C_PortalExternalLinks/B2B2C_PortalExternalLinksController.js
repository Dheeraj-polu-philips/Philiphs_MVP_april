({
	doInit: function(component, event, helper) {
        console.log('..inside external links:::');
        var action = component.get("c.getExternalLinks");
        action.setCallback(this, function(response) {
            var state = response.getState(); 
            if (state === "SUCCESS") { 
                var resultRes = response.getReturnValue();
                console.log('resultRes...'+JSON.stringify(resultRes));
                console.log('resultRes Label...'+resultRes[0].DeveloperName);
                component.set("v.fetchedExtLinks",resultRes); 
            }
        });
        $A.enqueueAction(action);
    }
})