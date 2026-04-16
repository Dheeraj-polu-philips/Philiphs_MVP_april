({
	 backToComponent : function(component, event, helper) {
        var compName = event.target.getAttribute('data-compid');
        var appEvent = $A.get("e.c:B2C_PTP_NewTestCompEvent");
        appEvent.setParams({
            "compid": compName
        }).fire();
	 },
     openTestDetailComponent : function(component, event, helper) {
        var compName = event.target.getAttribute('data-compid');
        var testid = component.get("v.productTestId");
        var appEvent = $A.get("e.c:B2C_PTP_TestDetailClickEvent");
        appEvent.setParams({            
            "productTestId" : testid,
            "compid": compName
        }).fire();
    },
})