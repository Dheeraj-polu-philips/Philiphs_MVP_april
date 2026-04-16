({
	attachToCase :function(component, event,helper) {
         var waitingPanel = component.find('autoPopulateSpinner');
            $A.util.addClass(waitingPanel, 'spinner-show');
        var c = component.get("v.caseId");
        var a = component.get("v.recordId");
        var cn = component.get("v.caseNumber")
        console.log("case id "+c);
        console.log("article id "+a);
       var action = component.get("c.attachToCase");
        action.setParams({caseNumber:cn,
                          kwaID: a});
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var returndata = response.getReturnValue();
                 console.log("return  "+returndata);
                component.set("v.returndata", returndata);
                 $A.util.removeClass(waitingPanel, 'spinner-show');
                console.log('return is-->'+returndata);
                component.set("v.isOpen", true);
                

             }
             if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
             }
         });
        $A.enqueueAction(action); 
    }
})