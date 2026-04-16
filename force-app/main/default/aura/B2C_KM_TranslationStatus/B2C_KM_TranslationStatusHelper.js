({
	getTranslationData : function(component, recordId) {
		component.set("v.isLoading", true);
        var action = component.get("c.getTranslationStatus");
        action.setParams({
            "recId": recordId
        });
        
        action.setCallback(this, function(response){
            let state = response.getState();
            if (state === "SUCCESS") {
                console.log('successful');
                if(response.getReturnValue() == null) {
                    component.set("v.isSuccess", false);
                    component.set("v.isLoading", false);
                    component.set("v.isNull", true);
                } else {
                    var result = response.getReturnValue();
                    var respo = [];
                    for(var key in result) {
                        respo.push({value:result[key], key:key});
                    }
                    component.set("v.isSuccess", false);
                    component.set("v.isLoading", false);
                    component.set("v.isNull", false);
                    component.set("v.TranslationHistory", respo);
                }
            } else if (state === "INCOMPLETE") {
                component.set("v.isLoading", false);
                console.log('Error....Incomplete the process....');
                alert('Its not working...')
            } else if (state === "ERROR") {
                component.set("v.isLoading", false);
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                    alert('Unknown Error.....');
                }
            }
        });
        $A.enqueueAction(action);
	}
})