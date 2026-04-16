({
    doInit : function(component, event, helper) {   
        var action = component.get("c.getCountryWiseDashboardSettings");
      
        
        action.setParams({ countryCode : component.get("v.countryCode") });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS" && response.getReturnValue() != null) {
                console.log(response.getReturnValue());
                component.set("{!v.CountryButtonValues}",response.getReturnValue());

            } else {
                console.log("Failed with state: " + state);
                alert("We are currently not providing support for this Country or Country Code is not Valid.");
            }
        });
        $A.enqueueAction(action);
    }
})